# Workplaces, Email and Accounts

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can check and secure the computers and phones of a
  small office, divide up write permissions on shared drives, prepare your office for fraudulent
  emails, and say who owns the accounts at outside companies.
- **Prerequisites:** Chapters @cryptography, @common-attacks and @host-firewalls. For the exercise
  you need a Windows computer or a Mac with administrator rights and an empty USB stick.

## Opening scene
Jonas walks through the office with a clipboard and writes down what he sees at every desk: who
is an administrator, what the virus scanner says, which private phone reads the office mail. The
list is longer than he hoped.

## Outline and content
- A tour with a clipboard
- Windows workplaces
  Measure, harden, measure again. Group SIDs instead of localised names.
  - Measuring before
    Five commands and a table of good values. `net accounts` sets a length of at least 12 and
    ends the forced change of passwords.
  - Working without administrator rights
    Second account first, then take the rights away. A box on *Administratorschutz*, new since
    August 2026.
  - Checking the virus protection instead of believing it
    EICAR test file (split in two strings). The status says "on" although an exclusion covers
    the whole drive.
  - What Office may not do
    One ASR rule, audit first.
  - BitLocker and the key that is somewhere else
    `FullyEncrypted` with `ProtectionStatus` off is no protection. Practise the recovery key on
    a USB stick.
  - One password per computer
    Twelve entries in the password manager. Larger networks: point to section
    @laps-no-administrator-password-twice.
  - What Windows does not update
    `winget upgrade` lists the programs that Windows Update leaves alone.
  - And the Macs?
    The same questions in one table with commands.
  - Measuring after
- Phones used for work
  New in the book: phones of the office and private phones with office mail.
  - Three ways
    Office phone, private phone with a separate area, private phone without office data. What
    each costs.
  - Two compartments in one device
    Work profile on Android, managed Apple account on the iPhone. What the office can see and
    delete, and what it cannot.
  - The phone rule
    Half a page, signed by both sides. Say who is asked before (data protection, staff council).
  - When one goes missing
    What the office does; the person follows section @gone-now-what.
- Shared drives: one project, not all
  Who must write here, and who must read. The commands for Linux are in section
  @a-share-with-group-permissions.
  - Setting it up
    The same four rules on a NAS, Windows and Linux.
  - Trying it out
    As a second user: read works, change, rename and delete do not; the own project as
    counter-check.
  - Closing projects
    Nobody writes in a finished project. What this does not stop: copying, and administrators.
- Email: technology and one rule for people
  Three tricks (attachment, phishing, CEO fraud) and what helps against each.
  - Making attachments harmless
    Attachment filters and macros. Office policies need the Enterprise editions of Microsoft
    365; Business editions use the rule in section @windows-workplaces.
  - Checking the sender: SPF, DKIM and DMARC
    Example records, the way from `none` to `reject`, and what they do not prevent.
  - Protecting the path: DNSSEC, DANE and MTA-STS
    A table of the three. What the office does itself (sign the domain) and what only the provider can
    do (DANE belongs to the name of the mail server). Switch DNSSEC off before moving the domain. Three
    `dig` queries and a counter-check with a provider from the BSI's E-Mail-Checker.
  - The callback rule
    Signed, on half a page. Voices, faces and good German prove nothing any more.
  - Practicing instead of lecturing
    A table: first day, every three months, twice a year, yearly for the management. Count
    reports, not clicks.
  - When somebody has clicked after all
- Accounts outside the house
  Domain, mail, line, website, bank, password manager: a table with owner, administrators,
  second factor and way back. Five questions, and the list for leaving staff.
- Joining, moving, leaving
  One table with three columns. The change of task is the forgotten one. Who tells the administrator?
- At home, on the road and the USB stick you found
  Four agreements at home, reading along on the train, searches at borders, found sticks and sticks
  from customers.
  A box "Outside Germany", only in the English edition, explains the works council.
- Exercise: The tour

## Exercise
Everything is done on the reader's own computer, phone and accounts, without the lab.

