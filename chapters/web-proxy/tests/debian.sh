# Proves: login, headers and the header trap, the lines added to the answers, both limits, the table
#   and the exception for the web application firewall, the table for the virus scanner, uploads, the
#   table for the way out through Squid, no way around the proxy, parts B to E of the exercise.
# Not covered: a browser, the Juice Shop itself (a small program stands for it), Podman (only the
#   files of the images are used), the units of systemd, the rules for pf, the large database of ClamAV.

machine proxy vmbr30 10.10.30.20/24
machine web vmbr30 10.10.30.10/24
machine office vmbr30 10.10.10.30/16
on proxy ip addr add 10.10.10.1/16 dev ens18
on web ip addr add 10.10.10.2/16 dev ens18
S=https://shop.lab.example
names='10.10.30.20 shop.lab.example login.lab.example'
for name in proxy office; do echo "$names" | on $name sh -c 'cat >> /etc/hosts'; done

# The application: answers everything, and a database error to SQL
put web /root/app.py <<'END'
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
class App(BaseHTTPRequestHandler):
    def do_GET(self):
        self.rfile.read(int(self.headers.get("Content-Length", 0)))
        code = 401 if "login" in self.path else 500 if "UNION" in self.path else 200
        self.send_response(code); self.send_header("Content-Length", "3")
        self.send_header("X-Content-Type-Options", "nosniff"); self.send_header("Set-Cookie", "session=1; Path=/")
        self.send_header("Set-Cookie", "language=en; Path=/"); self.end_headers(); self.wfile.write(b"ok\n")
    do_POST = do_GET
ThreadingHTTPServer(("0.0.0.0", 3000), App).serve_forever()
END
background web python3 /root/app.py

echo "--- The proxy"
{ echo 'exec 2>/dev/null'; block 'mkdir -p /etc/nginx/lab && cd'; } | on proxy sh
block 'X-Forwarded-For   $remote_addr' | put proxy /etc/nginx/lab/headers.conf
block 'add_header Strict-Transport-Security' | put proxy /etc/nginx/lab/answers.conf
# Port 443 only on the first address, the "internet" lies on the second machine
block 'limit_req_zone $binary_remote_addr zone=pages' | put proxy /etc/nginx/conf.d/shop.conf
on proxy cat /etc/nginx/lab/ca.pem | put office /root/ca.pem
for name in proxy web; do on $name rm /etc/nginx/sites-enabled/default; done
works "nginx accepts the file" on proxy nginx -t
on proxy nginx

container() {  # container IMAGE DIRECTORY UID COMMAND...: starts a program from the files of an image
    local dir=$2 uid=$3
    on proxy cp /etc/hosts "$dir/etc/hosts"
    shift 3
    background proxy sh -c 'dir=$1 uid=$2; shift 2; mkdir -p "$dir/dev"; touch "$dir/dev/null" "$dir/dev/urandom"
        mountpoint -q "$dir/dev/null" || { mount --bind /dev/null "$dir/dev/null"; mount --bind /dev/urandom "$dir/dev/urandom"; }
        while IFS= read -r line; do export "$line"; done < "$dir/environment"
        [ -f "$dir/more" ] && while IFS= read -r line; do export "$line"; done < "$dir/more"
        exec chroot --userspec="$uid:$uid" "$dir" "$@"' sh "$dir" "$uid" "$@"
}
printed() { block 'podman run -d --name login' | grep -o "$1:[v0-9.]*"; }
unpack_image "$(printed docker.io/dexidp/dex)" proxy /srv/dex
unpack_image "$(printed quay.io/oauth2-proxy/oauth2-proxy)" proxy /srv/oauth
waf_image=$(block 'CORAZA_RULE_ENGINE=DetectionOnly' | grep -o 'ghcr.io/[^ ]*')
unpack_image "$waf_image" proxy /srv/waf

