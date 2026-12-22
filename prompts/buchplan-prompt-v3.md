## Goal
The book teaches IT security in German. Its readers are administrators and
technically skilled people in universities, small companies and home labs.
After reading it, they can plan, secure and test their own network.
I use the plan from this prompt to decide on the chapters, their order and
their length before any chapter is written.

## Situation
The book is for private use first and may be published later.
The main firewall example is pf on OpenBSD.
The hard part is the length: many topics must fit into about 100 pages, and the
commands must still work. Tools, versions and options also change quickly.
[ASSUMPTION] Readers know basic networking (IP address, port, router) but have
no security training.
[ASSUMPTION] Network security is the focus. Web application security (OWASP)
gets one chapter of about 10 pages.

## Task
Make a plan for this book. Do not start writing the book yet, and do not draw
the diagrams yet.
Write the plan in German, in Markdown, with at most 2,500 words.
The finished book has about 100 pages including the glossary (1 page = about
300 words), in Markdown, one file per chapter. Diagrams are separate SVG files
that the chapters link to.

1. Chapter plan: for each chapter, give the file name, title, learning goal,
   contents, prerequisites, practical exercise, diagrams (what each one shows
   and why it helps) and estimated page count.
2. Two lists: the glossary terms (only the terms, each with its chapter), and
   the tools (purpose, operating systems, licence, chapter).
3. Open decisions: at most 5 points I must decide, each with your
   recommendation and one sentence of reasoning. Include which topics the book
   treats only briefly because of the length, and whether the book needs a
   short section on vulnerability advisories (for example CVE entries, OpenBSD
   errata, BSI warnings).

## Material
Required contents:
- Important security terms, explained in the text
- A glossary
- Security tools for analysis, for monitoring, and for simulating attacks to
  test the security of one's own network
- nmap: host discovery, port scans, service and version detection, the Nmap
  Scripting Engine, and checking one's own firewall rules from outside
- OWASP: what OWASP is, the Top 10 risks, and OWASP's recommendations for
  prevention and testing
- Firewalls: concepts, planning, setup, administration, command line,
  with OpenBSD pf as the main example
- Command line for Linux, Windows and macOS
- SVG diagrams that support understanding

Primary sources (they decide on syntax, versions and category names):
- OpenBSD PF User's Guide: https://www.openbsd.org/faq/pf/
  Written for the current OpenBSD release.
- Nmap Reference Guide: https://nmap.org/book/man.html
- Nmap, legal issues of port scanning: https://nmap.org/book/legal-issues.html
- OWASP Top 10:2025: https://owasp.org/Top10/2025/
- OWASP Cheat Sheet Series (prevention): https://cheatsheetseries.owasp.org/
- OWASP Web Security Testing Guide (testing):
  https://owasp.org/www-project-web-security-testing-guide/
- OWASP ASVS 5.0.0 (requirements to check against):
  https://github.com/OWASP/ASVS

Books for orientation:
- Peter N. M. Hansteen: The Book of PF. A No-Nonsense Guide to the OpenBSD
  Firewall. 4th edition, No Starch Press, 2026, ISBN 978-1-7185-0470-7.
  Orientation for: pf in practice.
- Markus Stubbig: Der OPNsense-Praktiker. Enterprise-Firewalls mit Open Source.
  5th edition, BoD, 2025, ISBN 978-3-7693-7849-8.
  Orientation for: teaching firewalls through lab experiments.
- Michael Kofler et al.: Hacking & Security. Das umfassende Handbuch.
  4th edition, Rheinwerk, 2025, ISBN 978-3-367-10934-0.
  Orientation for: tools, penetration testing, hardening, intrusion detection.
- Bruce Schneier: Secrets and Lies. Digital Security in a Networked World.
  15th Anniversary Edition, Wiley, 2015, ISBN 978-1-119-09243-8.
  Orientation for: security as a process, thinking in risks and trade-offs.

