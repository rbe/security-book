# Proves: the rule set and every field of the proof table, the lifeline, parts B to D of the
#   exercise, the rules for the way into the internet, the guest network with its trap, dhcpd behind
#   closed rules, the file for PPPoE is accepted, IPv6, validation and blocking in unbound.
# Not covered: a real internet line, a PPPoE partner, an address by DHCP for fw itself, dynamic DNS, ntpd,
#   cron, dnssec.works, a filtering DNS provider, an access point.

start_lab
for name in admin guest web; do listen $name 22 3000; done

echo "--- The matrix becomes the rule set"
lab_rules | rules "the rule set of the chapter"
proof_table
for from in admin guest web; do
    works "$from pings fw (rule 2)" on $from sh -c 'ping -c 1 -W 5 $(ip route | awk "/default/ { print \$3 }")'
done
has "a blocked packet is in the log" 'block in on vio1: 10.10.20.10.* > 10.10.10.10.22' \
    pflog
on admin sh -c "$(commands 'nmap -n -Pn -sS -S 10.10.10.77')" > other.log 2>&1
is "another computer in the LAN: SSH filtered on web and fw, the application open" "22 filtered 3000 open 22 filtered" \
    sh -c "sed -n 's|^\([0-9]*\)/tcp *\([a-z]*\) .*|\1 \2|p' other.log | xargs"

echo "--- Lifeline and exercise, part C"
fw cp -p /etc/pf.conf /etc/pf.conf.good
fw sh -c "{ $(commands 'sleep 120; pfctl -f /etc/pf.conf.good' | sed 's/sleep 120/sleep 40/; 2d') } >/dev/null 2>&1 </dev/null"
lab_rules | grep -v '(1)$' | rules "the rule set without rule 1"
prove admin fw 10.10.10.1 22 filtered
sleep 40
prove admin fw 10.10.10.1 22 open

echo "--- Exercise, part B"
lab_rules | cat - <(block '# (6)') | rules "the rule set with rule 6"
prove admin guest 10.10.20.10 22 open
prove web guest 10.10.20.10 22 filtered

echo "--- Exercise, part D"
line='block in on $guest from $guest:network'
lab_rules | cat - <(echo "$line") | rules "the line at the end"
prove guest web 10.10.30.10 3000 filtered
lab_rules | sed "/^block log all/a $line" | rules "the line in second place"
prove guest web 10.10.30.10 3000 open
lab_rules | sed "/^block log all/a ${line/in/in quick}" | rules "the line in second place with quick"
prove guest web 10.10.30.10 3000 filtered

echo "--- The way into the internet"
# vio3 is the outside. The computer "internet" stands for the whole internet
machine internet vmbr50 198.51.100.1/24 198.51.100.254
on internet ip addr add 203.0.113.9/24 dev ens18
listen internet 25 53 443 993 8443
listen web 80
fw sh -c 'ifconfig vio3 inet 198.51.100.254/24 && route -qn add default 198.51.100.1'
{
    lab_rules
    echo 'logzone = "vio3"'
    block 'match out on egress'
    block 'to ($lan) port 53       # (21)'
    block '# (26)'
} > internet.conf
rules "rules 21 to 27 and the translation" < internet.conf
while IFS='|' read -r from to port state; do
    case $to in
        web) address=10.10.30.10 ;;
        *DNS*) address=203.0.113.9 ;;
        *) address=198.51.100.1 ;;
    esac
    prove "$from" "$to" $address "$port" "$state"
done < <(table '| From | To | Port | Expected |')
on internet tcpdump -ni ens18 -c 1 'tcp dst port 443' > nat.log 2>/dev/null &
sleep 2; ports admin 203.0.113.9 443 >/dev/null; wait $!
has "the internet sees only the address of fw" 'IP 198.51.100.254' cat nat.log
prove web update-server 203.0.113.9 443 filtered
fw pfctl -q -t updates -T replace 203.0.113.9
prove web update-server 203.0.113.9 443 open
block 'to ! <internal>                     # (20)' > rule20
awk '/# \(21\)/ { while ((getline line < "rule20") > 0) print line } { print }' internet.conf |
    rules "with rule 20 for two weeks"
