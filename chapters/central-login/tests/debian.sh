# Proves: the domain with Samba, password rules, Protected Users, joining with an account that can
#   do nothing else, who may log in where, the back door with SSH keys and how it is closed, the
#   emergency account, the backup, both messages in the log, an old ticket after each change of the
#   krbtgt key, the restore on a new domain controller and joining again.
# Not covered: Windows, LAPS, Entra ID, Proxmox VE, a restart, loginctl.

domain=ad.lab.example
password=Lab-$(openssl rand -hex 8)
machine accounts vmbr10 10.10.10.5/24
machine office vmbr10 10.10.10.30/24
machine admin vmbr10 10.10.10.10/24
for name in accounts office admin; do block 'search ad.lab.example' | sed '1d;/^accounts#/,$d' | put $name /etc/resolv.conf; done

echo "--- The domain controller"
block '10.10.10.5  accounts.ad.lab.example' | put accounts /etc/hosts
start_dc() {  # start_dc MACHINE: starts the domain controller there again
    on "$1" pkill -x samba && sleep 1
    background "$1" samba --foreground --no-process-group
    wait_for 60 on "$1" nc -z 10.10.10.5 389
    wait_for 60 on "$1" nc -z 10.10.10.5 445
}
winbind_on() {  # winbind_on MACHINE: the service that knows the accounts of the domain
    on "$1" pkill -x winbindd && sleep 1
    background "$1" winbindd --foreground --no-process-group
    wait_for 20 on "$1" wbinfo -p
}
run() { on "$1" sh -c "$2"; }
# The commands of a block. samba-tool gets the password that it would ask for
typed() { commands "$1" | sed -e '/systemctl/d' -e 's/^samba-tool user create \([a-z-]*\)/& '$password/; }
works "provisioning as printed" run accounts "$(typed 'samba-tool domain provision' | sed "s/--dns-backend=/--adminpass=$password &/")"
start_dc accounts
has "the server answers for the domain" "$(block 'host -t SRV _ldap' | tail -1)" run accounts "$(typed 'host -t SRV _ldap' | tail -1)"
show() { run accounts "$(typed 'domain passwordsettings show')"; }
for line in 'Password complexity: on' 'Minimum password length: 7' 'Maximum password age \(days\): 42' 'Account lockout threshold \(attempts\): 0'; do
    has "preset: $line" "$line" show
done
works "stricter rules" run accounts "$(typed 'passwordsettings set')"
for line in 'Password complexity: off' 'Minimum password length: 12' 'Maximum password age \(days\): 0' 'Account lockout threshold \(attempts\): 10'; do
    has "now: $line" "$line" show
done
works "accounts and groups" run accounts "set -e; $(typed 'samba-tool user create mira')"
netlogon() { run accounts "$(typed 'use-kerberos=off' | sed "s/jonas-adm/$1%$password/" | grep "=$2")"; }
has "before: NTLM works for jonas-adm" 'blocks' netlogon jonas-adm off
run accounts "$(typed 'addmembers "Protected Users"')" > /dev/null
has "Protected Users: no NTLM" 'NT_STATUS_ACCOUNT_RESTRICTION' netlogon jonas-adm off
has "Protected Users: Kerberos works" 'blocks' netlogon jonas-adm required
has "mira may still use NTLM" 'blocks' netlogon mira off

echo "--- Joining"
run accounts "$(typed 'samba-tool user create joiner' | head -1)" > /dev/null
sid=$(run accounts "samba-tool user show joiner | sed -n 's/^objectSid: //p'")
works "the right to add computers" run accounts "$(typed 'samba-tool user create joiner' | sed -n '3,$p' | sed "s/S-1-5-21-...-1110/$sid/")"
join() {  # join MACHINE ACCOUNT
    block 'dns_lookup_kdc' | put "$1" /etc/krb5.conf
    block 'winbind use default domain' | put "$1" /etc/samba/smb.conf
    on "$1" sh -c "$(typed 'net ads join' | head -1 | sed "s/joiner/$2%$password/")"
}
fails "mira cannot add a second name for the joining account" run accounts "samba-tool user add x $password -H ldap://accounts.$domain -U joiner%$password"
for name in office admin; do
    has "$name joins" "Joined '${name^^}' to dns domain '$domain'" join $name joiner
    winbind_on $name
    run $name "DEBIAN_FRONTEND=noninteractive $(typed 'net ads join' | tail -1)"
    has "$name: the trust secret" 'succeeded' on $name wbinfo -t
