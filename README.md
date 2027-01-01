# IT Security in Germany

A book in three parts: "Safe in Everyday Life" for everybody who uses a computer, a phone and Wi-Fi, "The Small Office", and "Networks and Servers" for administrators and technically skilled readers in universities, small companies and home labs. The main example is pf on OpenBSD, joined by Linux, Windows and macOS. Laws, authorities and standards are those of Germany and the EU.

The book is written in English. A German translation follows later, see [The German edition](#the-german-edition).

## Topics

The [table of contents](CONTENTS.md) lists every section. The names in the last column are the folders in `chapters/`.

| Part | Topic | Chapter |
|---|---|---|
| I | What there is to steal, and what to protect first | `nothing-to-steal` |
| I | Passwords, password manager, second factor, passkeys | `one-password` |
| I | False messages, attachments, calls and shops | `urgent-mail` |
| I | Backup of photos and files, disposal of old devices | `photos-gone` |
| I | Computer and phone: updates, accounts, apps, messenger, loss, ad filter | `your-computer`, `your-phone` |
| I | Wi-Fi at home and guest network | `pinboard` |
| I | Privacy, tracking, AI chats, choice of provider, right of access | `what-others-know` |
| I | Helping relatives, children's devices, accounts after an illness or a death | `helping-others` |
| I | The first hour after an incident, identity theft and its letters | `it-happened` |
| II | Where to start: the first week, month and three months | `first-week` |
| II | Risks, protection requirement, defense in depth | `risks` |
| II | German criminal law, permission to test | `permission` |
| II | GDPR and BDSG, informing employees, deletion, AI services in the office | `data-protection` |
| II | Networks, OSI model, command line on four systems | `network-and-command-line` |
| II | Encryption, signatures, TLS, GPG, YubiKey | `cryptography` |
| II | Common attacks, from phishing to stolen sessions and DDoS | `common-attacks` |
| II | Inventory of a network with nmap, IPv6 included | `nmap` |
| II | Wi-Fi, router, DNS filter and phone calls in the office | `wifi` |
| II | Firewalls of Linux, Windows and macOS | `host-firewalls` |
| II | Workplaces, phones, shared drives | `workplaces` |
| II | Email: SPF, DKIM, DMARC, the callback rule | `office-email` |
| II | Accounts outside the house, joining and leaving, archive, disposal of devices, on the road | `accounts-and-people` |
| II | Physical security, service providers, remote maintenance | `visitors-and-providers` |
| II | Backup with a NAS and USB disks | `office-backup` |
| II | Cloud services, sharing, alternatives from the EU | `office-cloud` |
| II | Policy, emergency card, working without IT, office calendar | `emergency` |
| III | NIS-2, Grundschutz++, impact assessment | `requirements` |
| III | One risk analysis for the organization and for people, Standard Data Protection Model | `one-analysis` |
| III | A lab with Proxmox VE and Podman | `lab` |
| III | SSH keys, certificates, client certificates between services, DNSSEC and DANE for mail | `keys-and-certificates` |
| III | tcpdump and Wireshark | `traffic-analysis` |
| III | Network zones, rule matrix, industrial and building technology (OT) | `planning-firewalls` |
| III | pf on OpenBSD, the same with nftables, German internet lines, VLANs and guests in the office, DNSSEC, IPv6 | `setting-up-pf`, `running-pf` |
| III | WireGuard, IPsec, access on call | `vpn` |
| III | VLANs, 802.1X, switches, two firewalls | `university-network` |
| III | Hardening, changes with a way back | `hardening-servers` |
| III | Confined services and containers | `confining-services` |
| III | Scripts without secrets, code from others | `own-scripts` |
| III | Backups that an intruder cannot delete | `server-backup` |
| III | Central login, administrator tiers, LAPS, a taken-over domain | `central-login` |
| III | Logs, intrusion detection, decoys, alarms | `monitoring` |
| III | Advisories, CVE and CVSS, buffer overflow, use after free, race conditions, vulnerability scan | `vulnerabilities` |
| III | Rented servers, cloud-init, metadata service | `rented-servers` |
| III | Kubernetes | `kubernetes` |
| III | OWASP Top 10, ZAP | `owasp` |
| III | Injection, XSS, CSRF, SSRF, cookies | `untrusted-input` |
| III | AI agents, prompt injection with consequences, MCP | `ai-agents` |
| III | Web proxy, login in front of an application, web application firewall, response headers, virus scanner | `web-proxy` |
| III | An online shop that knows little about its customers | `online-shop` |
| III | Penetration test, attack simulation, MITRE ATT&CK | `simulating-attacks` |
| III | Incident response, evidence, reporting, yearly plan | `responding` |

Terms from all chapters, in English and German, are in `glossary`.

## State

- All chapters are written. The lab (chapter `lab`) is needed only in part III.
- The instructions in part I follow the BSI, the police and the consumer advice centers. They were not tried with real phones, private computers, a router or accounts of particular providers.
- Chapter `simulating-attacks` covers planning, proof and report, but has no instructions for breaking in. Chapter `common-attacks` too explains attacks only as far as the defense needs it. The exercise of chapter `simulating-attacks` has not been played through in the lab yet.
- Places marked `[CHECK: ...]` in the chapters are not confirmed yet. `make open-marks` lists them. Right now there are none.
- The examples for OpenBSD (pf, httpd, WireGuard, CARP and pfsync) ran on OpenBSD 8.0 in virtual machines. The box "Tested with" at the start of a chapter always says what was tried and what was not.
- The tests are in the `tests/` folder of each chapter and can be repeated (section [Run the tests](#run-the-tests)). Chapter `lab` has none, because they would need a computer with Proxmox VE.
- The outputs of `nmap` and `ufw` in part II come from a copy of the office network made of network namespaces on Debian 13. Setup and measurement in chapter `wifi` were not tried on a real router.
- The DNS filters and the browser extension (chapters `your-phone`, `what-others-know` and `wifi`) were not tried on real phones or a real router. DNSSEC validation and the blocklist in `unbound` ran on OpenBSD 8.0 with a practice zone.
- The boxes "The same with nftables" ran on Debian 13 between simulated networks, and the basic rule set also with the tools of Alpine. A complete Alpine was not started.
- Proxmox VE 9.3 ran in a virtual machine, not on a server of its own.
- The commands for the YubiKey (chapters `cryptography` and `keys-and-certificates`) were compared with the manuals, but not run with a device.
- The commands for Windows (chapters `network-and-command-line`, `host-firewalls`, `workplaces`, `office-backup` and `monitoring`) ran on Windows 11 or Windows Server 2025, those for macOS on macOS 26, all on test machines of GitHub. All of these tests were repeated on 1 January 2027. LAPS (chapter `central-login`) was not tried.
- A real NAS, USB disks in rotation, and phones with a work profile or device management (chapters `workplaces` and `office-backup`) were not tried. The share for the NAS ran in the copy of the office network.
- Chapter `office-cloud` is based on the guides of Microsoft and Google. Nothing in it was tried in a real office at either of them.
- Chapter `confining-services` ran on a test machine with Debian 13, not in the lab on Proxmox VE. The firewall of Proxmox VE was only read about.
- Chapter `web-proxy` ran on a single test machine with Debian 13, not in the lab on Proxmox VE. The virus scanner had only a detection rule of our own, and the second factor was not tried.
- Chapters `own-scripts` and `rented-servers` ran on a test machine with Debian 13, not in the lab on Proxmox VE and not at a cloud provider.
- Chapter `ai-agents` ran on a test machine with Debian 13. A short program plays the language model. No real model and no assistant of an office suite was tried.
- Chapter `online-shop` contains a model with invented customers that ran on Debian 13. A finished shop program and a real payment service were not tried.
- Chapter `kubernetes` ran with K3s on a single test machine, not in the lab on Proxmox VE.
- Backup and central login (chapters `server-backup` and `central-login`) ran in a copy, not in the lab on Proxmox VE.
- The practice page of chapter `untrusted-input` ran with Firefox 153 ESR and Chromium 159 in a copy, not in the lab on Proxmox VE. Safari was not checked.
- No lawyer has reviewed the legal sections (chapters `permission`, `data-protection`, `accounts-and-people`, `office-cloud`, `requirements`, `one-analysis`, `emergency`, `it-happened`, `helping-others`, `untrusted-input`, `web-proxy`, `online-shop` and `responding`).
- Look again before every release: step 6 in [`prompts/book.md`](prompts/book.md) lists laws, periods, prices and versions that were changing in December 2026.

## Change a chapter or a program

Two repositories belong to the book. This one is the source of everything. [security-book-examples](https://github.com/rbe/security-book-examples) holds the programs, configurations and commands that the chapters print, and it is generated: a change made there is lost with the next export.

The whole way of a change, with chapter `vpn` as the example:

1. Clone both repositories side by side. In this one, make a branch from the current `main`.
2. Change the text in `chapters/vpn/content/vpn.md`. The code stands there too, in code blocks, and nowhere else. A whole file names itself in the first line of its block, for example `{on="fw, OpenBSD 8.0, iked" file="/etc/iked.conf"}`. [`prompts/book.md`](prompts/book.md#step-3-the-chapters) has the rules for the blocks.
3. Change the tests in `chapters/vpn/tests/` if the chapter now promises something else. They read the code out of the chapter, so a changed command needs no second change there.
4. Update the docs and prompts. [`CLAUDE.md`](CLAUDE.md) lists the files to go through.
5. Run `make diagrams glossary check`, then `make links` and read where the references lead.
6. [Build the book](#build-the-book) and look at the pages you changed.
7. [Run the tests](#run-the-tests) of the chapter. Afterwards, correct its box "Tested with" and the section [State](#state) if they no longer say what was tried.
8. Commit, push the branch and open a pull request.
9. If code changed, [export it](#export-the-programs). That gives a second pull request, in `security-book-examples`. Merge the two right after each other.

For a chapter that does not exist yet, start with [A new chapter](#a-new-chapter).

## Build the book

You need only `make` and [Podman](https://podman.io). All other tools (pandoc, XeLaTeX, `rsvg-convert`, Python, fonts) are in a container image that `Containerfile` describes. On macOS and Windows, Podman needs a running Linux machine: `podman machine init` once, then `podman machine start`.

The first call builds the image. That takes some minutes and about 1 GB. After that, the build works without a network.

```console
$ make            # the book as HTML, Word, LibreOffice and PDF in build/, and one PDF per part
$ make pdf        # only one format: build/it-security.pdf
$ make parts      # one PDF per part, each with a glossary of its terms
$ make check      # check chapters, contents, sources, references, images and generated files
$ make links      # where "step 3", "part B" or "rule 7" lead
$ make open-marks # show open marks
$ make diagrams   # redraw the figures
$ make glossary   # rebuild the glossary
$ make test LABEL=vpn  # run the tests of a chapter
$ make code       # generate the programs of all chapters in build/code/
$ make export EXAMPLES=../security-book-examples  # the same, and update this clone of the repository
$ make image      # only build the image
$ make help       # all targets
$ make -j4        # everything, four files at the same time
```

`make release` runs the check, stops as long as marks are open, and then builds everything. The results are only on your computer, in `build/`, which is not in Git. Nothing publishes them.

The image is based on Ubuntu 26.04 LTS with the normal packages of this version. So the versions of pandoc and LaTeX stay the same, and Ubuntu only delivers fixes. To get them, delete the image and run `make image`. After every change to `Containerfile`, `make` builds a new image. `podman images` shows old images, `podman rmi` deletes them.

With `make RUN=`, the tools installed on your machine are used instead.

## Run the tests

Every chapter whose setup can be rebuilt has tests in `tests/`. They take commands, files and tables from the text of the chapter and compare the result with what stands there. This shows when a new version of OpenBSD or Debian changes something, or when somebody edits the text and damages a command.

```console
$ make test LABEL=vpn                          # one chapter
$ make test LABEL="setting-up-pf running-pf"   # several
$ make test                                    # all of them, which takes hours
$ make test LABEL=vpn OPENBSD=8.1              # with another version of OpenBSD
```

| File | Runs on | Started by |
|---|---|---|
| `debian.sh` | Debian 13 in a container, in which every computer of the office network is a network namespace | `make test` |
| `lab.sh` | the same container, plus `fw` with OpenBSD and, where needed, a Debian server as virtual machines | `make test` |
| `windows.ps1` | Windows 11 or Windows Server 2025 | [by hand](#what-github-tests) |
| `macos.sh` | macOS 26 | [by hand](#what-github-tests) |

The comment at the start of each file says what it proves and what it does not. What your computer cannot check, for example IPv6 without a kernel that has it, is listed at the end as skipped.

`debian.sh` and `lab.sh` change nothing on your computer. Their container needs `--privileged`, because it creates networks of its own. The first `make test` builds its image, which is larger than the one for the book. The first `lab.sh` downloads OpenBSD from the official server, checks the signature and installs it without questions. That takes some minutes with KVM, and about ten minutes without. The finished disks stay in `build/lab/`, and `make clean` deletes them too. This was tried on a Linux computer with x86-64, not on ARM and not on macOS. Behind a proxy, `PODMAN_OPTIONS` passes further options to the container, for example a certificate of your own.

## Export the programs

`make code` generates the programs of all chapters in `build/code/`: one folder per chapter, in it one per machine, a `commands.md` with commands and excerpts, and at the top the README and the license. It changes nothing else, so use it to look at the result.

`make export` runs `make code` and then makes your clone of `security-book-examples` the same as `build/code/`. Make a branch there first:

```console
$ git -C ../security-book-examples switch main
$ git -C ../security-book-examples pull
$ git -C ../security-book-examples switch -c my-change
$ make export EXAMPLES=../security-book-examples
```

New and changed files are copied, and files that left the book are removed, so nothing has to be deleted by hand. At the end it lists what is different. An empty list means that the clone is up to date already. Otherwise look through the list, then commit it, push the branch and open a pull request that links the one of the book.

- The target stops without changing anything if `EXAMPLES` is missing, or if the folder is not a clone of that repository or has changes that are not committed. It commits nothing itself.
- If the chapter changes again during the review, export again after committing what is there.
- Merge both pull requests right after each other. The book links every file to `main` of `security-book-examples`, and until both are merged, the link to a new file leads nowhere.
- The README and the license over there are generated as well. Their sources are [`tools/export.py`](tools/export.py) and [`tools/examples-license.txt`](tools/examples-license.txt).

## What GitHub tests

Nothing by itself. Neither repository has a workflow, so a pull request shows no checks, and `make check` and `make test` on your own computer are the only ones. In this the book differs from [*Art of Coding*](https://github.com/rbe/software-development-book), whose programs GitHub tests after every change.

| System | Chapters | Where the tests run |
|---|---|---|
| Linux, and OpenBSD in virtual machines | all that have `debian.sh` or `lab.sh` | on your computer, with `make test` |
| Windows and macOS | `network-and-command-line`, `host-firewalls`, `workplaces`, `office-backup`, `monitoring` | on test machines of GitHub, with a temporary workflow |
| no test | all others, among them `lab`, which needs Proxmox VE, and `simulating-attacks` | |

The files for Windows and macOS create accounts and change the firewall. Start them only on a computer that you throw away afterwards. On Windows, that takes an administrator:

```console
PS> ./tools/lab/run.ps1 -Label host-firewalls -Throwaway
$ ./tools/lab/run.sh host-firewalls --throwaway
```

The test machines of GitHub are such computers. When a command for Windows or macOS changes, put this file on your branch as `.github/workflows/tests.yml`, with the name of your branch and the chapters you need:

```yaml
name: Temporary tests
on: {push: {branches: [my-change]}}
permissions: {contents: read}
jobs:
  windows:
    strategy: {fail-fast: false, matrix: {os: [windows-2025, windows-11-arm], label: [host-firewalls, workplaces]}}
    runs-on: ${{ matrix.os }}
    timeout-minutes: 30
    steps:
      - uses: actions/checkout@v4
      - run: ./tools/lab/run.ps1 -Label ${{ matrix.label }} -Throwaway
        shell: pwsh
  macos:
    strategy: {fail-fast: false, matrix: {label: [host-firewalls, workplaces]}}
    runs-on: macos-26-intel
    timeout-minutes: 40
    steps:
      - uses: actions/checkout@v4
      - run: ./tools/lab/run.sh ${{ matrix.label }} --throwaway
```

The push starts it, and the tab "Actions" shows the result. Remove the file before you open the pull request: test workflows do not stay in the repository.

## When a job is red

| What is red | What to do |
|---|---|
| `make check` | Each line names a file and what is wrong with it. For a figure or a glossary that is out of date, run `make diagrams glossary`. Change the source of a generated file, never the file |
| The build stops at a reference | The label does not exist or fits several places. [Order, parts and numbers](#order-parts-and-numbers) shows how labels work |
| `make test` | Look for `FAIL`. Below it stand what the chapter promises and what came out. If the chapter is wrong, correct its text. If the test is wrong, correct the test. Then run the whole test of the chapter again |
| `make test` says that the chapter has no test for this machine | It has only `windows.ps1` and `macos.sh`, or none. See [What GitHub tests](#what-github-tests) |
| A job of the temporary workflow | Its log has the same `FAIL` lines. Correct the chapter or the test and push again, which starts all jobs anew. If every job fails at once without having started, look at the billing settings of the GitHub account |
| `make export` | It names the reason: no folder, the wrong one, or changes in the clone that are not committed. Commit them or throw them away, then export again |

A test that fails is never switched off to get a green result. If something cannot be checked, the box "Tested with" of the chapter says so.

## Structure

Everything that belongs to a chapter is in one folder:

```text
chapters/setting-up-pf/
├── content/setting-up-pf.md       English text with exercise, review questions and sources
├── images/                        figures: router.svg and others
├── scripts/diagrams.py            draws the figures of this chapter
└── tests/lab.sh                   checks the commands of this chapter
```

| Path | Content |
|---|---|
| `CLAUDE.md` | Rules for everybody who changes the book, above all: update docs and prompts with every change |
| `CONTENTS.md` | Table of contents: parts, chapters with German titles, sections |
| `chapters/` | The chapters, one folder each |
| `chapters/order.txt` | The parts of the book, and the chapters in order |
| `metadata*.yaml` | Titles, and settings for the formats. `metadata.de.yaml` waits for the German edition |
| `Containerfile` | The image with all tools for the build |
| `ROADMAP.md` | Ideas for more topics, not part of the book |
| `prompts/` | The prompts the book can be rebuilt with, and the book plan `plan.md` |
| `tools/` | What all chapters share: filter `book.lua` with `links.lua`, which makes every reference a link, style templates, drawing helper `svg.py`, checks `check.py` and `translation.py`, and `export.py`, which writes the code of the chapters for [security-book-examples](#export-the-programs), with its MIT license |
| `tools/lab/` | What the tests share: container image, virtual machines, comparisons |
| `build/` | Results of the build and, in `build/lab/`, the disks of the tests. Not in Git |

### A new chapter

1. Write the prompt `prompts/chapters/LABEL.md`. Step 3 of [`prompts/book.md`](prompts/book.md) explains its shape.
2. Write the text in `chapters/LABEL/content/LABEL.md`, with `scripts/diagrams.py`, the folder `images/` and `tests/` where needed.
3. Add `LABEL` to `chapters/order.txt` under its part, and the chapter to `CONTENTS.md`, to `prompts/plan.md` with its topics in section 2, and to [Topics](#topics).
4. Add new terms to `chapters/glossary/scripts/glossary.txt`, with their German names.
5. Run `make diagrams glossary check`, then `make`.

### The German edition

There is none right now. Ralf had it taken out on December 31, 2026, because the English text is changing a lot, and it is translated again later. The first one is in the Git history up to commit `93ecc08`. The German titles and names of terms stay, and so do the tools for a second edition.

`LANGS := en` in the `Makefile` builds the English book alone, and `make de` stops with a message. When the translation starts again, set `LANGS := en de`. Chapters without a German text then appear in English with a note, and `make status` lists them. A change of content always starts in the English chapter and is then carried over to the German one. Step 4 of [`prompts/book.md`](prompts/book.md) has the rules.

1. Write `chapters/glossary/scripts/intro.de.md` and `self-test.de.md` first, because the German glossary is built only with them. Then write the German text of a chapter in `content/LABEL.de.md`. Headings name the English label: `## Dahinter trennen {#separating-what-comes-behind-it}`. Commands and files stay the same.
2. Put the German words of the figures into `scripts/diagrams.de.txt`, one `English = German` per line.
3. Add the German explanations to `glossary.txt`.
4. Run `make diagrams glossary`, then `make translated CHAPTER=LABEL`. This notes in the German file which English version it follows.

If the English chapter changes later, `make status` reports the German one as behind and names the command that shows the change.

### Order, parts and numbers

There are no numbers in the texts. The build counts:

| In the text | In the book |
|---|---|
| `chapter @wifi` | number of the chapter in `chapters/wifi/` |
| `section @separating-what-comes-behind-it` | number of the section with the English heading "Separating what comes behind it" |
| `figure @wifi-zones` | number of the figure `wifi-zones.svg` |
| `part @part-3` | number of the part: "III" |

Every reference is a link in all formats, also `[1, 2]`, the list "New terms", and "step 3", "part B" or "rule 7" in the text. `make check` stops at one that leads nowhere. "References are links" in [`prompts/book.md`](prompts/book.md) explains how the build finds the place and how to set a link by hand. In the PDF of a single part, a link to another part opens the chapter on GitHub.

To move a chapter, move its line in `order.txt`, its entries in `CONTENTS.md` and `prompts/plan.md` and its row under [Topics](#topics), then run `make diagrams`, because two figures show chapter numbers. `make check` reminds you. The build stops at an unknown or ambiguous reference.

Two groups of files are generated and never changed by hand:

- Figures: change `scripts/diagrams.py` in the chapter, then run `make diagrams`. Only the figures of chapters `risks` and `lab` are drawn by hand.
- The glossary: change `chapters/glossary/scripts/glossary.txt`, then run `make glossary`. The script checks that the terms match the chapters.
