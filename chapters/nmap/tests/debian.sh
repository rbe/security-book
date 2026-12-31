# Proves: every scan of the chapter in a copy of the office network, and the comparison with ndiff.
# The part about IPv6 needs a kernel that has IPv6.
# Not covered: makers behind hardware addresses, printers and other sensitive devices.

start_office
sshd_on server
samba_on server
postgres_on server
for name in router drucker; do listen $name 80; done
scan() { on jonas sh -c "$(commands "$1" | sed 's/^nmap/nmap -n/')"; }
fields() { scan "$1" | awk '$1 ~ /^[0-9]+\// { print $1, $2, $4, $5 }' | sed 's/ $//'; }

echo "--- Steps 1 and 2"
scan 'nmap -sn 192.168.10.0/24' > discovery
is "devices that answer" 6 grep -c 'Host is up' discovery
is "the list of targets sends nothing, it only counts" 16 sh -c "nmap -sL -n 192.168.10.0/28 | grep -c '^Nmap scan report'"
is "SYN scan with reasons" "22/tcp open syn-ack ttl
80/tcp closed reset ttl
443/tcp closed reset ttl
445/tcp open syn-ack ttl" fields 'nmap -sS --reason'
has "without root nmap uses the connect scan" 'Connect Scan' \
    on jonas setpriv --reuid nobody --regid nogroup --clear-groups nmap -v -n -Pn -p 22 192.168.10.10
is "UDP: closed ports say so" "53/udp closed port-unreach ttl
161/udp closed port-unreach ttl" fields 'nmap -sU --reason'
on server nft -f - <<< 'table inet t { chain i { type filter hook input priority 0; udp dport 161 drop; }; }'
is "UDP: silence is open|filtered" "53/udp closed port-unreach ttl
161/udp open|filtered no-response" \
    fields 'nmap -sU --reason'
on server nft flush ruleset

echo "--- Steps 3 and 4"
scan 'nmap -sV -p 22,445,5432' > versions
has "version of SSH" '22/tcp +open +ssh +OpenSSH 10' cat versions
has "version of Samba" '445/tcp +open +netbios-ssn +Samba smbd 4' cat versions
has "version of the database" '5432/tcp +open +postgresql +PostgreSQL DB 9.6.0 or later' cat versions
is "the versions of SMB" "2:0:2 2:1:0 3:0:0 3:0:2 3:1:1" \
    sh -c "echo $(scan 'nmap --script smb-protocols' | grep -o '[23]:[0-9]:[0-9]' | xargs)"
has "help for a script" 'ssl-enum-ciphers' on jonas sh -c "$(commands 'script-help ssl-enum-ciphers')"

echo "--- IPv6"
if [ -d /proc/sys/net/ipv6 ]; then
    for pair in router=1 server=10 jonas=20 drucker=50; do
        on ${pair%=*} ip addr add 2001:db8:10::${pair#*=}/64 dev ens18 nodad
    done
    on server nft -f - <<< 'table ip t { chain i { type filter hook input priority 0; tcp dport 445 drop; }; }'
    wait_for 10 on jonas ping -c 1 -W 1 2001:db8:10::10
    on jonas sh -c "$(commands 'ip -6 neigh')" > neighbors
    works "everybody in the network answers" sh -c "[ \$(grep '^fe80::.* lladdr ' neighbors | awk '{ print \$5 }' | sort -u | wc -l) -ge 5 ]"
    compare=$(commands 'nmap -6 --reason' | sed 's/^nmap/nmap -n/')
    is "IPv4 is blocked, IPv6 is not" "$(block 'nmap -6 --reason' | grep '^[0-9]')" on jonas sh -c "{ $compare
        } | grep '^[0-9]'"
    on server nft flush ruleset
else
    echo "SKIPPED: this kernel has no IPv6, so the section about IPv6 was not tested"
fi

echo "--- From the scan to the inventory"
on jonas sh -c "$(commands 'nmap -sS -sV -oA' | sed 's/2026-12-25/2026-11-25/; s/nmap/nmap -n -F/')" > /dev/null
is "-oA writes three files" 3 on jonas sh -c 'ls inventory-2026-11-25.* | wc -l'
on server sh -c 'pkill -x postgres; pkill postgres'
sleep 2
on jonas sh -c "$(commands 'nmap -sS -sV -oA' | sed 's/nmap/nmap -n -F/')" > /dev/null
has "ndiff shows the switched-off database" '^-5432/tcp +open +postgresql' on jonas sh -c "$(commands 'ndiff')"
