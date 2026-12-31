# Understanding and Planning Firewalls

**Learning goal:** After this chapter you can divide a network into zones, draw up a rule matrix for it and give the reason for every rule.

**Prerequisites:** Chapters @risks, @network-and-command-line, @nmap and @traffic-analysis. Have your risk list from chapter @risks ready. This time you hardly need a computer.

> **Tested with:** The proof table was checked in a replica of the lab network with equivalent filter rules on Linux. The page about OT relies on the sources named and not on an experiment of our own.

## A hundred and forty rules and no idea

When the service provider of the planning office retires, Jonas gets the sign-in details for the old firewall. It contains 140 rules. One is called "temp", one "test2", one "Mr. Krause printer NEW". Mr. Krause left the office six years ago. [Rule 87]{.plain} allows everything from an address on the internet that belongs to somebody else today.

Jonas does not dare to delete anything, because something might depend on it. So everything stays as it is, and tomorrow [rule 141]{.plain} is added.

The firewall does exactly what the rules say. What is missing is the *plan* against which the rules could be measured. This chapter is about that plan. The translation into commands follows in chapter @setting-up-pf.

## What a firewall does

A firewall stands between networks and decides for every packet: let it through or not. Three techniques are common for this.

**Packet filter.** It reads the outer envelopes from chapter @network-and-command-line: from which address, to which address, which protocol, which port? It is fast and predictable. It does not know the content.

**Stateful inspection.** The packet filter remembers which connections were set up with permission. Answers to a permitted request may go back without a rule of their own. All packet filters today work like this, including pf [2].

**Application-layer firewall** (also layer 7 firewall, see section @how-computers-talk-to-each-other). It understands individual application protocols and can decide: this web address yes, that one no. To do this, it must see the content. With encrypted traffic, that is possible only if it decrypts it on the way, and that is a deep intrusion with risks of its own.

![State table: the request creates an entry, the answer matches it, a strange request does not](../images/state-table.svg)

*Figure: Only the first request needs a rule. The answer matches the remembered state.*

An important simplification for planning follows from stateful inspection: **you plan only who may *begin* a connection.** The firewall takes care of the answers.

### What a firewall cannot do

Remember the incident from chapter @risks. The firewall had done everything right. By its nature, it does not protect against:

- what comes in through a **permitted** connection, such as an email attachment,
- traffic that does not **pass through it** at all, for example between two computers in the same network,
- **stolen sign-in details**, because a sign-in with the right password looks like any other,
- bugs in the **application** behind the open port.

It makes the attack surface smaller.

## Four principles

### Principle 1: What is not permitted is forbidden

There are two ways to write rules. You can permit everything and block what is dangerous. Then you have to know everything that is dangerous, today and in the future. Or you block everything and permit what is needed. This second way is called **default deny** and is the only one that makes sense.

It has a pleasant side effect: if you forget a rule that is needed, somebody complains. If you forget a block the other way around, nobody complains. You find out only after the break-in.

### Principle 2: Separate what does not belong together

A **zone** is an area of the network whose devices are similarly trustworthy and are treated similarly. Dividing a network into zones is called **network segmentation**. If a break-in succeeds, it ends at the border of the zone in the best case.

The best-known zone is the **DMZ** (demilitarized zone). It holds services that must be reachable from outside. You assume that one of them will be taken over one day. So the DMZ itself may do almost nothing, and above all it may not begin connections into the internal network.

![Three zones with permitted and blocked directions of connections](../images/zones.svg)

*Figure: Arrows show who may begin a connection. No arrow starts from the DMZ.*

### Principle 3: The way out is a way too

Many small networks block everything from outside and permit everything from inside. Malware makes use of exactly that: it sets up the connection from inside. Controlling all outgoing traffic is laborious. But even a few steps help a lot:

- Servers may go only to the destinations they need, such as their update sources.
- DNS requests go only through your own name server.
- Only the mail server sends email, not every workplace.
- Printers, cameras and control systems usually need no internet at all.

### Principle 4: Every rule has a reason and a name

Nobody can delete a rule without a reason anymore. For each one, note: *What for? Who asked for it? Who is responsible? Until when?* Temporary rules get an expiry date, not a name with "temp".

## Which zones does an office need?

