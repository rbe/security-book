# Proves: isolating one computer, the emergency rule set from all four zones, evidence on fw saved
#   before the states end.
# Not covered: the snapshot with memory on Proxmox VE, everything that people decide.

start_lab
machine loghost vmbr50 10.10.50.20/24 10.10.50.1
fw sh -c 'echo "inet 10.10.50.1 255.255.255.0" > /etc/hostname.vio3; chmod 640 /etc/hostname.vio3; sh /etc/netstart vio3'
for name in admin guest web loghost; do listen $name 22 514 3000; done
lab_rules | rules "the normal rule set"

echo "--- Step 2: contain"
background guest sh -c 'sleep 300 | nc 10.10.30.10 3000'
background admin sh -c 'sleep 300 | nc 10.10.30.10 22'
sleep 3
is "two connections to web are open" 2 connections 10.10.30.10
fw pfctl -q -t blocked -T add 192.0.2.1
fw sh -c "$(commands 'pfctl -t blocked -T add 10.10.30.10')" > /dev/null 2>&1
has "the table was saved as it was before" '192\.0\.2\.1' fw cat /var/incident/blocked.txt
fails "without the new address" fw grep 10.10.30.10 /var/incident/blocked.txt
is "still two connections: the table alone ends none" 2 connections 10.10.30.10
is "both are in the file" 2 fw sh -c 'grep -c "10.10.30.10:.*<-.*ESTABLISHED:ESTABLISHED" /var/incident/states.txt'
has "with their age and size" 'age .*pkts.*bytes' fw cat /var/incident/states.txt
fw sh -c "$(commands 'pfctl -k 0.0.0.0/0 -k 10.10.30.10')" > /dev/null 2>&1
is "both are ended" 0 connections 10.10.30.10
prove web fw 10.10.30.1 22 filtered
is "web gets no ping either" 1 on web sh -c 'ping -c 1 -W 2 10.10.30.1 > /dev/null; echo $?'
fw pfctl -q -t blocked -T delete 10.10.30.10 192.0.2.1

echo "--- Step 3: evidence"
works "the log is saved" fw sh -c "$(commands 'cp /var/log/pflog* /var/incident/')"
works "the log can be read later" fw sh -c 'tcpdump -n -r /var/incident/pflog >/dev/null'

echo "--- The emergency rule set"
background guest sh -c 'sleep 300 | nc 10.10.30.10 3000'
background admin sh -c 'sleep 300 | nc 10.10.10.1 22'
sleep 3
block '# /etc/pf.emergency' | put fw /etc/pf.emergency
fw pfctl -q -t blocked -T add 192.0.2.1
works "it loads as printed" fw sh -c "$(commands 'pfctl -nf /etc/pf.emergency')"
fw sh -c "$(commands 'pfctl -k 10.10.20.0/24')" > /dev/null 2>&1
has "the connection of guest is in the file" '10.10.20.10:.*ESTABLISHED:ESTABLISHED' fw cat /var/incident/states-all.txt
works "the entries of the table stay in memory" fw sh -c 'pfctl -t blocked -T show | grep 192.0.2.1'
is "guests and DMZ: open connections are ended" 0 connections 10.10.20.10
is "the session of admin on fw stays" 1 connections 10.10.10.10
prove admin fw 10.10.10.1 22 open
prove admin loghost 10.10.50.20 22 open
prove admin loghost 10.10.50.20 514 filtered
for from in admin guest web loghost; do
    for to in admin:10.10.10.10 guest:10.10.20.10 web:10.10.30.10 loghost:10.10.50.20; do
        [ $from = ${to%:*} ] && continue
        [ $from-${to%:*} = admin-loghost ] && continue
        is "$from to ${to%:*}: nothing" "22 filtered, 514 filtered, 3000 filtered" ports $from ${to#*:} 22,514,3000
    done
done
prove guest fw 10.10.20.1 22 filtered
works "fw still delivers its log to loghost" fw nc -z -w 3 10.10.50.20 514
works "the normal rules come back" fw pfctl -f /etc/pf.conf
works "the entries count again" fw sh -c 'pfctl -t blocked -T show | grep 192.0.2.1'
fw pfctl -q -t blocked -T flush
works "an empty table is filled from the file" fw sh -c 'pfctl -t blocked -T add -f /var/incident/blocked-all.txt && pfctl -t blocked -T show | grep 192.0.2.1'
prove guest web 10.10.30.10 3000 open
