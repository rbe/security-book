# Proves: the share that only the NAS can read, and the restic commands from the first copy to the
#   way back with checksums, and which old versions stay. A folder stands for the USB disk.
# Not covered here: Windows and macOS (own files), a real NAS, changing disks, online storage.

start_office

echo "--- The NAS fetches"
on server sh -c 'groupadd p-north; install -d -m 2770 -g p-north /srv/projects/north; cd /srv/projects/north
    for i in 1 2 3 4 5; do head -c 200000 /dev/urandom > plan$i.txt; done; chmod 600 *; sha256sum * > /root/sums.txt'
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
is "all five checksums are right" 5 run 'cd /srv/restored/srv/projects/north && sha256sum -c /root/sums.txt | grep -c OK'
is "the disk shows no file name" 0 run 'find /media/disk-a | grep -c plan'
echo "--- What is forgotten"
# A second repository with versions over two years, one every ten days
run 'mkdir /tmp/old /tmp/small; echo 1 > /tmp/small/file; export RESTIC_REPOSITORY=/tmp/old; restic init
    for days in $(seq 0 10 720); do date -d "2026-12-25 -$days days" +%F; done |
        xargs -P 4 -I DAY restic backup --time "DAY 15:00:00" /tmp/small' > /dev/null
run "export RESTIC_REPOSITORY=/tmp/old; $(block 'restic backup /srv' | grep -o 'restic forget.*')" > /dev/null
age() { run "export RESTIC_REPOSITORY=/tmp/old; restic snapshots --json | jq '[.[].time[0:10] | select(. $1)] | length'"; }
is "all versions of the last 90 days are there" 10 age '>= "2026-09-26"'
is "before that, one per month" 9 age '< "2026-09-26"'
is "nothing is older than a year" 0 age '< "2025-12-25"'
fails "without the password there is nothing" run 'RESTIC_PASSWORD=wrong restic snapshots'
