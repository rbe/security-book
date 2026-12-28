# Prompt for the whole book

Part A holds what every step needs. Read Part A and the section of your step, not the
rest. A chapter writer reads Part A, step 3 and one file from `chapters/`.

| Step | Result |
|---|---|
| 1 | `prompts/plan.md` |
| 2 | folders, Makefile, container image, pandoc filter, tools for figures and glossary |
| 3 | chapters @nothing-to-steal to @responding, each from `chapters/LABEL.md` |
| 4 | chapter @glossary, the glossary |
| 5 | checked commands and sources, no open marks |
| 6 | a book read from start to end, and a list of larger changes |

# Part A: for every step

## Goal
The book teaches IT security in German. Part I is for everybody who uses a computer, a phone and
Wi-Fi. The readers of parts II and III are administrators and technically skilled people in
universities, small companies and home labs. They know basic networking (IP address, port,
router) but have no security training. After reading it,
they can plan, secure and test their own network. Each chapter brings them to a goal
they can test: they can do something new, and they can prove that it works.

The book is for private use first and may be published later. The hard part is the
breadth: many topics and several operating systems, every command must work, and tools,
versions and laws change.

## Decisions
They are made. Do not reopen them. What concerns one chapter is in its file.

1. No page limit. A topic gets the space it needs to reach its learning goal.
2. The reader is addressed as "du".
3. Process, law and data protection come before technology, once per part.
4. pf on OpenBSD is the main firewall example. Linux, Windows and macOS follow.
5. The lab runs on Proxmox VE (virtual machines) and Podman (containers).
6. Three parts for three readers: beginners, people who look after a small office on the side, and
   administrators. Phones and cloud services are part of the book, and so are
   servers rented at a cloud provider, in one short chapter.
7. "BSI IT-Grundschutz" means Grundschutz++. The old Kompendium appears only as
   context, and as the source of rules that name its module numbers.
8. DSK means Datenschutzkonferenz.
9. The book contains no step-by-step instructions for breaking in.

## Chapters
| Label | Title |
|---|---|
| | **Teil I: Sicher im Alltag** |
| `nothing-to-steal` | Bei mir ist doch nichts zu holen |
| `one-password` | Ein Passwort für alles |
| `urgent-mail` | Die Mail, die es eilig hat |
| `your-computer` | Dein Rechner |
| `your-phone` | Dein Telefon |
| `pinboard` | Das Passwort an der Pinnwand |
| `photos-gone` | Der Tag, an dem die Fotos weg sind |
| `what-others-know` | Was andere über dich wissen |
| `it-happened` | Jetzt ist es passiert |
| | **Teil II: Das kleine Büro** |
| `risks` | Risiken einschätzen |
| `permission` | Was du testen darfst |
| `data-protection` | Datenschutz im Büro |
| `network-and-command-line` | Netzwerk und Kommandozeile |
| `cryptography` | Kryptografie verstehen und anwenden |
| `common-attacks` | Häufige Angriffe verstehen |
| `nmap` | Was ist in meinem Netz? Bestandsaufnahme mit nmap |
| `wifi` | WLAN und Router im Büro |
| `host-firewalls` | Die Firewall auf jedem Rechner |
| `workplaces` | Arbeitsplätze, E-Mail und Konten |
| `visitors-and-providers` | Besuch, Schlüssel und Dienstleister |
| `office-backup` | Datensicherung im kleinen Büro |
| `office-cloud` | Das Büro in der Cloud |
| `emergency` | Wo anfangen, und was im Notfall |
| | **Teil III: Netze und Server** |
| `requirements` | Vorgaben für größere Vorhaben |
| `lab` | Das Labor |
| `keys-and-certificates` | Schlüssel und Zertifikate im Betrieb |
| `traffic-analysis` | Netzverkehr analysieren |
| `planning-firewalls` | Firewalls verstehen und planen |
| `setting-up-pf` | pf auf OpenBSD einrichten |
| `running-pf` | pf betreiben |
| `vpn` | VPN einrichten und betreiben |
| `university-network` | Große Netze absichern am Beispiel einer Hochschule |
| `hardening-servers` | Server härten |
| `confining-services` | Dienste und Container einsperren |
| `own-scripts` | Eigene Skripte, die nichts verraten |
| `kubernetes` | Kubernetes: viele Container, ein Cluster |
| `rented-servers` | Gemietete Server in der Cloud |
| `server-backup` | Datensicherung, die niemand löschen kann |
| `central-login` | Zentrale Anmeldung und Administratorkonten |
| `monitoring` | Überwachen und erkennen |
| `vulnerabilities` | Schwachstellen und Warnmeldungen |
| `owasp` | Webanwendungen und OWASP |
| `untrusted-input` | Fremde Eingaben und Cookies |
| `web-proxy` | Der Webproxy als Türsteher |
| `online-shop` | Ein Shop, der seine Kunden nicht kennt |
| `simulating-attacks` | Angriffe im Labor simulieren |
| `responding` | Reagieren und verbessern |
| `glossary` | Glossar |

Part I stands on its own. Parts II and III each open with what comes before technology: risks,
permission and data protection in part II, formal requirements and the lab in part III. The lab
is needed only in part III. Part II works with the reader's own computer, phone and network; its
examples use the office network below. The way through part II: understand (up to
`common-attacks`), see (`nmap`), protect (`wifi` to
`office-cloud`), and be ready for the bad day (`emergency`). Part III repeats it
with the lab: see (`traffic-analysis`), protect (`planning-firewalls` to
`central-login`), then monitor, test and respond.