A zone does not prevent a break-in. It limits how far the break-in gets, and at its border you can see it. Within a zone, the traffic passes the firewall by. So it pays to think carefully about who sits in one network with whom.

### Six questions for every device

| Question | Separate if … | Example in the office |
|---|---|---|
| **Who reaches it?** | it can be reached from the internet | Web server |
| **How bad would it be?** | the protection requirement is clearly higher than for the rest | Personnel files |
| **Who manages it?** | somebody else decides about it | Guests' phones, the heating installer's system |
| **Does it get updates?** | no, or no longer | Camera, old measuring computer |
| **What does it open?** | it controls other systems | Proxmox, switches, the administrator's computer |
| **What must survive a break-in?** | you need it afterwards | Backup, logs |

Devices with the same answers belong together. Where the answers differ, you check whether a border is worthwhile. The last two questions are missing in many plans, because these devices do their work quietly until somebody needs them.

### Eight zones for a small office

For the planning office, this gives eight zones:

| Zone | Contains | Who may enter |
|---|---|---|
| **1 Management** | the computer with which Jonas manages everything | nobody |
| **2 Devices** | printers, cameras, building technology | workplaces, for printing |
| **3 Servers** | file sharing, internal services | workplaces, backup |
| **4 Backup** | the computer that fetches the backups | only management |
| **5 DMZ** | services that can be reached from outside | internet, workplaces, guests, backup |
| **6 Workplaces** (LAN) | managed computers of the staff | only management |
| **7 Guests** | visitors, private phones | nobody |
| **8 Logs** | the collection point from chapter @monitoring | everybody except the guests, only for delivering |

The **management zone** also reaches every zone except the guests. Everybody else enters only with the services in the table, and SSH and the settings pages of the devices belong to management alone.

Is that worthwhile for twelve people? We worked it out for an invented office with 27 devices: twelve workplaces, the administrator's computer, file server, backup, collection point, two printers, three cameras, a web server and five devices of guests. What is counted is the devices that an attacker reaches from one that was taken over, if need be through several stations:

| Division | from a camera | from the web server | from a workplace | Backup reachable from the workplace? |
|---|---|---|---|---|
| one network for everything | 26 | 26 | 26 | yes |
| only guests separated | 21 | 21 | 21 | yes |
| five zones: LAN, servers, DMZ, guests, devices | 8 | 3 | 21 | **yes** |
| seven: plus management and backup | 6 | 2 | 19 | **no** |
| eight: plus logs | 5 | 1 | 19 | no |

The guest network alone helps against guests and against nothing else. Five zones stop the camera but not the workplace, and that is where the attack with the email attachment begins. In the step to seven, the number of devices hardly drops, and yet the most important thing changes: the backup survives. The eighth zone closes a bridge. If the collection point stands with the servers, the way of the logs leads from every camera to the file server.

The calculation assumes that every permitted way is enough for a takeover. That is too strict on purpose. It compares plans and says nothing about probabilities.

**You may begin with fewer.** A sensible order is: first guests, then devices without updates, then backup and management, and last logs and the separation of servers and workplaces. Before every move, capture for a week who speaks with the device (chapter @traffic-analysis).

### A ninth zone for personnel and finance

If salaries, personnel files and payments are handled *in-house*, the second question gets a different answer there than at the other workplaces. A zone of its own is worthwhile for this. It holds the computers of the two areas and their data on a server of its own. Only management and backup may connect to it. What the work needs goes out: bank, tax office, payroll service.

![Two divisions one below the other: eight zones with management at the top, devices, servers, backup and DMZ in the middle, workplaces, guests and logs at the bottom, and below that the same with a ninth zone for personnel and finance](../images/office-zones.svg)

*Figure: Eight zones for the small office, and below them the variant with personnel (HR) and finance. No way leads from the workplaces to the backup.*

What the ninth zone does not solve:

- **Management** can still get at everything. What helps is encryption with a key it does not have, or a log that somebody else checks.
- **The backup** now contains salaries as well. This part needs a key of its own.
- **Job applications and invoices from strangers** are everyday work here. They are opened outside the zone.
- **Stolen passwords** work from anywhere if payroll or banking is in the cloud. That is what the second factor is for.

### When a zone does more harm than good

- Nobody maintains its rules. After a year, they say "everything permitted".
- Almost everything between it and the next zone is open anyway.
- A device stands in both zones with two connections and bridges them.
- The name is reassuring, but nobody has measured.

