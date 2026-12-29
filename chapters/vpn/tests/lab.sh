# Proves: remote access with WireGuard and its three proofs, what an eavesdropper sees, the
#   stolen laptop, the maintenance zone with an open session, the MTU rule, valid site-to-site files.
# Not covered: a tunnel between two sites, IPsec with a real partner, clients on Windows, macOS and phones.

start_lab
for name in admin web; do listen $name 22 3000; done

echo "--- Remote access, steps 2 to 5"
key() { on guest sh -c "umask 077; wg genkey | tee /etc/wireguard/$1 | wg pubkey"; }
on guest mkdir -p /etc/wireguard
laptop=$(key privat) technician=$(key techniker) spare=$(key ersatz)
secret=$(fw openssl rand -base64 32)
{
    block 'wgkey PRIVATE_KEY_FW' | sed "s|PRIVATE_KEY_FW|$secret|"
    block 'wgdescr "jonas-laptop"' | sed "s|PUBLIC_KEY_LAPTOP|$laptop|"
    block 'PUBLIC_KEY_TECHNICIAN' | sed "s|PUBLIC_KEY_TECHNICIAN|$technician|"
    echo "wgpeer $spare wgaip 10.10.40.3/32"
} | put fw /etc/hostname.wg0
fw sh -c "$(commands 'chmod 640 /etc/hostname.wg0')" > wgpubkey
has "fw shows its public key" 'wgpubkey' cat wgpubkey
server=$(awk '/wgpubkey/ { print $2 }' wgpubkey)
{ lab_rules; block 'port 51820    # (7)'; block '# (15)'; } | rules "rules 7, 8 and the empty anchor 15"

connect() {  # connect KEYFILE ADDRESS: connects guest with this key
    on guest sh -c 'wg-quick down office 2>/dev/null'
    block 'Endpoint = 10.10.20.1:51820' | sed "s|PRIVATE_KEY_LAPTOP|$(on guest cat "/etc/wireguard/$1")|
        s|PUBLIC_KEY_FW|$server|; s|10.10.40.2/32|$2/32|" | put guest /etc/wireguard/office.conf
    on guest wg-quick up office > wg-quick.log 2>&1
}
connect privat 10.10.40.2
has "the laptop is connected" 'interface: office' on guest wg show

echo "--- Step 6: the three proofs"
while IFS='|' read -r attempt state rule; do
    set -- $attempt
    prove guest "$5 through the tunnel" "$5" "$4" "$state"
done < <(table '| Attempt through the tunnel |')
has "there was a handshake" 'latest handshake' on guest wg show
on fw tcpdump -ni vio1 -c 6 host 10.10.20.10 > outside.log 2>/dev/null &
on fw tcpdump -ni wg0 -c 2 tcp > inside.log 2>/dev/null &
sleep 3
ports guest 10.10.30.10 22 > /dev/null
sleep 3; ports guest 10.10.30.10 22 > /dev/null; sleep 3
has "outside: only UDP to port 51820" '10.10.20.10.*10.10.20.1.51820' cat outside.log
is "outside: nothing else" "" grep -v -e 51820 -e arp outside.log
has "inside: the real connection" '10.10.40.2.* > 10.10.30.10.22' cat inside.log

echo "--- Exercise, part C: the stolen laptop"
fw sh -c "$(commands 'ifconfig wg0 -wgpeer' | sed "s|PUBLIC_KEY_LAPTOP|$laptop|")"
prove guest "web with the stolen key" 10.10.30.10 22 filtered
connect ersatz 10.10.40.3
prove guest "web with another device" 10.10.30.10 22 open

echo "--- Exercise, part D: open on call"
connect techniker 10.10.41.2
block 'pass in log on wg0 inet proto tcp from 10.10.41.2' | put fw /etc/pf.maintenance
prove guest "web before opening" 10.10.30.10 22 filtered
works "the anchor is loaded, the end is planned with at" fw sh -c "$(commands 'at now + 2 hours')"
has "at knows the job" 'root' fw atq
prove guest "web while open" 10.10.30.10 22 open
prove guest "another port while open" 10.10.30.10 3000 filtered
prove guest "fw while open" 10.10.20.1 22 filtered
background guest sh -c 'sleep 300 | nc 10.10.30.10 22'
sleep 3
fw pfctl -q -a maintenance -F rules
prove guest "web after closing" 10.10.30.10 22 filtered
is "the open session survives -F rules" 1 connections 10.10.41.2
fw pfctl -q -k 10.10.41.2
is "pfctl -k ends it" 0 connections 10.10.41.2

echo "--- Checked for valid syntax only"
{ lab_rules; block 'match on wg0 scrub'; } | rules "the rule for the MTU"
block 'ikev2 "branch"' | put fw /etc/iked.conf
works "iked accepts the example" fw sh -c 'chmod 600 /etc/iked.conf; iked -n'
{ block 'wgkey PRIVATE_KEY_FW' | sed "s|PRIVATE_KEY_FW|$secret|; s/51820/51821/; s/10.10.40.1/10.10.42.1/"
  block 'wgendpoint 198.51.100.7' | sed "s|PUBLIC_KEY_BRANCH|$spare|"; } | put fw /etc/hostname.wg1
fw sh -c 'route -qn add default 10.10.10.10; chmod 640 /etc/hostname.wg1; sh /etc/netstart wg1' > site.log 2>&1
has "the peer of the branch is accepted" 'wgendpoint 198.51.100.7 51820' fw ifconfig wg1