The label is also the name of the chapter's file in `chapters/` and of its folder: the
text is `chapters/LABEL/content/LABEL.md`.

## Numbers are labels
No file holds the number of a chapter, section or figure. The build counts them.
- `chapters/order.txt` lists the labels in reading order. A line that starts with `#` opens a
  part, for example `# Teil II: Das kleine Büro`. To move a chapter, move its line. Afterwards
  run `make diagrams`, because two figures show chapter numbers; `make check` reminds you.
- "Kapitel @wifi" becomes "Kapitel N". The label of a chapter is the name of its folder.
- "Abschnitt @separating-what-comes-behind-it" becomes "Abschnitt N.M". Every section before the
  exercise names its label, which is in English: `## Dahinter trennen {#separating-what-comes-behind-it}`.
  From the exercise on, only a section that the text refers to has one.
- "Abbildung @wifi-zones" becomes the number of the figure `wifi-zones.svg`.
- In tables with a column "Kapitel" or "Abschnitt", the label stands alone: `@wifi`.
- The build stops at a label that does not exist or fits several places.
- Chapter and section numbers in other people's documents stay as they are.

The files in `prompts/`, the plan included, use the same labels.

## Rules for the whole book
**Evidence**
- Take syntax, versions, numbers and legal statements from the original sources named in
  the chapter file. Open each source again and check whether there is a newer version. An
  article about a source is not enough, because it is often older than the source.
- Where you cannot check something, write `[PRÜFEN: what and where]` in the text, because
  a visible gap is better than a confident mistake.
- Do not state in the text that something was run, unless you ran it. The box "Zum Stand"
  says what ran on which version, what was checked only for syntax or against a manual,
  and what was not checked. If you read only a description of a standard, say so.
- If a test fails, correct the text, then repeat the whole test. If a correction changes a
  command, run it again or say that it was not run.
- Attribute a statement to an author only if you have the source, because invented quotes
  would damage the book's credibility.

**Safety and law**
- Every attack happens only in the isolated lab. Scans happen in the lab or in the reader's own
  network with the permission from chapter @permission, because testing other people's systems can
  be a criminal offence.
- Explain each attack from the defender's side: how to notice it, what protects, how to
  prove the protection.
- Say in legal parts that they are no legal advice.

**Wording**
- Use your own structure, words, examples and diagrams, because books and standards are
  protected by copyright. Name the licence where you use an open catalogue.
- Beside every pf example stands a box "Dasselbe mit nftables" with the same rule numbers, for
  Debian and Alpine. pf stays the main text.
- Name the operating system for every pf example, because pf on OpenBSD differs from pf on
  FreeBSD and macOS.
- Names of technical terms follow the next section.

**Files**
- Everything of a chapter (content, images, scripts, tests) lies in its folder.
- File names, folders, comments and messages in scripts and in the Makefile are in
  English, and so are the labels of chapters, sections and figures. The book's own words stay German.
- Change generated files at their source: figures in `diagrams.py`, chapter @glossary in
  `glossary.txt`, `intro.md` or `self-test.md`.
- Change a term everywhere: text, figures, glossary, plan.
- Keep keys, passwords of real accounts, addresses of real systems and test workflows out of the
  repository. A test makes its own keys while it runs.

## The idea that runs through the book
A measure without proof is a hope. Every measure ends with a proof (*Nachweis*), the
expected result is written down before the test, and every test that should fail has a
counter-check (*Gegenprobe*) that should succeed.

## Rules for part I
- The reader uses a computer, a phone and Wi-Fi at home and has never opened a command line.
- No command line, no lab, and no technical term that the reader does not need to find a menu.
  English names appear only for such terms.
- The story is seen through Mira, a colleague in the planning office who is not responsible for
  IT. Jonas appears only at the edge. Mira's family: Tante Helga, 74, and the niece Lena, 14. The
  chapters tell one story in reading order, and each "Ausblick" leads to the next scene.
- One idea per section, everyday comparisons, dry humour.
- No long menu paths, because every maker names its menus differently. Give the words to look for.
- A chapter is short: one evening, exercise included.
- The proof needs only what a household has: a second phone, a private window, a relative.
- Every step that can lock the reader out comes with a way back.
- Take advice from the BSI, the police and the Verbraucherzentrale.

## People and places
- An invented planning office (*Planungsbüro*) with twelve staff. Jonas looks after its IT
  on the side. *Die Chefin* decides and pays. An external service provider looked after
  the firewall until the opening scene of chapter @planning-firewalls.
- The case study is the Akira attack on the Berliner Hochschule für Technik in February
  2024, from its public post-mortem report:
  <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf>. It is told in chapter @university-network
  and used again in @common-attacks, @hardening-servers, @central-login, @monitoring and @simulating-attacks.

## The office network (used in part II)
192.168.10.0/24 behind the router `.1`: the office server `.10` (Linux, SSH and Samba), the NAS
`.11` (it fetches the backup from the server), Jonas `.20`, Mira `.21`, the printer `.50`. The guest network of the router is
192.168.20.0/24. Outputs for part II come from a copy of this network in Linux network
namespaces. Everything a chapter of part II asks of the reader must work at home or in a small
office, without the lab.

