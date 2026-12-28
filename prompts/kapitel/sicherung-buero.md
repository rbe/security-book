# Datensicherung im kleinen Büro

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel hat dein Büro drei Kopien seiner Daten, eine davon in
  einem anderen Haus, und du hast eine Datei und einen ganzen Ordner daraus zurückgeholt.
- **Prerequisites:** Kapitel @netzwerk-und-kommandozeile und @arbeitsplaetze. Für die Übung
  brauchst du deinen eigenen Rechner und einen USB-Stick oder eine USB-Platte, die leer sein
  darf.

## Opening scene
The office moved its file server, and the backup kept saving the old folder, now empty. Every
morning it reported "Erfolgreich, 0 Fehler". After eight months Jonas deletes a project by
mistake and finds out what the report was worth.

## Outline and content
- Acht Monate Erfolg
- Was eine Sicherung aushalten muss
  3-2-1-0, one copy offline. A table: six kinds of damage and which copy survives each. RAID is
  no backup. Two numbers for the management: how much work may be lost, how long the restore may
  take.
- Was hineingehört
  A table with the people who work with the data. Programs with a database export first. Nothing
  lives on the desktop.
- Die tägliche Kopie: das NAS holt ab
  The NAS logs in at the server and reads. The server has no access to the NAS.
  - Ein Konto, das nur lesen kann
    A second, read-only Samba share with its own account, allowed only from the address of the
    NAS. Counter-check: writing and deleting are refused, other accounts and other addresses
    too.
  - Das NAS selbst
    Own password that is in no browser, second factor, updates, versions for 90 days, no way in
    from the internet. Locked versions (WriteOnce) as an extra.
- Die wöchentliche Kopie: zwei USB-Platten
  One disk in the cupboard, one at the home of the boss. `restic`, the same commands on Linux,
  Windows and macOS.
  - Einmal einrichten
    The password goes on paper.
  - Jeden Freitag
    Back up, check, forget with `--keep-within`, unplug, swap.
  - Oder über das Internet?
    Three questions: duration, who may delete, contract.
- Zurückholen
  `snapshots`, `diff`, `find`, `restore` to a new place, never over the original.
  - Üben in drei Stufen
    A table: monthly, twice a year, yearly.
  - Wer merkt, wenn nichts passiert?
    A mail every night, also on success, and a paper list next to the cupboard.
- Übung: Der kaputte Freitag

## Figures
- `drei-orte.svg`: the office server, the NAS that fetches the data and the two disks that
  change places. Caption: „Drei Kopien an zwei Orten. Der Server hat keinen Weg zum NAS, und die
  Platte zu Hause hat zu niemandem einen.“

## Exercise
On the reader's own computer with a USB stick: back up a small folder, damage it, find the last
good version, restore it and prove it with checksums.

- Teil A: Die Liste (30 Minuten)
- Teil B: Sichern (30 Minuten)
- Teil C: Der Schaden (10 Minuten)
- Teil D: Zurück (20 Minuten)
- Teil E: Der Dieb (10 Minuten)
- Teil F: Papier (15 Minuten)

## Take care
- The outputs of `restic` are real, from Debian 13 with restic 0.18.0. The three versions were made on
  one day with `--time`; say so. The same commands ran on Windows Server 2025 and macOS 26 with
  restic 0.20.0.
- The share for the NAS was tried with Samba 4.22 in the copy of the office network. A real NAS, the
  change of disks and online storage were not tried; say so.
- A copy that nobody can delete belongs to chapter @datensicherung. Here the disk in the cupboard does that job.

## Tests
- `debian.sh`: the share that only the NAS can read, and the restic commands from the first copy to
  the way back with checksums. A folder stands for the USB disk. Not covered: Windows and macOS (own
  files), a real NAS, changing disks, online storage.
- `windows.ps1`: restic from the first copy to the way back, also for a file that is open, and the
  folder for the drive letter. A folder stands for the USB disk. Not covered: installing with
  winget, online storage, a share on a Windows server.
- `macos.sh`: installing restic with Homebrew, and restic from the first copy to the way back. A
  folder stands for the USB disk. Not covered: online storage.

## New terms
3-2-1-Regel (3-2-1 rule), RPO (recovery point objective), RTO (recovery time objective),
Deduplizierung (deduplication), Rücksicherung (restore), RAID (redundant array of independent
disks), NAS (network attached storage).

## Sources
- BSI: Top 10 Ransomware-Maßnahmen, Maßnahme 8, abgerufen am 25. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Cyber-Sicherheitslage/Analysen-und-Prognosen/Ransomware-Angriffe/Top-10-Ransomware-Massnahmen/top-10-ransomware-massnahmen.html>
- Synology: WriteOnce White Paper für DSM 7.2, <https://global.download.synology.com/download/Document/Software/WhitePaper/Os/DSM/7.2/enu/WriteOnce_White_Paper_enu.pdf>
- restic: Handbuch, Backing up, <https://restic.readthedocs.io/en/stable/040_backup.html>
