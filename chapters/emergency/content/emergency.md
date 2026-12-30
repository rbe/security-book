# Where to Start, and What to Do in an Emergency

**Learning goal:** After this chapter you know where to begin in an office network that has grown over the years, and you have an emergency card, a plan for fallback operation and a calendar with the checks of the year.

**Prerequisites:** Chapters @risks, @workplaces and @office-backup. For the exercise you need two to five people, one of them from the management.

> **Tested with:** The information on reporting duties applies to Germany, as of December 2026. It is not legal advice.

## Monday, 7:50

This Monday, Mira is the first to arrive. She switches on the light, the coffee machine and her computer. On the screen there is a text that she did not write, in tidy English. It regrets the inconvenience. The projects all have the same names as on Friday, only after each name there is now a dot and a word that she does not know.

Jonas is at the dentist's. His phone is in his coat, and the coat is hanging in the hallway.

Mira now has two options. She can switch the computer off, switch it on again and hope. Or she turns around and reads the sheet that has been hanging beside the network cabinet for three weeks. At the top it says: KEEP CALM.

This chapter is written in that order: first the weeks *before*, so that there is such a sheet at all, and then the Monday itself.

## Where to start?

Your network has been running for years, nobody planned it, and you are supposed to make it more secure on the side. Whoever works through all the chapters in order in this situation has reached the firewall rules by March and still has no backup. This list is sorted differently, by benefit per hour.

**Beforehand:** Get the assignment in writing (section @the-written-permission), even in your own company. Whoever introduces a rule that bothers others needs somebody behind them.

### The first week

| Day | What | Done when | Chapter |
|---|---|---|---|
| 1 | Bring back a file from the backup | the file can be opened, or you know that there is no backup | @office-backup |
| 2 | Separate a copy of the data from the network, on a USB disk if need be | the disk is in a cabinet in a different building | @office-backup |
| 3 | Second factor for mailboxes, the domain and all administrators | you can no longer sign in without it | @cryptography, @workplaces, @office-cloud |
| 4 | Switch on automatic updates everywhere | the list of devices without automatic updates has been written | @your-computer, @workplaces |
| 5 | Have the callback rule signed, put up the emergency card | every number on the card has been called once | @workplaces, @emergency |

There is no firewall rule on it. After this week, the office survives a bad day, and that is worth more than any rule in the router.

### The first month

| Week | What | Done when | Chapter |
|---|---|---|---|
| 2 | Taking stock: all devices, all open ports, all accounts | there is a name for every line | @nmap, @workplaces |
| 3 | Tidying up: accounts of people who have left, unknown port forwardings, administrator rights in everyday work | there is a reason for every exception that is left | @wifi, @workplaces |
| 4 | Guests and devices without updates go into a network of their own | a test from the guest network no longer finds the office | @wifi |
| 5 | Write the list of risks and rate them with the management | three measures have been decided, with a date | @risks |

### The first three months

Now the larger things pay off, in this order: a NAS that fetches the data itself (chapter @office-backup), permissions on the shared drive (section @shared-drives-one-project-not-all), a copy of your own of the data in the cloud and shares in order (chapter @office-cloud), a separate area on the phones (section @phones-used-for-work), the firewall on every computer (chapter @host-firewalls). After that, the calendar from section @the-office-calendar begins.

If the office grows, if you get servers of your own or a customer demands evidence, part @part-3 goes on from there: with a firewall of your own and zones (chapter @planning-firewalls), and with alarms that reach a person (chapter @monitoring).

### So that nobody curses

- **One change at a time,** announced, with a way back. Never on a Friday.
- **First observe, then block.** For two weeks, the Office rule from section @windows-workplaces only writes down what it would forbid. That is how you find the accounting software that nobody mentioned. If a setting cannot do that, try it out on a single computer first.
- **What is done is what has been checked.** The third column in the tables is the actual list.
- **Write down what you are *not* doing,** and have the management approve it. A risk that is accepted on purpose is fine (section @four-ways-to-treat-a-risk). One that only you know about becomes yours when it matters.

## One page for the boss to sign

Jonas has a plan, but no assignment. At the first argument about a blocked program, somebody asks: "Who says so?" The answer has to be settled beforehand. For the Federal Office for Information Security (BSI), the responsibility is with the management. It adopts a **security policy** and names somebody who takes care of it and may report to it directly [6].

In a small office, that fits on one page:

```text
Information security in the planning office

What for:    We want to meet deadlines even if the IT fails, and protect the
             data of our clients and employees.
Applies to:  everybody who works here, and all devices with work on them.

Management:  is responsible, provides time and money, decides about risks.
Jonas:       takes care of it, checks, reports to the management every quarter.
             May block devices and access at once in an emergency, at night too.
Mira:        stands in for Jonas. Knows the emergency card and the envelope in
             the safe.
Everybody:   reports at once what seems strange. Nobody gets into trouble for it.

Three rules without exception:
             1. Second factor for every account that can be reached from outside.
             2. New account numbers are valid only after calling back.
             3. No project on a single device only.
Exceptions:  in writing, with an expiration date, by the management.

Next review: January 2028                Signature: ____________
```

Two lines are the most important. "May block at once" saves you from looking for somebody who permits it when it matters. "Nobody gets into trouble for it" decides whether you hear about it after five minutes.

Who is responsible for data protection is on the page only if you have to appoint somebody (chapter @data-protection). Taking care and checking should not be in the same hands: once a year, somebody else looks to see whether what the report says is true.

## The first quarter of an hour

Nobody thinks well under pressure. So you decide today what applies on Monday, and it fits into a table:

| What | Why |
|---|---|
| **Write down:** the time, what can be seen, who saw it | You need it for the report, the insurance and yourself. A photo of the screen helps |
| **Pull the cable, Wi-Fi off,** on the affected computer | Then it does not encrypt anything more on the server |
| **Do not switch it off** | There are traces in the memory, sometimes even the key |
| **Call, do not mail** | Whoever is in the network may be reading the mail |
| **NAS and server off the network,** if more than one computer is affected | The copies are supposed to survive the day |
| **Delete nothing, plug nothing in** | Above all not the USB disk with the last good copy |

There is one exception: if files are being encrypted right now and you cannot get a computer off the network fast enough, pull the power plug. Here time counts more than the traces.

After that, you do *not* sign in to the affected computer with the account `localadmin`. The BSI advises against it too [1], because then this password would be lost as well.

### And then?

You get help for the cleanup. Choose the service provider for it on a quiet day and ask three things: Do you also take on customers without a contract? How fast is somebody here? What does the first day cost? The answers go on the card.

Four sentences apply to every cleanup, no matter who does it:

1. **Set up from scratch, do not clean.** Nobody can be sure of having found everything. As a rule, the BSI advises a complete reinstallation [1].
2. **First know how somebody got in, and since when.** Otherwise they are back the following Monday, or the data you bring back brings them along.
3. **All passwords count as known** that were used on affected computers. They are changed from a clean device.
4. **Only data comes from the backup,** no programs.

How specialists go about it and which traces they secure is in chapter @responding.

## Whom you call and what you report

Some reports are mandatory and have short deadlines. The clock runs from the moment you *know* about it, not from when everything has been cleared up.

| To whom | When | Deadline |
|---|---|---|
| **Data protection authority** of the federal state | Personal data is affected, and a risk to the people is not unlikely (Art. 33 GDPR) | without undue delay, within 72 hours if possible |
| **Persons concerned** | The risk to them is likely to be high (Art. 34 GDPR) | without undue delay |
| **Insurance** | If there is cyber insurance | according to the contract, often at once |
| **Contract partners** | If their data is affected | according to the contract |

Encryption by extortionists is a personal data breach too, even if nothing got out, because the data is no longer available. If you still lack details within the 72 hours, report what you know and hand in the rest later [2]. Give your reasons in writing if you do *not* report. The EU is negotiating a longer deadline and a higher threshold for the report. That has not been decided, and the 72 hours apply (chapter @data-protection).

Larger companies in certain sectors also have to report significant incidents to the BSI, and within 24 hours at that. It is best to clear up today, and not on the day of the incident, whether the office is one of them (section @nis-2-ten-points-and-a-signature).

> **Outside Germany:** The 72 hours come from the GDPR and apply in the whole EU. The report goes to the data protection authority of your country, and significant incidents go to the national cyber security authority. The United Kingdom has 72 hours too. In the United States, the deadlines depend on the state and the industry. Enter your own authorities on the card.

### Reporting to the police

The police forces of the German states and the federal police have **central contact points for cybercrime** (Zentrale Ansprechstellen Cybercrime, ZAC) for companies and institutions [3]. Call early. The specialists there also advise on which traces should be secured.

