# Backups That Nobody Can Delete

**Learning goal:** After this chapter you can build a backup that an intruder on the server cannot delete, and prove that everything can be restored from it.

**Prerequisites:** Chapters @lab, @office-backup, @keys-and-certificates, @setting-up-pf and @hardening-servers. From chapter @office-backup you need the 3-2-1 rule and the two numbers for loss and duration.

> **Tested with:** All commands between `web`, `vault` and `offsite` ran in December 2026 on Debian 13 with restic 0.18.0, rest-server 0.13.0 and rsync 3.5.0, but in a replica of the lab network with `fw` on OpenBSD 8.0 and not on Proxmox. The commands for whole machines ran with Proxmox VE 9.3 in a container, with a test disk instead of a real server. The copy through a real tunnel, the database dumps and a restore on real Proxmox hardware have not been tried out.

## Three clicks

Jonas is proud of his backup. Every night the NAS fetches the projects, and on Fridays a disk goes home with the boss. He tells a friend about it who tests networks for a living.

"Nice," she says. "Then delete it."

She asks him to sit down at his computer and act as if somebody else were sitting there. After a minute, the server belongs to this somebody, because Jonas's key is right there. And the NAS? Jonas opens the browser, and it kindly fills in the password by itself. One click on the folder, one click on "Versions", one click on "Delete all". Before the fourth, he takes his hand off the mouse.

That leaves the disk at the boss's home. It is from Friday, and today is Thursday. Twelve people times four days.

## What the new case demands

For many offices, a lost week is an annoyance that they survive. If you run several servers, or if a week would be too much, you need a copy that is made *every day* and that nobody can delete all the same, not even you. From the running system, it must be **immutable**, which means it cannot be changed.

| What happens | Copy on the same server | Copy on a separate computer in the building | Copy in another place, append only |
|---|---|---|---|
| Somebody deletes a folder | helps | helps | helps |
| The disk of the server dies | lost | helps | helps |
| Extortionists take over the server | lost | helps, if the server has no way to it | helps |
| Extortionists take over the backup computer too | lost | lost | helps |
| The building burns down | lost | lost | helps |

The right column is what is new in this chapter. Before that, you make more of the middle one than a NAS offers by itself: every night, the separate computer in the building checks what it has fetched, and it also reports when there was nothing there.

## Fetch instead of deliver

Like the NAS in chapter @office-backup, the backup computer *fetches* the data here too (pull). The server has no key and no permitted way back. The second step is new: from there, another copy goes to a computer that only accepts.

![The computer vault fetches data from web and sends new versions to offsite, which only permits adding](../images/backup-path.svg)

*Figure: Every connection starts at the backup computer. The red ways do not exist.*

Three computers take part:

| Computer | Address in the lab | Task |
|---|---|---|
| `web` | 10.10.30.10 | has the data |
| `vault` | 10.10.10.40 | fetches it every night and keeps all versions for 90 days |
| `offsite` | 10.10.10.41 | accepts a second copy and gives nobody the right to delete it over the network |

Rule 3 permits SSH to `web`, but so far only from `admin`. In the matrix, its row now reads "`admin`, `vault`". In `/etc/pf.conf` on `fw`, add the name `vault` to the macros and replace rule 3:

```text {on="fw, OpenBSD 8.0, pf"}
vault = "10.10.10.40"

pass in on $lan inet proto tcp from { $admin $vault } to $web port 22     # (3)
```

Load the file with the lifeline from section @from-the-matrix-to-the-rule-set. The opposite direction, from `web` to `vault`, stays blocked, and nothing has to be done for that.

> **The same with nftables: rule 3.** Below the other names, add `define vault = 10.10.10.40`. The rule then says `ip saddr { $admin, $vault }`.

In the real network, `vault` stands in a backup zone of its own and not next to the workplaces. The rule has the same content there, only the interface is a different one. `offsite` stands in the branch or in the boss's basement and can be reached only through the tunnel from chapter @vpn, on one single port. In the lab, both are in the LAN for simplicity's sake.

### Creating the two computers

`vault` and `offsite` are made from the template from section @building-the-lab. The program `restic` is already in it. Only `offsite` needs its counterpart too, so it first hangs on `vmbr0`:

```console {on="Proxmox VE"}
# qm clone 900 213 --name vault --full
# qm clone 900 214 --name offsite --full
# qm start 214
```

There you install it and switch the machine off again:

