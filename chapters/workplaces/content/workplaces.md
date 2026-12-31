# Workplaces, Email and Accounts

**Learning goal:** After this chapter you can check and secure the computers and phones of a small office, divide up write permissions on shared drives, prepare your office for fraudulent emails, and say who owns the accounts at outside companies.

**Prerequisites:** Chapters @cryptography, @common-attacks and @host-firewalls. For the exercise you need a Windows computer or a Mac with administrator rights and an empty USB stick.

> **Tested with:** The commands in section @windows-workplaces for accounts, virus protection and measuring ran on Windows 11 Enterprise (build 26200), those for BitLocker on a virtual disk there instead of the USB stick, `winget upgrade` on Windows Server 2025. The commands for the Mac ran on macOS 26, except for `fdesetup changerecovery`. Not tried out: device management for phones, device encryption in Windows Home, administrator protection, and the Office rule with a real macro. These parts follow the makers' documentation. The DNS records in section @email-technology-and-one-rule-for-people are examples and were not tried out with a mail server. The same goes for the queries of DS and TLSA.

> **Tip:** This chapter is long because an office has many doors. First read the sections where you do not know the answer for your office.

## A tour with a clipboard

Friday, 2 p.m., half the office has already left for the weekend. Jonas goes from desk to desk and fills in a list. Twelve computers, four questions each. One hour, he estimates.

At 4 p.m. he knows: on nine computers, people work as administrator. On two, the virus protection checks everything except drive `C:`, because the drawing program was "so slow otherwise". One hard disk is encrypted, and the key to it is in the private account of the former intern. On the accounting desk, a private phone lights up and shows the first two lines of an invoice.

The taskbar had reported the same thing on all twelve computers: everything is fine.

## Windows workplaces

The planning office works on twelve Windows computers, and that is also where the mail arrives. Four things count on each of them: Who has administrator rights? Is the virus protection working? Is the disk encrypted? And is the local administrator password valid only here?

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

| What to check | What is good |
|---|---|
| Members of the administrators | Only management accounts. Nobody who works there every day |
| `RealTimeProtectionEnabled`, `IsTamperProtected` | both `True` |
| `AntivirusSignatureAge` | 0 or 1, these are days |
| `ProtectionStatus` for `C:` | `On`. The word `FullyEncrypted` alone is not enough |
| Firewall (chapter @host-firewalls) | all three profiles `True` |
| Minimum length of the password | 12 or more. The factory setting is 0 |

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

### Checking the virus protection instead of believing it

With Defender, Windows comes with usable virus protection. Whether it really steps in, a harmless test file shows you, the EICAR file. The makers have agreed on its content, and almost all programs react to it [2]. Here it is in two parts, otherwise this book might be reported:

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

A macro only becomes dangerous when it *starts* something. Exactly that is forbidden by a rule in Defender from the group *Attack Surface Reduction* (ASR), regardless of the edition of Windows and Office [3]. First set it to observing:

```console {on="Windows 11"}
PS> $rule = 'd4f940ab-401b-4efc-aadc-ad5f3c50688a'
PS> Add-MpPreference -AttackSurfaceReductionRules_Ids $rule `
      -AttackSurfaceReductionRules_Actions AuditMode
