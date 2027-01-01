# Proves: the box for nftables with two stages: the core stays closed whatever an institute writes
#   into its chain, and the chain of an institute only opens the way into its own network.
# Not covered: real VLANs (cables with their names stand for them), 802.1X.

nets="110 130 140 150 160 190"
machine fw vmbr0 10.20.0.1/24
on fw sysctl -qw net.ipv4.ip_forward=1
for net in $nets; do
    cable fw "vlan$net" "vmbr$net" "10.20.$net.1/24"
    machine "v$net" "vmbr$net" "10.20.$net.10/24" "10.20.$net.1"
    listen "v$net" 22 443
done
try() { reach "v$1" "10.20.$2.10" "$3"; }  # try FROM TO PORT, with the numbers of the networks

{ cat <<'END'
flush ruleset
define users = { "vlan110", "vlan120", "vlan130", "vlan140", "vlan200", "vlan210" }
define proxy = 10.20.150.10
table inet fw {
  set core { type ipv4_addr; flags interval; elements = { 10.20.110.0/24, 10.20.160.0/24 } }
  set labs { type ipv4_addr; flags interval; elements = { 10.20.130.0/24, 10.20.140.0/24 } }
END
  block 'jump labs_target'; echo '}'; } > ruleset
nft_rules "the two stages"
is "a user reaches the proxy" open try 110 150 443
is "but not the core" closed try 130 160 443
is "computer science does not reach physics" closed try 140 130 443
is "the administration reaches physics" open try 190 130 22

printf '%s\n' 'flush chain inet fw physics' \
    'add rule inet fw physics ip saddr 10.20.140.0/24 tcp dport 443 accept' | on fw nft -f -
is "the file of the institute opens its own network" open try 140 130 443
is "only for this port" closed try 140 130 22
printf '%s\n' 'flush chain inet fw informatics' 'add rule inet fw informatics tcp dport 22 accept' | on fw nft -f -
is "physics gets as far as computer science allows" open try 130 140 22
printf '%s\n' 'flush chain inet fw physics' 'add rule inet fw physics accept' | on fw nft -f -
is "even with accept for everything: the core stays closed" closed try 130 160 443
is "and so does the network of computer science" closed try 130 140 443
