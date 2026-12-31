# The virtual machines of the lab. The first start builds the disk image in the cache.
# With /dev/kvm this takes minutes, without it about ten.

accel="-accel tcg,thread=multi"
[ -w /dev/kvm ] && accel="-accel kvm -cpu host"
KEY=$CACHE/ssh-key
SSH="ssh -q -i $KEY -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=20"  # without KVM the machines answer slowly
# All commands for a machine share one connection, because each new one costs up to a second. boot() opens it.
# Without it, ssh opens one of its own
SSH="$SSH -o ControlPath=$WORK/ssh-%p -o ServerAliveInterval=15"

fetch() {  # fetch URL FILE: downloads into the cache
    [ -f "$2" ] || { curl -fsSL -o "$2.part" "$1" && mv "$2.part" "$2"; }
}

lab_key() {
    [ -f "$KEY" ] || ssh-keygen -q -t ed25519 -N "" -C lab -f "$KEY"
}

# --- fw, fw2 and clients, three machines with OpenBSD --------------------------
# "clients" stands for computers in several networks, each in a routing domain of its own. It is
# there for IPv6 and VLANs, because not every Linux kernel has both.
# vio0 to vio3 hang on the bridges of the lab. vio4 is only for the tests: it belongs to the
# interface group "lo", so that "set skip on lo" of the book keeps it reachable.

declare -A SSH_PORT=([fw]=2201 [fw2]=2202 [clients]=2203 [server]=2204) QEMU

test_nic() { echo "-nic user${2:+,$2},model=virtio-net-pci,mac=52:54:00:00:00:1f,hostfwd=tcp:127.0.0.1:${SSH_PORT[$1]}-:22"; }

lab_nics() {  # lab_nics NAME: creates NAME0 to NAME3, not connected yet
    local number
    for number in 0 1 2 3; do
        ip link show "$1$number" >/dev/null 2>&1 || ip tuntap add "$1$number" mode tap
        echo "-nic tap,ifname=$1$number,script=no,downscript=no,model=virtio-net-pci,mac=52:54:00:00:00:1$number"
    done
}

connect_nics() {  # connect_nics NAME: puts them on the bridges
    local number=0 bridge
    for bridge in vmbr10 vmbr20 vmbr30 vmbr50; do
        bridge $bridge
        ip link set "$1$number" master $bridge up
        number=$((number + 1))
    done
}

openbsd() {  # openbsd NAME COMMAND...: every argument in single quotes, its shell is not bash
    local line="" word quote="'\\''" port=${SSH_PORT[$1]}
    shift
    for word in "$@"; do line="$line '${word//"'"/$quote}'"; done
    $SSH -p "$port" root@127.0.0.1 "$line"
}
fw() { openbsd fw "$@"; }

install_openbsd() {  # leaves a stopped machine with a saved, running state called "ready"
    local short=${OPENBSD/./} url=https://cdn.openbsd.org/pub/OpenBSD/$OPENBSD/amd64 disk=$1
    fetch "$url/install$short.iso" "$CACHE/install$short.iso" && fetch "$url/SHA256" "$CACHE/SHA256-$OPENBSD" &&
        (cd "$CACHE" && sha256sum --quiet --ignore-missing -c "SHA256-$OPENBSD") || return 1
    lab_key
    mkdir -p "$WORK/www"
    sed "s|PUBLIC_KEY|$(cat "$KEY.pub")|" $BOOK/tools/lab/install.conf > "$WORK/www/install.conf"
    python3 -m http.server --bind 127.0.0.1 --directory "$WORK/www" 8900 >/dev/null 2>&1 &
    local server=$!
    qemu-img create -q -f qcow2 "$disk.part" 32G  # with 16 GB, /usr is too small (chapter "lab")
    # shellcheck disable=SC2086
    expect $BOOK/tools/lab/install.exp qemu-system-x86_64 $accel -m 1024 -smp 2 -nographic -no-reboot \
        -drive "file=$disk.part,if=virtio" -cdrom "$CACHE/install$short.iso" -boot d \
        -nic user,model=virtio-net-pci > "$CACHE/install.log" 2>&1
    local rc=$?
    kill $server
    grep -q 'file system is full' "$CACHE/install.log" && rc=1
    [ $rc -eq 0 ] || { tail -5 "$CACHE/install.log"; return 1; }

    # First start with the test interface alone: give the interfaces their addresses
    # shellcheck disable=SC2046
    boot fw "$disk.part" $(test_nic fw) && fw sh -s <<'END'
rm -f /etc/hostname.* /etc/mygate
echo 'inet 10.10.10.1 255.255.255.0' > /etc/hostname.vio0
echo 'inet 10.10.20.1 255.255.255.0' > /etc/hostname.vio1
echo 'inet 10.10.30.1 255.255.255.0' > /etc/hostname.vio2
printf 'inet 10.0.2.15 255.255.255.0\ngroup lo\n' > /etc/hostname.vio4
chmod 640 /etc/hostname.*
rcctl disable sndiod smtpd slaacd resolvd dhcpleased
END
    fw halt -p
    wait ${QEMU[fw]}
    # Second start with all interfaces: save the running machine
    # shellcheck disable=SC2046
    boot fw "$disk.part" $(lab_nics fw) $(test_nic fw) || return 1
    fw sh -c 'sleep 60; sync'  # the relinking after the first start
    monitor "savevm ready"
    monitor quit
    wait ${QEMU[fw]}
    mv "$disk.part" "$disk"
}

