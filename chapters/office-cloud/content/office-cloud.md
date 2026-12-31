# The Office in the Cloud

**Learning goal:** After this chapter you know which tasks a cloud provider takes off your hands and which it does not. You can put your office's administrator accounts and shares in order, have a copy of the data outside the service, and know the questions that are asked before signing.

**Prerequisites:** Chapters @data-protection, @accounts-and-people and @office-backup. Your own account with an online service is enough for the exercise. Whoever manages an office with Microsoft or Google can do more of it.

> **Tested with:** The information comes from the instructions by Microsoft and Google, retrieved in December 2026. Both companies like to rename their menus. So the chapter names the setting and its purpose, and you find the way there with the search on the administration page. None of it was tried out on real offices, nor were the backup program of a NAS for cloud services, signing in with an emergency account, changing providers, or moving a mailbox. Periods, prices and default settings are the makers' own statements. Check them for your plan before you rely on them. The text on contracts and data protection does not replace legal advice.

## The link from two years ago

By now, the planning office has its mailboxes, calendars and the folders for its clients in Microsoft 365. Large plans are still on the office server, everything else "is in the cloud now", and for most people, that settles the matter.

On Wednesday, a stonemason calls, polite and a little embarrassed. Two years ago, he was sent a link to look at a floor plan. Today he clicked on it again. The floor plan is still there. So are the offers from his three competitors, by the way.

Back then, Mira had shared the folder instead of the file, with a link for anyone who has it. Since then, every new offer had gone into that folder. Ever since the business with Lena's photo from her first day of school (chapter @what-others-know), she checks who has a link to her photos. She had not thought of the link in the office, and no alarm reported it either. After all, nothing was broken.

## Who does what?

Whoever rents a service in the cloud hands over work. Broken disks, updates of the mail server and the power in the data center are the provider's business from now on. The provider does it with more people than Jonas, and at night too. The rest stays in the office:

![With a server of its own, the office is responsible for everything, with a cloud service for settings, accounts and data](../images/shared-duties.svg)

*Figure: You hand over the lower four layers. The upper three always stay with you, with every provider and in every plan.*

This division is called **shared responsibility**. It is misunderstood mainly at the very top. The provider protects itself against losing *its* technology. If Mira deletes a folder, it carries that out reliably. The Federal Office for Information Security (BSI) advises backing up the data twice: once at the provider and once at the customer [1].

Something else changes. Only people who are in the office or come through the VPN can reach the office server. The sign-in page in the cloud is on the internet, for everybody, around the clock. The office's firewall has no say there. The sign-in takes its place, and that is where we begin.

There is one word you need for the instructions: the closed-off area of your office at the provider is called a **tenant**. It has accounts of its own, settings of its own, and at least one account that may do everything.

## The administrator accounts

Whoever has this account reads every mailbox, resets every password and in the end deletes the tenant. Microsoft calls the role *Global Administrator*, Google calls it *Super Admin*. In many offices, it is attached to the account that somebody also uses to read their mail, because that is how it came about during the setup.

The planning office needs three kinds of accounts:

| Account | What for | Second factor | Where it is used |
|---|---|---|---|
| **Everyday account** | Mail, calendar, files. No administration rights, not even for Jonas | as for everybody | everywhere |
| **Administrator account**, one each for Jonas and the boss | Change settings, create accounts | Security key, each has their own and a spare one | in a browser profile of its own, then sign out |
| **Emergency access account** | only when the administrator accounts no longer work | Security key in the safe | hopefully never, except for the test |

Both providers advise separating everyday work from administration, and having as few administrators as possible [2] [3]. Only one is still too few: if Jonas is in the hospital, the boss has to be able to act, with *her* account. A shared `admin` only tells the log that somebody did something. With Microsoft, the additional administrator account does not cost a license as long as it does not get a mailbox [2].

The emergency account is meant for the days on which a setting locks everybody out, or both phones are at the bottom of the same lake. Microsoft recommends two of them, with addresses that end in `onmicrosoft.com` [4]. Then they work even if something is wrong with your own domain. The keys are in two places, and every sign-in sends a message to Jonas and the boss. Every three months, somebody signs in with it and checks that it still works.

> **Careful:** Older instructions say that the emergency account should have *no* second factor, so that it always works. That no longer holds. Microsoft demands one from all accounts on the administration pages, and a password alone would also be the weakest lock on the most important room [4].

