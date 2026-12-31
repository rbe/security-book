# Accounts and People

**Learning goal:** After this chapter you know who owns your accounts at outside companies and how you get back into them, you have one list for the last day of a colleague and have tried it, and you know how a device leaves the office without its data.

**Prerequisites:** Chapters @data-protection, @workplaces and @office-email. For the exercise you need access to the administration of your own domain or mailbox.

> **Tested with:** This chapter consists of lists and agreements. The sources were read in December 2026. The text of the standard DIN 66399 was not available to us, its classes and levels come from descriptions. Not tried out: exporting a mailbox, erasing a copier, a disposal company. The chapter is not legal advice.

## The man who still got the mail

In March, the planning office wants to renew the certificate of its website. The hosting company is helpful and sends the confirmation to the address in the contract. It is the address of Sven, who set up the website in 2019 and left the office in 2021.

Sven is friendly and forwards the mail. He also mentions that he still gets a copy of everything that is sent to `info@office.example`. He had set that up for his vacation. "I thought you knew."

Jonas looks further. Sven's VPN account still works, and the code for the front door is his birthday.

Nobody broke in, and Sven has done nothing wrong. It is just that for five years nobody has asked what he still has.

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

When somebody leaves, no central sign-in knows these accounts, and nobody blocks them automatically. They are therefore in the list in section @the-last-day-one-list.

> **Tip:** Enter the expiration date of your domains in the calendar and pay several years in advance. A domain that becomes free because a payment failed can be bought by anybody, along with all the mail that is still sent to it.

## Joining, moving, leaving

On the first day, everything should work at once, on the last day nothing any more. In between is the day that nobody thinks of: somebody takes on a new task, gets new rights and keeps the old ones. After three such moves, the former intern may do everything. The Federal Office for Information Security (BSI) demands fixed procedures for the beginning and the end [1]. A table for the first two days is enough, and the last day has a list of its own in the next section:

| First day | New task |
|---|---|
| An account of their own, never a shared or inherited one | **Take away the old rights first,** then give new ones |
| Rights by task, not "like Mira's" | Go through groups and projects |
| Second factor, set up together | Change shared passwords that are no longer needed |
| Callback rule and number for reports, ten minutes of talking | Arrange anew who stands in |
| Signature for devices and keys | Change the entry in the list |

"Like Mira's" is the most expensive shortcut. In eight years, Mira has accumulated quite a few rights, and from today two people have them.

**Who tells whom?** The procedure rarely fails because of the technology. Mostly nobody told Jonas that Paul had his last day yesterday. Settle that the personnel office or the boss reports every arrival, move and departure *before* it takes place.

## The last day: one list

There is one list for everybody who leaves, and this is it. Other chapters add only what is special about their systems: the periods in the cloud in section @when-somebody-leaves, the lines for companies in section @who-else-comes-in-service-providers.

**In the weeks before**

- [ ] The date has been reported to Jonas, in writing.
- [ ] Files and open tasks have been handed over to a named person. Project files are on the shared drive, and private files are gone from the devices.
- [ ] It is settled in writing who may open the mailbox later. It may contain private things.

**On the day, in this order**

- [ ] Sign-in blocked, sessions ended: mailbox and cloud, office server, VPN, password manager. The accounts still exist.
- [ ] Administration rights taken away, membership in groups ended.
- [ ] Forwarding rules and app consents in the mailbox checked. A forgotten forwarding rule keeps sending copies to the outside for years.
- [ ] Every line of the table in section @accounts-outside-the-house checked, access taken away.
- [ ] Shared passwords changed, also for the Wi-Fi, the alarm system and the door.
- [ ] SSH keys and certificates withdrawn, if the person had any. Servers get a register for them (chapter @keys-and-certificates).
- [ ] Phone: office area removed (section @phones-used-for-work).
- [ ] Laptop, phone, security keys, door keys and cards are back, against a signature.
- [ ] An automatic reply names the successor.

**In the weeks after**

