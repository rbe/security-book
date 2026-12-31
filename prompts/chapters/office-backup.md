# Backup in the Small Office

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter your office has three copies of its data, one of them in a
  different building, and you have brought back a file and a whole folder from them.
- **Prerequisites:** Chapters @network-and-command-line and @workplaces. For the exercise you need
  your own computer and a USB stick or USB disk that may be erased.

## Opening scene
The office moved its file server, and the backup kept saving the old folder, now empty. Every
morning it reported "Successful, 0 errors". After eight months Jonas deletes a project by
mistake and finds out what the report was worth.

## Outline and content
- Eight months of success
- What a backup must survive
  3-2-1-0, one copy offline. A table: six kinds of damage and which copy survives each. RAID is
  no backup. Two numbers for the management: how much work may be lost, how long the restore may
  take.
- What belongs in it
  A table with the people who work with the data. Programs with a database export first. Nothing
  lives on the desktop.
- The daily copy: the NAS fetches it
  The NAS logs in at the server and reads. The server has no access to the NAS.
  - An account that can only read
    A second, read-only Samba share with its own account, allowed only from the address of the
    NAS. Counter-check: writing and deleting are refused, other accounts and other addresses
    too.
  - The NAS itself
    Own password that is in no browser, second factor, updates, versions for 90 days and one per
    month for a year, no way in from the internet. Locked versions (WriteOnce) as an extra.
- The weekly copy: two USB disks
  One disk in the cupboard, one at the home of the boss. `restic`, the same commands on Linux,
  Windows and macOS.
  - Setting it up once
    The password goes on paper.
  - Every Friday
    Back up, check, forget with `--keep-within` and `--keep-within-monthly`, unplug, swap.
  - How far back, and what for?
    Three cases by time. A backup is not an archive; the folder `Archive` is part of the backup.
  - Reading the numbers
  - Or over the internet?
    Three questions: duration, who may delete, contract.
- If the NAS is the file server
  The whole way for an office with Windows computers and no Linux server: snapshots, a second device that
  fetches every night, encrypted USB disks with the maker's program or `restic`, the archive.
  - The proof for this way
    A table of attempts. The last one restores without the NAS.
- Getting it back
  `snapshots`, `diff`, `find`, `restore` to a new place, never over the original.
  - Practicing at three levels
    A table: monthly, twice a year, yearly.
  - Who notices when nothing happens?
    A mail every night, also on success, and a paper list next to the cupboard.
- Exercise: The broken Friday

## Figures
- `three-places.svg`: The NAS fetches the data from the office server, one of two USB disks is
  always in a different building Caption: "Three copies in two places. The server has no way to
  the NAS, and the disk at home has no way to anybody."

## Exercise
On the reader's own computer with a USB stick: back up a small folder, damage it, find the last
good version, restore it and prove it with checksums.

- Part A: The list (30 minutes)
- Part B: Backing up (30 minutes)
- Part C: The damage (10 minutes)
- Part D: Back (20 minutes)
- Part E: The thief (10 minutes)
- Part F: Paper (15 minutes)

## Take care
- The outputs of `restic` are real, from Debian 13 with restic 0.18.0. The three versions were made on
  one day with `--time`; say so. The same commands ran on Windows Server 2025 and macOS 26 with
  restic 0.20.0.
- The share for the NAS was tried with Samba 4.22 in the copy of the office network. A real NAS, the
  change of disks and online storage were not tried; say so, also for the way without a Linux server.
- The periods are the same as in chapters @data-protection and @office-cloud and in the calendar.
- A copy that nobody can delete belongs to chapter @server-backup. Here the disk in the cupboard does that job.

## Tests
- `debian.sh`: the share that only the NAS can read, and the restic commands from the first copy to
  the way back with checksums, and which old versions stay. A folder stands for the USB disk. Not covered: Windows and macOS (own
  files), a real NAS, changing disks, online storage.
- `windows.ps1`: restic from the first copy to the way back, also for a file that is open, and the
  folder for the drive letter, and a network folder. A folder stands for the USB disk. Not covered:
  installing with winget, online storage, a share on a Windows server, a real NAS.
- `macos.sh`: installing restic with Homebrew, and restic from the first copy to the way back. A
  folder stands for the USB disk. Not covered: online storage.

## New terms
3-2-1 rule, RAID, NAS, RPO, RTO, deduplication, restore.

## Sources
- BSI: Top 10 Ransomware-Maßnahmen (top 10 measures against ransomware, in German), measure 8, retrieved on December 25, 2026, <https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Cyber-Sicherheitslage/Analysen-und-Prognosen/Ransomware-Angriffe/Top-10-Ransomware-Massnahmen/top-10-ransomware-massnahmen.html>
- Synology: WriteOnce White Paper for DSM 7.2, <https://global.download.synology.com/download/Document/Software/WhitePaper/Os/DSM/7.2/enu/WriteOnce_White_Paper_enu.pdf>
- restic: help text of `restic forget`, version 0.18.0
- restic: manual, Backing up, <https://restic.readthedocs.io/en/stable/040_backup.html>
- Synology: Hyper Backup, software specifications for DSM 7.3, <https://www.synology.com/en-us/dsm/7.3/software_spec/hyper_backup>
