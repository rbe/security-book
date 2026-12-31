# The Debian computers of the lab. Each one has its own network, processes, host name and files
# (a layer above the files of the container), but no systemd: a test starts services itself.

declare -A PID

bridge() {  # bridge NAME: a network without a way out
    ip link show "$1" >/dev/null 2>&1 && return
    # Bridges only pass packets on: the packet filter of the host stays out of it
    sysctl -qw net.bridge.bridge-nf-call-{ip,ip6,arp}tables=0 2>/dev/null
    ip link add "$1" type bridge
    ip link set "$1" type bridge mcast_snooping 0
    ip link set "$1" up
}

machine() {  # machine NAME BRIDGE ADDRESS/PREFIX [GATEWAY]: starts a computer with the interface ens18
    local name=$1 dir=/tmp/machines/$1
    bridge "$2"
    mkdir -p "$dir"
    mountpoint -q /tmp/machines || mount -t tmpfs -o size=8g tmpfs /tmp/machines
    mkdir -p "$dir"/{upper,work,root}
    mount -t overlay overlay -o "lowerdir=/,upperdir=$dir/upper,workdir=$dir/work" "$dir/root"
    unshare --mount --uts --net --pid --ipc --fork -- sh -c '
        hostname '"$name"'
        cd '"$dir"'/root/dev && mount -t tmpfs tmpfs . && cd . && mkdir pts shm net
        for node in null zero full random urandom tty fuse net/tun; do
            touch $node && mount --bind /dev/$node $node
        done
        mount --rbind /dev/pts pts && mount -t tmpfs tmpfs shm
        ln -s pts/ptmx ptmx; ln -s /proc/self/fd fd
        ln -s fd/0 stdin; ln -s fd/1 stdout; ln -s fd/2 stderr
        mount -t proc proc '"$dir"'/root/proc
        mount -t sysfs sysfs '"$dir"'/root/sys
        mount -t tmpfs tmpfs '"$dir"'/root/run
        mount -t tmpfs tmpfs '"$dir"'/root/tmp
        mkdir -p '"$dir"'/root/book && mount --bind /book '"$dir"'/root/book
        exec chroot '"$dir"'/root sleep infinity' &
    local shell=$! tries=0
    until [ "$(cat "/proc/$(pgrep -P $shell)/comm" 2>/dev/null)" = sleep ]; do
        [ $((tries += 1)) -lt 100 ] || { result "machine $name starts" failed; return 1; }
        sleep 0.1
    done
    PID[$name]=$(pgrep -P $shell)
    ip link add "p-$name" type veth peer name ens18 netns "${PID[$name]}"
    ip link set "p-$name" master "$2" up
    on "$name" sh -c "ip link set lo up; ip addr add $3 dev ens18; ip link set ens18 up
        ${4:+ip route add default via $4}
        echo $name > /etc/hostname; printf '127.0.0.1 localhost\n${3%/*} $name\n' > /etc/hosts
        : > /etc/resolv.conf  # nobody waits for a name server that cannot be reached"
}

lab_row() {  # lab_row NAME: the row of this machine in "All machines of the lab", as number|name|bridge, address|memory|...
    table '| ID | Name |' lab | awk -F'|' -v name="$1" '$2 == name'
}

address_of() {  # address_of NAME [FROM]: the address of a computer in the lab, from the table in chapter "lab"
    case $1 in
        *[0-9].[0-9]*) echo "${1##* }" ;;  # a proof table may name the address itself: "fw 10.10.20.1"
        fw) on "$2" sh -c "ip route | awk '/default/ { print \$3 }'" ;;  # it has one in each network
        *DNS*) echo 203.0.113.9 ;;         # everything on the internet is the machine "internet"
        *server*) echo 198.51.100.1 ;;
        *) lab_row "$1" | grep -oE '10(\.[0-9]+){3}' ;;
    esac
}

lab_machine() {  # lab_machine NAME...: starts computers with the bridge and address they have in chapter "lab"
    local name address
    for name in "$@"; do
        address=$(address_of "$name")
        machine "$name" "$(lab_row "$name" | grep -o 'vmbr[0-9]*')" "$address/24" "${address%.*}.1"
    done
}

cable() {  # cable MACHINE INTERFACE BRIDGE ADDRESS/PREFIX: one more network for this computer
    bridge "$3"
    ip link add "p-$1-$2" type veth peer name "$2" netns "${PID[$1]}"
    ip link set "p-$1-$2" master "$3" up
    on "$1" sh -c "ip addr add $4 dev $2; ip link set $2 up"
}

stop_machines() {  # ends all computers, so that the next test can use their names again
    local name
    disown -a  # no messages about the services that end now
    for name in "${!PID[@]}"; do
        kill -9 "${PID[$name]}" 2>/dev/null
        umount -R "/tmp/machines/$name/root"
        rm -rf "/tmp/machines/${name:?}"
    done
    # The kernel removes the cables of ended machines with a delay, and the names must be free
    for name in $(ip -o link show type veth | grep -o ' p-[^@:]*'); do ip link del "$name" 2>/dev/null; done
    PID=()
}

