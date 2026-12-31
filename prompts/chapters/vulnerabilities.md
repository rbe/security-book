# Vulnerabilities and Advisories

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can read an advisory and decide, with reasons, whether
  you act immediately, later or not at all.
- **Prerequisites:** Chapters @risks, @common-attacks, @nmap and @hardening-servers.
- **Box "Tested with":** the C programs with GCC on Debian 13; Greenbone and `debsecan` were not run.

## Opening scene
Jonas subscribes to a newsletter with security warnings. He reads all of them on day
one, skims them on day three, and after two weeks a mail rule files them unread. In week
six one of them concerns the office. The BSI counts about 160 new ones a day.

## Outline and content
- 160 new holes, every day
- The language of advisories
  - CVE: a name for every hole
    Also EUVD and NVD.
  - CVSS: severity, not risk
  - Is it already being exploited?
    KEV and EPSS.
- What the words in an advisory mean
  For readers of advisories. Chapter @common-attacks has one paragraph per word, here is what happens inside.
  - Buffer overflow
    One wrong and one right line of C, and the real abort by the stack protector.
  - Use after free
    A few lines of C print the role `admin`. Rank among the exploited vulnerabilities from the list of
    MITRE. `CVE-2024-1086` as a real case.
  - Faster than the check
    Race condition and TOCTOU, one table with the script, the container and the shop. `CVE-2024-6387` as
    a real case.
- Where the advisories come from
  A table: vendor, OpenBSD errata, Debian, CERT-Bund (WID), DFN-CERT, CISA. Explain what a
  CERT is and whom CERT-Bund and DFN-CERT serve.
  A box "Outside Germany", only in the English edition, points to the national CERT.
  - News: read along, do not work through it
    Kept apart from advisories, as a list with language, what each is good for and the
    address. Edited sites: heise security, Security-Insider, The Hacker News, Dark Reading,
    TechCrunch (security section). Community links: Hacker News by Y Combinator. Warn that
    The Hacker News and Hacker News are different sites, point out sponsored content, and
    send the reader from the article to the vendor's advisory before acting.
  - Databases: look up and compare
    Each with its use, its limit and the address. For software you build: OSV.dev and the
    GitHub Advisory Database (OSV includes it, one is enough). For incidents: EuRepoC, VERIS
    Community Database, Verizon DBIR. Do not repeat NVD, EUVD, KEV and EPSS from section
    @the-language-of-advisories. Say
    clearly that incident collections show examples and patterns, not how likely an attack
    on the reader is.
  - Reading OpenBSD errata
  - The trap with the version number
    Backported fixes, shown with a real Debian example.
- Deciding in five minutes
  Four questions that lead to a deadline: immediately, 3 days, 2 weeks, next regular update.
  - When there is no fix yet
    For the zero-day gap point to section @attacks-on-programs. The layers of the earlier chapters help here.
  - Has somebody already been here?
- Let it search: the vulnerability scan
  Greenbone.
  - Two points of view
    From outside and with login.
  - The report is the beginning
  - A small tool for Debian
    `debsecan`, from the template. It needs the internet for its list.
- An update plan
  From daily to yearly.
- Exercise: Three advisories, three decisions

## Figures
- `decision.svg`: Decision path from the advisory to the measure Caption: "Four questions lead to
  the deadline. Most advisories end at the first."
- `buffer-overflow.svg`: Memory as a row of boxes: at the top the name fits, at the bottom it
  overflows and overwrites the guard value and the return address Caption: "Like a form with eight
  boxes, where somebody simply writes on into the next field. That field says where the program is
  to continue."
- `use-after-free.svg`: Three states of one place in memory: the role guest moves in, the place is
  given back, the text of a stranger moves in, and the old address still leads there Caption: "The
  address stays the same, the guest changes. The program believes it is reading the role, and it reads
  what somebody else has put there."
- `race.svg`: Two clicks on the same voucher: both ask before either of them has redeemed it, both
  get a yes, and the voucher is used twice Caption: "Every single step is correct. The mistake is in
  the gap between asking and redeeming."

## Exercise
Part A has three invented advisories. Part B confirms or refutes three findings. Part C
orders them without the word CVSS. Part D subscribes to at most three sources of advisories
and one news site.

- Part A: Deciding (30 minutes)
- Part B: Checking (45 minutes)
- Part C: Ordering (15 minutes)
- Part D: Subscribing (30 minutes)

## Take care
The number 160 also appears in chapter @risks. Take it from the same BSI report in both places.
State a share of EPSS scores only with its source and the date of the data.
The C program for use after free is so small that it shows the mistake and nothing that can be used.
One link to the chapter `memory` of *Art of Coding*.

## Tests
- `debian.sh`: the small programs in C: the guard value stops the long name, the corrected line cuts it,
  the old address shows the new text, and a testing tool reports it. Not covered: Greenbone, debsecan
  (it needs the internet), syspatch.

## New terms
CVE, EUVD, CVSS, KEV, EPSS, advisory, errata, CERT, vulnerability scan, backport, patch
management.

## Sources
- Help Net Security: NIST will enrich only highest-risk CVEs going forward, April 16, 2026, <https://www.helpnetsecurity.com/2026/04/16/nist-national-vulnerability-database-nvd-enrichment/>
- ENISA: European Vulnerability Database, <https://euvd.enisa.europa.eu>
- FIRST: Common Vulnerability Scoring System v4.0, User Guide, <https://www.first.org/cvss/>
- BSI: Warn- und Informationsdienst, <https://wid.cert-bund.de> (warning and information service, in German)
- CISA: Cybersecurity Alerts & Advisories, <https://www.cisa.gov/news-events/cybersecurity-advisories>
- OpenBSD 8.0 Errata, <https://www.openbsd.org/errata80.html>
- Debian Security Tracker, CVE-2024-6387, <https://security-tracker.debian.org/tracker/CVE-2024-6387>
- BSI: Open Vulnerability Assessment System (OpenVAS), <https://www.bsi.bund.de> (in German)
- Greenbone Community Containers, <https://greenbone.github.io/docs/latest/22.4/container/index.html>
- FIRST: Probability, Percentiles, and Binning. How to understand and interpret EPSS Scores, <https://www.first.org/epss/articles/prob_percentile_bins>
- Qualys: regreSSHion, Remote Unauthenticated Code Execution Vulnerability in OpenSSH server, July 1, 2024, <https://blog.qualys.com/vulnerabilities-threat-research/2024/07/01/regresshion-remote-unauthenticated-code-execution-vulnerability-in-openssh-server>
- CISA: Known Exploited Vulnerabilities Catalog, CVE-2024-1086, <https://www.cisa.gov/known-exploited-vulnerabilities-catalog?search_api_fulltext=CVE-2024-1086>
- MITRE: 2025 CWE Top 25 Most Dangerous Software Weaknesses, <https://cwe.mitre.org/top25/archive/2025/2025_top25_list.html>
- OpenBSD: Innovations, <https://www.openbsd.org/innovations.html>
- MITRE: 2025 CWE Top 10 KEV Weaknesses, <https://cwe.mitre.org/top25/archive/2025/2025_kev_list.html>
