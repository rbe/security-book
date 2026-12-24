# Datensicherung und Rücksicherung

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du eine Datensicherung bauen, die ein
  Einbrecher auf dem Server nicht löschen kann, und beweisen, dass sich daraus alles
  wiederherstellen lässt.
- **Prerequisites:** Kapitel @recht-und-labor, @kryptografie, @pf-einrichten und @systeme-haerten.

## Opening scene
The office moved its file server, and the backup kept saving the old folder, now empty. Every
morning it reported "Erfolgreich, 0 Fehler". After eight months Jonas deletes a project by
mistake and finds out what the report was worth.

## Outline and content
- Acht Monate Erfolg
- Was eine Sicherung aushalten muss
  3-2-1-0, one copy that cannot be changed. A table: five kinds of damage and which copy
  survives each. Two numbers for the management: how much work may be lost, how long the
  restore may take.
- Holen statt bringen
  `tresor` pulls from `web`; rule 3 already allows it. `fern` takes the second copy. In a real
  network `tresor` stands in the Technikverwaltung with its own entry in the matrix, and `fern`
  in another building behind the tunnel of chapter @vpn.
  - Die beiden Rechner anlegen
    Clones of the template, on `vmbr0` until their packages are installed. `fern` gets its
    own administrator password.
- Die Sicherung einrichten
  - Auf `web`: ein Konto, das nur lesen kann
    Account `sicherung`, one forced command (`rrsync -ro /srv` through `sudo`), and a key with
    `restrict` and `from`.
  - Auf `tresor`: die Gegenprobe zuerst
    Reading works; writing and a shell are refused.
  - Versionen aufbewahren mit restic
    Why one copy is not enough. The password goes on paper.
  - Das Skript
    `pull-backup`: stops at the first error, reports `OK` with the number of changed files or
    `FAILED`, treats an empty source as an error, deletes after 90 days as in chapter @datenschutz. An
    unusually high number of changed files is a cheap alarm for an attack.
- Die zweite Kopie: nur hinzufügen
  `rest-server` with `--append-only` and TLS on `fern`, script `copy-backup`.
  - Der Beweis: als Einbrecher löschen
    403, and the number of versions stays the same.
  - Und wer räumt dort auf?
    `fern` itself, with `--keep-within`, never with a rule that counts versions.
- Zurückholen
  `snapshots`, `diff`, `find`, `dump` as a tar archive. Dump the parent folder, or the project
  folder loses its group and setgid.
  - Übung in drei Stufen
    A table: monthly, twice a year, yearly.
- Datenbanken und ganze Maschinen
  A dump before the backup. `vzdump`, test restore with the network cable unplugged, nightly
  job. Two USB disks for a very small office. Proxmox Backup Server is only named.
- Übung: Der Schaden und der Weg zurück

## Figures
- `sicherungsweg.svg`: Der Rechner tresor holt Daten von web und schickt neue Versionen an
  fern, das nur Hinzufügen erlaubt. Caption: „Jede Verbindung beginnt beim Sicherungsrechner.
  Die roten Wege gibt es nicht.“

## Exercise
Random data overwrites three of five files, and the fifth is deleted. The restore is proven
with checksums and timed.

- Teil A: Bauen (90 Minuten)
- Teil B: Der Schaden (10 Minuten)
- Teil C: Zurück (30 Minuten)
- Teil D: Der Einbrecher auf `tresor` (45 Minuten)
- Teil E: Der leere Ordner (15 Minuten)
- Teil F: Papier (15 Minuten)

## Take care
- Run everything between three Debian machines. The script must fail for an unknown host, for
  a missing restic password and for an empty source. The first edition used Debian 13, restic
  0.18.0, rest-server 0.13.0 and rsync 3.5.0 in containers without the firewall between them;
  the commands for whole machines ran on Proxmox VE 9.3 with a test disk. Say so.
- Do not hide the exit code of `restic backup` behind a pipe.
- `restic forget` with a single ID returns 0 although the server refuses. Compare the lists.
- Chapter @ueberwachen brings the messages of the backup to a person. Chapter @reagieren has the restores in
  its yearly plan.

## New terms
3-2-1-Regel (3-2-1 rule), RPO (recovery point objective), RTO (recovery time objective), Deduplizierung (deduplication), Nur-Hinzufügen (append-only),
Rücksicherung (restore).

## Sources
- Handbuchseite rrsync(1), rsync 3.5.0, <https://download.samba.org/pub/rsync/rrsync.1>
- restic: rest-server, Version 0.13.0, Beschreibung der Optionen, <https://github.com/restic/rest-server/blob/v0.13.0/README.md>
- restic: Handbuch, Version 0.18.0, Removing backup snapshots, Abschnitt „Security considerations in append-only mode“, <https://github.com/restic/restic/blob/v0.18.0/doc/060_forget.rst>
- Proxmox VE: Handbuchseite vzdump(1), Version 9.3, <https://pve.proxmox.com/pve-docs/vzdump.1.html>
