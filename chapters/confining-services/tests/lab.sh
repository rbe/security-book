# Proves: nginx behind the fence with its grades and error messages, the table about containers, the
#   Juice Shop as a service, the table about containers and host firewalls with Docker and Podman,
#   what "flush ruleset" breaks, and processes with pledge on OpenBSD.
# Not covered: automatic updates of images, the firewall of Proxmox VE, OpenRC.

start_debian
start_fw
machine gast vmbr30 10.10.30.99/24
fence=/etc/systemd/system/nginx.service.d/zaun.conf
status() { on "${2:-server}" curl -s -m 5 -o /dev/null -w '%{http_code}' "http://$1"; }
as_jonas() { on server su - jonas -c "export XDG_RUNTIME_DIR=/run/user/1000; $1"; }
on server loginctl enable-linger jonas

echo "--- OpenBSD"
processes() { fw sh -c "$(commands 'ps -ax -o stat,command')"; }
has "some processes have pledge" '^[^ ]*p' processes
has "init has none" '^[^p ]+ +/sbin/init' processes
has "sshd that waits has none" '^[^p ]+ +sshd: /usr/sbin/sshd \[listener\]' processes

echo "--- nginx behind the fence"
grade() { on server sh -c "$(commands 'systemd-analyze security nginx')" | sed -n 's/.*nginx.service: \([0-9.]* [A-Z]*\).*/\1/p'; }
restart() { on server sh -c 'systemctl daemon-reload; systemctl reset-failed nginx; systemctl restart nginx'; }
restart
is "grade before" "9.6 UNSAFE" grade
block 'MemoryDenyWriteExecute=yes' | put server $fence
works "nginx starts" restart
is "the page" 200 on server sh -c "$(commands 'curl -s -o /dev/null -w' | tail -1)"
is "grade after" "3.8 OK" grade
works "nginx reads its files again" on server systemctl reload nginx
on server sh -c "$(commands 'systemd-run --quiet --pipe --wait')" > probe 2>&1
has "behind the fence: /etc" 'Read-only file system' cat probe
has "behind the fence: the logs" '^geht$' cat probe
journal() { on server journalctl -u nginx -n 30 --no-pager -o cat; }
on server sed -i 's/^CapabilityBoundingSet=.*/CapabilityBoundingSet=/' $fence
fails "without any capability nginx does not start" restart
has "the printed message" "$(block 'open() "/var/log/nginx/error.log" failed' | sed 's/[().]/\\&/g')" journal
block 'MemoryDenyWriteExecute=yes' | sed 's/AF_INET AF_INET6 //' | put server $fence
fails "without the address families neither" restart
has "the message of the solution" 'socket\(\) 0.0.0.0:80 failed \(97: Address family not supported by protocol\)' journal
on server rm $fence
restart
on server systemctl stop nginx

echo "--- Containers"
image docker.io/library/alpine:3.23
probe='id -u; touch /bin/x 2>&1 && echo geht; touch /tmp/x && echo geht; chown 5 /tmp/x 2>&1 && echo geht; grep CapEff /proc/1/status'
as_jonas "podman run --rm docker.io/library/alpine:3.23 sh -c '$probe'" > open 2>/dev/null
tight=$(commands 'podman run --rm --read-only')
as_jonas "${tight%id -u}sh -c '$probe'" > tight 2>/dev/null
is "preset: root, everything works, eleven capabilities" "0 geht geht geht CapEff: 00000000800405fb" sh -c 'tr "\t" " " < open | xargs'
is "tight: user" 1000 head -1 tight
has "tight: /bin" 'Read-only file system' cat tight
has "tight: change the owner" 'Operation not permitted' cat tight
has "tight: no capabilities" '^CapEff:[[:space:]]+0+$' cat tight
owner() { on server ps -o user= -C sleep; }
as_jonas 'podman run -d --name s docker.io/library/alpine:3.23 sleep 300' > /dev/null 2>&1
is "started by jonas: the process belongs to jonas" jonas owner
as_jonas 'podman rm -f -t 0 s' > /dev/null 2>&1
on server podman run -d --name s docker.io/library/alpine:3.23 sleep 300 > /dev/null
is "started by root: it belongs to root" root owner
on server podman rm -f -t 0 s > /dev/null
is "a secret" geheim as_jonas 'printf geheim > datei; podman secret create db datei > /dev/null
    podman run --rm --secret db docker.io/library/alpine:3.23 cat /run/secrets/db 2>/dev/null'