monitor() { printf '%s\n' "$1" | nc -N -U "$WORK/fw.monitor" >/dev/null 2>&1; sleep 1; }

boot() {  # boot NAME DISK OPTIONS...: starts QEMU and waits for SSH
    local name=$1 disk=$2 start
    shift 2
    # Without KVM, QEMU 10 now and then aborts while a machine starts ("iotlb_to_section"). Then start again
    for start in 1 2 3; do
        # shellcheck disable=SC2086
        qemu-system-x86_64 $accel -m ${memory:-1024} -smp 2 -display none -drive "file=$disk,if=virtio,format=qcow2" \
            -serial "file:$WORK/$name.console" -monitor "unix:$WORK/$name.monitor,server=on,wait=off" "$@" &
        QEMU[$name]=$!
        wait_for 400 up_or_dead "$name"
        kill -0 ${QEMU[$name]} 2>/dev/null && break
        echo "      QEMU stopped, start $start of $name"
    done
    on "$name" true || return 1
    $SSH -M -N -f -p "${SSH_PORT[$name]}" root@127.0.0.1 > /dev/null 2>&1 < /dev/null
    on "$name" true
}

up_or_dead() { on "$1" true || ! kill -0 ${QEMU[$1]} 2>/dev/null; }

# shellcheck disable=SC2120
start_fw() {  # start_fw [fw2|clients]: a firewall in the state right after its installation in chapter "lab"
    local name=${1:-fw} disk=$CACHE/openbsd-$OPENBSD.qcow2
    if [ ! -f "$disk" ]; then
        echo "      Installing OpenBSD $OPENBSD, once"
        install_openbsd "$disk" || { result "OpenBSD $OPENBSD is installed" failed; return 1; }
    fi
    cp --reflink=auto "$disk" "$WORK/$name.qcow2"
    # shellcheck disable=SC2046
    boot "$name" "$WORK/$name.qcow2" $(lab_nics "$name") $(test_nic "$name") -loadvm ready ||
        { result "$name starts" failed "$(tail -5 "$WORK/$name.console")"; return 1; }
    set_clock "$name"
    # The others are copies of the first and need hardware addresses of its own
    [ "$name" = fw ] || on "$name" sh -c 'for nic in 0 1 2 3; do ifconfig vio$nic -inet lladdr random; done'
    connect_nics "$name"
}

start_lab() {  # fw and the three Debian computers of chapter "lab"
    lab_machine admin guest web
    # shellcheck disable=SC2119
    start_fw
}

