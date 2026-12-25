# Systeme härten

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du ein System nach einer Checkliste härten, die
  Verbesserung messen, Schreibrechte auf gemeinsamen Laufwerken aufteilen, Windows-Arbeitsplätze
  absichern und dein Büro gegen betrügerische E-Mails wappnen.
- **Prerequisites:** Kapitel @schluessel-und-zertifikate, @host-firewalls und @pf-einrichten.

## Opening scene
In the case from chapter @hochschulnetz, three servers had the same old local administrator account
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
    chapter @datenschutz.
  - Schritt 7: Aufzeichnen und Zeit
- Messen mit Lynis
  Why the index is not a grade.
- Besonderheiten der Systeme
  What is worth it on each system.
- Die Host-Firewall auf Servern
  nftables as the filter behind everything. SSH only from 10.10.10.0/24.
  - Der Weg mit Zonen: firewalld
  - Der direkte Weg: nft
    One complete file. The first matching rule wins. Containers can bypass the filter.
  - pf und nft nebeneinander
    One table.
- Gemeinsame Laufwerke: ein Projekt, nicht alle
  Who must write here, and who must read.
  - Ordner und Gruppen anlegen
    Rights go to groups; one folder per project with setgid.
  - Die Freigabe
    Samba (SMB3, encrypted).
  - Der Beweis
    As a second user who can read but not overwrite, rename or delete.
  - Projekte schließen
    `chown` and `chmod` (both are needed). What all this does not stop: copying, and
    administrators. Against them helps only the backup of chapter @datensicherung.
- E-Mail: Technik und eine Regel für Menschen
  Three tricks (attachment, phishing, CEO fraud) and what helps against each.
  - Anhänge entschärfen
    Attachment filters and macros. Office policies need the Enterprise editions of Microsoft
    365; Business editions use the rule in section @windows-arbeitsplätze.
  - Den Absender prüfen: SPF, DKIM und DMARC
    Example records, the way from `none` to `reject`, and what they do not prevent.
  - Die Rückrufregel
    Signed, on half a page. Voices, faces and good German prove nothing any more.
  - Üben statt belehren
    A table: first day, every three months, twice a year, yearly for the management. Count
    reports, not clicks.
  - Wenn doch jemand geklickt hat
- Konten außerhalb des Hauses
  Domain, mail, line, website, bank, password manager: a table with owner, administrators,
  second factor and way back. Five questions, and the list for leaving staff.
- Windows-Arbeitsplätze
  Measure, harden, measure again. Group SIDs instead of localised names.
  - Vorher messen
    Five commands and a table of good values. `net accounts` sets a length of at least 12 and
    ends the forced change of passwords.
  - Ohne Administratorrechte arbeiten
    Second account first, then take the rights away. A box on *Administratorschutz*, new since
    August 2026.
  - Den Virenschutz prüfen, statt ihm zu glauben
    EICAR test file (split in two strings). The status says "on" although an exclusion covers
    the whole drive.
  - Was Office nicht darf
    One ASR rule, audit first.
  - BitLocker und der Schlüssel, der woanders liegt
    `FullyEncrypted` with `ProtectionStatus` off is no protection. Practise the recovery key on
    a USB stick.
  - LAPS: Kein Administratorpasswort zweimal
  - Nachher messen
- Einmal richtig, dann immer gleich
  Configuration as text, Ansible as an outlook.
- Übung: Vorher und nachher

## Figures
- `angriffsflaeche.svg`: Vor und nach der Härtung: Aus vielen Zugängen werden wenige. Caption:
  „Dasselbe System vor und nach der Härtung. Kein einzelner Schritt ist groß, die Summe schon.“

## Exercise
Part H uses nftables on `gast` and tests from two zones, predicts the rule order, and fills the
diagonal of the rule matrix.

- Teil A: Messen (20 Minuten)
- Teil B: Härten (60 Minuten)
- Teil C: Noch einmal messen (15 Minuten)
- Teil D: Die eigene Post (30 Minuten)
- Teil E: Die Konten draußen (30 Minuten)
- Teil F: Das gemeinsame Laufwerk (45 Minuten)
- Teil G: Ein Windows-Arbeitsplatz (30 Minuten)
- Teil H: Die Host-Firewall (60 Minuten)

## Take care
Say at the end of the chapter what was tested. In the first edition:

- Lynis: the output shown is from version 3.0.9 on an Ubuntu test machine.
- ran with Samba 4.22 on Debian 13. The remarks on Windows and NAS were not tried.
- The DNS records in section @e-mail-technik-und-eine-regel-für-menschen are examples and were not tried with a mail server.
- The commands of section @windows-arbeitsplätze for accounts, virus protection and measuring ran on Windows 11
  Enterprise, those for BitLocker on a virtual disk instead of a USB stick. Not tried: device
  encryption in Windows Home, Administratorschutz, LAPS with a directory (nor with the Samba
  domain of chapter @zentrale-anmeldung), and the Office rule with a real macro.

## New terms
nftables, Härtung (hardening), Angriffsfläche (attack surface), Minimale Rechte (least
privilege), Rechteausweitung (privilege escalation), Setgid (setgid), Chef-Betrug (CEO fraud),
SPF (Sender Policy Framework), DKIM (DomainKeys Identified Mail), DMARC (Domain-based Message
Authentication, Reporting and Conformance), LAPS (Local Administrator Password Solution).

## Sources
- Lynis, <https://cisofy.com/lynis/>
- CIS Benchmarks, <https://www.cisecurity.org/cis-benchmarks>
- Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, 29. April 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf>
- OpenBSD-Handbuchseiten doas.conf(5) und syspatch(8), <https://man.openbsd.org>
- Microsoft: Macros from the internet are blocked by default in Office, <https://learn.microsoft.com/en-us/microsoft-365-apps/security/internet-macros-blocked>
- BSI: Technische Richtlinie TR-03182, Email Authentication, Version 1.0, 24. Januar 2024, Abschnitte 4.1.1 bis 4.1.11, <https://www.bsi.bund.de/dok/TR-03182>
- IETF: RFC 9989, Domain-Based Message Authentication, Reporting, and Conformance (DMARC), Mai 2026, <https://datatracker.ietf.org/doc/rfc9989/>
- Polizei Berlin: Geschäftsführer-Schwindel (CEO-Fraud), <https://www.berlin.de/polizei/aufgaben/praevention/betrug/artikel.693958.php>
- Samba: Handbuchseite smb.conf(5), <https://www.samba.org/samba/docs/current/man-html/smb.conf.5.html>
- BSI: Deepfakes, Gefahren und Gegenmaßnahmen, abgerufen am 24. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Informationen-und-Empfehlungen/Kuenstliche-Intelligenz/Deepfakes/deepfakes.html>
- Microsoft: Administrator protection, <https://learn.microsoft.com/en-us/windows/security/application-security/application-control/administrator-protection>
- EICAR: Anti-Malware Testfile, <https://www.eicar.org/download-anti-malware-testfile/>
- Microsoft: Attack surface reduction rules reference, <https://learn.microsoft.com/en-us/defender-endpoint/attack-surface-reduction-rules-reference>
- Microsoft: Device Encryption in Windows, <https://support.microsoft.com/help/4502379/windows-10-device-encryption>
- Microsoft: BitLocker overview, <https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker/>
- Microsoft: Find your BitLocker recovery key, <https://support.microsoft.com/help/4530477/windows-10-finding-your-bitlocker-recovery-key>
- Microsoft: What is Windows LAPS?, <https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-overview>
- Microsoft: Get started with Windows LAPS and Windows Server Active Directory, <https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-scenarios-windows-server-active-directory>
