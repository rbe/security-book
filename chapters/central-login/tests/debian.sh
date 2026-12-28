# Proves: the domain with Samba, password rules, Protected Users, joining with an account that can
#   do nothing else, who may log in where, the back door with SSH keys and how it is closed, the
#   emergency account, the backup, both messages in the log.
# Not covered: Windows, LAPS, Entra ID, Proxmox VE, a restart, loginctl.

domain=ad.labor.example
password=Labor-$(openssl rand -hex 8)
machine konten vmbr10 10.10.10.5/24
machine buero vmbr10 10.10.10.30/24
machine admin vmbr10 10.10.10.10/24
for name in konten buero admin; do block 'search ad.labor.example' | sed '1d;/^konten#/,$d' | put $name /etc/resolv.conf; done

echo "--- The domain controller"
block '10.10.10.5  konten.ad.labor.example' | put konten /etc/hosts
start_dc() {
    on konten pkill -x samba
    sleep 1
    background konten samba --foreground --no-process-group
    wait_for 60 on konten nc -z 10.10.10.5 389
    wait_for 60 on konten nc -z 10.10.10.5 445
}
run() { on "$1" sh -c "$2"; }
# The commands of a block. samba-tool gets the password that it would ask for
typed() { commands "$1" | sed -e '/systemctl/d' -e 's/^samba-tool user create \([a-z-]*\)/& '$password/; }
works "provisioning as printed" run konten "$(typed 'samba-tool domain provision' | sed "s/--dns-backend=/--adminpass=$password &/")"
start_dc
has "the server answers for the domain" "$(block 'host -t SRV _ldap' | tail -1)" run konten "$(typed 'host -t SRV _ldap' | tail -1)"
show() { run konten "$(typed 'domain passwordsettings show')"; }
for line in 'Password complexity: on' 'Minimum password length: 7' 'Maximum password age \(days\): 42' 'Account lockout threshold \(attempts\): 0'; do
    has "preset: $line" "$line" show
done
works "stricter rules" run konten "$(typed 'passwordsettings set')"
for line in 'Password complexity: off' 'Minimum password length: 12' 'Maximum password age \(days\): 0' 'Account lockout threshold \(attempts\): 10'; do
    has "now: $line" "$line" show
done
works "accounts and groups" run konten "set -e; $(typed 'samba-tool user create mira')"
netlogon() { run konten "$(typed 'use-kerberos=off' | sed "s/jonas-adm/$1%$password/" | grep "=$2")"; }
has "before: NTLM works for jonas-adm" 'blocks' netlogon jonas-adm off
run konten "$(typed 'addmembers "Protected Users"')" > /dev/null
has "Protected Users: no NTLM" 'NT_STATUS_ACCOUNT_RESTRICTION' netlogon jonas-adm off
has "Protected Users: Kerberos works" 'blocks' netlogon jonas-adm required
has "mira may still use NTLM" 'blocks' netlogon mira off

echo "--- Joining"
run konten "$(typed 'samba-tool user create beitritt' | head -1)" > /dev/null
sid=$(run konten "samba-tool user show beitritt | sed -n 's/^objectSid: //p'")
works "the right to add computers" run konten "$(typed 'samba-tool user create beitritt' | sed -n '3,$p' | sed "s/S-1-5-21-...-1110/$sid/")"
join() {  # join MACHINE ACCOUNT
    block 'dns_lookup_kdc' | put "$1" /etc/krb5.conf
    block 'winbind use default domain' | put "$1" /etc/samba/smb.conf
    on "$1" sh -c "$(typed 'net ads join' | head -1 | sed "s/beitritt/$2%$password/")"
}
fails "mira cannot add a second name for the joining account" run konten "samba-tool user add x $password -H ldap://konten.$domain -U beitritt%$password"
for name in buero admin; do
    has "$name joins" "Joined '${name^^}' to dns domain '$domain'" join $name beitritt
    background $name winbindd --foreground --no-process-group
    wait_for 20 on $name wbinfo -p
    run $name "DEBIAN_FRONTEND=noninteractive $(typed 'net ads join' | tail -1)"
    has "$name: the trust secret" 'succeeded' on $name wbinfo -t
done
has "mira is known on buero" '^uid=11[0-9]{3}\(mira\) gid=10513\(domain users\).*\(buero\)' on buero id mira
is "with the same numbers on admin" "$(on buero id mira)" on admin id mira

