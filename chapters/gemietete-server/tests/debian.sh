# Proves: cloud-init accepts the file for the first start and finds a mistyped name, the firewall in
#   it loads, only port 22 is open, and only root reaches the metadata service.
# Not covered: a real first start (cloud-init needs systemd for it), a cloud provider.

machine miete vmbr30 10.10.30.40/24
machine admin vmbr30 10.10.30.11/24

echo "--- The file for the first start"
block '#cloud-config' > user-data
put miete /tmp/user-data < user-data
has "valid" 'Valid schema' on miete cloud-init schema --config-file /tmp/user-data
sed 's/^ssh_pwauth:/ssh_pwauthh:/' user-data | put miete /tmp/typo
has "a mistyped name is found" 'ssh_pwauthh: Additional properties are not allowed' on miete cloud-init schema --config-file /tmp/typo
part() { python3 -c 'import sys, yaml; print(next(f["content"] for f in yaml.safe_load(open("user-data"))["write_files"] if f["path"] == sys.argv[1]))' "$1"; }
part /etc/nftables.conf | put miete /etc/nftables.conf
part /etc/ssh/sshd_config.d/10-miete.conf | put miete /etc/ssh/sshd_config.d/10-miete.conf

echo "--- Firewall and access"
works "the rules load" on miete nft -f /etc/nftables.conf
on miete sh -c 'mkdir -p /run/sshd; ssh-keygen -A > /dev/null'
has "root can't log in" '^permitrootlogin no' on miete sshd -T
sshd_on miete
listen miete 80
is "only SSH is open" "22 open, 80 filtered" ports admin 10.10.30.40 22,80
on miete pkill -f http.server; sleep 1

echo "--- Metadata service"
commands 'ip address add 169.254.169.254' | grep -v '^\(curl\|su\)' | on miete sh > /dev/null 2>&1 &
wait_for 10 on miete nc -z 169.254.169.254 80
is "root gets the answer" geheim on miete $(commands 'ip address add 169.254.169.254' | grep '^curl')
is "nobody else does" 7 on miete sh -c "$(commands 'ip address add 169.254.169.254' | grep '^su')"
