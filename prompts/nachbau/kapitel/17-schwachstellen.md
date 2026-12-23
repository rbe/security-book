# Chapter 17: Schwachstellen und Warnmeldungen

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/17-schwachstellen/content/17-schwachstellen.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du eine Warnmeldung
  lesen und begründet entscheiden, ob du sofort, später oder gar nicht handelst.
- **Prerequisites (as printed):** Kapitel 1, 7 und 15.
- **Length in the first edition:** about 2,300 words

## Opening scene
Jonas subscribes to a newsletter with security warnings. He reads all of them on day
one, skims them on day three, and after two weeks a mail rule files them unread. In week
six one of them concerns the office. The BSI counts about 160 new ones a day.

## What the chapter must cover
- The language of advisories: CVE, EUVD and NVD, CVSS (severity, not risk), KEV and
  EPSS (is it being exploited).
- Sources of advisories in a table: vendor, OpenBSD errata, Debian, CERT-Bund (WID),
  DFN-CERT, CISA. Explain what a CERT is and whom CERT-Bund and DFN-CERT serve.
- News, kept apart from advisories, as a list with language, what each is good for and
  the address. Edited sites: heise security, Security-Insider, The Hacker News, Dark
  Reading, TechCrunch (security section). Community links: Hacker News by Y Combinator.
  Warn that The Hacker News and Hacker News are different sites, point out sponsored
  content, and send the reader from the article to the vendor's advisory before acting.
- Databases to look things up in, each with its use, its limit and the address. For
  software you build: OSV.dev and the GitHub Advisory Database (OSV includes it, one is
  enough). For incidents: EuRepoC, VERIS Community Database, Verizon DBIR. Do not repeat
  NVD, EUVD, KEV and EPSS from 17.2. Say clearly that incident collections show examples
  and patterns, not how likely an attack on the reader is.
- Reading OpenBSD errata; the trap of version numbers with
  backported fixes, shown with a real Debian example.
- Four questions that lead to a deadline (immediately, 3 days, 2 weeks, next regular
  update); zero-day gaps; was somebody already there.
- Scanning with Greenbone: from outside and with login, the report is the beginning;
  `debsecan` for Debian.
- An update plan from daily to yearly.

## Outline
- 17.1 160 neue Lücken, jeden Tag
- 17.2 Die Sprache der Warnmeldungen
  - CVE: ein Name für jede Lücke
  - CVSS: Schwere, nicht Risiko
  - Wird sie schon ausgenutzt?
- 17.3 Woher die Meldungen kommen
  - Nachrichten: mitlesen, nicht abarbeiten
  - Datenbanken: nachschlagen und vergleichen
  - OpenBSD-Errata lesen
  - Die Falle mit der Versionsnummer
- 17.4 Entscheiden in fünf Minuten
  - Wenn es noch keine Korrektur gibt
  - War schon jemand da?
- 17.5 Suchen lassen: der Schwachstellenscan
  - Zwei Blickwinkel
  - Der Bericht ist der Anfang
  - Ein kleines Werkzeug für Debian
- 17.6 Ein Updateplan
- 17.7 Übung: Drei Meldungen, drei Entscheidungen
- 17.8 Zusammenfassung

## Figures
- `entscheidung.svg` (Abbildung 17.1): Entscheidungsweg von der Meldung zur
  Maßnahme. Caption: „Vier Fragen führen zur Frist. Die meisten Meldungen enden
  bei der ersten.“

## Exercise
Decide three invented advisories, confirm or refute three findings, order them
without the word CVSS, subscribe to at most three sources of advisories and one news site.

Parts as printed: Teil A: Entscheiden (30 Minuten); Teil B: Prüfen (45 Minuten); Teil C: Ordnen (15 Minuten); Teil D: Abonnieren (30 Minuten).

## Take care
The number 160 also appears in chapter 1. Take it from the same BSI report in both places.

## New terms
CVE (Common Vulnerabilities and Exposures), EUVD (European Vulnerability Database),
CVSS (Common Vulnerability Scoring System), KEV (Known Exploited Vulnerabilities),
EPSS (Exploit Prediction Scoring System), Warnmeldung (advisory), Errata (errata), Zero-Day-Lücke (zero-day),
CERT (Computer Emergency Response Team), Schwachstellenscan (vulnerability scan), Updateplan (patch management).

## Sources of the first edition
Open each one again and check whether there is a newer version.

- Help Net Security: NIST will enrich only highest-risk CVEs going forward, 16. April 2026, <https://www.helpnetsecurity.com/2026/04/16/nist-national-vulnerability-database-nvd-enrichment/>
- ENISA: European Vulnerability Database, <https://euvd.enisa.europa.eu>
- FIRST: Common Vulnerability Scoring System v4.0, User Guide, <https://www.first.org/cvss/>
- BSI: Warn- und Informationsdienst, <https://wid.cert-bund.de>
- CISA: Cybersecurity Alerts & Advisories, <https://www.cisa.gov/news-events/cybersecurity-advisories>
- OpenBSD 8.0 Errata, <https://www.openbsd.org/errata80.html>
- Debian Security Tracker, CVE-2024-6387, <https://security-tracker.debian.org/tracker/CVE-2024-6387>
- BSI: Open Vulnerability Assessment System (OpenVAS), <https://www.bsi.bund.de>
- Greenbone Community Containers, <https://greenbone.github.io/docs/latest/22.4/container/index.html>

News sites linked in the text (check that each address is still the official one):

- heise security, <https://www.heise.de/security>
- Security-Insider, <https://www.security-insider.de>
- The Hacker News, <https://thehackernews.com>
- Dark Reading, <https://www.darkreading.com>
- TechCrunch, security section, <https://techcrunch.com/category/security/>
- Hacker News (Y Combinator), <https://news.ycombinator.com>

Databases linked in the text (check the numbers, how current each one is, and its terms):

- OSV.dev, <https://osv.dev>, data sources: <https://google.github.io/osv.dev/data>
- GitHub Advisory Database, <https://github.com/advisories>
- EuRepoC, <https://eurepoc.eu/database/>, inclusion criteria: <https://eurepoc.eu/methodology>
- VERIS Community Database, <https://github.com/vz-risk/vcdb>. Clone it and count the
  files in `data/json/validated` by year, country and industry; look at the latest commits.
- Verizon Data Breach Investigations Report, <https://www.verizon.com/dbir>