```console {on="offsite, Debian 13"}
offsite# apt update && apt install restic-rest-server sudo
offsite# poweroff
```

Then both move into the lab. You change address, name and SSH keys as in section @building-the-lab, step 4. If `restic version` finds nothing on `vault`, your template is older than its list in that section. Then `vault` takes the same detour over `vmbr0` with `apt install restic`, and `offsite` gets `apache2-utils` as well.

```console {on="Proxmox VE"}
# qm set 213 --net0 virtio,bridge=vmbr10
# qm set 214 --net0 virtio,bridge=vmbr10
```

Give `offsite` an administrator password of its own that is not valid on any other computer. If the credentials of `vault` also let somebody into `offsite`, the second copy would be worthless.

## Setting up the backup

### On `web`: an account that can only read

The backup must be allowed to read every file, including those of others. So it needs administrator rights, and access like that would be a gift for anybody who takes over `vault`. That is why the account gets exactly one command: `rrsync` with `-ro`. This small program comes with `rsync` and permits only reading, only below the named folder [1].

First create a separate key on `vault` as `root`. It stays without a password, because nobody types one in at two o'clock at night:

```console {on="vault, Debian 13"}
vault# ssh-keygen -t ed25519 -f /root/.ssh/id_backup -N "" -C vault
```

Then create the account on `web`. You need the line with `usermod` if you limited access to the group `ssh-users` in section @the-seven-steps. If `sudo` is missing on `web`, install it like any other program in the template from section @building-the-lab.

```console {on="web, Debian 13"}
web# useradd --create-home --shell /bin/sh backup-reader
web# usermod -aG ssh-users backup-reader
web# visudo -f /etc/sudoers.d/backup-reader
```

Two lines go into the file. The first one passes the wish of the other side on to `rrsync`, so that it can check it:

```text {on="web, Debian 13" file="/etc/sudoers.d/backup-reader"}
Defaults:backup-reader env_keep += "SSH_ORIGINAL_COMMAND"
backup-reader ALL=(root) NOPASSWD: /usr/bin/rrsync -ro /srv
```

Now the public key. Write everything into *one* line in `/home/backup-reader/.ssh/authorized_keys`:

```text {on="web, Debian 13" file="/home/backup-reader/.ssh/authorized_keys"}
restrict,from="10.10.10.40",command="sudo /usr/bin/rrsync -ro /srv" ssh-ed25519 AAAA... vault
```

`restrict` switches off tunnels, forwarding and the terminal, `from` permits only `vault`, and `command` replaces any requested command with the one that is permitted. The folder and the file belong to the account, and nobody else may write to them:

```console {on="web, Debian 13"}
web# chown -R backup-reader:backup-reader /home/backup-reader/.ssh
web# chmod 700 /home/backup-reader/.ssh
web# chmod 600 /home/backup-reader/.ssh/authorized_keys
```

### On `vault`: the counter-check first

So that `ssh web` uses the right account and the right key, this goes into `/root/.ssh/config`:

```text {on="vault, Debian 13" file="/root/.ssh/config"}
Host web
    HostName 10.10.30.10
    User backup-reader
    IdentityFile /root/.ssh/id_backup
```

Create a folder with practice data on `web` so that there is something to fetch (see Part A of the exercise). Then check what the key can do and what it cannot:

```console {on="vault, Debian 13"}
vault# rsync web:/projects/north/
drwxrwsr-x          4,096 2026/12/24 09:04:04 .
-rw-r--r--        200,000 2026/12/24 09:04:04 plan1.txt
...
vault# rsync /etc/hostname web:/projects/
/usr/bin/rrsync error: sending to read-only server is not allowed
vault# ssh -T web
/usr/bin/rrsync error: Not invoked via sshd
```

Reading works, writing does not, and there is no command line either. The path starts at `/projects` because `rrsync` presents the folder `/srv` as the whole world.

> **Tip:** If, after a few failed attempts, SSH suddenly reports `Connection reset by peer`, nothing has got worse. The server of Debian 13 blocks an address for a short time after several failed logins. Fix the cause and wait a minute.

### Keeping versions with restic

A copy alone is not enough. If ransomware encrypts the data on Monday, the backup dutifully fetches the encrypted data in the night to Tuesday. So you need older states. You know `restic` from the USB disk in chapter @office-backup: at every run it creates a new version, encrypts it and stores identical parts only once. Here it runs on `vault`.

