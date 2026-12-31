# Proves: VLANs, the flat network against the zones, what an institute can and cannot decide in its
#   anchor, the block to the core at the firewall's own address, the script for expired rules, the pair
#   of firewalls with a running transfer.
# Not covered: 802.1X and RADIUS, addresses by group in the VPN, real switches and access points.

start_fw
start_fw clients

echo "--- VLANs and the flat network"
zones="110 120 130 140 150 160 170 180 190 200 210"
for zone in $zones; do
    block 'parent vio0 vnetid 130' | sed "s/130/$zone/g; s/Lab Physics/Zone $zone/" | put fw "/etc/hostname.vlan$zone"
    fw sh -c "chmod 640 /etc/hostname.vlan$zone; sh /etc/netstart vlan$zone"
done
fw ifconfig vio0 up
fw sysctl -q net.inet.ip.forwarding=1
for zone in 110 120 140 170 180 190 200 210; do client $zone vlan$zone 10.20.$zone.10/24 10.20.$zone.1 22; done
client 130 vlan130 10.20.130.10/24 10.20.130.1 22 443
client 150 vlan150 10.20.150.10/24 10.20.150.1 22 443
client 160 vlan160 10.20.160.10/24 10.20.160.1 22 5432
fw pfctl -q -d
targets() { table '| Destination | Flat network | With zones |' |
    sed 's/^Administration|/110|/; s/^Physics lab|/130|/; s/^Computer science lab|/140|/; s/^Servers|/150|/; s/^Databases|/160|/; s/^Management|/190|/'; }
# shellcheck disable=SC2034
while IFS='|' read -r zone flat zoned; do
    is "flat network, students to $zone: $flat" open port 120 10.20.$zone.10 22
done < <(targets)

echo "--- The rule set"
fw pfctl -q -e
block 'instrument = "10.20.130.10"' | put fw /etc/pf.institute.physics
echo 'pass out inet proto tcp from any to 10.20.140.10 port 22' | put fw /etc/pf.institute.informatics
for piece in '# --- Macros (excerpt) ---' 'table <core>' '# --- Stage 1' '# --- Stage 2'; do block "$piece"; done > campus.conf
rules "the rule set as printed" < campus.conf
while IFS='|' read -r zone flat zoned; do
    for number in 22 443 5432; do
        expected=filtered
        [ "$zone $number" = "150 443" ] && expected=open   # "only 443 to the web proxy"
        is "students to $zone, port $number: $expected" $expected port 120 10.20.$zone.10 $number
        is "VPN of students to $zone, port $number: $expected" $expected port 210 10.20.$zone.10 $number
    done
done < <(targets)
is "the table names only the web proxy" "150|SSH open|only 443 to the web proxy" sh -c "echo '$(targets)' | grep -v 'everything filtered'"
is "rule 11: proxy to database" open port 150 10.20.160.10 5432
is "rule 11: nothing else" filtered port 150 10.20.160.10 22
is "rule 12 and P1: computer science to the measuring computer" open port 140 10.20.130.10 443
is "P1 covers only this port" filtered port 140 10.20.130.10 22
is "rule 12: physics may ask, computer science allows port 22" open port 130 10.20.140.10 22
is "VPN of staff: physics does not allow it" filtered port 200 10.20.130.10 443
is "VPN of staff: computer science allows port 22" open port 200 10.20.140.10 22
is "administration never reaches the labs" filtered port 110 10.20.140.10 22
is "rule 13: technical administration" open port 190 10.20.130.10 22

echo "--- The core and the firewall's own address"
ping_gateway() { on clients ping -V 110 -c 1 -w 3 10.20.110.1; }
ping_rule='pass in quick on vlan110 inet proto icmp to vlan110 icmp-type echoreq'
{ cat campus.conf; echo "${ping_rule/ quick/}"; } | rules "a rule for ping at the end"
fails "it has no effect" ping_gateway
awk -v rule="$ping_rule" '/^block in log quick on \$users/ { print rule } { print }' campus.conf | rules "the rule before the block"
works "now the gateway answers" ping_gateway
rules "the rule set as printed, again" < campus.conf