echo "--- Who may go where?"
# "login" as on the console: PAM decides with the files that are there
login() {  # login MACHINE ACCOUNT [PASSWORD]
    on "$1" expect -f - "$2" "${3:-$password}" <<'END'
log_user 0
set timeout 20
lassign $argv account password
spawn login
expect login:
send "$account\r"
expect assword:
send "$password\r"
expect {
    -re {[$#] $}                  { puts ja }
    -re {incorrect|denied|failure} { puts nein }
    eof                           { puts nein }
    timeout                       { puts "no answer" }
}
END
}
for name in buero admin; do for user in mira jonas-adm Administrator; do
    is "before: $user gets into $name" ja login $name $user
done; done
block 'require_membership_of = LABOR' | put buero /etc/security/pam_winbind.conf
block 'require_membership_of = LABOR' | sed 's/buero/server-verwaltung/' | put admin /etc/security/pam_winbind.conf
block 'visudo -f /etc/sudoers.d' | tail -1 | put admin /etc/sudoers.d/server-verwaltung
while IFS='|' read -r user first second; do
    is "$user on buero: $first" "$first" login buero "$user"
    is "$user on admin: $second" "${second%%,*}" login admin "$user"
done < <(table '| Konto | `buero` | `admin` |' | tr -d '*')
has "jonas-adm may use sudo on admin" '\(ALL : ALL\) ALL' on admin sudo -l -U jonas-adm

echo "--- The back door"
envelope=Umschlag-$(openssl rand -hex 8)
emergency="groupadd -f ssh-nutzer; useradd -m -s /bin/bash -G ssh-nutzer notfall; echo notfall:$envelope | chpasswd"
on admin sh -c "$emergency"
on konten ssh-keygen -q -t ed25519 -N "" -f /root/.ssh/id_ed25519
for name in buero admin; do
    for user in mira jonas-adm; do
        on konten cat /root/.ssh/id_ed25519.pub | on $name sh -c '
            install -d -o "$1" -m 700 "/home/$1" "/home/$1/.ssh"; cat > "/home/$1/.ssh/authorized_keys"
            chown "$1" "/home/$1/.ssh/authorized_keys"; chmod 600 "/home/$1/.ssh/authorized_keys"' sh $user
    done
    sshd_on $name
done
ssh_login() {  # ssh_login METHODS ADDRESS ACCOUNT: with a key, a password or both
    on konten expect -f - "$1" "$3@$2" "$password" <<'END'
log_user 0
set timeout 20
lassign $argv methods target password
spawn ssh -o StrictHostKeyChecking=accept-new -o PreferredAuthentications=$methods -o NumberOfPasswordPrompts=1 $target echo angemeldet
expect {
    -re {assword:}       { send "$password\r"; exp_continue }
    -re {\nangemeldet}   { puts angemeldet }
    eof                  { puts abgelehnt }
    timeout              { puts "no answer" }
}
END
}
run konten "$(typed 'samba-tool user disable mira' | head -1)" > /dev/null
is "the disabled account gets in with its key" angemeldet ssh_login publickey 10.10.10.30 mira
is "even on admin, without the right group" angemeldet ssh_login publickey 10.10.10.10 mira
is "but not with the password" abgelehnt ssh_login password 10.10.10.30 mira
block 'AuthenticationMethods publickey,password' | put admin /etc/ssh/sshd_config.d/20-domaene.conf
printf 'AllowGroups ssh-nutzer\nPasswordAuthentication no\nPermitRootLogin no\n' | put admin /etc/ssh/sshd_config.d/10-labor.conf
works "sshd accepts both files" on admin sshd -t
sshd_on admin
run konten 'samba-tool user enable mira' > /dev/null
while IFS='|' read -r attempt expected; do
    methods=publickey user=jonas-adm
    case $attempt in *'mit beidem'* | *'und Passwort'*) methods=publickey,password ;; 'nur mit Passwort') methods=password ;; mira*) user=mira ;; esac
    case $attempt in *gesperrt) run konten 'samba-tool user disable jonas-adm' > /dev/null; sleep 2 ;; esac
    is "$attempt" "$expected" ssh_login $methods 10.10.10.10 $user
    case $attempt in *gesperrt) run konten 'samba-tool user enable jonas-adm' > /dev/null ;; esac
done < <(table '| Versuch | Ergebnis |')

echo "--- Both messages"
on konten sed -i "/^\[global\]/a $(block 'auth_audit:3' | sed 's/^ *//')" /etc/samba/smb.conf
log=/var/log/samba/log.samba
on konten sh -c 'pkill -x samba; sleep 1; samba -D'  # as a daemon it writes the log file
wait_for 60 on konten nc -z 10.10.10.5 389
sleep 5
on admin smbclient //konten.$domain/netlogon -U Administrator%falsch -c ls > /dev/null 2>&1
has "the account of the envelope was used" 'Auth: .*Administrator.*NT_STATUS_WRONG_PASSWORD.*10.10.10.10' on konten cat $log
works "part F: a new member of Domain Admins" on admin sh -c "$(typed '-H ldap://konten' | sed "s/-U Administrator/&%$password/")"
has "is in the log with its origin" 'Group Change \[Added\].*Remote host \[ipv4:10.10.10.10:.*CN=Domain Admins.*(CN=mira|CN=Mira)' on konten cat $log
run konten 'samba-tool group addmembers "Domain Admins" jonas-adm' > /dev/null 2>&1
sleep 2
fails "a change by root on konten itself is not" on konten grep -i 'Group Change.*Domain Admins.*jonas-adm' $log

echo "--- When the login itself fails"
has "the backup" 'Backup succeeded' run konten "$(typed 'samba-tool domain backup offline')"
on konten pkill -x samba
is "the emergency account works without konten" ja login admin notfall "$envelope"
is "mira does not" nein login buero mira
