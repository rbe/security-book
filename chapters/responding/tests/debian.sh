# Proves: the boxes for nftables: containing web, the connections saved before they end, and the
#   "emergency" rule set that ends every connection except the ones of the administration.
# Not covered: Alpine.

start_linux_fw
cable fw ens22 vmbr50 10.10.50.1/24
machine loghost vmbr50 10.10.50.20/24 10.10.50.1
listen loghost 22
try() { on "$1" nc -z -w 2 "$2" "$3" 2>/dev/null && echo open || echo closed; }

nft_lab > ruleset
nft_rules "the rule set of the lab"
echo_on web 3000
echo_on fw 22

echo "--- Containing"
session admin 10.10.30.10 3000 admin.log
sleep 2
is "admin works on web" some answers admin.log
commands 'nft insert rule inet fw forward ip daddr 10.10.30.10 drop' > contain.sh
# The list alone at first, then the rest of the block
on fw sh -c "$(sed '/^nft insert/,$d' contain.sh)"
has "the rule set is saved" 'set blocked' on fw cat /var/incident/ruleset.txt
on web timeout 8 tcpdump -lnc 1 -i ens18 'tcp[tcpflags] == tcp-syn and dst port 22' > way.log 2>/dev/null &
sleep 2; try admin 10.10.30.10 22 > /dev/null; wait $!
has "the list alone leaves the way to web open" 'Flags \[S\]' cat way.log
on fw sh -c "cd /var/incident; $(sed -n '/^nft insert/,$p' contain.sh)" > /dev/null 2>&1
has "the open connection was saved before it ended" 'src=10.10.10.10 dst=10.10.30.10 .*dport=3000' on fw cat /var/incident/states.txt
is "the open connection gets no answer" none answers admin.log
is "no new connection to web" closed try admin 10.10.30.10 22
is "none from web" closed try web 10.10.10.10 22

echo "--- The rule set for the emergency"
nft_rules "the rule set of the lab again"
session guest 10.10.30.10 3000 guest.log
session admin 10.10.10.1 22 fw.log
sleep 2
is "guest works on web" some answers guest.log
is "admin works on fw" some answers fw.log
block 'ip saddr 10.10.50.20 ct state established accept' | put fw /etc/nftables.emergency
works "nftables loads it, as printed" on fw sh -c "nft -c -f /etc/nftables.emergency && $(commands 'conntrack -L > /var/incident/states-all.txt' | tr '\n' ';')"
has "the connection of guest is saved" 'src=10.10.20.10 dst=10.10.30.10 .*dport=3000' on fw cat /var/incident/states-all.txt
is "the connection of guest ends without conntrack" none answers guest.log
is "a new one doesn't start" closed try guest 10.10.30.10 3000
is "admin still reaches fw" open try admin 10.10.10.1 22
is "and loghost" open try admin 10.10.50.20 22
is "but no longer web" closed try admin 10.10.30.10 22
is "loghost can't start a connection to admin" closed try loghost 10.10.10.10 22
is "nor to fw" closed try loghost 10.10.50.1 22
