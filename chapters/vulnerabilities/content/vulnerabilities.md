# Vulnerabilities and Advisories

**Learning goal:** After this chapter you can read an advisory and decide, with reasons, whether you act immediately, later or not at all.

**Prerequisites:** Chapters @risks, @common-attacks, @nmap and @hardening-servers.

> **Tested with:** The small programs in section @what-the-words-in-an-advisory-mean were built and run on Debian 13 with GCC 14. Advisories, catalogs and trackers change every day, so look up each example anew before you rely on it. Greenbone has not been set up for this book, and `debsecan` has not been run against the live list.

## 160 new holes, every day

Jonas has subscribed to the newsletter with security warnings. On the first day, he reads every message. On the third, he skims them. After two weeks, a rule in his mailbox puts them unread into a folder. In the sixth week, there is one among them that concerns the office.

Nobody can judge 160 new vulnerabilities a day, which is how many the BSI counted most recently (chapter @risks). Nobody has to, either. Almost all of them are about programs that you do not have. Of the others, only a small part is dangerous under *your* circumstances. You have to learn to sort out quickly and with reasons.

## The language of advisories

### CVE: a name for every hole

A **CVE** number (Common Vulnerabilities and Exposures) such as `CVE-2024-6387` names exactly one vulnerability, so that vendors, media and tools talk about the same thing. The first number is the year, the second one counts up. It is no more than a name. It says nothing about how dangerous the hole is.

Databases collect descriptions and ratings for it. For a long time, the American NVD (National Vulnerability Database) was the most important one. Since April 2026, it processes only a selected part of the entries in detail [1]. The European database **EUVD** (European Vulnerability Database) of the agency ENISA has been in operation since 2025 and uses the same CVE numbers [2]. For you this means: do not rely on *one* database being complete. The best source is usually the vendor of your system.

### CVSS: severity, not risk

**CVSS** (Common Vulnerability Scoring System) rates a vulnerability with a number from 0 to 10:

| Score | Level |
|---|---|
| 0.1 to 3.9 | low |
| 4.0 to 6.9 | medium |
| 7.0 to 8.9 | high |
| 9.0 to 10.0 | critical |

The published score is almost always the *base score*. It describes the worst reasonable case on an unprotected system and does not know your environment. The organization FIRST, which publishes CVSS, says explicitly that on its own it is not suitable for deciding the order of updates [3].

Remember chapter @risks. Vulnerability and risk are different things. CVSS measures the first. For the risk, two facts are missing that only you know: *Can anybody get at it?* And: *What depends on it?*

### Is it already being exploited?

Two free sources answer the most important additional question:

- **KEV** (Known Exploited Vulnerabilities), a catalog of the American agency CISA (Cybersecurity and Infrastructure Security Agency), lists vulnerabilities that are *known* to be exploited. The EUVD has such a view too.
- **EPSS** (Exploit Prediction Scoring System) estimates the probability that a vulnerability will be exploited in the next 30 days. For the large majority it is low: in March 2022, 88 percent of all rated vulnerabilities were below ten percent [10].

A "medium" hole in the KEV catalog is more urgent than a "critical" one that so far appears only in an academic paper.

Against a zero-day hole (section @attacks-on-programs), no update helps, because there is no fix yet. What helps is the layers from the previous chapters.

## What the words in an advisory mean

Three expressions from chapter @common-attacks turn up in advisories again and again. Here is what happens inside the program, for readers who want to know why "only a crash" is rarely all. You do not have to be able to program. Remember this much: with the first two, assume that foreign code can run, even if the advisory only speaks of a crash.

### Buffer overflow

A program puts input into an area of memory with a fixed size, the buffer. If the input is longer and the program does not check that, the rest overwrites whatever is behind it. Advisories say "buffer overflow", "out-of-bounds write" or "memory corruption".

![Memory as a row of boxes: at the top the name fits, at the bottom it overflows and overwrites the guard value and the return address](../images/buffer-overflow.svg)

*Figure: Like a form with eight boxes, where somebody simply writes on into the next field. That field says where the program is to continue.*