secret1=$(openssl rand -hex 16) secret2=$(openssl rand -hex 16) password=$(openssl rand -hex 8)
hash=$(htpasswd -nbBC 12 mira "$password" | cut -d: -f2)
fill() { sed "s|SECRET_1|$secret1|; s|SECRET_2|$secret2|; s|\"HASH\"|\"$hash\"|"; }
block 'issuer: https://login.lab.example' | fill | put proxy /srv/dex/run/secrets/dex
block 'provider = "oidc"' | fill | put proxy /srv/oauth/run/secrets/oauth
on proxy cat /etc/nginx/lab/ca.pem | put proxy /srv/oauth/etc/lab/ca.pem
container dex /srv/dex 1001 dex serve /run/secrets/dex
wait_for 20 on proxy nc -z 127.0.0.1 5556
container oauth /srv/oauth 65532 /bin/oauth2-proxy --config=/run/secrets/oauth
works "Dex and OAuth2 Proxy start" wait_for 20 on proxy nc -z 127.0.0.1 4180
waf() {  # waf SETTING...: starts the web application firewall with the settings of the chapter and these
    on proxy pkill -x caddy
    printf '%s\n' "$(block 'CORAZA_RULE_ENGINE=DetectionOnly' | grep -o 'BACKEND=[^ ]*')" "$@" | put proxy /srv/waf/more
    on proxy rm -f /var/log/waf.log
    container waf /srv/waf 0 /entrypoint.sh caddy run --config /etc/caddy/Caddyfile --adapter caddyfile
    wait_for 30 on proxy nc -z 127.0.0.1 8080
}
waf "$(block 'CORAZA_RULE_ENGINE=DetectionOnly' | grep -o 'CORAZA_RULE_ENGINE=[A-Za-z]*')"
works "the web application firewall starts" on proxy nc -z 127.0.0.1 8080

echo "--- The scanner"
block 'AlertEncrypted true' > alerts
on proxy sh -c 'mkdir -p /run/clamav && chown clamav /run/clamav'
block 'Receipt-Test:0' | grep '^echo' | on proxy sh
clamd() { on proxy pkill -x clamd; sleep 1; background proxy clamd --foreground; wait_for 30 on proxy sh -c 'clamdscan --ping 1'; }
clamd
works "ClamAV starts with the rule of the chapter" on proxy clamdscan --ping 1
on proxy sh -c 'mkdir /srv/probe && cd /srv/probe && printf "%%PDF-1.4\nLAB-TEST-FILE\n" > bad.pdf
    { head -c 110000000 /dev/zero; cat bad.pdf; } > lang.bin'
