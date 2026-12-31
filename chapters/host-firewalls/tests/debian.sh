# Proves: ufw as printed, measured from three places, and the three attempts of the exercise.
#   The scan that proves the rules of the workplaces, against a Linux computer with the same rule.
# Not covered here: Windows and macOS (own files), a restart.

start_office
sshd_on server
samba_on server
listen server 8000
works "ufw accepts the commands" on server sh -e -c "$(commands 'ufw default deny incoming' | sed 's/ufw enable/ufw --force enable/')"
while IFS='|' read -r from ssh smb; do
    case $from in Jonas*) name=jonas ;; Mira*) name=mira ;; *) name=besuch ;; esac
    is "$name: SSH $ssh, file share $smb" "22 $ssh, 445 $smb" ports $name 192.168.10.10 22,445
done < <(table '| From | Port 22 | Port 445 |')
works "ping is answered" on mira ping -c 1 -W 2 192.168.10.10
on server ufw allow from 192.168.10.0/24 to any port 445 proto tcp > /dev/null
is "with the extra permission: the office reaches the share" "445 open" ports mira 192.168.10.10 445
is "guests still do not" "445 filtered" ports besuch 192.168.10.10 445

on server ufw delete allow from 192.168.10.0/24 to any port 445 proto tcp > /dev/null
on server ufw allow from 192.168.10.20 to any port 445 proto tcp > /dev/null
scan=$(block 'nmap -Pn -p 139,445' | sed 's/^PS> //; s/ADDRESS/-n 192.168.10.10/')
has "the scan of a workplace from Mira: nothing" '^445/tcp +filtered' on mira sh -c "$scan"
is "from Mira all five are filtered" 5 sh -c "echo '$(on mira sh -c "$scan")' | grep -c ' filtered '"
has "from Jonas the share is open" '^445/tcp +open' on jonas sh -c "$scan"

echo "--- Exercise, part B"
is "1: no exception" "8000 filtered" ports mira 192.168.10.10 8000
on server ufw allow from 192.168.10.21 to any port 8000 proto tcp > /dev/null
is "2: exception for this device" "8000 open" ports mira 192.168.10.10 8000
on server ufw delete allow from 192.168.10.21 to any port 8000 proto tcp > /dev/null
on server ufw allow from 192.168.10.99 to any port 8000 proto tcp > /dev/null
is "3: exception for another address" "8000 filtered" ports mira 192.168.10.10 8000