Behind the buffer is data with which the program controls itself, for example the address at which it will continue in a moment. An attacker chooses the input in such a way that the program does not crash, but runs their commands with its rights.

This mainly affects programs in C and C++, where the program has to look after the limits itself. Here is the mistake in one line, with the correction below it:

```c {on="C"}
char name[8];

strcpy(name, input);                           /* wrong: copies without a limit */
snprintf(name, sizeof name, "%s", input);      /* right: stops in time */
```

Today's compilers put a random guard value (stack canary) behind the buffer and check it before the return. A trial with the wrong code and a name that is too long ends like this:

```console {on="Debian 13, GCC"}
$ ./greeting Jonas
Hello Jonas
$ ./greeting Jonas-from-the-planning-office
*** stack smashing detected ***: terminated
```

The mistake is still there, but instead of a break-in there is only a crash. In the list of the 25 most dangerous weaknesses of 2025, writing outside the limits is in 5th place, and three kinds of buffer overflow follow in 11th, 14th and 16th place [13]. The choice of system counts too: OpenBSD switches on guard values, random memory addresses (address space layout randomization, ASLR) and the separation of writable and executable memory (W^X, "write xor execute") from the start [14].

### Use after free

A program borrows a piece of memory, gives it back and later looks at the old address again. By then, something else may lie there.

![Three states of one place in memory: the role guest moves in, the place is given back, the text of a stranger moves in, and the old address still leads there](../images/use-after-free.svg)

*Figure: The address stays the same, the guest changes. The program believes it is reading the role, and it reads what somebody else has put there.*

It becomes an attack when the attacker decides who moves in next. In this example, the program remembers the role of a user, and after signing out it stores a text from outside:

```c {on="C"}
char *role = malloc(16);
strcpy(role, "guest");
free(role);                          /* signed out, the memory is given back */

char *note = malloc(16);
strcpy(note, "admin");               /* a text that a stranger has typed in */

printf("role: %s\n", role);          /* wrong: the old address */
```

Built and started, it prints:

```console {on="Debian 13, GCC"}
$ ./role
role: admin
```

Nothing crashed, and no limit was crossed. That is why the guard value from above notices nothing. If you count only the vulnerabilities that are known to be exploited, use after free is in 2nd place, ahead of writing outside the limits [15].

A real case is `CVE-2024-1086` in the Linux kernel: a local user becomes administrator. The vulnerability has been in the KEV catalog since May 30, 2024, and it is known to be used for ransomware [12]. It is in `nf_tables`, the part that filters packets. The firewall itself was the weak spot, so no rule would have helped. An update did.

