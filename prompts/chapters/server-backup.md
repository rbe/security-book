# Datensicherung, die niemand löschen kann

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du eine Datensicherung bauen, die ein Einbrecher
  auf dem Server nicht löschen kann, und beweisen, dass sich daraus alles wiederherstellen
  lässt.
- **Prerequisites:** Kapitel @lab, @office-backup, @keys-and-certificates,
  @setting-up-pf und @hardening-servers. Aus Kapitel @office-backup brauchst du die 3-2-1-Regel
  und die beiden Zahlen für Verlust und Dauer.

## Opening scene
A friend who audits networks asks Jonas to delete his own backup, as if someone else sat at his
computer. The browser fills in the password of the NAS, and three clicks lead to "Alle löschen".
What is left is the disk from Friday, and it is Thursday.

## Outline and content
- Drei Klicks
- Was der neue Fall verlangt
  When one lost week is too much. A copy that is made every day and cannot be changed. A table:
  five kinds of damage and which copy survives each. 3-2-1, RPO and RTO are known from chapter
  @office-backup.
- Holen statt bringen
  Why pulling is better is explained in chapter @office-backup; only refer to it. `vault`
  pulls from `web`; rule 3 already allows it. `offsite` takes the second copy. In a real
  network `vault` stands in the Technikverwaltung with its own entry in the matrix, and `offsite`
  in another building behind the tunnel of chapter @vpn.
  - Die beiden Rechner anlegen
    Clones of the template, on `vmbr0` until their packages are installed. `offsite` gets its own
    administrator password.
- Die Sicherung einrichten
  - Auf `web`: ein Konto, das nur lesen kann
    Account `backup-reader`, one forced command (`rrsync -ro /srv` through `sudo`), and a key with
    `restrict` and `from`.
  - Auf `vault`: die Gegenprobe zuerst
    Reading works; writing and a shell are refused.
  - Versionen aufbewahren mit restic
    `restic` is known from the USB disk; why one copy is not enough. The password goes on the
    same sheet as the one of the USB disk.
  - Das Skript
    `pull-backup`: stops at the first error, reports `OK` with the number of changed files or
    `FAILED`, treats an empty source as an error, deletes after 90 days as in chapter
    @data-protection. An unusually high number of changed files is a cheap alarm for an attack.
- Die zweite Kopie: nur hinzufügen
  `rest-server` with `--append-only` and TLS on `offsite`, script `copy-backup`.
  - Der Beweis: als Einbrecher löschen
    403, and the number of versions stays the same.
  - Und wer räumt dort auf?
    `offsite` itself, with `--keep-within`, never with a rule that counts versions.
- Zurück auf den Server
  `snapshots`, `diff`, `find`, `dump` as a tar archive. Dump the parent folder, or the project
  folder loses its group and setgid.
  - Üben mit Servern
    Two more levels for the table in chapter @office-backup.
- Datenbanken und ganze Maschinen
  A dump before the backup. `vzdump`, test restore with the network cable unplugged, nightly
  job. Proxmox Backup Server is only named.
- Übung: Der Schaden und der Weg zurück

## Figures
- `backup-path.svg`: Der Rechner vault holt Daten von web und schickt neue Versionen an offsite,
  das nur Hinzufügen erlaubt. Caption: „Jede Verbindung beginnt beim Sicherungsrechner. Die
  roten Wege gibt es nicht.“

## Exercise
Random data overwrites three of five files, and the fifth is deleted. The restore is proven with
checksums and timed.

- Teil A: Bauen (90 Minuten)
- Teil B: Der Schaden (10 Minuten)
- Teil C: Zurück (30 Minuten)
- Teil D: Der Einbrecher auf `vault` (45 Minuten)
- Teil E: Der leere Ordner (15 Minuten)
- Teil F: Papier (15 Minuten)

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
- `lab.sh`: the read-only access, both scripts, the way back with checksums, the empty folder, and
  that "vault" cannot delete on "offsite". The firewall fw stands between LAN and DMZ. Not covered:
  Proxmox VE (vzdump, qmrestore), dumps of databases, cron, a copy to another place.

## New terms
Nur-Hinzufügen (append-only).

## Sources
- Handbuchseite rrsync(1), rsync 3.5.0, <https://download.samba.org/pub/rsync/rrsync.1>
- restic: rest-server, Version 0.13.0, Beschreibung der Optionen, <https://github.com/restic/rest-server/blob/v0.13.0/README.md>
- restic: Handbuch, Version 0.18.0, Removing backup snapshots, Abschnitt „Security considerations in append-only mode“, <https://github.com/restic/restic/blob/v0.18.0/doc/060_forget.rst>
- Proxmox VE: Handbuchseite vzdump(1), Version 9.3, <https://pve.proxmox.com/pve-docs/vzdump.1.html>
