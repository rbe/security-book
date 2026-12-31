# Workplaces, Phones and Shared Drives

**Learning goal:** After this chapter you can check and secure the computers and phones of a small office, notice systems that no longer get updates, and divide up write permissions on shared drives.

**Prerequisites:** Chapters @cryptography, @common-attacks and @host-firewalls. For the exercise you need a Windows computer or a Mac with administrator rights and an empty USB stick.

> **Tested with:** The commands in section @windows-workplaces for accounts, virus protection and measuring ran on Windows 11 Enterprise (build 26200), those for BitLocker on a virtual disk there instead of the USB stick, `winget upgrade` on Windows Server 2025. The commands for the Mac ran on macOS 26, except for `fdesetup changerecovery`. Not tried out: device management for phones, device encryption in Windows Home, administrator protection, and the Office rule with a real macro. These parts follow the makers' documentation. The commands for the version of the system and for the screen lock have not run yet, and nobody waited ten minutes in front of a screen.

## A tour with a clipboard

Friday, 2 p.m., half the office has already left for the weekend. Jonas goes from desk to desk and fills in a list. Twelve computers, four questions each. One hour, he estimates.

At 4 p.m. he knows: on nine computers, people work as administrator. On two, the virus protection checks everything except drive `C:`, because the drawing program was "so slow otherwise". One hard disk is encrypted, and the key to it is in the private account of the former intern. On the accounting desk, a private phone lights up and shows the first two lines of an invoice.

The taskbar had reported the same thing on all twelve computers: everything is fine.

## Windows workplaces

The planning office works on twelve Windows computers, and that is also where the mail arrives. Six things count on each of them: Who has administrator rights? Is the virus protection working? Is the disk encrypted? Is the local administrator password valid only here? Does the screen lock by itself? And does the system still get updates at all?

### Measuring before

Open PowerShell as administrator and record the current state. The name of the group of administrators depends on the language, but its number `S-1-5-32-544` is the same everywhere:

```console {on="Windows 11"}
PS> Get-LocalGroupMember -SID S-1-5-32-544
PS> Get-MpComputerStatus | Format-List AMRunningMode,RealTimeProtectionEnabled,
      IsTamperProtected,AntivirusSignatureAge
PS> Get-BitLockerVolume | Format-Table MountPoint,VolumeStatus,ProtectionStatus
PS> Get-NetFirewallProfile | Format-Table Name,Enabled
PS> net accounts
```

Two more questions need the registry, the place where Windows keeps its settings: which version is running, and after how many seconds does the screen lock?

```console {on="Windows 11"}
PS> (Get-CimInstance Win32_OperatingSystem).Caption
PS> $nt = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
PS> (Get-ItemProperty $nt).DisplayVersion
PS> $policy = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
PS> (Get-ItemProperty $policy).InactivityTimeoutSecs
```