Languages such as Python, Java, Go and Rust normally prevent both mistakes by themselves. Programmers find them in small programs to try out, with the tools that notice them, in the chapter ["Memory: where the data lives"](https://github.com/rbe/software-development-book/blob/main/chapters/memory/content/memory.md) of *Art of Coding*, our book on software development.

### Faster than the check

In a race condition, a program checks something and then acts on the answer. In between, a moment passes. The special case "checked, then changed, then used" is called TOCTOU (time of check to time of use).

![Two clicks on the same voucher: both ask before either of them has redeemed it, both get a yes, and the voucher is used twice](../images/race.svg)

*Figure: Every single step is correct. The mistake is in the gap between asking and redeeming.*

| Where | Checked | Done | What gets in between |
|---|---|---|---|
| Script (section @errors-that-simply-carry-on) | Is the name in `/tmp` free? | Write the file | somebody else's file with this name |
| Container (section @tightening-containers) | Is this the harmless file? | Mount it | a link to another file |
| Web shop (more in section @the-ten-risks) | Is the voucher unused? | Redeem it | a second click |

A real case is `CVE-2024-6387` in the SSH server. It let somebody run code from outside without signing in. OpenBSD was not affected, thanks to a safe mechanism from 2001 [11].

In a test by one person, such a mistake almost never shows. For finished programs, the update is what helps. In your own scripts, let checking and acting be one step that nobody can get into.

## Where the advisories come from

An **advisory** describes a vulnerability, the affected versions and the remedy. Subscribe to a few sources that match your asset inventory from chapter @nmap:

| Source | For whom |
|---|---|
| The vendor of your systems | Always first |
| OpenBSD: **errata** page for each version | Whoever runs OpenBSD |
| Debian Security Tracker and mailing list | Whoever runs Debian |
| BSI, warning and information service (WID) of CERT-Bund | Overview in German, adjustable by product [4] |
| DFN-CERT | Universities and research in Germany |
| CISA, the American agency for cybersecurity | In English: warnings about ongoing attacks and the KEV catalog [5] |

A **CERT** (Computer Emergency Response Team) is a group of experts that warns about vulnerabilities and helps with incidents. There are many of them, each for a circle of its own. CERT-Bund belongs to the BSI and is there for the federal administration first, DFN-CERT for the institutions in the German research network.

At the WID, you can create a profile with your products. This turns the flood into a trickle. The half hour it takes is well spent.

> **Outside Germany:** Almost every country has a national CERT with warnings of its own, often called CSIRT (Computer Security Incident Response Team). Look for the one in your country and check whether you can filter its messages by product. Universities usually have a CERT in their national research network.

### News: read along, do not work through it

Advisories tell you what you have to do. News tells you what is happening at the moment: who was attacked, how the perpetrators went about it, what the industry is arguing about. This sharpens your eye, but it does not replace an advisory.

**Editorial teams** select, put into context and make mistakes too:

- **heise security** (in German): messages about holes, updates and attacks. A good start if you read German and want only one site. <https://www.heise.de/security>
- **Security-Insider** (in German): trade portal for companies, including organization, law and data protection. Some content requires a login. <https://www.security-insider.de>
- **The Hacker News** (in English): many short messages about holes, malware and attacks. <https://thehackernews.com>
- **Dark Reading** (in English): background for people who are responsible for security at work. <https://www.darkreading.com>
- **TechCrunch**, section Security (in English): data breaches, surveillance and politics, less technology. <https://techcrunch.com/category/security/>

**A community** collects links without an editorial team checking them:

- **Hacker News** by Y Combinator (in English): members submit links, vote and discuss. It is about technology of all kinds, and security is only a part of it. The comments by experts are often valuable, but anybody may write. <https://news.ycombinator.com>

> **Easy to confuse:** *The Hacker News* and *Hacker News* have nothing to do with each other. One is a news portal for IT security, the other a collection of links by the American startup accelerator Y Combinator.

Trade portals live on advertising. Look for labels such as "sponsored" or "press release": there a vendor is speaking, not an editorial team.

If a piece of news concerns you, do not act on the article. Look in it for the CVE number or the product name, and use that to open the vendor's advisory. Only there can you rely on the affected versions and the remedy. After that, the four questions from section @deciding-in-five-minutes help you.

### Databases: look up and compare

You do not subscribe to a database, you ask it. You know NVD, EUVD and KEV from section @the-language-of-advisories. Two more help you as soon as you build software yourself or assemble it from free packages. Both are in English:

- **OSV.dev** brings together advisories about free software from many sources, among them package collections such as npm, PyPI and Maven as well as Linux distributions such as Debian. You ask by package and version. The tool `osv-scanner` checks whole directories and software bills of materials (SBOM, chapter @owasp). Limit: commercial programs are not in it, and OpenBSD is missing. <https://osv.dev>
- **GitHub Advisory Database** collects advisories about packages for programming languages. GitHub has checked entries marked *reviewed*, while *unreviewed* ones come unchecked from the NVD. If your code is on GitHub, Dependabot warns you on this basis. OSV.dev includes this database, so one of the two is enough. <https://github.com/advisories>

**Collections of incidents** answer a different question: What happened to others, and how?

- **EuRepoC** (in English) is a European research project led by Heidelberg University. It records publicly known incidents since the year 2000 that are politically significant or hit critical infrastructure. Limit: many ordinary extortions of companies are missing on purpose. You may use the data only for non-commercial purposes. <https://eurepoc.eu/database/>
- **VERIS Community Database** (in English) describes more than 11,000 publicly known incidents in a uniform format, good for analyses of your own. It is maintained, most recently in December 2026. Limit: almost three quarters of the cases come from the USA, health care and public authorities are strongly represented, and some years are hardly covered. So do not compare years with each other. <https://github.com/vz-risk/vcdb>
- **Verizon DBIR** (Data Breach Investigations Report, in English) is not a database, but a free annual report. The 2026 edition evaluates more than 31,000 incidents. If you look at only one of these three sources, take this one: it shows most quickly by which ways attackers get in. Limit: the numbers depend on which partners supply data. <https://www.verizon.com/dbir>

> **Careful:** From such collections, you cannot tell how likely an attack on *you* is. Many incidents never become known, and what does become known is not a random sample. Use them for examples and patterns: Which ways come up again and again, and would they be open at your place?

### Reading OpenBSD errata

For every version, OpenBSD keeps a page with numbered fixes, the **errata**. Every entry gives the number, kind, date, affected types of computer and a description. An example from version 8.0, in our words [6]:

> **003, SECURITY FIX, October 20, 2026, amd64 and octeon.** With IPsec using AES-GMAC, a remote attacker can trigger a memory error in the kernel. AES-GCM is not affected.

The word *SECURITY* distinguishes the entry from *RELIABILITY*, a fix for stability. If you use no IPsec or only AES-GCM, you are in no hurry, but you install it all the same. One command does it:

```console {on="fw, OpenBSD 8.0"}
# syspatch -c
# syspatch
```

`-c` only shows what is outstanding. After a fix in the kernel, a restart is due.

### The trap with the version number

On a Debian 12 server, nmap reports `OpenSSH 9.2p1`. The advisory for `CVE-2024-6387` says: "Versions before 9.8 are affected". Alarm?

Not necessarily. During the lifetime of a release, Debian does not change the main version numbers, but carries the *fix* over into the existing version. This is called a **backport**. The last part of the number reveals whether it is included:

```console {on="Debian 12"}
$ dpkg-query -W openssh-server
openssh-server  1:9.2p1-2+deb12u7
```

For this vulnerability, the Debian Security Tracker says: fixed from `1:9.2p1-2+deb12u3` [7]. So the server is not affected, although the number 9.2 suggests it. Automatic scanners regularly stumble over this. You will need this check again in a moment.

## Deciding in five minutes

![Decision path from the advisory to the measure](../images/decision.svg)

*Figure: Four questions lead to the deadline. Most advisories end at the first.*

1. **Do we have this?** A look into the asset inventory. No match: done. Most advisories end here.
2. **Does it apply to our version and settings?** Do the check from above. Is the affected function used at all?
3. **Can anybody get at it?** From the internet, from the guest network, only from the management zone, only after a login?
4. **Is it already being exploited?** KEV, the vendor's advisory, WID.

This results in a deadline. Set it *beforehand*, then nobody negotiates in an emergency:

| Situation | Deadline |
|---|---|
| Reachable for strangers (internet, guest network) **and** being exploited | immediately, at night and on weekends too |
| Reachable for strangers, serious | within 3 days |
| Reachable only internally, serious | within 2 weeks |
| Everything else | with the next regular update |

The numbers are suggestions. What matters is that there are some and that they can be met.

### When there is no fix yet

Four options, from strong to weak:

1. Switch the service off for the time being.
2. Make it reachable only for a few addresses, done in a minute with the firewall.
3. Switch off the affected function if the vendor names this as a remedy.
4. Step up monitoring and wait.

Note which one you chose and when you will look again. Workarounds tend to last forever.

### Has somebody already been here?

With a hole that is already being exploited, the update is only half the work. It closes the door, but it throws nobody out. Check the logs from the time when the exploitation became known, and use the copies on the collection point. If you find something, go on with chapter @responding.

## Let it search: the vulnerability scan

In a **vulnerability scan**, a program compares your systems with a large collection of known holes. The **Greenbone Community Edition**, whose search engine is called OpenVAS, is widely used and free. The BSI describes it on its website [8].

In the lab, Greenbone runs as a group of containers in a machine of its own with at least 4 GB of memory and 20 GB of space. The official guide names Podman as an alternative, but describes the individual steps only for Docker [9]. So take Docker here, then the guide fits. The machine needs the internet to download the test data. So set it up completely on `vmbr0` and connect it to the lab only after that.

### Two points of view

- **Without a login** (unauthenticated scan), the scanner sees what an attacker sees from outside. It guesses versions from responses and is wrong more often.
- **With a login** (authenticated scan), it gets an account on the target and reads the installed packages. This is much more accurate. Set up a separate account with few rights for it, and treat its credentials like those of an administrator, because they open many doors.

### The report is the beginning

A first scan easily delivers 200 findings. Before you pass them on to anybody, sort them:

1. **Combine.** Fifty findings often disappear with *one* update.
2. **Check for false alarms.** For every important finding, look by hand whether it is true.
3. **Order by risk,** with the questions from section @deciding-in-five-minutes.
4. **Enter a person in charge and a deadline.**
5. **Scan again after the repair.** Only then is the finding dealt with.

Sending a department a report of 180 pages does not create security, but resistance. "These three things by Friday, here are the instructions" works.

> **Careful:** Vulnerability scans intervene more deeply than nmap and can disturb sensitive devices. Announce them and begin with a single target.

### A small tool for Debian

For single Debian computers, `debsecan` is often enough. It compares installed packages with the Security Tracker. It is in the template of the lab, but it fetches the current list from the internet every time. So run it in the template while that hangs on `vmbr0`, or on a real server:

```console {on="Debian 13"}
# debsecan --suite trixie --only-fixed
```

`--only-fixed` shows only holes for which there already is a fix. If the list is not empty, an update is missing.

## An update plan

An update plan (**patch management**) turns single decisions into a habit:

| When | What |
|---|---|
| daily | Automatic security updates run, the result arrives as a report |
| daily, 5 minutes | Look at the filtered advisories |
| monthly, fixed date | Restarts, network devices, everything that is not automatic |
| quarterly | Vulnerability scan, comparison with the previous one |
| every six months | Move OpenBSD to the new version |
| yearly | Which devices lose their support in the coming year? |

Test updates on a less important system first. But do not let the test become an excuse: an update that is "tested" for three months protects nobody for three months.

## Exercise: Three advisories, three decisions

**Part A: Deciding (30 minutes).** Three invented advisories for the planning office. Decide with the four questions and set a deadline.

1. *CVSS 9.8, critical.* A database product, versions 11 to 14, can be taken over without a login. The office has version 13, and it listens on `127.0.0.1`.
2. *CVSS 6.5, medium, in the KEV catalog.* The web interface of a Wi-Fi access point reveals configuration data. The office has this model, and the interface can be reached from the LAN and from the guest network.
3. *CVSS 9.1, critical.* A mail server, affected "before version 4.99". The office's hosting provider runs it, and a version number is not known.

**Part B: Checking (45 minutes).** On the lab machine `web`, look for vulnerabilities with `nmap -sV` or Greenbone. Take three findings and confirm or refute them by hand. Use the exact package version and the Debian Security Tracker for this.

**Part C: Ordering (15 minutes).** Put the confirmed findings into an order. Give reasons without using the word CVSS.

**Part D: Subscribing (30 minutes).** For your own asset inventory, set up at most three sources of advisories, plus at most one news site. After two weeks, note: How many messages came, how many concerned you?

<details>
<summary>Hints</summary>

**Part A:**

1. Despite the 9.8, not an emergency. The database can be reached only from its own computer. Deadline two weeks. However, somebody who is already on the server could use it for privilege escalation, so do not forget it.
2. The most urgent case, although the score is the lowest: known to be exploited *and* reachable for every visitor. Immediately block the interface from the guest network, then update, then check whether somebody has already been there.
3. Here you cannot act yourself, but you can ask. Write to the hosting provider today: "Are we affected, and since when has it been fixed?" Note when you will ask again if there is no answer.

**Part B:** For findings without a login, expect false alarms because of backported fixes. Juice Shop itself will hardly show any known CVE numbers, although it is full of holes. They are programming mistakes of its own that are in no database. Chapter @owasp is there for those.

</details>

### How to check your solution

- Every decision gives the answer to all four questions.
- All three findings are refuted or confirmed by hand, with the source.
- There is a written table of deadlines that management has agreed to.

## Summary

- CVE is a name, CVSS measures the severity, and you determine the risk.
- "Is being exploited" beats every score.
- Without an asset inventory, no advisory can be judged.
- Four questions: Do we have this? Does it apply? Can anybody get at it? Is it being exploited?
- Behind "memory corruption" there may be more than a crash: foreign text that turns into commands.
- Version numbers deceive, because fixes are backported.
- A scan report is raw material. First sort, then distribute, then measure again.
- After closing an exploited hole comes the question of who has already been there.

### Review questions

1. Two holes, one with 9.8, one with 5.3. Under which circumstances do you put the second one first?
2. Why does a scan with a login find more and, at the same time, less that is wrong?
3. The vendor has reported a hole, and there is no fix yet. What do you do in the next ten minutes?
4. A scan reports zero findings. Is the system secure?

<details>
<summary>Answers</summary>

1. If the second one can be reached from the internet or is already being exploited, while the first one is hard to reach.
2. It reads the installed packages instead of guessing from network responses. This way it also sees programs that do not listen on the network, and recognizes backported fixes.
3. Check whether you are affected and from where you can be reached, then restrict access with the firewall or switch the service off, and note a time for the next check.
4. No. The scan knows only known holes in known programs. It often does not find mistakes of your own, weak passwords and wrong permissions.

</details>

### New terms

CVE, EUVD, CVSS, KEV, EPSS, advisory, errata, CERT, vulnerability scan, backport, patch management. Short explanations are in the glossary (chapter @glossary).

### What comes next

So far, all your servers stand in your own rack. Chapter @rented-servers orders one from a provider. It has a public address from the first second, and an advisory about it cannot wait until Monday.

## Sources {-}

1. Help Net Security: NIST will enrich only highest-risk CVEs going forward, April 16, 2026, <https://www.helpnetsecurity.com/2026/04/16/nist-national-vulnerability-database-nvd-enrichment/>
2. ENISA: European Vulnerability Database, <https://euvd.enisa.europa.eu>
3. FIRST: Common Vulnerability Scoring System v4.0, User Guide, <https://www.first.org/cvss/>
4. BSI: Warn- und Informationsdienst, <https://wid.cert-bund.de> (warning and information service, in German)
5. CISA: Cybersecurity Alerts & Advisories, <https://www.cisa.gov/news-events/cybersecurity-advisories>
6. OpenBSD 8.0 Errata, <https://www.openbsd.org/errata80.html>
7. Debian Security Tracker, CVE-2024-6387, <https://security-tracker.debian.org/tracker/CVE-2024-6387>
8. BSI: Open Vulnerability Assessment System (OpenVAS), <https://www.bsi.bund.de> (in German)
9. Greenbone Community Containers, <https://greenbone.github.io/docs/latest/22.4/container/index.html>
10. FIRST: Probability, Percentiles, and Binning. How to understand and interpret EPSS Scores, <https://www.first.org/epss/articles/prob_percentile_bins>
11. Qualys: regreSSHion, Remote Unauthenticated Code Execution Vulnerability in OpenSSH server, July 1, 2024, <https://blog.qualys.com/vulnerabilities-threat-research/2024/07/01/regresshion-remote-unauthenticated-code-execution-vulnerability-in-openssh-server>
12. CISA: Known Exploited Vulnerabilities Catalog, CVE-2024-1086, <https://www.cisa.gov/known-exploited-vulnerabilities-catalog?search_api_fulltext=CVE-2024-1086>
13. MITRE: 2025 CWE Top 25 Most Dangerous Software Weaknesses, <https://cwe.mitre.org/top25/archive/2025/2025_top25_list.html>
14. OpenBSD: Innovations, <https://www.openbsd.org/innovations.html>
15. MITRE: 2025 CWE Top 10 KEV Weaknesses, <https://cwe.mitre.org/top25/archive/2025/2025_kev_list.html>