prove admin mail 198.51.100.1 25 open
prove admin mail 198.51.100.1 443 open
has "rule 20 logs port 25" 'pass in on vio0: 10.10.10.10.* > 198.51.100.1.25' pflog
is "rule 20 does not log port 443" "" pflog 'action pass and dst port 443'

echo "--- The name server validates and filters"
# "internet" also serves dnssec.works, signed with a key of its own and with one broken signature
on internet sh -s <<'END'
mkdir -p /srv/dns && cd /srv/dns
cat > zone <<'ZONE'
$TTL 300
@ IN SOA ns.dnssec.works. root.dnssec.works. 1 3600 600 86400 300
@ IN NS ns
@ IN A 203.0.113.9
ns IN A 203.0.113.9
fail01 IN A 203.0.113.11
ZONE
key=$(dnssec-keygen -q -a ECDSAP256SHA256 -f KSK dnssec.works)
cat "$key.key" "$(dnssec-keygen -q -a ECDSAP256SHA256 dnssec.works).key" >> zone
dnssec-signzone -q -o dnssec.works -f zone.signed zone
sed -i 's/203.0.113.11/203.0.113.66/' zone.signed
grep -v '^;' "$key.key" > anchor
cat > named.conf <<'CONF'
options { directory "/srv/dns"; listen-on { 203.0.113.9; }; listen-on-v6 { none; }; recursion no; pid-file none; dnssec-validation no; session-keyfile none; };
controls { };
zone "dnssec.works" { type master; file "zone.signed"; };
CONF
END
on internet pkill -f 'http.server.* 53$' || true
background internet named -g -c /srv/dns/named.conf
on internet cat /srv/dns/anchor | put fw /var/unbound/etc/test.key
{ block 'access-control: 10.10.10.0/24 allow'; block 'local-zone: "ads.example."'; } | put fw /tmp/lines
fw sh -s <<'END'
awk '{ print } /^server:/ { while ((getline line < "/tmp/lines") > 0) print line
    print "\ttrust-anchor-file: /var/unbound/etc/test.key" }' \
    /var/unbound/etc/unbound.conf > /tmp/unbound.conf
printf 'stub-zone:\n\tname: dnssec.works\n\tstub-addr: 203.0.113.9\n' >> /tmp/unbound.conf
cp /tmp/unbound.conf /var/unbound/etc/unbound.conf
END
works "unbound starts with the lines of the chapter" fw rcctl -f start unbound
has "without complaints" 'no errors' fw unbound-checkconf
has "a good signature is marked with ad" 'NOERROR.*flags:[^;]* ad[ ;]' fw sh -c 'dig @127.0.0.1 dnssec.works | tr "\n" " "'
has "a broken signature is refused" 'SERVFAIL' fw dig @127.0.0.1 fail01.dnssec.works
has "with +cd the broken name has an address" '203.0.113.66' fw dig @127.0.0.1 fail01.dnssec.works +cd
has "the log names the reason" 'validation failure <fail01.dnssec.works. A IN>' fw grep 'validation failure' /var/log/daemon
has "a blocked name does not exist" 'NXDOMAIN' on admin dig @10.10.10.1 www.ads.example
has "a computer in the LAN gets an answer" '203.0.113.9' on admin dig +short @10.10.10.1 dnssec.works

