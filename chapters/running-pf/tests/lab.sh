# Proves: reading and filtering the log, blocking without reloading, connection limit, anchors,
#   the three faults of the exercise, keeping old versions, syntax of the CARP and macOS examples.
# Not covered: authpf, syspatch and sysupgrade. The pair of firewalls runs in "university-network".

start_lab
for name in admin guest web; do listen $name 22 3000; done
lab_rules | rules "the rule set of chapter setting-up-pf"

echo "--- The log"
ports guest 10.10.10.10 22 > /dev/null
has "a blocked packet as printed" 'rule 0/\(match\) block in on vio1: 10.10.20.10.[0-9]+ > 10.10.10.10.22: S' pflog
has "filter for host and port" '10.10.20.10.* > 10.10.10.10.22' pflog host 10.10.20.10 and port 22
is "the filter hides the rest" "" pflog host 10.10.20.10 and port 23
has "filter for action and interface" 'block in on vio1' pflog action block and on vio1

echo "--- Tables"
background guest sh -c 'sleep 120 | nc 10.10.30.10 3000'
sleep 2
prove guest web 10.10.30.10 3000 open
fw pfctl -q -t blocked -T add 10.10.20.10
prove guest web 10.10.30.10 3000 filtered
is "the open connection survives the table" 1 connections 10.10.20.10
fw pfctl -q -k 10.10.20.10
is "pfctl -k ends it" 0 connections 10.10.20.10
fw pfctl -q -t blocked -T delete 10.10.20.10
prove guest web 10.10.30.10 3000 open

echo "--- Connection limit"
# The LAN plays the internet: vio0 belongs to the group egress
listen web 2222
fw ifconfig vio0 group egress
{ lab_rules; block 'table <guessers> persist'; } | rules "the connection limit"
is "the first connections reach the service on web" "open open" \
    sh -c 'cat | xargs' < <(for number in 1 2; do on admin nc -z -w 3 10.10.10.1 2222 2>/dev/null && echo open || echo closed; done)
for number in 1 2 3 4 5 6 7 8; do on admin nc -z -w 1 10.10.10.1 2222; done 2>/dev/null
has "too many connections end in the table" '10.10.10.10' fw pfctl -t guessers -T show
prove admin "the published service" 10.10.10.1 2222 filtered
prove admin "fw, the block covers everything" 10.10.10.1 22 filtered
line=$(block 'guessers -T expire' | cut -d' ' -f6-)
fw sh -c "$line" 2>/dev/null
has "after a minute the entry is still there" '10.10.10.10' fw pfctl -t guessers -T show
fw sh -c "${line/86400/0}" 2>/dev/null
is "an old entry expires" "" fw pfctl -t guessers -T show
fw ifconfig vio0 -group egress

echo "--- Anchors"
echo 'pass in quick on vio1 inet proto tcp from any to 10.10.30.10 port 22' | put fw /etc/pf.guestnet
{ lab_rules; block 'load anchor "guestnet"'; } | rules "the anchor"
prove guest web 10.10.30.10 22 open
echo 'pass in quick on vio1 inet proto tcp from any to 10.10.30.10 port 23' | put fw /etc/pf.guestnet
has "the anchor is loaded on its own" 'port = 23' fw sh -c "$(commands 'pfctl -a guestnet -nf')"
prove guest web 10.10.30.10 22 filtered

echo "--- Exercise: three faults"
block 'persist { 10.10.20.0/24 }' > faulty
rules "the faulty version" < faulty
prove admin web 10.10.30.10 22 open
prove guest web 10.10.30.10 3000 filtered
has "fault 1: the log shows the quick rule on vio1" 'block in on vio1: 10.10.20.10.* > 10.10.30.10.3000' pflog
sed -i 's/ { 10.10.20.0\/24 }//' faulty
rules "without fault 1" < faulty
has "fault 1: the entry survives loading the corrected file" '10.10.20.0/24' fw pfctl -t blocked -T show
fw pfctl -q -t blocked -T delete 10.10.20.0/24
pflog_new
prove admin web 10.10.30.10 3000 filtered
is "fault 2: the log shows nothing" "" pflog src 10.10.10.10 and dst port 3000
has "fault 2: the counter shows it" 'block drop in on vio0 proto tcp .*port = 3000' \
    fw sh -c 'pfctl -vsr | grep -B1 "Evaluations.*Packets: [1-9]"'
sed -i '/^block in on $lan/d' faulty
rules "without fault 2" < faulty
prove admin web 10.10.30.10 3000 filtered
has "fault 3: the log says block out" 'block out on vio2: 10.10.10.10.* > 10.10.30.10.3000' pflog
sed -i 's/^pass out inet.*/pass out inet/' faulty
rules "without fault 3" < faulty
proof_table

echo "--- Checked for valid syntax only"
{ lab_rules; echo 'sync = "vio3"'; block 'pass on $sync proto pfsync'; } | rules "the rules for CARP and pfsync"
works "carp0 is created" fw sh -c "$(commands 'ifconfig carp0 create' | sed 's/ 10.10.10.1 / 10.10.10.9 /')"
fw ifconfig carp0 destroy