With Google, a second Super Admin takes on this task, whose backup codes are printed out and kept in the safe. If somebody else in the office has lost their second factor, an administrator can issue new codes [3] [5].

## The login of everybody else

### The second factor for everybody

An office with twelve people does not need a rule book of its own here. With the **security defaults**, Microsoft offers a single switch that is included in all plans [6]. When it is on, it has these effects:

- Everybody has to set up a second factor. Administrators are asked for it at every sign-in, the others when Microsoft considers it necessary.
- Old sign-in methods that know no second factor are blocked.
- Signing in with a device code is blocked. What that is comes in a moment.

For tenants created since October 2019, the switch has been on from the beginning. For older ones, not necessarily. And whoever wanted to set up rules of their own at some point (Conditional Access) had to switch it off for that. Check whether those rules were then really created.

Google calls the second factor *2-Step Verification*. In the administration you can allow it or enforce it. What is meant is: enforce. Allowed means that it is used by the three people who would have used it anyway.

### The app that just wants to read something

"This app would like to: Read your mail. Read your contacts. Maintain access even when you are not signed in." Below it there is a button, and Mira presses it because she wants to arrange appointments with a client.

With that, she has given **app consent** (the technology is called OAuth). The app gets a key of its own to her mailbox. For that it needs neither Mira's password nor her second factor, and changing the password does not reliably take the key away from it. With a calendar program, that is intended. Attackers build apps with friendly names and the same questions.

You decide whether employees may settle something like that on their own. According to Microsoft's instructions, everybody may at first, as long as the app demands nothing that an administrator has to permit [7]. Since 2025, Microsoft has been excluding more and more from this, but only for tenants that have left this setting to the maker. Do not rely on what happens to be the default at the moment, and set it yourself: an administrator approves new apps. That costs Jonas perhaps ten short requests a year. With Google, you find the same thing under the access of third-party apps [8]. AI assistants come the same way: they ask for the mailbox, the calendar and the files at once, and some of them also act on their own (chapter @ai-agents).

### The code that somebody else ordered

Televisions and conference devices have no keyboard. They show a **device code**, and you enter it on your phone on one of the provider's pages. After that, the device is signed in.

Fraudsters turn that around. They begin a sign-in themselves and send *you* the code, wrapped up as an invitation to a meeting or a password that is about to expire. The page where you enter it is Microsoft's genuine one. The second factor is genuinely asked for. In the end, it is the fraudster's device that is signed in. In 2026, for a single such kit, Microsoft counted more than 12,000 affected mailboxes in more than 10,000 organizations [9].

Checking that the address is right does not help here, because it is. Two things help:

- **Setting:** Block device codes. The security defaults do that, with an explicit promise for tenants created since July 2026 [6]. With an older one, you try it out. If a conference device really needs them, the exception holds only for its account.
- **Rule:** You enter a code only if the device that shows it is in front of you. If it comes by mail, chat or phone, it is not for you.

> **Remember:** A code on a device in front of you is a sign-in. A code in a message is somebody else's sign-in.

## Sharing without forgetting it

Sharing is the reason why the office is in the cloud at all. Switching it off lasts about as long as it takes for the first plan to be sent through Mira's private account. It is better to restrict the most dangerous form and give every share an end.

| Share | Who gets in | What for |
|---|---|---|
| **Anyone with the link** | Everybody who has the link, forwarded too, without signing in | What could also be on the website |
| **Specific people** | Only the addresses entered, they have to identify themselves | Clients, tradespeople, tax adviser |
| **Guest account** in the tenant | An outside person with an entry of their own in the office | A specialist planner who works with you for a year |
| **Everybody in the office** | Every account of your own | Templates, vacation schedule. Never personnel files |

For the whole organization, you set what is possible at most. In Microsoft 365, sharing with the outside is switched on at first, in four levels from "anyone with the link" to "only your own organization". A single area may be stricter than the setting above it, never looser [10]. The planning office chooses:

1. When sharing, *specific people* is always what is suggested.
2. Links for anyone expire after 30 days and allow only viewing.
3. For personnel and accounting, sharing with the outside is switched off entirely.
4. The access of guests ends if nobody extends it.

Google advises small companies to do something similar: at first, new files can be opened only by the person who creates them, a warning appears when they are shared with the outside, and outsiders see no more of the calendar than "busy" [11].