missing: excerpts from the books (I have none; they guide only the topics and
the approach)

## Done when
1. Every item under "Required contents" is assigned to at least one chapter.
   Show this in a table: required item -> chapter.
2. Every chapter has all eight details named in Task 1.
3. No chapter needs knowledge that only a later chapter explains.
4. The page counts, including the glossary, add up to 90 to 110 pages.
   Show the sum.
5. The glossary list has at least 80 terms, and the tool list covers analysis,
   monitoring and attack simulation with at least 3 tools each.
6. The firewall part covers concepts, planning, setup, administration and
   command line with OpenBSD pf, and names the command-line firewall tools for
   Linux, Windows and macOS.
7. The plan has at most 2,500 words, not counting the two lists.
8. At least one exercise uses nmap to check a pf rule set, and the plan names
   the chapter that covers all ten categories of the OWASP Top 10:2025.

## Good example
The features that matter: a learning goal that can be tested, concrete contents,
an exercise with a visible result, and a diagram with a clear purpose. The topic
and the numbers are only an illustration.

<example>
### Kapitel 5: Firewall-Regeln planen
- Datei: 05-firewall-regeln-planen.md
- Lernziel: Der Leser kann für ein Netz mit drei Zonen eine Regelmatrix
  erstellen und jede Regel begründen.
- Inhalte: Default Deny, Zonen, Zustandsverfolgung, Auswertungsreihenfolge in
  pf (letzte passende Regel gilt, Ausnahme: quick), Dokumentation
- Voraussetzungen: Kapitel 2 (Ports und Protokolle), Kapitel 4 (nmap)
- Übung: Regelmatrix für LAN, Gastnetz und DMZ erstellen, als pf.conf umsetzen
  und mit nmap aus jeder Zone prüfen, ob nur die erlaubten Ports offen sind
- Diagramme: 05-zonen.svg zeigt die drei Zonen und die erlaubten
  Verbindungsrichtungen, weil die Matrix allein die Wege nicht sichtbar macht
- Umfang: 9 Seiten
</example>

Not like this: "Kapitel 5: Firewalls. Der Leser lernt alles Wichtige über
Firewalls. Diagramm: Firewall."

## Rules
- Take pf syntax, nmap options and OWASP category names from the primary
  sources. If you cannot open a source, mark the item with [PRÜFEN], because
  commands and lists from memory may be outdated.
- Mark every other tool or command whose current version or syntax must be
  checked with [PRÜFEN], because outdated commands do not work for the reader.
- Use the books only for choosing topics and for the teaching approach. Write
  your own structure, wording, examples and diagrams, because the books are
  protected by copyright and this book may be published.
- Explain OWASP content in your own words and name the document and version,
  because the lists change between editions.
- List ZAP as "ZAP", not as "OWASP ZAP", because it left OWASP in 2023.
- Attribute a statement or quote to an author only if it is in the material
  above, because invented quotes would damage the book's credibility.
- Name the operating system for every pf example, because pf on OpenBSD differs
  from pf on FreeBSD and macOS.
- Plan a diagram only where it explains something that text explains less well
  (paths, zones, sequences, layers), because decoration costs space.
- Plan every scan and attack simulation for an isolated lab or for systems the
  reader owns or has written permission to test, because testing other people's
  systems can be a criminal offence. This includes university networks. Put the
  section on law and permission before the first nmap exercise.
- Follow every attack simulation with detection and defence, because the book
  is meant to help readers protect their own network.
- Use the common German term and give the English one at first mention, because
  tools and documentation are mostly in English.
- You may decide the chapter order and the choice of tools alone. Ask for my
  approval before you drop a required item or go beyond 110 pages.

## Questions and uncertainty
If something is unclear and a wrong guess would waste the work, ask me first.
If you do not know something, say "I don't know". Do not guess.

## Report
At the end, tell me:
- what you changed or produced, and where
- how you checked it, and the result of the check
- what you did not check, and what you only assume
