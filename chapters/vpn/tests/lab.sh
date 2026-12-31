# Proves: remote access with WireGuard and its three proofs, what an eavesdropper sees, the
#   stolen laptop, names through the tunnel, the maintenance zone with an open session, the MTU rule, a
#   tunnel to a branch played by Linux, a valid file for iked.
# Not covered: IPsec with a real partner, clients on Windows, macOS and phones, a changing public address.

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
{ lab_rules; block 'port 51820    # (7)'; block 'port 53 # (19)'; block '# (15)'; } | rules "rules 7, 8, 19 and the empty anchor 15"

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

echo "--- Names through the tunnel"
block 'interface: 10.10.40.1' | put fw /tmp/lines
fw sh -c 'awk "{ print } /^server:/ { while ((getline line < \"/tmp/lines\") > 0) print line }" /var/unbound/etc/unbound.conf > /tmp/u && cp /tmp/u /var/unbound/etc/unbound.conf'
works "unbound accepts the lines and starts" fw sh -c "$(commands 'rcctl restart unbound' | sed 's/^pfctl .*//')"
question() { on guest sh -c "$(commands 'dig +short @10.10.40.1' | sed -n "$1p") 2>/dev/null | grep -v '^;'"; }
is "the laptop gets the internal name through the tunnel" 10.10.30.10 question 1
is "from the guest network there is no answer" "" question 2
works "fw answers ping in the tunnel (rule 2)" on guest ping -c 1 -W 5 10.10.40.1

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

echo "--- A branch: guest plays its firewall"
on guest sh -c 'wg-quick down office; ip link add branch0 type dummy; ip addr add 10.30.10.1/24 dev branch0; ip link set branch0 up' 2>/dev/null
{ echo "wgkey $secret"; echo 'wgport 51820'; echo 'inet 10.10.40.1 255.255.255.0'
  block 'wgendpoint 198.51.100.7' | sed "s|PUBLIC_KEY_BRANCH|$spare|; s/198.51.100.7/10.10.20.10/"; } | put fw /etc/hostname.wg0
fw sh -c 'ifconfig wg0 destroy; sh /etc/netstart wg0'
{ echo '[Interface]'; echo "PrivateKey = $(on guest cat /etc/wireguard/ersatz)"; echo 'ListenPort = 51820'; echo 'Address = 10.10.42.2/24'
  echo '[Peer]'; echo "PublicKey = $server"; echo 'AllowedIPs = 10.10.42.1/32, 10.10.10.0/24'; } | put guest /etc/wireguard/branch.conf
on guest wg-quick up branch > wg-quick.log 2>&1
works "fw reaches the network of the branch through the tunnel" fw ping -c 1 -w 10 -I 10.10.42.1 10.30.10.1
has "over the route in the file" '10.10.42.2' fw route -n get 10.30.10.1
fails "without a rule, the branch does not reach admin" on guest nc -z -w 3 -s 10.30.10.1 10.10.10.10 22
on guest wg-quick down branch 2> /dev/null

echo "--- Checked for valid syntax only"
{ lab_rules; block 'match on wg0 scrub'; } | rules "the rule for the MTU"
block 'ikev2 "branch"' | put fw /etc/iked.conf
works "iked accepts the example" fw sh -c 'chmod 600 /etc/iked.conf; iked -n'

