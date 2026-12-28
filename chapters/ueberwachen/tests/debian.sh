# Proves: a login with the name of the decoy leaves the line on web that the alarm rule on wacht finds.
# Not covered: the mail (lab.sh sends one for another alarm).

machine web vmbr30 10.10.30.10/16
machine wacht vmbr30 10.10.50.20/16
block 'template(name="je_rechner"' | put wacht /etc/rsyslog.d/10-empfang.conf
block '"svc-archiv"' | put wacht /etc/rsyslog.d/05-alarm.conf
works "rsyslog accepts the rule" on wacht rsyslogd -N1
syslog_on wacht
echo '*.* @@10.10.50.20:514' | put web /etc/rsyslog.d/90-weiter.conf
syslog_on web
sshd_on web
name=$(block 'Archivserver web' | sed 's/.*Benutzer \([^,]*\),.*/\1/')
fails "the account doesn't exist" on web id "$name"
on wacht ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new "$name@10.10.30.10" 2> /dev/null
wait_for 10 on wacht test -s /var/log/alarm.log
has "the alarm names the decoy and the address" "Invalid user $name from 10.10.50.20" on wacht cat /var/log/alarm.log