## The lab (built in chapter @lab, used everywhere in part III)
| Machine | Role | Address |
|---|---|---|
| `fw` (VM 201) | OpenBSD, 1 GB RAM, 32 GB disk | `vio0` 10.10.10.1, `vio1` 10.10.20.1, `vio2` 10.10.30.1 |
| `admin` (211) | Debian, administration, in the LAN | 10.10.10.10 |
| `gast` (221) | Debian, guest network | 10.10.20.10 |
| `web` (231) | Debian with Podman, Juice Shop on port 3000, DMZ | 10.10.30.10 |
| `buero` (212) | Debian with Xfce and Firefox, in the LAN, from chapter @central-login | 10.10.10.30 |
| `tresor` (213), `fern` (214) | backup hosts, in the LAN, from chapter @server-backup | 10.10.10.40, .41 |
| `konten` (215) | Samba domain controller for `ad.labor.example`, only in chapter @central-login | 10.10.10.5 |
| `wacht` (216) | log collector with rsyslog and OpenSMTPD, alone in its own zone (`vmbr50`, `vio3` of `fw`), from chapter @monitoring | 10.10.50.20 |
| `cluster` (217) | K3s, alone on `vmbr60` without a way out, only in chapter @kubernetes | 10.10.60.10 |
| `proxy` (232) | web proxy in both directions: nginx, OAuth2 Proxy, Dex, Coraza, ClamAV, Squid; in the DMZ, only in chapter @web-proxy | 10.10.30.20 |
| `miete` (240) | plays the rented server, sets itself up with cloud-init; at `vmbr0`, deleted after the exercise, only in chapter @rented-servers | by DHCP |

- Bridges `vmbr10` (LAN), `vmbr20` (guests) and `vmbr30` (DMZ) have no network card and no
  address on the Proxmox host. The lab has no way to the internet: tools are installed in
  the Debian template (900, `debian-vorlage`) beforehand. A tool for the machines of chapter @lab
  goes into the template in section @building-the-lab. A machine that a later chapter adds gets its own
  packages while its clone still hangs on `vmbr0`, and moves into the lab afterwards.
- The Debian interface is `ens18`. The snapshot is called "sauber".
- The log zone 10.10.50.0/24 (firewall .1) is added in chapter @monitoring. All zones deliver to it, and
  no connection starts there.
- WireGuard uses 10.10.40.0/24 (firewall .1, laptop .2) and UDP 51820. The branch office is
  10.20.10.0/24. Chapter @university-network has its own bridge and addresses.

### Reference versions and how to test
| System | Version (December 2026) | Tests |
|---|---|---|
| OpenBSD | 8.0 | `lab.sh`: pf, httpd, WireGuard, anchors, VLANs, CARP and pfsync in virtual machines, scanned with nmap from every zone |
| Proxmox VE | 9.3 | the `qm` commands, inside a virtual machine |
| Debian | 13 | `debian.sh` and `lab.sh`: everything on Linux, in a copy of the lab network |
| Windows | 11 (25H2) and Server 2025 | `windows.ps1` on GitHub's test machines. A temporary workflow is allowed; remove it afterwards |
| macOS | 26 | `macos.sh`, the same |

Every chapter whose setup can be tested has its tests in `chapters/LABEL/tests/`. Step 2 says how
they run.

## The rule matrix (planned in @planning-firewalls, built in @setting-up-pf, extended later)
| No. | From | To | Allowed |
|---|---|---|---|
| 1 | LAN | firewall | SSH |
| 2 | all | firewall | ping |
| 3 | LAN | `web` | SSH, also the backup of chapter @server-backup |
| 4 | LAN | `web` | 3000 |
| 5 | guests | `web` | 3000 |
| 6 | LAN | `gast` | SSH (exercise @exercise-your-rule-matrix) |
| 7 | guests | firewall | UDP 51820 (chapter @vpn) |
| 8 | tunnel | `web` | SSH (chapter @vpn) |
| 9 | LAN, guests, DMZ | `wacht` | TCP 514 (chapter @monitoring) |
| 10 to 13 | university zones | | chapter @university-network |
| 14 | `admin` | `wacht` | SSH (chapter @monitoring) |
| 15 | maintenance zone | `web` | SSH, only while the anchor `wartung` is loaded (chapter @vpn) |
| 20 | LAN | internet | everything, logged, for two weeks (section @from-the-lab-to-the-real-line) |
| 21, 22 | LAN | firewall | DNS, time (section @from-the-lab-to-the-real-line) |
| 23 to 25 | LAN | internet | web, mail at the provider (section @from-the-lab-to-the-real-line) |
| 26, 27 | `web` | firewall, internet | DNS, update sources (section @from-the-lab-to-the-real-line) |

Rules 20 to 27 are for a real internet line and are not part of the lab.

Everything else is blocked and logged. `pf.conf` uses `set block-policy drop`,
`block log all`, `antispoof`, the table `<gesperrt>` (later also `<rateversuche>`), rule
numbers as comments and `pass out inet`. IPv6 is blocked on purpose until section @from-the-lab-to-the-real-line. New
rules are loaded with a lifeline that restores `pf.conf.gut` after 120 seconds.

## Names of technical terms
Readers meet the English names in tools, manuals and talks with colleagues, so they must be
able to match both.
- At first mention in the text, give the German term with the English name in brackets:
  "Zustandstabelle (state table)". After that, the German term alone is enough.
