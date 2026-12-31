# Workplaces, Phones and Shared Drives

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can check and secure the computers and phones of a
  small office, notice systems that no longer get updates, and divide up write permissions on
  shared drives.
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
    Commands and a table of good values, with the version of the system and the screen lock. `net accounts` sets a length of at least 12 and
    ends the forced change of passwords.
  - Working without administrator rights
    Second account first, then take the rights away. A box on *Administratorschutz*, new since
    August 2026.
  - The screen that locks itself
    `InactivityTimeoutSecs`, with a restart and eleven minutes of waiting as the proof.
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
  - Versions without updates
    End of support in the list: update, replace or isolate. The private extension of Windows 10 is not for
    businesses.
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
- Exercise: The tour

## Exercise
Everything is done on the reader's own computer, phone and accounts, without the lab.

- Part A: One workplace (30 minutes)
- Part B: The stick (20 minutes)
- Part C: Somebody else's project (20 minutes)
- Part D: The phones (20 minutes)

## Take care
Say at the end of the chapter what was tested. In the first edition:

- The Windows commands for accounts, virus protection and measuring ran on Windows 11 Enterprise,
  those for BitLocker on a virtual disk instead of a USB stick, `winget upgrade` on Windows Server
  2025. Not tried: device encryption in Windows Home, Administratorschutz, the Office rule with a
  real macro.
- The commands for the Mac ran on macOS 26 on a test machine.
- The registry commands for version and screen lock have not run yet.
- Check the dates of Windows versions again before every release.
- Email is in chapter @office-email, leaving staff and old devices are in chapter @accounts-and-people.
- Work profiles and managed Apple accounts come from the documentation of Google, Apple and the BSI.
  No phone was set up.
- No legal advice: agreements about private phones touch labour law and data protection.

## Tests
- `windows.ps1`: the measurements, a second account for administration, the test file for the virus
  protection with and without an exclusion, the rule for Office in the settings, BitLocker with a
  recovery key on a virtual disk, the version of the system, the setting for the screen lock. Not covered: whether the screen really locks, the Office rule with a real macro, Windows Home,
  administrator protection. A Windows Server does not have BitLocker until it is installed: those
  checks are left out there.
- `macos.sh`: the five commands for the Mac, and taking the rights of an administrator away. Not
  covered: switching on FileVault, "fdesetup changerecovery", phones.

## New terms
BYOD, work profile, mobile device management.

## Sources
- Microsoft: Administrator protection, <https://learn.microsoft.com/en-us/windows/security/application-security/application-control/administrator-protection>
- Microsoft: Interactive logon: Machine inactivity limit, <https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-10/security/threat-protection/security-policy-settings/interactive-logon-machine-inactivity-limit>. The page names no registry value. It is in the Security Technical Implementation Guide for Windows 11, rule V-253444, <https://www.stigviewer.com/stigs/microsoft_windows_11/2026-05-19/finding/V-253444>
- EICAR: Anti-Malware Testfile, <https://www.eicar.org/download-anti-malware-testfile/>
- Microsoft: Attack surface reduction rules reference, <https://learn.microsoft.com/en-us/defender-endpoint/attack-surface-reduction-rules-reference>
- Microsoft: Device Encryption in Windows, <https://support.microsoft.com/help/4502379/windows-10-device-encryption>
- Microsoft: BitLocker overview, <https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker/>
- Microsoft: Find your BitLocker recovery key, <https://support.microsoft.com/help/4530477/windows-10-finding-your-bitlocker-recovery-key>
- Microsoft: Extended Security Updates (ESU) program for Windows 10, <https://learn.microsoft.com/en-us/windows/whats-new/extended-security-updates>
- Microsoft: Windows 11 Home and Pro, lifecycle, retrieved on December 31, 2026, <https://learn.microsoft.com/en-us/lifecycle/products/windows-11-home-and-pro>
- Microsoft: Windows 10 Extended Security Updates, offer for private users, retrieved on December 31, 2026, <https://www.microsoft.com/en-us/windows/extended-security-updates>
- BSI: IT-Grundschutz-Kompendium, 2023 edition, module SYS.3.2.1 Allgemeine Smartphones und Tablets (smartphones and tablets in general, in German), sections 2.8, 2.9 and requirement A10, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/07_SYS_IT_Systeme/SYS_3_2_1_Allgemeine_Smartphones_und_Tablets_Edition_2023.pdf>
- Google: Android Enterprise, Work Profile, retrieved on December 25, 2026, <https://www.android.com/intl/en_us/enterprise/work-profile/>
- Apple: Managing Devices and Corporate Data, retrieved on December 25, 2026, <https://www.apple.com/business/docs/resources/Managing_Devices_and_Corporate_Data.pdf>
