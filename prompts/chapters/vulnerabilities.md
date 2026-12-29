# Vulnerabilities and Advisories

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can read an advisory and decide, with reasons, whether
  you act immediately, later or not at all.
- **Prerequisites:** Chapters @risks, @nmap and @hardening-servers.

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
  - Words in advisories
    Out-of-bounds write, use after free, race condition, one sentence each. `CVE-2024-6387` and
    `CVE-2024-1086` as real cases.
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
    `debsecan`.
- An update plan
  From daily to yearly.
- Exercise: Three advisories, three decisions

## Figures
- `decision.svg`: Decision path from the advisory to the measure Caption: "Four questions lead to
  the deadline. Most advisories end at the first."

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
