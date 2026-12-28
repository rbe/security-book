# Proves: the signature of the OpenBSD image, parts A to D and F of the exercise, httpd on OpenBSD
#   with client certificates and a revocation list.
# Not covered: everything with a YubiKey.

start_lab

echo "--- The download of OpenBSD"
short=${OPENBSD/./} mirror=https://cdn.openbsd.org/pub/OpenBSD/$OPENBSD
fetch "$mirror/amd64/SHA256.sig" "$CACHE/SHA256-$OPENBSD.sig"
fetch "$mirror/openbsd-$short-base.pub" "$CACHE/openbsd-$short-base.pub"
ln -s "$CACHE/install$short.iso" .
cp "$CACHE/openbsd-$short-base.pub" .  # signify does not follow links to a key
cp "$CACHE/SHA256-$OPENBSD.sig" SHA256.sig
has "the signature is right" 'install[0-9]+.iso: OK' \
    sh -c "$(commands 'signify-openbsd -C' | tail -1 | sed "s/80/$short/g")"
sed -i "s/^SHA256 (install$short.iso) = ./&0/" SHA256.sig
fails "a changed list is noticed" sh -c "$(commands 'signify-openbsd -C' | tail -1 | sed "s/80/$short/g")"

echo "--- Part A: SSH with a key"
fw sh -c 'useradd -m jonas && usermod -p "$(encrypt test-jonas)" jonas && usermod -p "$(encrypt test-root)" root'
on admin useradd -m -s /bin/bash jonas
jonas() { on admin su -s /bin/sh - jonas -c "$1"; }
jonas 'mkdir -m 700 .ssh; ssh-keygen -q -t ed25519 -C jonas@admin -N "" -f .ssh/id_ed25519'
jonas 'cat .ssh/id_ed25519.pub' | put fw /home/jonas/.ssh/authorized_keys
fw sh -c 'chown -R jonas: /home/jonas/.ssh; chmod 700 /home/jonas/.ssh'
is "the fingerprint is the one of fw" "$(fw ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub | cut -d' ' -f2)" \
    sh -c "$(declare -f on openbsd); nsenter -t ${PID[admin]} --net ssh-keyscan -t ed25519 10.10.10.1 2>/dev/null | ssh-keygen -lf - | cut -d' ' -f2"
has "before: a password is asked for" 'password' \
    jonas 'ssh -v -o StrictHostKeyChecking=accept-new -o PubkeyAuthentication=no -o NumberOfPasswordPrompts=0 10.10.10.1 2>&1 | grep "can continue"'
# The tests themselves come in as root, but only through the interface vio4
{ block 'PermitRootLogin no'; echo 'Match LocalAddress 10.0.2.15'; echo '    PermitRootLogin prohibit-password'; } | put fw /tmp/lines
fw sh -c 'grep -v "^PermitRootLogin" /etc/ssh/sshd_config > /tmp/rest; cat /tmp/rest /tmp/lines > /etc/ssh/sshd_config'
works "sshd accepts the lines" fw sshd -t
fw rcctl restart sshd > /dev/null
wait_for 20 fw true
is "1: login with the key" jonas jonas 'ssh -o BatchMode=yes 10.10.10.1 id -un'
has "2: without the key there is no question for a password" 'Permission denied \(publickey\)' \
    jonas 'ssh -o PubkeyAuthentication=no 10.10.10.1 </dev/null'
has "3: root is refused" 'Permission denied \(publickey\)' jonas 'ssh root@10.10.10.1 </dev/null'

echo "--- Part B: a certificate of your own"
openssl_on_web() { commands "$1" | sed "${2:-}" | on web sh -e > openssl.log 2>&1; }
openssl_on_web 'openssl s_server -accept 8443 -key schluessel.pem -cert zertifikat.pem -www' '/s_server/d'
on web sh -c 'echo "10.10.30.10 web.labor.example" >> /etc/hosts'
serve() {  # serve TEXT: starts the test server of the block with this text
    on web pkill -x openssl
    background web sh -c "exec $(commands "$1" | sed -n '/s_server/,$p')"
    wait_for 10 on web nc -z 127.0.0.1 8443
}
serve 'openssl s_server -accept 8443 -key schluessel.pem -cert zertifikat.pem -www'
call() { on web sh -c "$(commands "$1" | sed -n "/^curl/p" | sed -n "$2p") 2>&1 | tr -d '\0'"; }
has "call 1: unknown issuer" 'self-signed certificate' call 'curl https://web.labor.example:8443/' 1
has "call 2: trusted and the right name" 'Ciphers|Cipher' call 'curl https://web.labor.example:8443/' 2
has "call 3: wrong name" "no alternative certificate subject name matches" call 'curl https://web.labor.example:8443/' 3

