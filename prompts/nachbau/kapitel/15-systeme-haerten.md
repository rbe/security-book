> **Status:** drawn from the finished chapter on 2026-12-23. It was not used for the
> first edition.

# Chapter 15: Systeme härten

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/15-systeme-haerten/content/15-systeme-haerten.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du ein System nach
  einer Checkliste härten, die Verbesserung messen und eine Datensicherung
  wirklich zurückspielen.
- **Prerequisites (as printed):** Kapitel 4, 5 und 13.
- **Length in the first edition:** about 2,300 words

## Opening scene
In the case from chapter 14, three servers had the same old local administrator account
with the same weak password. Whoever had it on the first had the other two for free.

## What the chapter must cover
- Attack surface and least privilege.
- Seven steps: keep it current (table per system), leave out, access, rights
  (`doas`, `sudo`), host firewall, data on the disk, logging and time.
- Measuring with Lynis and why the index is not a grade.
- What is worth it on each system.
- Backup as the last layer: 3-2-1-0, one copy that cannot be changed, fetching instead
  of pushing, practising the restore (table with three drills).
- Do it once, then always the same: configuration as text, Ansible as an outlook.

## Outline
- 15.1 Dreimal dasselbe Passwort
- 15.2 Angriffsfläche und minimale Rechte
- 15.3 Die sieben Schritte
  - Schritt 1: Aktuell halten
  - Schritt 2: Weglassen
  - Schritt 3: Zugänge
  - Schritt 4: Rechte
  - Schritt 5: Host-Firewall
  - Schritt 6: Daten auf dem Datenträger
  - Schritt 7: Aufzeichnen und Zeit
- 15.4 Messen mit Lynis
- 15.5 Besonderheiten der Systeme
- 15.6 Datensicherung: die letzte Schicht
  - Drei, zwei, eins, null
  - Holen statt bringen
  - Rücksicherung üben
- 15.7 Einmal richtig, dann immer gleich
- 15.8 Übung: Vorher und nachher
- 15.9 Zusammenfassung

## Figures
- `angriffsflaeche.svg` (Abbildung 15.1): Vor und nach der Härtung: Aus vielen
  Zugängen werden wenige. Caption: „Dasselbe System vor und nach der Härtung.
  Kein einzelner Schritt ist groß, die Summe schon.“

## Exercise
Measure, harden, measure again, restore a deleted directory and prove it with
checksums.

Parts as printed: Teil A: Messen (20 Minuten); Teil B: Härten (60 Minuten); Teil C: Noch einmal messen (15 Minuten); Teil D: Rücksichern (45 Minuten).

## New terms
Härtung (hardening), Angriffsfläche (attack surface), Minimale Rechte (least
privilege), Rechteausweitung (privilege escalation), Rücksicherung (restore).

## Sources of the first edition
Open each one again and check whether there is a newer version.

- Lynis, <https://cisofy.com/lynis/>
- CIS Benchmarks, <https://www.cisecurity.org/cis-benchmarks>
- Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, 29. April 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf>
- OpenBSD-Handbuchseiten doas.conf(5) und syspatch(8), <https://man.openbsd.org>