- Where professionals use the English name in German too, lead with it and put the German one
  in brackets. This holds for the seven OSI layers (Application, Presentation, Session,
  Transport, Network, Data Link, Physical) and the ten OWASP categories.
- Spell out an abbreviation at first mention, or say in a few words what it stands for. If a
  later chapter explains the term, add half a sentence and the label of the chapter.
- A figure that names a technical term shows the English name too, under the German one or in
  brackets. Figures are often read without the text.
- Ordinary words (Büro, Anfrage, Leitung) get no English name.
- The English name in the text is the one in `glossary.txt`.

## Terms that must not vary
Passwort (not Kennwort), Host (not Gastgeber), Technikverwaltung (not Technikzone),
Sicherungspunkt for snapshot, Einstufung for the result of a risk rating, Zone,
Regelmatrix, Nachweistabelle, Gegenprobe, ZAP (not OWASP ZAP).
Risk levels in the DSFA example and the joint risk analysis of chapter @requirements are gering,
mittel, hoch.

## Questions and report
If something is unclear and a wrong guess would waste the work, ask me first. If you do
not know something, say "I don't know". Do not guess.

At the end of each step, tell me what you produced and where, how you checked it and with
what result, and what you did not check or only assume. Some steps ask for more.

# Step 1: the plan

Write the plan in German to `prompts/plan.md`. Do not write chapters and do not
draw diagrams yet.

1. For each chapter except @glossary: file name, title, learning goal, contents, prerequisites,
   practical exercise, diagrams (what each one shows and why it helps) and estimated page
   count (your own estimate, 1 page = about 300 words; for information, not a limit). Take the
   rest from the chapter files and from step 4.
2. A table: required item -> chapter.
3. The decisions, one line each.
4. The tools (group, purpose, systems, licence, chapter). The glossary terms stay in the chapter
   files.

Required items:
- important security terms explained in the text, and a glossary
- tools for analysis, for monitoring, and for simulating attacks on one's own network
- nmap: host discovery, port scans, service and version detection, the Nmap Scripting
  Engine, and checking one's own firewall rules from outside
- OWASP: what it is, all ten categories of the Top 10:2025, prevention and testing
- firewalls: concepts, planning, setup, administration, command line
- untrusted input: validation, output encoding, sanitization, all common kinds of injection, XSS,
  CSRF, SSRF, and cookies with their secure settings
- VPN, Wi-Fi, and a large network with many user groups
- Schutzziele, Schutzbedarf, Schutzklassen and Grundschutz++; vulnerability advisories
- the most common attacks on users and networks, each with a text and a diagram: phishing,
  ransomware, brute force, man-in-the-middle, buffer overflow, zero-day, DDoS and others
- data protection: DSGVO, BDSG, DSK, DSFA, TOM, deletion concept, rights of the data
  subjects, and one risk analysis for both views
- TLS client certificates, GPG and YubiKey
- the OSI model
- central login, administrator accounts and Windows workplaces
- shared drives, fraudulent email and accounts outside the house
- phones used for work, and private phones with office data
- outgoing traffic from the office to the internet
- backup and restore, proven by a restore: at home, in the small office, and for servers
- AI services in the office
- NIS-2, staff training, working while the IT is down, and where to start in a network that has
  grown for years
- command line for Linux, Windows and macOS
- SVG diagrams that support understanding

Books for orientation. They guide only the choice of topics and the teaching approach:
- Peter N. M. Hansteen: The Book of PF. 4th edition, No Starch Press, 2026,
  ISBN 978-1-7185-0470-7.
- Markus Stubbig: Der OPNsense-Praktiker. 5th edition, BoD, 2025, ISBN 978-3-7693-7849-8.
- Michael Kofler et al.: Hacking & Security. 4th edition, Rheinwerk, 2025,
  ISBN 978-3-367-10934-0.
- Bruce Schneier: Secrets and Lies. 15th Anniversary Edition, Wiley, 2015,
  ISBN 978-1-119-09243-8.

Good: "Lernziel: Der Leser kann für ein Netz mit drei Zonen eine Regelmatrix erstellen und
jede Regel begründen. Diagramm: zones.svg zeigt Zonen und erlaubte Richtungen, weil die
Matrix die Wege nicht sichtbar macht."
Not like this: "Der Leser lernt alles Wichtige über Firewalls. Diagramm: Firewall."

**Done when**
1. The plan has all chapters in order, each with all eight details.
2. Every required item is assigned to at least one chapter, and every decision is listed.
3. No chapter needs knowledge that only a later chapter explains.
4. The tool list covers analysis, monitoring and attack simulation.

# Step 2: the repository

The book is written in Markdown and built as HTML, Word, LibreOffice and PDF from one
repository. It starts empty, except for `prompts/`, which holds the plan from step 1.

1. Set up the folders, the Containerfile, the Makefile and the pandoc filter.
2. Write the Python helper for the diagrams and the glossary generator.
3. Write a German `README.md`: state of the book, how to build, how to
   edit diagrams and glossary, what each folder holds.

Tools: GNU make, pandoc 3, Python 3 (standard library only), XeLaTeX, `rsvg-convert`
(librsvg), the DejaVu fonts and Liberation Sans (it stands in for Helvetica in the figures).
All of them except make run in a container, so that readers need only make and Podman.

Test the build with a short sample chapter that has a table, a code block, a figure, a
`<details>` block and a quote box, and remove it afterwards.

