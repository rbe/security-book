# Backup in the Small Office

**Learning goal:** After this chapter your office has three copies of its data, one of them in a different building, and you have brought back a file and a whole folder from them.

**Prerequisites:** Chapters @network-and-command-line and @workplaces. For the exercise you need your own computer and a USB stick or USB disk that may be erased.

> **Tested with:** The commands for `restic` ran in December 2026 on Debian 13 (version 0.18.0), and in January 2027 on Windows 11, Windows Server 2025 and macOS 26 (all version 0.20.0), with a folder in place of the USB disk. The share for the NAS was checked in a copy of the office network, a real NAS was not set up. So section @if-the-nas-is-the-file-server is a plan from the makers' descriptions, only its `restic` commands are tested the same way as the others. The network path in them led to a share on the same Windows computer, and signing in with `net use` was not tried. Also not tried out: the backup program of a NAS, swapping the disks, online storage, and a share on a Windows server. The three versions in the list were made on the same day, `restic` was given the dates with `--time`. What `restic forget` keeps was tried on Debian with a version every ten days over two years. On Windows and macOS, the command ran with a few versions from the same day.

## Eight months of success

In the spring, the planning office replaced its file server. The project data moved to a new folder, the backup did not move with it. Every night it backed up the old folder, which was now empty, and in the morning it reported: "Successful, 0 errors." That was even true.

In November, Jonas deleted a project by mistake and found out what the message was worth.

Nobody wants to have a backup. People want to have their data *back*. So this chapter begins with building and ends with bringing back, and only after that does the backup count as set up.

## What a backup must survive

The well-known **3-2-1 rule** has since been given a fourth number:

- **Three** copies of the data, counting the original,
- on **two** different kinds of storage,
- **one** of them in a different place,
- and **zero** errors at the last restore.

Since ransomware has existed, one more demand has been added: at least one copy has to be *offline*. The Federal Office for Information Security (BSI) calls a backup the most important preventive measure against extortion and demands that it is separated from the rest of the network after the backup has run [1]. That is because whoever is in the network with administrator rights deletes the backup first.

Go through the cases one by one, then you see what each copy is for:

| What happens | Second disk in the same device | NAS in the office | USB disk at the boss's home |
|---|---|---|---|
| Somebody deletes a folder | lost | helps | helps, as of last week |
| A disk dies | helps | helps | helps |
| The whole server dies | lost | helps | helps |
| Extortionists take over the server | lost | helps, if the server cannot delete anything there | helps |
| Extortionists take over the NAS too | lost | lost | helps |
| The building burns down | lost | lost | helps |

The first column is what brochures call **RAID**: two or more disks work together, and one of them may fail. That is useful so that work goes on on Tuesday. It is not a backup, because things are deleted on both disks at the same time.

You settle two numbers before you set anything up. **How much work may be lost?** That is the **RPO** (recovery point objective). With one backup per night, it is a whole day at worst. **How long may bringing it back take?** That is the **RTO** (recovery time objective). You only know this number once you have tried it out and timed it. Both are decisions for the management, because both cost money.

## What belongs in it

A backup can only give back what it has taken along. So Jonas first writes a list, together with the people who work with the data:

| What | Where it is | How it gets into the backup |
|---|---|---|
| Projects, administration, personnel, archive | Office server | every night |
| Accounting | Program on the accounting computer | In the evening, the program itself writes an export to the server |
| Files on the desktop | everywhere | not at all. Whoever wants to keep something puts it on the server |
| Mailboxes and files in the cloud | at the provider | a backup of their own, because the provider's recycle bin has an expiration date (section @the-recycle-bin-is-not-a-backup) |
| Settings of the router and NAS | in the device | export after every change, into the administration folder |
| Licenses and installation files | in old mails | into the administration folder |

The second line deserves a look. Accounting, inventory management and time recording almost always use a database, and its files change all the time. If you copy them while it is running, you get the beginning from a while ago and the end from now. Such programs have a backup function of their own. You use that, and your backup takes along its result.

The third line is a rule for people. Say it out loud, because on every desktop there is at least one file called `offer_final_new2`.

## The daily copy: the NAS fetches it

A **NAS** (network attached storage) is a small computer with disks that does nothing but store things. Almost all of them come with a backup program with a web interface. What matters is the direction in which it works.

Usually the server *sends* its data to the NAS. For that it needs the credentials of the NAS, and then the burglar has them too. The opposite direction is better: the NAS signs in to the server and *fetches* the data. An account that may only read is enough for that. Manuals call the one *push* and the other *pull*.

