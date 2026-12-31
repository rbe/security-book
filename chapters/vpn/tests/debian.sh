# Proves: the boxes for nftables: rules 7, 8 and 19, the line against hanging pages, opening and
#   closing the maintenance door while someone is connected.
# Not covered: WireGuard itself under Linux: a cable with the name wg0 stands for the tunnel.

start_linux_fw
cable fw wg0 vmbr40 10.10.40.1/24
on fw ip addr add 10.10.41.1/24 dev wg0
machine remote vmbr40 10.10.40.2/24 10.10.40.1
on remote ip addr add 10.10.41.2/24 dev ens18
try() { on remote nc -z -w 2 -s "$1" 10.10.30.10 "$2" 2>/dev/null && echo open || echo closed; }

nft_lab > ruleset
block 'iifname $guest udp dport 51820 accept' | nft_add last input
block 'ip saddr 10.10.40.0/24 ip daddr $web' | nft_add last forward
echo '    iifname "wg0" ip saddr 10.10.41.0/24 jump maintenance' | nft_add last forward
echo '  chain maintenance { }' | nft_add table forward
block 'ip daddr 10.10.40.1 meta l4proto { tcp, udp } th dport 53 accept' | nft_add last input
nft_rules "the lines of the boxes"

echo "--- The tunnel"
listen fw 53
is "the laptop reaches the name server on fw (rule 19)" open sh -c "nsenter -t ${PID[remote]} --net nc -z -w 2 -s 10.10.40.2 10.10.40.1 53 2>/dev/null && echo open || echo closed"
is "not at its address in the DMZ" closed sh -c "nsenter -t ${PID[remote]} --net nc -z -w 2 -s 10.10.40.2 10.10.30.1 53 2>/dev/null && echo open || echo closed"
is "the laptop reaches SSH on web (rule 8)" open try 10.10.40.2 22
is "and nothing else there" closed try 10.10.40.2 3000
background fw sh -c 'nc -u -l 51820 > /root/udp'
sleep 1
for name in web guest; do on $name sh -c "echo $name | nc -u -w 1 \$(ip route | awk '/default/ { print \$3 }') 51820"; done
is "only guest reaches the port of WireGuard (rule 7)" guest on fw cat /root/udp

echo "--- Hanging pages"
size() {
    on remote timeout 8 tcpdump -lnc 1 -i ens18 'tcp[tcpflags] & tcp-syn != 0 and src 10.10.30.10' 2>/dev/null | grep -o 'mss [0-9]*' &
    sleep 2; try 10.10.40.2 22 > /dev/null; wait $!
}
is "before" "mss 1460" size
block 'maxseg size set 1360' | nft_add first forward
nft_rules "the line against it"
is "after" "mss 1360" size

echo "--- The maintenance door"
echo_on web 22
commands 'nft flush chain inet fw maintenance' > door.sh
is "closed" closed try 10.10.41.2 22
on fw sh -c "$(sed -n 1p door.sh)"
is "open" open try 10.10.41.2 22
session remote 10.10.30.10 22 door.log 10.10.41.2
sleep 2
on fw sh -c "$(sed -n 2p door.sh)"
is "after closing, the open connection goes on" some answers door.log
on fw sh -c "$(sed -n 3p door.sh)" > /dev/null 2>&1
is "without its state it ends" none answers door.log
is "and the door is closed" closed try 10.10.41.2 22
