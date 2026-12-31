# Proves: the commands for Linux with the services of the office server, "refused" against "timed
#   out", the door on port 8000, also on loopback only.
# Not covered here: Windows and macOS (own files), a phone as the second device.

start_office
sshd_on server
samba_on server
postgres_on server

echo "--- Four questions"
has "addresses" 'ens18.* UP .*192.168.10.10/24' on server sh -c "$(commands 'ip -br addr' | head -1)"
has "routes" '^default via 192.168.10.1 dev ens18' on server sh -c "$(commands '192.168.10.0/24 dev ens18 proto kernel')"
has "the way to a neighbour" '^192.168.10.10 dev ens18 src 192.168.10.20' on jonas ip route get 192.168.10.10
has "the way outside" '^192.0.2.10 via 192.168.10.1 dev ens18' on jonas ip route get 192.0.2.10
on server sh -c "$(commands 'ss -tulpn')" > listening
has "SSH listens" ':22 .*sshd' cat listening
has "the file share listens" ':445 .*smbd' cat listening
has "the forgotten database listens on all addresses" '0.0.0.0:5432 .*postgres' cat listening

echo "--- One port from outside"
on server nft -f - <<< 'table inet t { chain i { type filter hook input priority 0; tcp dport 443 drop; }; }'
has "nobody listens" "$(block '192.168.10.10 8080' | tail -1 | sed 's/[()]/\\&/g')" on jonas sh -c "$(commands '192.168.10.10 8080')"
has "a firewall drops" 'port 443 \(tcp\) timed out: Operation now in progress' on jonas nc -vz -w 3 192.168.10.10 443

has "an ordinary user finds the package of a program" '^openssh-server: /usr/sbin/sshd$' \
    on server setpriv --reuid nobody --regid nogroup --clear-groups \
    sh -c "PATH=/usr/bin:/bin; $(grep -o '`dpkg -S [^`]*`' "$(chapter)" | tr -d '`')"

echo "--- Exercise: a door of your own"
background mira sh -c "$(commands 'nc -l 8000') > /root/door"
wait_for 5 on mira sh -c 'ss -tln | grep -q :8000'
on jonas timeout 3 curl -s http://192.168.10.21:8000 > /dev/null
has "the browser introduces itself" '^GET / HTTP/1.1' on mira cat /root/door
background mira sh -c "$(commands 'nc -l 127.0.0.1 8000') > /root/door2"
wait_for 5 on mira sh -c 'ss -tln | grep -q 127.0.0.1:8000'
has "loopback only: refused from outside" 'Connection refused' on jonas nc -vz -w 3 192.168.10.21 8000
works "loopback only: open on the computer itself" on mira nc -z 127.0.0.1 8000