### Ransom

The police explicitly advise against paying [4]. A payment guarantees neither the key nor the silence of the culprits, and it pays for the next attack. The management makes the decision, not the IT people, and it does so after consulting the police and legal advisers. Whoever has practiced a restore does not have to make it at all.

### Talking

While the IT people work, the rest of the world asks questions. Appoint *one* person who speaks. For this person:

- **Say what you know, what you do not know, and when you will be in touch again.** And then be in touch.
- **No speculation** about the culprits or the extent.
- **Your own people first.** They get the calls.

A draft for the first day, which you adapt to your organization:

```text
Since this afternoon, parts of our IT have been switched off for
security reasons. We are investigating a possible attack.
Please do not switch your computers off or restart them, and
do not connect any USB storage.
We can be reached by phone. We are clearing up project deadlines
one by one.
Next message: tomorrow, 10 a.m., even if there is nothing new.
```

## The emergency card

Nobody reads a 60-page manual on a Friday evening. One page, they do. It hangs, **printed out**, beside the network cabinet, and the people responsible have it at home, because a file on the encrypted server does not help. For all employees, the BSI offers a finished IT emergency card in which you only have to enter a phone number [5].

The card for Jonas and everybody who stands in for him looks like this:

```text
IT EMERGENCY CARD                            As of: ____________

1. KEEP CALM. Begin the log: time, observation, name.
2. CALL (do not mail):
   IT:          ______________   Stand-in:   ______________
   Management:  ______________   Stand-in:   ______________
3. DISCONNECT, DO NOT SWITCH OFF.
   Computer:    pull the network cable, Wi-Fi off
   Internet:    plug with the RED sticker
   NAS:         plug with the BLUE sticker
   If files are being encrypted: disconnect everything at once.
4. DELETE nothing, reinstall nothing, pay nothing.
5. HELP:
   Provider for incidents:     ______________ Contract: ____
   Cybercrime contact, police: ______________
   Insurance:                  ______________ No.: _________
6. DEADLINES from now on:
   24 h: BSI (if concerned)    72 h: data protection authority
7. CREDENTIALS for the emergency: sealed envelope, place: ____
```

You put the stickers on today. Otherwise, whoever stands in front of twelve gray cables on a Friday evening will pull the wrong one.

Think of the credentials in time. If all passwords are in the password manager and the password manager is on an affected server, you are standing outside the door. A sealed envelope in the safe solves the problem.

## Working while the IT is down

The IT people need days for rebuilding. In the meantime the phone rings, the building application has to be at the authority on Wednesday, and at the end of the month everybody wants their salary. **Fallback operation** means: the most important work goes on without the server, more slowly and with paper.

The IT people cannot plan that alone, because they do not know which work can wait. Sit down with the management and one person from each area and fill in this table. In the planning office it looks like this:

| Service | Longest bearable outage | Until then like this | Restore as |
|---|---|---|---|
| Phone | 1 hour | Calls are forwarded to two cell phones, can be switched on at the provider | no. 1 |
| Email | 1 day | Emergency mailbox with another provider, the address is on the card | no. 2 |
| Project data | 2 days | Plans for the current competitions are on an encrypted disk in the safe as PDFs, renewed every Friday | no. 3 |
| Drawing program | 3 days | Two laptops with a license of their own that are not on the network | no. 4 |
| Salaries | until the 27th of the month | Agreed beforehand with the bank and the tax adviser: payment as in the previous month, settled later | no. 5 |
| Website | 2 weeks | One page at the hosting company with a phone number | no. 6 |

Three things almost always stand out when filling it in:

- **The second column** (maximum tolerable downtime, MTD) **is shorter than the time for the restore.** From the exercise in chapter @office-backup you know how long that takes. If the two do not fit together, you need a better substitute or a faster backup. The management decides what it pays for.
- **Services depend on each other.** When it starts, the drawing program asks a license server, and that runs on the office server. Behind each service, write what it needs to live. That tells you what has to come back first.
- **The substitute itself has not been prepared.** Call forwarding for which you have to sign in to the server that is switched off is no call forwarding.

For the first day, there is also a folder made of paper: phone numbers of the customers and the current building sites, deadlines for the next four weeks, forms for orders and hours, contacts at the bank and the tax adviser. The folder contains personal data, so it belongs in the cabinet with a lock. Somebody renews it once a quarter, and the name is in the calendar.

