# Proves: the commands for macOS about addresses, routes, ports and programs, and the own door.
# Not covered: ping, a second device.

mac() { sed -n 's/^| macOS | `\([^`]*\)`\( als `root`\)\{0,1\}.*/\1/p' "$(chapter)"; }
mac > list
while IFS= read -r line; do has "$line" . sudo sh -c "$line"; done < list
has "the way to an address" 'interface: ' route -n get 192.0.2.10
door=$(commands 'nc -l 8000')
sh -c "$door" > door.txt &
wait_for 20 sh -c 'lsof -nP -iTCP:8000 -sTCP:LISTEN'
# A fresh Mac sometimes refuses the very first connection, so ask until the door has heard something
wait_for 20 sh -c 'curl -s -m 2 http://127.0.0.1:8000; grep GET door.txt'
has "the browser introduces itself" '^GET / HTTP/1.1' cat door.txt
