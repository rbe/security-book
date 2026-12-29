# Proves: what other users see of a secret, the errors that run on without "set -euo pipefail", what
#   flock refuses, what ShellCheck finds in the inherited script, the report with its three faults, the unit files.
# Not covered: the fence and the credentials of systemd itself, the timer. A directory made here
#   stands for the one that systemd hands to the service.

machine web vmbr30 10.10.30.10/24
on web sh -c 'id jonas > /dev/null 2>&1 || useradd -m jonas'
as_jonas() { on web runuser -u jonas -- "$@"; }

echo "--- Who reads along"
background web sh -c 'sleep 20; :' --password=secret
background web env TOKEN=lab-token sleep 21
sleep 1
has "an argument is visible to everybody" 'password=secret' as_jonas ps -eo args
fails "the environment is not" as_jonas sh -c 'cat /proc/$(pgrep -f "^sleep 21")/environ'

echo "--- Errors that run on"
run() { on web bash -c "$1"; echo "exit $?"; }
is "without pipefail the backup looks fine" "exit 0" run 'set -eu; false | gzip > /tmp/x.gz'
is "with pipefail it fails" "exit 1" run 'set -euo pipefail; false | gzip > /tmp/x.gz'
has "set -u stops at the mistyped name" 'TARGTE: unbound variable' run 'set -u; TARGET=/srv; echo $TARGTE/old'
background web runuser -u jonas -- sh -c 'cd; exec flock --nonblock report.lock sleep 20'
sleep 1
is "flock refuses the second run" 1 on web su - jonas -c "$(commands 'second run')"
is "without quotes one file becomes two" "2 1" on web bash -c 'f="Plan North.pdf"; set -- $f; a=$#; set -- "$f"; echo "$a $#"'

echo "--- Part A: the inherited script (only read, never started)"
block 'curl http://portal.example/helper.sh' | put web /tmp/report.sh
has "ShellCheck finds the unused TARGET" 'TARGET appears unused.*SC2034' on web shellcheck -f gcc /tmp/report.sh
has "and the unchecked cd" 'SC2164' on web shellcheck -f gcc /tmp/report.sh
fails "it says nothing about the password or line 6" on web sh -c 'shellcheck -f gcc /tmp/report.sh | grep -E ":(3|6):"'

echo "--- Parts B to E: the new script"
block '# Sends the disk report to the portal' | put web /usr/local/bin/send-report
on web chmod 755 /usr/local/bin/send-report
is "ShellCheck has nothing to say" "" on web shellcheck /usr/local/bin/send-report
block 'class Portal' | put web /home/jonas/portal.py
portal() { background web runuser -u jonas -- python3 -u /home/jonas/portal.py; wait_for 10 on web nc -z 127.0.0.1 8080; }
portal
on web sh -c "mkdir /tmp/cred; $(commands 'install -m 600 /dev/null' | sed -n 1,2p); cp /etc/send-report.token /tmp/cred/token"
report() { on web env CREDENTIALS_DIRECTORY=/tmp/cred REPORT_URL=http://127.0.0.1:8080/ "${1:-/usr/local/bin/send-report}"; }
works "the report arrives" report
has "with the right token" 'known sender' on web cat /var/log/test.log
fails "nobody else reads the token" as_jonas cat /etc/send-report.token
on web sh -c 'sed "s/^curl /sleep 5\ncurl /" /usr/local/bin/send-report > /tmp/slow; chmod 755 /tmp/slow'
report /tmp/slow & slow=$!; sleep 2
has "the script is in the list of processes" '/tmp/slow' as_jonas ps -eo args
fails "its token is not" sh -c 'grep lab-token' < <(as_jonas ps -eo args)
wait $slow
on web sh -c 'echo wrong > /tmp/cred/token'
has "wrong token" 'curl: \(22\) The requested URL returned error: 403' report
on web sh -c 'echo lab-token > /tmp/cred/token; pkill -f portal.py'
has "no receiver" 'curl: \(7\) Failed to connect' report
on web sh -c 'sed "s/\"\$url\"$/\"\$ulr\"/" /usr/local/bin/send-report > /tmp/typo; chmod 755 /tmp/typo'
has "a mistyped variable" 'ulr: unbound variable' report /tmp/typo
is "no temporary files stay" "" on web sh -c 'ls -d /tmp/tmp.* 2>/dev/null'

echo "--- The units"
block 'ExecStart=/usr/local/bin/send-report' | put web /etc/systemd/system/send-report.service
block 'OnCalendar=' | put web /etc/systemd/system/send-report.timer
is "systemd accepts service and timer" "" on web systemd-analyze verify /etc/systemd/system/send-report.{service,timer}