## Layout
```
Containerfile           image with all tools for the build
Makefile
metadata.yaml           title and settings for pandoc
chapters/order.txt      parts and chapters in reading order
chapters/LABEL/
  content/LABEL.md      the text
  images/*.svg          the figures
  scripts/diagrams.py   draws the figures of this chapter
  tests/                debian.sh, lab.sh, windows.ps1, macos.sh: the tests, named after the machine
chapters/glossary/scripts/
  glossary.txt, glossary.py, intro.md, self-test.md
tools/                  shared: svg.py, check.py, book.lua, book.css, pdf.tex,
                        reference.docx, reference.odt
tools/lab/              what the tests share: container image, virtual machines, checks
prompts/                the prompts, and the plan in plan.md
build/                  results, and in build/lab/ the disks of the tests, not in Git
```
`.gitignore`: `build/`, `__pycache__/`, `*.ppm`.

## metadata.yaml
Title "IT-Sicherheit für das eigene Netz", subtitle "Planen, schützen, prüfen mit OpenBSD,
Linux, Windows und macOS", `lang: de-DE`, table of contents with depth 2 and the title
"Inhalt". For PDF: class `scrreprt`, A4, 11pt, margin 25mm, `numbers=noenddot`, DejaVu
Serif, Sans and Sans Mono (mono scaled to 0.8), coloured links.

## Containerfile
Ubuntu 26.04 LTS (`docker.io/library/ubuntu:26.04`) with the tools from its normal packages,
for amd64 and arm64. Use only LTS releases of Linux, and no archive snapshots. Install without
recommended packages. The PDF also needs `lmodern` and `texlive-fonts-recommended`.

## Makefile targets
| Target | What it does |
|---|---|
| `all` | all four formats, as `build/it-sicherheit.*`, and `parts` |
| `html` | one file with embedded images and `tools/book.css` |
| `docx`, `odt` | with the style templates `tools/reference.*` |
| `pdf` | through XeLaTeX with `tools/pdf.tex`, numbered sections, contents with depth 1 |
| `check` | runs `tools/check.py`, finds broken SVG files, and figures or a glossary that no longer fit their source |
| `test` | runs the tests of all chapters, or of those in `LABEL="vpn nmap"`; `OPENBSD=8.1` tries another version |
| `open-marks` | lists open `[PRÜFEN` marks |
| `parts` | one PDF for each part that has chapters, with a glossary of its own terms and the numbers of the whole book |
| `diagrams` | runs every `chapters/*/scripts/diagrams.py` |
| `glossary` | rebuilds chapter @glossary and checks its terms |
| `release` | `check`, then stops at open marks, then `all` |
| `image` | builds the container image if it is missing |
| `clean`, `help` | delete the results; list the targets |

Chapters come from `chapters/order.txt`, images and diagram scripts by wildcard, so that a new
chapter needs no change in the Makefile.

Every tool runs through one variable, `RUN`: `podman run` without network, with the
repository mounted at `/book` and SELinux labels off. The image tag is the `cksum` of the
Containerfile, so a change there builds a new image, and all targets that need a tool depend
on `image`. `make RUN=` uses the tools of the machine instead. The Makefile must also work
with GNU make 3.81 and the BSD tools of macOS.

Pandoc reads
`markdown+lists_without_preceding_blankline+rebase_relative_paths`, because the image links
are relative to the chapter file.

## tools/book.lua (pandoc filter)
- `<details>` and `<summary>` fold in HTML. In the other formats the summary becomes a bold
  line and the content stays visible.
- Labels become numbers, as described in Part A. Headings get "Kapitel N:" and "N.M" in front.
- Each part gets a heading. With `-M part=2`, only this part remains, and the title of the part
  becomes the subtitle. Numbers stay those of the whole book.