![The NAS fetches the data from the office server, one of two USB disks is always in a different building](../images/three-places.svg)

*Figure: Three copies in two places. The server has no way to the NAS, and the disk at home has no way to anybody.*

### An account that can only read

Set up a separate account for the backup on the server. On the office server, a Linux computer with Samba, that is an entry in `/etc/samba/smb.conf`:

```text {on="office server, Debian 13, Samba"}
[backup]
    path = /srv
    valid users = backup-reader
    hosts allow = 192.168.10.11
    read only = yes
    force user = root
    browseable = no
```

`force user = root` lets the account *read* every file, including those in the personnel folder. That is why there are three restrictions beside it: only reading, only this account, only from the address of the NAS. On a Windows server, you create an account for this that has only the permission *Read* in the whole data folder.

```console {on="office server, Debian 13, Samba"}
# useradd --system --shell /usr/sbin/nologin backup-reader
# smbpasswd -a backup-reader
# testparm -s
# systemctl restart smbd
```

Check the limits before you enter the account in the NAS. With these credentials, it has to look like this from the NAS, and that is exactly what we measured in the copy:

| Attempt | Result |
|---|---|
| From the NAS: read a file in the personnel folder | works |
| From the NAS: overwrite or delete a file | `NT_STATUS_ACCESS_DENIED` |
| From Mira's computer, with the same password | `NT_STATUS_ACCESS_DENIED` already when connecting |

### The NAS itself

A NAS that holds all the copies is the second-best target in the building. These rules make it a bad one:

- **An administrator password of its own** that is not valid anywhere else and not saved in the browser. The preset user `admin` is switched off.
- **Second factor** for the web interface. Almost all makers offer it.
- **No way in from the internet.** No port forwarding, no UPnP, no "convenient remote connection" by the maker (chapter @wifi).
- **No drive letter.** The backup folder is not connected on any workplace. What Mira sees as `S:` is also seen by malware on Mira's computer.
- **Automatic updates,** and the end of support is in the inventory.
- **Keep older versions.** Switch on *versions* or *snapshots* and keep them for as long as your deletion concept allows (section @what-you-have-to-deliver), here 90 days, and after that one version per month for a year. If the program knows only one period, choose the year. Without older versions, the NAS obediently fetches the encrypted files in the night after the attack.

Some devices can lock versions for a period, so that not even an administrator can delete them. Synology calls this *immutable snapshots*, and the period is at most 30 days [2]. If your device can do it, switch it on.

> **And if the NAS itself is the file server?** Then it is the original and not a copy. Section @if-the-nas-is-the-file-server has the way for this case.

## The weekly copy: two USB disks

The disk in a drawer in a different building is the only copy that nobody can get at over the network. You need two of them. Then, even during the swap, the only one is never on the road:

1. On Friday, Jonas connects disk A and starts the backup.
2. He waits for the message, checks, and disconnects the disk.
3. The boss takes disk A home and brings disk B back.
4. Next Friday it is B's turn.

During the week, disk B is in a cabinet in the office, *not* on the computer. A disk that is always plugged in gets encrypted along with the rest.

Many NAS devices have a USB port for this and a function that starts when a disk is plugged in. If you use it, pay attention to two things: the copy has to be *encrypted*, and you have to be able to read it without this NAS too. The free program `restic` does both. It works with the same commands on Linux, Windows and macOS, always encrypts, and creates a new version with every run. It stores identical parts only once. Thanks to this **deduplication**, many versions fit on one disk.

| System | Installation |
|---|---|
| Debian, Ubuntu | `sudo apt install restic` |
| Windows | `winget install restic.restic`, then open a new window |
| macOS with Homebrew | `brew install restic` |

### Setting it up once

First tell `restic` where the backup is. On the Linux server, the disk is mounted here at `/media/disk-a`:

```console {on="Debian 13, restic"}
# export RESTIC_REPOSITORY=/media/disk-a/backup
# restic init
enter password for new repository:
enter password again:
created restic repository 6abb2a5f39 at /media/disk-a/backup

Please note that knowledge of your password is required to access
the repository. Losing your password means that your data is
irrecoverably lost.
```

On Windows, only the first line is different, everything else is the same:

```console {on="Windows 11, restic"}
PS> $env:RESTIC_REPOSITORY = 'E:\backup'
```

> **Careful:** Take the warning literally. Write the password down on paper *now* and put it in the envelope with the emergency documents, not in the bag with the disk. In the password manager alone, it is no use if that ran on the server you are trying to restore.

