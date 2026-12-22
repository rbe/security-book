# Anweisungen aus dem Gespräch

Wortlaut der Eingaben, mit denen das Buch entstanden ist. Antworten auf Rückfragen sind als Stichpunkte zusammengefasst.

1. Mit dem Skill `write-prompt`:

   > Create a IT Security book by explaining important phrases, provide a glossary, explain security tools (analyzing, monitoring, simulating attacks to prove own network security), firewalls (concepts, planning, setting up and administering, command line). Command line, for Linux, Windows, macOS. Take great authors like Bruce Schneier, [Der OPNsense-Praktiker] – Markus Stubbig, [Hacking & Security] – Michael Kofler u. a., ... into account. Target language: german.

2. Antworten auf Rückfragen (zusammengefasst):
   - Zielgruppe: Administratoren und technisch versierte Leser in Hochschulen, kleinen Firmen und Heimlaboren
   - Markdown, eine Datei je Kapitel, zunächst etwa 100 Seiten
   - Zuerst private Nutzung, später vielleicht Veröffentlichung
   - Hauptbeispiel OpenBSD pf

   > Use diagrams (SVG) to support understanding of topics.

3. > Include tools like nmap, concepts and advisories of OWASP. OpenBSD pf User Guide: https://www.openbsd.org/faq/pf/.
4. > Remove constraint on number of pages
5. > Which model should execute this prompt? Fable, Opus? Shall we add "fanout subagents" to this prompt?
6. > Yes
7. > "Yes" to decision. 4: use Proxmox, Podman for virtualization. 5: add VPN, Wi-Fi. The 2,500 word limit is only soft.
8. > 1: Address as "Du" 2: Depth ok. Maybe swap chapters 3 and 2? Process and constraints first, then technical start? Extend chapter 12 (or add another one) for more complex firewall setups like securing a university network where lots of users, apps and data needs to be protected.
9. > Plan a Makefile to render this Markdown to HTML, Word .docx, LibreOffice .odt and PDF. I will supply a GitHub repo later. Continue with next chapter.
10. > Continue with all chapters
11. > Did you include: BSI IT-Grundschutz-Kompendium, BSI Pentest / Webtest, BSI C5. I created a repository: GitHub rbe/security-book. Add any resources to it, prompts also.
12. > Yes, I meant Grundschutz++. Is the following contained in the book? TLS client certificates; Yubikey; GPG; IT-Security und Datenschutz: Schutzbedarf, Schutzziele, Schutzklassen; Datenschutz: DSK, DSFA; EU DSGVO, BDSG
13. Zustimmung zum Vorschlag, alle Themen zu ergänzen (Kapitel 1 und 5 erweitern, neues Kapitel 3 zum Datenschutz):

    > 1: yes, 2: push as is