echo "--- Part C: both sides show a certificate"
openssl_on_web 'subj /CN=Labor-CA'
openssl_on_web 'keyout falsch.key' '/^curl/d'
serve '-Verify 1 -verify_return_error'
has "call 1: without a certificate" 'certificate required' call 'keyout falsch.key' 1
has "call 2: jonas gets in" 'Subject: ?CN ?= ?jonas' call 'keyout falsch.key' 2
has "call 3: the forged one" 'unknown ca' call 'keyout falsch.key' 3
on web pkill -x openssl

echo "--- Part D: identify and be allowed"
block 'default_crl_days = 30' | put web /root/ca.cnf
issue() { openssl_on_web 'subj /CN=Labor-CA' "1,2d; s/jonas/$1/g"; }
issue buchhaltung; issue webshop
openssl_on_web 'echo 01 > crlnumber'
{ block 'map $ssl_client_s_dn $darf'; block 'listen 10.10.30.10:8444 ssl;'; } | put web /etc/nginx/conf.d/pdf.conf
to_nginx() { on web sh -c 'mkdir -p /etc/nginx/labor; cp zertifikat.pem schluessel.pem ca.pem ca.crl /etc/nginx/labor/; nginx -t && { nginx -s reload || nginx; }' > nginx.log 2>&1; sleep 1; }
pdf() { on web curl -s -o /dev/null -w '%{http_code}' --cacert zertifikat.pem ${1:+--cert $1.pem --key $1.key} https://web.labor.example:8444/; }
on web rm /etc/nginx/sites-enabled/default  # it wants IPv6, which not every host has
to_nginx
works "nginx accepts the file" on web nginx -t
results=$(table '| Anrufer | nur `ssl_verify_client on`' | tr -d '*')
six() {  # six COLUMN TEXT: the three callers against one column of the table in the chapter
    local caller name
    while IFS= read -r caller; do
        name=$(echo "$caller" | cut -d'|' -f1 | cut -d, -f1)
        is "$2: $name" "$(echo "$caller" | cut -d'|' -f"$1")" pdf "$(echo "$name" | sed 's/^ohne.*//')"
    done <<< "$results"
}
six 2 "without the list"
on web sed -i 's/# if (\$darf/if ($darf/' /etc/nginx/conf.d/pdf.conf
to_nginx
six 3 "with the list"
on web cp buchhaltung.pem gesperrt.pem; on web cp buchhaltung.key gesperrt.key
openssl_on_web 'revoke buchhaltung.pem'
to_nginx
is "the revoked certificate" 400 pdf buchhaltung
issue buchhaltung
is "a new one with the same name" 200 pdf buchhaltung

echo "--- Part F: which certificate is still valid in 60 days"
has "the one of part B is not" 'Certificate will expire' on web openssl x509 -checkend 5184000 -noout -in zertifikat.pem
has "the one of part C is" 'will not expire' on web openssl x509 -checkend 5184000 -noout -in jonas.pem

echo "--- httpd on OpenBSD"
for file in zertifikat.pem:web.crt schluessel.pem:private/web.key ca.pem:labor-ca.pem ca.crl:labor-ca.crl; do
    on web cat "${file%:*}" | put fw "/etc/ssl/${file#*:}"
done
{ echo 'server "web.labor.example" {'; echo 'listen on 10.10.30.1 tls port 8445'; block 'client ca   "/etc/ssl/labor-ca.pem"'
  echo 'location "*" { block return 200 }'; echo '}'; } | put fw /etc/httpd.conf
fw chmod 600 /etc/ssl/private/web.key
set_clock fw
works "httpd accepts the lines" fw httpd -n
fw rcctl -f start httpd > /dev/null
httpd() { on web curl -s -o /dev/null -w '%{http_code}' --cacert zertifikat.pem --resolve web.labor.example:8445:10.10.30.1 \
    ${1:+--cert $1.pem --key $1.key} https://web.labor.example:8445/; }
is "a valid certificate" 200 httpd jonas
is "no certificate" 000 httpd
is "a forged one" 000 httpd falsch
is "a revoked one" 000 httpd gesperrt