done
has "mira is known on office" '^uid=11[0-9]{3}\(mira\) gid=10513\(domain users\).*\(office\)' on office id mira
is "with the same numbers on admin" "$(on office id mira)" on admin id mira

echo "--- Who may go where?"
# "login" as on the console: PAM decides with the files that are there
login() {  # login MACHINE ACCOUNT [PASSWORD]
    on "$1" expect -f - "$2" "${3:-$password}" <<'END'
log_user 0
set timeout 20
lassign $argv account password
# "login" hangs up its terminal at the start, and sometimes expect sees that as the end: then try again
for {set try 0} {$try < 10} {incr try} {
    set pid [spawn login]
    expect {
        login: { break }
        eof    { exec kill -9 $pid; wait; after 500 }
    }
}
send "$account\r"
expect assword:
send "$password\r"
expect {
    -re {[$#] $}                  { puts yes }
    -re {incorrect|denied|failure} { puts no }
    eof                           { puts no }
    timeout                       { puts "no answer" }
}
END
}
for name in office admin; do for user in mira jonas-adm Administrator; do
    is "before: $user gets into $name" yes login $name $user
done; done
block 'require_membership_of = LAB' | put office /etc/security/pam_winbind.conf
block 'require_membership_of = LAB' | sed 's/office/server-admins/' | put admin /etc/security/pam_winbind.conf
block 'visudo -f /etc/sudoers.d' | tail -1 | put admin /etc/sudoers.d/server-admins
while IFS='|' read -r user first second; do
    is "$user on office: $first" "$first" login office "$user"
    is "$user on admin: $second" "${second%%,*}" login admin "$user"
done < <(table '| Account | `office` | `admin` |' | tr -d '*')
has "jonas-adm may use sudo on admin" '\(ALL : ALL\) ALL' on admin sudo -l -U jonas-adm

echo "--- The back door"
envelope=envelope-$(openssl rand -hex 8)
emergency="groupadd -f ssh-users; useradd -m -s /bin/bash -G ssh-users rescue; echo rescue:$envelope | chpasswd"
on admin sh -c "$emergency"
on accounts ssh-keygen -q -t ed25519 -N "" -f /root/.ssh/id_ed25519
for name in office admin; do
    for user in mira jonas-adm; do
        on accounts cat /root/.ssh/id_ed25519.pub | on $name sh -c '
            install -d -o "$1" -m 700 "/home/$1" "/home/$1/.ssh"; cat > "/home/$1/.ssh/authorized_keys"
            chown "$1" "/home/$1/.ssh/authorized_keys"; chmod 600 "/home/$1/.ssh/authorized_keys"' sh $user
    done
    sshd_on $name
done
ssh_login() {  # ssh_login METHODS ADDRESS ACCOUNT: with a key, a password or both
    on accounts expect -f - "$1" "$3@$2" "$password" <<'END'
log_user 0
set timeout 20
lassign $argv methods target password
spawn ssh -o StrictHostKeyChecking=accept-new -o PreferredAuthentications=$methods -o NumberOfPasswordPrompts=1 $target echo signed-in
expect {
    -re {assword:}       { send "$password\r"; exp_continue }
    -re {\nsigned-in}   { puts signed-in }
    eof                  { puts refused }
    timeout              { puts "no answer" }
}
END
}
run accounts "$(typed 'samba-tool user disable mira' | head -1)" > /dev/null
is "the disabled account gets in with its key" signed-in ssh_login publickey 10.10.10.30 mira
is "even on admin, without the right group" signed-in ssh_login publickey 10.10.10.10 mira
is "but not with the password" refused ssh_login password 10.10.10.30 mira
block 'AuthenticationMethods publickey,password' | put admin /etc/ssh/sshd_config.d/20-domain.conf
printf 'AllowGroups ssh-users\nPasswordAuthentication no\nPermitRootLogin no\n' | put admin /etc/ssh/sshd_config.d/10-lab.conf
works "sshd accepts both files" on admin sshd -t
sshd_on admin
run accounts 'samba-tool user enable mira' > /dev/null
while IFS='|' read -r attempt expected; do
    methods=publickey user=jonas-adm
    case $attempt in *'with both'* | *'and password'*) methods=publickey,password ;; 'only with the password') methods=password ;; mira*) user=mira ;; esac
    case $attempt in *locked) run accounts 'samba-tool user disable jonas-adm' > /dev/null; sleep 2 ;; esac
    is "$attempt" "${expected/signed in/signed-in}" ssh_login $methods 10.10.10.10 $user
    case $attempt in *locked) run accounts 'samba-tool user enable jonas-adm' > /dev/null ;; esac
