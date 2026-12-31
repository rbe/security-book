# Visitors, Keys and Service Providers

**Learning goal:** After this chapter you know who can get at the devices in your office, you can choose, let in, supervise and say goodbye to a service provider, and you recognize which way of remote maintenance suits which task.

**Prerequisites:** Chapters @data-protection, @wifi and @accounts-and-people. For the tour in the exercise you need permission from the management and a laptop with a network cable.

> **Tested with:** The sources were read in December 2026. Which rules for fire protection, escape routes and cameras apply in your building, you learn from the building authority, the accident insurance or a specialist company. This chapter is not legal advice. It names no resistance classes for doors and safes, because the standards for them were not available to us.

## The man with the ladder

Tuesday, shortly after nine. Mira comes back from the bakery with two cups of coffee, and there is a man with a ladder at the door. "I'm here about the air conditioning." She holds the door open for him with her elbow. Whoever carries a ladder belongs somewhere.

Forty minutes later, Jonas finds him in the server room, which is also the room for the crates of drinks. The man is friendly, thorough and almost finished. He is only puzzled that the device on his work order has a different number. He should have been one floor up.

Everything went well. The man was exactly who he thought he was. It is just that nobody had asked him about it for three quarters of an hour, and in that room are the server, the router and the backup disk.

## Five questions about the rooms

The chapters before this one protect computers from people who come over a line. Whoever is standing in the room does not need one. In five minutes, they can plug a small device into a free network socket, reset the router to its factory settings with a paper clip, or pocket the backup disk.

In the catalog of Grundschutz++, the requirements that the Federal Office for Information Security (BSI) publishes for organizations, 75 of 1,014 requirements are about the building [1]. For an office with twelve people, five questions remain:

| Question | Simple answer | Requirement [1] |
|---|---|---|
| Who gets in? | Visitors are received, accompanied and taken out again | GEB.3.2, GEB.3.3.3, SENS.8.7 |
| Who has a key? | A list of keys handed out and returned, counted once a year | GEB.7.1, GEB.7.3 |
| Who can get at the server, switch and router? | A room or cabinet that can be locked and is not a storeroom | GEB.6.2, GEB.6.3, GEB.9.7 |
| What is lying around in the open? | Lock the screen, lock away paper and disks | SENS.8.1, SENS.8.2, GEB.8.1 |
| What do fire, water and heat do? | Report smoke, no server under water pipes, measure the temperature | GEB.10.1.2, GEB.10.2.5, GEB.10.3 |

### Visitors

The rule fits on a note by the coat rack: *whoever sees somebody they do not know asks them kindly who they want to see, and takes them there.* The sentence "Can I help you?" is polite, and it is enough. Anybody who has business here is glad about it.

The only hard part is that nobody wants to look suspicious of others. So the management has to set the rule, and it has to apply to the management too. Tradespeople and technicians have somebody at their side for as long as they work in rooms with devices.

### Keys

A list is enough: key number, name, date handed out, date returned. Count them once a year. Almost always one is missing, and almost always somebody has it who left a long time ago. Cards and chips have a real advantage here, because you can block them within a minute. With a key, you may have to replace the whole lock system.

Think of the keys that nobody sees as keys: the code for the alarm system, the opener for the underground garage, the master key at the cleaning company. The cleaners are the only ones who are regularly alone in the building. That is trust, and it belongs in the contract. So does the company telling you *who* is coming.

### The cabinet

The router, switch and server belong behind a door that *stays* locked. If the office has no room for that, a network cabinet with a lock is enough. The backup disk is not kept in it, because it is supposed to survive the same fire (chapter @office-backup).

Free network sockets in the meeting room and hallway are unplugged in the cabinet. That is the cheapest access control there is. Larger networks solve it by signing in at the socket (chapter @university-network).

### What is lying around in the open

- The printer is in the hallway, and a payslip has been lying in it since yesterday.
- From the sidewalk, you can read the screen in accounting.
- The whiteboard still shows the Wi-Fi password for last week's customer.
- The draft contract that nobody shredded is in the wastepaper basket.

You set up the screen that locks itself in section @windows-workplaces. What happens to old disks and the copier is in section @when-devices-leave. For the rest, a fixed round at the end of the working day helps, two minutes, somebody else every week.

### Fire, water, heat

Look up: is there a water pipe above the server or a sink on the floor above? Then you move it. Look down: if it stands on the floor, a puddle is enough. A thermometer with an alarm in the cabinet costs little and reports on Saturday that the cooling has failed.

Doing it yourself ends with fire protection. As long as somebody is in the building, it must be possible to open doors on the escape route from the inside at any time, easily and without tools [2]. So a door that stops burglars must not lock anybody in. Clear up every change to doors with a specialist company beforehand. In many places in Germany, the police offer free advice on protection against burglary.

### Cameras