| What to check | What is good |
|---|---|
| Members of the administrators | Only management accounts. Nobody who works there every day |
| `RealTimeProtectionEnabled`, `IsTamperProtected` | both `True` |
| `AntivirusSignatureAge` | 0 or 1, these are days |
| `ProtectionStatus` for `C:` | `On`. The word `FullyEncrypted` alone is not enough |
| Firewall (chapter @host-firewalls) | all three profiles `True` |
| Minimum length of the password | 12 or more. The factory setting is 0 |
| Version and end of support | a version that still gets updates, see [below](#versions-without-updates) |
| `InactivityTimeoutSecs` | 600 or less. Empty or 0 means: this lock is not set |

You set the minimum length with `net accounts /minpwlen:12`. With `/maxpwage:unlimited` you also do away with having to change the password every 42 days. That only produces `Summer2026!` and then `Autumn2026!`. If you sign in to a central directory, its values apply (chapter @central-login).

### Working without administrator rights

Malware may do whatever the person who is signed in may do. The first account that Windows creates during setup is an administrator, and mostly it stays that way. First create a second account for administration and try it out. Only then take the rights away from the everyday account:

```console {on="Windows 11"}
PS> $pw = Read-Host -AsSecureString
PS> New-LocalUser localadmin -Password $pw
PS> Add-LocalGroupMember -SID S-1-5-32-544 -Member localadmin
PS> Remove-LocalGroupMember -SID S-1-5-32-544 -Member mira
```

Mira signs out and in again. If a program wants to change something in the system after that, Windows asks for the name and password of `localadmin`. If this question appears when Mira is not installing anything, she calls Jonas.

Expect one program that supposedly needs administrator rights. Often it only wants to write to its own folder. Give the user rights to this one folder instead of handing them the whole computer.

> **New since August 2026:** If somebody has to stay an administrator, *administrator protection* in Windows 11 helps. It grants the high rights only for the single task and asks for confirmation every time [1]. Switch it on for one computer first, because some older software cannot cope with it.

### The screen that locks itself

Mira locks her screen when she gets up. Most of the time. For the rest there is a setting that locks every session after a period without a key or the mouse [2]. Ten minutes are a good beginning, five in a room with visitors:

```console {on="Windows 11"}
PS> $policy = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
PS> Set-ItemProperty $policy -Name InactivityTimeoutSecs -Value 600 -Type DWord
PS> Restart-Computer
```

The value counts in seconds and applies to everybody who signs in to this computer. It works only after a restart [2]. In a central directory, the same setting is called *Interactive logon: Machine inactivity limit*. On the Mac, you set it in the system settings under *Lock Screen*.

> **The proof:** Leave the computer alone for eleven minutes. What you expect: afterwards it asks for the password. If a program that shows a video or a presentation keeps the screen awake, you see it now and not in front of a visitor.

### Checking the virus protection instead of believing it

With Defender, Windows comes with usable virus protection. Whether it really steps in, a harmless test file shows you, the EICAR file. The makers have agreed on its content, and almost all programs react to it [3]. Here it is in two parts, otherwise this book might be reported:

```console {on="Windows 11"}
PS> $e = 'X5O!P%@AP[4\PZX54(P^)7CC)7}$EICAR' +
         '-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*'
PS> New-Item -ItemType Directory C:\check
PS> Set-Content C:\check\test.txt $e
PS> Get-Content C:\check\test.txt
Get-Content : Operation did not complete successfully because the file
contains a virus or potentially unwanted software.
PS> Get-MpThreat | Format-List ThreatName
ThreatName : Virus:DOS/EICAR_Test_File
```

That is how it should look. On the first attempt for this chapter, it looked different: the test computer reported virus protection and real-time protection as switched on, and the file could be read undisturbed all the same. The explanation was in another list:

```console {on="Windows 11"}
PS> (Get-MpPreference).ExclusionPath
C:\
D:\
```

Somebody had *excluded* both drives from the check. For the operator of these test computers, that was deliberate. In an office, such an entry comes from software that "does not run with virus protection", or from an attacker who wants to be left in peace. Remove it with `Remove-MpPreference -ExclusionPath 'C:\'` and repeat the test. After that, the message above appeared.

Every find is in the event log `Microsoft-Windows-Windows Defender/Operational` under the number 1116. A find that only Mira sees is of little help to you. So agree that every such message gets to you, and look with `Get-MpThreat` at the quarterly check. For larger networks, chapter @monitoring collects these lines in one place.

### What Office may not do

A macro only becomes dangerous when it *starts* something. Exactly that is forbidden by a rule in Defender from the group *Attack Surface Reduction* (ASR), regardless of the edition of Windows and Office [4]. First set it to observing:

```console {on="Windows 11"}
PS> $rule = 'd4f940ab-401b-4efc-aadc-ad5f3c50688a'
PS> Add-MpPreference -AttackSurfaceReductionRules_Ids $rule `
      -AttackSurfaceReductionRules_Actions AuditMode
PS> Get-MpPreference | Format-List AttackSurfaceReductionRules_*
```

While observing, Defender only writes to the log what it *would* have prevented. If after two weeks you find no program there that you need, replace `AuditMode` with `Enabled`. The rule works only if Office is in the usual program folder and Defender is the active virus protection.

### BitLocker and the key that is somewhere else

You can switch on BitLocker from the *Pro* edition upwards. *Home* has the simpler device encryption. It starts by itself when somebody signs in with a Microsoft account, and puts the key into *this* account [5]. Check both:

- Whoever uses only a local account can have an encrypted disk without protection: the key then lies openly beside it [6]. This is how you recognize it: `VolumeStatus` reports `FullyEncrypted`, but `ProtectionStatus` reports `Off`.
- If the former intern set up the computer, the key may be in *their* private account. Microsoft cannot restore a lost key [7].

`manage-bde` shows the recovery key:

```console {on="Windows 11"}
PS> manage-bde -protectors -get C:
    Numerical Password:
      ID: {9FE963EA-620B-41E7-9558-62A604CF570D}
      Password:
        257807-098197-641036-702944-538175-181500-379698-128854
```

Save it in the office's password manager, together with the name of the computer and the first eight characters of the ID. That is what the blue screen asks for when the time comes. Mostly the time comes after an update of the BIOS, on a Monday morning.

You can try out on an empty USB stick, here `T:`, if you know how to handle such a key. Encrypt it, lock it, and open it *only* with the recovery key:

```console {on="Windows 11"}
PS> Enable-BitLocker T: -UsedSpaceOnly -PasswordProtector -Password $pw
PS> Set-Content T:\plan.txt hello
PS> Add-BitLockerKeyProtector T: -RecoveryPasswordProtector
PS> Lock-BitLocker T: -ForceDismount
PS> Test-Path T:\plan.txt
False
PS> Unlock-BitLocker T: -RecoveryPassword 257807-098197-...
PS> Get-Content T:\plan.txt
hello
```

### One password per computer

The account `localadmin` now exists on twelve computers. If it has the same password everywhere, the weakest of them is enough for a burglar. With twelve computers, the password manager is all you need against that: twelve entries, twelve random passwords. In larger networks, a function of Windows does this for you. It needs a central directory and is therefore in section @laps-no-administrator-password-twice.

### What Windows does not update

Windows Update takes care of Windows and Office. The drawing program, the PDF viewer and the tool for packing files each have their own idea of when it is time. One command gives you a list:

```console {on="Windows 11"}
PS> winget upgrade
```

It shows every program for which `winget` knows a newer version. `winget upgrade --all` installs them. Try that on *one* computer first, because some specialist software gets along only with certain versions of its helpers. What is missing from the list, you update by hand. Write these programs down, otherwise they are noticed only when they cause trouble.

### Versions without updates

A system whose maker no longer delivers updates gets one more open door with every month, and no setting closes it. Support for Windows 10 ended on October 14, 2025 [8]. Windows 11 is not safe by itself either: with Home and Pro, every yearly version has an end of its own. Version 24H2 reached it in October 2026, 25H2 follows in October 2027 [9].

> **Careful:** Many people have extended the updates for Windows 10 at home, until October 12, 2027. This offer is for private users. Microsoft says that it cannot be used in commercial scenarios [10]. An office has to buy an extension of its own, per device and year, for at most three years, and the price doubles every year [8].

So the list gets a column "End of support", and for every line where the date is near or past, there is one of three answers:

1. **Update,** if the computer can do it. That is the normal case.
2. **Replace.** Take the date into next year's budget, not into next year's surprise.
3. **Isolate,** if a machine or an old specialist program needs the old system. It gets a network of its own without the internet and without mail (section @separating-what-comes-behind-it), and a date on which you ask again.

"We will keep an eye on it" is not among them. The same question goes to every phone, every printer and the NAS. When the old computer leaves, section @when-devices-leave says how.

### And the Macs?

On macOS you ask the same questions, only with different commands:

```console {on="macOS 26"}
$ fdesetup status
$ dseditgroup -o checkmember -m mira admin
$ sysadminctl -screenLock status
$ softwareupdate --schedule
$ sw_vers -productVersion
```

| Command | What is good |
|---|---|
| `fdesetup status` | `FileVault is On.` |
| `dseditgroup` | `no mira is NOT a member of admin` |
| `sysadminctl` | a lock after a few seconds, not `off` |
| `softwareupdate` | `Automatic checking for updates is turned on` |
| `sw_vers` | a version for which Apple still delivers security updates |

The message of `softwareupdate` only says that the Mac *looks* for updates. On our test computer, it said so although none of them was installed automatically. So also look in the system settings under *General, Software Update*.

You take the rights away in the system settings under *Users & Groups* or with `sudo dseditgroup -o edit -d mira -t user admin`. Here too: first create the second account and try it out. FileVault shows the recovery key only when you switch it on. If you do not have it, `sudo fdesetup changerecovery -personal` creates a new one.

### Measuring after

Repeat the commands from the beginning and put the second list beside the first. Enter seven values per computer: administrators, virus protection, exclusions, `ProtectionStatus`, where the key is kept, screen lock, end of support. With twelve computers, that is half a page, and at least one field will surprise you.

## Phones used for work

Mira answers mail on the streetcar. On the building site, the site manager photographs the crack in the wall and sends the picture to a chat group. Both use their own phone, and nobody has ever asked them to do it differently. So customer data is on devices that do not belong to the office, that nobody knows about, and that get left behind on trains.

Chapter @your-phone shows how to lock a phone, keep it up to date and erase it when it is lost. This section is about the question that only comes up in an office: who owns what is on it?

### Three ways

| Way | For it | Against it |
|---|---|---|
| **Phone from the office** | You decide about updates and apps, and it comes back when somebody leaves | Costs money, and many people do not like to carry two devices |
| **Private phone with a separate area** | Office and private things are in two compartments, the office can delete only its own | Needs device management |
| **No office on the phone** | Nothing that can get lost | Lasts in everyday life only for people who really need nothing on the road |

The fourth way is the most common one: everybody sets up their office account somewhere, and there is no rule. Manuals call the use of private devices for work **BYOD** (bring your own device). The Federal Office for Information Security (BSI) lists the consequences: whoever erases the device in an emergency may hit the private data too. The IT people cannot check every device. And when it is repaired, a stranger sees the company's data [11].

### Two compartments in one device

For the middle way, both worlds come with something. Android calls it a **work profile**, Apple calls it *User Enrollment*. Office apps and their data are in a separate area of their own. **Mobile device management** (MDM) switches it on and can remove it again. Many office packages from the cloud contain a simple version. Have a look before you buy anything.

Your colleagues' first question is: *Can the boss see my photos then?* You can reassure them:

| | The office can | The office cannot |
|---|---|---|
| Android with a work profile [12] | manage apps in the work profile, delete the work profile remotely | see which private apps you use, delete the private area |
| iPhone with User Enrollment [13] | set up office apps and accounts, require a passcode, delete office data | see private data or apps, ask for the location, erase the whole device |

Put this table up before you switch the management on. Otherwise a rumor starts, and it will be faster than any explanation.

### The phone rule

Half a page is enough. The BSI demands a binding policy for mobile devices that also covers how they are kept and how a loss is reported [11]:

```text
Phone rule of the planning office

Office mail and files only in the apps that the office has set up.
No customer numbers, plans or building site photos in private chats.
Screen lock with at least six digits, updates switched on.
Lost or stolen: call AT ONCE, at night too, even if it may
  only be lying in the car. Number: ____________
When somebody leaves, the office removes its area. Private things stay.
Promise: nobody gets into trouble for reporting a loss.

Signature of the boss
```

The second line needs a substitute, otherwise it will last until Tuesday. Set up a place where building site photos get to *more easily* than into the chat, for example an app for the project folder. Private messengers often read the whole address book [11], and that is where your customers are.

### When one goes missing

When a phone is lost, the order counts:

1. **End the sessions and change the password,** in the office account and from another device. That works at once, even if the phone is switched off.
2. **Delete the office area** through the device management. That works only when the phone is online again.
3. **Have the SIM card blocked** and locate, lock and erase the device, as in section @gone-now-what.
4. **Write down** what was on it, whether the lock was on, and since when it has been missing. From that you decide whether the loss has to be reported to the data protection authority (section @whom-you-call-and-what-you-report).

> **The proof:** Take an old phone, set up the office area and save a private photo beside it. Then remove the office area through the management. What you expect: the office mail is gone, the photo is still there. Only after that do you promise your colleagues that this is how it works.

## Shared drives: one project, not all

Everybody could write to the planning office's network drive. That is why the ransomware did not need a single vulnerability. It ran with the rights of the employee who had opened the attachment, and these rights were enough for every file in the company. Malware can destroy exactly as much as the person who is signed in may change.

That gives you a simple question for every folder: *who has to write here?* Reading is a second, separate question.

| Folder | Write | Read |
|---|---|---|
| Current project | Project group | Everybody in the office |
| Finished project | Nobody | Everybody in the office |
| Personnel | Personnel group | Only the personnel group |

Always give permissions to **groups** and never to single people. If somebody changes projects, you change one membership and not the permissions of a thousand files. And do not make an exception for the boss: her account does not need write permissions for everything either. Her mailbox is the most coveted.

### Setting it up

On a storage device (network attached storage, NAS), you create groups and folder permissions in the web interface. On Windows it is groups, a share and the permissions in the NTFS file system. On a Linux server it is done with Samba, described line by line in section @a-share-with-group-permissions. The same applies everywhere:

1. One group per project, plus one for the whole office.
2. One folder per project. The project group may write, the office may read.
3. The share and the file system each have permissions of their own. The stricter one wins.
4. A folder such as "Personnel" cannot even be opened by anybody else.

### Trying it out

Sit down at Mira's computer, sign in as Mira and do what ransomware would do: overwrite, rename and delete a file in somebody else's project, North. Write down beforehand what you expect.

| Attempt in "North" | Expected |
|---|---|
| Open a file | works |
| Change a file and save it | refused |
| Rename a file | refused |
| Delete a file | refused |
| The same steps in Mira's own project, South | all work |

The last line is the counter-check. Without it you do not know whether the permissions are working or whether the whole drive just happens to be stuck.

### Closing projects

Nobody changes a finished project any more. Take the write permissions away from everybody, including those who worked on it, and it is no longer prey. After a few years, most of the drive is protected in this way without it bothering anybody.

Two gaps remain. Ransomware that does not destroy project data but *copies* it and threatens to publish it needs only read permission. So with confidential projects, limit reading too. And none of these permissions apply to whoever becomes administrator of the storage. The only thing that helps against that is a backup that nobody can delete from there. It is the topic of chapter @office-backup.

## Exercise: The tour

**Part A: One workplace (30 minutes).** Measure one computer with the commands from section @windows-workplaces. Create the test file and read the list of exclusions. Set the screen lock and wait for it. Look up until when your version gets updates. Then find this computer's recovery key *without* using the computer. At the end, delete the folder `C:\check`.

**Part B: The stick (20 minutes).** Encrypt an empty USB stick, lock it, and open it only with the recovery key.

**Part C: Somebody else's project (20 minutes).** Fill in the table from section @shared-drives-one-project-not-all for a folder that you should really only be able to read. Use a test file that nobody will miss.

**Part D: The phones (20 minutes).** Ask in your office or club which phones have mail or files on them. Look in the account management of your mailbox to see which devices are signed in there, and compare. Decide on one of the three ways.

<details>
<summary>Hints</summary>

**Part A:** If the test file can still be read, look at the exclusions first and then at `AMRunningMode`. If it does not say `Normal`, another virus protection is in charge, and you check its message. If you cannot find the key, `manage-bde` shows it as long as the computer is still running. Today is the right day to write it down.

**Part C:** If you can change the file although you do not belong to the project, the permissions have been given to "Everyone" or to the whole company. If you cannot even change it in *your* project, the counter-check is missing, and you have proved nothing.

**Part D:** The list of devices that are signed in is almost always longer than your colleagues' answers. It includes old phones in drawers and tablets that have been sold. Sign out whatever nobody knows any more.

</details>

### How to check your solution

- The virus protection reported the test file, and the recovery key is in a second place.
- Nobody works as administrator in everyday life, and you have seen on one computer that Windows asks for the other account.
- In somebody else's project you can read, but not change, rename or delete anything.
- The computer locked itself, and you know the date on which its updates end.
- For every phone with office data, you know the person.

## Summary

- At workplaces, no administrator rights in everyday life, virus protection that has been *checked*, an encrypted disk with the key in another place, no local password twice, and a screen that locks itself.
- A system without updates is updated, replaced or isolated. The private extension for Windows 10 is not for offices.
- On phones, office and private things belong in separate areas. After a loss, first end the sessions, then erase the device.
- On shared drives, only the project group writes, and in finished projects nobody.

### Review questions

1. A computer reports real-time protection as switched on. What is still missing as proof?
2. Why does the boss not get write permissions everywhere either?
3. One computer still runs Windows 10, and your neighbor still gets updates for it at home. Why does that not help the office?
4. A milling machine is controlled by a computer that cannot be updated. What do you do?
5. Mira's phone is on the train and switched off. Why do you first end the sessions of her account and not first erase the device?

<details>
<summary>Answers</summary>

1. A test file that it really reports. Exclusions for whole drives change nothing in the status display.
2. Otherwise malware in her account could change everything. Rights follow the task, not the rank.
3. The neighbor's extension is for private users and may not be used in a business. The office updates or replaces the computer, or pays for the extension for organizations.
4. Isolate it: a network of its own, no internet, no mail, plans only by way of a checked path, and a date on which you ask again about a replacement.
5. The command to erase does not reach a phone that is switched off. Ending the sessions takes effect at the provider, so at once.

</details>

### New terms

BYOD, work profile, mobile device management. Short explanations are in the glossary (chapter @glossary).

### What comes next

The computers, phones and drives are in order. On Thursday, Jonas has just hung up his clipboard when a mail arrives in accounting that no virus protection can find fault with. Chapter @office-email is about it, and about a rule that costs nothing.

## Sources {-}

1. Microsoft: Administrator protection, <https://learn.microsoft.com/en-us/windows/security/application-security/application-control/administrator-protection>
2. Microsoft: Interactive logon: Machine inactivity limit, <https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-10/security/threat-protection/security-policy-settings/interactive-logon-machine-inactivity-limit>. The page names no registry value. It is in the Security Technical Implementation Guide for Windows 11, rule V-253444, <https://www.stigviewer.com/stigs/microsoft_windows_11/2026-05-19/finding/V-253444>
3. EICAR: Anti-Malware Testfile, <https://www.eicar.org/download-anti-malware-testfile/>
4. Microsoft: Attack surface reduction rules reference, <https://learn.microsoft.com/en-us/defender-endpoint/attack-surface-reduction-rules-reference>
5. Microsoft: Device Encryption in Windows, <https://support.microsoft.com/help/4502379/windows-10-device-encryption>
6. Microsoft: BitLocker overview, <https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker/>
7. Microsoft: Find your BitLocker recovery key, <https://support.microsoft.com/help/4530477/windows-10-finding-your-bitlocker-recovery-key>
8. Microsoft: Extended Security Updates (ESU) program for Windows 10, <https://learn.microsoft.com/en-us/windows/whats-new/extended-security-updates>
9. Microsoft: Windows 11 Home and Pro, lifecycle, retrieved on December 31, 2026, <https://learn.microsoft.com/en-us/lifecycle/products/windows-11-home-and-pro>
10. Microsoft: Windows 10 Extended Security Updates, offer for private users, retrieved on December 31, 2026, <https://www.microsoft.com/en-us/windows/extended-security-updates>
11. BSI: IT-Grundschutz-Kompendium, 2023 edition, module SYS.3.2.1 Allgemeine Smartphones und Tablets (smartphones and tablets in general, in German), sections 2.8, 2.9 and requirement A10, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/07_SYS_IT_Systeme/SYS_3_2_1_Allgemeine_Smartphones_und_Tablets_Edition_2023.pdf>
12. Google: Android Enterprise, Work Profile, retrieved on December 25, 2026, <https://www.android.com/intl/en_us/enterprise/work-profile/>
13. Apple: Managing Devices and Corporate Data, retrieved on December 25, 2026, <https://www.apple.com/business/docs/resources/Managing_Devices_and_Corporate_Data.pdf>