What is produced during fallback operation has to go back into the systems later. So collect everything in *one* place and write the date and name on it.

### If only the power is out

The most common outage has nothing to do with attackers. An uninterruptible power supply (**UPS**) bridges minutes. It is enough to shut servers down in an orderly way, if somebody tells them. Set that up, and once a year, as a test, pull the plug *of the UPS*, after hours and with a fresh backup. Otherwise an old battery is noticed only when it is needed. The router and the provider's box should be connected to the UPS too, otherwise the servers are running for nobody.

## The office calendar

Security comes from repetition, and repetition needs dates. That closes the cycle from chapter @risks. This table brings together the checks from part @part-2:

| When | What | Chapter |
|---|---|---|
| **daily** | Read the message from the NAS. If none comes, have a look | @office-backup |
| **weekly** | Back up to the USB disk, read the numbers, swap the disk | @office-backup |
| **monthly** | Bring back a file, from the server and from the cloud in turn | @office-backup, @office-cloud |
| | Update devices without automatic updates, look at `winget upgrade` | @workplaces |
| **quarterly** | Take stock with nmap, compare with the last time | @nmap |
| | Test file on one workplace: does the virus protection react? | @workplaces |
| | Remove accounts of people who have left and old devices from the mailbox | @workplaces |
| | Sign in with the emergency account of the cloud, look at the list of administrators | @office-cloud |
| | Compare the list of service providers with the outside accounts | @visitors-and-providers |
| | Go through shares with the outside, guests and app consents | @office-cloud |
| | Renew the folder for fallback operation | @emergency |
| | Check deletion periods: how old is the oldest entry? | @data-protection |
| **every six months** | Test the callback rule, look at SPF and DMARC | @workplaces |
| | Go through accounts outside the house: contract, second factor, way back | @workplaces |
| | Measure the guest network and the router from inside and outside | @wifi |
| | Bring back a whole project folder, time it | @office-backup |
| **yearly** | Rate the list of risks again, with the management | @risks |
| | Review the signed page, check rights after changes of tasks | @emergency, @workplaces |
| | Review the record of processing activities | @data-protection |
| | Play through an incident at the table, renew the emergency card | @emergency |
| | Replace devices without future updates | @workplaces |
| | Count keys, check the alarm in the network cabinet and the smoke detectors | @visitors-and-providers |
| | Pull the plug of the UPS, check the battery | @emergency |

For an office with twelve people, once everything is set up, that is a few hours a month. Enter them as fixed appointments, with names. What is only in a document does not take place.

## Exercise: Monday at the table

This exercise does not need a computer. One person leads and reads aloud.

**Part A: Playing it through (45 minutes).** After each situation, the group answers three questions: What do we know? What do we do now? Who does it?

1. *7:50 a.m.* The situation from section @monday-750. Jonas cannot be reached.
2. *8:05 a.m.* Somebody calls over from accounting: "The files don't open on my computer either." Their computer looks perfectly normal.
3. *8:30 a.m.* The service provider has an answering machine on: closed for vacation.
4. *9:00 a.m.* A customer calls. On Sunday she got a strange mail from Mira and opened the invoice in it.
5. *9:30 a.m.* The last message from the NAS is from today, 2 a.m.: `48000 changed`. Disk A has been at the boss's home since Friday.
6. *11:00 a.m.* The building application has to be at the authority by 4 p.m.

**Part B: Noting gaps (15 minutes).** Write down where nobody was responsible or a phone number was missing.

**Part C: Emergency card (30 minutes).** Fill in the card from section @the-emergency-card for your organization. Call every number once.

**Part D: A day without the server (45 minutes).** Fill in the table from section @working-while-the-it-is-down for the five most important services of your organization. Then really try out one substitute, best of all the call forwarding.

**Part E: The calendar (20 minutes).** If there is not much in place yet, enter the week from section @where-to-start. Then carry over the table from section @the-office-calendar. Cross out what does not fit, and give your reasons.

<details>
<summary>Hints</summary>

