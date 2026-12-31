# Understanding and Planning Firewalls

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can divide a network into zones, draw up a rule matrix
  for it and give the reason for every rule.
- **Prerequisites:** Chapters @risks, @network-and-command-line, @nmap and @traffic-analysis. Have
  your risk list from chapter @risks ready. This time you hardly need a computer.

## Opening scene
The service provider retires and Jonas gets the old firewall: 140 rules, named "temp",
"test2" and "Mr. Krause printer NEW". He dares not delete any. What is missing is not
technology but the plan.

## Outline and content
- A hundred and forty rules and no idea
- What a firewall does
  Stateful inspection and application-layer firewalls.
  - What a firewall cannot do
- Four principles
  - Principle 1: What is not permitted is forbidden
  - Principle 2: Separate what does not belong together
  - Principle 3: The way out is a way too
  - Principle 4: Every rule has a reason and a name
- Which zones does an office need?
  - Six questions for every device
    Who reaches it, how bad, who manages it, updates, what it opens, what must survive.
  - Eight zones for a small office
    Decided by the author: management, devices, servers, backup, DMZ, workplaces, guests, logs. The table that compares one network, guests only, five, seven and eight zones for an
    invented office with 27 devices: count the devices that can be reached from a camera, the web server
    and a workplace, over several stations. Starting with fewer is fine; say in which order. The zone of
    the IT is the "management zone", never "administration".
  - A ninth zone for personnel and finance
    Only for offices that do this work in-house, and what it does not solve.
  - When a zone does more harm than good
    Three mistakes in thinking, after ASD. What the BSI asks for.
- Who may start the connection?
  The more trusted zone starts the connection. Not a rule of the BSI, except for the DMZ.
  - When the weaker zone needs something
    Turn it round, put something in between, or allow it narrowly, in this order.
  - More than one DMZ
  - Heating, elevator, machine: OT
    One page: how OT differs, own zone, nothing at the internet, reading is not controlling.
- Two common mistakes about firewalls
  NAT is protection, and IPv6 does not concern us.
- From the need to the rule matrix
  For the lab, with rules 1 to 5 of the matrix in `../book.md`.
  - Step 1: Define the zones
    Seven stations from the list to the written plan. The lab keeps its three zones. `admin` stands in the LAN,
    so rules 1 and 3 name its single address.
  - Step 2: Collect the needs
  - Step 3: Fill in the matrix
  - Step 4: Give a reason for every rule
  - Step 5: Plan the proof
    A proof table with the nmap state expected for each cell.
- Drop or reject?
- Where to put the firewall?
  With the P-A-P structure of the BSI.
- The plan on one page
- Exercise: Your rule matrix

## Figures
- `state-table.svg`: State table: the request creates an entry, the answer matches it, a strange
  request does not Caption: "Only the first request needs a rule. The answer matches the
  remembered state."
- `zones.svg`: Three zones with permitted and blocked directions of connections Caption: "Arrows
  show who may begin a connection. No arrow starts from the DMZ."
- `office-zones.svg`: Two divisions one below the other: eight zones with management at the
  top, devices, servers, backup and DMZ in the middle, workplaces, guests and logs at the bottom,
  and below that the same with a ninth zone for personnel and finance Caption: "Eight zones for
  the small office, and below them the variant with personnel (HR) and finance. No way leads from
  the workplaces to the backup."

## Exercise
Part A adds rule 6. Part B plans the own network, starting from the eight zones. Part C plays a
break-in on paper and finds the entries where the weaker zone starts. Part D compares the plan with the
five risks from chapter @risks. Part E plays devil's advocate.

- Part A: Lab (20 minutes)
- Part B: Your network (60 minutes)
- Part C: A break-in on paper (20 minutes)
- Part D: Counter-check (15 minutes)
- Part E: Devil's advocate (10 minutes)

## Take care
The fourth zone takes logs from every zone except the guests.
Rules come from the need, not from ports. No pf syntax yet.

## Tests
- `lab.sh`: the planned proof table against the finished rule set of chapter "setting-up-pf", and
  that drop and return look to nmap as the chapter says.

## New terms
packet filter, stateful inspection, application-layer firewall, default deny, zone, DMZ, network
segmentation, NAT, rule matrix.

## Sources
- BSI: IT-Grundschutz-Kompendium, edition 2023 (in German), modules NET.1.1 Netzarchitektur und -design (network architecture and design; A4 separating networks into zones, A18 P-A-P structure for the internet connection) and NET.3.2 Firewall (A2 defining the firewall rules, A16 setting up a P-A-P structure), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/09_NET_Netze_und_Kommunikation/NET_1_1_Netzarchitektur_und_design_Edition_2023.pdf?__blob=publicationFile> and <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/09_NET_Netze_und_Kommunikation/NET_3_2_Firewall_Edition_2023.pdf?__blob=publicationFile>
- OpenBSD PF User’s Guide, <https://www.openbsd.org/faq/pf/>
- BSI: IT-Grundschutz-Kompendium, edition 2023 (in German), module NET.1.1, requirements A5, A6, A10, A11, A21, A23 and A36, location as in source 1
- BSI: Grundschutz++, catalog, practice ARCH.2 Netzdesign (network design, in German), <https://www.bsi.bund.de/dok/grundschutz-plus-plus>
- ASD (Australian Signals Directorate): Network segmentation and segregation, Anti-patterns, <https://www.cyber.gov.au/business-government/protecting-devices-systems/hardening-systems-applications/network-hardening/network-segmentation-and-segregation-anti-patterns>
- BSI: IT-Grundschutz-Kompendium, edition 2023 (in German), module IND.1 Prozessleit- und Automatisierungstechnik (process control and automation technology), requirements A5 and A9, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
- Solarserver: Vernetzte Steuerungssysteme, BSI fordert gesicherte Zugänge (networked control systems, BSI calls for secured access, in German), October 14, 2026, <https://www.solarserver.de/2026/10/14/vernetzte-steuerungssysteme-bsi-nennt-schutzmassnahmen/>