PS> Get-MpPreference | Format-List AttackSurfaceReductionRules_*
```

While observing, Defender only writes to the log what it *would* have prevented. If after two weeks you find no program there that you need, replace `AuditMode` with `Enabled`. The rule works only if Office is in the usual program folder and Defender is the active virus protection.

### BitLocker and the key that is somewhere else

You can switch on BitLocker from the *Pro* edition upwards. *Home* has the simpler device encryption. It starts by itself when somebody signs in with a Microsoft account, and puts the key into *this* account [4]. Check both:

- Whoever uses only a local account can have an encrypted disk without protection: the key then lies openly beside it [5]. This is how you recognize it: `VolumeStatus` reports `FullyEncrypted`, but `ProtectionStatus` reports `Off`.
- If the former intern set up the computer, the key may be in *their* private account. Microsoft cannot restore a lost key [6].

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

### And the Macs?

On macOS you ask the same questions, only with different commands:

```console {on="macOS 26"}
$ fdesetup status
$ dseditgroup -o checkmember -m mira admin
$ sysadminctl -screenLock status
$ softwareupdate --schedule
```

| Command | What is good |
|---|---|
| `fdesetup status` | `FileVault is On.` |
| `dseditgroup` | `no mira is NOT a member of admin` |
| `sysadminctl` | a lock after a few seconds, not `off` |
| `softwareupdate` | `Automatic checking for updates is turned on` |

The last message only says that the Mac *looks* for updates. On our test computer, it said so although none of them was installed automatically. So also look in the system settings under *General, Software Update*.

You take the rights away in the system settings under *Users & Groups* or with `sudo dseditgroup -o edit -d mira -t user admin`. Here too: first create the second account and try it out. FileVault shows the recovery key only when you switch it on. If you do not have it, `sudo fdesetup changerecovery -personal` creates a new one.

### Measuring after

Repeat the commands from the beginning and put the second list beside the first. Enter five values per computer: administrators, virus protection, exclusions, `ProtectionStatus`, where the key is kept. With twelve computers, that is half a page, and at least one field will surprise you.

## Phones used for work

Mira answers mail on the streetcar. On the building site, the site manager photographs the crack in the wall and sends the picture to a chat group. Both use their own phone, and nobody has ever asked them to do it differently. So customer data is on devices that do not belong to the office, that nobody knows about, and that get left behind on trains.

Chapter @your-phone shows how to lock a phone, keep it up to date and erase it when it is lost. This section is about the question that only comes up in an office: who owns what is on it?

### Three ways

| Way | For it | Against it |
|---|---|---|
| **Phone from the office** | You decide about updates and apps, and it comes back when somebody leaves | Costs money, and many people do not like to carry two devices |
| **Private phone with a separate area** | Office and private things are in two compartments, the office can delete only its own | Needs device management |
| **No office on the phone** | Nothing that can get lost | Lasts in everyday life only for people who really need nothing on the road |

The fourth way is the most common one: everybody sets up their office account somewhere, and there is no rule. Manuals call the use of private devices for work **BYOD** (bring your own device). The Federal Office for Information Security (BSI) lists the consequences: whoever erases the device in an emergency may hit the private data too. The IT people cannot check every device. And when it is repaired, a stranger sees the company's data [7].

### Two compartments in one device

For the middle way, both worlds come with something. Android calls it a **work profile**, Apple calls it *User Enrollment*. Office apps and their data are in a separate area of their own. **Mobile device management** (MDM) switches it on and can remove it again. Many office packages from the cloud contain a simple version. Have a look before you buy anything.

Your colleagues' first question is: *Can the boss see my photos then?* You can reassure them:

| | The office can | The office cannot |
|---|---|---|
| Android with a work profile [8] | manage apps in the work profile, delete the work profile remotely | see which private apps you use, delete the private area |
| iPhone with User Enrollment [9] | set up office apps and accounts, require a passcode, delete office data | see private data or apps, ask for the location, erase the whole device |

Put this table up before you switch the management on. Otherwise a rumor starts, and it will be faster than any explanation.

### The phone rule

As with the callback rule, half a page is enough. The BSI demands a binding policy for mobile devices that also covers how they are kept and how a loss is reported [7]:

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

The second line needs a substitute, otherwise it will last until Tuesday. Set up a place where building site photos get to *more easily* than into the chat, for example an app for the project folder. Private messengers often read the whole address book [7], and that is where your customers are.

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

## Email: technology and one rule for people

The story in chapter @risks began with a mail attachment, and the two risks at the top of the sample list also came by mail. No firewall stops them, because email is *supposed* to come in. You should tell three tricks apart:

| Trick | What the sender wants | What helps best |
|---|---|---|
| Infected attachment | To start a program on your computer | Filters, blocked macros, users without administrator rights |
| Phishing (section @attacks-on-people) | To get credentials on a fake site | Security key or passkey (section @yubikey-keys-you-can-touch), password manager |
| **CEO fraud** | A bank transfer or changed account details | A call back at a known number |

The last line is the most uncomfortable. Such a mail contains neither malware nor a link. There is nothing to filter, only a person who asks for something in a friendly and urgent way.

### Making attachments harmless

If a hosting company runs your mailbox, these are questions for them. If you run the mail server yourself, they are settings:

- **Reject dangerous kinds of files.** Almost nobody sends programs and scripts (`.exe`, `.js`, `.vbs`, `.lnk`), disk images (`.iso`) and Office files with macros (`.docm`, `.xlsm`) for a good reason. If there is one after all, you use another way, for example a file storage.
- **Hold encrypted archives.** The filter cannot look inside. That is exactly why they are popular. A person releases them after asking back.
- **Block macros from the internet.** Office on Windows does that by itself with files that Windows marks as coming "from the internet" [10]. With the Group Policy *Block macros from running in Office files from the Internet*, you turn that into a fixed requirement, otherwise somebody will undo the block with two clicks. Only the Enterprise editions of Microsoft 365 have to follow such policies. If you have a Business edition, use the rule from section @windows-workplaces. Do not rely on this alone: the mark is lost, for example, on disks that are not formatted with NTFS.

If something gets through all the same, the rest of this chapter decides how large the damage is: few rights, an independent backup.

### Checking the sender: SPF, DKIM and DMARC

A sender address in an email is as reliable as the sender on an envelope: anybody can write what they like. Three records in the DNS of your domain make forgeries recognizable. Each of them has a gap by itself, together they work:

| Method | What it says |
|---|---|
| **SPF** (Sender Policy Framework) | These servers may send mail for my domain |
| **DKIM** (DomainKeys Identified Mail) | This mail carries a digital signature of my domain and is unchanged |
| **DMARC** (Domain-based Message Authentication, Reporting and Conformance) | At least one of the two has to match the visible sender address. Otherwise do this, and send me reports |

For the planning office, the records look like this. Your hosting company gives you the values for SPF and DKIM:

```text {on="DNS"}
office.example.                     TXT "v=spf1 include:_spf.hoster.example -all"
s2026._domainkey.office.example.    TXT "v=DKIM1; k=rsa; p=MIIBIjANBgkq..."
_dmarc.office.example.              TXT "v=DMARC1; p=none; rua=mailto:dmarc@office.example"
```

The `p=` is the request to the recipients: `none` means only report, `quarantine` means put it in the spam folder, `reject` means refuse it. Begin with `none`. Read the reports for a few weeks. Mostly a sender turns up that everybody had forgotten, for example the program for invoices or the newsletter. Add it and then go by way of `quarantine` to `reject`. In its technical guideline, the BSI accepts only the two stricter levels and names `reject` as the goal [11].

Do not forget domains from which you send *no* mail. They can be misused as senders too. There you enter `v=spf1 -all`, `v=DMARC1; p=reject` with an address for reports, and an empty mail server (`MX 0 .`), which is also what the BSI demands [11].

Anybody can query what is recorded for a domain, and so can you for your business partners:

```console {on="Linux, macOS"}
$ dig +short TXT office.example
$ dig +short TXT _dmarc.office.example
```

On Windows, this command does it:

```console {on="Windows 11"}
PS> Resolve-DnsName -Type TXT _dmarc.office.example
```

DMARC was revised in May 2026 [12]. Older instructions recommend increasing the strictness step by step with `pct=`. That setting is out of date.

> **What this does not prevent.** The records protect *your* name. They do not help against a domain with a similar spelling, against a false display name in front of a strange address, or against a mail from a supplier's *genuine* mailbox that has been taken over. That is why you also need the callback rule further down.

### Protecting the path: DNSSEC, DANE and MTA-STS

SPF, DKIM and DMARC say *who* a mail comes from. Whether somebody reads along on the way is a different question. Mail servers encrypt between themselves if both offer it. But whoever sits in between can strike out the offer, and then the mail travels on in the open without anybody noticing. Three methods close the gap:

| Method | What it does | What it needs |
|---|---|---|
| **DNSSEC** | signs the records of your domain, so that a name server that checks them rejects forgeries | The hosting company and the registrar of the domain have to support it |
| **DANE** (DNS-based Authentication of Named Entities) | names in the DNS the fingerprint of the certificate that the mail server has to show. Then the connection is always encrypted | DNSSEC, because a fingerprint that can be forged would be worthless |
| **MTA-STS** (Mail Transfer Agent Strict Transport Security) | puts the same demand on a website | A website with a valid certificate, no DNSSEC |

The BSI demands DANE from mail providers in both directions, and reports about failed encryption (TLS reporting, TLSRPT). It only recommends MTA-STS [15].

**Which part of this is your job.** If your mail is with a hosting company, the record for DANE belongs to the name of *its* mail server. All you can do is choose the company by that. Your own domain, however, you sign yourself, mostly with a switch in the administration called *DNSSEC*. The hosting company signs the records, and the fingerprint of its key, the **DS record** (delegation signer), is deposited with the registry, which for .de is DENIC. If the domain and the name server are with two companies, you carry it over by hand.

> **Careful:** Before you move to another hosting company with a signed domain, switch DNSSEC off at the old one and wait until the DS record has disappeared and its validity has expired, two days to be on the safe side. If it still points to the old key, the domain is gone for everybody whose name server checks it. The website and mail then fail at the same time.

You can check everything from outside. You put the name of the mail server from the first answer into the last line:

```console {on="Linux, macOS"}
$ dig +short MX office.example
10 mail.hoster.example.
$ dig +short DS office.example
$ dig +short TLSA _25._tcp.mail.hoster.example
```

If nothing comes back for the second question, the domain is not signed. If nothing comes back for the third, there is no DANE. A good answer begins with `3 1 1`: exactly this key counts, compared by SHA-256 [17]. As a counter-check, you ask the same for a provider for whom the BSI's E-Mail-Checker, a website for testing mail providers, reports everything as fulfilled [16].

If you run the mail server yourself, the new fingerprint goes into the DNS *before* the new key, and the old one stays beside it for the time being [17]. The other way round, exactly those senders who do it especially well will reject your mail.

> **What this does not prevent.** What is protected is the line. Both providers can still read along if they want to. Only end-to-end encryption helps against that (chapter @cryptography).

### The callback rule

This measure costs nothing, fits on half a page and needs only one signature:

```text
Callback rule of the planning office

