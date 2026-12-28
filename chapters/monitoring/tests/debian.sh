# Proves: a login with the name of the decoy leaves the line on web that the alarm rule on loghost finds.
# Not covered: the mail (lab.sh sends one for another alarm).

machine web vmbr30 10.10.30.10/16
machine loghost vmbr30 10.10.50.20/16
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