```console {on="vault, Debian 13, restic"}
vault# mkdir -m 700 /srv/image
vault# (umask 077; openssl rand -base64 24 > /root/restic-password)
vault# export RESTIC_REPOSITORY=/srv/restic RESTIC_PASSWORD_FILE=/root/restic-password
vault# restic init
created restic repository 4c93c2addd at /srv/restic
```

> **Careful:** Without the password, the backup is lost, and `restic` says so itself when you create it. It goes onto the same sheet in the envelope as the password of the USB disk.

Only the versions under `/srv/restic` are encrypted. The image next to them is an ordinary copy of all files. So encrypt the whole disk of `vault` (section @the-seven-steps, step 6).

### The script

Save it on `vault` as `/usr/local/bin/pull-backup` and make it executable with `chmod 755`:

```sh {on="vault, Debian 13, restic" file="/usr/local/bin/pull-backup"}
#!/bin/sh
# Pulls the data of one host, stores a new version, deletes versions older than 90 days
set -eu
host=$1
export RESTIC_REPOSITORY=/srv/restic RESTIC_PASSWORD_FILE=/root/restic-password
trap 'rc=$?; [ $rc -eq 0 ] || logger -s -t backup "FAILED $host"' EXIT

rsync -a --delete --numeric-ids "$host:/" "/srv/image/$host/"
# An empty source is a mistake, not a backup
find "/srv/image/$host" -type f | grep -q .
report=$(restic backup --tag "$host" "/srv/image/$host")
restic forget --quiet --tag "$host" --keep-within 90d --prune
restic check --quiet --read-data-subset=5%
logger -s -t backup "OK $host $(echo "$report" | sed -n 's|  *| |g; s|^Files: ||p')"
```

There are three decisions in it:

- **Every error aborts and reports itself.** `set -e` ends the script at the first error, and `trap` then writes `FAILED` to the log. The line with `find` would have told Jonas eight months earlier (section @eight-months-of-success).
- **After 90 days, versions are deleted.** This period is in the deletion plan from section @what-you-have-to-deliver. The monthly versions of a whole year from chapter @office-backup are for project files. Configuration and databases of a server do not need them. If a server holds project files itself, add `--keep-within-monthly 1y` for this host. A backup that never forgets anything breaks every promise to delete. If you restore an old state, delete once more afterwards what has had to be deleted since then.
- **Every run includes a check.** `restic check` reads five percent of the stored data and compares their checksums. In this way, a dying disk is noticed before you need it.

Try out both outcomes, the good one and the bad one:

```console {on="vault, Debian 13"}
vault# pull-backup web
<13>Dec 24 09:04:08 backup: OK web 5 new, 0 changed, 0 unmodified
vault# pull-backup nohost
ssh: Could not resolve hostname nohost: Name or service not known
...
<13>Dec 24 09:02:00 backup: FAILED nohost
```

Only then does `cron` take over the work. One line in `/etc/cron.d/backup` is enough:

```text {on="vault, Debian 13"}
0 2 * * * root /usr/local/bin/pull-backup web
```

The numbers in the success message are part of the alarm. An office changes perhaps fifty files a day. Set a limit above which you have a look, for example a thousand. Attack detection hardly comes any cheaper.

## The second copy: append only

Whoever takes over `vault` can delete everything there. So the second copy is kept by a service that permits only two things over the network: reading and **append-only** writing. `restic` has a matching counterpart for this, the `rest-server` [2].

On `offsite`, it needs a folder, a certificate and a password file:

```console {on="offsite, Debian 13, restic"}
offsite# install -d -m 700 -o restic-rest-server -g restic-rest-server /srv/offsite
offsite# cd /etc/restic-rest-server
offsite# openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes \
    -days 730 -subj "/CN=offsite" -addext "subjectAltName=IP:10.10.10.41" \
    -keyout offsite.key -out offsite.crt
offsite# chgrp restic-rest-server offsite.key && chmod 640 offsite.key
offsite# htpasswd -nB vault > users.htpasswd
```

`htpasswd` asks for a new password. It is a different one from that of `restic`: this one only opens the door, the other one decrypts the data. After that, `/etc/default/restic-rest-server` contains:

```text {on="offsite, Debian 13, restic" file="/etc/default/restic-rest-server"}
LISTEN=10.10.10.41:8000
BACKUP_DIR=/srv/offsite
ARGS="--append-only --private-repos --htpasswd-file /etc/restic-rest-server/users.htpasswd --tls --tls-cert /etc/restic-rest-server/offsite.crt --tls-key /etc/restic-rest-server/offsite.key"
```

