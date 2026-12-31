# Proves: the output for the neighbour table.
# Not covered: everything else. The chapter explains attacks, this test does not carry any out.

machine jonas vmbr1 192.168.10.20/24
machine router vmbr1 192.168.10.1/24
on router ip link set ens18 address 3c:37:12:5a:0e:91
on jonas ping -c 1 -W 2 192.168.10.1 > /dev/null
has "the router has one hardware address" '^192.168.10.1 dev ens18 lladdr 3c:37:12:5a:0e:91' \
    on jonas sh -c "$(commands 'ip neigh show 192.168.10.1')"