install_debian() {  # Debian with a kernel of its own: systemd, AppArmor and containers need more than machine() has
    local disk=$1 root=$WORK/debian
    lab_key
    mmdebstrap --quiet --variant=important --include="linux-image-amd64 openssh-server \
        apparmor catatonit crun curl dbus-user-session docker-cli docker.io ipset iptables nftables nginx-light \
        passt podman ufw uidmap" \
        trixie "$root" "deb https://deb.debian.org/debian trixie main" \
        "deb https://deb.debian.org/debian-security trixie-security main" || return 1
    # shellcheck disable=SC2174
    mkdir -p -m 700 "$root/root/.ssh"
    cp "$KEY.pub" "$root/root/.ssh/authorized_keys"
    echo server > "$root/etc/hostname"
    printf '127.0.0.1 localhost\n10.10.30.10 server\n' > "$root/etc/hosts"
    printf '[Match]\nMACAddress=52:54:00:00:00:1f\n[Network]\nAddress=10.0.2.15/24\n' > "$root/etc/systemd/network/test.network"
    printf '[Match]\nMACAddress=52:54:00:00:00:10\n[Network]\nAddress=10.10.30.10/24\nGateway=10.10.30.1\n' > "$root/etc/systemd/network/lab.network"
    chroot "$root" systemctl --quiet enable systemd-networkd
    chroot "$root" systemctl --quiet disable nginx docker docker.socket
    chroot "$root" useradd -m -s /bin/bash jonas
    cp "$root"/boot/vmlinuz-* "$CACHE/debian-kernel"
    cp "$root"/boot/initrd.img-* "$CACHE/debian-initrd"
    truncate -s 16G "$disk.raw" && mkfs.ext4 -q -d "$root" "$disk.raw" && qemu-img convert -O qcow2 "$disk.raw" "$disk.part" &&
        mv "$disk.part" "$disk"
    rm -rf "$root" "$disk.raw"
}

start_debian() {  # the virtual machine "server", in the place of "web" in the lab
    local disk=$CACHE/debian-13.qcow2
    if [ ! -f "$disk" ]; then
        echo "      Installing Debian 13, once"
        install_debian "$disk" || { result "Debian 13 is installed" failed; return 1; }
    fi
    qemu-img create -q -f qcow2 -F qcow2 -b "$disk" "$WORK/server.qcow2"
    ip tuntap add server0 mode tap
    bridge vmbr30
    ip link set server0 master vmbr30 up
    # Like the lab, it has no way to the internet: restrict=on
    # shellcheck disable=SC2046
    memory=4096 boot server "$WORK/server.qcow2" -kernel "$CACHE/debian-kernel" -initrd "$CACHE/debian-initrd" \
        -append "root=/dev/vda rw console=ttyS0 quiet" $(test_nic server restrict=on) \
        -nic tap,ifname=server0,script=no,downscript=no,model=virtio-net-pci,mac=52:54:00:00:00:10 ||
        { result "server starts" failed "$(tail -5 "$WORK/server.console")"; return 1; }
}

fetch_image() {  # fetch_image NAME: fetches a container image into the cache and prints the name of the file
    local file
    file=$CACHE/$(echo "$1" | tr '/:' '__').tar
    [ -f "$file" ] || { skopeo copy --quiet "docker://$1" "docker-archive:$file.part:$1" >&2 && mv "$file.part" "$file"; }
    echo "$file"
}

image() {  # image NAME: loads a container image on "server", also for jonas
    on server sh -c 'cat > /tmp/image.tar; podman load -q -i /tmp/image.tar; chmod 644 /tmp/image.tar
        su - jonas -c "podman load -q -i /tmp/image.tar"' < "$(fetch_image "$1")"
}

unpack_image() {  # unpack_image NAME MACHINE DIRECTORY: only its files, for a machine() without Podman
    local archive=$WORK/image layer
    rm -rf "$archive"; mkdir -p "$archive"
    tar -xf "$(fetch_image "$1")" -C "$archive"
    on "$2" mkdir -p "$3"
    jq -r '.[0].Layers[]' "$archive/manifest.json" | while read -r layer; do
        on "$2" tar -xf - -C "$3" < "$archive/$layer"
    done
    jq -r '.config.Env[]' "$archive/$(jq -r '.[0].Config' "$archive/manifest.json")" | put "$2" "$3/environment"
}

set_clock() {  # set_clock NAME: without /dev/kvm the clocks of the virtual machines run slow
    on "$1" date "$(date -u +%Y%m%d%H%M.%S)" >/dev/null
}

rules() {  # rules TEXT: checks the rule set from standard input, loads it on fw, forgets old connections
    put fw /etc/pf.new
    if fw sh -c 'pfctl -nf /etc/pf.new && cp /etc/pf.new /etc/pf.conf && pfctl -f /etc/pf.conf && pfctl -F states' \
        >"$WORK/pfctl" 2>&1; then result "pf loads $1" passed
    else result "pf loads $1" failed "$(cat "$WORK/pfctl")"; fi
}