- [ ] Business mail and finished files moved to the archive (see below).
- [ ] The archive has been opened once from another account. Only then is the account deleted, on a fixed date.
- [ ] Returned devices are erased or destroyed (section @when-devices-leave).

If somebody leaves on bad terms, the block is set during the conversation and not after it. The rest of the list stays the same.

> **The proof:** On the next day, give the blocked account a new password that you know, and try to sign in with it from outside. What you expect: refused, although the password is right. As a counter-check, sign in with your own account on the same page. Then write the date and your initials under the list.

### What has to stay

Deleting is right, but not everything may go. A mailbox contains offers, orders and agreements, and business letters have to be kept for six years, counted from the end of the calendar year (section @what-you-have-to-deliver). The backup does not do this job: it forgets old versions, on purpose. So there is one more step before the account is deleted, the **archive**:

1. The person who takes over the tasks sorts out what is private and what is only noise.
2. The rest of the mailbox is exported to one file. Classic Outlook writes `.pst` files, many other mail programs write `.mbox`.
3. The file goes into the folder `Archive` on the server, which only accounting and the management can open. Its name says when it may go: `mail-paul-until-2033-12-31.pst`.
4. Somebody opens the file and finds a mail from the first and one from the last year.

Finished projects take the same way when they are closed: into a folder where nobody writes any more, with a year in its name. The archive is part of the nightly backup like every other folder, so there are several copies of it. Once a year, somebody deletes what has expired. In which form the tax office wants to see mails that matter for taxes is a question for the tax adviser.

## When devices leave

In the cellar of the planning office there is a shelf with four old computers, a box of phones and a hard disk with the label "defective?". Nobody throws them away, because nobody knows what is still on them. That is half right. The other half is that the shelf has no lock.

### How thoroughly?

What does "destroyed" mean for a printout, a hard disk, a phone? The standard DIN 66399, internationally ISO/IEC 21964, has **protection classes** for that. They sort data by how thoroughly the medium must be destroyed [2]:

| Protection class | For | Examples | Security levels |
|---|---|---|---|
| **1** | normal protection requirement, internal data | ordinary letters, advertising | 1 to 3 |
| **2** | high protection requirement, confidential data | personnel files, salaries, offers, tax documents | 3 to 5 |
| **3** | very high protection requirement, secret data | health data of patients, secret research | 4 to 7 |

In chapter @risks you rated the protection requirement with only two levels, and this standard has three classes. This is how we put them together: normal is class 1, high is class 2. Class 3 is for the part of "high" where a publication could destroy a person or the office. An office with patient files needs it, the planning office does not.

The **security level** describes the result: the higher the number, the smaller the pieces. A letter in front of it names the material, for example `P` for paper, `H` for hard disks with magnetic platters, and `E` for electronic storage such as SSDs and USB sticks. A shredder for personnel files should therefore say at least `P-3`, better `P-4`. For personal data, the choice does not start below level 3 [3].

For devices, the BSI names the least that has to be done [4]:

| What | What to do |
|---|---|
| Disk or stick that was encrypted | Destroy the key, erase the device |
| Disk that was not encrypted | Overwrite it completely with random data |
| Phone, tablet | Reset to factory settings, then run through the first setup once |
| Defective, cannot be overwritten | Destroy it mechanically, at least level `H-3` or `E-3` |
| Paper | Shredder, at least `P-3` |

It is hard to prove that an SSD has been overwritten, because the device itself decides where it writes. So encrypt such drives from the first day (section @windows-workplaces). When you retire them, it is then mostly enough to destroy the key.

### The way out of the office

1. **Collect** in a cabinet with a lock, with a list: device, serial number, who had it, date.
2. **Save** what is still needed, and sign the device out of the account: Microsoft, Google or Apple, and the device management. Otherwise the next owner cannot set it up, or the device still counts as yours.
3. **Erase** as in the table above. Then look: the device starts with the first setup, and nothing of the office can be seen.
4. **Hand over** or destroy. A disposal company gives you a *certificate of destruction* with the date, the serial numbers and the security level. Because it handles personal data on your behalf, a data processing agreement comes with it (section @what-you-have-to-deliver).
5. **Cross out** the line in the inventory, with the date. The list and the certificates are the proof.

