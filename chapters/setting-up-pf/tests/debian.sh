# Proves: the boxes for nftables with fw as a Debian machine: every field of the proof table, false
#   senders, the lifeline, translation and publishing, the way out with the proof table, guests, IPv6.
# Not covered: Alpine, rule 20 over two weeks, a real internet line. IPv6 is only checked where the
#   kernel of the container has it.

start_linux_fw
on internet ip addr add 203.0.113.9/24 dev ens18
on internet ip addr add 192.168.7.7/24 dev ens18
on fw ip route add default via 198.51.100.1
listen internet 25 53 443 993 8443
listen web 80

echo "--- The whole rule set"
nft_lab > ruleset
nft_rules "the rule set of the chapter"
proof_table
for from in admin guest web; do
    works "$from pings fw (rule 2)" on $from sh -c 'ping -c 1 -W 5 $(ip route | awk "/default/ { print \$3 }")'
done
on guest ip addr add 10.10.10.99/32 dev ens18
knock() { on fw timeout 8 tcpdump -Qout -lni ens20 "src $1" 2>/dev/null | grep -c Flags & sleep 2; on "$2" nc -z -w 1 -s "$1" 10.10.30.10 3000; wait $!; }
is "a false sender does not get through" 0 knock 10.10.10.99 guest
sed 's/^    fib saddr/    #&/; s/ip saddr 10.10.20.0\/24 //' ruleset > lines
on fw nft -f - < lines
has "without the lines against it, it does" '^[1-9]' knock 10.10.10.99 guest

echo "--- Lifeline"
nft_rules "the rule set of the chapter again"
on fw sh -c "$(commands 'sleep 120; nft -f /etc/nftables.good' | sed 's/sleep 120/sleep 15/; $d') >/dev/null 2>&1"
sed '/# (1)/,+1d' ruleset | on fw nft -f -
prove admin fw 10.10.10.1 22 filtered
sleep 15
prove admin fw 10.10.10.1 22 open

echo "--- Translation, impossible addresses, the way out"
block 'oifname $outside masquerade' | nft_add table forward
block 'iifname $outside ct status dnat accept' | nft_add last forward
block 'set private {' | nft_add table arrival
echo '    iifname $outside ip saddr @private drop' | nft_add last arrival
block 'ip daddr 10.10.10.1 meta l4proto { tcp, udp } th dport 53' | nft_add last input
block 'log prefix "outgoing: " accept' | nft_add last forward
nft_rules "all lines of the boxes"
prove admin mail 198.51.100.1 25 open
sed -i '/outgoing: /d' ruleset
nft_rules "the lines without rule 20"
background fw python3 -m http.server --directory /var/empty 53
wait_for 10 on fw nc -z 127.0.0.1 53
prove admin fw 10.10.10.1 53 open
while IFS='|' read -r from to port state; do
    case $to in
        web) address=10.10.30.10 ;;
        *DNS*) address=203.0.113.9 ;;
        *) address=198.51.100.1 ;;
    esac
    [ "$from" = web ] || prove "$from" "$to" $address "$port" "$state"
done < <(table '| From | To | Port | Expected |')
block 'udp sport 68 udp dport 67' | nft_add last input
block 'iifname $guest oifname $outside tcp dport' | nft_add last forward
nft_rules "the lines for guests"
prove guest internet 203.0.113.9 443 open
prove guest internet 203.0.113.9 25 filtered
prove guest admin 10.10.10.10 22 filtered
background fw python3 -m http.server --bind 10.10.20.1 --directory /var/empty 5353
prove guest fw 10.10.20.1 53 open
prove guest fw 10.10.20.1 5353 filtered
on internet timeout 10 tcpdump -ni ens18 -c 1 'tcp dst port 443' > nat.log 2>/dev/null &
sleep 2; ports admin 203.0.113.9 443 > /dev/null; wait $!
has "the internet sees only the address of fw" 'IP 198.51.100.2\.' cat nat.log
prove internet web 198.51.100.2 80 open
fails "a private address from outside is refused" on internet nc -z -w 2 -s 192.168.7.7 198.51.100.2 80
grep -v 'ct status dnat' ruleset | on fw nft -f -
prove internet "web, without the line in forward" 198.51.100.2 80 filtered

if [ -d /proc/sys/net/ipv6 ]; then
    echo "--- IPv6"
    for pair in "fw ens18 10 1" "fw ens19 20 1" "fw ens20 30 1" "admin ens18 10 10" "guest ens18 20 10" "web ens18 30 10"; do
        # shellcheck disable=SC2086
        set -- $pair
        on "$1" sysctl -qw "net.ipv6.conf.$2.disable_ipv6=0"
        on "$1" ip addr add "fd10:10:$3::$4/64" dev "$2" nodad
        [ "$1" = fw ] || on "$1" ip -6 route add default via "fd10:10:$3::1"
        [ "$4" = 1 ] || background "$1" sh -c 'for port in 22 3000; do python3 -m http.server --bind "$1" --directory /var/empty $port & done; wait' sh "fd10:10:$3::$4"
    done
    on fw sysctl -qw net.ipv6.conf.all.forwarding=1
    background fw python3 -m http.server --bind fd10:10:10::1 --directory /var/empty 22
    block 'nd-neighbor-solicit, nd-neighbor-advert } accept' > /dev/null
    block '# arrival' | nft_add first arrival
    block 'nd-neighbor-advert, echo-request' | nft_add last input
    block 'ip6 saddr fd10:10:20::/64' | nft_add last forward
    nft_rules "the rules for IPv6"
    six() {  # six FROM TO ADDRESS STATE22 STATE3000
        is "IPv6: $1 to $2: $4, $5" "22 $4, 3000 $5" ports6 "$1" "$3"
    }
    ports6() { on "$1" nmap -6 -n -Pn -sS -oG - -p 22,3000 "$2" | sed -n 's/.*Ports: //p' | sed 's/\t.*//; s/, /\n/g' | awk -F/ '{ printf "%s%s %s", (NR > 1 ? ", " : ""), $1, $2 }'; }
    sleep 2
    six admin web fd10:10:30::10 open open
    six guest web fd10:10:30::10 filtered open
    six guest admin fd10:10:10::10 filtered filtered
    six web admin fd10:10:10::10 filtered filtered
    six admin fw fd10:10:10::1 open filtered
    six guest fw fd10:10:20::1 filtered filtered
    works "IPv6: web pings fw (rule 2)" on web ping -6 -c 1 -W 5 fd10:10:30::1
else
    echo "      This kernel has no IPv6: the rules for it are not checked"
fi