A camera seems to be the simple solution. But it records people, mostly your own, and so the rules from chapter @data-protection apply. The Datenschutzkonferenz, the conference of the German data protection authorities, says about it [3]:

- As a rule, permanent workplaces are not filmed, and break rooms, changing rooms and toilets never are.
- The view ends at the boundary of your own property. The sidewalk in front of it is not part of it.
- A sign *in front of* the filmed area names at least the controller, the purpose, the legal basis and how long the recordings are kept.
- As a rule, keeping them for 72 hours is enough. Anything longer needs its own justification.
- A built-in sound recording has to be switched off permanently. Secretly recording what people say can be a criminal offense.
- If there is a works council, it has a say.

Mostly the camera is the wrong means. Against the man with the ladder, a question would have helped.

> **Outside Germany:** In the EU, these rules follow from the GDPR and look similar everywhere, but the authorities of other countries may name other periods. Elsewhere, the law on filming employees and public space differs widely. Check it before you buy a camera.

## Who else comes in: service providers

Some people come through no door and are there every day all the same: the company that looks after the server, the maker of the time recording system, the agency with access to the website.

July 2, 2021 showed how far that reaches. Attackers used vulnerabilities in Kaseya VSA, a program with which IT service providers manage their customers' computers, and distributed malware through it. According to the maker, fewer than 60 service providers were directly affected. By its count, fewer than 1,500 companies were behind them [4]. The attack reached them through exactly the tool that their computers trusted.

![Five stages of working with a service provider, from choosing to saying goodbye](../images/five-sections.svg)

*Figure: Five stages. Most offices take care of the second and forget the last.*

### Choosing and agreeing

You ask these ten questions *before* you sign. Have the answers written into the contract:

1. Which of our systems and data can you see, and which can you change?
2. Who works for you, including subcontractors?
3. Does every person have their own account with a second factor?
4. With which program do you get to us, and who else can use it?
5. How fast do you report an incident *on your side* to us, and to whom?
6. How fast do you close known vulnerabilities in what you look after?
7. Where do you keep our passwords and documents?
8. May we have a look, or get an audit report?
9. What do we get back at the end, and when do you delete the rest?
10. Whom do we reach on a Saturday?

Question 5 is often met with silence. Demand "without undue delay", because a deadline of 72 hours may be running for you yourself (section @whom-you-call-and-what-you-report). If the company sees personal data, a data processing agreement comes with it (section @what-you-have-to-deliver).

Larger IT service providers are now covered by the BSI Act (BSIG) themselves [5]. Ask about it. A business with five people is mostly not covered and can work carefully all the same.

### Letting in and supervising

- **An account of their own for every person,** never a shared "service". Otherwise all you know after an incident is that it was *somebody*.
- **Only the systems they need.** Whoever maintains the phone system does not need access to the file server.
- **Somebody knows about it.** There is a reason for every access, and with important systems somebody watches. For outsiders, the BSI provides for both, watching and recording [6].
- **Write it down.** Date, person, reason, what was changed. A page in the folder is enough. If a program records the whole session as a film, customer data may be visible in it. Then settle who may watch the film and when it is deleted.

### Saying goodbye

A contract ends at the end of the month, an access only when somebody blocks it. Grundschutz++ demands that permissions are deactivated without delay when a contract ends (DLS.4.1.2) [1]. For every person from the company who had an account or a key, work through the list in section @the-last-day-one-list. These lines are added for the company:

- [ ] Accounts of the company itself found and blocked, in the router and in the cloud too
- [ ] Remote maintenance program uninstalled on all computers
- [ ] Way through the VPN closed
- [ ] Documents, network plan and passwords handed over *before* the access ends
- [ ] Confirmation in writing that our data has been deleted there

## Remote maintenance: four ways

| Way | What for | What to look out for |
|---|---|---|
| Program where you agree on the screen | Help now and then | End it afterwards. The code is valid only once |
| Program with permanent access | Computers where nobody sits | A second entrance beside your VPN. Only with a second factor, and only where it is necessary |
| VPN into a zone of its own, from there only to named systems | Regular maintenance | The access is closed until somebody calls |
| Open port in the router | Nothing | No, see chapter @wifi |

Part @part-3 builds the third way with a rule that applies only on call (section @an-access-that-opens-only-on-call). With your router's VPN you come close to it: create a separate user for the service provider and switch it on only for the appointment.

**The catch is called telephone.** "Hello, I'm calling from your IT service provider, we just need to get onto the computer for a moment." The sentence is often true. Attackers use it because it is often true. The callback rule from section @the-callback-rule applies: hang up and dial the number from the *contract*. Tell your service provider beforehand that this is how you do it. A good one will approve.

## Exercise: With a stranger's eyes

**Goal:** You know how far a stranger gets, and you know everybody who has a key or an account.

For part A, get permission from the management, best of all in writing (chapter @permission). Do not open any cabinets, and do not read other people's documents.