- A single part ends with an unnumbered "Glossar": a short introduction and only the terms that the
  part explains or uses, without the self-test. A term from another part names it ("Kapitel N in
  Teil III"). The filter searches the text for the terms and allows German endings. Words with an
  everyday meaning ("Paket", "Tabelle") are marked in `glossary.txt`: before the part that explains
  them, they count only in bold. A reference to another part names it ("Kapitel 28 und 30 in Teil III"),
  unless the paragraph does so already. In the text, "Glossar (Kapitel @glossary)" becomes "Glossar am Ende".
- An italic line "Abbildung: ..." directly after an image becomes the caption.
- Images fill the text width.
- Table columns get widths by content, so that long cells wrap in PDF and Word.
- For PDF, LaTeX numbers the headings itself, with the counters set by the filter. Headings with
  `{-}` stay unnumbered.

## tools/pdf.tex
Long command lines wrap, figures stay where they are in the text, captions are small,
italic and without an automatic label.

## tools/svg.py
A class `Drawing(width, height, title, description)` with `box`, `text`, `line` (arrow,
dashed, both ends), `cross`, `raw` and `save`. `save("name.svg")` writes to the `images/`
folder of the chapter whose script is running, and the Makefile sets `PYTHONPATH=tools`, so
a chapter script needs only `from svg import Drawing`. It turns `@label` into the chapter number. Boxes have rounded corners and the text sits
in the middle. It prints a warning when a text is wider than its box. Every SVG has
`<title>` and `<desc>`, a white background and Helvetica.
Colours (fill, stroke): blue `#e0ecf8`, `#1d4e89`; green `#e3f1e5`, `#2f6b3a`; yellow
`#fdf0d5`, `#8a5a00`; red `#f9e1de`, `#9b2c1f`; gray `#f1f5f9`, `#64748b`; white `#ffffff`,
`#1d4e89`. Lines and text use names too: black `#0f172a` (text only, the default there),
dark `#334155` (default for lines), and red and green like the box strokes.

## tools/check.py
Stops with a list of everything that is out of order:
- a folder or a chapter prompt that is missing in `order.txt`, or the other way round
- a chapter that does not start or end as the house style says
- a source that no text cites, a citation without a source, a gap in the numbers
- an image that is missing, or that no text shows
- an outline in `chapters/LABEL.md` that names other sections than the chapter, or in another order
- a learning goal, prerequisites or a source that `chapters/LABEL.md` does not have word for word
- a test that does not say what it proves, a helper that no test uses, and a test that is missing
  in `chapters/LABEL.md`, or the other way round

With `CHECK=1` in the environment, `glossary.py` and the diagram scripts write nothing and stop
when a file is out of date.

## The tests
A test does what the chapter tells the reader and compares the result with what the chapter
promises. It takes commands, files and tables out of the chapter's own code blocks instead of
repeating them, so that a change in the text is tested too. It starts with a comment `Proves: ...`
and, where needed, `Not covered: ...`.

`make test` starts `tools/lab/run.sh LABEL` in a container per chapter: Debian 13 with all programs,
`--privileged`, the repository read-only at `/book`, and `build/lab` at `/cache` for disks and
downloads. The container has two kinds of machines:
- `debian.sh`: every computer is a set of Linux namespaces on a bridge, with its own addresses and
  file system. `start_office` builds the office network.
- `lab.sh`: OpenBSD runs in QEMU, installed without help from the signed image of the official mirror
  and checked with `signify`. `start_lab` builds the lab with `fw` and the namespaces `admin`, `gast`
  and `web`. A Debian machine `server` runs in QEMU where a test needs systemd or containers.
  KVM is used if it is there.

`windows.ps1` and `macos.sh` run on a machine that is thrown away afterwards, with
`tools/lab/run.ps1 -Label LABEL -Throwaway` and `tools/lab/run.sh LABEL --throwaway`. Without the
switch they refuse, because they change accounts and firewall settings.

| File | Holds |
|---|---|
| `check.sh`, `check.ps1` | `is`, `has`, `works`, `fails`, `wait_for`; `block 'text'` prints the code block that holds the text, `commands` its commands without prompt and output, `table` the rows of a table |
| `machines.sh` | the namespaces: `machine`, `on NAME COMMAND`, `put`, services such as Samba |
| `vm.sh`, `install.conf`, `install.exp` | the virtual machines, and the installation of OpenBSD |

A missing or ambiguous block and a test without a single check count as failures.

## Glossary generator
`glossary.txt` has one term per line: `chapter label|German|English|explanation`, and `|everyday`
at the end if the term is also an everyday word. `glossary.py`
builds `content/glossary.md` from `intro.md`, the sorted terms and `self-test.md`. It
sorts umlauts like the base letter and stops with an error when a term is missing from the
list "Neue Begriffe" of its chapter, or the other way round.

**Done when**
1. `make all` builds all four formats without an error or a missing character, on a machine
   that has only make and Podman.
2. `make check` reports nothing, and it does report a broken link, an uncited source and an
   edited figure when you put them in as a test.
3. You looked at several PDF pages: no command, table or heading runs over the margin.
4. `make test LABEL=setting-up-pf` fails when you change a rule in the chapter as a trial.
5. No file from `build/` and no test image is in Git.

# Step 3: the chapters

Write chapter `[LABEL]` in German from `chapters/LABEL.md`. Draw its figures with
`chapters/LABEL/scripts/diagrams.py` and `tools/svg.py`. Add its terms to `glossary.txt`,
each with one German sentence that a newcomer understands without the chapter.
Write its tests from the section **Tests** of the file, run them while you write, and mark what you
could not run.

## Order and subagents
- Write chapter @risks yourself first and show it to me. After my approval, it is the model for
  style and depth, because separate agents otherwise drift apart.
- Write a chapter after the chapters named in its prerequisites are finished.
  `hardening-servers`, `central-login`, `monitoring` and `simulating-attacks` also come
  after `university-network`, and `responding` comes last. In part II, `emergency` comes last. Chapter @common-attacks uses the case of chapter @university-network and points to
  many later sections; check these references again when all chapters are finished. Finish and
  test the rule set of chapter @setting-up-pf before you start a chapter that builds on it.
- Then use one subagent per chapter, at most 4 at the same time, because each one adds cost.
- Give each subagent Part A, step 3, its chapter file, chapter @risks, and the terms and reports
  of the finished chapters, because it does not know this conversation.
- Subagents return their glossary lines. You add them to `glossary.txt` and run the build,
  because several writers in one file get in each other's way.

## How to read a chapter file
- **Learning goal** and **Prerequisites** are printed as they are. **Box "Zum Stand"** says what goes
  into that box.
- **Opening scene** is the scene for the first section.
- **Outline and content**: the first line of an entry is the printed heading. The text below
  it says what the section must cover. An entry without text explains itself.
- **Figures** are in order, and the caption is written as *Abbildung: ...*.
- **Exercise**: the parts are printed with their titles and minutes. The text above them says
  what the titles do not.
- **Take care** lists mistakes to avoid and facts that are easy to get wrong.
- **Tests**: one entry for each file in `tests/`, with what it proves and what it leaves out.
- **New terms**: the English word is in brackets where it differs from the German one.
- **Sources** are those of the first edition, in the order of the chapter. Sources that only the
  prompt needs come with them.

## House style
Every chapter has this shape. In part I, a chapter without new terms leaves out that list:

1. `# Titel`, then `**Lernziel:** Nach diesem Kapitel ...` with what the reader can do or has done, and
   `**Voraussetzungen:** ...`.
2. A box `> **Zum Stand:** ...`, wherever something was tested, taken from a manual or not checked.
   Everything about tests stands here and nowhere else in the chapter. Further down, a box with
   this label appears only for a law or standard that is about to change.
3. The first section opens with a short scene from everyday work that shows the problem. The
   chapter returns to it later.
4. Sections `## Titel`, which the build numbers, with unnumbered `###` headings below them.
5. Figures: the image with a descriptive alternative text, then an italic line
   `*Abbildung: ...*` that says what to see in it. Draw one only where it explains paths,
   zones, sequences or layers better than text.
6. Boxes for the few most important points: `> **Merksatz:**`, `> **Praxistipp:**`,
   `> **Vorsicht:**`.
7. `## Übung: ...` in parts or steps with minutes, a `<details>` block with
   `<summary>Lösungshinweise</summary>`, then `### So prüfst du deine Lösung`.
8. `## Zusammenfassung` with a few bullets, then `### Kontrollfragen` (about five,
   answers in `<details>`), `### Neue Begriffe` (a comma-separated list that ends with
   "Kurze Erklärungen stehen im Glossar (Kapitel @glossary).") and `### Ausblick` with the bridge to
   the next chapter.
9. `## Quellen {-}`: a numbered list, cited in the text as [1], [2]. Below it, where needed, one line
   "Zum Weiterlesen: ..." and one that says which people and examples are invented.

Language: "du" in lower case. Short sentences, everyday comparisons, dry humour now and then,
no marketing words. Many small tables. A new term is **bold** at first mention, named as
in Part A, and is explained at once. Refer to other sections by label, and
only backwards for knowledge the reader needs now.

Avoid these habits, because they make the text sound generated:
- "nicht X, sondern Y" where nobody claims X. Keep it where it corrects a real mistake.
- a closing sentence that repeats the paragraph or praises its point
- a run-up such as "Bemerkenswert ist" or "Die letzte Zeile ist die wichtigste"
- "wird gern vergessen" without the reason, and "Drei Punkte:" where the list follows anyway
- one phrase that returns in several chapters, also as the opening of "Ausblick"

Commands: `$` is a normal user, `#` is root, `PS>` is PowerShell. Outputs are real and
shortened, never invented. Comments in code examples may be German, without umlauts.

<example>
Der Befehl `ping` schickt einem Rechner eine Anfrage und wartet auf Antwort. Ein
ausbleibendes Echo allein beweist aber wenig. Vielleicht ist die Netzwerkkarte falsch
eingerichtet, und `ping` würde *überhaupt nichts* erreichen.
</example>
Not like this: "ping ist ein wichtiges und mächtiges Werkzeug, mit dem sich die Konnektivität
umfassend überprüfen lässt."

**Done when**
1. A reader who knows only the earlier chapters can follow the text and do the exercise in
   the lab as it stands at that point. Tools are installed before they are needed, and
   machines and rules that later chapters need are still there.
2. Every section and exercise that the text mentions exists.
3. Everything in the chapter file is covered.
4. The terms under "Neue Begriffe" are the terms in `glossary.txt` for the chapter.
5. `make check glossary html` runs without an error, and you looked at every figure.
6. `make test LABEL=LABEL` reports no failure, and the box "Zum Stand" says what the tests leave out.

**Report also**
- which commands you ran on which system, and which you only took from sources
- the open `[PRÜFEN]` marks and what each one needs
- what later chapters must know: recurring checks for the calendar in chapter @emergency (part II) or the yearly plan in
  chapter @responding (part III), with the
  section, changes to the lab or the rules, and added tools

# Step 4: the glossary

Readers look up any term of the book, see its English name for use with manuals, and find the
chapter that explains it. A self-test shows which terms they still confuse.

1. Read all explanations in `glossary.txt` together. One sentence per term, because a glossary
   is for looking up, not for learning.
2. Write `intro.md`: learning goal, "keine" as prerequisite, how to read an entry, and the
   heading "Begriffe von A bis Z".
3. Write `self-test.md`: section @self-test-twenty-pairs-that-are-easy-to-confuse with the twenty pairs
   below, grouped by part, and folded answers that name the chapter, "So prüfst du deine
   Lösung", and the section "Wie es weitergeht", a short end that
   asks the reader to restore one file from their backup today.
4. Run `make glossary`.

The twenty pairs. Part I: Abgleich und Datensicherung; WLAN-Passwort und Router-Passwort;
Masterpasswort und Passkey; Bildschirmsperre und Geräteverschlüsselung. Part II: Schwachstelle
und Risiko; Schutzbedarf und Schutzklasse; Integrität und Authentizität; IT-Sicherheit und
Datenschutz; Verschlüsselung und Hashfunktion; Geschlossener und gefilterter Port; RPO und RTO;
Verwaltungskonto und Notfallkonto. Part III: Digitale Signatur und Signatur in der
Angriffserkennung; NAT und Firewallregel; Netzfirewall und Host-Firewall; Anmeldung und
Zugriffskontrolle; Angriffserkennung und Angriffsverhinderung; Fehlalarm und übersehener
Angriff; CVE und CVSS; Schwachstellenscan und Penetrationstest.

**Done when**
1. `make glossary` finishes without an error.
2. No explanation uses another special term that has no entry, except everyday words.
3. No explanation contradicts its chapter.

If a term is used in two meanings in the book, tell me instead of choosing one.
**Report also** the number of terms and every term whose chapter you had to correct.

# Step 5: check

Every command, number and legal statement is checked against the original source or by running
it, and the text says openly what was not checked.

1. List all marks with `make open-marks` and group them by what they need: a source on the
   web, OpenBSD, Proxmox, Windows, macOS, special hardware, or a person.
2. Resolve them one by one: check, correct the text where it is wrong, then remove the mark.
   Remove a mark only after you read the original source or ran the example.
3. Run `make test`, and the tests for Windows and macOS on machines that are thrown away. Then run by
   hand what the tests leave out and what has not run in its present form.
4. Ask me about every mark that you cannot resolve, once and all together, with a
   recommendation for each.

Expect faults like these from the first edition: an order of options that the system refuses,
missing pass rules, a disk too small for the installer, an option that silently does nothing.

Look at these again before every new edition, because they were moving in December 2026: the end
of the updates for Windows 10 (chapter @your-computer), what AI services do with inputs (chapter
@what-others-know), the
reform of § 202a StGB, § 38 BDSG, the EU Digital Omnibus, Omnibus IV, the retention periods in
§ 257 HGB and § 147 AO, periods, prices and defaults of the cloud providers and case C-703/25 P on
transfers to the USA (chapter @office-cloud), who owns which mail provider and the EU-US Data
Privacy Framework (chapters @office-cloud and @what-others-know), the addresses of DNS4EU (chapters
@your-phone and @wifi), Art. 4 of the AI Act, §§ 28 to 38 of the BSI-Gesetz (NIS-2), the
figures of the Verizon DBIR, the browsers' default for `SameSite` and their support for
`setHTML()` (chapter @untrusted-input), the guidance of the
Datenschutzkonferenz on cameras (chapter @visitors-and-providers), the versions of K3s, Kubernetes and
Istio (chapter @kubernetes), of OAuth2 Proxy, Dex, Coraza and CRS and the law on private use of the internet at work (chapter @web-proxy),
the final version of the EDPB recommendations 2/2025 and PCI DSS (chapter @online-shop), the defaults of cloud firewalls and of the metadata service (chapter
@rented-servers), of Podman and Docker (chapter @confining-services), the versions of OpenBSD, Proxmox VE, Samba, Windows, Wazuh and
ATT&CK, and BSI C5.

**Done when**
1. `make open-marks` finds nothing, or only marks that I decided to keep.
2. For every removed mark you can name the source or the command output.
3. The boxes "Zum Stand" and the state in `README.md` match what was tested.
4. `make release` builds all four formats.

Say "not checked" where that is the truth. A guess that looks like a result is the worst
outcome of this step.
**Report also** a table: mark, chapter, how checked, result, text changed or not. Then what
stays open and what it needs.

# Step 6: edit

The book reads as if one person had written it in one go. A reader who works through it from
the first chapter to @glossary never meets a wrong reference, a contradiction, a term with two names or an
exercise that does not work.

Read all chapters completely and in order, as an editor. Read them yourself, because
consistency shows only to somebody who has seen everything.

1. Check consistency, repetition, terms and cross-references, and whether each chapter builds
   only on the ones before it.
2. Fix clear errors in one pull request.
3. List larger changes for me, each with place, problem, proposal and recommendation. Do not
   make them.

**A clear error** (fix it):
- a reference to the wrong section, figure, exercise, source or rule
- a statement that contradicts another chapter or the rule set
- an exercise that cannot be done in the lab as it stands at that point
- a proof that does not take the path it claims to test
- a scene that does not fit the time in which it plays
- a claim that is clearly overstated or ambiguous
- one thing with two names

**A larger change** (list it):
- new sections, moved or merged chapters, another emphasis
- new machines in the lab, a changed firewall design
- anything that needs a new test in the lab

**Deliberate, leave as it is:**
- the order of the chapters and the house style
- the notes on what was not tested, that no lawyer reviewed chapters @permission, @data-protection and @requirements, and that chapter @simulating-attacks has
  no instructions for breaking in
- tested commands and outputs: do not reword them for the sake of style, because then they are
  no longer tested
- sentences that are only a matter of taste, because I want to see the real corrections in the
  difference

**Done when**
1. Every chapter was read completely. Name each one with the number of corrections.
2. Points 1, 2 and 4 of step 3 hold for every chapter, and every reference to a chapter fits
   what stands there. Check the numbers with a script, the meaning by reading.
3. The calendar in chapter @emergency holds every recurring check that a chapter of part II asks for,
   and the yearly plan in chapter @responding those of part III. No check stands in both.
4. The matrix, the rule set and the proof tables agree in chapters @planning-firewalls to @vpn, @host-firewalls, @university-network, @server-backup, @monitoring.
5. `make release` builds all four formats.

If you cannot tell whether something is an error or intended, put it on the list and leave the
text alone.
**Report also**
- the corrections, grouped by kind, with the link to the pull request
- the list of larger changes, the most important first
- which corrected steps were not run again