Switch the service on and check that it is listening:

```console {on="offsite, Debian 13, restic"}
offsite# systemctl enable restic-rest-server
offsite# systemctl restart restic-rest-server
offsite# ss -tln | grep 8000
LISTEN 0      4096     10.10.10.41:8000       0.0.0.0:*
```

Bring `offsite.crt` (and *only* this file) to `/root/offsite.crt` on `vault`. The credentials go into `/root/offsite.env` there, readable only for `root`:

```sh {on="vault, Debian 13, restic" file="/root/offsite.env"}
export RESTIC_REPOSITORY=rest:https://10.10.10.41:8000/vault/
export RESTIC_REST_USERNAME=vault RESTIC_REST_PASSWORD=THE-NEW-PASSWORD
export RESTIC_CACERT=/root/offsite.crt RESTIC_PASSWORD_FILE=/root/restic-password
```

When it is created, the second store takes over the settings of the first. Only then does `restic` recognize which parts are already there:

```console {on="vault, Debian 13, restic"}
vault# . /root/offsite.env
vault# restic init --from-repo /srv/restic \
    --from-password-file /root/restic-password --copy-chunker-params
```

The second script, `/usr/local/bin/copy-backup`, is short:

```sh {on="vault, Debian 13, restic" file="/usr/local/bin/copy-backup"}
#!/bin/sh
# Copies new versions to the second backup host, which only accepts additions
set -eu
. /root/offsite.env
trap 'rc=$?; [ $rc -eq 0 ] || logger -s -t backup "FAILED copy to offsite"' EXIT

restic copy --quiet --from-repo /srv/restic --from-password-file /root/restic-password
logger -s -t backup "OK copy to offsite"
```

The line for `cron` now reads:

```text {on="vault, Debian 13" file="/etc/cron.d/backup"}
0 2 * * * root /usr/local/bin/pull-backup web && /usr/local/bin/copy-backup
```

### The proof: deleting as an intruder

Imagine you have taken over `vault`. All the credentials are in front of you. Try to delete the versions on `offsite` except for the last one:

```console {on="vault, Debian 13, restic"}
vault# . /root/offsite.env
vault# restic forget --keep-last 1 --prune
...
Fatal: unexpected HTTP response (403): 403 Forbidden
vault# restic snapshots --compact
...
5 snapshots
```

All five are still there. Rely on the list and not on the return value: in our test, `restic forget` with a single number reported the same refusal but ended with "success".

### And who cleans up there?

The 90-day period applies on `offsite` too, and `vault` may not delete anything there. `offsite` has to do that itself, once a month and with its own copy of the password. The file belongs to the service account and can be read only by it:

```console {on="offsite, Debian 13, restic"}
offsite# sudo -u restic-rest-server restic -r /srv/offsite/vault --no-cache \
    --password-file /etc/restic-rest-server/password forget --keep-within 90d --prune
```

This means that `offsite` can also read the data. If it stands with strangers, that is too high a price. Then you clean up by hand and type in the password each time.

> **Careful:** Use `--keep-within` here and not a rule that keeps a number of versions. After all, an intruder on `vault` may add things. They could create a hundred worthless versions and wait until your own cleanup with `--keep-last 90` removes the real ones. The manual of `restic` warns about exactly this [3].

## Back onto the server

With the same commands as in the small office, you look for the last good version. What is new is the way of the data back onto the server. In this example, files have been damaged since yesterday, and one is missing:

```console {on="vault, Debian 13, restic"}
vault# export RESTIC_REPOSITORY=/srv/restic RESTIC_PASSWORD_FILE=/root/restic-password
vault# restic snapshots --compact
ID        Time                 Host    Tags    Size
----------------------------------------------------------
df6474d4  2026-12-24 09:04:05  vault  web     976.562 KiB
91a31b8c  2026-12-24 09:04:10  vault  web     976.562 KiB
45872658  2026-12-24 09:04:14  vault  web     781.250 KiB
```

The latest version is smaller than the others. `restic diff` shows what has changed (`M`) and what is missing (`-`), and `restic find` in which version the missing file still exists:

```console {on="vault, Debian 13, restic"}
vault# restic diff 91a31b8c 45872658
M    /srv/image/web/projects/north/plan1.txt
M    /srv/image/web/projects/north/plan2.txt
M    /srv/image/web/projects/north/plan3.txt
-    /srv/image/web/projects/north/plan5.txt
...
vault# restic find plan5.txt
Found matching entries in snapshot 91a31b8c from 2026-12-24 09:04:10
/srv/image/web/projects/north/plan5.txt
...
```

