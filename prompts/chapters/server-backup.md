# Backups That Nobody Can Delete

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can build a backup that an intruder on the server
  cannot delete, and prove that everything can be restored from it.
- **Prerequisites:** Chapters @lab, @office-backup, @keys-and-certificates, @setting-up-pf and
  @hardening-servers. From chapter @office-backup you need the 3-2-1 rule and the two numbers for
  loss and duration.

## Opening scene
A friend who audits networks asks Jonas to delete his own backup, as if someone else sat at his
computer. The browser fills in the password of the NAS, and three clicks lead to "Delete all".
What is left is the disk from Friday, and it is Thursday.

## Outline and content
- Three clicks
- What the new case demands
  When one lost week is too much. A copy that is made every day and cannot be changed. A table:
  five kinds of damage and which copy survives each. 3-2-1, RPO and RTO are known from chapter
  @office-backup.
- Fetch instead of deliver
  Why pulling is better is explained in chapter @office-backup; only refer to it. `vault`
  pulls from `web`; rule 3 is widened from `admin` to `admin` and `vault`, in pf and nftables. `offsite`
  takes the second copy. In a real network `vault` stands in the backup zone, and `offsite` in another
  building behind the tunnel of chapter @vpn.
  - Creating the two computers
    Clones of the template, which has `restic`. Only `offsite` hangs on `vmbr0` for one package. It gets
    its own administrator password.
- Setting up the backup
  - On `web`: an account that can only read
    Account `backup-reader`, one forced command (`rrsync -ro /srv` through `sudo`), and a key with
    `restrict` and `from`.
  - On `vault`: the counter-check first
    Reading works; writing and a shell are refused.
  - Keeping versions with restic
    `restic` is known from the USB disk; why one copy is not enough. The password goes on the
    same sheet as the one of the USB disk.
  - The script
    `pull-backup`: stops at the first error, reports `OK` with the number of changed files or
    `FAILED`, treats an empty source as an error, deletes after 90 days as in chapter
    @data-protection. An unusually high number of changed files is a cheap alarm for an attack.
- The second copy: append only
  `rest-server` with `--append-only` and TLS on `offsite`, script `copy-backup`.
  - The proof: deleting as an intruder
    403, and the number of versions stays the same.
  - And who cleans up there?
    `offsite` itself, with `--keep-within`, never with a rule that counts versions.
- Back onto the server
  `snapshots`, `diff`, `find`, `dump` as a tar archive. Dump the parent folder, or the project
  folder loses its group and setgid.
  - Practicing with servers
    Two more levels for the table in chapter @office-backup.
- Databases and whole machines
  A dump before the backup. `vzdump`, test restore with the network cable unplugged, nightly
  job. Proxmox Backup Server is only named.
- Exercise: The damage and the way back

## Figures
- `backup-path.svg`: The computer vault fetches data from web and sends new versions to offsite,
  which only permits adding Caption: "Every connection starts at the backup computer. The red ways
  do not exist."

## Exercise
Random data overwrites three of five files, and the fifth is deleted. The restore is proven with
checksums and timed.

- Part A: Building (90 minutes)
- Part B: The damage (10 minutes)
- Part C: Back (30 minutes)
- Part D: The intruder on `vault` (45 minutes)
- Part E: The empty folder (15 minutes)
- Part F: Paper (15 minutes)

## Take care
- Run everything between three Debian machines. The script must fail for an unknown host, for
  a missing restic password and for an empty source. The first edition used Debian 13, restic
  0.18.0, rest-server 0.13.0 and rsync 3.5.0 in containers without the firewall between them;
  the commands for whole machines ran on Proxmox VE 9.3 with a test disk. Say so.
- Do not hide the exit code of `restic backup` behind a pipe.
- `restic forget` with a single ID returns 0 although the server refuses. Compare the lists.
- Chapter @monitoring brings the messages of the backup to a person. Chapter @responding has the restores in
  its yearly plan.

## Tests
- `lab.sh`: rule 3 for `vault`, the read-only access, both scripts, the way back with checksums, the empty folder, and
  that "vault" cannot delete on "offsite". The firewall fw stands between LAN and DMZ. Not covered:
  Proxmox VE (vzdump, qmrestore), dumps of databases, cron, a copy to another place.

## New terms
append-only.

## Sources
- Manual page rrsync(1), rsync 3.5.0, <https://download.samba.org/pub/rsync/rrsync.1>
- restic: rest-server, version 0.13.0, description of the options, <https://github.com/restic/rest-server/blob/v0.13.0/README.md>
- restic: manual, version 0.18.0, Removing backup snapshots, section "Security considerations in append-only mode", <https://github.com/restic/restic/blob/v0.18.0/doc/060_forget.rst>
- Proxmox VE: manual page vzdump(1), version 9.3, <https://pve.proxmox.com/pve-docs/vzdump.1.html>