**Part A: The tour (30 minutes).** Ask somebody whom nobody in the office knows, a friend or a colleague's partner, to come in with a box under their arm and look for the server room. Write down beforehand what you expect. Record who asked and how far it went. There are no names in the report.

**Part B: The sockets (30 minutes).** With the Wi-Fi switched off, plug the laptop into every free network socket, one after the other, and into the printer's socket. Note which address it gets (`ipconfig` or `ip addr`). Begin with a socket that you know works.

**Part C: Counting keys (30 minutes).** Compare the list of keys with what is there. If there is no list, make one.

**Part D: After hours (15 minutes).** Be the last to go through the office. Which screens are open, what is in the printer, which window has been left ajar? Look at the screens from the street too.

**Part E: Who was that again ...? (45 minutes).** Write down all service providers who have a key, an account or a remote maintenance program. Use last year's invoices to jog your memory. Then look on the server, the router, the website and in the cloud to see which outside accounts there *really* are, and on the computers to see which remote maintenance programs are installed. Compare the two lists.

<details>
<summary>Hints</summary>

**Part A:** Mostly nobody asks, out of politeness. Do not make it a reproach. Tell the story without names, and then introduce the sentence "Can I help you?".

**Part B:** The first socket is the counter-check. It has to give an address from the office network, otherwise the problem is the laptop. Free sockets should give no address at all, or one from the guest network. At the printer's socket, you will probably get an address from the office network. Note that as an open point: the printer is in the hallway.

**Part E:** Expect at least one name to be on only one of the two lists. If it is only on the first, the access is already gone, or you have not found it yet. If it is only on the second, ask, and block it. If that causes somebody a problem, they will get in touch, and then you also know what the account was for.

</details>

### How to check your solution

- For every free network socket, it is written down what it delivers, and at least one was measured as a counter-check.
- The number of keys on the list matches the number that was handed out.
- For every outside account, there is a living company, a contract and a name.
- You can say who works through the list on the last day of a contract.

## Summary

- Whoever is standing in the room does not need a password. Ask kindly, accompany people, and lock the cabinet.
- Keys are counted like money: a list, a date, once a year.
- A camera is a matter for data protection and rarely the best solution.
- A service provider is part of your network. Clear up beforehand what they may do, and how fast they report an incident to you.
- Every outside person has an account of their own. On the last day, it is blocked.
- Remote maintenance is closed until somebody calls, and the call is confirmed by calling back.

### Review questions

1. A technician has an appointment, is expected and has an ID card. Why do you accompany them all the same?
2. Your service provider uses the same management program with permanent access for all customers. What is the risk?
3. After a theft, the boss wants a camera above the printer in the open-plan office. What do you tell her?
4. The contract with the agency ends on March 31. When do you ask for the documents, and when do you block the access?

<details>
<summary>Answers</summary>

1. Because they can end up at the wrong devices, even without meaning to, and because afterwards you know what was changed.
2. If the program or the service provider is taken over, the way to all customers is open, to you too. Demand a second factor and separate accounts, and check whether you really need permanent access.
3. It films workplaces permanently, and as a rule that is not permitted. Better: lock up valuables and find out how the thief got in. If that is not enough, the question belongs with somebody who knows data protection.
4. Ask for the documents a few weeks beforehand, while the contract is still in force. The access is blocked on the last day, not some time after it.

</details>

### New terms

physical access control, remote maintenance, managed service provider. Short explanations are in the glossary (chapter @glossary).

### What comes next

Doors, computers and contracts are in order. Sooner or later, somebody will click all the same, or a disk dies without anybody's help. Then it matters whether there is a copy and whether somebody has ever brought it back. Chapter @office-backup builds it, with network storage, two USB disks and a free Friday afternoon.

## Sources {-}

1. BSI: Grundschutz++, user catalog, as of December 18, 2026, groups GEB, SENS, BES and DLS (in German), <https://github.com/BSI-Bund/Stand-der-Technik-Bibliothek>
2. Workplace Ordinance (ArbStättV), annex, no. 2.2 and 2.3 (in German), <https://www.gesetze-im-internet.de/arbst_ttv_2004/anhang.html>
3. Datenschutzkonferenz: Orientierungshilfe Videoüberwachung durch nicht-öffentliche Stellen (guidance on video surveillance by private bodies, in German), September 3, 2020, <https://datenschutzkonferenz-online.de/media/oh/20200903_oh_vü_dsk.pdf>
4. Kaseya: Incident Overview & Technical Details, July 2021, <https://helpdesk.kaseya.com/hc/en-gb/articles/4403584098961>
5. BSI Act (BSIG), section 28 and annex 1 (in German), <https://www.gesetze-im-internet.de/bsig_2025/__28.html>
6. BSI: IT-Grundschutz-Kompendium, 2023 edition, module OPS.1.2.5 Fernwartung (remote maintenance, in German), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