What remains is what is already there. You should look at what was shared before the new setting, because the rule asks only the next time. For an area in SharePoint and for every OneDrive, there is a report about shares in the form of a table [12]. In the column *Link Type* you look for `Anonymous`, in the column *User or Group Type* for `Guest`. There are only two questions for each line: What for? Until when? Where nobody answers, the share is closed. If somebody gets in touch afterwards, it was important, and the share gets a date.

> **Tip:** Share the file. If it has to be a folder, create a separate one for every recipient, and name it accordingly: `Shared with stonemason Kranz`. Nobody puts the competitors' offers into a folder with that name by mistake.

## When somebody leaves

Paul is leaving at the end of January. Jonas works through the list for everybody who leaves (section @the-last-day-one-list). Only one thing is special in the cloud: whatever belongs to the account disappears with it. Deleting it at once would be thorough and wrong. So there are three steps, with weeks between them:

1. **Block,** on the last day: the sign-in is blocked, all sessions are ended. The account continues to exist, and it keeps its license, because without one a clock starts too (see below).
2. **Keep,** in the weeks after: files go to a named person or into the shared area. What is there belongs to the office and does not depend on any single account. The business mail goes into the archive, because it has to be kept for six years (section @what-you-have-to-deliver).
3. **Delete,** on the date set, and only when somebody has opened the archive and found what has to be kept.

From then on, these periods run:

| | Microsoft 365 | Google Workspace |
|---|---|---|
| Account | can be restored for 30 days [13] | can be restored for 20 days, after that everything is gone [14] |
| Mailbox | 30 days, after that it cannot be recovered. The same 30 days run if only the license is taken away [13] | together with the account |
| Files | OneDrive: 30 days by default, then 93 days in a recycle bin that only administrators can see [15] | Drive: together with the account, unless they were transferred beforehand |

## The recycle bin is not a backup

Cloud services are well prepared for one click too many. There are recycle bins and older versions of every file, and mostly Mira gets back herself what was lost. But all these safety nets have an expiration date:

| What was lost | Microsoft 365 | Google Workspace |
|---|---|---|
| File deleted | 93 days in the recycle bins together. After that, for 14 days, Microsoft can only bring back the *whole* area [16] | 30 days in the trash, then 25 days through an administrator [17] |
| Mail deleted | in the folder "Deleted Items", after it is emptied another 14 days, adjustable up to 30 [18] | 30 days in the trash, then 25 days through an administrator [17] |
| Many files changed | OneDrive can be reset to a point in time in the last 30 days [19] | older versions of the single file |
| Account deleted | mailbox 30 days [13], OneDrive 30 and 93 days [15] | 20 days [14] |

A folder that disappears in March and is missed in November is not in any row any more. It can also go faster: somebody with administration rights empties the recycle bins, or the provider blocks the whole tenant because a payment failed. Then even the longest period does not help.

### A copy of your own

There are three ways. They differ in who can reach the copy:

| Way | For it | Against it |
|---|---|---|
| **The provider's backup service**, such as Microsoft 365 Backup | Quickly set up, quick to restore, reaches back years if you like. Charged by volume, 0.15 US dollars per gigabyte and month [20] | Is with the same provider, in the same tenant. If that is gone, the copy is gone with it |
| **The NAS fetches it** | Is in the office and on the USB disk in a different building. With Synology, the program for Microsoft 365 is included without license costs and covers mailboxes, OneDrive, SharePoint and the files from Teams that are stored there [21] | The NAS gets far-reaching rights in the tenant and has to be protected accordingly. There has to be enough space and bandwidth |
| **Export by hand** | Costs nothing, helps when moving out | Gets forgotten. With Google, only a Super Admin may start it, it mostly takes 72 hours, at most 14 days, and the result disappears after 60 days [22] |

The planning office already has the NAS, so it takes the second way. So the same chain applies to the cloud as to the office server: the NAS fetches every night, the disk goes to the other building every Friday, and somebody reads the message. The same periods apply too: every version of the last 90 days, then one per month for a year, as the deletion concept says (section @what-you-have-to-deliver). If the program on the NAS knows only one period, set it to a year. So the copy is outside the tenant, and it reaches further back than any recycle bin. The folder from March is still there in November.

It is no archive all the same. What the office needs for years, such as finished projects and the mail of somebody who has left, belongs in the archive *before* it is deleted here (section @the-last-day-one-list).

