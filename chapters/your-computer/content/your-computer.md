# Your Computer

**Learning goal:** After this chapter your computer keeps itself up to date, other people's programs do not get in without you, and a thief can do little with the device. You have checked all of it.

**Prerequisites:** Chapter @one-password, because you need your password manager, and chapter @photos-gone, because there is a second copy of your data before you change the computer. Also a computer of your own with Windows or macOS, and one evening. If the device belongs to your employer, just read along. There, whoever manages it decides.

> **Tested with:** The steps follow the Federal Office for Information Security (BSI), Microsoft and Apple, retrieved on December 24, 2026. For this chapter they were not run through on a private computer. The menus change with every version, so you find words to search for here and no long paths.

## Remind me later

Mira's notebook has had a wish since March. Every evening it shows a window: "Updates are ready. Restart now?" Every evening Mira clicks "Remind me later". There is always a movie on.

On Sunday Lena comes to visit, Mira's niece, fourteen. For school, Lena needs a program that cuts people out of pictures. She finds one that costs nothing and clicks "Next" three times. After that, the browser has a new home page, an ad for food supplements is flashing at the bottom right, and the notebook sounds like a hair dryer.

"Did it not ask you anything at all?" Mira wants to know.

"Yes, it did", says Lena. "Whether I want to go on."

## Why updates come first

Programs are written by people and have mistakes in them. Some of these are gaps through which a stranger gets in. When the maker finds such a gap, it delivers a repair, the **update**. But this also tells the other side where the gap is. In the very first days, criminals try to exploit it on every device that has not been repaired yet [1]. So "Remind me later" means: the door is broken, the locksmith is standing in front of it, and the burglar has read the bill.

So set everything up to work without you:

| What | Where you find it | Good is |
|---|---|---|
| Windows | Settings, *Windows Update* | "You're up to date", last checked today or yesterday |
| macOS | System Settings, *Software Update* | Automatic updates are on |
| Browser | In the menu under *Help* or *About* | It checks when you open it, and at most wants a restart |
| Other programs | In the program under *Settings* or *Help* | Automatic, or you no longer need the program |

Nobody can take the restart off your hands. In the evening, shut the computer down properly instead of just closing the lid, and it will have a chance to do it.

There is one exception. If a *website* tells you that your computer, your browser or your video player is out of date, close it. Such windows are a popular bait [1]. Look in the settings. That is the rule from chapter @urgent-mail: go there yourself.

### When there are no more updates

At some point, every maker stops. The computer keeps running, and that is what makes it treacherous: you notice nothing. The best-known case is **Windows 10**. Microsoft ended the normal support in October 2025. Private users can sign up their device for extended security updates (ESU) and then get them until October 12, 2027 [2]. This does not happen by itself.

| Your computer | What you do |
|---|---|
| Windows 11 or a current macOS | Check the automatic updates, done |
| Windows 10, and the device can run Windows 11 | Switch. It costs nothing, but renew the backup from chapter @photos-gone first |
| Windows 10, and the device is too old for it | Turn on the extended updates in the settings under *Windows Update*, and plan a replacement by the fall of 2027 |
| Even older, or a Mac without updates | Do not use it for the internet anymore |

An old computer does not have to go in the trash. With Linux, many devices get updates for another few years. A repair café will help you switch [3].

## Who may install something here?

Lena's program could spread itself out like that because of Mira's account. When it was set up, the computer created exactly one account, and that is almost always an **administrator account**: it may do everything. If something harmful runs in it, that may do everything as well [4].

Imagine a hotel. Mira walks around all day with the manager's master key, even to breakfast. It is wiser to put the master key in the safe and to take an ordinary room card for everyday life.

![On the left the everyday account for mail, browser and documents, on the right the administrator account for programs and settings, and between them the password prompt](../images/two-accounts.svg)

*Figure: A program that wants to install itself has to get past the password prompt. That is where you are sitting.*

This is how you split the keys. Keep to the order, or you will lock yourself out:

1. In the settings, under *Accounts* or *Users*, create a **new** account, for example "Administration". Give it a password of its own and make it an administrator. Take words that you can type, because the password manager is not open yet when you sign in. Save the password in the manager and write it on your piece of paper.
2. **Sign in once with the new account.** Does it work?
3. From there, change your old account to *standard user* (on a Mac, turn off "Allow this user to administer this computer").
4. Sign in again as usual. Your files and programs are there, unchanged.

From now on, the computer asks for the password of "Administration" when something wants to install itself. If you have just installed something yourself, you enter it. If the question comes out of the blue, you cancel.

> **Remember:** If the computer asks for the big password and you are not doing anything, the answer is no.

For Lena, Mira creates a third account, also without administrator rights. One shared account for everybody saves no time. All it means is that you clean up together.

### Where do good programs come from?

From the store that is built into your system, or from the site of the maker, whose address you type in yourself. The first results of a search are often ads, and anybody can buy an ad. Lena's program came from a site with the word "free" in its name and four green buttons. Only one of them belonged to the program.

## Antivirus: usually it is already there

Windows comes with an **antivirus** program called Defender. macOS also checks programs without your doing anything. The BSI writes that the built-in tools are enough in many cases [1]. Two virus guards side by side are more likely to get in each other's way than to watch twice as well.

Check whether it is working. On Windows, search for *Windows Security*. You should see green check marks. If somebody once installed another protection program and its subscription has run out, uninstall it. The built-in protection then takes over again. Check that too.

An antivirus program mainly recognizes what is already known. It is the smoke detector and not the fire department. And if a *website* beeps loudly that your computer has 14 viruses and you must call at once, that has nothing to do with your antivirus. Close the browser. If that does not work, restart the computer.

