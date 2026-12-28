# Arbeitsplätze, E-Mail und Konten

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du die Rechner und Telefone eines kleinen Büros
  prüfen und absichern, Schreibrechte auf gemeinsamen Laufwerken aufteilen, dein Büro gegen
  betrügerische E-Mails wappnen und sagen, wem die Konten bei fremden Firmen gehören.
- **Prerequisites:** Kapitel @kryptografie, @haeufige-angriffe und @host-firewalls. Für die
  Übung brauchst du einen Windows-Rechner oder Mac mit Administratorrechten und einen leeren
  USB-Stick.

## Opening scene
Jonas walks through the office with a clipboard and writes down what he sees at every desk: who
is an administrator, what the virus scanner says, which private phone reads the office mail. The
list is longer than he hoped.

## Outline and content
- Ein Rundgang mit Klemmbrett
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
  - Ein Passwort je Rechner
    Twelve entries in the password manager. Larger networks: point to section
    @laps-kein-administratorpasswort-zweimal.
  - Was Windows nicht aktualisiert
    `winget upgrade` lists the programs that Windows Update leaves alone.
  - Und die Macs?
    The same questions in one table with commands.
  - Nachher messen
- Telefone, mit denen gearbeitet wird
  New in the book: phones of the office and private phones with office mail.
  - Drei Wege
    Office phone, private phone with a separate area, private phone without office data. What
    each costs.
  - Zwei Fächer in einem Gerät
    Work profile on Android, managed Apple account on the iPhone. What the office can see and
    delete, and what it cannot.
  - Die Telefonregel
    Half a page, signed by both sides. Say who is asked before (data protection, staff council).
  - Wenn eines fehlt
    What the office does; the person follows section @telefon-verloren.
- Gemeinsame Laufwerke: ein Projekt, nicht alle
  Who must write here, and who must read. The commands for Linux are in section
  @eine-freigabe-mit-gruppenrechten.
  - Einrichten
    The same four rules on a NAS, Windows and Linux.
  - Ausprobieren
    As a second user: read works, change, rename and delete do not; the own project as
    counter-check.
  - Projekte schließen
    Nobody writes in a finished project. What this does not stop: copying, and administrators.
- E-Mail: Technik und eine Regel für Menschen
  Three tricks (attachment, phishing, CEO fraud) and what helps against each.
  - Anhänge entschärfen
    Attachment filters and macros. Office policies need the Enterprise editions of Microsoft
    365; Business editions use the rule in section @windows-arbeitsplätze.
  - Den Absender prüfen: SPF, DKIM und DMARC
    Example records, the way from `none` to `reject`, and what they do not prevent.
  - Den Weg schützen: DNSSEC, DANE und MTA-STS
    A table of the three. What the office does itself (sign the domain) and what only the provider can
    do (DANE belongs to the name of the mail server). Switch DNSSEC off before moving the domain. Three
    `dig` queries and a counter-check with a provider from the BSI's E-Mail-Checker.
  - Die Rückrufregel
    Signed, on half a page. Voices, faces and good German prove nothing any more.
  - Üben statt belehren
    A table: first day, every three months, twice a year, yearly for the management. Count
    reports, not clicks.
  - Wenn doch jemand geklickt hat
- Konten außerhalb des Hauses
  Domain, mail, line, website, bank, password manager: a table with owner, administrators,
  second factor and way back. Five questions, and the list for leaving staff.
- Kommen, wechseln, gehen
  One table with three columns. The change of task is the forgotten one. Who tells the administrator?
- Zu Hause, unterwegs und der gefundene Stick
  Four agreements at home, reading along on the train, searches at borders, found sticks and sticks
  from customers.
- Übung: Der Rundgang

## Exercise
Everything is done on the reader's own computer, phone and accounts, without the lab.

- Teil A: Ein Arbeitsplatz (30 Minuten)
- Teil B: Der Stick (20 Minuten)
- Teil C: Das fremde Projekt (20 Minuten)
- Teil D: Die eigene Post (30 Minuten)
- Teil E: Die Konten draußen (30 Minuten)
- Teil F: Die Telefone (20 Minuten)
- Teil G: Der erste und der letzte Tag (30 Minuten)

## Take care
Say at the end of the chapter what was tested. In the first edition:

- The Windows commands for accounts, virus protection and measuring ran on Windows 11 Enterprise,
  those for BitLocker on a virtual disk instead of a USB stick, `winget upgrade` on Windows Server
  2025. Not tried: device encryption in Windows Home, Administratorschutz, the Office rule with a
  real macro.
