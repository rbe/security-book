## Goal
The book teaches IT security in German. [ASSUMPTION] Its readers are
administrators and technically skilled people in small companies or home labs.
They use it to plan, secure, monitor and test their own network.
I use the plan from this prompt to decide on the chapters, their order and
their length before any chapter is written.

## Situation
The book covers concepts, tools and practice on three operating systems.
The hard part is the balance: beginners need clear terms, while administrators
need commands that work. Tools, versions and command options also change quickly.
[ASSUMPTION] Readers know basic networking (IP address, port, router) but have
no security training. [ASSUMPTION] The book may be published.

## Task
Make a plan for this book. Do not start writing the book yet.
Write the plan in German, in Markdown, with at most 2,500 words.
[ASSUMPTION] The finished book has about 300 pages.

1. Chapter plan: for each chapter, give the title, learning goal, contents,
   prerequisites, practical exercise and estimated page count.
2. Two lists: the glossary terms (only the terms, each with its chapter), and
   the tools (purpose, operating systems, licence, chapter).
3. Open decisions: at most 5 points I must decide, each with your
   recommendation and one sentence of reasoning.

## Material
Required contents:
- Important security terms, explained in the text
- A glossary
- Security tools for analysis, for monitoring, and for simulating attacks to
  test the security of one's own network
- Firewalls: concepts, planning, setup, administration, command line
- Command line for Linux, Windows and macOS

Books for orientation:
- Markus Stubbig: Der OPNsense-Praktiker. Enterprise-Firewalls mit Open Source.
  5th edition, BoD, 2025, ISBN 978-3-7693-7849-8.
  Orientation for: firewall practice and lab experiments.
- Michael Kofler et al.: Hacking & Security. Das umfassende Handbuch.
  4th edition, Rheinwerk, 2025, ISBN 978-3-367-10934-0.
  Orientation for: tools, penetration testing, hardening, intrusion detection.
- Bruce Schneier: Secrets and Lies. [ASSUMPTION: this title]
  Orientation for: security as a process, thinking in risks and trade-offs.

missing: excerpts or my own notes from these books
missing: other authors I want to include

## Done when
1. Every item under "Required contents" is assigned to at least one chapter.
   Show this in a table: required item -> chapter.
2. Every chapter has all six details named in Task 1.
3. No chapter needs knowledge that only a later chapter explains.
4. The page counts add up to 270 to 330 pages. Show the sum.
5. The glossary list has at least 80 terms, and the tool list covers analysis,
   monitoring and attack simulation with at least 3 tools each.
6. The firewall part covers concepts, planning, setup, administration and
   command line, and names the command-line tools for Linux, Windows and macOS.
7. The plan has at most 2,500 words, not counting the two lists.

## Good example
The features that matter: a learning goal that can be tested, concrete contents,
and an exercise with a visible result. The topic is only an illustration.

<example>
### Kapitel 7: Firewall-Regeln planen
- Lernziel: Der Leser kann für ein Netz mit drei Zonen eine Regelmatrix
  erstellen und jede Regel begründen.
- Inhalte: Default Deny, Zonen, Zustandsverfolgung, Reihenfolge der Regeln,
  Dokumentation
- Voraussetzungen: Kapitel 3 (Ports und Protokolle)
- Übung: Regelmatrix für LAN, Gastnetz und DMZ erstellen und mit einem
  Portscan im eigenen Labor prüfen
- Umfang: 18 Seiten
</example>

Not like this: "Kapitel 7: Firewalls. Der Leser lernt alles Wichtige über
Firewalls."

## Rules
- Use the books only for choosing topics and for the teaching approach. Write
  your own structure, wording and examples, because the books are protected by
  copyright.
- Attribute a statement or quote to an author only if it is in the material
  above, because invented quotes would damage the book's credibility.
- Plan every attack simulation for an isolated lab or for systems the reader
  owns or has written permission to test, because testing other people's systems
  can be a criminal offence. Put the chapter on law and permission before the
  first attack exercise.
- Follow every attack simulation with detection and defence, because the book
  is meant to help readers protect their own network.
- Mark each tool or command whose current version or syntax must be checked
  with [PRÜFEN], because outdated commands do not work for the reader.
- Use the common German term and give the English one at first mention, because
  tools and documentation are mostly in English.
- You may decide the chapter order and the choice of tools alone. Ask for my
  approval before you drop a required item or change the length of the book.

## Questions and uncertainty
If something is unclear and a wrong guess would waste the work, ask me first.
If you do not know something, say "I don't know". Do not guess.

## Report
At the end, tell me:
- what you changed or produced, and where
- how you checked it, and the result of the check
- what you did not check, and what you only assume
