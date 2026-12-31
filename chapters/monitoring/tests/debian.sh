# Proves: a login with the name of the decoy leaves the line on web that the alarm rule on loghost finds.
#   The alarms for a failed backup and for the administrators of the domain send a mail, the alarm of
#   the firewall only believes fw. The daily report names what is missing, old logs are deleted, and
#   both stop as printed.
# Not covered: a running domain (the lines are those of chapter central-login), cron itself.

# One network for all is enough here: the firewall is tested in lab.sh
for name in web loghost vault accounts; do machine $name vmbr30 "$(address_of $name)/16"; done
arrived() {  # arrived MACHINE: waits until loghost has everything that was logged there so far
    marker=marker-$((${marker#marker-} + 1))
    on "$1" logger -t probe $marker
    wait_for 15 on loghost grep -q $marker -r /var/log/remote
}
marker=marker-0
block 'template(name="per_host"' | put loghost /etc/rsyslog.d/10-receive.conf
block '"svc-archive"' | put loghost /etc/rsyslog.d/05-alarm.conf
works "rsyslog accepts the rule" on loghost rsyslogd -N1
syslog_on loghost
echo '*.* @@10.10.50.20:514' | put web /etc/rsyslog.d/90-forward.conf
syslog_on web
sshd_on web
name=$(block 'Archive server web' | sed 's/.*user \([^,]*\),.*/\1/')
fails "the account doesn't exist" on web id "$name"
on loghost ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new "$name@10.10.30.10" 2> /dev/null
wait_for 10 on loghost test -s /var/log/alarm.log
has "the alarm names the decoy and the address" "Invalid user $name from 10.10.50.20" on loghost cat /var/log/alarm.log

echo "--- Two more alarms"
{ block 'module(load="ommail")'; block '"svc-archive"'; } | put loghost /etc/rsyslog.d/05-alarm.conf
works "rsyslog accepts all alarm rules together" on loghost rsyslogd -N1
mail_on loghost
syslog_on loghost
for name in vault accounts; do echo '*.* @@10.10.50.20:514' | put $name /etc/rsyslog.d/90-forward.conf; done
block 'module(load="imfile")' | put accounts /etc/rsyslog.d/80-samba.conf
on accounts sh -c 'mkdir -p /var/log/samba; : > /var/log/samba/log.samba'
works "rsyslog on accounts accepts the file" on accounts rsyslogd -N1
syslog_on vault; syslog_on accounts
mails() { mailbox loghost | grep -c "^Subject: $1"; }
has "a failed backup is written down" 'FAILED nohost' on vault sh -c "logger -s -t backup 'OK web 5 new'; logger -s -t backup 'FAILED nohost'"
wait_for 15 has_mail loghost
sleep 1  # a second mail would follow at once
is "one mail for the failed backup, none for the good one" 1 mails 'ALARM: backup failed'
# In the log, each message is one line, the chapter breaks it
block 'Group Change [Added]' central-login | sed ':a; N; $!ba; s/\n  */ /g' > samba-lines
samba_log() {  # samba_log: puts standard input into the log of Samba and waits until loghost has it
    { cat; echo "end-$SECONDS"; } > lines
    on accounts sh -c 'cat >> /var/log/samba/log.samba' < lines
    wait_for 30 on loghost grep -q "$(tail -n 1 lines)" -r /var/log/remote
}
samba_log < samba-lines
mail_about() { [ "$(mails "$1")" -gt 0 ]; }
wait_for 15 mail_about 'ALARM: domain administrators'
sleep 1
is "the lines of Samba send one mail in five minutes" 1 mails 'ALARM: domain administrators'
has "the new member is in alarm.log" 'samba.*Group Change' on loghost cat /var/log/alarm.log
has "and the login of the envelope" 'samba.*Auth: .*Administrator' on loghost cat /var/log/alarm.log
samba_log <<< 'Group Change [Added] Group [CN=office,DC=ad] User [CN=Mira]'
on web logger -t pf 'block in on vio2: 10.10.30.10.1 > 10.10.10.10.22:'
on vault sh -c "logger -t pf 'only fw is believed'; logger -t pf 'block in on vio2: 1 > 10.10.10.10.22:'"
arrived web; arrived vault
fails "another group raises no alarm" on loghost grep 'CN=office' /var/log/alarm.log
fails "nobody but fw writes the alarm of the firewall" on loghost grep ' pf: ' /var/log/alarm.log
on loghost ip addr add 10.10.50.1/32 dev lo
on loghost sh -c 'printf "<134>pf: block in on vio2: 10.10.30.10.1 > 10.10.10.10.22: S\n" | nc -q 1 -s 10.10.50.1 10.10.50.20 514'
wait_for 15 on loghost grep -q 'pf: *block in on vio2' /var/log/alarm.log
has "the same line from fw does" 'pf: *block in on vio2' on loghost cat /var/log/alarm.log

echo "--- The daily report"
block '# Daily report by mail' | put loghost /etc/cron.daily/report
report() {
    on loghost sh -c 'rm -f /home/jonas/Maildir/new/*; sh -n /etc/cron.daily/report && sh /etc/cron.daily/report'
    wait_for 15 has_mail loghost
    mailbox loghost
}
on loghost sh -c 'mkdir -p /var/log/remote/10.10.30.99; date -d yesterday +%FT10:00:00 >> /var/log/alarm.log'
report > first
has "the report arrives" '^Subject: Daily report from loghost' cat first
has "it counts the alarms of yesterday" '^Alarms yesterday: 1$' cat first
has "it names the silent computer" '^Hosts silent for 24 hours: 10.10.30.99$' cat first
has "one backup is there, the other is missing" '^Backups missing tonight: copy to offsite,$' cat first
has "it names the disk" '^Disk: [0-9]+ percent used' cat first
on vault logger -t backup 'OK copy to offsite'
on loghost touch /etc/keep-logs
arrived vault
report > second
has "nothing is missing" '^Backups missing tonight: none$' cat second
has "the stopped deletion is in the report" "^Deletion of old logs is STOPPED since $(date +%F)" cat second
block '# Daily report by mail' | sed 's/-lt 80/-lt 0/' | put loghost /etc/cron.daily/report
report > third
has "a full disk is marked" 'ALMOST FULL$' cat third

echo "--- Deleting"
block '# Deletes logs older than 90 days' | put loghost /etc/cron.daily/delete-logs
on loghost sh -c 'chmod 755 /etc/cron.daily/delete-logs; for days in 92 89; do date -d "$days days ago" +%FT10:00:00 >> /var/log/alarm.log; done'
try=$(commands "touch -d '92 days ago'")
has "during an incident both files stay" 'new.log old.log' on loghost sh -c "$try | xargs"
on loghost rm /etc/keep-logs
is "without it only the old one goes" "$(date +%F).log new.log" on loghost sh -c "$try | xargs"
fails "the old line in alarm.log is gone" on loghost grep "^$(date -d '92 days ago' +%F)" /var/log/alarm.log
works "the younger one is there" on loghost grep "^$(date -d '89 days ago' +%F)" /var/log/alarm.log
on vault logger -t backup 'FAILED once more'
wait_for 15 on loghost grep -q 'once more' /var/log/alarm.log
has "rsyslog still writes to alarm.log" 'once more' on loghost cat /var/log/alarm.log