- The commands for the Mac ran on macOS 26 on a test machine.
- The DNS records are examples and were not tried with a mail server.
- The queries for DS and TLSA were checked against the sources, not run against a real provider.
- Work profiles and managed Apple accounts come from the documentation of Google, Apple and the BSI.
  No phone was set up.
- No legal advice: agreements about private phones touch labour law and data protection.

## Tests
- `windows.ps1`: the measurements, a second account for administration, the test file for the virus
  protection with and without an exclusion, the rule for Office in the settings, BitLocker with a
  recovery key on a virtual disk. Not covered: the Office rule with a real macro, Windows Home,
  administrator protection. A Windows Server does not have BitLocker until it is installed: those
  checks are left out there.
- `macos.sh`: the four commands for the Mac, and taking the rights of an administrator away. Not
  covered: switching on FileVault, "fdesetup changerecovery", phones.

## New terms
Chef-Betrug (CEO fraud), SPF (Sender Policy Framework), DKIM (DomainKeys Identified Mail), DMARC
(Domain-based Message Authentication, Reporting and Conformance), BYOD (bring your own device),
Arbeitsprofil (work profile), Geräteverwaltung (mobile device management (MDM)),
DANE (DNS-based Authentication of Named Entities),
MTA-STS (Mail Transfer Agent Strict Transport Security),
DS-Eintrag (delegation signer).

## Sources
- Microsoft: Administrator protection, <https://learn.microsoft.com/en-us/windows/security/application-security/application-control/administrator-protection>
- EICAR: Anti-Malware Testfile, <https://www.eicar.org/download-anti-malware-testfile/>
- Microsoft: Attack surface reduction rules reference, <https://learn.microsoft.com/en-us/defender-endpoint/attack-surface-reduction-rules-reference>
- Microsoft: Device Encryption in Windows, <https://support.microsoft.com/help/4502379/windows-10-device-encryption>
- Microsoft: BitLocker overview, <https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker/>
- Microsoft: Find your BitLocker recovery key, <https://support.microsoft.com/help/4530477/windows-10-finding-your-bitlocker-recovery-key>
- BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein SYS.3.2.1 Allgemeine Smartphones und Tablets, Abschnitte 2.8, 2.9 und Anforderung A10, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/07_SYS_IT_Systeme/SYS_3_2_1_Allgemeine_Smartphones_und_Tablets_Edition_2023.pdf>
- Google: Android Enterprise, Work Profile, abgerufen am 25. Dezember 2026, <https://www.android.com/intl/en_us/enterprise/work-profile/>
- Apple: Managing Devices and Corporate Data, abgerufen am 25. Dezember 2026, <https://www.apple.com/business/docs/resources/Managing_Devices_and_Corporate_Data.pdf>
- Microsoft: Macros from the internet are blocked by default in Office, <https://learn.microsoft.com/en-us/microsoft-365-apps/security/internet-macros-blocked>
- BSI: Technische Richtlinie TR-03182, Email Authentication, Version 1.0, 24. Januar 2024, Abschnitte 4.1.1 bis 4.1.11, <https://www.bsi.bund.de/dok/TR-03182>
- IETF: RFC 9989, Domain-Based Message Authentication, Reporting, and Conformance (DMARC), Mai 2026, <https://datatracker.ietf.org/doc/rfc9989/>
- Polizei Berlin: Geschäftsführer-Schwindel (CEO-Fraud), <https://www.berlin.de/polizei/aufgaben/praevention/betrug/artikel.693958.php>
- BSI: Deepfakes, Gefahren und Gegenmaßnahmen, abgerufen am 24. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Informationen-und-Empfehlungen/Kuenstliche-Intelligenz/Deepfakes/deepfakes.html>
- BSI: TR-03108 Secure Email Transport, Version 2.0, 1. Juni 2023, Abschnitte 4.1.5 bis 4.1.10, <https://www.bsi.bund.de/dok/TR-03108-en>
- BSI: E-Mail-Checker, abgerufen am 28. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Onlinekommunikation/E-Mail-Sicherheit/E-Mail-Checker/E-Mail-Checker_node.html>
- CaptainDNS: DANE/TLSA, die Komplettanleitung, abgerufen am 28. Dezember 2026, <https://www.captaindns.com/de/blog/dane-tlsa-complete-guide>
- BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine ORP.2 Personal (A1 und A2), CON.7 Informationssicherheit auf Auslandsreisen (A3 und A13) und SYS.4.5 Wechseldatenträger (A1), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
- U.S. Customs and Border Protection: Border Search of Electronic Devices, abgerufen am 28. Dezember 2026, <https://cbp.gov/travel/cbp-search-authority/border-search-electronic-devices>
- § 87 BetrVG, <https://www.gesetze-im-internet.de/betrvg/__87.html>