### Every Friday

```console {on="Debian 13, restic"}
# restic backup /srv
using parent snapshot 120bce4d

Files:           0 new,     0 changed,     6 unmodified
...
snapshot a902e6f7 saved
# restic check --read-data-subset=5%
...
no errors were found
# restic forget --keep-within 90d --keep-within-monthly 1y --prune
```

The first command backs up, the second reads five percent of the stored data back and compares checksums. That way, a dying disk is noticed before you need it. The third forgets: of the last 90 days it keeps every version, after that one version per month for a year [3].

On Windows, `restic backup --use-fs-snapshot C:\Projects` also backs up files that are open at the moment [4]. For that, PowerShell has to run as administrator.

### How far back, and what for?

| You notice the loss | What helps |
|---|---|
| after days or weeks | a version of the last 90 days |
| after months | the monthly version from before |
| after more than a year | no backup. Only what is in the archive |

The office in the scene lost its project after eight months of empty backups. With 90 days alone, even a *good* backup would have forgotten a folder that somebody deleted in March and missed in November. Why not keep everything, then? Because a backup that never forgets anything breaks every promise to delete. So the period is in the deletion concept (section @what-you-have-to-deliver), and data with a short period, such as security logs, does not go into this backup.

**A backup is not an archive.** What has to be kept for six or eight years, such as invoices and business mail, and what the office wants to keep for good, such as finished projects, lies in a folder `Archive` that hardly anybody may open and nobody writes in every day (section @the-last-day-one-list). The backup copies this folder like every other. So the *current* version always contains it, no matter how old the files are. That helps only as long as somebody would notice if the folder disappeared: open one old file from it whenever you practice a restore.

### Reading the numbers

An office changes perhaps two hundred files a week. If one Friday it says `48000 changed`, somebody or something has touched all the files. Then you disconnect the disk *before* you think any further, and turn to chapter @emergency. If it says `0 new, 0 changed` although everybody has been working, you are backing up the wrong folder. By now, Jonas recognizes that case at once.

### Or over the internet?

Instead of the disk at the boss's home, online storage can be the other place too. `restic` encrypts before anything leaves the building, so all the provider sees is gibberish. You clear up three questions beforehand:

- **How long does it take?** At an upload speed of 40 megabits per second, 500 gigabytes need about 28 hours, and they have to come back too. After that, it is only the changes.
- **Who may delete there?** If your server can delete in the online storage, so can the burglar on the server. Chapter @server-backup shows how to prevent that.
- **Is there a data processing agreement?** Even encrypted personal data is still personal data (section @what-you-have-to-deliver).

## If the NAS is the file server

Many offices have no Linux server. There are Windows computers, and the NAS in the cabinet holds the originals: `S:` on every desk is a folder on it. Then everything so far is one device short. This is the way for such an office, with four parts:

| Copy | Where | How often | What it is for |
|---|---|---|---|
| **Snapshots** | on the NAS itself | every hour or every day | Somebody deletes or overwrites something. They are gone when the NAS is gone, so they do not count as a copy |
| **Second device** | another NAS, best of all in a different room | every night | The first NAS dies |
| **USB disks A and B** | cabinet and the boss's home | every Friday | Fire, theft, extortion |
| **Archive** | a folder on the NAS, in all copies | when a project ends | What has to stay for years |

**Snapshots** first, because they are only a switch in the administration page, if your model has them. Keep them for 90 days if the space is enough, and lock them for a period if the device can do it.

**The second device fetches,** as in section @the-daily-copy-the-nas-fetches-it: it signs in to the first one with an account that may only read. Some programs know only the other direction, the first NAS sends. Then the second one must keep versions that this account cannot delete, for example with locked snapshots of its own. If there is no money for a second NAS yet, a USB disk that is swapped *daily* takes its place.

**The maker's program for the USB disk** has a name such as *Hyper Backup*. Switch on four things in it: encryption, several versions, a check of the stored data, and a message after every run. The program for Synology devices offers all of them, and there is a separate program for Windows, macOS and Ubuntu that reads such a backup *without* the NAS [5]. Before you rely on another maker, look for exactly this last point. A backup that only the broken device can read is none.

If you do not find it, or do not want to depend on a maker, take the backup on Friday from a Windows computer. `restic` also reads network folders:

```console {on="Windows 11, restic"}
PS> $env:RESTIC_REPOSITORY = 'E:\backup'
PS> net use \\nas\office /user:backup-reader *
PS> restic backup \\nas\office
PS> restic check --read-data-subset=5%
PS> restic forget --keep-within 90d --keep-within-monthly 1y --prune
PS> net use \\nas\office /delete
```

