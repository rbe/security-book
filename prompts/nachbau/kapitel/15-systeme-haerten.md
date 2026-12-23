# Chapter 15: Systeme härten

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/15-systeme-haerten/content/15-systeme-haerten.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du ein System nach
  einer Checkliste härten, die Verbesserung messen, Schreibrechte auf gemeinsamen
  Laufwerken aufteilen, eine Datensicherung
  wirklich zurückspielen und dein Büro gegen betrügerische E-Mails wappnen.
- **Prerequisites (as printed):** Kapitel 4, 5 und 13.
- **Length in the first edition:** about 2,300 words

## Opening scene
In the case from chapter 14, three servers had the same old local administrator account
with the same weak password. Whoever had it on the first had the other two for free.

## What the chapter must cover
- Attack surface and least privilege.
- Seven steps: keep it current (table per system), leave out, access, rights
  (`doas`, `sudo`), host firewall, data on the disk (and why disk encryption does not
  protect a running server, with a pointer to the table in 3.5), logging and time.
- Measuring with Lynis and why the index is not a grade.
- What is worth it on each system.
- Shared drives: who must write here, and who must read; rights go to groups; one folder
  per project with setgid; a Samba share (SMB3, encrypted); proof as a second user who
  can read but not overwrite, rename or delete; closing finished projects with `chown`
  and `chmod` (both are needed); what this does not stop (copying, administrators).
- Backup as the last layer: 3-2-1-0, one copy that cannot be changed, fetching instead
  of pushing, practising the restore (table with three drills).
- Email: three tricks (attachment, phishing, CEO fraud) and what helps against each;
  attachment filters and macros; SPF, DKIM and DMARC with example records, the way from
  `none` to `reject`, and what they do not prevent; a signed call-back rule on half a page;
  what to do after a click.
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
- 15.6 Gemeinsame Laufwerke: ein Projekt, nicht alle
  - Ordner und Gruppen anlegen
  - Die Freigabe
  - Der Beweis
  - Projekte schließen
- 15.7 Datensicherung: die letzte Schicht
  - Drei, zwei, eins, null
  - Holen statt bringen
  - Rücksicherung üben
- 15.8 E-Mail: Technik und eine Regel für Menschen
  - Anhänge entschärfen
  - Den Absender prüfen: SPF, DKIM und DMARC
  - Die Rückrufregel
  - Wenn doch jemand geklickt hat
- 15.9 Einmal richtig, dann immer gleich
- 15.10 Übung: Vorher und nachher
- 15.11 Zusammenfassung

## Figures
- `angriffsflaeche.svg` (Abbildung 15.1): Vor und nach der Härtung: Aus vielen
  Zugängen werden wenige. Caption: „Dasselbe System vor und nach der Härtung.
  Kein einzelner Schritt ist groß, die Summe schon.“

## Exercise
Measure, harden, measure again, restore a deleted directory and prove it with
checksums.

Parts as printed: Teil A: Messen (20 Minuten); Teil B: Härten (60 Minuten); Teil C: Noch einmal messen (15 Minuten); Teil D: Rücksichern (45 Minuten); Teil E: Die eigene Post (30 Minuten); Teil F: Das gemeinsame Laufwerk (45 Minuten).

## New terms
Härtung (hardening), Angriffsfläche (attack surface), Minimale Rechte (least
privilege), Rechteausweitung (privilege escalation), Setgid (setgid), Rücksicherung (restore), Phishing
(phishing), Chef-Betrug (CEO fraud), SPF, DKIM, DMARC.

## Sources of the first edition
Open each one again and check whether there is a newer version.

- Lynis, <https://cisofy.com/lynis/>
- CIS Benchmarks, <https://www.cisecurity.org/cis-benchmarks>
- Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, 29. April 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf>
- OpenBSD-Handbuchseiten doas.conf(5) und syspatch(8), <https://man.openbsd.org>
- Microsoft: Macros from the internet are blocked by default in Office, <https://learn.microsoft.com/en-us/microsoft-365-apps/security/internet-macros-blocked>
- BSI: Technische Richtlinie TR-03182, Email Authentication, Version 1.0, 24. Januar 2024, <https://www.bsi.bund.de/dok/TR-03182>
- IETF: RFC 9989, DMARC, Mai 2026, <https://datatracker.ietf.org/doc/rfc9989/>
- Polizei Berlin: Geschäftsführer-Schwindel (CEO-Fraud), <https://www.berlin.de/polizei/aufgaben/praevention/betrug/artikel.693958.php>
- Samba: Handbuchseite smb.conf(5), <https://www.samba.org/samba/docs/current/man-html/smb.conf.5.html>