echo "--- The Juice Shop as a service"
image docker.io/bkimminich/juice-shop:latest
unit=/home/jonas/.config/containers/systemd/juice.container
juice() {
    on server chown -R jonas: /home/jonas/.config
    as_jonas 'systemctl --user daemon-reload; systemctl --user restart juice'
}
block 'Description=Juice Shop' | put server $unit
juice
wait_for 240 on gast curl -sf -m 5 -o /dev/null http://10.10.30.10:3000
is "it answers" 200 status 10.10.30.10:3000 gast
is "it has no capabilities" "[]" \
    as_jonas "$(grep -o "podman inspect systemd-juice --format '[^']*'" "$BOOK/chapters/$LABEL/content/$LABEL.md")"
block 'Description=Juice Shop' | sed 's/^# ReadOnly=true.*/ReadOnly=true/' | put server $unit
juice
refused() { on server sh -c "journalctl -q --no-pager -o cat _UID=1000 | grep -m1 -i -E 'EROFS|read-only file system'"; }
works "with ReadOnly=true it cannot write its log" wait_for 120 refused
fails "and does not answer" status 10.10.30.10:3000 gast
as_jonas 'systemctl --user stop juice'

echo "--- Containers and the host firewall"
image docker.io/library/nginx:alpine
on server sh -c 'systemctl start docker; docker load -q -i /tmp/image.tar; docker tag docker.io/library/nginx:alpine nginx:alpine' > /dev/null 2>&1
on server sh -c 'docker run -d --name docker -p 8082:80 nginx:alpine; podman run -d --name podman -p 8081:80 docker.io/library/nginx:alpine' > /dev/null
as_jonas 'podman run -d --name rootless -p 8083:80 docker.io/library/nginx:alpine' > /dev/null 2>&1
wait_for 60 on server curl -sf -o /dev/null http://127.0.0.1:8083
reached() { [ "$(status "10.10.30.10:$1" gast)" = 200 ] && echo erreichbar || echo gesperrt; }
column() {  # column NUMBER TEXT: all three containers against one column of the table
    local row started port
    while IFS= read -r row; do
        started=${row%%|*}
        case $started in Docker) port=8082 ;; *root) port=8081 ;; *) port=8083 ;; esac
        is "$2: $started" "$(echo "$row" | cut -d'|' -f"$1")" reached $port
    done < <(table '| Gestartet mit | ohne Firewall |' | tr -d '*')
}
column 2 "no firewall"
on server sh -c 'ufw default deny incoming; ufw allow 22/tcp; ufw --force enable' > /dev/null
column 3 "ufw"
on server ufw --force disable > /dev/null
# SSH stays open for the tests. "flush ruleset" comes later
block 'type filter hook forward priority 0; policy drop' hardening-servers |
    sed -e '/^flush ruleset/d' -e '/type filter hook input/a tcp dport 22 accept' | put server /tmp/rules.nft
works "the rule set of chapter hardening-servers" on server nft -f /tmp/rules.nft
column 4 "rule set"
on server nft insert rule inet filter input tcp dport 8083 accept
is "jonas: open the published port in input" erreichbar reached 8083
on server nft insert rule inet filter forward tcp dport 80 accept
is "root: without the line for answers it stays closed" gesperrt reached 8081
on server nft insert rule inet filter forward ct state established,related accept
is "root: open the port of the container in forward" erreichbar reached 8081
is "Docker: the same" erreichbar reached 8082
on server nft flush ruleset
is "flush ruleset: the container of root is gone" gesperrt reached 8081
is "although nmap says open" "8081 open" ports gast 10.10.30.10 8081
is "the one of jonas is not affected" erreichbar reached 8083
on server podman network reload --all > /dev/null
is "podman network reload brings it back" erreichbar reached 8081