on() {  # on MACHINE COMMAND...: runs a command there, also on the virtual machines
    local name=$1
    shift
    if [ -z "${PID[$name]:-}" ] && [ -n "${SSH_PORT[$name]:-}" ]; then openbsd "$name" "$@"; return; fi
    nsenter -t "${PID[$name]}" --mount --uts --net --pid --ipc --root env -i -C /root HOME=/root LANG=C.UTF-8 PATH="$PATH" "$@"
}

put() {  # put MACHINE FILE: writes standard input into a file there
    on "$1" sh -c "mkdir -p '${2%/*}' && cat > '$2'"
}

background() {  # background MACHINE COMMAND...: starts a service there
    local name=$1
    shift
    on "$name" sh -c 'mkdir -p /var/log; exec "$@" >> /var/log/test.log 2>&1' sh "$@" </dev/null 2>/dev/null &
}

as_user() {  # as_user USER MACHINE COMMAND...: runs a command there without the rights of root
    local user=$1 name=$2
    shift 2
    on "$name" setpriv --reuid "$user" --regid nogroup --clear-groups "$@"
}

ports() {  # ports MACHINE ADDRESS PORTS [OPTION...]: "22 open, 3000 filtered", scanned with nmap
    on "$1" nmap -n -Pn -sS "${@:4}" -oG - -p "$3" "$2" |
        sed -n 's/.*Ports: //p' | sed 's/\t.*//; s/, /\n/g' |
        awk -F/ '{ printf "%s%s %s", (NR > 1 ? ", " : ""), $1, $2 }'
}

reach() {  # reach MACHINE ADDRESS PORT [SOURCE]: "open", or "closed" when no connection comes about, for any reason
    # shellcheck disable=SC2086
    on "$1" nc -z -w 2 ${4:+-s $4} "$2" "$3" 2>/dev/null && echo open || echo closed
}

listen() {  # listen MACHINE PORT...: a small web server on each port, stands for the real service
    # It has no pages, or those of the directory in FILES
    local name=$1 port
    shift
    for port in "$@"; do background "$name" python3 -m http.server --directory "${FILES:-/var/empty}" "$port"; done
    on "$name" mkdir -p /var/empty
    for port in "$@"; do wait_for 15 on "$name" nc -z 127.0.0.1 "$port"; done
}

sshd_on() {  # sshd_on MACHINE: starts the SSH server with the settings that are there now
    on "$1" sh -c 'pkill -x sshd; mkdir -p /run/sshd; ssh-keygen -A >/dev/null; /usr/sbin/sshd'
    wait_for 10 on "$1" nc -z 127.0.0.1 22
}

syslog_on() {  # syslog_on MACHINE: starts rsyslog with the settings that are there now
    on "$1" sh -c 'pkill -x rsyslogd; sed -i /imklog/d /etc/rsyslog.conf; sleep 1; rm -f /run/rsyslogd.pid; rsyslogd'
}

mail_on() {  # mail_on MACHINE: a mail server there, with a mailbox for jonas
    on "$1" useradd -m jonas
    background "$1" smtpd -d
}

mailbox() { on "$1" sh -c 'cat /home/jonas/Maildir/new/* 2>/dev/null'; }  # mailbox MACHINE: all mails of jonas

has_mail() { [ -n "$(mailbox "$1")" ]; }  # has_mail MACHINE, for wait_for

start_office() {  # the office network of part II: server, NAS, Jonas, Mira, printer, router and a guest
    machine router vmbr1 192.168.10.1/24
    machine server vmbr1 192.168.10.10/24 192.168.10.1
    machine nas vmbr1 192.168.10.11/24 192.168.10.1
    machine jonas vmbr1 192.168.10.20/24 192.168.10.1
    machine mira vmbr1 192.168.10.21/24 192.168.10.1
    machine drucker vmbr1 192.168.10.50/24 192.168.10.1
    machine besuch vmbr2 192.168.20.30/24 192.168.20.1
    ip link add p-router2 type veth peer name ens19 netns "${PID[router]}"
    ip link set p-router2 master vmbr2 up
    on router sh -c 'ip addr add 192.168.20.1/24 dev ens19; ip link set ens19 up; sysctl -qw net.ipv4.ip_forward=1'
}

postgres_on() {  # postgres_on MACHINE: the forgotten database, open for the whole network
    on "$1" install -d -o postgres -g postgres /run/postgresql
    background "$1" sh -c 'exec setpriv --reuid postgres --regid postgres --init-groups \
        /usr/lib/postgresql/*/bin/postgres -c "config_file=$(ls /etc/postgresql/*/main/postgresql.conf)" -c "listen_addresses=*"'
    wait_for 20 on "$1" nc -z 127.0.0.1 5432
}

samba_on() {  # samba_on MACHINE: starts smbd with the settings that are there now
    on "$1" pkill -x smbd
    background "$1" smbd --foreground --no-process-group
    wait_for 15 on "$1" nc -z 127.0.0.1 445
}
