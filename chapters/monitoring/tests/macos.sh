# Proves: a failed login appears in the unified log, only with --info and under "sshd-session".
# Not covered: everything else in the chapter, see lab.sh.

sudo launchctl load -w /System/Library/LaunchDaemons/ssh.plist 2> /dev/null
wait_for 20 nc -z 127.0.0.1 22
ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new niemand@127.0.0.1 2> /dev/null
sleep 5
search=$(commands 'log show --last 1h')
has "the failed login" 'Invalid user niemand' sudo sh -c "$search"
fails "not under the name sshd" sudo sh -c "$(echo "$search" | sed 's/sshd-session/sshd/') | grep -q 'Invalid user niemand'"
