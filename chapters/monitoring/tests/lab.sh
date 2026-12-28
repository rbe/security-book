# Proves: the log zone with its rules, central collection, both rules for Suricata, the whole way of
#   one alarm from a blocked packet to a mailbox, the daily report. The log forwarding on fw is
#   started by cron, as printed.
# Not covered: Wazuh, Zeek, a mail provider, the commands on the Proxmox host, a restart of fw.

start_lab
machine loghost vmbr50 10.10.50.20/24 10.10.50.1
for name in admin guest web loghost; do sshd_on $name; done
listen web 3000

echo "--- The log zone"
fw sh -c "$(commands "echo 'inet 10.10.50.1 255.255.255.0' > /etc/hostname.vio3" | sed '1a chmod 640 /etc/hostname.vio3')"
block 'logzone = "vio3"' > zone
{
    grep '=' zone
    lab_rules | grep -v -e '^antispoof' -e '^pass out inet' | sed "/^block log all/a $(grep '^antispoof' zone)"
    grep '^pass' zone
    echo 'pass out inet'
} > pf.conf
rules "the rule set with rules 9 and 14" < pf.conf
block 'module(load="imtcp")' | put loghost /etc/rsyslog.d/10-receive.conf
block 'module(load="ommail")' | put loghost /etc/rsyslog.d/05-alarm.conf
works "rsyslog accepts both files" on loghost rsyslogd -N1
syslog_on loghost
wait_for 10 on loghost nc -z 127.0.0.1 514
while IFS='|' read -r from to numbers state; do
    for one in ${from//,/ }; do for other in ${to//,/ }; do for number in ${numbers//,/ }; do
        case $other in
            loghost) address=10.10.50.20 ;; admin) address=10.10.10.10 ;; guest) address=10.10.20.10 ;;
            web) address=10.10.30.10 ;; fw) address=10.10.50.1 ;; *) continue ;;
        esac
        prove $one $other $address $number $state
    done; done; done
done < <(table '| Von | Nach | Port | Erwarteter Zustand |')
proof_table

echo "--- Collecting"
table '| System | Einstellung |' | sed -n 's/^Debian.*|\(\*\.\* .*\)/\1/p' > forward
for name in guest web; do put $name /etc/rsyslog.d/90-forward.conf < forward; syslog_on $name; done
fw sh -c "printf '*.*\t@tcp://10.10.50.20:514\n' >> /etc/syslog.conf; rcctl restart syslogd" > /dev/null
on admin ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new niemand@10.10.30.10 2> /dev/null
sleep 3
has "a failed login on web arrives" 'sshd.*niemand' on loghost sh -c 'cat /var/log/remote/10.10.30.10/*'
on guest logger -t probe "Hello from guest"
fw logger -t probe "Hello from fw"
sleep 3
has "guest arrives" 'Hello from guest' on loghost sh -c 'cat /var/log/remote/10.10.20.10/*'
has "fw arrives" 'Hello from fw' on loghost sh -c 'cat /var/log/remote/10.10.50.1/*'
on loghost touch -d yesterday /var/log/remote/10.10.20.10
is "the line for silent computers" "/var/log/remote/10.10.20.10" \
    on loghost find /var/log/remote -mindepth 1 -maxdepth 1 -type d ! -newermt "$(date +%F)"

echo "--- Suricata"
{ block 'sid:1000001'; block 'sid:1000003'; } | put web /etc/suricata/rules/lab.rules
works "Suricata accepts the rules" on web sh -c "$(commands 'suricata -T' | grep -- -T)"
background web sh -c "exec $(commands 'suricata -T' | grep -v -- -T)"
wait_for 60 on web grep -q 'Engine started' /var/log/suricata/suricata.log
alerts() { on web sh -c 'grep -c "$1" /var/log/suricata/fast.log' sh "$1"; }
on admin nmap -n -Pn -F 10.10.30.10 > /dev/null
sleep 3
is "behind the firewall Suricata does not see the scan" 0 alerts 'LAB port scan'
fw sh -c "$(commands "echo 'pass in on vio0 inet from 10.10.10.10")"
sleep 10
on admin nmap -n -F 10.10.30.10 > /dev/null
sleep 5
is "a fast scan gives one line" 1 alerts 'LAB port scan'
sleep 12
on admin sh -c "$(commands 'nmap -sS -p 1-30 --max-rate 1' | sed 's/nmap/nmap -n/')" > /dev/null
sleep 5
is "a slow scan gives none" 1 alerts 'LAB port scan'
fw pfctl -f /etc/pf.conf

echo "--- From the alarm to a person"
on loghost useradd -m jonas
background loghost smtpd -d
line=$(block 'logger -t pf -p local0.info')
echo "$line" | fw sh -c 'crontab -l > /tmp/tab; cat >> /tmp/tab; crontab /tmp/tab'
works "cron starts the forwarding" wait_for 90 fw pgrep -f '^/usr/sbin/tcpdump.*pflog0'
sleep 10
on web sh -c "$(commands 'nc -z -w 1 10.10.10.10 22')"
mailbox() { on loghost sh -c 'cat /home/jonas/Maildir/new/* 2>/dev/null'; }
wait_for 20 on loghost sh -c 'ls /home/jonas/Maildir/new/* >/dev/null'
has "the mail has the subject" '^Subject: ALARM: DMZ wants into the LAN' mailbox
has "the mail names the packet" 'block in on vio2: 10.10.30.10.* > 10.10.10.10.22' mailbox
is "Suricata on web reports the same" yes sh -c "[ $(alerts 'LAB DMZ wants into the LAN') -ge 1 ] && echo yes"
for number in 23 24 25; do on web nc -z -w 1 10.10.10.10 $number; done
sleep 5
is "more attempts, still one mail" 1 on loghost sh -c 'ls /home/jonas/Maildir/new | wc -l'
has "alarm.log has every attempt" '10.10.10.10.25' on loghost cat /var/log/alarm.log
sleep 60
is "cron starts it only once" 1 fw sh -c 'pgrep -f "^/usr/sbin/tcpdump.*pflog0" | wc -l | xargs'

echo "--- The daily report"
block '# Daily report by mail' | put loghost /etc/cron.daily/report
on loghost sh -c 'chmod 755 /etc/cron.daily/report; mkdir -p /var/log/remote/10.10.30.99; date -d yesterday +%FT10:00:00 >> /var/log/alarm.log; /etc/cron.daily/report'
sleep 5
has "the report arrives" '^Subject: Daily report from loghost' mailbox
has "it counts the alarms of yesterday" '^Alarms yesterday: 1$' mailbox
has "it names the silent computer" '^Hosts silent for 24 hours: 10.10.30.99$' mailbox
block 'table access file:/etc/smtpd-access' > relay
on loghost sh -c 'echo "office account:test" > /etc/smtpd-access'
on loghost cat /etc/smtpd.conf | awk '/^action "relay" relay/ { while ((getline line < "relay") > 0) print line; next } { print }' | put loghost /tmp/smtpd.conf
works "smtpd accepts the lines for a provider (syntax only)" on loghost smtpd -n -f /tmp/smtpd.conf
