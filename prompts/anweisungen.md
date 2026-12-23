# Anweisungen aus dem Gespräch

Wortlaut der Eingaben, mit denen das Buch entstanden ist, in ihrer Reihenfolge. Zitate stehen eingerückt. Wo etwas zusammengefasst oder nur auf einer Karte ausgewählt wurde, steht das dabei. Alle Eingaben stammen vom 22. und 23. Dezember 2026.

Das Vorgehen dahinter: Aus den Eingaben entstanden Prompts, aus den Prompts das Buch. Zum Nachbauen dient der Ordner `nachbau/`, nicht diese Liste.

1. Mit dem Skill `write-prompt`:

   > Create a IT Security book by explaining important phrases, provide a glossary, explain security tools (analyzing, monitoring, simulating attacks to prove own network security), firewalls (concepts, planning, setting up and administering, command line). Command line, for Linux, Windows, macOS. Take great authors like Bruce Schneier, [Der OPNsense-Praktiker] – Markus Stubbig, [Hacking & Security] – Michael Kofler u. a., ... into account. Target language: german.

2. Antworten auf die Rückfragen zur ersten Fassung (`buchplan-prompt-v1.md`). Daraus entstand Fassung 2:

   > 1. Goal: Who is the book for, and what should they be able to do afterwards? admins and technically skilled readers in universities, small companies or home labs, who should be able to plan, secure and test their own network.
   > 2. Done when: What check says the plan is finished? the criteria 1-3,5-7 in the prompt. 4: see no. 3 here, around 100 pages.
   > 3. Task: How long should the book be, and in what format? Start with a concise ~100 pages, in Markdown with one file per chapter.
   > 4. Material: Do you own the books, or have notes or excerpts from them? no excerpts, so the books guide only topics and approach. I took the details of the two linked books from Thalia. Check the Schneier title.
   > 5. Situation and rules: Is it for private use or publication, and which firewall is the main example? private use first, maybe publication later. OpenBSD pf as the main example.
   >
   > Use diagrams (SVG) to support understanding of topics.

3. Ergebnis ist Fassung 3:

   > Include tools like nmap, concepts and advisories of OWASP. OpenBSD pf User Guide: https://www.openbsd.org/faq/pf/.
4. Ergebnis ist Fassung 4:

   > Remove constraint on number of pages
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
14. Nachdem der Zugang zum Repository eingerichtet war:

    > GitHub connected
15. > Let's resolve the remaining open marks, ask questions if needed
16. Auswahl auf Karten zu den offenen Markierungen (Wortlaut der gewählten Antworten):
    - Markierungen an den Quellen und im Labor prüfen: „Yes, check them“
    - YubiKey: „No YubiKey“
    - Kapitel zum Datenschutz: „Yes, say openly it is unreviewed“
17. Auswahl auf einer Karte, ob die Befehle für Windows und macOS auf Testrechnern von GitHub laufen dürfen: „Yes, push the temporary workflow“
18. > Reorganize repo structure: use subdirs for content, images, per chapter.
    > Scripts in english only.
    >
    > Write chapter 19.
19. Dazu die Klarstellung:

    > Per chapter means: any content, images, scripts should be organised together
20. Auswahl auf einer Karte. Angeboten wurde:

    > Shall I read the whole book through as an editor next?
    >
    > The 21 chapters were written and corrected in several rounds, and chapters were added and renumbered along the way. I would check consistency, repetition, terms, cross-references and whether each chapter builds on the ones before it.

    Gewählt wurde „Yes, edit the whole book“ mit der Erläuterung: „I fix clear errors in a pull request and list larger changes for you to decide.“
21. > I want to to be able to reproduce this book by prompting: make sure all prompts are updated in repo (dir `prompts/`), including the last one, put the review prompt in.
22. Auswahl auf einer Karte: Alle fünf größeren Änderungen aus dem Lektorat werden umgesetzt (Regelwerk in Kapitel 14, Alarme, ein Rechner mit Browser, Schutz der E-Mail, gemeinsame Laufwerke). Der Wortlaut steht hier sinngemäß.
