# Proves: the SSH settings, locking an account, the nftables file and the order of its rules, the
#   share with group rights and closing a project, the zones of firewalld.
# Not covered: Lynis scores (they differ with every machine), restarts, disk encryption.
# "admin" stands for the management network, "web" for every other one.

machine guest vmbr20 10.10.20.10/16 10.10.20.1
machine admin vmbr20 10.10.10.10/16
machine web vmbr20 10.10.30.10/16

echo "--- Step 3: access"
on guest sh -s <<'END'
useradd -m -s /bin/bash jonas; useradd -m -s /bin/bash fremd
for user in jonas fremd root; do
    home=$(getent passwd $user | cut -d: -f6)
    mkdir -p -m 700 $home/.ssh; echo "$user:test-$user" | chpasswd
done
END
on admin sh -c 'mkdir -p -m 700 /root/.ssh; ssh-keygen -q -t ed25519 -N "" -f /root/.ssh/id_ed25519'
for home in /home/jonas /home/fremd /root; do
    on admin cat /root/.ssh/id_ed25519.pub | put guest $home/.ssh/authorized_keys
    on guest chown -R --reference=$home $home/.ssh
done
block '# /etc/ssh/sshd_config.d/10-hardening.conf' | put guest /etc/ssh/sshd_config.d/10-hardening.conf
on guest sh -c "$(commands 'groupadd ssh-users' | sed 's/ && .*//')" 2> /dev/null
works "sshd accepts the file" on guest sh -c 'mkdir -p /run/sshd; ssh-keygen -A >/dev/null; sshd -t'
sshd_on guest
login() { on admin ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new -o ConnectTimeout=5 "$1@10.10.20.10" id -un; }
has "jonas gets in with a key" '^jonas$' login jonas
has "an account outside the group does not" 'Permission denied \(publickey\)' login fremd
has "root does not" 'Permission denied \(publickey\)' login root
on guest sh -c "$(commands 'usermod --lock --expiredate 1' | sed 's/NAME/jonas/')"
fails "a locked account does not, even with a key" login jonas
on guest usermod --unlock --expiredate '' jonas

echo "--- Host firewall with nft"
block '#!/usr/sbin/nft -f' > nftables.conf
put guest /etc/nftables.conf < nftables.conf
works "nft accepts the file" on guest nft -c -f /etc/nftables.conf
on guest nft -f /etc/nftables.conf
sshd_on guest
listen guest 3000
is "from the management network" "22 open, 3000 filtered" ports admin 10.10.20.10 22,3000
is "from another network" "22 filtered, 3000 filtered" ports web 10.10.20.10 22,3000
works "ping is allowed" on web ping -c 1 -W 2 10.10.20.10
works "the way out is open" on guest ping -c 1 -W 2 10.10.30.10
sed '/tcp dport 22 accept/i tcp dport 22 drop' nftables.conf | on guest nft -f -
is "a block before the permission wins" "22 filtered" ports admin 10.10.20.10 22
sed '/tcp dport 22 accept/a tcp dport 22 drop' nftables.conf | on guest nft -f -
is "a block behind the permission does nothing" "22 open" ports admin 10.10.20.10 22
on guest nft flush ruleset

echo "--- firewalld"
works "firewalld accepts the zones" on guest sh -e -c "$(commands 'firewall-cmd --permanent --new-zone=management' |
    grep -- --permanent | sed 's/firewall-cmd --permanent/firewall-offline-cmd/; s/remove-service/remove-service-from-zone/')"
has "SSH is open only for the management network" 'sources: 10.10.10.0/24' on guest firewall-offline-cmd --zone=management --list-all
fails "the public zone has no SSH" on guest firewall-offline-cmd --zone=public --query-service=ssh

echo "--- Share with group rights"
on web useradd -m jonas
on web sh -e -c "$(commands 'groupadd p-north' | grep -v '^apt')"
{ block 'server smb encrypt = required' | sed '/^\[global\]/a interfaces = lo\nbind interfaces only = yes'; } | put web /etc/samba/smb.conf
for user in jonas mira; do printf 'test\ntest\n' | on web smbpasswd -s -a $user > /dev/null; done
works "testparm accepts the file" on web testparm -s
background web smbd --foreground --no-process-group
wait_for 15 on web nc -z 127.0.0.1 445
smb() { on web smbclient //127.0.0.1/projects -U "$1%test" -c "$2"; }
on web sh -c 'echo Plan > /root/plan.txt'
has "jonas puts a file into the project" 'putting file plan.txt' smb jonas 'cd north; put plan.txt'
has "mira reads it" 'getting file .north.plan.txt' smb mira 'cd north; get plan.txt /tmp/plan.txt'
has "mira cannot overwrite" 'ACCESS_DENIED opening remote file' smb mira 'cd north; put plan.txt'
has "mira cannot rename" 'ACCESS_DENIED renaming' smb mira 'cd north; rename plan.txt plan.txt.locked'
has "mira cannot delete" 'ACCESS_DENIED deleting' smb mira 'cd north; del plan.txt'
has "mira works in the other project" 'putting file plan.txt' smb mira 'cd south; put plan.txt'
has "SMB2 is refused" 'NT_STATUS' on web smbclient //127.0.0.1/projects -U mira%test -m SMB2_10 -c ls
is "smbd listens only on the machine itself" "445 closed" ports admin 10.10.30.10 445
on web chmod -R g-w /srv/projects/north
has "chmod alone does not stop the owner of a file" 'putting file' smb jonas 'cd north; put plan.txt'
on web sh -c "$(commands 'chown -R root:p-north')"
has "a closed project is closed for jonas too" 'ACCESS_DENIED' smb jonas 'cd north; put plan.txt'