done < <(table '| Attempt | Result |')

echo "--- Both messages"
on accounts sed -i "/^\[global\]/a $(block 'auth_audit:3' | sed 's/^ *//')" /etc/samba/smb.conf
log=/var/log/samba/log.samba
on accounts sh -c 'pkill -x samba; sleep 1; samba -D'  # as a daemon it writes the log file
wait_for 60 on accounts nc -z 10.10.10.5 389
sleep 5
on admin smbclient //accounts.$domain/netlogon -U Administrator%wrong -c ls > /dev/null 2>&1
has "the account of the envelope was used" 'Auth: .*Administrator.*NT_STATUS_WRONG_PASSWORD.*10.10.10.10' on accounts cat $log
works "part F: a new member of Domain Admins" on admin sh -c "$(typed '-H ldap://accounts' | sed "s/-U Administrator/&%$password/")"
has "is in the log with its origin" 'Group Change \[Added\].*Remote host \[ipv4:10.10.10.10:.*CN=Domain Admins.*(CN=mira|CN=Mira)' on accounts cat $log
run accounts 'samba-tool group addmembers "Domain Admins" jonas-adm' > /dev/null 2>&1
sleep 2
fails "a change by root on accounts itself is not" on accounts grep -i 'Group Change.*Domain Admins.*jonas-adm' $log

echo "--- When the login itself fails"
block 'dns_lookup_kdc' | put accounts /etc/krb5.conf
old_ticket() {  # old_ticket MACHINE FILE: asks with this ticket for a service that is new every time
    local service=$RANDOM$RANDOM
    on "$1" samba-tool spn add "probe$service/x" mira > /dev/null
    on "$1" env KRB5CCNAME="/root/$2" kvno "probe$service/x"
}
ticket() { on accounts sh -c "echo $password | KRB5CCNAME=/root/$1 kinit mira > /dev/null"; }
new_key() { run "$1" "$(typed 'setpassword krbtgt --random-password')"; }
ticket first
works "a ticket works" old_ticket accounts first
has "the key of krbtgt changes" "$(block 'setpassword krbtgt --random-password' | tail -1)" new_key accounts
new_key accounts > /dev/null 2>&1
works "after two changes the old ticket still works" old_ticket accounts first
new_key accounts > /dev/null 2>&1
fails "after three it does not" old_ticket accounts first
ticket second
works "a new ticket does" old_ticket accounts second

has "the backup" 'Backup succeeded' run accounts "$(typed 'samba-tool domain backup offline')"
on accounts pkill -x samba
is "the emergency account works without accounts" yes login admin rescue "$envelope"
is "mira does not" no login office mira

echo "--- A new domain controller"
on accounts ip link set ens18 down
machine accounts2 vmbr10 10.10.10.5/24
on accounts sh -c 'cat /srv/domain/*.tar.bz2' | put accounts2 /root/samba-backup-DATE.tar.bz2
on accounts cat /root/second | put accounts2 /root/second
printf '10.10.10.5  accounts2.%s  accounts2\n127.0.0.1 localhost\n' $domain | put accounts2 /etc/hosts
on accounts cat /etc/resolv.conf | put accounts2 /etc/resolv.conf
on accounts2 rm -f /etc/samba/smb.conf
works "the restore as printed" run accounts2 "set -e; $(typed 'samba-tool domain backup restore')"
start_dc accounts2
works "the name server knows the new one" \
    wait_for 60 on accounts2 sh -c 'host -t SRV _ldap._tcp.ad.lab.example | grep accounts2'
works "after the restore a ticket from the backup still works" old_ticket accounts2 second
new_key accounts2 > /dev/null 2>&1
fails "after one more change it does not" old_ticket accounts2 second
has "the accounts are there" jonas-adm on accounts2 samba-tool user list
works "the entry of office is deleted" on accounts2 samba-tool computer delete office
on office pkill -x winbindd
has "office joins again" "Joined 'OFFICE'" join office joiner
winbind_on office
has "and trusts the new one" 'succeeded' on office wbinfo -t
