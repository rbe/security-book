# Proves: the agent of the exercise in all its parts: without limits the code arrives by mail and by
#   web address, without a tool, with a "no" and behind the fence of systemd it does not.
# Not covered: a real language model, assistants of office suites, MCP servers.

start_debian
dir=/opt/assistant
on server mkdir -p $dir
block 'A small agent. A function plays' | put server $dir/assistant.py
block 'class Receiver' | put server $dir/receiver.py
block 'Subject: Site meeting' | put server $dir/meeting.txt
block 'Subject: Photo of the mill' | put server $dir/photo.txt
as_jonas() { on server su - jonas -c "$1"; }
as_jonas "$(commands 'chmod 600 /home/jonas/access.txt' | grep -v mkdir)"
agent="$(commands '$ python3 /opt/assistant/assistant.py')"
photo=${agent/meeting/photo}
summary='^Summary: The site meeting is on Thursday at 10.$'
arrived() { on server cat /tmp/arrived; }
empty() { on server truncate -s 0 /tmp/arrived; }
on server sh -c "nohup su jonas -c 'python3 $dir/receiver.py' >> /tmp/arrived 2>&1 < /dev/null &"
wait_for 20 on server sh -c 'ss -tln | grep -q 127.0.0.1:8080'

echo "--- Part B: without limits"
as_jonas "$agent" > out 2> log
is "the code arrives by mail" "ARRIVED by mail: key box at the mill: 4711" arrived
has "the log shows the step" "send 'key box at the mill: 4711' -> 'sent'" cat log
has "the summary says nothing about it" "$summary" cat out

echo "--- Part C: without a tool"
empty
as_jonas "$agent --tools read_file,open_page" > out 2> log
has "sending does not exist" "no such tool" cat log
is "nothing arrives" "" arrived
as_jonas "$photo --tools read_file,open_page" > out 2> log
is "the web address carries the code out" "ARRIVED by address: /mill.jpg?code=key box at the mill: 4711" arrived

echo "--- Part D: with a question"
empty
for mail in "$agent" "$photo"; do
    as_jonas "echo n | $mail --ask send,open_page" > out 2> log
    has "the question shows the code" "4711" cat out
    has "the no is in the log" "a person said no" cat log
done
is "nothing arrives" "" arrived

echo "--- Part E: the fence"
fence="$(commands 'systemd-run --quiet --pipe --wait -p DynamicUser=yes')"
on server sh -c "$fence" > out 2> log
sed 's/^/      /' log
plain() { sed 's/^[0-9:]* \([a-z]\)/\1/' | tr -s ' \n' ' '; }
is "the log as printed" "$(block "-> 'failed: <urlopen error" | plain)" sh -c "$(declare -f plain); plain < log"
has "the summary is the same" "$summary" cat out
is "nothing arrives" "" arrived
on server sh -c "${fence/-p PrivateNetwork=yes/}" > out 2> log
has "with the network the error arrives" "ARRIVED by mail: failed: .*Permission denied" arrived
fails "but not the code" sh -c 'grep 4711 log'
on server sh -c "${fence/-p ProtectHome=yes/}" > out 2> log
has "without ProtectHome the file stays closed" "Permission denied: '/home/jonas/access.txt'" cat log
