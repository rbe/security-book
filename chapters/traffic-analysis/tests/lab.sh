# Proves: the three cases as they look in a capture, where the packet stops, what an eavesdropper
#   sees with and without TLS, the inventory of the lab before there are rules, a scan seen from web.
# Not covered: Wireshark with its windows.

start_lab
for name in admin guest web; do sshd_on $name; done
on web sh -c "mkdir -p /var/www/html; $(commands 'systemctl start nginx' | sed '/^systemctl/d')"
listen web 3000
# The default page of Debian also listens on IPv6, which not every host has
has_ipv6 || on web sed -i '/\[::\]/d' /etc/nginx/sites-available/default
on web nginx
wait_for 10 on web nc -z 127.0.0.1 80

capture() {  # capture MACHINE FILE FILTER...: records until captured
    local machine=$1 file=$2
    shift 2
    on "$machine" timeout 60 tcpdump -Uni ens18 -w "$file" "$@" > /dev/null 2>&1 &
    capturing=$!
    sleep 2
}
captured() {  # captured MACHINE: ends the recording, after the last packets have reached the file
    sleep 2
    on "$1" pkill -INT -x tcpdump
    wait $capturing
}
flags() { on "$1" tcpdump -nr "$2" 2>/dev/null | grep -o 'Flags \[[^]]*\]' | tr -d '\n' | sed 's/Flags //g'; }

echo "--- Before: fw does not forward yet (case 3, exercise parts B and C)"
capture admin /root/fall3.pcap host 10.10.30.10
on fw sh -c 'timeout 10 tcpdump -lni vio0 host 10.10.30.10 > /tmp/vio0 2>/dev/null &
    timeout 10 tcpdump -lni vio2 host 10.10.30.10 > /tmp/vio2 2>/dev/null &' < /dev/null
sleep 1
fails "no answer" on admin curl -s -m 5 http://10.10.30.10/projects.html
captured admin
has "case 3: only [S], several times" '^\[S\]\[S\]\[S\]' flags admin /root/fall3.pcap
has "the packet arrives at vio0" '10.10.10.10.* > 10.10.30.10.80: S' fw cat /tmp/vio0
is "it never leaves at vio2" "" fw cat /tmp/vio2

echo "--- Forwarding on: cases 1 and 2"
has "sysctl as printed" 'net.inet.ip.forwarding: 0 -> 1' fw sh -c "$(commands 'net.inet.ip.forwarding: 0 -> 1')"
capture admin /root/http.pcap host 10.10.30.10
has "case 1: the page arrives" 'project list' on admin sh -c "$(commands 'curl -s http://10.10.30.10/projects.html')"
fails "case 2: nobody listens" on admin curl -s http://10.10.30.10:8080/
captured admin
on admin sh -c 'tcpdump -nr http.pcap -w fall1.pcap tcp port 80; tcpdump -nr http.pcap -w fall2.pcap tcp port 8080' 2>/dev/null
has "case 1: handshake, data, end" '^\[S\]\[S\.\]\[\.\]\[P\.\].*\[FP?\.\].*\[F\.\]' flags admin /root/fall1.pcap
is "case 2: [S], then [R.]" "[S][R.]" flags admin /root/fall2.pcap

echo "--- What an eavesdropper sees"
has "HTTP: the page can be read" 'Secret project list' on admin tcpdump -Anr fall1.pcap
has "HTTP: the software can be read" 'Server: nginx' on admin tcpdump -Anr fall1.pcap
on web sh -c "$(commands 'openssl s_server -accept 8443 -key key.pem -cert certificate.pem -www' keys-and-certificates | sed '/s_server/d')" 2> /dev/null
background web sh -c "$(commands 'cert ../certificate.pem -WWW' | tr '\n' ';')"
wait_for 10 on web nc -z 127.0.0.1 8443
on web cat certificate.pem | put admin /root/certificate.pem
capture admin /root/tls.pcap tcp port 8443
has "HTTPS: the client gets the page" 'project list' \
    on admin sh -c "$(commands 'scp 10.10.30.10:certificate.pem .' | sed '/^scp/d')"
fails "the key is not handed out" on admin sh -c 'curl -s --cacert certificate.pem https://web.lab.example:8443/../key.pem --path-as-is | grep "PRIVATE KEY"'
captured admin
has "HTTPS: the name can be read" 'Client Hello \(SNI=web.lab.example\)' on admin tshark -r tls.pcap -d tcp.port==8443,tls -Y tls
fails "HTTPS: the page cannot" on admin sh -c 'tcpdump -Anr tls.pcap 2>/dev/null | grep -i -e "project list" -e projects.html'

echo "--- Part D: the lab before there are rules"
found() { on admin sh -c 'for net in 10 20 30; do nmap -n -sn $1 -oG - 10.10.$net.0/24; done' sh "${1:-}" | awk '/Status: Up/ { print $2 }' | sort | tr '\n' ' '; }
is "six addresses" "10.10.10.1 10.10.10.10 10.10.20.1 10.10.20.10 10.10.30.1 10.10.30.10 " found -PE
has "without -PE the firewall answers for addresses that do not exist" '10.10.20.77' found
is "web: SSH and the application" "22 open, 3000 open" ports admin 10.10.30.10 22,3000
prove guest fw 10.10.20.1 22 open

echo "--- Part E: both sides of a scan"
capture web /root/scan.pcap host 10.10.10.10
on admin nmap -n -Pn -sS -p 22,23 10.10.30.10 > /dev/null
captured web
scan() { on web tcpdump -nr scan.pcap "port $1" 2>/dev/null | grep -o 'Flags \[[^]]*\]' | tr -d '\n' | sed 's/Flags //g'; }
is "SYN scan, open port: broken off" "[S][S.][R]" scan 22
is "SYN scan, closed port" "[S][R.]" scan 23
has "the filter for new connections finds both" '^2$' on web sh -c "$(commands 'tcp[tcpflags] & (tcp-syn|tcp-ack) == tcp-syn' |
    sed 's/-ni ens18/-nr scan.pcap/') 2>/dev/null | wc -l"
capture web /root/scan.pcap host 10.10.10.10
on admin nmap -n -Pn -sT -p 22 10.10.30.10 > /dev/null
captured web
has "connect scan: the handshake is completed" '^\[S\]\[S\.\]\[\.\]' scan 22