- **Situation 1:** Write down, take a photo, pull the cable, leave it switched on. Then call Jonas's stand-in. If there is none, you have the first entry for part B.
- **Situation 2:** The accounting computer may be healthy, because the files are on the server. But that is not certain. The server and the NAS go off the network, and so do all other computers, until somebody knows more.
- **Situation 3:** Call the central contact point for cybercrime of the police, which also gives advice. And write a second service provider on the card.
- **Situation 4:** Mira's mailbox has been taken over, since Sunday at the latest. Block the account, end the sessions, change the password from a clean device, then look for forwarding and apps (section @when-a-mailbox-has-been-taken-over). Presumably personal data is affected, and the 72 hours are running. Warn all customers who may have received such a mail.
- **Situation 5:** During the night, the NAS fetched the encrypted files. Its older versions are presumably good, and so is the disk at the boss's home. Both stay where they are until a clean computer is ready.
- **Situation 6:** A case for the folder and the disk in the safe. Otherwise a call to the authority helps: whoever asks *before* 4 p.m. is more likely to get an extension.
- **Part D:** If the second column says "at once" everywhere, the group has not talked about money yet. For each service, ask what would actually happen on the second day.

There is no perfect solution. The exercise was good if part B did not stay empty.

</details>

### How to check your solution

- The emergency card has been printed out, and every number on it has been tested.
- A person who was not there can carry out the first three steps with the card.
- Every gap from part B has a responsible person and a date.
- There is a substitute for five services, and one of them has been tried out.
- The next date for this exercise is in the calendar.

## Summary

- In a network that has grown over the years, you begin with a restore, a second factor and updates.
- In an emergency, first write down, then disconnect, then call. Only what cannot be disconnected is switched off.
- Affected computers are set up from scratch, and until then the last good copy stays in the cabinet.
- Deadlines for reports run from the moment you know, on weekends too.
- For every important service, it is settled how long it may be missing and what replaces it until then.
- A calendar with dates and names keeps alive what you have set up.
- One signed page settles who takes care of it and who may block things in an emergency.

### Review questions

1. Why is there not a single firewall rule in the first week?
2. Mira sees the ransom note. Why should she not switch the computer off?
3. On Monday at 9 a.m., you discover that customer data got out on Friday. From when do the 72 hours run?
4. Why is it not enough to clean an infected computer with the virus protection?
5. Why can Jonas not decide alone in which order the services come back?

<details>
<summary>Answers</summary>

1. A rule may prevent an incident. A backup that has been tested and a second factor make sure that the office survives it, and they cost less time.
2. The content of the memory is lost, and important traces with it. Disconnected from the network, the computer does no further damage in the office.
3. From Monday, 9 a.m., because that is when the breach became known. They end on Thursday at 9 a.m.
4. It finds only what is known. Additional accounts, changed settings or unknown back doors may be left behind.
5. He knows the dependencies, but not the deadlines. The management knows whether the salaries or the building application come first.

</details>

### New terms

fallback operation, UPS. Short explanations are in the glossary (chapter @glossary).

### What comes next

Mira read the sheet, pulled the cable and called the boss. At half past eleven Jonas was there, with a numb cheek. The building application went out at 3:20 p.m., on paper.

With this, the second part of this book is at an end, and for many offices that is the right place to stop and look after what they have learned. If you run servers of your own, several networks or a whole university, it is only just beginning. Part @part-3 starts with the requirements that apply then (chapter @requirements), and with a lab in which you may break everything (chapter @lab).

## Sources {-}

1. BSI: Ich habe einen Vorfall, Checkliste Technik (I have an incident, checklist for IT staff, in German), retrieved on December 25, 2026, <https://www.bsi.bund.de/DE/IT-Sicherheitsvorfall/Unternehmen/Ich-habe-einen-IT-Sicherheitsvorfall-Checkliste-Technik/ich-habe-einen-it-sicherheitsvorfall-checkliste-technik_node.html>
2. European Data Protection Board: data protection guide for small business, Data breaches, <https://edpb.europa.eu/sme-data-protection-guide/data-breaches_en>
3. Central contact points for cybercrime of the police forces (in German), <https://www.allianz-fuer-cybersicherheit.de/ACS/ZACs>
4. Police of North Rhine-Westphalia: Informationsblatt Ransomware (information sheet on ransomware, in German), 2022, <https://polizei.nrw>
5. BSI: IT-Notfallkarte "Verhalten bei IT-Notfällen" (IT emergency card, in German), <https://www.bsi.bund.de/dok/13035678>
6. BSI: IT-Grundschutz-Kompendium, 2023 edition, module ISMS.1 Sicherheitsmanagement (security management, in German), requirements A1, A3 and A4, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