- Part A: One workplace (30 minutes)
- Part B: The stick (20 minutes)
- Part C: Somebody else's project (20 minutes)
- Part D: Your own mail (30 minutes)
- Part E: The accounts outside (30 minutes)
- Part F: The phones (20 minutes)
- Part G: The first day and the last (30 minutes)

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
CEO fraud, SPF, DKIM, DMARC, BYOD, work profile, mobile device management, DANE, MTA-STS, DS
record.

## Sources
- Microsoft: Administrator protection, <https://learn.microsoft.com/en-us/windows/security/application-security/application-control/administrator-protection>
- EICAR: Anti-Malware Testfile, <https://www.eicar.org/download-anti-malware-testfile/>
- Microsoft: Attack surface reduction rules reference, <https://learn.microsoft.com/en-us/defender-endpoint/attack-surface-reduction-rules-reference>
- Microsoft: Device Encryption in Windows, <https://support.microsoft.com/help/4502379/windows-10-device-encryption>
- Microsoft: BitLocker overview, <https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker/>
- Microsoft: Find your BitLocker recovery key, <https://support.microsoft.com/help/4530477/windows-10-finding-your-bitlocker-recovery-key>
- BSI: IT-Grundschutz-Kompendium, 2023 edition, module SYS.3.2.1 Allgemeine Smartphones und Tablets (smartphones and tablets in general, in German), sections 2.8, 2.9 and requirement A10, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/07_SYS_IT_Systeme/SYS_3_2_1_Allgemeine_Smartphones_und_Tablets_Edition_2023.pdf>
- Google: Android Enterprise, Work Profile, retrieved on December 25, 2026, <https://www.android.com/intl/en_us/enterprise/work-profile/>
- Apple: Managing Devices and Corporate Data, retrieved on December 25, 2026, <https://www.apple.com/business/docs/resources/Managing_Devices_and_Corporate_Data.pdf>
- Microsoft: Macros from the internet are blocked by default in Office, <https://learn.microsoft.com/en-us/microsoft-365-apps/security/internet-macros-blocked>
- BSI: Technical Guideline TR-03182, Email Authentication, version 1.0, January 24, 2024, sections 4.1.1 to 4.1.11, <https://www.bsi.bund.de/dok/TR-03182>
- IETF: RFC 9989, Domain-Based Message Authentication, Reporting, and Conformance (DMARC), May 2026, <https://datatracker.ietf.org/doc/rfc9989/>
- Berlin police: Geschäftsführer-Schwindel (CEO fraud, in German), <https://www.berlin.de/polizei/aufgaben/praevention/betrug/artikel.693958.php>
- BSI: Deepfakes, Gefahren und Gegenmaßnahmen (dangers and countermeasures, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Informationen-und-Empfehlungen/Kuenstliche-Intelligenz/Deepfakes/deepfakes.html>
- BSI: TR-03108 Secure Email Transport, version 2.0, June 1, 2023, sections 4.1.5 to 4.1.10, <https://www.bsi.bund.de/dok/TR-03108-en>
- BSI: E-Mail-Checker (in German), retrieved on December 28, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Onlinekommunikation/E-Mail-Sicherheit/E-Mail-Checker/E-Mail-Checker_node.html>
- CaptainDNS: DANE/TLSA, die Komplettanleitung (the complete guide, in German), retrieved on December 28, 2026, <https://www.captaindns.com/de/blog/dane-tlsa-complete-guide>
- BSI: IT-Grundschutz-Kompendium, 2023 edition, modules ORP.2 Personal (personnel, A1 and A2), CON.7 Informationssicherheit auf Auslandsreisen (information security on trips abroad, A3 and A13) and SYS.4.5 Wechseldatenträger (removable media, A1), in German, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
- U.S. Customs and Border Protection: Border Search of Electronic Devices, retrieved on December 28, 2026, <https://cbp.gov/travel/cbp-search-authority/border-search-electronic-devices>
- Section 87 of the Works Constitution Act (BetrVG), in German, <https://www.gesetze-im-internet.de/betrvg/__87.html>
