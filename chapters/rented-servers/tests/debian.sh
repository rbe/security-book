# Proves: cloud-init accepts the file for the first start and finds a mistyped name, the firewall in
#   it loads, only port 22 is open and only for the office, the way out is closed except for updates,
#   names and time, and neither other users nor containers reach the metadata service.
# Not covered: a real first start (cloud-init needs systemd for it), a cloud provider.

machine rental vmbr30 10.10.30.40/24 10.10.30.12
machine admin vmbr30 10.10.30.11/24
machine provider vmbr30 10.10.30.12/24
machine container vmbr20 10.10.20.2/24 10.10.20.1
cable rental ens19 vmbr20 10.10.20.1/24
on rental sysctl -qw net.ipv4.ip_forward=1
on provider ip route add 10.10.20.0/24 via 10.10.30.40
on provider ip addr add 203.0.113.9/32 dev lo

echo "--- The file for the first start"
block '#cloud-config' > user-data
put rental /tmp/user-data < user-data
has "valid" 'Valid schema' on rental cloud-init schema --config-file /tmp/user-data
sed 's/^ssh_pwauth:/ssh_pwauthh:/' user-data | put rental /tmp/typo
has "a mistyped name is found" 'ssh_pwauthh: Additional properties are not allowed' on rental cloud-init schema --config-file /tmp/typo
part() { python3 -c 'import sys, yaml; print(next(f["content"] for f in yaml.safe_load(open("user-data"))["write_files"] if f["path"] == sys.argv[1]))' "$1"; }
part /etc/nftables.conf | sed 's/203\.0\.113\.5/10.10.30.11/' | put rental /etc/nftables.conf
part /etc/ssh/sshd_config.d/10-rental.conf | put rental /etc/ssh/sshd_config.d/10-rental.conf

echo "--- Firewall and access"
on provider sh -c 'mkdir -p /srv/www && echo secret > /srv/www/user-data'
for port in 25 80 443; do background provider python3 -m http.server --directory /srv/www $port; done
background provider nc -klu 203.0.113.9 53
wait_for 10 on provider nc -z 127.0.0.1 443
visit() { on "$1" setpriv --reuid "$2" --regid nogroup --clear-groups curl -s -o /dev/null -m 3 -w '%{http_code}\n' "http://$3/"; }
is "without the rules, a service gets out everywhere" 200 visit rental nobody 203.0.113.9:80
works "the rules load" on rental nft -f /etc/nftables.conf
on rental sh -c 'mkdir -p /run/sshd; ssh-keygen -A > /dev/null'
has "root can't log in" '^permitrootlogin no' on rental sshd -T
sshd_on rental
listen rental 80
is "only SSH is open for the office" "22 open, 80 filtered" ports admin 10.10.30.40 22,80
is "nothing for anybody else" "22 filtered, 80 filtered" ports provider 10.10.30.40 22,80
on rental pkill -f http.server; sleep 1
is "updates: root gets out" 200 visit rental root 203.0.113.9:443
is "updates: _apt gets out" 200 visit rental _apt 203.0.113.9:80
is "a service does not" 000 visit rental nobody 203.0.113.9:443
is "root does not get to other ports" 000 visit rental root 203.0.113.9:25
works "a service may ask for names" on rental setpriv --reuid nobody --regid nogroup --clear-groups sh -c 'echo x | nc -u -w 1 203.0.113.9 53'

echo "--- Metadata service on the server itself"
commands 'ip address add 169.254.169.254' | grep -v '^\(curl\|su\)' | on rental sh > /dev/null 2>&1 &
wait_for 10 on rental nc -z 169.254.169.254 80
is "root gets the answer" secret on rental $(commands 'ip address add 169.254.169.254' | grep '^curl')
is "nobody else does" 7 on rental sh -c "$(commands 'ip address add 169.254.169.254' | grep '^su')"

echo "--- Metadata service at the provider, asked by a container"
on rental ip address delete 169.254.169.254/32 dev lo
on provider ip address add 169.254.169.254/32 dev lo
on rental ip route add 169.254.169.254 via 10.10.30.12
is "root gets the answer from there too" secret on rental curl -s -m 3 http://169.254.169.254/user-data
is "a container is refused" 000 visit container root 169.254.169.254
is "but reaches other addresses" 200 visit container root 203.0.113.9:80
on rental nft flush chain inet host forward
is "counter-check: without the second rule it gets the answer" secret on container curl -s -m 3 http://169.254.169.254/user-data
