# Prompt for the whole book

Part A holds what every step needs. Read Part A and the section of your step, not the
rest. A chapter writer reads Part A, step 3 and one file from `chapters/`.

| Step | Result |
|---|---|
| 1 | `prompts/plan.md` and `CONTENTS.md` |
| 2 | folders, Makefile, container image, pandoc filter, tools for figures, glossary, translation and tests |
| 3 | chapters @nothing-to-steal to @responding in English, each from `chapters/LABEL.md` |
| 4 | the German edition of each approved chapter (only with `de` in `LANGS`, see "Two editions") |
| 5 | chapter @glossary, the glossary |
| 6 | checked commands and sources, no open marks |
| 7 | a book read from start to end in every edition, and a list of larger changes |

# Part A: for every step

## Goal
The book teaches IT security as it is done in Germany, in an English and a German edition. Part I is for everybody who uses a computer, a phone and
Wi-Fi. The readers of parts II and III are administrators and technically skilled people in
universities, small companies and home labs. They know basic networking (IP address, port,
router) but have no security training. After reading it,
they can plan, secure and test their own network. Each chapter brings them to a goal
they can test: they can do something new, and they can prove that it works.

The book is for private use first and may be published later. The hard part is the
breadth: many topics and several operating systems, every command must work, and tools,
versions and laws change.

## Decisions
They are made. Do not reopen them. What concerns one chapter is in its file. Section 3 of `plan.md` lists all of
them with their dates, and below them what is open. Write every new decision by Ralf there.

1. No page limit. A topic gets the space it needs to reach its learning goal.
2. The reader is addressed as "you", in German as "du".
3. Process, law and data protection come before technology, once per part.
4. pf on OpenBSD is the main firewall example. Linux, Windows and macOS follow.
5. The lab runs on Proxmox VE (virtual machines) and Podman (containers). Kubernetes has a chapter of
   its own with a small cluster.
6. Three parts for three readers: beginners, people who look after a small office on the side, and
   administrators. Phones and cloud services are part of the book, and so are
   servers rented at a cloud provider, in one short chapter.
7. "BSI IT-Grundschutz" means Grundschutz++. The old Kompendium appears only as
   context, and as the source of rules that name its module numbers.
8. DSK means Datenschutzkonferenz.
9. The book contains no step-by-step instructions for breaking in.
10. The English edition keeps the focus on Germany and the EU: BSI, Grundschutz++, GDPR, BDSG and
    the Criminal Code. See "Germany in English" below.
11. The book recommends no cloud provider to rent from and shows steps that work with any of them. A provider
    appears only as an example of a fact, with its source.

