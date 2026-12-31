# Proves: rule 3 for "vault", the read-only access, both scripts, the way back with checksums, the empty folder, and
#   that "vault" cannot delete on "offsite". The firewall fw stands between LAN and DMZ.
# Not covered: Proxmox VE (vzdump, qmrestore), dumps of databases, cron, a copy to another place.

machine web vmbr30 10.10.30.10/24 10.10.30.1
machine vault vmbr10 10.10.10.40/24 10.10.10.1
machine offsite vmbr10 10.10.10.41/24 10.10.10.1
start_fw
listen web 22
lab_rules | rules "the rule set of chapter setting-up-pf"
prove vault web 10.10.30.10 22 filtered
block 'vault = "10.10.10.40"' > rule3
lab_rules | sed "s/^admin = .*/&\n$(grep '^vault' rule3)/; s|^pass in on .lan inet proto tcp from .admin to .web port 22 .*|$(grep '^pass' rule3)|" > pf.conf
is "rule 3 stands there once" 1 grep -c '^pass.*(3)' pf.conf
rules "rule 3 for the backup" < pf.conf
prove vault web 10.10.30.10 22 open
prove offsite web 10.10.30.10 22 filtered
on web pkill -f http.server

echo "--- Exercise, part A: practice data and the account that can only read"
run() { commands "$1" | sed "${3:-}" | on "$2" sh -e; }
run 'install -d -m 2775 -g p-north' web
run 'ssh-keygen -t ed25519 -f /root/.ssh/id_backup' vault > /dev/null
on web groupadd ssh-users
run 'useradd --create-home --shell /bin/sh backup-reader' web '/visudo/d'
block 'Defaults:backup-reader' | put web /etc/sudoers.d/backup-reader
works "visudo accepts the two lines" on web visudo -cf /etc/sudoers.d/backup-reader
block 'restrict,from="10.10.10.40"' | sed "s|ssh-ed25519 AAAA... vault|$(on vault cat /root/.ssh/id_backup.pub)|" |
    put web /home/backup-reader/.ssh/authorized_keys
run 'chown -R backup-reader:backup-reader' web
{ block 'IdentityFile /root/.ssh/id_backup'; echo '    StrictHostKeyChecking accept-new'; } | put vault /root/.ssh/config
sshd_on web

has "the key can read" 'plan5.txt' on vault rsync web:/projects/north/
has "it cannot write" 'sending to read-only server is not allowed' on vault rsync /etc/hostname web:/projects/
has "it gets no command line" 'Not invoked via sshd' on vault ssh -T web
sshd_on vault
is "web does not reach vault" "22 filtered" ports web 10.10.10.40 22

echo "--- The script"
syslog_on vault
run 'created restic repository' vault > /dev/null 2>&1
block '# Pulls the data of one host' | put vault /usr/local/bin/pull-backup
on vault chmod 755 /usr/local/bin/pull-backup
has "first run" 'backup: OK web 5 new, 0 changed, 0 unmodified' on vault pull-backup web
has "second run without changes" 'backup: OK web 0 new, 0 changed, 5 unmodified' on vault pull-backup web
has "a wrong name is reported" 'backup: FAILED nohost' on vault pull-backup nohost

echo "--- Parts B and C: the damage and the way back"
repository='export RESTIC_REPOSITORY=/srv/restic RESTIC_PASSWORD_FILE=/root/restic-password;'
snapshot() { on vault sh -c "$repository restic snapshots --json | jq -r '.[-$1].short_id'"; }
on web sh -c "cd /srv/projects/north && $(commands 'done; rm plan5.txt')"
has "the backup after the damage" 'backup: OK web 0 new, 3 changed, 1 unmodified' on vault pull-backup web
good=$(snapshot 2) bad=$(snapshot 1)
has "restic diff shows the deleted file" '^- .*/plan5.txt' on vault sh -c "$repository restic diff $good $bad"
has "restic find knows the version" "snapshot $good" on vault sh -c "$repository restic find plan5.txt"
on vault sh -c "$(commands 'restic dump 91a31b8c' | sed "s/91a31b8c/$good/; s/^restic/$(echo "$repository" | sed 's|/|\\/|g') restic/")"
on vault cat /root/projects.tar | put web /root/projects.tar
run 'tar --numeric-owner -xpf' web
is "all five checksums are right" 5 on web sh -c 'cd /srv/projects/north; sha256sum -c /root/sums.txt | grep -c OK'
is "rights and group are back" "drwxrwsr-x p-north" on web stat -c '%A %G' /srv/projects/north

echo "--- Part E: the empty folder"
on web mv /srv/projects /root/projects-old
has "an empty source is a failure" 'backup: FAILED web' on vault pull-backup web
is "the old versions are untouched" 3 on vault sh -c "$repository restic snapshots --json | jq length"
on web mv /root/projects-old /srv/projects
has "the next run is good again" 'backup: OK web' on vault pull-backup web

echo "--- Part D: the second copy only accepts additions"
password=$(openssl rand -hex 12)
run 'install -d -m 700 -o restic-rest-server' offsite "s|htpasswd -nB vault|htpasswd -nbB vault $password|" 2>/dev/null
block 'BACKUP_DIR=/srv/offsite' | put offsite /etc/default/restic-rest-server
start_rest() {  # like the unit file of the package
    on offsite sh -c '. /etc/default/restic-rest-server
        exec setpriv --reuid restic-rest-server --regid restic-rest-server --clear-groups \
            restic-rest-server --path "$BACKUP_DIR" --listen "$LISTEN" $ARGS' > rest.log 2>&1 &
    wait_for 10 on vault nc -z 10.10.10.41 8000
}
start_rest
on offsite cat /etc/restic-rest-server/offsite.crt | put vault /root/offsite.crt
block 'RESTIC_REST_PASSWORD=THE-NEW-PASSWORD' | sed "s/THE-NEW-PASSWORD/$password/" | put vault /root/offsite.env
works "the second repository" run 'restic init --from-repo' vault
block '# Copies new versions' | put vault /usr/local/bin/copy-backup
on vault chmod 755 /usr/local/bin/copy-backup
has "the copy" 'backup: OK copy to offsite' on vault copy-backup
versions() { on vault sh -c '. /root/offsite.env; restic snapshots --json | jq length'; }
is "all versions are there" 4 versions
has "the burglar cannot delete" '403 Forbidden' run 'restic forget --keep-last 1 --prune' vault '/snapshots/d'
is "all versions are still there" 4 versions
on vault sh -c '. /root/offsite.env; restic forget latest' > /dev/null 2>&1
is "also after an attempt with one number" 4 versions
on vault cat /root/restic-password | put offsite /etc/restic-rest-server/password
on offsite chown restic-rest-server /etc/restic-rest-server/password
works "offsite itself can clean up" run 'sudo -u restic-rest-server restic' offsite
