# Roadmap: ideas for the book

Topics that are not in the book yet are collected here. This file does not become part of the book. What is decided and planned is in the [table of contents](CONTENTS.md) and the [book plan](prompts/plan.md).

## How the list works

- A new idea needs only one line under [Inbox](#inbox).
- Once it is worked out, it gets a section of its own with these points: what the book already says, core, place in the book, exercise and proof, open questions, sources. Further headings stand one level deeper below "Core".
- Chapters are named by their label (`@wifi`), not by a number.
- Prices, providers and menus age. So each section names the date of the last look. Open the sources again before writing a chapter.
- When an idea is in the book, its state becomes "in the book" and the section is removed. The old text stays in the Git history.

State: **idea** (one line), **worked out** (facts checked, place proposed), **planned** (in the book plan), **in the book**.

## Overview

| No. | Topic | State | Place |
|---|---|---|---|
| 1 | DNSSEC | in the book | `@setting-up-pf`, `@workplaces` and `@responding` |
| 2 | Filters against ads and tracking | in the book | `@your-phone`, `@what-others-know`, `@wifi` and `@setting-up-pf` |
| 3 | Email: providers and transport | in the book | `@what-others-know`, `@office-cloud` and `@workplaces` |
| 4 | Alternatives from the EU | in the book | `@office-cloud` and `@what-others-know` |
| 5 | Web application firewall | in the book | Chapter `@web-proxy` |
| 6 | Which service may call which? | in the book | `@keys-and-certificates` and chapter `@kubernetes` |
| 7 | The web proxy as a doorkeeper | in the book | Chapter `@web-proxy` |
| 8 | Zones: who may start the connection? | in the book | `@planning-firewalls`, references in `@monitoring` and `@university-network` |
| 9 | Physical security | in the book | Chapter `@visitors-and-providers`, also `@university-network` |
| 10 | Service providers and remote maintenance | in the book | Chapter `@visitors-and-providers`, also `@vpn` |
| 11 | Containers and virtualization | in the book | Chapter `@confining-services` |
| 12 | nftables beside pf | in the book | Boxes in `@setting-up-pf`, `@running-pf`, `@vpn`, `@university-network` and `@responding` |
| 13 | The system below the firewall | in the book | Chapter `@confining-services`, also `@setting-up-pf` |
| 14 | Selling online without the shop knowing its customers | in the book | Chapter `@online-shop`, box in `@office-cloud` |
| 15 | Untrusted input: validate, encode, sanitize | in the book | Part III: chapter `@untrusted-input` |
| 16 | Planning network zones | in the book | `@planning-firewalls` and `@wifi` |
| 17 | Changes and tests beyond the firewall | in the book | `@hardening-servers` |
| 18 | People join, move and leave | in the book | `@workplaces` |
| 19 | Switches and other network devices | in the book | `@university-network` |
| 20 | At home, on the road, other people's USB sticks | in the book | `@workplaces` |
| 21 | Phone calls over the internet | in the book | `@wifi` |
| 22 | Writing your own scripts safely | in the book | Chapter `@own-scripts` |
| 23 | Roles and a policy on one page | in the book | `@emergency` |
| 24 | Rented servers in the cloud | in the book | Chapter `@rented-servers` |
| 25 | Decoys | in the book | `@monitoring` |
| 26 | Industrial and building technology (OT) | in the book | `@planning-firewalls` |
| 27 | [AI agents](#27-ai-agents-when-the-assistant-acts) | worked out | New chapter `ai-agents` after `@own-scripts`, also `@data-protection` and `@office-cloud` |
| 28 | [Race conditions](#28-race-conditions-the-gap-between-checking-and-acting) | worked out | `@owasp`, `@common-attacks` and `@own-scripts` |
| 29 | [Use after free](#29-use-after-free-the-old-key-still-fits) | worked out | `@common-attacks` and `@vulnerabilities` |
| 30 | [References to *Art of Coding*](#30-references-to-art-of-coding) | worked out | One sentence each in nine chapters |

Topics 1 to 26 are in the book. Ralf suggested topics 27 to 30 on December 29, 2026, from the book [*Art of Coding*](https://github.com/rbe/software-development-book). Their places are proposals.

## Inbox

Empty right now. One line with the idea is enough.

## 27. AI agents: when the assistant acts

*Last look: December 29, 2026.*

**What the book already says.** `@untrusted-input` explains prompt injection in one section and advises few rights and a confirmation by a human. `@data-protection` has a rule for AI services on half a page and says that an assistant sees what its account sees. `@own-scripts` treats code from an AI as code from others, and `@office-cloud` explains app consent. **An assistant that carries out steps by itself does not appear:** which tools it gets, under which account it runs, where it runs, who confirms, and what the log shows.

### Core

**The difference.** A chat writes text, and a human does something with it. An **AI agent** is a program that lets a language model choose the next step, carries it out, shows the model the result, and repeats this. So a planted sentence no longer spoils only an answer. It can send a mail.

**One question decides most of it.** Does the same agent have all three of these?

| Property | In the office |
|---|---|
| access to private data | mailbox, project folders, customer list |
| contact with foreign text | incoming mail, web pages, PDFs from clients |
| a way to the outside | sending mail, opening web addresses, uploading files |

Simon Willison calls this the "lethal trifecta" [1]. The data protection commissioner of Mecklenburg-Vorpommern uses the same three points and writes that agents nobody manages are not secure and an incalculable risk [2]. Take one of the three away, and the simple theft no longer works. Opening a web address counts as a way out, because the address can carry data.

**A request is not a limit.** "Never send anything without asking" in the instructions makes something more likely. What holds is what the agent *cannot* do:

| Layer | Example | Already in the book |
|---|---|---|
| account of its own | not Jonas's account, and not an administrator | `@central-login`, `@office-cloud` |
| few tools | read the calendar, no sending | new |
| human confirms | for sending, paying, deleting, publishing | `@untrusted-input`, one sentence |
| fence | container or systemd unit, no home folder | `@confining-services` |
| network | only the addresses it needs | `@planning-firewalls`, `@web-proxy` |
| log | which tool, when, with which values | `@monitoring` |

The log of the tools counts, not the report of the model. In a trial in *Art of Coding*, the model said that the recipient had declined the message. In truth, the user had refused to send it [3].

**What the authorities say.** The BSI and its French counterpart ANSSI do not recommend running such systems fully autonomously without human oversight [4]. The BSI's basic protection against indirect prompt injections of September 2026 has five measures: cleaning input, separating areas of trust, a hardened system prompt, the choice of model, and a filter on what goes out. It says itself that the problem is not finally solvable, and for agents it strongly recommends that a human confirms critical actions [5]. OWASP has had a separate list for agents since December 2025, from "Agent Goal Hijack" (ASI01) to "Rogue Agents" (ASI10) [6].

**Two cases to tell apart:**

- **The assistant in the office suite** reads mail and files. It comes with the subscription, and often somebody switches it on without asking Jonas. Questions: which account, which connected apps, which steps without asking?
- **The coding agent on the administrator's computer** runs commands. It can reach everything that Jonas can reach there: SSH keys, tokens, the VPN into the management network. It belongs in a virtual machine or a container without those keys.

**MCP** (Model Context Protocol) connects tools with assistants. An MCP server is a program from others with access to data, so it goes into the inventory and through the same checks as a package (`@own-scripts`).

### Place in the book

**Proposal:** a new chapter `ai-agents`, "The Assistant That Acts by Itself", in part III after `@own-scripts`. By then the reader knows accounts, fences and secrets. In part II, the AI rule in `@data-protection` gets one more line, "Agents: only after approval, with an account of their own", and `@office-cloud` one sentence on assistants under app consent. `@untrusted-input` keeps prompt injection and points to the new chapter.

A smaller solution would be a section in `@confining-services`. It would leave out the assistant in the office, which concerns more readers.

### Exercise and proof

1. Fill in the table of the three properties for one assistant of your own, and remove one.
2. A small agent in the lab reads a mail with a planted order. Instead of a real model, a script plays the worst one: it obeys every order. Then the result does not depend on the model or the day.
3. Expected: without a fence, the message arrives at the test recipient. With the fence and the confirmation, it does not, and the log shows the attempt.

Nothing of this has been tried in the lab yet. *Art of Coding* has a tested agent with a fence that could serve as the starting point [3].

### Open questions

- A new chapter, or the section in `@confining-services`?
- Which office suite is the example? The menus of Microsoft and Google differ and age quickly.

### Sources

1. Simon Willison: "The lethal trifecta for AI agents", June 16, 2025, <https://simonwillison.net/2025/Jun/16/the-lethal-trifecta/>
2. LfDI Mecklenburg-Vorpommern: guide to using AI in line with data protection (in German), 2026, appendix A2, pages 31 and 32, <https://www.datenschutz-mv.de/static/DS/Dateien/Publikationen/Broschueren/KI_Leitfaden_LfDI%20MV_07_2026.pdf>
3. *Art of Coding*, chapter "AI agents that work on their own", <https://github.com/rbe/software-development-book/blob/main/chapters/ai-agents/content/ai-agents.md>
4. BSI and ANSSI: Design Principles for LLM-based Systems with Zero Trust, August 2025, conclusion, <https://www.bsi.bund.de/SharedDocs/Downloads/EN/BSI/Publications/ANSSI-BSI-joint-releases/LLM-based_Systems_Zero_Trust.pdf?__blob=publicationFile&v=3>
5. BSI: Basisschutz gegen Indirect Prompt Injections in dokumentbasierten LLM-Chats (in German), version 1.0, September 14, 2026, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/KI/Basisschutz_Indirect-Prompt-Injections_LLM.pdf?__blob=publicationFile&v=5>
6. OWASP: Top 10 for Agentic Applications, December 9, 2025, <https://genai.owasp.org/2025-12-09/owasp-top-10-for-agentic-applications-the-benchmark-for-agentic-security-in-the-age-of-autonomous-ai/>

## 28. Race conditions: the gap between checking and acting

*Last look: December 29, 2026.*

**What the book already says.** `@owasp` asks about "two clicks at the same time" under A06 and does not explain them. `@own-scripts` recommends `mktemp` because somebody else could create the file first. `@untrusted-input` knows a DNS answer that changes after the check. `@vulnerabilities` uses `CVE-2024-6387` as its example of a CVE number and does not say that this hole is a race condition. **The common cause has no name in the book.**

### Core

A program checks something and then acts on the answer. In between, the world changes. This is a **race condition**: the result depends on who is faster. If the gap lies between a check and the use of what was checked, it is called **TOCTOU** (time of check to time of use).

| Where | Check | Act | What gets in between | What helps |
|---|---|---|---|---|
| shop | is the voucher unused? | redeem it | a second click | one step in the database |
| script | does `/tmp/report` exist? | write to it | a link to another file | `mktemp`, a folder of its own |
| fetching a web address | is the address public? | connect | another DNS answer | connect to the checked address |
| scheduled job | is the old run finished? | start | a second start | `flock`, or a systemd timer |

**Tried out** with Python and SQLite, two clicks at the same moment, 200 runs:

| Version | Voucher redeemed twice |
|---|---|
| first `SELECT used`, then `UPDATE` | in 191 of 200 runs |
| one `UPDATE ... WHERE used=0`, then count the changed rows | in 0 of 200 runs |

The second version leaves no gap, because the database checks and acts in one step. An ordinary test with one click is green for both.

**Two real cases:**

- **regreSSHion** (`CVE-2024-6387`) is a race in the SSH server, in the handling of a signal. It allowed code to be run from outside without a login. The hole had been closed once and came back with version 8.5p1. OpenBSD was not affected, because it has had a safe mechanism for this since 2001 [1]. That fits `@setting-up-pf` and the reasons for choosing OpenBSD.
- **runc**, which starts containers for many tools, had two holes in November 2025 in which an attacker swaps a path while the container is being set up (`CVE-2025-31133` and `CVE-2025-52565`). They were a way out of the container. User namespaces helped against both [2]. That fits `@confining-services`.

In the list of the 25 most dangerous weaknesses of 2025, race conditions are missing. They stand at rank 36, among those that just missed it [3]. So they deserve a section and not a chapter.

### Place in the book

**Proposal:** no new chapter.

- `@owasp`, A06: a section "Two clicks at the same time" with the voucher, wrong and right.
- `@common-attacks`: a short section "Faster than the check" under the attacks on programs, with the term and the table. A figure with two timelines.
- `@own-scripts`: `flock` as a row in the table, and the reason why `mktemp` helps.
- `@vulnerabilities` and `@confining-services`: one sentence each on the two real cases.

### Exercise and proof

Two windows, one voucher. The reader runs the wrong version until it is redeemed twice, then repairs it. The proof is zero in 200 runs, and the counter-check is the old version, which fails again. Zero alone proves little, because a race can also stay away by luck.

### Open questions

- None that would stop the writing. The numbers come from one computer with Python 3.13 and have to be measured again in the lab.

### Sources

1. Qualys: regreSSHion, July 1, 2024, <https://blog.qualys.com/vulnerabilities-threat-research/2024/07/01/regresshion-remote-unauthenticated-code-execution-vulnerability-in-openssh-server>
2. runc maintainers on oss-security, November 5, 2025, <https://www.openwall.com/lists/oss-security/2025/11/05/3>
3. MITRE: 2025 CWE Top 25, "On the Cusp", CWE-362, <https://cwe.mitre.org/top25/archive/2025/2025_onthecusp_list.html>
4. *Art of Coding*, chapter "Concurrency: several things at once", <https://github.com/rbe/software-development-book/blob/main/chapters/concurrency/content/concurrency.md>

## 29. Use after free: the old key still fits

*Last look: December 29, 2026.*

**What the book already says.** `@common-attacks` explains the buffer overflow with a figure, a trial and what protects. **Use after free does not appear,** although advisories for browsers and kernels name it often.

### Core

A program gives memory back and later uses the old address again. By then, something else may lie there. This is a **use after free**. A picture for readers who do not program: a hotel guest checks out and keeps the key. The room goes to the next guest, and the old key still opens it.

It becomes an attack when the attacker decides what moves into the room. **Tried out** with GCC on Linux: a program stores the role `guest`, frees the memory, and then stores a text from outside that happens to be `admin`. When it prints the role, the stranger's text comes out:

```c
char *role = malloc(16);
strcpy(role, "guest");
free(role);                      /* the session ends */
char *note = malloc(16);
strcpy(note, "admin");           /* a stranger's text */
printf("role: %s\n", role);      /* the old address */
```

```text
role: admin
```

Nothing crashed, and no limit was crossed. That is the difference from the buffer overflow, and it is why the guard value from that section does not help here. The tool AddressSanitizer reports `heap-use-after-free` for the same program.

| | Buffer overflow | Use after free |
|---|---|---|
| Mistake | too much in one place | the right place at the wrong time |
| Guard value on the stack | notices many cases | does not notice it |
| Languages with automatic memory management, such as Python, Java and Go | normally safe | normally safe |
| Rust | stops the program | the compiler refuses it, except in `unsafe` parts |

**How important is it?** In the list of the 25 most dangerous weaknesses of 2025 it holds 7th place. Among the holes on that list that are known to be exploited, it even comes 2nd, with 14 entries in the KEV catalog, ahead of writing outside the limits with 12 [1].

**The case that fits this book:** `CVE-2024-1086` is a use after free in `nf_tables`, the part of the Linux kernel behind nftables. A local user could become an administrator with it [2]. The American agency CISA added it to the KEV catalog in May 2024 and later noted that ransomware groups use it [3]. The firewall itself was the weak spot, and no rule in it would have helped. An update did.

**What the reader can do:** the same as with the buffer overflow, because only the maker repairs the mistake. Updates first, above all for browser, kernel and PDF programs. Then few rights and a fence, so that a break-in stays small. And for new software, ask which language it is written in.

### Place in the book

**Proposal:** a section "Use after free" in `@common-attacks`, directly after the buffer overflow, with a figure in three steps: moved in, moved out, somebody else moved in. `@vulnerabilities` gets a small table "Words in advisories": out-of-bounds write, use after free, race condition, each with one sentence. The `nf_tables` case goes there too, as an example of KEV against CVSS.

### Exercise and proof

No attack, only recognition. The reader gets three real advisories and names the kind of mistake, whether somebody can reach the program from outside, and what to do first. Whoever wants to can run the short C program with and without AddressSanitizer.

### Open questions

- None that would stop the writing.

### Sources

1. MITRE: 2025 CWE Top 25, <https://cwe.mitre.org/top25/archive/2025/2025_top25_list.html>, and the list by KEV entries, <https://cwe.mitre.org/top25/archive/2025/2025_kev_list.html>
2. Debian Security Tracker: CVE-2024-1086, <https://security-tracker.debian.org/tracker/CVE-2024-1086>
3. TechRadar on CISA's note about ransomware, November 3, 2025, <https://www.techradar.com/pro/security/us-government-warns-linux-flaw-is-now-being-exploited-for-ransomware-attacks>. Secondary source: compare with the KEV catalog before writing.
4. *Art of Coding*, chapter "Memory: where the data lives", <https://github.com/rbe/software-development-book/blob/main/chapters/memory/content/memory.md>

## 30. References to *Art of Coding*

*Last look: December 29, 2026.*

**What the book already says.** Nothing. *Art of Coding* refers to 27 different chapters of this book, often several times. **No chapter here refers back.**

### Core

A reference is worth it where this book says what a mistake does, and the other one shows it in a program that the reader can run. These chapters exist in the other book today:

| Here | There | What the reader finds |
|---|---|---|
| `@common-attacks`, buffer overflow and no. 29 | `memory` | small C programs that break, and the tools that notice it |
| `@owasp`, A06 and no. 28 | `concurrency` | a race that loses entries, and the lock |
| `@owasp`, A05 | `databases` | SQL injection in a program of one's own |
| `@untrusted-input`, AI models and no. 27 | `ai-agents` | a note that makes an assistant send private data |
| `@untrusted-input`, cookies and XSS | `web-application` | login, sessions and forms, built from scratch |
| `@what-others-know`, questions to the machine | `ai-as-tutor` | what you do not paste |
| `@data-protection`, AI services | `understanding-ai` | a model in the cloud or on your own desk |
| `@own-scripts`, code from others | `other-peoples-code` | choosing a library, and the supply chain |
| `@own-scripts`, code from an AI | `coding-with-ai` | how to check code that you did not write |
| `@confining-services`, containers | `containers` | building an image yourself |
| `@online-shop` | `architecture` | answers instead of data, as a principle of design |
| `@simulating-attacks`, begin with a claim | `first-tests` | the counter-check: a test must be able to fail |

**Rules, taken over from the other book:**

- Explain the idea completely here. The reference is for depth, because not every reader has the other book.
- Name the chapter by title, with a link, and never by number: `the chapter ["Memory: where the data lives"](https://github.com/rbe/software-development-book/blob/main/chapters/memory/content/memory.md) of *Art of Coding*`.
- Open the other chapter first, and compare title and link before every release.
- At most one or two references per chapter.

### Place in the book

One sentence at each place in the table, in both editions, and a rule for it in `prompts/book.md` with the other rules for links.

### Exercise and proof

No exercise. `make check` could compare titles and links with a copy of the other repository. Until then, that is a step before each release.

### Open questions

- *Art of Coding* exists only in English so far, apart from the glossary. **Proposal:** the German edition links to the English text and says "(auf Englisch)" until the translation is there.

### Sources

- *Art of Coding*, table of contents, <https://github.com/rbe/software-development-book/blob/main/CONTENTS.md>
- *Art of Coding*, section "Links to the Security Book" in `prompts/book.md`, <https://github.com/rbe/software-development-book/blob/main/prompts/book.md>