### The copier that goes back

Many large copiers contain a hard disk or an SSD, and what was copied and scanned can stay on it for the whole life of the device. The data protection commissioner of Thuringia warns that with leased devices, it is hard to trace where they go afterwards [5]. So ask *before* you sign the lease:

- Is there storage in it, is it encrypted, and can we erase it ourselves?
- When the device goes back, does the storage stay with us, or do we get a confirmation in writing that it has been erased?
- What happens to a defective disk that a technician replaces?

If the contract is already running, ask the same questions today, and write the return date in the calendar. On the day of the return, use the erase function in the menu, take a photo of the message, and delete the address book and the credentials for the network folder too.

## At home, on the road and the USB stick you found

In technical terms, an encrypted laptop with a VPN is as secure at home as in the office. The rest depends on the room and the people in it.

**At home,** four agreements apply:

- Nobody else uses the work device, not even briefly for homework.
- Lock it when you get up (Windows key and L, on the Mac Ctrl, Cmd and Q).
- Paper comes back to the office and goes into the shredder there. The paper recycling bin outside the house is public.
- Voice assistants in the same room are off during confidential conversations.

If there is a works council, the rules for mobile work have to be discussed with it beforehand [6].

> **Outside Germany:** A works council (Betriebsrat) is an elected body that represents the employees, and German law gives it a say in many matters. Check who has to be asked in your country before you introduce rules or tools that affect how people work.

**On the road,** reading over somebody's shoulder is easier than any attack. A privacy screen costs little. Do not mention names and amounts on the phone on a train. Charge at unknown USB sockets only with your own power adapter, and use the phone's hotspot or the VPN instead of open Wi-Fi (chapter @what-others-know). When somebody reports a loss, every hour counts, and nobody is reprimanded for it.

**At the border,** some countries may search devices. The United States describes it openly: whoever refuses to unlock a device has to expect that it will be kept, and for travelers without a US passport, that may be taken into account when their entry is decided. In fiscal year 2024, less than 0.01 percent of arriving travelers were affected [7]. Only what is on the device itself is supposed to be examined. That leads to the simplest protection: **take only what you need for the trip,** best of all on an empty travel device. The BSI advises that too [1]. You check the rules of the country before you book.

**The USB stick you found** in the parking lot is an old trick. Some sticks pretend to be a keyboard and type commands within seconds. Then a virus scanner sees no file that it could check. So there are no exceptions: do not plug it in, hand it to Jonas [1]. Jonas does not plug it in either. It is destroyed.

A *customer's* stick is the more difficult case, because it comes with a friendly face. Offer a better way, for example a link for uploading. If there is no other way, open it on a computer without a connection to the office network, with up-to-date virus protection, and take only the one file.

## Exercise: The way back and the last day

**Part A: The accounts outside (30 minutes).** Fill in the table from section @accounts-outside-the-house for your own domain and your most important mailbox. For one of the two, really try out the way back.

**Part B: The first day and the last (30 minutes).** Take one person who left or changed tasks in the past year. Go through the list in section @the-last-day-one-list, or through the column "New task", line by line. Beside each line, write down *how* you checked it.

**Part C: One account (15 minutes).** Create a test account in a system that you look after, sign in, and work through the first line of "On the day". Then try the proof, with the counter-check. At the end, delete the test account.

**Part D: The shelf (20 minutes).** Collect the old devices in your office or household. For each one, write down whether it was encrypted, what has to happen to it, and by when.

<details>
<summary>Hints</summary>

**Part A:** A frequent find: the account for the domain belongs to a person whom you can no longer reach. Then the transfer of the contract begins today, because it can take weeks.