echo "--- Exercise, part D: physics wants to let everybody in"
echo 'pass out quick inet from any to any' | put fw /etc/pf.institute.physics
has "the anchor is loaded on its own" . fw sh -c "$(commands 'pfctl -a institute/physics -nf'); echo done"
is "students stay outside" filtered port 120 10.20.130.10 443
is "students in the VPN stay outside" filtered port 210 10.20.130.10 443
is "VPN of staff now gets in" open port 200 10.20.130.10 443
is "computer science is not affected" filtered port 130 10.20.140.10 443

echo "--- Expired rules"
block '# expired.sh' | put fw /root/expired.sh
{ block 'instrument = "10.20.130.10"'; echo 'pass out proto tcp to port 80 # (P0) Test, until 2020-01-31'; } | put fw /etc/pf.institute.physics
is "the script finds only the expired rule" \
    "/etc/pf.institute.physics:4: expired on 2020-01-31: pass out proto tcp to port 80 # (P0) Test, until 2020-01-31" \
    fw sh -c "$(commands 'sh expired.sh')"

echo "--- Two firewalls"
start_fw fw2
secret=$(openssl rand -hex 12)
pair() {  # pair MACHINE LAST_NUMBER ADVSKEW
    for zone in $zones; do
        block 'carpdev vlan130' | sed "s/130/$zone/g; s/SECRET/$secret/; s/advskew 0/advskew $3/" | put "$1" "/etc/hostname.carp$zone"
        { block 'parent vio0 vnetid 130' | sed "s/130/$zone/g; s/Lab Physics/Zone $zone/; s/10.20.$zone.1 /10.20.$zone.$2 /"; } |
            put "$1" "/etc/hostname.vlan$zone"
    done
    block 'syncdev vio3 up' | put "$1" /etc/hostname.pfsync0
    on "$1" sh -s "$2" "$zones" <<'END'
sysctl -q net.inet.ip.forwarding=1 net.inet.carp.preempt=1
pfctl -q -d
ifconfig vio0 up; ifconfig vio3 inet 10.0.50.$1/24 up
chmod 640 /etc/hostname.*
for zone in $2; do
    ifconfig vlan$zone destroy 2>/dev/null
    sh /etc/netstart vlan$zone carp$zone
done
sh /etc/netstart pfsync0
END
}
block 'pass quick on vlan inet proto carp' > carp.lines
awk '{ print } /^antispoof/ { while ((getline line < "carp.lines") > 0) print line }' campus.conf > pair.conf
block 'instrument = "10.20.130.10"' > physics
for name in fw fw2; do
    put $name /etc/pf.institute.physics < physics
    echo 'pass out inet proto tcp from any to 10.20.140.10 port 22' | put $name /etc/pf.institute.informatics
    put $name /etc/pf.conf < pair.conf
done
pair fw 2 0
pair fw2 3 100
for name in fw fw2; do works "$name loads the rules for the pair" on $name sh -c 'pfctl -f /etc/pf.conf && pfctl -q -e'; done
sleep 12
roles() { on "$1" sh -c 'ifconfig carp | sed -n "s/.*carp: \([A-Z]*\) .*/\1/p" | sort | uniq -c | xargs'; }
is "fw is the master everywhere" "11 MASTER" roles fw
is "fw2 is the backup everywhere" "11 BACKUP" roles fw2
has "pfsync runs" 'syncdev: vio3' on fw2 ifconfig pfsync0
on clients sh -s <<'END'
pkill -f '10.20.130.10 443'
(route -T 130 exec nc -l 10.20.130.10 443 > /tmp/received 2>/dev/null </dev/null &)
sleep 1
(i=0; while [ $i -lt 60 ]; do echo $i; i=$((i + 1)); sleep 1; done | route -T 140 exec nc 10.20.130.10 443 >/dev/null 2>&1 &) </dev/null
END
sleep 10
works "the transfer runs through fw" on clients grep -q '^5$' /tmp/received
kill -9 "${QEMU[fw]}"
sleep 20
is "fw2 took over" "11 MASTER" roles fw2
wait_for 60 on clients grep -q '^59$' /tmp/received
is "the transfer is complete" 60 on clients sh -c 'wc -l < /tmp/received | xargs'
is "new connections work too" open port 120 10.20.150.10 443