# Python can't write an encrypted ZIP archive, the scanner only looks at the mark for it
on proxy python3 - <<'END'
import zipfile
with zipfile.ZipFile("/srv/probe/offen.zip", "w", zipfile.ZIP_DEFLATED) as z: z.write("/srv/probe/bad.pdf", "bad.pdf")
data = bytearray(open("/srv/probe/offen.zip", "rb").read())
data[6] |= 1; data[data.index(b"PK\x01\x02") + 8] |= 1
open("/srv/probe/zu.zip", "wb").write(data)
END
scan() { on proxy sh -c 'cd /srv/probe; for f in bad.pdf offen.zip zu.zip lang.bin; do
    clamdscan --fdpass --no-summary $f | grep -q FOUND && echo found || echo OK; done' | xargs; }
is "preset: password and long file are OK" "found found OK OK" scan
on proxy sh -c 'cat >> /etc/clamav/clamd.conf' < alerts
clamd
is "with the two lines everything is reported" "found found found found" scan

block 'Receives documents from strangers' | put proxy /usr/local/bin/intake.py
on proxy sh -c "$(block 'useradd --system --shell' | grep -E '^(useradd|install)')"
background proxy setpriv --reuid receipts --regid receipts --init-groups python3 /usr/local/bin/intake.py
wait_for 10 on proxy nc -z 127.0.0.1 8090

echo "--- Login"
c() { on office curl -s --cacert ca.pem -b jar "$@"; }
code() { c -o /dev/null -w '%{http_code}' "$@"; }
login() {  # login JAR PASSWORD
    on office sh -c 'rm -f $1; C="curl -s --cacert ca.pem -b $1 -c $1"
        action=$($C -L "$3/" | grep -o "action=\"[^\"]*\"" | head -1 | cut -d\" -f2 | sed "s/&amp;/\&/g")
        $C -L -D heads -o /dev/null -w "%{http_code} %{url_effective}\n" --data-urlencode login=mira@lab.example \
            --data-urlencode "password=$2" "https://login.lab.example$action"' sh "$1" "$2" "$S"
}
has "without a login: to the login" "^302 $S/oauth2/start" on office curl -s --cacert ca.pem -o /dev/null -w '%{http_code} %{redirect_url}' $S/
has "a wrong password stays at the login" 'login.lab.example' login wrong wrong
sleep 6  # the limit for the login counts every page of it
is "the right password leads into the application" "200 $S/" login jar "$password"
has "the cookie has its marks" '__Host-login=.*HttpOnly; Secure; SameSite=Lax' on office cat heads
is "the application knows the name" 'Logged in as: mira@lab.example' c $S/receipts/
sleep 2
is "a forged name does not count" 'Logged in as: mira@lab.example' c -H 'X-User: boss@lab.example' $S/receipts/
on proxy sh -c 'cp /etc/nginx/conf.d/shop.conf /tmp/; sed -i "/location .receipts/a proxy_set_header X-Test 1;" /etc/nginx/conf.d/shop.conf; nginx -s reload'
sleep 2
is "the trap: one line of its own, and the forged name counts" 'Logged in as: boss@lab.example' c -H 'X-User: boss@lab.example' $S/receipts/
on proxy sh -c 'cp /tmp/shop.conf /etc/nginx/conf.d/; nginx -s reload'
sleep 2

echo "--- What the proxy adds to the answers"
lines() { on office sh -c 'curl -s --cacert ca.pem -b jar -o /dev/null -D - "$1" | tr -d "\r" | grep -iE "^(strict|x-content|content-security|set-cookie)" | sort' sh "$1"; }
added="Content-Security-Policy-Report-Only: default-src 'self'
Content-Security-Policy: frame-ancestors 'self'"
own='Strict-Transport-Security: max-age=86400
X-Content-Type-Options: nosniff'
is "a page: every line once, only the named cookie gets its marks" "$added
Set-Cookie: language=en; Path=/
Set-Cookie: session=1; Path=/; Secure; HttpOnly; SameSite=Lax
$own" lines $S/
jar=$(on office cat jar); on office sh -c ': > jar'
is "the detour to the login" "$added
$own" lines $S/
echo "$jar" | on office sh -c 'cat > jar'
sleep 2
is "the central login" "$added
$own" lines https://login.lab.example/nothing

echo "--- Limits"
many() {  # many NUMBER ARGUMENTS...: at the same time, prints how often which answer came
    on office sh -c 'n=$1; shift; seq $n | xargs -P $n -I{} curl -s --cacert ca.pem -b jar -o /dev/null -w "%{http_code}\n" "$@" | sort | uniq -c | xargs' sh "$@"
}
sleep 7
has "twelve logins at the same time" '^[67] 401 [56] 429$' many 12 -d 'x={}' $S/rest/user/login
sleep 7
has "20 requests to /receipts/" '^[67] 200 1[34] 429$' many 20 $S/receipts/
sleep 7
has "invented addresses make no difference" '^[67] 200 1[34] 429$' many 20 -H 'X-Forwarded-For: 1.2.3.{}' $S/receipts/

echo "--- Patterns"
search() { code -G --data-urlencode "q=$1" $S/rest/products/search; }
sql="')) UNION SELECT 1,2,3--" script='<script>alert(1)</script>'
four() { echo "$(search apple) $(search "$sql") $(search "$script") $(search '1 or 2 = 3')"; }
is "only watching: everything arrives" "200 500 200 200" four
waf CORAZA_RULE_ENGINE=On
is "blocking" "200 403 403 403" four
is "a valid request of the wrong person passes" 200 code $S/rest/basket/1
rule=$(on proxy grep '1 or 2' /var/log/test.log | grep -oE '9421[0-9]{2}' | sort | uniq -c | sort -rn | awk 'NR == 1 { print $2 }')
block 'SecRule REQUEST_FILENAME' | sed "s/RULE_NUMBER/$rule/" | put proxy /srv/waf/opt/coraza/config.d/search.conf
waf CORAZA_RULE_ENGINE=On
is "with the exception for rule $rule" "200 403 403 200" four

echo "--- Files"
on office sh -c 'printf "%%PDF-1.4\nharmless\n" > good.pdf; printf "%%PDF-1.4\nLAB-TEST-FILE\n" > bad.pdf
    printf "MZ\220" > prog.pdf; head -c 6000000 /dev/zero > large.pdf; head -c 11000000 /dev/zero > huge.pdf'
up() { sleep 2; code --data-binary @"$1" $S/receipts/; }
sleep 5
is "a good file is stored" 201 up good.pdf
is "a bad one is refused" 422 up bad.pdf
is "a program with another name too" 415 up prog.pdf
is "too large for the program" 413 up large.pdf
is "too large for nginx" 413 up huge.pdf
on proxy pkill -x clamd; sleep 1
is "without the scanner nothing is stored" 503 up good.pdf
has "one file, with a new name" '^[0-9a-f]{32}\.pdf$' on proxy sh -c 'ls /srv/receipts | xargs'
clamd

echo "--- The way out"
block 'Inspection proxy of the office" \' | grep -v '^\$' > ca.sh
on proxy sh -c "exec 2>/dev/null; rm -rf /var/spool/squid/ssl_db; $(cat ca.sh)"
on proxy cat /etc/squid/inspect-ca.pem | put office /root/inspect-ca.pem
block 'ssl_bump peek start' | put proxy /etc/squid/squid.conf
on proxy sh -c "$(block 'virus_scan.DefaultEngine clamd' | grep -v systemctl)"
on proxy sh -c 'exec 2>/dev/null; cd /etc/nginx/lab
    cp ca.pem /usr/local/share/ca-certificates/lab.crt; update-ca-certificates > /dev/null
    echo "10.10.30.10 store.example bank.example selfsigned.example" >> /etc/hosts
    for h in store bank selfsigned; do
        openssl req -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -subj "/CN=$h.example" -keyout $h.key -out $h.csr
        echo "subjectAltName=DNS:$h.example" > names
        openssl x509 -req -in $h.csr -CA ca.pem -CAkey ca.key -CAcreateserial -days 300 -extfile names -out $h.pem
    done
    openssl x509 -req -in selfsigned.csr -signkey selfsigned.key -days 9 -extfile names -out selfsigned.pem
    tar -c store.* bank.* selfsigned.*' | on web sh -c 'mkdir -p /etc/nginx/lab /srv/net && tar -x -C /etc/nginx/lab
    cd /srv/net && echo hello > index.html && printf "%%PDF-1.4\nLAB-TEST-FILE\n" > bad.pdf
    for h in store bank selfsigned; do echo "server { listen 443 ssl; server_name $h.example; root /srv/net;
        ssl_certificate lab/$h.pem; ssl_certificate_key lab/$h.key; }"; done > /etc/nginx/conf.d/net.conf; nginx'
works "Squid accepts the file" on proxy squid -k parse
on proxy sh -c 'mkdir -p /run/c-icap && chown c-icap /run/c-icap'
icap() { background proxy c-icap -N -f /etc/c-icap/c-icap.conf; wait_for 10 on proxy nc -z 127.0.0.1 1344; }
icap
background proxy squid -N
wait_for 20 on proxy nc -z 10.10.30.20 3128
out() {  # out CA URL: issuer and answer
    on office sh -c 'rm -f body; curl -s -v -m 20 -x http://10.10.30.20:3128 --cacert $1 -o body $2 2> head
        echo "$(sed -n "s/.*issuer: .*CN=//p" head | tail -1), $(grep "^< HTTP" head | tail -1 | grep -oE " [0-9]{3}" | tr -d " ")$(grep -ao "VIRUS FOUND" body | head -1 | sed "s/^/, /")"' sh "$1" "$2"
}
is "shop: opened" "Inspection proxy of the office, 200" out inspect-ca.pem https://store.example/
is "shop: the file is stopped" "Inspection proxy of the office, 403, VIRUS FOUND" out inspect-ca.pem https://store.example/bad.pdf
is "bank: not opened" "Lab CA, 200" out ca.pem https://bank.example/
is "bank: the file arrives" "Lab CA, 200" out ca.pem https://bank.example/bad.pdf
is "a certificate of its own is refused" "Inspection proxy of the office, 503" out inspect-ca.pem https://selfsigned.example/
has "the log has every address of the shop" 'https://store.example/bad.pdf' on proxy cat /var/log/squid/access.log
is "of the bank only the name" 0 on proxy grep -c 'https://bank.example/' /var/log/squid/access.log
on proxy pkill -x c-icap; sleep 1
is "without the scanner nothing comes through" "Inspection proxy of the office, 500" out inspect-ca.pem https://store.example/

echo "--- No way around the proxy"
is "before step 7 the application answers directly" "3000 open" ports office 10.10.30.10 3000
{ echo 'table inet filter { chain input { type filter hook input priority 0; policy drop'
  echo 'ct state established,related accept'; block 'tcp dport { 443, 3000 } accept'; printf '}\n}\n'; } | on web nft -f -
is "after it no longer" "3000 filtered" ports office 10.10.30.10 3000
is "through the proxy it does" 200 code $S/
