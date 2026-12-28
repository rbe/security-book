# Proves: the share that only the NAS can read, and the restic commands from the first copy to the
#   way back with checksums. A folder stands for the USB disk.
# Not covered here: Windows and macOS (own files), a real NAS, changing disks, online storage.

start_office

echo "--- The NAS fetches"
on server sh -c 'groupadd p-north; install -d -m 2770 -g p-north /srv/projects/north; cd /srv/projects/north
    for i in 1 2 3 4 5; do head -c 200000 /dev/urandom > plan$i.txt; done; chmod 600 *; sha256sum * > /root/summen.txt'
{ printf '[global]\nserver min protocol = SMB3\n'; block 'valid users = backup-reader'; } | put server /etc/samba/smb.conf
on server sh -c "$(commands 'smbpasswd -a backup-reader' | sed 's/^smbpasswd -a/printf "test\\ntest\\n" | smbpasswd -s -a/; /systemctl/d')" > /dev/null 2>&1
works "testparm accepts the share" on server testparm -s
samba_on server
share() { on "$1" smbclient //192.168.10.10/backup -U backup-reader%test -c "$2"; }
has "the NAS reads a file that belongs to root" 'getting file' share nas 'cd projects\north; get plan1.txt /tmp/plan1.txt'
has "the NAS cannot write" 'NT_STATUS' share nas 'put /etc/hostname new.txt'
has "the NAS cannot delete" 'NT_STATUS' share nas 'del projects\north\plan1.txt'
has "another computer is refused" 'NT_STATUS' share mira ls

echo "--- The weekly copy"
prepare="export RESTIC_REPOSITORY=/media/disk-a/backup RESTIC_PASSWORD=test"
run() { on server sh -c "$prepare; $1"; }
on server mkdir -p /media/disk-a
has "a new repository" 'created restic repository' run 'restic init'
run "restic backup --time '2026-12-04 15:00:00' /srv" > /dev/null
friday() { commands 'restic backup /srv' | sed "s/restic backup/restic backup --time '$1'/; s/restic forget/restic forget --dry-run/"; }
run "$(friday '2026-12-11 15:00:00')" > weekly
has "nothing changed" 'Files: +0 new, +0 changed, +5 unmodified' cat weekly
has "the check" 'no errors were found' cat weekly
run 'cd /srv/projects/north; for i in 1 2 3; do head -c 200000 /dev/urandom > plan$i.txt; done; rm plan5.txt'
has "the damage shows in the numbers" 'Files: +0 new, +3 changed, +1 unmodified' run "restic backup --time '2026-12-18 15:00:00' /srv"

echo "--- The way back"
snapshot() { run "restic snapshots --json | jq -r '.[-$1].short_id'"; }
good=$(snapshot 2) bad=$(snapshot 1)
is "three versions" 3 run 'restic snapshots --json | jq length'
run "$(commands 'restic diff a902e6f7' | sed "s/a902e6f7/$good/; s/2249a03e/$bad/")" > back
has "restic diff" '^- +/srv/projects/north/plan5.txt' cat back
has "restic find" "snapshot $good" cat back
has "restore" 'Restored' run "$(commands 'restic restore a902e6f7' | sed "s/a902e6f7/$good/")"
is "all five checksums are right" 5 run 'cd /srv/restored/srv/projects/north && sha256sum -c /root/summen.txt | grep -c OK'
is "the disk shows no file name" 0 run 'find /media/disk-a | grep -c plan'
fails "without the password there is nothing" run 'RESTIC_PASSWORD=wrong restic snapshots'
