# Server härten

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du einen Server nach einer Checkliste härten,
  die Verbesserung messen, eine Host-Firewall mit nftables schreiben und eine Freigabe bauen, in
  der jede Gruppe nur ihr eigenes Projekt ändern darf.
- **Prerequisites:** Kapitel @keys-and-certificates, @host-firewalls und @setting-up-pf.
  Arbeitsplätze, Telefone und E-Mail behandelt Kapitel @workplaces.

## Opening scene
In the case from chapter @university-network, three servers had the same old local administrator account
with the same weak password. Whoever had it on the first had the other two for free.

## Outline and content
- Dreimal dasselbe Passwort
- Angriffsfläche und minimale Rechte
- Die sieben Schritte
  - Schritt 1: Aktuell halten
    A table per system.
  - Schritt 2: Weglassen
  - Schritt 3: Zugänge
  - Schritt 4: Rechte
    `doas`, `sudo`.
  - Schritt 5: Host-Firewall
  - Schritt 6: Daten auf dem Datenträger
    And why disk encryption does not protect a running server, with a pointer to the table in
    chapter @data-protection.
  - Schritt 7: Aufzeichnen und Zeit
- Messen mit Lynis
  Why the index is not a grade.
- Besonderheiten der Systeme
  What is worth it on each system.
- Die Host-Firewall auf Servern
  nftables as the filter behind everything. SSH only from 10.10.10.0/24.
  - Der Weg mit Zonen: firewalld
  - Der direkte Weg: nft
    One complete file. The first matching rule wins. Docker gets past `ufw`; details in chapter @confining-services.
  - pf und nft nebeneinander
    One table.
- Eine Freigabe mit Gruppenrechten
  Carries out what section @shared-drives-one-project-not-all decided, on a Linux
  server.
  - Ordner und Gruppen anlegen
    Rights go to groups; one folder per project with setgid.
  - Die Freigabe
    Samba (SMB3, encrypted).
  - Der Beweis
    As a second user who can read but not overwrite, rename or delete, with `smbclient`.
  - Projekte schließen
    `chown` and `chmod` (both are needed). Root is not stopped by this; pointer to chapter
    @server-backup.
- Einmal richtig, dann immer gleich
  Configuration as text, Ansible as an outlook.
- Ändern mit Rückweg
  Small, normal and urgent changes. Six steps. Commands that check without changing. A timer that
  restores the old file.
- Übung: Vorher und nachher

## Figures
- `attack-surface.svg`: Vor und nach der Härtung: Aus vielen Zugängen werden wenige. Caption:
  „Dasselbe System vor und nach der Härtung. Kein einzelner Schritt ist groß, die Summe schon.“

## Exercise
Part E uses nftables on `guest` and tests from two zones, predicts the rule order, and fills the
diagonal of the rule matrix.

- Teil A: Messen (20 Minuten)
- Teil B: Härten (60 Minuten)
- Teil C: Noch einmal messen (15 Minuten)
- Teil D: Das gemeinsame Laufwerk (45 Minuten)
- Teil E: Die Host-Firewall (60 Minuten)
- Teil F: Der Wecker (20 Minuten)

## Take care
Say at the end of the chapter what was tested. In the first edition:

- Lynis: the output shown is from version 3.0.9 on an Ubuntu test machine.
- The share ran with Samba 4.22 on Debian 13.
- Workplaces, phones, email and outside accounts belong to chapter @workplaces.

## Tests
- `debian.sh`: the SSH settings, locking an account, the nftables file and the order of its rules,
  the share with group rights and closing a project, the zones of firewalld. Not covered: Lynis
  scores (they differ with every machine), restarts, disk encryption. "admin" stands for the
  management network, "web" for every other one.

## New terms
nftables, Härtung (hardening), Angriffsfläche (attack surface), Minimale Rechte (least
privilege), Rechteausweitung (privilege escalation), Setgid (setgid).

## Sources
- Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, 29. April 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf>
- OpenBSD-Handbuchseiten doas.conf(5) und syspatch(8), <https://man.openbsd.org>
- Lynis, <https://cisofy.com/lynis/>
- CIS Benchmarks, <https://www.cisecurity.org/cis-benchmarks>
- Samba: Handbuchseite smb.conf(5), <https://www.samba.org/samba/docs/current/man-html/smb.conf.5.html>
- BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine OPS.1.1.3 Patch- und Änderungsmanagement und OPS.1.1.6 Software-Tests und -Freigaben, Anforderung A13, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