lab_rules() {  # the rule set of chapter "setting-up-pf", with forwarding
    fw sysctl -q net.inet.ip.forwarding=1
    block '# Plan: rule matrix from chapter @planning-firewalls' setting-up-pf
}

prove() {  # prove FROM TO ADDRESS PORT EXPECTED [OPTION...]: one field of a proof table, with options for nmap
    is "$1 to $2, port $4: $5" "$4 $5" ports "$1" "$3" "$4" "${@:6}"
}

prove_table() {  # prove_table HEADER [LABEL]: every row "from, to, ports, expected state" of a proof table
    local from targets to numbers number state rest other
    # admin plays another computer in the LAN, with the second address from chapter "setting-up-pf"
    other=$(commands 'nmap -n -Pn -sS -S' setting-up-pf | grep -o -m 1 -e '-S [^ ]* -e [^ ]*')
    while IFS='|' read -r from targets numbers state rest; do
        while read -r to; do for number in ${numbers//,/ }; do
            case $from in
                another*)
                    # shellcheck disable=SC2086
                    is "$from to $to, port $number: $state" "$number $state" \
                        ports admin "$(address_of "$to" admin)" "$number" $other ;;
                *) prove "$from" "$to" "$(address_of "$to" "$from")" "$number" "$state" ;;
            esac
        done; done <<< "${targets//, /$'\n'}"
    done < <(table "$@")
}

proof_table() {  # every field of the proof table in chapter "setting-up-pf"
    local from to ssh app rest address
    while IFS='|' read -r from to ssh app rest; do
        address=$(address_of "$to" "$from")
        prove "$from" "$to" "$address" 22 "$ssh"
        prove "$from" "$to" "$address" 3000 "$app"
    done < <(table '| From | To | 22 | 3000 |' setting-up-pf)
}

unbound_lines() {  # puts standard input into the section "server" of the name server on fw
    cat > "$WORK/unbound.lines"
    fw cat /var/unbound/etc/unbound.conf < /dev/null | insert_after '^server:' "$WORK/unbound.lines" > "$WORK/unbound.conf"
    put fw /var/unbound/etc/unbound.conf < "$WORK/unbound.conf"
}

pflog() {  # pflog [FILTER]: what pf logged. pflogd writes only once a minute, unless it is told to.
    # The first second gives it time to read the last packets
    fw sh -c 'sleep 1; pkill -ALRM -x pflogd; sleep 1; tcpdump -n -e -ttt -r /var/log/pflog "$@" 2>/dev/null' sh "$@"
}

pflog_new() {  # starts an empty log
    fw sh -c 'rcctl -q stop pflogd; rm -f /var/log/pflog; rcctl -q start pflogd'
}

connections() {  # connections ADDRESS [MACHINE]: number of open connections of this address on fw
    # pf keeps one state where a connection comes in and one where it leaves: count the first
    on "${2:-fw}" sh -c 'pfctl -ss | grep "<-.*ESTABLISHED:ESTABLISHED" | grep -cw "$1"' sh "${1//./\\.}"
}

client() {  # client NUMBER INTERFACE ADDRESS/PREFIX GATEWAY PORT...: a computer in routing domain NUMBER
    # An interface like vlan130 is created on vio0
    on clients sh -s "$@" <<'END'
number=$1 nic=$2 address=$3 gateway=$4
shift 4
case $address in *:*) family=inet6 ;; *) family=inet ;; esac
case $nic in vlan*) ifconfig $nic create parent vio0 vnetid ${nic#vlan} ;; esac
ifconfig $nic rdomain $number && ifconfig $nic $family $address up
route -qn -T $number add -$family default $gateway
[ $family = inet ] || sleep 3  # the address is only usable after a check for duplicates
for port in "$@"; do
    nohup route -T $number exec nc -k -l ${address%/*} $port >/dev/null 2>&1 </dev/null &
done
END
}

port() {  # port NUMBER ADDRESS PORT: open, closed or filtered, seen from this client
    on clients sh -c 'result=$(route -T "$1" exec nc -z -v -w 3 "$2" "$3" 2>&1)
        case $result in *succeeded*) echo open ;; *refused*) echo closed ;; *) echo filtered ;; esac' sh "$@"
}