The account `backup-reader` exists on the NAS, may read every folder and write in none. The star makes Windows ask for the password. The last line signs out again, so that nobody else at this computer uses the account. The option `--use-fs-snapshot` does not help here, because the files are on another device. So do it after hours, when nobody has a file open.

### The proof for this way

Write down the expectation first, then try:

| Attempt | Expected |
|---|---|
| Mira deletes a file on `S:` and gets it back from yesterday's snapshot | works |
| With `backup-reader`: read a file in the personnel folder | works |
| With `backup-reader`: overwrite or delete a file | refused |
| With the account from the first NAS: delete a version on the second one | refused |
| Connect the USB disk to a computer without the password | no file name can be read |
| On a computer that has never seen the NAS: bring back a folder from the USB disk while the NAS is switched off | works. Write down the time |

The last line is the most important. Try it before the NAS breaks, with only what is on the sheet in the envelope: the name of the program, where to get it, the password.

## Getting it back

The **restore** decides what the work up to here is worth. In this example, malware overwrote three files and deleted one last week, and Friday's backup faithfully took that along. Get an overview:

```console {on="Debian 13, restic"}
# restic snapshots --compact
ID        Time                 Host    Tags    Size
----------------------------------------------------------
120bce4d  2026-12-11 15:02:33  server          976.569 KiB
a902e6f7  2026-12-18 15:04:34  server          976.569 KiB
2249a03e  2026-12-25 15:01:35  server          781.257 KiB
----------------------------------------------------------
```

Which version is the last good one? `restic diff` compares two, `restic find` looks for a file in all of them:

```console {on="Debian 13, restic"}
# restic diff a902e6f7 2249a03e
M    /srv/projects/north/plan1.txt
M    /srv/projects/north/plan2.txt
M    /srv/projects/north/plan3.txt
-    /srv/projects/north/plan5.txt
...
# restic find plan5.txt
Found matching entries in snapshot a902e6f7 from 2026-12-18 15:04:34
/srv/projects/north/plan5.txt
```

So it is `a902e6f7`. Bring the folder back to a *new* place and never over the original. There may be something there that you still need:

```console {on="Debian 13, restic"}
# restic restore a902e6f7 --target /srv/restored --include /srv/projects/north
Summary: Restored 8 / 6 files/dirs (976.562 KiB / 976.562 KiB) in 0:00
```

Under `/srv/restored`, there is the whole path once more, that is, `/srv/restored/srv/projects/north`. Windows puts the drive in front as a folder: `C:\Projects\North` becomes `C:\restored\C\Projects\North`. Have a look, open a few files, and only then swap the folders. On Linux, owners, groups and permissions come back too.

You get a file back from the NAS through its web interface. Try that out too, because with every maker the way leads through different menus, and nobody likes to read manuals on a Monday morning.

> **Careful after an attack:** Do not plug the only clean disk into a computer that you do not trust. First the device is set up from scratch, then comes the data. The order is in chapter @emergency.

### Practicing at three levels

| Exercise | How often | Question |
|---|---|---|
| Bring back one file | monthly | Does it work at all? |
| Bring back a whole project folder, one of these times from the USB disk | every six months | How long does it take? |
| Pretend that the server is gone: get at the three most important folders from another computer | yearly | What do we need first? |

The third exercise often brings surprises to light: the credentials for the backup are in the password manager, and that runs on the server that is about to be restored.

### Who notices when nothing happens?

A backup that fails is mostly silent. So have the NAS send you a mail *every* night, for success too. If it does not come, something is wrong. A mail only for errors expects the broken device to go on sending mail.

So that reading them does not become a habit without looking, a list hangs beside the cabinet with the disk: date, disk A or B, changed files, initials. If two Fridays in a row are missing, the boss asks. She has signed that.

## Exercise: The broken Friday

The exercise runs on your own computer with practice data. Use a USB stick that may be erased.

**Part A: The list (30 minutes).** Fill in the table from section @what-belongs-in-it for your office, your club or your household. Ask at least one other person what is missing. Beside it, enter how much work may be lost.

**Part B: Backing up (30 minutes).** Install `restic`. Create a folder `exercise` with five text files, write down their checksums (section @the-building-blocks), set up the backup on the stick, and back the folder up twice.

**Part C: The damage (10 minutes).** Overwrite three files with other text, delete the fifth, and back up once more, as if a week had passed.