**Part B:** What is most often left over are shared passwords that nobody has changed, and groups from the old task. A line that you can only answer with "should have been done" counts as open.

**Part C:** If a window that was already signed in still works after the block, you have only blocked the sign-in and not ended the sessions. Look for the second button.

**Part D:** Do not forget the devices that nobody calls a computer: the old router with the Wi-Fi password, the memory card in the camera, the copier.

</details>

### How to check your solution

- You know who owns your domain and how to get at its account without a password.
- For one person who left, every line of the list has a date and a way in which it was checked.
- The blocked test account was refused, and your own account was let in on the same page.
- For every old device, there is a decision and a date.

## Summary

- The accounts for the domain, mail and connection belong to the office, have a second factor and a way back that has been checked.
- When tasks change, old rights are taken away first.
- There is one list for the last day. First block, then hand over and archive, delete last.
- Business mail goes into an archive before the account is deleted. A backup is no archive.
- Devices leave the office erased or destroyed, with a line in a list and a proof. The copier has a disk too.
- Nobody plugs in strange USB sticks.

### Review questions

1. Why is the account at the registrar of the domain more valuable than the password of a single computer?
2. Paul left on January 31, 2027. Until when must an offer that he sent by mail in January be kept?
3. Why is the account blocked first and deleted only weeks later?
4. An old laptop was encrypted with BitLocker from the first day. What do you do before you give it away?
5. The leasing company picks up the copier tomorrow. What do you do today?

<details>
<summary>Answers</summary>

1. Whoever redirects the domain gets the mail and can use it to reset passwords at other services. From a single computer, you do not get that far.
2. Until the end of 2033. The six years begin at the end of the calendar year 2027.
3. Blocking takes effect at once and can be undone. With the account, everything disappears after a while that belonged only to it, also what the office has to keep.
4. Save what is needed, sign the device out of the account, erase it, and delete the recovery key. Without the key, the remains on the disk are unreadable.
5. Erase the storage with the function in the menu, record the message, delete the address book and credentials, and have it confirmed in writing what happens to the disk.

</details>

### New terms

protection class, security level. Short explanations are in the glossary (chapter @glossary).

### What comes next

Accounts and devices now have an owner, from the first day to the last. What remains is the question of who gets at the devices without signing in: the man with the ladder, the cleaner, and the company that connects remotely every Tuesday. Chapter @visitors-and-providers is about them.

## Sources {-}

1. BSI: IT-Grundschutz-Kompendium, 2023 edition, modules ORP.2 Personal (personnel, A1 and A2), CON.7 Informationssicherheit auf Auslandsreisen (information security on trips abroad, A3 and A13) and SYS.4.5 Wechseldatenträger (removable media, A1), in German, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
2. Deutsches Ärzteblatt: Datenträgervernichtung nach DIN 66399 (destroying media, in German), <https://www.aerzteblatt.de/archiv/149244>
3. TU Braunschweig: Datenträgervernichtung nach DIN 66399, December 2018 (in German), <https://www.tu-braunschweig.de/fileadmin/Redaktionsgruppen/Stabsstellen/Datenschutz/Infotexte_und_Rundschreiben/datentraegervernichtung_nach_din_66399_121218.pdf>
4. BSI: IT-Grundschutz-Kompendium, 2023 edition, module CON.6 Löschen und Vernichten (erasing and destroying, in German), requirements A11 to A13, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
5. Data protection commissioner of Thuringia (TLfDI): press release on multifunction devices (in German), May 2013, <https://tlfdi.de/fileadmin/tlfdi/presse/130514_mulitfunktionsgeraet.pdf>
6. Section 87 of the Works Constitution Act (BetrVG), in German, <https://www.gesetze-im-internet.de/betrvg/__87.html>
7. U.S. Customs and Border Protection: Border Search of Electronic Devices, retrieved on December 28, 2026, <https://cbp.gov/travel/cbp-search-authority/border-search-electronic-devices>

Sven, Paul and the office are invented.
