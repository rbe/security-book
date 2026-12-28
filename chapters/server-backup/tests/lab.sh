# Proves: the read-only access, both scripts, the way back with checksums, the empty folder, and
#   that "tresor" cannot delete on "fern". The firewall fw stands between LAN and DMZ.
# Not covered: Proxmox VE (vzdump, qmrestore), dumps of databases, cron, a copy to another place.

machine web vmbr30 10.10.30.10/24 10.10.30.1
machine tresor vmbr10 10.10.10.40/24 10.10.10.1
machine fern vmbr10 10.10.10.41/24 10.10.10.1
start_fw
lab_rules | rules "the rule set of chapter setting-up-pf"

echo "--- Exercise, part A: practice data and the account that can only read"
run() { commands "$1" | sed "${3:-}" | on "$2" sh -e; }
run 'install -d -m 2775 -g p-nord' web
run 'ssh-keygen -t ed25519 -f /root/.ssh/id_sicherung' tresor > /dev/null
on web groupadd ssh-nutzer
run 'useradd --create-home --shell /bin/sh sicherung' web '/visudo/d'
block 'Defaults:sicherung' | put web /etc/sudoers.d/sicherung
works "visudo accepts the two lines" on web visudo -cf /etc/sudoers.d/sicherung
block 'restrict,from="10.10.10.40"' | sed "s|ssh-ed25519 AAAA... tresor|$(on tresor cat /root/.ssh/id_sicherung.pub)|" |
    put web /home/sicherung/.ssh/authorized_keys
run 'chown -R sicherung:sicherung' web
{ block 'IdentityFile /root/.ssh/id_sicherung'; echo '    StrictHostKeyChecking accept-new'; } | put tresor /root/.ssh/config
sshd_on web

has "the key can read" 'plan5.txt' on tresor rsync web:/projekte/nord/
has "it cannot write" 'sending to read-only server is not allowed' on tresor rsync /etc/hostname web:/projekte/
has "it gets no command line" 'Not invoked via sshd' on tresor ssh -T web
sshd_on tresor
is "web does not reach tresor" "22 filtered" ports web 10.10.10.40 22

echo "--- The script"
syslog_on tresor
run 'created restic repository' tresor > /dev/null 2>&1
block '# Pulls the data of one host' | put tresor /usr/local/bin/pull-backup
on tresor chmod 755 /usr/local/bin/pull-backup
has "first run" 'backup: OK web 5 new, 0 changed, 0 unmodified' on tresor pull-backup web
has "second run without changes" 'backup: OK web 0 new, 0 changed, 5 unmodified' on tresor pull-backup web
has "a wrong name is reported" 'backup: FAILED nohost' on tresor pull-backup nohost

echo "--- Parts B and C: the damage and the way back"
repository='export RESTIC_REPOSITORY=/srv/restic RESTIC_PASSWORD_FILE=/root/restic-passwort;'
snapshot() { on tresor sh -c "$repository restic snapshots --json | jq -r '.[-$1].short_id'"; }
on web sh -c "cd /srv/projekte/nord && $(commands 'done; rm plan5.txt')"
has "the backup after the damage" 'backup: OK web 0 new, 3 changed, 1 unmodified' on tresor pull-backup web
good=$(snapshot 2) bad=$(snapshot 1)
has "restic diff shows the deleted file" '^- .*/plan5.txt' on tresor sh -c "$repository restic diff $good $bad"
has "restic find knows the version" "snapshot $good" on tresor sh -c "$repository restic find plan5.txt"
on tresor sh -c "$(commands 'restic dump 91a31b8c' | sed "s/91a31b8c/$good/; s/^restic/$(echo "$repository" | sed 's|/|\\/|g') restic/")"
on tresor cat /root/projekte.tar | put web /root/projekte.tar
run 'tar --numeric-owner -xpf' web
is "all five checksums are right" 5 on web sh -c 'cd /srv/projekte/nord; sha256sum -c /root/summen.txt | grep -c OK'
is "rights and group are back" "drwxrwsr-x p-nord" on web stat -c '%A %G' /srv/projekte/nord

echo "--- Part E: the empty folder"
on web mv /srv/projekte /root/projekte-alt
has "an empty source is a failure" 'backup: FAILED web' on tresor pull-backup web
is "the old versions are untouched" 3 on tresor sh -c "$repository restic snapshots --json | jq length"
on web mv /root/projekte-alt /srv/projekte
has "the next run is good again" 'backup: OK web' on tresor pull-backup web

echo "--- Part D: the second copy only accepts additions"
password=$(openssl rand -hex 12)
run 'install -d -m 700 -o restic-rest-server' fern "s|htpasswd -nB tresor|htpasswd -nbB tresor $password|" 2>/dev/null
block 'BACKUP_DIR=/srv/fern' | put fern /etc/default/restic-rest-server
start_rest() {  # like the unit file of the package
    on fern sh -c '. /etc/default/restic-rest-server
        exec setpriv --reuid restic-rest-server --regid restic-rest-server --clear-groups \
            restic-rest-server --path "$BACKUP_DIR" --listen "$LISTEN" $ARGS' > rest.log 2>&1 &
    wait_for 10 on tresor nc -z 10.10.10.41 8000
}
start_rest
on fern cat /etc/restic-rest-server/fern.crt | put tresor /root/fern.crt
block 'RESTIC_REST_PASSWORD=DAS-NEUE-PASSWORT' | sed "s/DAS-NEUE-PASSWORT/$password/" | put tresor /root/fern.env
works "the second repository" run 'restic init --from-repo' tresor
block '# Copies new versions' | put tresor /usr/local/bin/copy-backup
on tresor chmod 755 /usr/local/bin/copy-backup
has "the copy" 'backup: OK copy to fern' on tresor copy-backup
versions() { on tresor sh -c '. /root/fern.env; restic snapshots --json | jq length'; }
is "all versions are there" 4 versions
has "the burglar cannot delete" '403 Forbidden' run 'restic forget --keep-last 1 --prune' tresor '/snapshots/d'
is "all versions are still there" 4 versions
on tresor sh -c '. /root/fern.env; restic forget latest' > /dev/null 2>&1
is "also after an attempt with one number" 4 versions
on tresor cat /root/restic-passwort | put fern /etc/restic-rest-server/passwort
on fern chown restic-rest-server /etc/restic-rest-server/passwort
works "fern itself can clean up" run 'sudo -u restic-rest-server restic' fern