So it is `91a31b8c`. Pack the folder with all owners and permissions into an archive:

```console {on="vault, Debian 13, restic"}
vault# restic dump 91a31b8c:/srv/image/web/projects / > /root/projects.tar
```

The key of the backup may not write anything on `web`, and it stays that way now too. Bring the archive over with your personal account and unpack it there as `root`:

```console {on="web, Debian 13"}
web# tar --numeric-owner -xpf projects.tar -C /srv/projects north
```

When unpacking, name the project folder `north`, and in the step before, save the folder *above* it. Otherwise the files do come back, but the folder itself loses its group and the setgid from section @a-share-with-group-permissions.

After a break-in, you restore nothing onto the old server. You set it up from scratch and fetch only the data. Chapter @responding says which steps come before that.

### Practicing with servers

Two stages are added to the three from section @getting-it-back:

| Exercise | How often | Question |
|---|---|---|
| Restoring a whole server | every six months | How long does it take? |
| Several systems in the right order, once from the copy on `offsite` alone | every year | What do we need first? |

The second one shows who depends on whom. The file server may ask `accounts` for the users (chapter @central-login), and `accounts` is the last one on the list.

## Databases and whole machines

You do not copy **databases** while they are running, that applies here as in the office (chapter @office-backup). Have the database write a dump itself beforehand, with `pg_dump` for PostgreSQL or `mariadb-dump` for MariaDB. Put it under `/srv` half an hour before the backup, and the backup takes it along. Here too, it is what does not happen that counts: if the dump is from yesterday, something is wrong.

**Whole machines** are backed up by Proxmox itself. This does not replace the backup of the data, but after a disk failure it saves you setting everything up again. Put the copies on a drive that is not in the same server, here mounted under `/mnt/backup`:

```console {on="Proxmox VE"}
# pvesm add dir backup-disk --path /mnt/backup --content backup \
    --prune-backups keep-daily=7,keep-weekly=4
# vzdump 231 --storage backup-disk --mode snapshot --compress zstd
# pvesm list backup-disk
```

`vzdump` works while the machine is running [4]. As a trial, you restore the machine under a free number. `--unique` gives it a new hardware address, and `link_down=1` pulls out its network cable, so to speak, so that there are not two computers with the same address on the network. You take the file name from the list:

```console {on="Proxmox VE"}
# qmrestore backup-disk:backup/vzdump-qemu-231-2026_12_24-02_30_00.vma.zst 931 --unique 1
# qm set 931 --name trial --net0 virtio,bridge=vmbr30,link_down=1
# qm start 931
```

Sign in at the console and look for the data. After that, the trial disappears again with `qm stop 931` and `qm destroy 931 --purge`. With `destroy`, look at the number twice.

When everything works, the nightly job is added, either in the web interface under *Datacenter, Backup* or like this:

```console {on="Proxmox VE"}
# pvesh create /cluster/backup --id nightly --schedule '02:30' --storage backup-disk \
    --mode snapshot --compress zstd --vmid 201,231
```

> **Careful:** Anybody who takes over the Proxmox host can delete these copies. They are there for disk failures. Against extortionists, the copy on `offsite` helps. Larger environments use Proxmox Backup Server, which has separate rights for deleting. It was not tried out for this book.

## Exercise: The damage and the way back

**Part A: Building (90 minutes).** Set up `vault` and the access on `web`. Beforehand, create practice data with checksums on `web`:

```console {on="web, Debian 13"}
web# groupadd -f p-north
web# install -d -m 2775 -g p-north /srv/projects/north
web# cd /srv/projects/north
web# for i in 1 2 3 4 5; do head -c 200000 /dev/urandom > plan$i.txt; done
web# sha256sum * > /root/sums.txt
```

Carry out the three counter-checks from section @setting-up-the-backup and then run `pull-backup web` twice.

**Part B: The damage (10 minutes).** Play ransomware. Overwrite three files with random data, delete the fifth and run the backup once more, as if a night had passed:

```console {on="web, Debian 13"}
web# for i in 1 2 3; do head -c 200000 /dev/urandom > plan$i.txt; done; rm plan5.txt
```

**Part C: Back (30 minutes).** Find the last good version, restore the folder and prove it with the checksums. Stop the time from the first command to the last `OK`.