> **Remember:** Synchronization is not a backup. The folder `OneDrive` on Mira's computer obediently deletes along with the rest.

Then comes the part that matters. **Write down the expectation, test, counter-check:** On Monday, Mira creates a test file and a test mail. On Tuesday, she deletes both and empties the recycle bin too. What you expect is that neither can be found in the cloud any more. That is the counter-check, without which a success proves nothing. Then Jonas brings both back from the copy, to a new place. It also has to be possible to open them, and the time is noted.

## When a mailbox has been taken over

How do you notice it? Rarely by a warning. Mostly a customer calls and asks about the new bank account. Other signs: mails have disappeared or been read, the folder with sent messages contains something unknown, the account may suddenly not send anything any more, or there is a rule that moves replies with the word "invoice" to the folder for RSS feeds. Nobody opens that one, and the burglar knows it too.

Changing the password is not enough. Whoever is in has a running session, and mostly they have already built themselves a second door. The order, as Microsoft and Google describe it [23] [24]:

1. **Block the account.** With that, everything stands still, for Mira too. With Google, blocking also ends the sessions and the access of apps.
2. **End the sessions** and change the password, on a different, clean computer. According to Microsoft, an access that has already been granted can still be valid for up to an hour [9]. That is why blocking comes first.
3. **Look at the second factors.** If there is a phone that Mira does not know, it is removed.
4. **Look at the app consents** and revoke anything unknown.
5. **Look at forwarding and rules**, including hidden ones. With Microsoft, only administration by PowerShell shows those. The commands are in the instructions [23].
6. **Check the administration rights.** If the account had any, the whole tenant is concerned: are there new accounts, new administrators, new shares?
7. **Only then open it again.** After that, warn everybody who got mail from Mira during this time, best of all by phone.

Before you tidy up, take screenshots of the rules, the forwarding and the list of sign-ins. You need them for the question of whether data got out, and the report to the authority depends on that. The deadlines are in chapter @emergency.

You can lock one of the doors today: automatic forwarding to the outside. Since 2021, new tenants with Microsoft no longer allow it by themselves, with older ones it may still be open [25]. Switch it off explicitly and allow exceptions only one by one.

## Buying in, and moving out again

A new service is booked in five minutes. These questions take an hour, and after the signature nobody will listen to you as attentively any more:

| Question | A good answer | Careful with |
|---|---|---|
| Who owns the contract? | the office, with an address that several people read | somebody's private account |
| Is there a second factor for everybody? | yes, in the plan you chose, and it can be enforced | "in the enterprise package" |
| Who works with our data at the provider? | a data processing agreement with a list of the subprocessors | "We are GDPR-compliant" without a contract |
| Where is the data? | a named place | "in the cloud" |
| Who has checked that? | a report that you may read, for example according to C5 | a seal as a picture |
| How do we get everything out? | in a common format, started by yourself, already tried out | "on request" |
| What happens after you cancel? | a period for collecting the data, then deletion with a confirmation | no information |

> **You also sell online?** Three steps keep the damage small if there is a break-in: send people to the payment service's page to pay, offer orders as a guest, and delete addresses after shipping, while the invoice is kept separately. Before you buy a shop program, ask whether it can do that. The reasons are in chapter @online-shop.

**When you move out**, a law has been helping since September 12, 2025. Under the EU's **Data Act**, the contract with a cloud provider has to regulate the switch [26]: at most two months' notice, after that as a rule at most 30 days for the move, and at least another 30 days in which you can still retrieve your data. From January 12, 2027, the switch itself may no longer cost anything. There are exceptions for some services. So do not rely on the law alone, and try out the export while you are satisfied.

**With data protection**, the question about the United States always comes up. Two points on it, as of December 2026:

- For certified providers, there is a decision by the European Commission that permits transfers to the United States. The General Court of the European Union dismissed an action against it in September 2025 [27]. The claimant has appealed [28]. In earlier years, the Court of Justice struck down two predecessors of this decision. In addition, in June 2026 the Supreme Court of the United States decided that the president may dismiss the members of the supervisory authority FTC, and the decision relies on the independence of that authority. It remains in force all the same [29]. So write down what you will do if it falls.
- In November 2025, the data protection commissioner of the state of Hesse came to the conclusion that Microsoft 365 can be operated in line with data protection law *if* the customer fulfills its duties too [30]. These include the record of processing activities, the contracts, and deletion periods that have been set. Other supervisory authorities are not bound by this.