## Two editions
`LANGS` in the Makefile says which editions there are. Without `de` in it, skip step 4, write no files with `.de.` in
their name and leave the German explanations in `glossary.txt` empty. The German titles and names of terms are always
written. How things stand is said in one place only: [The German edition](../README.md#the-german-edition).

The book is written in English. Then it is translated into German. English is the source: a change of
content starts there and reaches the German edition by translation, never the other way round. If a
mistake shows up while translating, correct the English chapter first.

- `content/LABEL.md` is the English chapter, `content/LABEL.de.md` the German one.
- Labels, file names, machine names, code and its comments are English in every edition, so that one set
  of commands is tested once.
- A new chapter is translated after I have approved its English version. Until then, the German
  edition shows the English text with a note.
- The book is updated regularly, and every update takes the same way: first the English chapter, then the
  German one from the difference. "If the English chapter changes later" in step 4 says how.
- A German chapter ends with a hidden line that names the English version it follows. `make status`
  lists the chapters that are missing or behind.

## Germany in English
- Name a law, an authority or a document once in both languages, then use one name: "the Federal Office
  for Information Security (BSI)", "Section 202c of the Criminal Code (StGB)", "the General Data
  Protection Regulation (GDPR, in German DSGVO)". Explain what it is in half a sentence, because a
  reader outside Germany has never heard of it.
- Quote German law in your own English words and say that the German text counts. If there is an
  official translation, link it beside the original.
- Where the answer depends on German law or a German service (police, card blocking, consumer advice
  center), a short box `> **Outside Germany:** ...` says what to look up at home. One box per
  topic, not one per law. The German edition leaves this box out.
- Scenes, names, prices in euros and the office stay in Germany.

## Chapters
`CONTENTS.md` has the parts, the chapters with label and German title, and the sections of each. `plan.md`
says what each chapter must achieve. If a title or the order changes, change both together; if a section
changes, change `CONTENTS.md`. `make check` compares them with each other and with the chapters.

Part I stands on its own. Part II opens with one chapter on what to do first, `first-week`, so that nobody waits for a
backup until the last chapter. Then both parts begin with what comes before technology: risks,
permission and data protection in part II, the rules that apply, one shared analysis and the lab in part III. The lab
is needed only in part III. Part II works with the reader's own computer, phone and network; its
examples use the office network below. The way through part II: understand (up to
`common-attacks`), see (`nmap`), protect (`wifi` to
`office-cloud`), and be ready for the bad day (`emergency`). Part III repeats it
with the lab: see (`traffic-analysis`), protect (`planning-firewalls` to
`central-login`), then monitor, test and respond.

The label is also the name of the chapter's file in `chapters/` and of its folder: the
text is `chapters/LABEL/content/LABEL.md`, in German `LABEL.de.md`.

## Numbers are labels
No file holds the number of a chapter, section or figure. The build counts them.
- `chapters/order.txt` lists the labels in reading order. A line that starts with `#` opens a
  part and has both titles, for example `# Part II: The Small Office | Teil II: Das kleine Büro`. To
  move a chapter, move its line and its entries in `CONTENTS.md` and `plan.md`. Afterwards
  run `make diagrams`, because two figures show chapter numbers; `make check` reminds you.
- "chapter @wifi" becomes "chapter N". The label of a chapter is the name of its folder.
- "section @separating-what-comes-behind-it" becomes "section N.M". The label of a section is its
  English heading in lower case with hyphens. Give a heading its own label where two have the same text
  or where it holds a full stop: `## Gone, now what? {#gone-now-what}`.
- "figure @wifi-zones" becomes the number of the figure `wifi-zones.svg`.
- "part @part-3" becomes "part III".
- German chapters use the same labels: "Kapitel @wifi", "Abbildung @wifi-zones". Every German section
  before the exercise names its label: `## Dahinter trennen {#separating-what-comes-behind-it}`. From
  the exercise on, only a section that the text refers to has one.
- In tables with a column "Chapter" or "Section", the label stands alone: `@wifi`.
- The build stops at a label that does not exist or fits several places.
- Chapter and section numbers in other people's documents stay as they are.

The files in `prompts/`, the plan included, use the same labels.

## References are links
Whatever the text refers to, the reader can click on, in all four formats (rule by Ralf). A reference that is only text
is a mistake. The build makes the links, so write the reference as usual:
- A label with the word in front of it: "chapter @wifi", "sections @a and @b", "exercise @c", "figure @d", "part @part-3".
- `[1, 2]` leads to the entries under "Sources", the terms under "New terms" lead to the glossary.
- "part B" of an exercise, "step 3", "question 2", "review question 4", "attempt 1", "proof 1", "test 1", "row 4",
  "case 3", "principle 3", "rule 7", "risk 1", "source 4" (only among the sources) lead to the place with this number.
  First counts what stands with it: "part C, step 1", "section @the-seven-steps, step 3", "question 1 in chapter @nmap".
  Otherwise it is the heading or bold beginning ("**Step 3: Test.**") of the chapter, then the last numbered list or table before it
  in the same section. A rule is searched in its chapter first and then in the whole book, a risk in the table of chapter @risks.
- Where the build finds nothing, it stops. Where it finds the wrong place, link by hand: `[rule 3](#no-lower-tier)`, and
  `[the text it means]{#no-lower-tier}` at the place, with the same English label in every edition. Run `make links` after a
  change and read where these references lead.
- A number that refers to nothing, such as a rule in a story, is written `[rule 87]{.plain}`.
- Another book, a website or a document gets a normal link, at every mention that sends the reader there. Sources
  carry their web address in `<...>`.
- "This chapter", "the next section" and "the table below" stay words, because the reader is already there.
- Links are not possible in code, in figures and in headings. There, only the number stands.

## Rules for the whole book
**Evidence**
- Take syntax, versions, numbers and legal statements from the original sources named in
  the chapter file. Open each source again and check whether there is a newer version. An
  article about a source is not enough, because it is often older than the source.
- Where you cannot check something, write `[CHECK: what and where]` in the text, because
  a visible gap is better than a confident mistake.
- Do not state in the text that something was run, unless you ran it. The box "Tested with"
  says what ran on which version, what was checked only for syntax or against a manual,
  and what was not checked. If you read only a description of a standard, say so.
- If a test fails, correct the text, then repeat the whole test. If a correction changes a
  command, run it again or say that it was not run.
- Attribute a statement to an author only if you have the source, because invented quotes
  would damage the book's credibility.

**Safety and law**
- Every attack happens only in the isolated lab. Scans happen in the lab or in the reader's own
  network with the permission from chapter @permission, because testing other people's systems can
  be a criminal offense.
- Explain each attack from the defender's side: how to notice it, what protects, how to
  prove the protection.
- Say in legal parts that they are no legal advice.

**Wording**
- Use your own structure, words, examples and diagrams, because books and standards are
  protected by copyright. Name the license where you use an open catalogue.
- American spelling: color, behavior, license, defense.
- Beside every pf example stands a box "The same with nftables" with the same rule numbers, for
  Debian and Alpine. pf stays the main text.
- Name the operating system for every pf example, because pf on OpenBSD differs from pf on
  FreeBSD and macOS.
- Names of technical terms follow the next section.

**Files**
- After every new idea or change, update the docs and prompts in the same pull request (rule by Ralf).
  `CLAUDE.md` in the root lists the files to go through.
- Everything of a chapter (content, images, scripts, tests) lies in its folder.
- Everything in the repository is in English, except the German edition: files with `.de.` in their
  name, German titles and terms.
- Change generated files at their source: figures in `diagrams.py` and `diagrams.de.txt`, chapter
  @glossary in `glossary.txt`, the intro or the self-test.
- Change a term everywhere: text, figures, glossary, plan, every edition.
- Keep keys, passwords of real accounts, addresses of real systems and test workflows out of the
  repository. A test makes its own keys while it runs.

## The idea that runs through the book
A measure without proof is a hope. Every measure ends with a *proof* (*Nachweis*), the
expected result is written down before the test, and every test that should fail has a
*counter-check* (*Gegenprobe*) that should succeed.

## Rules for part I
- The reader uses a computer, a phone and Wi-Fi at home and has never opened a command line.
- No command line, no lab, and no technical term that the reader does not need to find a menu.
  English names appear only for such terms.
- The story is seen through Mira, a colleague in the planning office who is not responsible for
  IT. Jonas appears only at the edge. Mira's family: Aunt Helga (Tante Helga), 74, and the niece Lena, 14. The
  chapters tell one story in reading order, and each "What comes next" leads to the next scene.
- One idea per section, everyday comparisons, dry humor.
- No long menu paths, because every maker names its menus differently. Give the words to look for.
- A chapter is short: one evening, exercise included.
- The proof needs only what a household has: a second phone, a private window, a relative.
- Every step that can lock the reader out comes with a way back.
- Take advice from the BSI, the police and the consumer advice centers (Verbraucherzentralen).

## People and places
- An invented planning office (*Planungsbüro*) with twelve staff. Jonas looks after its IT
  on the side. The boss (*die Chefin*, a woman) decides and pays. An external service provider looked after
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
| `admin` (211) | Debian, for managing, in the LAN | 10.10.10.10 |
| `guest` (221) | Debian, guest network | 10.10.20.10 |
| `web` (231) | Debian with Podman, Juice Shop (`docker.io/bkimminich/juice-shop:v20.5.0`, pinned) on port 3000, DMZ | 10.10.30.10 |
| `office` (212) | Debian with Xfce and Firefox, in the LAN, from chapter @central-login | 10.10.10.30 |
| `vault` (213), `offsite` (214) | backup hosts, in the LAN of the lab (in a real network `vault` stands in the backup zone), from chapter @server-backup | 10.10.10.40, .41 |
| `accounts` (215) | Samba domain controller for `ad.lab.example`, only in chapter @central-login | 10.10.10.5 |
| `loghost` (216) | log collector with rsyslog and OpenSMTPD, alone in its own zone (`vmbr50`, `vio3` of `fw`), from chapter @monitoring | 10.10.50.20 |
| `cluster` (217) | K3s, alone on `vmbr60` without a way out, only in chapter @kubernetes | 10.10.60.10 |
| `proxy` (232) | web proxy in both directions: nginx, OAuth2 Proxy, Dex, Coraza, ClamAV, Squid; in the DMZ, only in chapter @web-proxy | 10.10.30.20 |
| `rental` (240) | plays the rented server, sets itself up with cloud-init; at `vmbr0`, deleted after the exercise, only in chapter @rented-servers | by DHCP |

- Bridges `vmbr10` (LAN), `vmbr20` (guests) and `vmbr30` (DMZ) have no network card and no
  address on the Proxmox host. The lab has no way to the internet: tools are installed in
  the Debian template (900, `debian-template`) beforehand. A tool for the machines of chapter @lab
  goes into the template in section @building-the-lab, so no later chapter creates `web` or `admin` anew. The template also holds the
  images of Juice Shop and ZAP. Its services that start by themselves are switched off. cloud-init and opensmtpd stay out of it.
  A machine that a later chapter adds gets its own
  packages while its clone still hangs on `vmbr0`, and moves into the lab afterwards.
- Files get into the lab one way only: the template has a clone of `rbe/security-book-examples` in
  `/opt/security-book-examples`. Everything else the reader types.
- Section "All machines of the lab" of chapter @lab lists every machine with its number, bridge, memory, the chapter that adds it and when
  it may be switched off. A chapter that adds a machine adds a row there and in the table above, and corrects the sum. `make check` compares them, and the tests take
  the addresses from there.
- The Debian interface is `ens18`. The snapshot is called `clean`.
- The log zone 10.10.50.0/24 (firewall .1) is added in chapter @monitoring. All zones except the guests deliver
  to it, and no connection starts there.
- The zone of the IT is the "management zone", lower case. "Administration" is only the personnel and exam office
  of the university.
- WireGuard uses 10.10.40.0/24 (firewall .1, laptop .2) and UDP 51820. The maintenance zone for service
  providers is 10.10.41.0/24 (technician .2). The link to the branch office uses 10.10.42.0/24 (firewall .1, branch .2), and the network of
  the branch is 10.30.10.0/24. 10.20.0.0/16 belongs to the university. Chapter @university-network has its own bridge and addresses.

### Reference versions and how to test
| System | Version (December 2026) | Tests |
|---|---|---|
| OpenBSD | 8.0 | `lab.sh`: pf, httpd, WireGuard, anchors, VLANs, CARP and pfsync in virtual machines, scanned with nmap from every zone |
| Proxmox VE | 9.3 | the `qm` commands, inside a virtual machine |
| Debian | 13 | `debian.sh` and `lab.sh`: everything on Linux, in a copy of the lab network |
| Windows | 11 (25H2) and Server 2025 | `windows.ps1` on GitHub's test machines. A temporary workflow is allowed; remove it afterwards. [What GitHub tests](../README.md#what-github-tests) shows it |
| macOS | 26 | `macos.sh`, the same |

Every chapter whose setup can be tested has its tests in `chapters/LABEL/tests/`. Step 2 says how
they run.

## The rule matrix (planned in @planning-firewalls, built in @setting-up-pf, extended later)
| No. | From | To | Allowed |
|---|---|---|---|
| 1 | `admin` | firewall | SSH |
| 2 | all | firewall | ping |
| 3 | `admin` | `web` | SSH; chapter @server-backup adds `vault` as a second source |
| 4 | LAN | `web` | 3000 |
| 5 | guests | `web` | 3000 |
| 6 | `admin` | `guest` | SSH (exercise @exercise-your-rule-matrix) |
| 7 | guests | firewall | UDP 51820 (chapter @vpn) |
| 8 | tunnel | `web` | SSH (chapter @vpn) |
| 9 | LAN, DMZ | `loghost` | TCP 514 (chapter @monitoring) |
| 10 to 13 | university zones | | chapter @university-network |
| 14 | `admin` | `loghost` | SSH (chapter @monitoring) |
| 15 | maintenance zone | `web` | SSH, only while the anchor `maintenance` is loaded (chapter @vpn) |
| 16 | LAN, guests | `proxy` | TCP 443 (chapter @web-proxy) |
| 17 | LAN | `proxy` | TCP 3128 (chapter @web-proxy) |
| 18 | `admin` | `proxy` | SSH (chapter @web-proxy) |
| 19 | tunnel | firewall | DNS (section "Names through the tunnel" of chapter @vpn) |
| 20 | LAN | internet | everything, logged, for two weeks (section @from-the-lab-to-the-real-line) |
| 21, 22 | LAN | firewall | DNS, time (section @from-the-lab-to-the-real-line) |
| 23 to 25 | LAN | internet | web, mail at the provider (section @from-the-lab-to-the-real-line) |
| 26, 27 | `web` | firewall, internet | DNS, update sources (section @from-the-lab-to-the-real-line) |
| 28, 29 | guests | firewall | DNS, DHCP, both with `quick` (section "Rules for a guest Wi-Fi" of chapter @setting-up-pf) |
| 30, 31 | guests | internet | web (section "Rules for a guest Wi-Fi" of chapter @setting-up-pf) |

Rules 20 to 31 are for a real internet line and are not part of the lab.

Everything else is blocked and logged. `pf.conf` uses `set block-policy drop`,
`block log all`, `antispoof`, the macros `web` and `admin`, the table `<blocked>` (later also `<guessers>`), rule
numbers as comments and `pass out inet`. IPv6 is blocked on purpose until section @from-the-lab-to-the-real-line. New
rules are loaded with a lifeline that restores `pf.conf.good` after 120 seconds.

## Links to *Art of Coding*
The other book is about software development, in `rbe/software-development-book`. It is only read from
here, never changed. So far, only its English edition exists.

- Not every reader has it. Explain the idea completely here, and point there only for depth: where
  this book says what a mistake does and the other one shows it in a program that the reader can run.
- Refer to a chapter by its title, never by its number: `the chapter ["Memory: where the data
  lives"](https://github.com/rbe/software-development-book/blob/main/chapters/memory/content/memory.md) of *Art of Coding*`.
  Say at the first mention in a chapter that it is our book on software development. The German edition
  links the English text and says "(auf Englisch)" until there is a translation.
- At most one or two pointers per chapter. A mere mention of the book links its repository. The chapter's prompt names them under "Take care".
- Open the other chapter first, and compare title and link before every release.

## Names of technical terms
Readers meet the English names in tools and manuals, and the German names in German laws, forms and
talks. The glossary has both.
- Take a term from `glossary.txt`, in every edition. One thing has one name.
- Spell out an abbreviation at first mention, or say in a few words what it stands for. If a
  later chapter explains the term, add half a sentence and the label of the chapter.
- In the English edition, give the German name in brackets only where the reader needs it to find
  something: a law, an authority, a form, a term of Grundschutz++.
- The rules for the German edition are in step 4.

## Terms that must not vary
| English | German |
|---|---|
| password | Passwort (not Kennwort) |
| host | Host (not Gastgeber) |
| management zone | Technikverwaltung (not Technikzone) |
| snapshot | Sicherungspunkt |
| rating (the result of a risk assessment) | Einstufung |
| zone, rule matrix | Zone, Regelmatrix |
| table of proofs, counter-check | Nachweistabelle, Gegenprobe |
| security objectives, protection requirement | Schutzziele, Schutzbedarf |
| ZAP (not OWASP ZAP) | ZAP |
| low, medium, high (risk levels in the impact assessment of chapter @requirements and the joint analysis of chapter @one-analysis) | gering, mittel, hoch |

## Questions and report
If something is unclear and a wrong guess would waste the work, ask me first. If you do
not know something, say "I don't know". Do not guess.

At the end of each step, tell me what you produced and where, how you checked it and with
what result, and what you did not check or only assume. Some steps ask for more.

# Step 1: the plan and the table of contents

Write the plan to `prompts/plan.md` and the table of contents to `CONTENTS.md`. Do not write chapters and do not
draw diagrams yet.

1. For each chapter: English and German title, file name, learning goal, contents, prerequisites,
   practical exercise, diagrams (what each one shows and why it helps) and estimated page
   count (your own estimate, 1 page = about 300 words; for information, not a limit). Take the
   rest from the chapter files and from step 5.
2. In the table of contents: the parts, and for each chapter its label, both titles and the sections before
   the exercise.
3. In the plan, a table: required item -> chapter.
4. The decisions, one line each, those of Ralf apart from the choices made while writing. Below them what is open.
5. The tools (group, purpose, systems, license, chapter). The glossary terms stay in the chapter
   files.

Required items:
- important security terms explained in the text, and a glossary
- everyday life at home: passwords and passkeys, false messages, computer, phone, Wi-Fi, photos, privacy,
  and the first hour after an incident
- tools for analysis, for monitoring, and for simulating attacks on one's own network
- a lab that is cut off from the real network, and the proof of it
- nmap: host discovery, port scans, service and version detection, the Nmap Scripting
  Engine, and checking one's own firewall rules from outside
- OWASP: what it is, all ten categories of the Top 10:2025, prevention and testing
- firewalls: concepts, planning, setup, administration, command line, and the same rules with nftables
- planning network zones, who may start a connection, and industrial and building technology (OT)
- DNS: DNSSEC, and filters against ads and tracking
- untrusted input: validation, output encoding, sanitization, all common kinds of injection, XSS,
  CSRF, SSRF, and cookies with their secure settings
- the web proxy: limits, a login in front, web application firewall, scanned files, outgoing traffic
- an online shop that knows little about its customers
- VPN, Wi-Fi, phone calls over the internet, switches, and a large network with many user groups
- security objectives, protection requirement, protection classes (Schutzziele, Schutzbedarf, Schutzklassen) and Grundschutz++; vulnerability advisories
- the most common attacks on users and networks, each with a text and a diagram: phishing,
  ransomware, brute force, man-in-the-middle, buffer overflow, use after free, race conditions, zero-day,
  DDoS and others
- data protection: GDPR, BDSG, DSK, impact assessment, technical and organizational measures, deletion concept, rights of the data
  subjects, and one risk analysis for both views
- TLS client certificates, which service may call which, GPG and YubiKey
- the OSI model
- central login, administrator accounts and Windows workplaces
- shared drives, fraudulent email and accounts outside the house
- email transport (SPF, DKIM, DMARC, DANE, MTA-STS), choosing and changing the provider, and
  alternatives from the EU
- people who join, move and leave; working at home and on the road; roles and a policy on one page
- physical security: visitors, keys, rooms; service providers and remote maintenance
- the office in the cloud: administrator accounts, sharing, recycle bins, a mailbox that was taken over
- phones used for work, and private phones with office data
- outgoing traffic from the office to the internet
- backup and restore, proven by a restore: at home, in the small office, and for servers
- AI services at home and in the office, and AI agents that act by themselves
- hardening servers, and changes with a way back
- confining services and containers, scripts without secrets, Kubernetes, and rented servers
- decoys that raise an alarm without false alarms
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

Good: "Learning goal: The reader can write a rule matrix for a network with three zones and justify every
rule. Figure: zones.svg shows zones and allowed directions, because the matrix does not show the paths."
Not like this: "The reader learns everything important about firewalls. Figure: firewall."

**Done when**
1. The plan has all chapters in order, each with all details, and `CONTENTS.md` agrees with it.
2. Every required item is assigned to at least one chapter, and every decision is listed.
3. No chapter needs knowledge that only a later chapter explains.
4. The tool list covers analysis, monitoring and attack simulation.

# Step 2: the repository

The book is written in Markdown and built in up to two editions, each as HTML, Word, LibreOffice and PDF,
from one repository. It starts empty, except for `prompts/`, which holds the plan from step 1.

1. Set up the folders, the Containerfile, the Makefile and the pandoc filter.
2. Write the Python helpers for figures, glossary, checks and translation, and what the tests share.
3. Write `README.md`: topics with their chapters, state of the book, then the way of a change for somebody who
   opens the repository for the first time, then what each folder holds, how to edit figures and glossary and how to translate.
   The way of a change has six sections with the same headings in the same order as in *Art of Coding*: "Change a chapter or a
   program", "Build the book", "Run the tests", "Export the programs", "What GitHub tests", "When a job is red". They say
   only what the Makefile and the tools really do, also where GitHub tests nothing.

Tools: GNU make, pandoc 3, Python 3 (standard library only), XeLaTeX, `rsvg-convert`
(librsvg), the DejaVu fonts and Liberation Sans (it stands in for Helvetica in the figures).
All of them except make run in a container, so that readers need only make and Podman.

Test the build in a copy with short sample chapters: one in both languages, one in English, one in German,
in different parts, with a table, a code block, a figure, a `<details>` block, a quote box and references
to each other.

## Layout
```
Containerfile           image with all tools for the build
Makefile
CLAUDE.md               rules for everybody who changes the book: docs and prompts follow every change
CONTENTS.md             table of contents
metadata.yaml           settings for pandoc, every edition
metadata.en.yaml        title and language of the English edition
metadata.de.yaml        title and language of the German edition
chapters/order.txt      parts and chapters in reading order
chapters/LABEL/
  content/LABEL.md      the English text
  content/LABEL.de.md   the German text
  images/*.svg          the English figures
  images/*.de.svg       the German figures
  scripts/diagrams.py   draws the figures of this chapter
  scripts/diagrams.de.txt   the German words in them
  tests/                debian.sh, lab.sh, windows.ps1, macos.sh: the tests, named after the machine
chapters/glossary/scripts/
  glossary.txt, glossary.py, intro.md, intro.de.md, self-test.md, self-test.de.md
tools/                  shared: svg.py, check.py, translation.py, export.py, odt_lines.py, book.lua, links.lua, book.css, pdf.tex,
                        reference.docx, reference.odt
tools/lab/              what the tests share: container image, virtual machines, checks
prompts/                the prompts, and the plan in plan.md
build/                  results, and in build/lab/ the disks of the tests, not in Git
```
`.gitignore`: `build/`, `__pycache__/`, `*.ppm`.

## Metadata
English: title "IT Security in Germany", subtitle "Plan, protect and prove, from your phone to your
servers", `en-US`, contents titled "Contents". German: "IT-Sicherheit für das eigene Netz", "Planen,
schützen, prüfen mit OpenBSD, Linux, Windows und macOS", `de-DE`, "Inhalt". Table of contents with
depth 2. For PDF: class `scrreprt`, A4, 11pt, margin 25mm, `numbers=noenddot`, DejaVu Serif, Sans and Sans
Mono (mono scaled to 0.8), colored links.

## Containerfile
Ubuntu 26.04 LTS (`docker.io/library/ubuntu:26.04`) with the tools from its normal packages,
for amd64 and arm64. Use only LTS releases of Linux, and no archive snapshots. Install without
recommended packages. The PDF also needs `lmodern`, `texlive-fonts-recommended` and `texlive-lang-german`.

## Makefile targets
| Target | What it does |
|---|---|
| `all` | the editions in `LANGS`: `build/it-security.*` in English, `build/it-security-de.*` in German |
| `en`, `de` | one edition in all four formats, with one PDF per part. One that is not in `LANGS` stops with a message |
| `html` | one file per edition with embedded images and `tools/book.css` |
| `docx`, `odt` | with the style templates `tools/reference.*`, and `tools/odt_lines.py` for the borders in LibreOffice tables |
| `pdf` | through XeLaTeX with `tools/pdf.tex`, numbered sections, contents with depth 1 |
| `parts` | one PDF for each part that has chapters, with a glossary of its own terms and the numbers of the whole book |
| `check` | runs `tools/check.py`, runs the filter over the editions in `LANGS` and stops at a reference that leads nowhere, finds broken SVG files, and figures or a glossary that no longer fit their source |
| `links` | lists where the references without a label lead ("step 3", "part B", "rule 7"), for the editions in `LANGS` |
| `status` | lists chapters whose translation is missing or behind |
| `translated CHAPTER=LABEL` | notes that the German chapter follows the current English one |
| `test` | runs the tests of all chapters, or of those in `LABEL="vpn nmap"`; `OPENBSD=8.1` tries another version |
| `open-marks` | lists open `[CHECK` marks |
| `diagrams` | runs every `chapters/*/scripts/diagrams.py` for the editions in `LANGS` |
| `glossary` | rebuilds chapter @glossary in every edition and checks its terms |
| `code` | generates the programs of all chapters in `build/code`, and nothing else |
| `export EXAMPLES=FOLDER` | runs `code`, then makes this clone of `rbe/security-book-examples` the same as `build/code`, and removes files that left the book. Without `EXAMPLES`, it stops and says what to type |
| `release` | `check`, then stops at open marks and, with `de` in `LANGS`, at missing or old translations, then `all` |
| `image` | builds the container image if it is missing |
| `clean`, `help` | delete the results; list the targets |

Chapters come from `chapters/order.txt`, images and diagram scripts by wildcard, so that a new
chapter needs no change in the Makefile. Each edition takes the file of its
language, or the other one where there is none yet.

Every tool runs through one variable, `RUN`: `podman run` without network, with the
repository mounted at `/book` and SELinux labels off. The image tag is the `cksum` of the
Containerfile, so a change there builds a new image, and all targets that need a tool depend
on `image`. `make RUN=` uses the tools of the machine instead. The Makefile must also work
with GNU make 3.81 and the BSD tools of macOS.

Pandoc reads
`markdown+lists_without_preceding_blankline+rebase_relative_paths`, because the image links
are relative to the chapter file.

## tools/book.lua (pandoc filter)
- It takes the language of its own words from `lang` in the metadata.
- `<details>` and `<summary>` fold in HTML. In the other formats the summary becomes a bold
  line and the content stays visible.
- Labels become numbers, as described in Part A. Headings get "Chapter N:" or "Kapitel N:" and "N.M" in
  front.
- Each part gets a heading. With `-M part=2`, only this part remains, and the title of the part
  becomes the subtitle. Numbers stay those of the whole book.
- A single part ends with an unnumbered glossary: a short introduction and only the terms that the
  part explains or uses, without the self-test. A term from another part names it ("Chapter N in
  part III"). The filter searches the text for the terms and allows endings. Words with an
  everyday meaning ("package", "table") are marked in `glossary.txt`: before the part that explains
  them, they count only in bold. A reference to another part names it ("chapters 28 and 30 in part III"),
  unless the paragraph does so already. In the text, "glossary (chapter @glossary)" becomes "glossary at
  the end".
- An italic line "Figure: ..." or "Abbildung: ..." directly after an image becomes the caption.
- A chapter without a text in the language of the edition starts with a note that says so.
- Images fill the text width.
- Table columns get widths by content, so that long cells wrap in PDF and Word.
- Every table cell has a full border, in every format, as in *Art of Coding*. HTML gets it from `book.css`, Word
  from `reference.docx`, the PDF from the filter, LibreOffice from `tools/odt_lines.py` after pandoc. The
  header row is shaded, except in LibreOffice. In the PDF, long words in a cell are hyphenated.
- The label `{on="..."}` of a code block becomes a mark beside it in the margin, in the look of *Art of
  Coding*: the first part in white on a colored ground, the others below it, one per line. Two short systems
  share the ground (`on="Linux, macOS"`), and a name that is too long for the margin goes on below it. The last
  line is the name of the file from `file="..."`, as a link to `rbe/security-book-examples`. The
  color names the operating system: OpenBSD green, Linux and Proxmox VE amber, Windows blue, macOS gray, several
  systems amber, no system dark. In HTML, the block has a line in the same color at its left edge, and on a
  narrow screen the mark stands above the block. The colors stand in `book.css`, `pdf.tex`, `book.lua` and
  `reference.odt`.
- For PDF, LaTeX numbers the headings itself, with the counters set by the filter. Headings with
  `{-}` stay unnumbered.

## tools/links.lua (called by the filter)
- Turns every reference into a link, as described in Part A under "References are links". The word in front of a number belongs to the link.
- Every chapter has its label as its id, a figure `figure-NAME`, a part `part-3`, a source `LABEL-source-1`, a term `term-NAME`.
  A list item, a table row or a code block gets an id once a reference leads there.
- In the PDF of a single part, a link to another part leads to the page of the chapter in the repository on GitHub, in the language
  of the edition. "Glossary at the end" leads to the glossary of that PDF.
- Stops the build at a link without a target, at a label that stands twice, at a source or term that does not exist, and
  at "part III", "chapter 12" or "figure 3.1" written as text. Numbers under "Sources" belong to other people's documents and stay.
- LibreOffice gets no bookmark from pandoc for figures and code blocks, so the filter puts it into the caption and beside the mark.
- With `LINKS=1` in the environment, it lists where the references without a label lead.

## tools/pdf.tex
Long command lines wrap, figures stay where they are in the text, captions are small,
italic and without an automatic label.

## tools/svg.py
A class `Drawing(width, height, title, description)` with `box`, `text`, `line` (arrow,
dashed, both ends), `cross`, `raw` and `save`. `save("name.svg")` writes to the `images/`
folder of the chapter whose script is running, and the Makefile sets `PYTHONPATH=tools`, so
a chapter script needs only `from svg import Drawing`. It turns `@label` into the chapter number. Boxes
have rounded corners and the text sits in the middle. It prints a warning when a text is wider than its
box. Every SVG has `<title>` and `<desc>`, a white background and Helvetica.

With `BOOK_LANG=de`, the same script writes `name.de.svg`, once the chapter has a German text. Every text
with letters is looked up in `diagrams.de.txt`, one `English = German` per line, and a missing one stops the
run.

Colors (fill, stroke): blue `#e0ecf8`, `#1d4e89`; green `#e3f1e5`, `#2f6b3a`; yellow
`#fdf0d5`, `#8a5a00`; red `#f9e1de`, `#9b2c1f`; gray `#f1f5f9`, `#64748b`; white `#ffffff`,
`#1d4e89`. Lines and text use names too: black `#0f172a` (text only, the default there),
dark `#334155` (default for lines), and red and green like the box strokes.

## tools/check.py
Stops with a list of everything that is out of order:
- a folder or a chapter prompt that is missing in `order.txt`, or the other way round
- in `plan.md`, a label that does not exist or a prerequisite that comes later
- a chapter that is missing in the table of required items in `plan.md`, or under "Topics" in `README.md`, and topics that
  are not in the order of the book
- the lab: a machine in the commands of a chapter, in the first table of chapter @lab or in the table of Part A that differs from section
  "All machines of the lab" in number, name, address, bridge or memory, a wrong sum of the memory, a rule number (`# (7)`) in a chapter that the rule matrix
  of Part A does not have, or the other way round, and a rule whose chapter in the matrix does not print it
- parts, chapters, titles or an order in `CONTENTS.md` that differ from `plan.md` or `order.txt`, and
  sections that differ from the chapters
- a chapter that does not start or end as the house style says
- a source that no text cites, a citation without a source, a gap in the numbers
- an image that is missing, or that no text shows
- an outline in `prompts/chapters/LABEL.md` that names other sections than the chapter, or in another order
- a learning goal, prerequisites or a source that `prompts/chapters/LABEL.md` does not have word for word
- a test that does not say what it proves, a helper that no test uses, and a test that is missing
  in `prompts/chapters/LABEL.md`, or the other way round
- a code block without the label that says where it belongs. Only `text` blocks may lack it
- a labeled code block of more than 16 lines, and two blocks of a different kind without text between them
- an up-to-date translation with other section labels, code, code labels or citations than the English chapter

At the end it lists the translations that are missing or behind. Without any German chapter, one line says that there is no German edition.

With `CHECK=1` in the environment, `glossary.py` and the diagram scripts write nothing and stop
when a file is out of date.

## tools/export.py
`make code` writes the code of all chapters to `build/code`, the content of `rbe/security-book-examples`.
It takes the English text of a chapter. Several blocks for the same file on the same machine are its pieces and are
joined with an empty line, as `block` in `tools/lab/check.sh` does it for the tests. `tools/examples-license.txt`
becomes the `LICENSE` of that repository. The script also writes its README, which says that the repository is generated, links to the
README of the book for the way of a change, and lists the files of every chapter.

`make export EXAMPLES=../security-book-examples` runs `make code` and puts the result into a clone. It removes every file that Git knows there and that is
no longer generated, because a file that left the book must leave the repository too. First of all, it stops if the folder is not the top
of a clone of that repository or has changes that are not committed. It shows the differences at the end. It commits nothing.

## tools/translation.py
The last line of a German chapter is `<!-- translated from ID -->`. ID is what Git calls the content of the
English file, so `git diff ID chapters/LABEL/content/LABEL.md` shows what changed since. A chapter is
not translated yet, unmarked, behind or current. A chapter that is behind is reported but does not stop `make check`,
because the English edition may move ahead.

## The tests
A test does what the chapter tells the reader and compares the result with what the chapter
promises. It takes commands, files and tables out of the chapter's own code blocks instead of
repeating them, so that a change in the text is tested too. It reads the English chapter. It starts with a comment `Proves: ...`
and, where needed, `Not covered: ...`.

`make test` starts `tools/lab/run.sh LABEL` in a container per chapter: Debian 13 with all programs,
`--privileged`, the repository read-only at `/book`, and `build/lab` at `/cache` for disks and
downloads. The container has two kinds of machines:
- `debian.sh`: every computer is a set of Linux namespaces on a bridge, with its own addresses and
  file system. `start_office` builds the office network.
- `lab.sh`: OpenBSD runs in QEMU, installed without help from the signed image of the official mirror
  and checked with `signify`. `start_lab` builds the lab with `fw` and the namespaces `admin`, `guest`
  and `web`. A Debian machine `server` runs in QEMU where a test needs systemd or containers.
  KVM is used if it is there.

`windows.ps1` and `macos.sh` run on a machine that is thrown away afterwards, with
`tools/lab/run.ps1 -Label LABEL -Throwaway` and `tools/lab/run.sh LABEL --throwaway`. Without the
switch they refuse, because they change accounts and firewall settings.

| File | Holds |
|---|---|
| `check.sh`, `check.ps1` | `is`, `has`, `works`, `fails`, `wait_for`; only in `check.sh`: `skip 'text'` for what this computer cannot check (`run.sh` counts and names it at the end), `has_ipv6`, `insert_after`; `block 'text'` prints the code block that holds the text, `commands` its commands without prompt and output, `table` the rows of a table |
| `machines.sh` | the namespaces: `machine`, `lab_machine` with bridge and address from the table in chapter @lab, `address_of NAME`, `on NAME COMMAND`, `as_user`, `put`, `ports` (nmap), `reach` (open or closed), services such as Samba and a mailbox |
| `vm.sh`, `install.conf`, `install.exp` | the virtual machines, the installation of OpenBSD, `rules` and `unbound_lines` for `fw`, `prove`, and `prove_table` for a whole proof table of a chapter |
| `nft.sh` | `fw` as a Debian machine with nftables |

What two tests need becomes a function there and is not copied. A test waits for a condition with `wait_for` and does not sleep for a fixed time,
except where time itself is tested, or where nothing may happen and a short moment has to show it. For `rsyslog`, a line logged afterwards shows that
everything before it has arrived.
A missing or ambiguous block and a test without a single check count as failures.

## Glossary generator
`glossary.txt` has one term per line: `chapter label|English (second name)|German|English explanation|German
explanation`. A sixth field names the languages (`en`, `de` or `both`) in which the term is also an everyday
word. `glossary.py` builds `content/glossary.md` and `content/glossary.de.md` from the intro, the terms sorted
in that language and the self-test. It builds an edition only if its intro exists. It sorts umlauts like the base letter and stops with an error when a term
is missing from the list "New terms" or "Neue Begriffe" of its chapter, or the other way round.

**Done when**
1. `make all` builds the editions in `LANGS` in all four formats without an error or a missing character, on a machine
   that has only make and Podman.
2. `make check` reports nothing, and it does report a missing image, an uncited source, an edited
   figure, changed code in a translation and an old translation when you put them in as a test.
3. You looked at several PDF pages: no command, table or heading runs over the margin.
4. `make test LABEL=setting-up-pf` fails when you change a rule in the chapter as a trial.
5. No file from `build/` and no test image is in Git.

# Step 3: the chapters

Write chapter `[LABEL]` in English from `chapters/LABEL.md`. Draw its figures with
`chapters/LABEL/scripts/diagrams.py` and `tools/svg.py`. Add its terms to `glossary.txt`,
each with its German name and one English sentence that a newcomer understands without the chapter. The
German explanation stays empty until step 4. If the sections change while you write, change `CONTENTS.md`
too.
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
- **Learning goal** and **Prerequisites** are printed as they are. **Box "Tested with"** says what goes
  into that box.
- **Opening scene** is the scene for the first section.
- **Outline and content**: the first line of an entry is the printed heading. The text below
  it says what the section must cover. An entry without text explains itself.
- **Figures** are in order, and the caption is written as *Figure: ...*.
- **Exercise**: the parts are printed with their titles and minutes. The text above them says
  what the titles do not.
- **Take care** lists mistakes to avoid and facts that are easy to get wrong.
- **Tests**: one entry for each file in `tests/`, with what it proves and what it leaves out.
- **New terms**: the German word is in brackets where it differs from the English one.
- **Sources** are those of the first edition, in the order of the chapter. Sources that only the
  prompt needs come with them.

## House style
Every chapter has this shape. In part I, a chapter without new terms leaves out that list:

1. `# Title`, then `**Learning goal:** After this chapter ...` with what the reader can do or has done, and
   `**Prerequisites:** ...`.
2. A box `> **Tested with:** ...`, wherever something was tested, taken from a manual or not checked.
   Everything about tests stands here and nowhere else in the chapter. Further down, a box with
   this label appears only for a law or standard that is about to change.
3. The first section opens with a short scene from everyday work that shows the problem. The
   chapter returns to it later.
4. Sections `## Title`, which the build numbers, with unnumbered `###` headings below them.
5. Figures: the image with a descriptive alternative text, then an italic line
   `*Figure: ...*` that says what to see in it. Draw one only where it explains paths,
   zones, sequences or layers better than text.
6. Boxes for the few most important points: `> **Remember:**`, `> **Tip:**`,
   `> **Careful:**`, and `> **Outside Germany:**` as described in Part A.
7. `## Exercise: ...` in parts or steps with minutes, a `<details>` block with
   `<summary>Hints for the solution</summary>`, then `### How to check your solution`.
8. `## Summary` with a few bullets, then `### Review questions` (about five,
   answers in `<details>`), `### New terms` (a comma-separated list that ends with
   "Short explanations are in the glossary (chapter @glossary).") and `### What comes next` with the
   bridge to the next chapter.
9. `## Sources {-}`: a numbered list, cited in the text as [1], [2]. Below it, where needed, one line
   "Further reading: ..." and one that says which people and examples are invented. A source in German
   gets "(in German)".

Language: address the reader as "you". Short sentences, plain words that a reader whose first language is
not English knows, everyday comparisons, dry humor now and then, no marketing words. No idioms that only
work in English, because the text will be translated. Many small tables. A new term is **bold** at first
mention, named as in Part A, and is explained at once. Refer to other sections by label, and
only backwards for knowledge the reader needs now.

Avoid these habits, because they make the text sound generated:
- "not X but Y" where nobody claims X. Keep it where it corrects a real mistake.
- a closing sentence that repeats the paragraph or praises its point
- a run-up such as "It is worth noting that" or "Here is the interesting part"
- groups of three for the rhythm, and dashes where a full stop will do
- "often overlooked" without the reason, and "Three points:" where the list follows anyway
- words such as delve, crucial, seamless, robust, leverage, landscape
- one phrase that returns in several chapters, also as the opening of "What comes next"

Commands: `$` is a normal user, `#` is root, `PS>` is PowerShell. Outputs are real and
shortened, never invented. Comments in code examples are English. A block marked `text` holds words for the
reader, such as a form or a mail, and may be translated. Every other block is the same in every edition.

Beside every command, program and configuration stands where it belongs. The first line of the block says
it: ` ```console {on="fw, OpenBSD 8.0, pf"} `. First the machine of the lab, if the block belongs to one,
then the operating system with its version, then the program or framework if the block is about one:
`on="Windows 11"`, `on="web, Debian 13, nginx"`, `on="Proxmox VE"`. Two machines are written
`admin/web`. The labels hold names only, so they are the same in every edition. A `text` block with a
configuration, a log or an output has a label too. A form, a letter or a mail has none.

If a block is a whole file, it also names the file: ` ```text {on="fw, OpenBSD 8.0, pf" file="/etc/pf.conf"} `.
The mark shows the last part of this name, and it leads to the file in the repository with the code. The text
names the full path where the reader has to create the file. `make code` uses the name too: all code of the book
is available in the repository `rbe/security-book-examples`, one folder per chapter, one per machine, and
`commands.md` for commands and excerpts. The chapters are the source. Nothing is edited over there.

Show no more than about 15 lines at once. Cut a longer file at its empty lines, or between two of its parts,
into pieces with the same first line, and explain each piece before the next one. The pieces are joined with an empty
line, so cut only where the file allows one. Say at the first piece that they belong in the same file if the
reader has to type it. In an exercise with mistakes, the text between the pieces gives nothing away. Two blocks of a
different kind, such as a file and a command, never follow each other without a sentence between them.

<example>
The command `ping` sends a question to a computer and waits for an answer. But silence alone proves
little. Perhaps the network card is set up wrong, and `ping` would reach *nothing at all*.
</example>
Not like this: "ping is an essential and powerful tool for comprehensively verifying connectivity."

**Done when**
1. A reader who knows only the earlier chapters can follow the text and do the exercise in
   the lab as it stands at that point. Tools are installed before they are needed, and
   machines and rules that later chapters need are still there.
2. Every section and exercise that the text mentions exists.
3. Everything in the chapter file is covered.
4. The terms under "New terms" are the terms in `glossary.txt` for the chapter.
5. `make diagrams glossary`, then `make check html` runs without an error, and you looked at every figure.
6. `make test LABEL=LABEL` reports no failure, and the box "Tested with" says what the tests leave out.

**Report also**
- which commands you ran on which system, and which you only took from sources
- the open `[CHECK]` marks and what each one needs
- what later chapters must know: recurring checks for the calendar in chapter @emergency (part II) or the yearly plan in
  chapter @responding (part III), with the
  section, changes to the lab or the rules, and added tools

# Step 4: the German edition

Translate a chapter after I have approved the English one. The German reader should not notice that the
text was translated.

1. Read the whole English chapter first. Then write `content/LABEL.de.md` paragraph by paragraph: the same
   statements in the same order, in sentences that a German author would write. Split, join and turn
   sentences around as German needs it. Replace a comparison or joke that does not work in German.
2. Address the reader as "du", in lower case.
3. Give the headings their English labels: `## Wert und Verweis {#value-and-reference}`. The sections from
   the exercise on need none, except where the text refers to one. The title is the one in `CONTENTS.md`.
4. Copy every command, file and output unchanged. Translate only blocks marked `text`. Explain an English
   message or output in the text if a reader needs it.
5. Translate the figures in `scripts/diagrams.de.txt`, link `name.de.svg`, and look at every figure, because
   German words are longer.
6. Add the German explanations to `glossary.txt`.
7. Keep citations, numbers and `[CHECK]` marks. Leave titles of sources in their language.
8. Run `make diagrams glossary`, then `make translated CHAPTER=LABEL`, then `make check`.

The fixed parts are called in German:

| English | German |
|---|---|
| Learning goal, Prerequisites | Lernziel, Voraussetzungen |
| Tested with | Zum Stand |
| Remember, Tip, Careful | Merksatz, Praxistipp, Vorsicht |
| The same with nftables | Dasselbe mit nftables |
| Figure: | Abbildung: |
| Exercise, Hints for the solution, How to check your solution | Übung, Lösungshinweise, So prüfst du deine Lösung |
| Summary, Review questions, New terms, What comes next | Zusammenfassung, Kontrollfragen, Neue Begriffe, Ausblick |
| Sources, Further reading | Quellen, Zum Weiterlesen |
| Short explanations are in the glossary (chapter @glossary). | Kurze Erklärungen stehen im Glossar (Kapitel @glossary). |

## German terms
- Take the German term from `glossary.txt`. One term, one translation, in all chapters.
- At first mention in the text, give the German term with the English name in brackets:
  "Zustandstabelle (state table)". Readers meet it in tools, manuals and talks with colleagues. After
  that, the German term alone is enough.
- Where professionals use the English name in German too, lead with it and put the German one
  in brackets. This holds for the seven OSI layers (Application, Presentation, Session,
  Transport, Network, Data Link, Physical) and the ten OWASP categories.
- A figure that names a technical term shows the English name too, under the German one or in
  brackets. Figures are often read without the text.
- Ordinary words (Büro, Anfrage, Leitung) get no English name.
- Laws and authorities have their German names only: DSGVO, not GDPR. Leave out the explanations and the
  boxes "Outside Germany" that only a foreign reader needs.

Avoid in German, because it makes the text sound generated or translated:
- „nicht X, sondern Y“ where nobody claims X. Keep it where it corrects a real mistake.
- a run-up such as „Bemerkenswert ist“ or „Die letzte Zeile ist die wichtigste“
- „wird gern vergessen“ without the reason, and „Drei Punkte:“ where the list follows anyway
- nouns where a verb will do, and English word order

<example>
Der Befehl `ping` schickt einem Rechner eine Anfrage und wartet auf Antwort. Ein
ausbleibendes Echo allein beweist aber wenig. Vielleicht ist die Netzwerkkarte falsch
eingerichtet, und `ping` würde *überhaupt nichts* erreichen.
</example>

If the English chapter changes later, the German one is updated from it, never the other way round. `make status` names it and the `git diff` that shows the change. Carry
only that change over, then run `make translated CHAPTER=LABEL` again. Never run it without having looked at
the difference.

**Done when**
1. Every statement of the English chapter is there, except what only a foreign reader needs, and none is new.
2. Read aloud without the English text beside it, no sentence sounds translated.
3. `make check` reports nothing, and `make status` does not name the chapter.

**Report also** terms you translated for the first time, and mistakes you corrected in the English chapter.

# Step 5: the glossary

Readers look up any term of the book, see its name in the other language, and find the
chapter that explains it. A self-test shows which terms they still confuse.

1. Read all explanations in `glossary.txt` together. One sentence per term, because a glossary
   is for looking up, not for learning.
2. Check `intro.md`: learning goal, "none" as prerequisite, how to read an entry, and the
   heading "Terms from A to Z".
3. Write `self-test.md`: section @self-test-twenty-pairs-that-are-easy-to-confuse with the twenty pairs
   below, grouped by part, and folded answers that name the chapter, "How to check your solution", and the
   section "Where to go from here", a short end that asks the reader to restore one file from their
   backup today.
4. Translate both into `intro.de.md` and `self-test.de.md` as in step 4. The pairs are the same.
5. Run `make glossary`.

The twenty pairs. Part I: synchronization and backup; Wi-Fi password and router password;
master password and passkey; screen lock and device encryption. Part II: vulnerability
and risk; protection requirement and protection class; integrity and authenticity; IT security and
data protection; encryption and hash function; closed and filtered port; RPO and RTO;
administrator account and emergency account. Part III: digital signature and signature in
intrusion detection; NAT and firewall rule; network firewall and host firewall; authentication and
access control; intrusion detection and intrusion prevention; false alarm and missed
attack; CVE and CVSS; vulnerability scan and penetration test.

**Done when**
1. `make glossary` finishes without an error.
2. No explanation uses another special term that has no entry, except everyday words.
3. No explanation contradicts its chapter, in either language.

If a term is used in two meanings in the book, tell me instead of choosing one.
**Report also** the number of terms and every term whose chapter you had to correct.

# Step 6: check

Every command, number and legal statement is checked against the original source or by running
it, and the text says openly what was not checked.

1. List all marks with `make open-marks` and group them by what they need: a source on the
   web, OpenBSD, Proxmox, Windows, macOS, special hardware, or a person.
2. Resolve them one by one: check, correct the English text where it is wrong, remove the mark, and carry
   the change over to the German chapter. Remove a mark only after you read the original source or ran the example.
3. Run `make test`, and the tests for Windows and macOS on machines that are thrown away. Then run by
   hand what the tests leave out and what has not run in its present form.
4. Ask me about every mark that you cannot resolve, once and all together, with a
   recommendation for each.

Expect faults like these from the first edition: an order of options that the system refuses,
missing pass rules, a disk too small for the installer, an option that silently does nothing.

Compare the titles and links to *Art of Coding* with that book.

Look at these again before every new edition, because they were moving in December 2026: AI agents, MCP
and the advice of BSI and OWASP on them (chapter @ai-agents), the end
of the updates for Windows 10 (chapter @your-computer), what AI services do with inputs (chapter
@what-others-know), the
reform of Section 202a StGB, Section 38 BDSG, the EU Digital Omnibus, Omnibus IV, the retention periods in
Section 257 HGB and Section 147 AO, periods, prices and defaults of the cloud providers and case C-703/25 P on
transfers to the USA (chapter @office-cloud), who owns which mail provider and the EU-US Data
Privacy Framework (chapters @office-cloud and @what-others-know), the addresses of DNS4EU (chapters
@your-phone and @wifi), Art. 4 of the AI Act, Sections 28 to 38 of the BSI Act (NIS-2), the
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
3. The boxes "Tested with" and the state in `README.md` match what was tested.
4. `make release` builds the editions in `LANGS`.

Say "not checked" where that is the truth. A guess that looks like a result is the worst
outcome of this step.
**Report also** a table: mark, chapter, how checked, result, text changed or not. Then what
stays open and what it needs.

# Step 7: edit

The book reads as if one person had written it in one go. A reader who works through it from
the first chapter to @glossary never meets a wrong reference, a contradiction, a term with two names or an
exercise that does not work.

Read all English chapters completely and in order, as an editor. If there is a German edition, read it the same way afterwards,
as a German book. Read them yourself, because consistency shows only to somebody who has seen everything.

1. Check consistency, repetition, terms and cross-references, and whether each chapter builds
   only on the ones before it.
2. Fix clear errors in one pull request, in every edition.
3. List larger changes for me, each with place, problem, proposal and recommendation. Do not
   make them.

**A clear error** (fix it):
- a reference to the wrong section, figure, exercise, source or rule
- a statement that contradicts another chapter, the rule set or the other edition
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
- the notes on what was not tested, that no lawyer reviewed the legal sections (`README.md` lists the chapters), and that chapter @simulating-attacks has
  no instructions for breaking in
- tested commands and outputs: do not reword them for the sake of style, because then they are
  no longer tested
- sentences that are only a matter of taste, because I want to see the real corrections in the
  difference

**Done when**
1. Every chapter was read completely in every edition. Name each one with the number of corrections.
2. Points 1, 2 and 4 of step 3 hold for every chapter, and every reference to a chapter fits
   what stands there. Check the numbers with a script, the meaning by reading.
3. The calendar in chapter @emergency holds every recurring check that a chapter of part II asks for,
   and the yearly plan in chapter @responding those of part III. No check stands in both.
4. The matrix, the rule set and the proof tables agree in chapters @planning-firewalls to @vpn, @host-firewalls, @university-network, @server-backup, @monitoring.
5. `make release` builds the editions in `LANGS`.

If you cannot tell whether something is an error or intended, put it on the list and leave the
text alone.
**Report also**
- the corrections, grouped by kind, with the link to the pull request
- the list of larger changes, the most important first
- which corrected steps were not run again
