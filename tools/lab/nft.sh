# The firewall of the lab with Linux: the boxes "Dasselbe mit nftables". Sourced by run.sh.

start_linux_fw() {  # the computers of chapter "lab" with fw as a Debian machine: ens18 LAN, ens19 guests, ens20 DMZ, ens21 internet
    local name
    machine fw vmbr10 10.10.10.1/24
    cable fw ens19 vmbr20 10.10.20.1/24
    cable fw ens20 vmbr30 10.10.30.1/24
    cable fw ens21 vmbr60 198.51.100.2/24
    on fw sysctl -qw net.ipv4.ip_forward=1
    machine admin vmbr10 10.10.10.10/24 10.10.10.1
    machine guest vmbr20 10.10.20.10/24 10.10.20.1
    machine web vmbr30 10.10.30.10/24 10.10.30.1
    machine internet vmbr60 198.51.100.1/24
    for name in fw admin guest web; do listen $name 22 3000; done
}

nft_lab() {  # the rule set of chapter "setting-up-pf", with the name of the interface to the internet
    block '#!/usr/sbin/nft -f' setting-up-pf | sed 's/^define web /define outside = "ens21"\n&/'
}

nft_add() {  # nft_add first|last|table CHAIN: puts standard input into a rule set in the file "ruleset"
    # first: before all rules of the chain, last: before its line with "limit" or at its end,
    # table: before this chain
    cat > "$WORK/lines"
    awk -v where="$1" -v chain="$2" -v lines="$WORK/lines" '
        function put(  line) { while ((getline line < lines) > 0) print line; done = 1 }
        $1 == "chain" && $2 == chain { if (where == "table") put(); inside = 1 }
        inside && !done && where == "last" && (/^    limit/ || /^  }/) { put() }
        { print }
        inside && !done && where == "first" && /type .* hook/ { put() }
        /^  }/ { inside = 0 }' "$WORK/ruleset" > "$WORK/ruleset.new" && mv "$WORK/ruleset.new" "$WORK/ruleset"
}

nft_rules() {  # nft_rules TEXT: loads the file "ruleset" on fw and forgets old connections
    put fw /etc/nftables.conf < "$WORK/ruleset"
    works "nftables loads $1" on fw sh -c 'nft -c -f /etc/nftables.conf && nft -f /etc/nftables.conf'
    on fw conntrack -F 2>/dev/null
}

session() {  # session FROM ADDRESS PORT FILE [SOURCE]: a connection to echo_on that sends a line every second
    on "$1" sh -c '{ for i in $(seq 30); do echo $i; sleep 1; done; } | timeout 32 nc ${3:+-s $3} $1 $2' sh "$2" "$3" "${5:-}" > "$4" 2>/dev/null &
}

echo_on() {  # echo_on MACHINE PORT: replaces the service there, sends back every line
    on "$1" pkill -f " $2\$"
    background "$1" python3 -c 'import socketserver, sys
class Echo(socketserver.StreamRequestHandler):
    def handle(self):
        for line in self.rfile:
            self.wfile.write(line)
class Server(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
Server(("", int(sys.argv[1])), Echo).serve_forever()' "$2"
    wait_for 10 on "$1" nc -z 127.0.0.1 "$2"
}

answers() {  # answers FILE: "none" or "some" new lines in the file of a session within four seconds
    local before
    before=$(wc -l < "$1")
    sleep 4
    [ "$(wc -l < "$1")" -gt "$before" ] && echo some || echo none
}
