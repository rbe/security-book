## Goal
The book teaches IT security in German. Its readers are administrators and
technically skilled people in universities, small companies and home labs.
After reading it, they can plan, secure and test their own network.
The plan from this prompt fixes the chapters and their order before any chapter
is written.

## Situation
The book is for private use first and may be published later.
The main firewall example is pf on OpenBSD. The other systems are Linux, Windows
and macOS.
The hard part is the breadth: the book covers many topics and several operating
systems, and every command must work. Tools, versions and laws also change.
Readers know basic networking (IP address, port, router) but have no security
training.
The decisions below are already made. Do not reopen them.

## Task
Write the plan in German to `00-buchplan.md`. Do not write chapters and do not
draw diagrams yet.

1. Chapter plan: for each of the 21 chapters below, give the file name, title,
   learning goal, contents, prerequisites, practical exercise, diagrams (what
   each one shows and why it helps) and estimated page count (1 page = about 300
   words). The estimate is for information and is not a limit.
2. A table: required item -> chapter.
3. The decisions, one line each.
4. The glossary terms per chapter with their English equivalent, and the tools
   (group, purpose, systems, licence, chapter).

## Material
The chapters, in this order. Contents, figures and exercises are in
`kapitel/01-*.md` to `kapitel/20-*.md` and `04-glossar.md` (chapter 21):

| No. | Folder | Title |
|---|---|---|
| 1 | `01-sicherheit-als-prozess` | Sicherheit als Prozess |
| 2 | `02-recht-und-labor` | Recht, Erlaubnis und Labor |
| 3 | `03-datenschutz` | Datenschutz und IT-Sicherheit |
| 4 | `04-netzwerk-und-kommandozeile` | Netzwerk und Kommandozeile |
| 5 | `05-kryptografie` | Kryptografie verstehen und anwenden |
| 6 | `06-netzverkehr-analysieren` | Netzverkehr analysieren |
| 7 | `07-nmap` | Das eigene Netz mit nmap prüfen |
| 8 | `08-firewalls-planen` | Firewalls verstehen und planen |
| 9 | `09-pf-einrichten` | pf auf OpenBSD einrichten |
| 10 | `10-pf-betreiben` | pf betreiben |
| 11 | `11-vpn` | VPN einrichten und betreiben |
| 12 | `12-wlan` | WLAN absichern |
| 13 | `13-host-firewalls` | Firewalls auf Linux, Windows und macOS |
| 14 | `14-hochschulnetz` | Große Netze absichern am Beispiel einer Hochschule |
| 15 | `15-systeme-haerten` | Systeme härten |
| 16 | `16-ueberwachen` | Überwachen und erkennen |
| 17 | `17-schwachstellen` | Schwachstellen und Warnmeldungen |
| 18 | `18-owasp` | Webanwendungen und OWASP |
| 19 | `19-angriffe-simulieren` | Angriffe im Labor simulieren |
| 20 | `20-reagieren` | Reagieren und verbessern |
| 21 | `21-glossar` | Glossar |

The way through the book: understand (1 to 5), see (6 and 7), protect (8 to 15),
then monitor, test and respond (16 to 20).

Decisions:
1. No page limit. A topic gets the space it needs to reach its learning goal.
2. The reader is addressed as "du".
3. Process, law and data protection come before technology.
4. The lab runs on Proxmox VE (virtual machines) and Podman (containers).
5. VPN and Wi-Fi each get a chapter. Cloud setup and mobile devices stay out.
6. A university network gets its own chapter (14), because many users, apps and
   data need protection there.
7. Vulnerability advisories (CVE, OpenBSD errata, BSI) get their own chapter (17).
8. "BSI IT-Grundschutz" means Grundschutz++. The old Kompendium appears only as
   context, and as the source of rules that name its module numbers.
9. Data protection gets its own chapter (3). DSK means Datenschutzkonferenz. The
   chapter also shows a joint risk analysis of data protection and IT security.
10. Chapter 5 covers TLS client certificates, GPG and YubiKey.
11. Chapter 1 covers Schutzziele, Schutzbedarf and Schutzklassen (DIN 66399).
12. The BSI guides appear where a reader needs them: IS-Penetrationstest in
    chapter 2, IS-Webcheck and C5 in chapter 18.
13. pf on macOS appears only in comparison; `socketfilterfw` comes first.
14. Chapter 19 contains no step-by-step instructions for breaking in.

Required contents:
- Important security terms, explained in the text, and a glossary
- Security tools for analysis, for monitoring, and for simulating attacks to
  test the security of one's own network