## When the computer disappears

The password at sign-in stops curious people, but no thief. A thief takes out the hard disk, connects it to another computer and reads your tax return at leisure. What helps against this is **device encryption**: without the key, what is on the disk is alphabet soup.

- **Windows:** Search the settings for *device encryption* or *BitLocker*. On many devices it turns itself on as soon as you sign in with a Microsoft account [5]. Some do not have it.
- **macOS:** Search for *FileVault* and turn it on.

Both give you a **recovery key**, a long series of characters. The computer asks for it when something unusual has happened, for example after a repair. Find out *now* where it is, and write it on paper next to your recovery codes. If the key is gone, the data is gone. The maker cannot help you then.

> **Careful:** Without a second copy of your data, do not turn on encryption. You have had one since chapter @photos-gone. Connect the disk, renew the backup, unplug the disk, and then you can turn on encryption right away.

And set the screen to lock itself after five minutes. The disk is encrypted only for somebody who has *not* signed in.

## Exercise: The computer says no

**Part A: Look (15 minutes).** Fill in the middle column before you change anything:

| Question | Before | After |
|---|---|---|
| When was an update last installed? | | |
| Which system is running, and does it still get updates? | | |
| Is my account an administrator account? | | |
| Is the antivirus on? | | |
| Is the disk encrypted, and where is the key? | | |

**Part B: Change (60 minutes).** First renew your backup and unplug the disk. Install all updates. Then split the accounts, in exactly the order given in this chapter. At the end, turn on the encryption, if your device can do it, and write the recovery key on paper.

**Part C: The proof (10 minutes).** Sign in with your everyday account. First write down what you expect:

1. Start installing a program from the site of a well-known maker, one that is meant for all users. Cancel as soon as the computer asks for the password of the administrator account.
2. Open a document, a website and your mail.

**Part D: Tidy up (15 minutes).** Go through the list of installed programs. What you have not used for a year goes. If you do not know a name, look it up on the net before you delete anything.

<details>
<summary>Hints</summary>

**Part A:** In Mira's middle column it said: "March", "Windows 11, yes", "yes", "on", "no idea". That is a perfectly ordinary result.

**Part C, step 1:** If you only get the question "Do you want to allow …?" with *Yes* and *No*, but without a password, your account is still an administrator. If you get no question at all, the program probably installs itself for you alone. Some browsers and chat programs can do that. Take another one. It also shows the limit of this measure: in your own account a program can still make trouble, just not in the whole computer.

**Part C, step 2** is the counter-check. Everyday life should work as before. If it does not, you will be annoyed within a week and turn everything back.

**Part D:** Mira found three programs for burning CDs. The notebook has no CD drive.

</details>

### How to check your solution

- The computer reports that it is up to date, and you no longer have to do anything for it.
- When you install something from your everyday account, it asks for a password that is not your own.
- You know whether the disk is encrypted. If it is, the recovery key is on paper. If your device cannot do it, you know that you must not leave it on a train.

## Summary

- Updates install themselves, the restart is your job.
- A system without updates no longer belongs on the internet. Windows 10 gets them only if you sign up, and only until October 2027.
- For everyday life, an account without administrator rights is enough.
- The built-in antivirus is mostly sufficient, if it is turned on.
- Encryption protects the data when the device disappears. The second copy comes first.

### Review questions

1. An update announces "security improvements". Why should it not wait until the weekend?
2. You are the only one who uses the notebook. What is a second account for?
3. A website reports a virus and gives a phone number. What do you do?
4. Your notebook is stolen. It was protected with a good password, but not encrypted. What can the thief do?

<details>
<summary>Answers</summary>

1. Together with the update, the gap becomes known too. In the first days, it is tried on everybody who has waited.
2. So that a program that wants to install itself secretly must first ask for the password of the administrator account. It has nothing to do with the number of people in front of the device.
3. Close the browser and call nobody. Then look in the settings of your antivirus.
4. Connect the hard disk to another computer and read everything. The password protects only the sign-in.

</details>

### New terms

update, administrator account, antivirus, device encryption, recovery key. Short explanations are in the glossary (chapter @glossary).

### What comes next

The notebook is quiet again. Mira has cut out Lena's pictures herself, with a program that had been on the computer for years. On Monday she takes the train to a client in Kassel. The notebook comes home safe and sound.

If you look after several Windows computers in an office, section @windows-workplaces covers the same ground more thoroughly.

## Sources {-}

1. BSI: Wichtige Softwareupdates (important software updates, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Cyber-Sicherheitsempfehlungen/Updates-Browser-Open-Source-Software/Wichtige-Softwareupdates/wichtige-softwareupdates_node.html>
2. Microsoft: Windows 10 Extended Security Updates, retrieved on December 24, 2026, <https://www.microsoft.com/en-ie/windows/extended-security-updates>
3. Verbraucherzentrale (German consumer advice center): Support für Windows 10 endet (support for Windows 10 ends, in German), as of December 15, 2025 (it still names October 2026 as the end of the extended updates, Microsoft postponed the date afterwards), <https://www.verbraucherzentrale.de/wissen/digitale-welt/apps-und-software/support-fuer-windows-10-endet-das-muessen-sie-wissen-105980>
4. BSI: Benutzerkonten (user accounts, in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Cyber-Sicherheitsempfehlungen/Basisschutz-fuer-Computer-Mobilgeraete/Basisschutz-fuer-Computer/Benutzerkonten/benutzerkonten_node.html>
5. Microsoft: Device Encryption in Windows, <https://support.microsoft.com/help/4502379/windows-10-device-encryption>

Mira, Lena and the program that cuts out pictures are invented.