**Part D: The intruder on `vault` (45 minutes).** Set up `offsite`, copy all versions there and then try to delete them from `vault`. Write down how many versions there are before and afterwards.

**Part E: The empty folder (15 minutes).** On `web`, rename the folder `/srv/projects` to `/root/projects-old` and run the backup. What does the log say? Undo it afterwards.

**Part F: Paper (15 minutes).** Add to the page in the envelope: where `offsite` stands, who has the administrator password for it, both passwords, and the commands that bring back a whole server. Read them out loud. If there is a step that only you understand, write it out in full.

<details>
<summary>Hints</summary>

**Part A:** The second run without changes reports `0 new, 0 changed, 5 unmodified`. If you get `Permission denied`, first check the permissions of `authorized_keys` and whether `backup-reader` is in the group `ssh-users`.

**Part B:** The message now says `0 new, 3 changed, 1 unmodified`. It does not mention the deleted file, only `restic diff` shows it.

**Part C:** `sha256sum -c /root/sums.txt` in the folder `north` must show `OK` five times, and `ls -ld .` still `drwxrwsr-x` with the group `p-north`.

**Part D:** Before and afterwards, there is the same number of versions in the list. If there are fewer, `--append-only` is missing in `ARGS`, or the service was not restarted after the change.

**Part E:** `FAILED web`. The older versions are untouched, the image is empty. At the next good run, it fills up again. If you have other files under `/srv`, the check does not catch it. Then only the numbers in the message tell you that something is missing.

</details>

### How to check your solution

- The key of `vault` can read on `web`, but neither write nor open a command line.
- From `web`, you do not reach `vault`. From `vault`, you reach only port 22 on `web`, and from another computer in the LAN not even that.
- All five checksums are right after the restore, and you know how long it took.
- The attempt to delete on `offsite` failed, the number of versions has stayed the same.
- A failed backup leaves a line with `FAILED`.
- The password is on paper outside the server.

## Summary

- A backup that you can delete with your own passwords can be deleted by an intruder too.
- The backup computer fetches the data. The server has no way to it.
- One copy permits only adding over the network and is protected by different credentials.
- Older versions save you when the damage has already been backed up as well.
- The backup reports success, errors and the number of changed files.
- The password of the backup is on paper.
- The way back onto the server is practiced too, with checksums and a stopwatch.

### Review questions

1. The NAS in the office already fetches the data itself. What does `offsite` help against that the NAS does not?
2. Why may the key of the backup not write on the server, although that would make restoring more convenient?
3. In the morning, the backup reports `OK web 12 new, 48000 changed`. What do you do?
4. Why does `offsite` clean up itself, and not `vault`?
5. `vault` has burned down, `offsite` is still standing. What do you need to get at the data, and where is it?

<details>
<summary>Answers</summary>

1. Against somebody who also manages the NAS or the backup computer. There they can delete everything, on `offsite` they can only add over the network. If `offsite` stands in another building, it also helps against fire.
2. Otherwise, whoever takes over `vault` could also change all servers with this key. Restoring is rare, the key is there every day.
3. Have a look before the next backup runs. Maybe somebody has moved a large folder. Maybe encryption is under way right now. `restic diff` shows which files they are.
4. If `vault` were allowed to delete there, so would somebody who has taken over `vault`.
5. The address of `offsite`, the password of the backup and the credentials of the `rest-server`. All three were on `vault` too. That is why they are on the sheet in the envelope, and that is not kept in the same building as `vault`.

</details>

### New terms

append-only. Short explanations are in the glossary (chapter @glossary).

### What comes next

Every night, the backup now writes down whether it succeeded. So far, nobody reads that. Chapter @monitoring changes this, also for messages that *fail to appear*. Before that, we turn to the account with which an intruder could do the most damage: yours. Chapter @central-login divides administrator accounts in such a way that a hijacked workplace does not open the whole network.

## Sources {-}

1. Manual page rrsync(1), rsync 3.5.0, <https://download.samba.org/pub/rsync/rrsync.1>
2. restic: rest-server, version 0.13.0, description of the options, <https://github.com/restic/rest-server/blob/v0.13.0/README.md>
3. restic: manual, version 0.18.0, Removing backup snapshots, section "Security considerations in append-only mode", <https://github.com/restic/restic/blob/v0.18.0/doc/060_forget.rst>
4. Proxmox VE: manual page vzdump(1), version 9.3, <https://pve.proxmox.com/pve-docs/vzdump.1.html>