**Part D: Back (20 minutes).** Find the last good version, bring the folder back to a new place, and prove with the checksums that everything is right. Time it.

**Part E: The thief (10 minutes).** Disconnect the stick and plug it into another computer. What do you see without the password? Install `restic` there and bring back a file, using only what is on your note.

**Part F: Paper (15 minutes).** Write a page for the envelope: where the copies are, the password, the three commands for bringing data back. Give it to somebody who does not know this chapter, and have them explain to you what they would do with it.

<details>
<summary>Hints</summary>

**Part B:** The second run reports `0 new, 0 changed, 5 unmodified`. If `restic` reports a wrong password although you are sure, check the keyboard. Perhaps it is set to a different language.

**Part C:** The message now says `0 new, 3 changed, 1 unmodified`. It does not mention the deleted file, only `restic diff` shows that.

**Part D:** If only two checksums are right, you took the last version and not the last *good* one.

**Part E:** On the stick there are folders such as `data`, `index` and `keys` with files whose names consist of digits and letters. None of your file names are among them. If you get stuck on the other computer, something is missing from your note, and that is what this exercise has found.

</details>

### How to check your solution

- All five checksums are right after the restore, and you know how long it took.
- No file name can be read on the stick without the password.
- The password is on paper, and not with the stick.
- For your office, it is settled which copy is in a different building and who takes it there.
- A second person was able to explain the way back to you.

## Summary

- Three copies, two kinds of storage, one different place, zero errors at the last restore.
- Two mirrored disks in the same device are not a backup.
- The NAS fetches the data with an account that may only read. The server has no access to the NAS.
- One of two USB disks is always in a different building, encrypted and disconnected.
- Older versions save you if the damage has already been backed up too: 90 days completely, one per month for a year.
- What has to stay for years lies in an archive, and the backup copies the archive.
- If the NAS holds the originals, it needs a second device, and a disk that can be read without it.
- The number of changed files is read, and somebody notices when the message does not come.
- Only a restore that has been practiced is a backup.

### Review questions

1. The server has two mirrored disks. Somebody deletes a folder. Does the second disk help?
2. The backup is on a network drive that is permanently connected to the server. What is missing?
3. Why may the account of the NAS only read on the server?
4. On Friday, `restic` reports `12 new, 48000 changed`. What do you do first?
5. A customer demands that her data be deleted. Does it have to disappear from all backups at once?
6. In your office, the NAS is the file server and makes a snapshot every hour. How many copies do you have?

<details>
<summary>Answers</summary>

1. No. Both disks delete at the same time. They help only if one of them fails.
2. Independence. Whoever controls the server can reach the backup too. What is missing is a copy that cannot be changed from there, and one in a different place.
3. Otherwise, whoever takes over the NAS could use this account to destroy the originals too. For backing up, reading is enough, and a restore is so rare that it may have a way of its own.
4. Disconnect the disk. Perhaps somebody has only moved a large folder, perhaps files are being encrypted right now. After that, `restic diff` shows which files they are.
5. You delete it in the running system. It disappears from the backups by itself after the period you have settled, here after a year at the latest, because of the monthly versions. If you bring back an old version before that, you delete it once more afterwards. You have to be able to justify that your period is short enough (section @what-you-have-to-deliver).
6. One, the original. The snapshots are on the same disks and in the same device.

</details>

### New terms

3-2-1 rule, RAID, NAS, RPO, RTO, deduplication, restore. Short explanations are in the glossary (chapter @glossary).

### What comes next

The project data has been saved before anything happened to it. But mailboxes, calendars and shared folders are often not in the building at all any more. Chapter @office-cloud shows what the provider does for you there and what is left to you. The recycle bin appears in it too.

## Sources {-}

1. BSI: Top 10 Ransomware-Maßnahmen (top 10 measures against ransomware, in German), measure 8, retrieved on December 25, 2026, <https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Cyber-Sicherheitslage/Analysen-und-Prognosen/Ransomware-Angriffe/Top-10-Ransomware-Massnahmen/top-10-ransomware-massnahmen.html>
2. Synology: WriteOnce White Paper for DSM 7.2, <https://global.download.synology.com/download/Document/Software/WhitePaper/Os/DSM/7.2/enu/WriteOnce_White_Paper_enu.pdf>
3. restic: help text of `restic forget`, version 0.18.0
4. restic: manual, Backing up, <https://restic.readthedocs.io/en/stable/040_backup.html>
5. Synology: Hyper Backup, software specifications for DSM 7.3, <https://www.synology.com/en-us/dsm/7.3/software_spec/hyper_backup>