Then simpler means often help: the firewall on the device itself (chapter @host-firewalls), separating devices in the Wi-Fi from each other (chapter @wifi) or switching off the service.

Even a good zone plan tempts you into errors of thought. The Australian authority ASD has collected them [5], and these three turn up in the office:

1. **The plan is not the network.** The service provider's line and the test device under the table are not in it.
2. **"It is in the LAN, so it may."** A zone does not replace a sign-in.
3. **Management connects everything again** that you separated. Its computer is the most dangerous one in the house: in our calculation it reaches 21 of the 26 other devices. Nobody surfs or reads mail on it.

**And the regulations?** The compendium of the BSI separates workplaces from servers, guests and the management of the network devices, and allows only devices with a similar security level in one segment. With mixed protection requirements, the highest counts [3]. Grundschutz++ expressly names networks for administration, for tests and for printers [4]. For an office, virtual networks on shared switches are enough for this (VLANs, section [Rules for a guest Wi-Fi](#rules-for-a-guest-wi-fi) in chapter @setting-up-pf). For a very high protection requirement, the BSI advises against them [3].

## Who may start the connection?

The zones are settled. Between them, one rule applies from which most cells of the matrix follow by themselves:

> **Remember:** The more trusted zone begins the connection, the less trusted one only answers.

If a computer in the weaker zone is taken over, the attacker finds no way that they can open themselves.

| From | To | May begin? |
|---|---|---|
| Management | Servers, devices, DMZ | yes, for managing |
| Workplaces | DMZ | yes, only the services needed |
| DMZ | Workplaces, servers, management | no |
| Internet | DMZ | yes, only published services |
| Internet, guests | everything internal | no |

For the DMZ, the BSI prescribes this too [3]. For all other zones, it is a design principle and not a regulation.

**"Yes" does not mean "everything".** Whoever signs in with a password on a server that was taken over gives the password away there, and whoever fetches a file may be fetching malicious code. The direction protects the network. The accounts are protected by chapter @central-login.

### When the weaker zone needs something

At some point, the web server does have to reach inside. Then check three ways out, in this order:

1. **Turn it around.** The secure side fetches. This is how the backup in chapter @server-backup works: `vault` fetches the data, and `web` has no way to it.
2. **Put something in between.** An intermediary stands in a zone of its own, and both sides connect only to it. This is how the collection point for logs in chapter @monitoring works. Turning it around would be worse here: an intruder could delete what happens between two collections before it is fetched.
3. **Permit it narrowly.** One source, one destination, one port, plus a reason, an expiry date and an alarm. Example: a web application needs its database. Then the database stands in a zone of its own and not with the workplaces.

### More than one DMZ

If the web server and the mail server are in the same network, one reaches the other without passing the firewall. So the BSI demands that a DMZ be divided further, depending on the security level of the systems [3]. As a rule of thumb: services that have nothing to do with each other get separate zones as soon as one of them has more important data than the other.

### Heating, elevator, machine: OT

Some computers move something: the control of the heating, the locking system, the milling machine in the model workshop, the solar inverter on the roof. The collective name is **OT** (operational technology). Different habits apply to them:

| | Office IT | OT |
|---|---|---|
| Worst case | Data gone or made public | Cold, standstill, injured people |
| Service life | five years | twenty years |
| Updates | at once, automatically | rarely, only with the manufacturer, while everything stands still |
| Scanning on the side | common | can crash an old control system |
| Access from outside | through your VPN | often a box of the manufacturer's own |

This means for the planning:

1. **A zone of its own,** and with several systems one for each. The BSI advises that each should keep running even if the others fail or are disconnected [6].
2. **None of it directly on the internet.** In October 2026, the BSI expressly asked operators of small systems to do this, after the cooling of hundreds of supermarkets had been manipulated in France [7]. Remote maintenance runs through one of the ways from chapter @visitors-and-providers.
3. **Reading is not controlling.** If the office needs measured values, the system sends them out, or a single computer asks for them.
4. **Operation by hand** is on paper and has been practiced: how do you set the heating without a network?

Begin with a list. In most buildings, nobody knows completely what is connected there. Whoever is responsible for electricity, water or production needs more than this page.

## Two common mistakes about firewalls

**"We have NAT, so we are protected."** With **NAT** (network address translation), all internal computers appear to the outside under one shared address. As a side effect, unrequested connections from outside usually do not arrive, because the router does not know whom they are meant for. But that is a consequence of scarce addresses and not a concept for protection. It does not control who may go out, it does not distinguish zones, and a **port forwarding** breaks through it on purpose. With IPv6, there is usually no NAT. Whoever relied on it is suddenly standing in the open there.

**"We do not use IPv6."** Your devices probably do use it, because current operating systems switch it on by themselves. Either plan IPv6 properly, that is, with the same rules as for IPv4, or block it explicitly. Ignoring it is the only wrong answer.

## From the need to the rule matrix

Now the planning begins, in five steps.

### Step 1: Define the zones

The way there has seven stations, and most of them are paper:

1. **List.** All devices from the asset inventory (chapter @nmap), plus cloud services and remote access.
2. **Answer the six questions** for each device.
3. **Form groups** and name them, by task and not by floor.
4. **Collect the ways.** Two groups that exchange everything with each other all the time may be one.
5. **Play through a break-in.** For each group, assume that one device was taken over and follow the ways, through several stations too.
6. **Divide or merge** until no single break-in paralyzes the office and somebody can still maintain the rules.
7. **Record it:** for each zone its purpose, who is responsible and why it exists.

Our lab gets by with three zones: LAN, guest network and DMZ. That is enough to practice all rules. A real office gives the management zone a network of its own. In the lab, `admin` stands in the LAN, and the rules for managing name its single address instead of the whole network. The fourth zone, for logs, follows in chapter @monitoring: all zones except the guests deliver to it, and no connection starts there.

Do not forget the firewall itself. It is a target too and gets a column of its own. You may manage it from only one zone, in the lab from one computer.

### Step 2: Collect the needs

Ask about activities, not about ports. "What do you work with, and what would have to work tomorrow morning?" yields more than "Which ports do you need?". You find out the port yourself, if need be with a capture.

### Step 3: Fill in the matrix

In a **rule matrix**, the zones are the rows and the columns. The row begins the connection, the column is the destination. Each cell holds what is permitted. A dash means: nothing.

For our lab, this gives:

| from ↓ / to → | Firewall | LAN | Guest network | DMZ |
|---|---|---|---|---|
| **LAN** | SSH from `admin` only (1), ping (2) | not applicable | – | SSH from `admin` only (3), application 3000 (4) |
| **Guest network** | ping (2) | – | not applicable | application 3000 (5) |
| **DMZ** | ping (2) | – | – | not applicable |

The diagonal says "not applicable" because traffic within a zone does not pass through the firewall at all. This gap is closed by the firewalls on the computers themselves, which you know from chapter @host-firewalls.

Look at the many dashes. In a good matrix, they are in the majority. A cell with "everything" is a sign that step 2 was skipped.

### Step 4: Give a reason for every rule

| No. | Rule | What for? | Responsible | Risk from chapter @risks | Review |
|---|---|---|---|---|---|
| 1 | `admin` to the firewall, TCP 22 | Managing | Jonas | – | yearly |
| 2 | Everybody to the firewall, ping | Finding faults | Jonas | – | yearly |
| 3 | `admin` to `web`, TCP 22 | Managing | Jonas | – | yearly |
| 4 | LAN to `web`, TCP 3000 | Internal use | Jonas | – | yearly |
| 5 | Guests to `web`, TCP 3000 | Customers see drafts | the boss | risk 5 | every six months |

Rules 1 and 3 name one computer and not the LAN. Otherwise a workplace that was taken over could try passwords on the firewall.

Rule 5 deserves a second look. Would it be better if guests did not get to the application at all? The matrix does not answer that. But it makes sure that somebody asks the question and that the person responsible decides it.

### Step 5: Plan the proof

Every cell of the matrix is a claim, and you already know how to check claims. For each cell, write down what nmap *must* report, before the firewall is set up:

| From | To | Port | Expected state |
|---|---|---|---|
| `admin` | `fw` `10.10.10.1` | 22 | open |
| `admin` | `web` | 22, 3000 | open |
| `admin` | `guest` | 22 | filtered |
| another computer in the LAN | `fw` `10.10.10.1`, `web` | 22 | filtered |
| another computer in the LAN | `web` | 3000 | open |
| `guest` | `web` | 3000 | open |
| `guest` | `web` | 22 | filtered |
| `guest` | `admin` | 22 | filtered |
| `guest` | `fw` `10.10.20.1` | 22 | filtered |
| `web` | `admin` | 22 | filtered |
| `web` | `guest` | 22 | filtered |
| `web` | `fw` `10.10.30.1` | 22 | filtered |

This table is the most valuable part of the plan. If you write it *beforehand*, you later check against the intention. If you scan first and think afterwards, you find an explanation for every result.

## Drop or reject?

If a packet is blocked, there are two possibilities:

| | Drop | Reject (return) |
|---|---|---|
| The sender learns | nothing, waits until the timeout | at once that it does not work |
| For TCP, nmap reports | `filtered` | `closed` |
| Finding faults | laborious, everything hangs | easy |
| To the outside | makes scans harder, slows them down | gives information |

A common compromise: drop to the outside, reject to the inside. Your own people should notice quickly that something is blocked instead of staring at an hourglass for a minute. Dropping is hardly a gain in security, because silence also gives away that something is filtering there.

In the lab we drop. This way "the firewall blocks" is clearly different from "nobody is listening" in nmap.

## Where to put the firewall?

**One firewall with several connections** is the usual setup for small networks. Every zone hangs on an interface of its own. Our lab is built like this too. Advantage: one ruleset, one device. Disadvantage: if it fails, everything stands still, and an error in it affects all zones.

**Two firewalls in a row** separate the internet, the DMZ and the internal network. A break-in into the outer one does not open the inside right away. The IT-Grundschutz compendium of the BSI goes even further. For the internet connection, it provides for a setup of packet filter, application check and packet filter, P-A-P for short. There it is a standard requirement and not only meant for a raised protection requirement [1]. For an office with twelve people, the effort is large all the same. If you deviate from it, record the reasons.

**Two identical firewalls side by side** do not raise security, but they raise availability. If one fails, the other takes over. More on this in chapters @running-pf and @university-network.

## The plan on one page

A complete firewall plan for a small network contains:

- a **drawing** with zones, addresses and interfaces,
- the **matrix** with numbered rules,
- the **reasons** with the people responsible and the review date,
- the **proof table** with expected states,
- a sentence on **IPv6**,
- who may **request** changes, who may **approve** them and who may **carry them out**, if possible not always the same person.

Keep the plan together with the rules and always change both. A change begins in the matrix, not on the command line.

## Exercise: Your rule matrix

**Part A: Lab (20 minutes).** Take the matrix from section @from-the-need-to-the-rule-matrix and add a requirement: it should be possible to manage `guest` by SSH from `admin`. Adapt the matrix, the reasons and the proof table.

**Part B: Your network (60 minutes).** Plan the zones for your own network, your office or the planning office. Use your asset inventory from chapter @nmap. Begin with the eight zones and cross out what you do not need or cannot maintain, each time with one sentence of explanation. The firewall gets a column of its own.

**Part C: A break-in on paper (20 minutes).** Put a red dot on a workplace and follow every permitted way. Where is the backup? Then mark every entry of your matrix where the weaker zone begins, and assign one of the three ways out to it.

**Part D: Counter-check (15 minutes).** Take the five risks from chapter @risks. Which of them does your matrix reduce, and which not? For each one that is not covered, write down where the solution lies instead.

**Part E: Devil's advocate (10 minutes).** Give the matrix to somebody who knows your network, with the question: "You have taken over the web server. How do you get further?"

<details>
<summary>Hints</summary>

**Part A:** Rule 6 is new, from `admin` to the guest network, TCP 22. In the proof table, `filtered` turns into `open` for `admin` to `guest`. Consider whether the rule should apply to the whole guest network or only to the one address. The narrower version is the better one.

**Part C:** If the red dot reaches the backup, you need a zone of its own for the backup, or a computer that does the fetching itself. Entries without a way out are usually those that have always been there. Ask who requested them.

**Part D:** For the planning office: the matrix covers risk 5 (a visitor reaches the network drive). Risk 1 (extortion through an email attachment) gets only partly smaller, through limited outgoing traffic and separate zones. Risk 2 (the fake boss) is not touched at all. You need other measures for that.

**Part E:** Good ways of attack that are often missing in matrices: the settings page of the firewall, the shared network for backups, a printer with access to two zones, sign-in details that are stored on the web server.

</details>

### How to check your solution

- There are more dashes than entries in the matrix.
- No cell contains "everything".
- No rule leads from the DMZ or the guest network into the LAN, and none from the workplace to the backup.
- Every rule has a number, a purpose and a person responsible.
- For every cell there is an expected nmap state.
- IPv6 is mentioned.

## Summary

- A firewall puts a plan into practice. Without a plan it only collects rules.
- Thanks to stateful inspection, you plan only who may begin connections.
- Everything is forbidden that is not explicitly permitted.
- Zones limit the damage. Six questions decide what is separated. A small office plans with eight zones and may begin with fewer.
- Backup, management and logs get zones of their own, because you need them after the break-in or because they open everything.
- The more trusted zone begins. If the weaker one needs something: turn it around, put something in between, permit it narrowly.
- Outgoing traffic belongs in the plan too.
- NAT is not a concept for protection, and IPv6 cannot be ignored.
- The proof table is made before the rules.

### Review questions

1. Why do you not need a rule that permits answers from the web server to the guest network?
2. A printer stands in the LAN. What speaks for a zone of its own?
3. A colleague asks for a rule "for a few days". What do you enter?
4. nmap reports a port as `closed` although the firewall is supposed to block it. Must something be wrong?
5. A camera is to store its recordings on the file server. Which ways out do you check first?

<details>
<summary>Answers</summary>

1. The firewall remembers the permitted connection. Packets that belong to it may pass in both directions.
2. Printers are rarely updated and hardly need to begin any connections themselves. In a zone of its own, a printer that was taken over cannot reach the workplaces.
3. The purpose, the person requesting it, the person responsible and a definite expiry date on which the rule is removed without asking.
4. No. If the firewall rejects instead of dropping, this looks to nmap just like a closed port. With `--reason` and a capture on the target, you find out who answered.
5. Turning it around: the server fetches the recordings from the camera. If the camera can only send, it gets a storage place in a zone of its own, from which the server fetches.

</details>

### New terms

packet filter, stateful inspection, application-layer firewall, default deny, zone, DMZ, network segmentation, NAT, rule matrix. Short explanations are in the glossary (chapter @glossary).

### What comes next

The plan is ready. In chapter @setting-up-pf, the matrix becomes a file with fewer than twenty lines, and the proof table becomes a test you pass.

## Sources {-}

1. BSI: IT-Grundschutz-Kompendium, edition 2023 (in German), modules NET.1.1 Netzarchitektur und -design (network architecture and design; A4 separating networks into zones, A18 P-A-P structure for the internet connection) and NET.3.2 Firewall (A2 defining the firewall rules, A16 setting up a P-A-P structure), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/09_NET_Netze_und_Kommunikation/NET_1_1_Netzarchitektur_und_design_Edition_2023.pdf?__blob=publicationFile> and <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/09_NET_Netze_und_Kommunikation/NET_3_2_Firewall_Edition_2023.pdf?__blob=publicationFile>
2. OpenBSD PF User’s Guide, <https://www.openbsd.org/faq/pf/>
3. BSI: IT-Grundschutz-Kompendium, edition 2023 (in German), module NET.1.1, requirements A5, A6, A10, A11, A21, A23 and A36, location as in source 1
4. BSI: Grundschutz++, catalog, practice ARCH.2 Netzdesign (network design, in German), <https://www.bsi.bund.de/dok/grundschutz-plus-plus>
5. ASD (Australian Signals Directorate): Network segmentation and segregation, Anti-patterns, <https://www.cyber.gov.au/business-government/protecting-devices-systems/hardening-systems-applications/network-hardening/network-segmentation-and-segregation-anti-patterns>
6. BSI: IT-Grundschutz-Kompendium, edition 2023 (in German), module IND.1 Prozessleit- und Automatisierungstechnik (process control and automation technology), requirements A5 and A9, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
7. Solarserver: Vernetzte Steuerungssysteme, BSI fordert gesicherte Zugänge (networked control systems, BSI calls for secured access, in German), October 14, 2026, <https://www.solarserver.de/2026/10/14/vernetzte-steuerungssysteme-bsi-nennt-schutzmassnahmen/>