Neither of these replaces advice. But they show where the work is when the provider has done its part.

> **Outside Germany:** The Data Act and the GDPR apply in the whole EU. If your office is outside it, look up what your own law says about transferring personal data abroad. The questions in the table are useful everywhere.

### "Does this belong to us now, or to them?"

That is what the boss asks when Jonas tells her that the servers are in Frankfurt. It is the right question, because the location alone does not answer it. Under the **CLOUD Act**, providers under US law have to hand over data that they control, no matter in which country the hard disk is [31]. An expert opinion for the German interior ministry comes to the conclusion that this can also affect German subsidiaries of US companies [32]. So what counts is who owns the provider.

A directory of providers based in Europe is [European Alternatives](https://european-alternatives.eu). It checks the origin, including that of the parent company. It does *not* check the security, and "European" there includes Switzerland, Norway and the United Kingdom. Some of the links are paid advertising and marked as such [33].

Origin and security are two questions, and whoever asks only one of them easily ends up worse off. An office that swaps a service with a second factor for a server of its own without updates has gained independence and lost protection. So before you switch, you answer five questions:

1. What is there, and what protection does it need (chapter @risks)?
2. Who owns the new provider, including the parent company, and from whom does *it* rent its servers?
3. Who has the key? If only the office has it, the provider can hand over little, and cannot help either if you lose it.
4. Does it offer at least what the old one has: second factor, logs, recovery, contract?
5. How does the data get out again, and in which format?

Begin with what can easily be undone:

| Effort | Service | Note |
|---|---|---|
| Minutes | Search engine, browser, name server | nothing to transfer |
| An evening | Password manager, online storage | delete the old account only when you have brought something back from the new one |
| Weeks | Email | see the next section |
| A project | Office software, central sign-in | trial with two people, both systems side by side for a while |

### Moving the mailbox

All other accounts depend on the mailbox, because the links for resetting go there (chapter @one-password). So a move needs a plan and not a Friday afternoon.

**Choosing the provider.** With email, four questions are added to the seven above:

- Does it accept your own domain? Not everybody does.
- Does it meet the BSI's requirements for transport? The E-Mail-Checker from section @the-path-of-the-mail shows it for the domains of well-known providers in Germany.
- Do your mail programs work, or only its own app? Services with end-to-end encryption often do without the usual method, IMAP. Then familiar backup tools no longer work either.
- How long does it keep things? *You* are the one who has to keep business letters, after the contract has ended too.

**The order** if the office has a domain of its own:

1. Create mailboxes at the new provider, with a second factor. Enter SPF and DKIM for it in addition.
2. Copy the old mail over and count: the same number of mails in three folders of your choice?
3. Change the `MX` record, on a quiet morning. Send one mail from outside and one to the outside, and check for both which server delivered it.
4. Look at the old mailbox every day for a few weeks. Some senders remember the old path for a while.
5. Remove the old provider from SPF and DKIM, save the data, cancel the contract. If the domain itself moves too and is signed with DNSSEC, read section @certificates-in-the-name-system-dnssec-and-dane first.

Whoever has been using an address *at the provider*, such as `planning-office@gmx.de`, has to tell every customer. Then keep the old mailbox for at least a year and sign in there regularly. GMX and WEB.DE, two large mail providers in Germany, may give an address to somebody else after twelve months without a sign-in [34]. That person then gets your invoices and the links for resetting passwords. With a domain of your own, that does not happen as long as you pay for it.

### Reading the audit report: BSI C5

You cannot check a provider's data center yourself. That is what the BSI's **C5** (Cloud Computing Compliance Criteria Catalogue) is for. It sets minimum requirements for cloud services. An auditor examines whether the provider fulfills them and issues an *attestation report*, not a certificate. You should tell two kinds apart [35]:

- **Type 1:** On a *key date*, the safeguards are suitably designed.
- **Type 2:** Over a *period*, they have been shown to work. That is worth a good deal more.

A logo on the website is not enough. Have them give you the report and read four passages:

1. Is it valid for exactly the service and the region that you use?
2. Is it type 2, and which period was examined?
3. Which deviations did the auditor find?
4. What does *the customer* have to do? The report calls these *complementary user entity controls* (CUEC), in German "korrespondierende Kontrollen der Cloud-Kunden".

On the fourth point, the catalog itself lists for selected criteria what customers typically have to contribute, but stresses that this list is not complete [35]. What counts is the report on your service.

The current version, C5:2026, was published in the spring of 2026. Until the middle of 2027 you will still see reports according to C5:2020, because the new version only becomes binding for key dates and examination periods on or after June 1, 2027 [35]. If you rent servers of your own instead of finished services, read chapter @rented-servers in part @part-3.

## Exercise: Tidying up your own account

**Part A: Who may read along? (15 minutes)** Take your own account with Google, Microsoft, Apple or another provider. Write down beforehand how many outside apps you think may access it, and on how many devices you are signed in. Then open the security page of the account and count. Remove what you no longer use.

**Part B: What is shared? (20 minutes)** In your online storage, find the view with the shared files. Choose a link for anyone and open it in a private browser window where you are not signed in. End the share and open it once more in a new private window.

**Part C: Getting it back (15 minutes, to be continued a day later)** Create a test file, delete it and empty the recycle bin. Find out whether and how you can still get it back now.

**Part D: Paul leaves (20 minutes, on paper)** Today is March 2. Jonas deleted Paul's account on February 1 instead of blocking it. Today the boss asks for a cost estimate that was only in Paul's OneDrive. What are the chances, and what would they be with Google? What if she only asks in July?

**Part E: Who owns what? (20 minutes)** Write down all the services that your office or household uses. For each one, enter who owns the provider and who has the key. Then choose the one that takes the least effort and switch it. Write down beforehand how you get back.

**Part F: Your own tenant (45 minutes, only if you manage it)** Answer in writing: Who has administration rights? Do all of them have a second factor? Is it enforced for everybody? May employees approve apps themselves? Which shares for anyone are there in an area of your choice? Do not change anything today except shares that have obviously been forgotten. Write down beforehand what you change, with the old value.

<details>
<summary>Hints</summary>

**Part A:** Most people underestimate both numbers. What stands out are apps that may read mail or all files although they are only a game or a calendar. You sign out any device that you cannot place. After that you change the password and look at the second factors.

**Part B:** The first time, the file appears without signing in, the second time, an error message. Only both results together show that ending the share worked. If the first attempt was already blocked, it was not a link for anyone.

**Part C:** With a private account, it is often over once the bin is empty, or only a recovery by the provider helps, for a limited time. If you also had the file on a synchronized computer, it has disappeared there as well. It only comes back reliably from a copy of your own.

**Part D:** From February 1 to March 2, there are 29 days. With the default period of 30 days, the OneDrive still exists, until tomorrow. So Jonas gets the files at once. After that, there would be another 93 days in the administrators' recycle bin, so until about the beginning of June. In July, only the copy on the NAS helps. The daily versions from January are forgotten at the beginning of May, but the last one of January stays for a year as a monthly version. If the NAS did not cover Paul's OneDrive, nothing is left, unless somebody had put the file in the shared area beforehand. With Google, there would be nothing to be done even on March 2, because the 20 days ended on February 21.

**Part E:** The switch is complete when three things are right: everything has arrived at the new service, an export from there can be opened, and signing in to the old one fails because the account has been deleted. For "Who owns it?", the legal notice (in Germany the Impressum) gets you further than the home page.

**Part F:** Frequent finds: an everyday account with all rights, an administrator account of the company that set everything up, and shares for anyone with the name "Test". Do not simply lock the service provider out. First ask what they need the account for, and then give them one of their own with fewer rights.

</details>

### How to check your solution

- A shared link opens in the private window before, and no longer opens after. You have seen both.
- You can say for how many days a deleted file can be saved at *your* provider.
- For your own office, there are two people, each with an administrator account, and neither of these accounts has a mailbox.
- A file and a mail came back from your own copy after they had been shown to be gone from the cloud.

## Summary

- The provider takes care of the building, devices and programs. Settings, accounts and data remain your job.
- Administration is done with separate accounts, by two people, with a security key. An emergency account is in the safe and is tested every three months.
- The second factor is enforced for everybody. An administrator approves new apps.
- You enter a device code only if the device is in front of you.
- Things are shared with specific people and with an end date. Once a quarter, somebody goes through the list.
- When somebody leaves, the account is first blocked, then its mail and files are kept, and it is deleted last.
- Recycle bins have an expiration date. A copy of your own is outside the service, reaches back a year, and bringing it back has been practiced.
- If a mailbox has been taken over, block it first, then check sessions, second factors, apps and rules.
- The location of the data center does not say who controls the data. You check a provider's origin and its security separately.
- Before signing, read the audit report according to C5, above all the part that lists what the customer has to do.

### Review questions

1. The provider advertises three data centers. Why do you need a copy of your own all the same?
2. After a break-in to her mailbox, Mira has changed her password. Name three ways in which the burglar can still be inside.
3. A mail invites you to a meeting and contains a code that you are supposed to enter on Microsoft's genuine page. What do you do?
4. Why should a link expire after 30 days if you trust the recipient?
5. Jonas is the only administrator and has a very good security key for it. What is missing?

<details>
<summary>Answers</summary>

1. The three data centers protect against failures at the provider. If somebody on your side deletes a folder, it is deleted in all three.
2. For example through a session that is still running, an app consent, a device they added themselves as a second factor, or a forwarding rule that sends new mail to the outside.
3. Do not enter anything. The code belongs to a sign-in that somebody else has begun. Ask the person who invited you in a way that you already know, and tell Jonas.
4. The link can be forwarded, and the recipient's mailbox can be taken over. Besides, the content of the folder changes, and in two years nobody will think of it any more.
5. A second person with an administrator account of their own, a spare key and an emergency account that has been tested. Otherwise the office is locked out on the day that Jonas or his key ring is unavailable.

</details>

### New terms

shared responsibility, tenant, cloud administrator account, emergency access account, security defaults, app consent, device code, guest account, Data Act, C5, CLOUD Act. Short explanations are in the glossary (chapter @glossary).

### What comes next

With this, we have gone through the whole office once, from the router to the shared folder. One thing is still missing. The next Monday morning begins with a strange text on Mira's screen, and Jonas cannot be reached. Chapter @emergency has the sheet ready for that day, and a calendar that keeps up what you have built.

## Sources {-}

1. BSI: Secure use of cloud services, section 2.5, <https://www.bsi.bund.de/SharedDocs/Downloads/EN/BSI/CloudComputing/SecureUseOfCloudServices/SecureUseOfCloudServices.pdf?__blob=publicationFile&v=6>
2. Microsoft: Protect your administrator accounts, <https://learn.microsoft.com/en-us/microsoft-365/business-premium/m365bp-protect-admin-accounts>. The page still recommends exempting emergency accounts from the second factor. The newer requirement from source 4 applies here
3. Google: Security best practices for administrator accounts, <https://knowledge.workspace.google.com/admin/users/security-best-practices-for-administrator-accounts>
4. Microsoft: Manage emergency access accounts in Microsoft Entra ID, <https://learn.microsoft.com/azure/active-directory/roles/security-emergency-access>
5. Google: Recover an account protected by 2-Step Verification, <https://knowledge.workspace.google.com/admin/security/recover-an-account-protected-by-2-step-verification>
6. Microsoft: Security defaults in Microsoft Entra ID, <https://learn.microsoft.com/entra/fundamentals/security-defaults>, on the plans: Best practices for securing Microsoft 365 for business, <https://learn.microsoft.com/en-us/microsoft-365/business-premium/secure-your-business-data>
7. Microsoft: Configure how users consent to applications, <https://learn.microsoft.com/en-gb/entra/identity/enterprise-apps/configure-user-consent>. On the changes since 2025: Tobias Asböck, Microsoft-managed default app consent policy, May 13, 2026, <https://blog.topedia.com/posts/microsoft-managed-default-app-consent-policy-will-block-8-additional-permissions>
8. Google: Control which apps access Google Workspace data, <https://knowledge.workspace.google.com/admin/apps/control-which-third-party-and-internal-apps-access-google-workspace-data>
9. Microsoft: Unmasking EvilTokens, Getting to the root of device code phishing, September 22, 2026, <https://microsoft.com/en-us/security/blog/2026/09/22/unmasking-eviltokens-getting-to-the-root-of-device-code-phishing>
10. Microsoft: Manage sharing settings for SharePoint and OneDrive, <https://learn.microsoft.com/en-us/sharepoint/turn-external-sharing-on-or-off>
11. Google: Security checklist for small businesses (1–100 users), <https://knowledge.workspace.google.com/admin/security/security-checklist-for-small-businesses-1-100-users>
12. Microsoft: Report on file and folder sharing in a SharePoint site, <https://learn.microsoft.com/en-us/sharepoint/sharing-reports>
13. Microsoft: Delete or restore user mailboxes in Exchange Online, <https://learn.microsoft.com/en-us/exchange/recipients-in-exchange-online/delete-or-restore-mailboxes>
14. Google: Restore a recently deleted user, <https://knowledge.workspace.google.com/admin/users/restore-a-recently-deleted-user>
15. Microsoft: OneDrive retention and deletion, <https://learn.microsoft.com/en-us/OneDrive/retention-and-deletion>
16. Microsoft: SharePoint data deletion, <https://learn.microsoft.com/en-us/sharepoint/sharepoint-data-deletion>
17. Google: Recover deleted files and folders for Drive users, <https://knowledge.workspace.google.com/admin/drive/recover-deleted-files-and-folders-for-drive-users>, and Restore a user’s permanently deleted email, <https://knowledge.workspace.google.com/admin/support/troubleshooting/restore-a-users-permanently-deleted-email>
18. Microsoft: Change how long permanently deleted items are kept, <https://learn.microsoft.com/en-us/exchange/recipients-in-exchange-online/manage-user-mailboxes/change-deleted-item-retention>
19. Microsoft: Restore your OneDrive, <https://support.microsoft.com/en-gb/onedrive/restore-your-onedrive>
20. Microsoft: Overview of Microsoft 365 Backup, <https://learn.microsoft.com/microsoft-365/backup/backup-overview>
21. Synology: Active Backup for Microsoft 365, <https://synology.com/en-au/dsm/feature/active_backup_office365>
22. Google: Export all your organization’s data, <https://knowledge.workspace.google.com/admin/migrate/export-all-your-organizations-data>
23. Microsoft: Responding to a compromised email account, <https://learn.microsoft.com/en-US/defender-office-365/responding-to-a-compromised-email-account>
24. Google: Identify and secure compromised accounts, <https://knowledge.workspace.google.com/admin/support/troubleshooting/identify-and-secure-compromised-accounts>
25. Microsoft: Control automatic external email forwarding, <https://learn.microsoft.com/en-us/defender-office-365/outbound-spam-policies-external-email-forwarding>
26. Regulation (EU) 2023/2854 (Data Act), Articles 25, 29 and 50, <https://eur-lex.europa.eu/eli/reg/2023/2854/oj/eng>
27. General Court of the European Union: judgment of September 3, 2025, Latombe v Commission, T-553/23, <http://data.europa.eu/eli/C/2025/5446/oj>
28. Court of Justice of the European Union: appeal brought on October 31, 2025, C-703/25 P, <http://data.europa.eu/eli/C/2025/6610/oj>. No judgment was to be found in December 2026
29. Skadden: Supreme Court Decision Raises New Questions for EU-US Data Transfers, July 2026, <https://www.skadden.com/insights/publications/2026/07/supreme-court-decision-raises-new-questions>
30. Data protection commissioner of Hesse (HBDI): Bericht zum Einsatz von Microsoft 365 (report on the use of Microsoft 365, in German), November 15, 2025, <https://datenschutz.hessen.de/sites/datenschutz.hessen.de/files/2025-11/hbdi_bericht_m365_2025_11_15.pdf>
31. 18 U.S.C. § 2713, <https://www.law.cornell.edu/uscode/text/18/2713>
32. heise online: report on an expert opinion by the University of Cologne for the interior ministry about access by US authorities to European cloud data, in German, <https://heise.de/-11111060>
33. European Alternatives: About, retrieved on December 28, 2026, <https://european-alternatives.eu/about>
34. Notebookcheck: Deine alte GMX-Adresse gehört nach einem Jahr jemand anderem (after a year, your old GMX address belongs to somebody else, in German), referring to the terms of GMX and WEB.DE, no. 5.3, retrieved on December 28, 2026, <https://www.notebookcheck.com/Deine-alte-GMX-Adresse-gehoert-nach-einem-Jahr-jemand-anderem.1388858.0.html>
35. BSI: Cloud Computing Compliance Criteria Catalogue (C5:2026), German edition, version 1.1.1, first published on April 7, 2026, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/CloudComputing/Anforderungskatalog/2026/C5_2026.pdf?__blob=publicationFile>