Applies to: Bank transfers of 1,000 euros or more, every new or changed
            bank account, handing out passwords and personnel data.
Rule:       Before we do it, we call back. The number comes from
            our own address book, NEVER from the message itself.
Exceptions: None. Not even if it is urgent, secret or
            comes from the boss.
Promise:    Nobody gets into trouble for calling back.

Signature of the boss
```

The promise is the most important sentence. Fraudsters play on the fear of disturbing the boss. If the boss herself has signed that she *wants* to be disturbed, that lever is gone. The police also advise checking unusual payments by calling back [13]. Always make the call yourself. An incoming call proves nothing, because phone numbers can be forged, and so can voices.

What people used to learn as telltale signs no longer holds. Bad spelling and strange forms of address have been disappearing since fraudsters began to have their texts written by an AI. From recordings of a voice, a fake can be made that, according to the BSI, sounds like the real person to people and to automatic recognition, and faces in videos can be swapped too [14]. A boss with talks on the internet delivers the material free of charge. So do not teach anybody to *hear* fakes. The rule does not ask whether the call sounds genuine. It demands hanging up and dialing the known number, even after a video conference.

You practice the rule once every six months. Ask the boss to write a suitable mail, and see whether the phone rings. Announce *that* there are such tests, but not when. Evaluate whether the rule works, and not who was taken in. If there is a works council or a data protection officer, talk to them beforehand.

### Practicing instead of lecturing

Once a year, everybody has to look at slides for an hour and sign. Afterwards the signature is there. For something to change in everyday work, training needs something to do:

| When | Who | What | How long |
|---|---|---|---|
| On the first working day | New people | *Set up* the password manager and second factor *together*, read the callback rule, save the emergency number in the phone | 45 minutes |
| Every three months | Everybody | A real case from the office or the news: How would we have noticed it? What would we have done? | 15 minutes in the team meeting |
| Every six months | Everybody who makes transfers | Test of the callback rule | On the side |
| Every year | Management | List of risks, an incident played through at the table (chapter @emergency) | Half a day |

Three sentences should stick in the end: *I call back. I report at once. I do not get into trouble for it.* Nobody remembers more anyway.

Keep a list with date, topic and names. Whoever is covered by the BSI Act (BSIG) needs it as evidence (section @nis-2-ten-points-and-a-signature). Measure success by the number of reports and not by how few people click in a test. If it rises after a training session, the training has worked.

### When somebody has clicked after all

It will happen. What matters is whether you find out after five minutes or after six days. Give everybody a phone number for this case, and say thank you for every call. After that: disconnect the computer from the network, but do *not* switch it off, change the password from a clean device, end the running sessions. Chapter @emergency tells you how it goes on.

## Accounts outside the house

Some of the most important keys are with companies whose names hardly anybody in the office knows. Whoever takes over the account at the registrar of your domain changes a single DNS record and gets your mail from then on. With that, they can have a new password sent to them at almost every other service. Your firewall sees none of this.

Make a list. In the planning office it has six lines:

| Service | Whoever has it can | Contract partner | Who may manage it | Second factor | Way back |
|---|---|---|---|---|---|
| Domain and DNS | redirect mail and website | the office | the boss, Jonas | Security key | Customer number and PIN in the envelope |
| Mailboxes | read everything, reset passwords everywhere | the office | Jonas | Security key | Second key in the safe |
| Internet connection, phone | redirect phone numbers | the office | the boss | Customer password | Contract in the folder |
| Website at the hosting company | attack visitors | the office, formerly the agency | Jonas, the agency | App | Recovery codes in the envelope |
| Bank | move money | the office | the boss, accounting | The bank's device | Branch office |
| Password manager | everything above | the office | everybody, each with their own account | Security key | Emergency sheet in the envelope |

Go through every line with five questions:

1. **Who owns the contract?** Strikingly often it is an agency, or somebody who "just quickly set that up back then". If you part on bad terms, your domain belongs to them. Have the contract transferred.
2. **Which email address do the messages go to?** If the account for the domain depends on an address *under* this domain, you lock yourself out twice when it matters. Use an address with another provider.
3. **How do you get in without a password?** The way for "forgot password" is also a way for attackers. A text message to a number that can be redirected at the provider is weaker than a security key. Also ask what the hotline demands on the phone.
4. **Is there a second person?** If Jonas is in the hospital, somebody else has to be able to act, with an account of *their own*.
5. **Can the domain be locked?** Many registrars offer a lock against transfers and changes (transfer lock). Switch it on.

**When somebody leaves,** you work through the same list. No central sign-in knows accounts outside the house, and nobody blocks them automatically. Take away the access, end running sessions, change shared passwords, and check whether forwarding rules have been set up in the mailbox. A forgotten forwarding rule keeps sending copies to the outside for years. With mailboxes in the cloud, the order matters (section @when-somebody-leaves).

> **Tip:** Enter the expiration date of your domains in the calendar and pay several years in advance. A domain that becomes free because a payment failed can be bought by anybody, along with all the mail that is still sent to it.

## Joining, moving, leaving

On the first day, everything should work at once, on the last day nothing any more. In between is the day that nobody thinks of: somebody takes on a new task, gets new rights and keeps the old ones. After three such moves, the former intern may do everything. The BSI demands fixed procedures for the beginning and the end [18]. A list with three columns is enough:

| First day | New task | Last day |
|---|---|---|
| An account of their own, never a shared or inherited one | **Take away the old rights first,** then give new ones | Block the sign-in, end the sessions |
| Rights by task, not "like Mira's" | Go through groups and projects | Devices, keys, cards, security keys come back |
| Second factor, set up together | Change shared passwords that are no longer needed | Change shared passwords, Wi-Fi and door code too |
| Callback rule and number for reports, ten minutes of talking | Arrange anew who stands in | Accounts outside the house, forwarding rules |
| Signature for devices and keys | Change the entry in the list | Handover: who gets files and tasks? |

"Like Mira's" is the most expensive shortcut. In eight years, Mira has accumulated quite a few rights, and from today two people have them.

**Who tells whom?** The procedure rarely fails because of the technology. Mostly nobody told Jonas that Paul had his last day yesterday. Settle that the personnel office or the boss reports every arrival, move and departure *before* it takes place. If somebody leaves on bad terms, the block is set during the conversation and not after it.

The order for cloud accounts is in section @when-somebody-leaves, and you find SSH keys and certificates in the register from chapter @keys-and-certificates.

## At home, on the road and the USB stick you found

In technical terms, an encrypted laptop with a VPN is as secure at home as in the office. The rest depends on the room and the people in it.

**At home,** four agreements apply:

- Nobody else uses the work device, not even briefly for homework.
- Lock it when you get up (Windows key and L, on the Mac Ctrl, Cmd and Q).
- Paper comes back to the office and goes into the shredder there. The paper recycling bin outside the house is public.
- Voice assistants in the same room are off during confidential conversations.

If there is a works council, the rules for mobile work have to be discussed with it beforehand [20].

> **Outside Germany:** A works council (Betriebsrat) is an elected body that represents the employees, and German law gives it a say in many matters. Check who has to be asked in your country before you introduce rules or tools that affect how people work.

**On the road,** reading over somebody's shoulder is easier than any attack. A privacy screen costs little. Do not mention names and amounts on the phone on a train. Charge at unknown USB sockets only with your own power adapter, and use the phone's hotspot or the VPN instead of open Wi-Fi (chapter @what-others-know). When somebody reports a loss, every hour counts, and nobody is reprimanded for it.

**At the border,** some countries may search devices. The United States describes it openly: whoever refuses to unlock a device has to expect that it will be kept, and for travelers without a US passport, that may be taken into account when their entry is decided. In fiscal year 2024, less than 0.01 percent of arriving travelers were affected [19]. Only what is on the device itself is supposed to be examined. That leads to the simplest protection: **take only what you need for the trip,** best of all on an empty travel device. The BSI advises that too [18]. You check the rules of the country before you book.

**The USB stick you found** in the parking lot is an old trick. Some sticks pretend to be a keyboard and type commands within seconds. Then a virus scanner sees no file that it could check. So there are no exceptions: do not plug it in, hand it to Jonas [18]. Jonas does not plug it in either. It is destroyed.

A *customer's* stick is the more difficult case, because it comes with a friendly face. Offer a better way, for example a link for uploading. If there is no other way, open it on a computer without a connection to the office network, with up-to-date virus protection, and take only the one file.

## Exercise: The tour

**Part A: One workplace (30 minutes).** Measure one computer with the commands from section @windows-workplaces. Create the test file and read the list of exclusions. Then find this computer's recovery key *without* using the computer. At the end, delete the folder `C:\check`.

**Part B: The stick (20 minutes).** Encrypt an empty USB stick, lock it, and open it only with the recovery key.

**Part C: Somebody else's project (20 minutes).** Fill in the table from section @shared-drives-one-project-not-all for a folder that you should really only be able to read. Use a test file that nobody will miss.

**Part D: Your own mail (30 minutes).** Query SPF, DMARC, DS and TLSA for your domain and for two business partners. Then write the callback rule for your office or club and have it signed.

**Part E: The accounts outside (30 minutes).** Fill in the table from section @accounts-outside-the-house for your own domain and your most important mailbox. For one of the two, really try out the way back.

**Part F: The phones (20 minutes).** Ask in your office or club which phones have mail or files on them. Look in the account management of your mailbox to see which devices are signed in there, and compare. Decide on one of the three ways.

**Part G: The first day and the last (30 minutes).** Take one person who changed tasks or left in the past year. Check every line of the matching column in section @joining-moving-leaving. Beside it, write down *how* you checked it.

<details>
<summary>Hints</summary>

**Part A:** If the test file can still be read, look at the exclusions first and then at `AMRunningMode`. If it does not say `Normal`, another virus protection is in charge, and you check its message. If you cannot find the key, `manage-bde` shows it as long as the computer is still running. Today is the right day to write it down.

**Part C:** If you can change the file although you do not belong to the project, the permissions have been given to "Everyone" or to the whole company. If you cannot even change it in *your* project, the counter-check is missing, and you have proved nothing.

**Part D:** If `dig` does not answer at all for `_dmarc`, there is no record, and anybody can misuse the name. If it says `p=none`, so far it is only being observed. That is a good start, but not protection yet. A `~all` in the SPF record rates other servers as suspicious, a `-all` as not permitted. With DS and TLSA, silence is the normal case. Note it down as a question for the hosting company.

**Part E:** A frequent find: the account for the domain belongs to a person whom you can no longer reach. Then the transfer of the contract begins today, because it can take weeks.

**Part F:** The list of devices that are signed in is almost always longer than your colleagues' answers. It includes old phones in drawers and tablets that have been sold. Sign out whatever nobody knows any more.

**Part G:** What is most often left over are shared passwords that nobody has changed, and groups from the old task. A line that you can only answer with "should have been done" counts as open.

</details>

### How to check your solution

- The virus protection reported the test file, and the recovery key is in a second place.
- Nobody works as administrator in everyday life, and you have seen on one computer that Windows asks for the other account.
- In somebody else's project you can read, but not change, rename or delete anything.
- You know the DMARC level of your domain, and the callback rule hangs, signed, where transfers are made.
- You know who owns your domain and how to get at its account without a password.
- For every phone with office data, you know the person.

## Summary

- At workplaces, four things count: no administrator rights in everyday life, virus protection that has been *checked*, an encrypted disk with the key in another place, no local password twice.
- On phones, office and private things belong in separate areas. After a loss, first end the sessions, then erase the device.
- On shared drives, only the project group writes, and in finished projects nobody.
- SPF, DKIM and DMARC protect your own name, DNSSEC and DANE protect the path of the mail, the callback rule protects the money.
- Practice is short and frequent, with real cases. More reports are a good sign.
- The accounts for the domain, mail and connection belong to the office, have a second factor and a way back that has been checked.
- When tasks change, old rights are taken away first. Nobody plugs in strange USB sticks.

### Review questions

1. A computer reports real-time protection as switched on. What is still missing as proof?
2. Why does the boss not get write permissions everywhere either?
3. A supplier announces a new bank account by mail. The sender and DMARC are right. What do you do?
4. Why is the account at the registrar of the domain more valuable than the password of a single computer?
5. Mira's phone is on the train and switched off. Why do you first end the sessions of her account and not first erase the device?

<details>
<summary>Answers</summary>

1. A test file that it really reports. Exclusions for whole drives change nothing in the status display.
2. Otherwise malware in her account could change everything. Rights follow the task, not the rank.
3. Call back, at the number from your own address book. DMARC only proves that the mail comes from the supplier's mailbox. It does not prove that the supplier is still the one sitting there.
4. Whoever redirects the domain gets the mail and can use it to reset passwords at other services. From a single computer, you do not get that far.
5. The command to erase does not reach a phone that is switched off. Ending the sessions takes effect at the provider, so at once.

</details>

### New terms

CEO fraud, SPF, DKIM, DMARC, BYOD, work profile, mobile device management, DANE, MTA-STS, DS record. Short explanations are in the glossary (chapter @glossary).

### What comes next

The computers, drives and accounts are in order. What remains is the question of who gets at the devices without signing in: the man with the ladder, the cleaner, and the company that connects remotely every Tuesday. Chapter @visitors-and-providers is about them.

## Sources {-}

1. Microsoft: Administrator protection, <https://learn.microsoft.com/en-us/windows/security/application-security/application-control/administrator-protection>
2. EICAR: Anti-Malware Testfile, <https://www.eicar.org/download-anti-malware-testfile/>
3. Microsoft: Attack surface reduction rules reference, <https://learn.microsoft.com/en-us/defender-endpoint/attack-surface-reduction-rules-reference>
4. Microsoft: Device Encryption in Windows, <https://support.microsoft.com/help/4502379/windows-10-device-encryption>
5. Microsoft: BitLocker overview, <https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker/>
6. Microsoft: Find your BitLocker recovery key, <https://support.microsoft.com/help/4530477/windows-10-finding-your-bitlocker-recovery-key>
7. BSI: IT-Grundschutz-Kompendium, 2023 edition, module SYS.3.2.1 Allgemeine Smartphones und Tablets (smartphones and tablets in general, in German), sections 2.8, 2.9 and requirement A10, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/07_SYS_IT_Systeme/SYS_3_2_1_Allgemeine_Smartphones_und_Tablets_Edition_2023.pdf>
8. Google: Android Enterprise, Work Profile, retrieved on December 25, 2026, <https://www.android.com/intl/en_us/enterprise/work-profile/>
9. Apple: Managing Devices and Corporate Data, retrieved on December 25, 2026, <https://www.apple.com/business/docs/resources/Managing_Devices_and_Corporate_Data.pdf>
10. Microsoft: Macros from the internet are blocked by default in Office, <https://learn.microsoft.com/en-us/microsoft-365-apps/security/internet-macros-blocked>
11. BSI: Technical Guideline TR-03182, Email Authentication, version 1.0, January 24, 2024, sections 4.1.1 to 4.1.11, <https://www.bsi.bund.de/dok/TR-03182>
12. IETF: RFC 9989, Domain-Based Message Authentication, Reporting, and Conformance (DMARC), May 2026, <https://datatracker.ietf.org/doc/rfc9989/>
13. Berlin police: Geschäftsführer-Schwindel (CEO fraud, in German), <https://www.berlin.de/polizei/aufgaben/praevention/betrug/artikel.693958.php>
14. BSI: Deepfakes, Gefahren und Gegenmaßnahmen (dangers and countermeasures, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Informationen-und-Empfehlungen/Kuenstliche-Intelligenz/Deepfakes/deepfakes.html>
15. BSI: TR-03108 Secure Email Transport, version 2.0, June 1, 2023, sections 4.1.5 to 4.1.10, <https://www.bsi.bund.de/dok/TR-03108-en>
16. BSI: E-Mail-Checker (in German), retrieved on December 28, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Onlinekommunikation/E-Mail-Sicherheit/E-Mail-Checker/E-Mail-Checker_node.html>
17. CaptainDNS: DANE/TLSA, die Komplettanleitung (the complete guide, in German), retrieved on December 28, 2026, <https://www.captaindns.com/de/blog/dane-tlsa-complete-guide>
18. BSI: IT-Grundschutz-Kompendium, 2023 edition, modules ORP.2 Personal (personnel, A1 and A2), CON.7 Informationssicherheit auf Auslandsreisen (information security on trips abroad, A3 and A13) and SYS.4.5 Wechseldatenträger (removable media, A1), in German, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
19. U.S. Customs and Border Protection: Border Search of Electronic Devices, retrieved on December 28, 2026, <https://cbp.gov/travel/cbp-search-authority/border-search-electronic-devices>
20. Section 87 of the Works Constitution Act (BetrVG), in German, <https://www.gesetze-im-internet.de/betrvg/__87.html>