- nmap: host discovery, port scans, service and version detection, the Nmap
  Scripting Engine, and checking one's own firewall rules from outside
- OWASP: what it is, all ten categories of the Top 10:2025, and its
  recommendations for prevention and testing
- Firewalls: concepts, planning, setup, administration, command line,
  with OpenBSD pf as the main example
- VPN, Wi-Fi, and a large network with many user groups
- Data protection: DSGVO with Art. 9 and 10, BDSG, DSK, DSFA, TOM, deletion concept,
  rights of the data subjects, and one risk analysis for both views in a project
- Command line for Linux, Windows and macOS
- SVG diagrams that support understanding

Primary sources (they decide on syntax, versions and category names):
- OpenBSD PF User's Guide: https://www.openbsd.org/faq/pf/
- OpenBSD manual pages: https://man.openbsd.org
- Nmap Reference Guide: https://nmap.org/book/man.html
- OWASP Top 10:2025: https://top10.owasp.org/2025/
- OWASP Web Security Testing Guide, ASVS 5.0.0 and Cheat Sheet Series
- BSI publications: https://www.bsi.bund.de
- German law: https://www.gesetze-im-internet.de
- The sources named in each chapter prompt

Books for orientation (topics and teaching approach only):
- Peter N. M. Hansteen: The Book of PF. 4th edition, No Starch Press, 2026,
  ISBN 978-1-7185-0470-7.
- Markus Stubbig: Der OPNsense-Praktiker. 5th edition, BoD, 2025,
  ISBN 978-3-7693-7849-8.
- Michael Kofler et al.: Hacking & Security. 4th edition, Rheinwerk, 2025,
  ISBN 978-3-367-10934-0.
- Bruce Schneier: Secrets and Lies. 15th Anniversary Edition, Wiley, 2015,
  ISBN 978-1-119-09243-8.

missing: excerpts from the books (they guide only the topics and the approach)

Reference versions of the first edition (December 2026): OpenBSD 8.0, Proxmox VE
9.3, Debian 13, Windows 11 (25H2), Windows Server 2025, macOS 26.

## Done when
1. The plan has all 21 chapters in the order above, each with all eight details.
2. Every required item is assigned to at least one chapter, shown in the table.
3. No chapter needs knowledge that only a later chapter explains.
4. The tool list covers analysis, monitoring and attack simulation.
5. Every one of the 14 decisions is visible in the plan.

## Good example
<example>
### Kapitel 8: Firewalls verstehen und planen
- Datei: chapters/08-firewalls-planen/content/08-firewalls-planen.md
- Lernziel: Der Leser kann für ein Netz mit drei Zonen eine Regelmatrix
  erstellen und jede Regel begründen.
- Inhalte: Paketfilter, Zustandsverfolgung, Default Deny, Zonen und DMZ, NAT ist
  kein Schutzkonzept, IPv6, Regelmatrix, Dokumentation
- Voraussetzungen: Kapitel 1, 4, 7
- Übung: Regelmatrix für LAN, Gastnetz und DMZ erstellen und für jede Zelle den
  erwarteten nmap-Zustand eintragen
- Diagramme: zonen.svg zeigt Zonen und erlaubte Richtungen, weil die Matrix die
  Wege nicht sichtbar macht
- Umfang: 18 Seiten
</example>

Not like this: "Kapitel 8: Firewalls. Der Leser lernt alles Wichtige über
Firewalls. Diagramm: Firewall."

## Rules
- If you cannot open a primary source, mark the item with [PRÜFEN], because
  commands, versions and laws from memory may be outdated.
- Use the books only for choosing topics and for the teaching approach. Write
  your own structure, wording and examples, because the books are protected by
  copyright.
- Attribute a statement to an author only if you have the source, because
  invented quotes would damage the book's credibility.
- Plan a diagram only where it explains something that text explains less well
  (paths, zones, sequences, layers), because decoration distracts the reader.
- Plan every scan and attack simulation for the isolated lab, because testing
  other people's systems can be a criminal offence.
- Follow every attack with detection and defence.
- Name the operating system for every pf example, because pf on OpenBSD differs
  from pf on FreeBSD and macOS.
- Explain OWASP content in your own words and name the document and version, because
  the lists change between editions. Write "ZAP", not "OWASP ZAP", because it left
  OWASP in 2023.
- Use the common German term and give the English one at first mention, because tools
  and documentation are mostly in English.

## Questions and uncertainty
If something is unclear and a wrong guess would waste the work, ask me first.
If you do not know something, say "I don't know". Do not guess.

## Report
At the end, tell me:
- what you produced, and where
- how you checked it, and the result of the check
- what you did not check, and what you only assume
