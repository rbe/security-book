# Proves: the boxes for nftables: the commands for states, blocking an address, the list is empty
#   after loading, the limit for connections, a chain of its own, a file with a mistake changes nothing.
# Not covered: the lines in the log (the kernel only writes them for its own network), Alpine,
#   keepalived and conntrackd.

start_linux_fw
listen web 443
nft_lab > ruleset
nft_rules "the rule set of the chapter"
try() { on "$1" nc -z -w 2 "$2" "$3" 2>/dev/null && echo open || echo closed; }

echo "--- States"
echo_on web 3000
session gast 10.10.30.10 3000 gast.log
sleep 2
is "the connection of gast answers" some answers gast.log
has "conntrack shows it" 'src=10.10.20.10 dst=10.10.30.10 .*dport=3000' on fw conntrack -L -s 10.10.20.10
has "conntrack counts it" '^[1-9]' on fw conntrack -C
commands 'conntrack -D -s 10.10.20.10' > block.sh
on fw sh -c "$(sed -n 1p block.sh)"
is "the blocked address gets no answer, even in an open connection" none answers gast.log
on fw sh -c "$(sed 1d block.sh)" > /dev/null 2>&1
is "its states are gone" "" on fw sh -c 'conntrack -L -s 10.10.20.10 2>/dev/null'
is "and no new connection" closed try gast 10.10.30.10 3000
nft_rules "the same file again"
is "after loading, the address is free again" open try gast 10.10.30.10 3000

echo "--- Blocking addresses"
commands 'nft list set inet fw gesperrt' > list.sh
on fw sh -c "$(sed -n 1p list.sh)"
has "the address is on the list" '203.0.113.7' on fw sh -c "$(sed -n 2p list.sh)"
on fw sh -c "$(sed -n 3p list.sh)"
is "and gone after deleting" 0 on fw sh -c 'nft list set inet fw gesperrt | grep -c 203.0.113.7'

echo "--- A chain of its own"
block 'chain gastnetz { }' | nft_add table forward
block 'iifname $gast jump gastnetz' | nft_add last forward
nft_rules "the rule set with the chain"
is "empty chain: closed" closed try gast 10.10.30.10 443
block 'flush chain inet fw gastnetz' | put fw /etc/nftables.gastnetz
for round in 1 2; do works "loading the file of the chain, time $round" on fw sh -c "$(commands 'nft -c -f /etc/nftables.gastnetz')"; done
is "loaded twice, there is one rule" 1 on fw sh -c 'nft list chain inet fw gastnetz | grep -c accept'
is "now it is open" open try gast 10.10.30.10 443

echo "--- Limit for connections"
block 'set rateversuche {' | nft_add table ankunft
block 'ip saddr @rateversuche drop' | nft_add last ankunft
block 'add @zaehler { ip saddr limit rate over 5/minute }' | nft_add first input
nft_rules "the rule set with the limit"
is "the sixth attempt is refused, and all after it" "open open open open open closed closed closed" \
    sh -c 'cat | xargs' < <(for i in 1 2 3 4 5 6 7 8; do try admin 10.10.10.1 22; done)
is "the address can't reach web either" closed try admin 10.10.30.10 22
has "it is on the list for a day" '10.10.10.10 (timeout 1d )?expires 23h' on fw nft list set inet fw rateversuche

echo "--- Back"
on fw nft flush set inet fw rateversuche
{ cat ruleset; echo mistake; } | put fw /etc/nftables.kaputt
fails "a file with a mistake is refused" on fw nft -f /etc/nftables.kaputt
is "the old rules are still there" "open closed" sh -c 'cat | xargs' < <(try gast 10.10.30.10 3000; try gast 10.10.30.10 22)