echo "--- The guest network"
{ cat internet.conf; block 'port 53 # (28)'; } | sed 's/^guest = .*/guest = "vio1"/' > guests.conf
rules "rules 28 to 31" < guests.conf
printf '\tinterface: 10.10.20.1\n\taccess-control: 10.10.20.0/24 allow\n' | put fw /tmp/lines
fw sh -c 'awk "{ print } /^server:/ { while ((getline line < \"/tmp/lines\") > 0) print line }" /var/unbound/etc/unbound.conf > /tmp/u && cp /tmp/u /var/unbound/etc/unbound.conf'
works "unbound also listens for guests" fw rcctl -f restart unbound
names() { on guest dig +time=2 +tries=1 +short @10.10.20.1 dnssec.works; }
has "guests get names from fw (28)" '203.0.113.9' names
prove guest internet 203.0.113.9 443 open
prove guest internet 203.0.113.9 25 filtered
prove guest admin 10.10.10.10 22 filtered
prove guest "web, rule 5 no longer applies" 10.10.30.10 3000 filtered
prove guest fw 10.10.20.1 22 filtered
sed 's/^pass in quick on $guest inet proto { tcp udp }/pass in on $guest inet proto { tcp udp }/' guests.conf | rules "rule 28 without quick"
fails "without quick, guests have no names" names
{ block 'option domain-name-servers 10.10.10.1;' setting-up-pf; block 'option domain-name-servers 10.10.10.1;' | sed 's/10\.10\.10\./10.10.20./g'; } | put fw /etc/dhcpd.conf
fw sh -c 'touch /var/db/dhcpd.leases; rcctl enable dhcpd; rcctl set dhcpd flags vio0 vio1'
works "dhcpd starts for both networks" fw rcctl start dhcpd
grep -v '# (29)' guests.conf | rules "without rule 29"
pflog_new
offer() { on guest timeout 60 nmap -n --script broadcast-dhcp-discover 2>/dev/null; }
renew() { on guest timeout 90 nmap -n -Pn -sU -p 67 --script dhcp-discover 10.10.20.1 2>/dev/null; }
has "dhcpd offers an address although no rule permits it" 'IP Offered: 10.10.20.1[0-9][0-9]' offer
renew > /dev/null
is "dhcpd takes the requests before pf sees them: nothing in the log" "" pflog dst port 67
fw rcctl stop dhcpd > /dev/null
renew > /dev/null
has "counter-check: without dhcpd, the same packet is in the log" '10.10.20.10.* > 10.10.20.1.67' pflog
block 'parent vio1 vnetid 20' | put fw /etc/hostname.vlan20
has "the file for the VLAN is accepted" 'inet 10.10.20.1 ' fw sh -c 'ifconfig vio1 -inet; chmod 640 /etc/hostname.vlan20; sh /etc/netstart vlan20; ifconfig vlan20'
has "it carries the number 20" 'vnetid 20 parent vio1|encap: vnetid 20' fw ifconfig vlan20
fw sh -c 'ifconfig vlan20 destroy; ifconfig vio1 inet 10.10.20.1/24'

echo "--- The line"
block 'pppoedev vio3' | sed '/^!/d' | put fw /etc/hostname.pppoe0
has "the file for PPPoE is accepted" 'dev: vio3' fw sh -c 'chmod 640 /etc/hostname.pppoe0; sh /etc/netstart pppoe0; ifconfig pppoe0'
{ lab_rules; block 'match on pppoe0 scrub'; } | rules "the rule for the packet size"
fw ifconfig pppoe0 destroy

echo "--- Single examples"
for text in 'rdr-to $web' 'table <private> const'; do
    { lab_rules; block "$text"; } | rules "the example with: $text"
done
prove internet fw 198.51.100.254 443 filtered
fw sh -c 'route -qn delete default; ifconfig vio3 -inet'

echo "--- IPv6"
fw sh -c 'sysctl -q net.inet6.ip6.forwarding=1
    ifconfig vio0 inet6 fd10:10:10::1/64; ifconfig vio1 inet6 fd10:10:20::1/64; ifconfig vio2 inet6 fd10:10:30::1/64'
start_fw clients
for net in "10 vio0" "20 vio1" "30 vio2"; do
    set -- $net
    client "$1" "$2" "fd10:10:$1::10/64" "fd10:10:$1::1" 22 3000
done
{ lab_rules; block 'web6 = "fd10:10:30::10"'; } | rules "the rules for IPv6"
declare -A net=([admin]=10 [guest]=20 [web]=30)
six() {  # six FROM TO STATE22 STATE3000
    is "IPv6: $1 to $2, port 22: $3" "$3" port "${net[$1]}" "fd10:10:${net[$2]}::10" 22
    is "IPv6: $1 to $2, port 3000: $4" "$4" port "${net[$1]}" "fd10:10:${net[$2]}::10" 3000
}
six admin web open open
six guest web filtered open
six admin guest filtered filtered
six guest admin filtered filtered
six web admin filtered filtered
six web guest filtered filtered
is "IPv6: admin to fw, port 22: open" open port 10 fd10:10:10::1 22
is "IPv6: guest to fw, port 22: filtered" filtered port 20 fd10:10:20::1 22
works "IPv6: web pings fw (rule 2)" on clients ping6 -V 30 -c 1 -w 3 fd10:10:30::1
