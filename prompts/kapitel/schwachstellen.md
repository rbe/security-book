# Schwachstellen und Warnmeldungen

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du eine Warnmeldung lesen und begründet
  entscheiden, ob du sofort, später oder gar nicht handelst.
- **Prerequisites:** Kapitel @sicherheit-als-prozess, @nmap und @systeme-haerten.

## Opening scene
Jonas subscribes to a newsletter with security warnings. He reads all of them on day
one, skims them on day three, and after two weeks a mail rule files them unread. In week
six one of them concerns the office. The BSI counts about 160 new ones a day.

## Outline and content
- 160 neue Lücken, jeden Tag
- Die Sprache der Warnmeldungen
  - CVE: ein Name für jede Lücke
    Also EUVD and NVD.
  - CVSS: Schwere, nicht Risiko
  - Wird sie schon ausgenutzt?
    KEV and EPSS.
- Woher die Meldungen kommen
  A table: vendor, OpenBSD errata, Debian, CERT-Bund (WID), DFN-CERT, CISA. Explain what a
  CERT is and whom CERT-Bund and DFN-CERT serve.
  - Nachrichten: mitlesen, nicht abarbeiten
    Kept apart from advisories, as a list with language, what each is good for and the
    address. Edited sites: heise security, Security-Insider, The Hacker News, Dark Reading,
    TechCrunch (security section). Community links: Hacker News by Y Combinator. Warn that
    The Hacker News and Hacker News are different sites, point out sponsored content, and
    send the reader from the article to the vendor's advisory before acting.
  - Datenbanken: nachschlagen und vergleichen
    Each with its use, its limit and the address. For software you build: OSV.dev and the
    GitHub Advisory Database (OSV includes it, one is enough). For incidents: EuRepoC, VERIS
    Community Database, Verizon DBIR. Do not repeat NVD, EUVD, KEV and EPSS from 20.2. Say
    clearly that incident collections show examples and patterns, not how likely an attack
    on the reader is.
  - OpenBSD-Errata lesen
  - Die Falle mit der Versionsnummer
    Backported fixes, shown with a real Debian example.
- Entscheiden in fünf Minuten
  Four questions that lead to a deadline: immediately, 3 days, 2 weeks, next regular update.
  - Wenn es noch keine Korrektur gibt
    For the zero-day gap point to 6.6. The layers of the earlier chapters help here.
  - War schon jemand da?
- Suchen lassen: der Schwachstellenscan
  Greenbone.
  - Zwei Blickwinkel
    From outside and with login.
  - Der Bericht ist der Anfang
  - Ein kleines Werkzeug für Debian
    `debsecan`.
- Ein Updateplan
  From daily to yearly.
- Übung: Drei Meldungen, drei Entscheidungen

## Figures
- `entscheidung.svg`: Entscheidungsweg von der Meldung zur
  Maßnahme. Caption: „Vier Fragen führen zur Frist. Die meisten Meldungen enden
  bei der ersten.“

## Exercise
Part A has three invented advisories. Part B confirms or refutes three findings. Part C
orders them without the word CVSS. Part D subscribes to at most three sources of advisories
and one news site.

- Teil A: Entscheiden (30 Minuten)
- Teil B: Prüfen (45 Minuten)
- Teil C: Ordnen (15 Minuten)
- Teil D: Abonnieren (30 Minuten)

## Take care
The number 160 also appears in chapter @sicherheit-als-prozess. Take it from the same BSI report in both places.
State a share of EPSS scores only with its source and the date of the data.

## New terms
CVE (Common Vulnerabilities and Exposures), EUVD (European Vulnerability Database), CVSS
(Common Vulnerability Scoring System), KEV (Known Exploited Vulnerabilities), EPSS (Exploit
Prediction Scoring System), Warnmeldung (advisory), Errata (errata), CERT (Computer Emergency
Response Team), Schwachstellenscan (vulnerability scan), Backport (backport), Updateplan (patch management).

## Sources
- Help Net Security: NIST will enrich only highest-risk CVEs going forward, 16. April 2026, <https://www.helpnetsecurity.com/2026/04/16/nist-national-vulnerability-database-nvd-enrichment/>
- ENISA: European Vulnerability Database, <https://euvd.enisa.europa.eu>
- FIRST: Common Vulnerability Scoring System v4.0, User Guide, <https://www.first.org/cvss/>
- BSI: Warn- und Informationsdienst, <https://wid.cert-bund.de>
- CISA: Cybersecurity Alerts & Advisories, <https://www.cisa.gov/news-events/cybersecurity-advisories>
- OpenBSD 8.0 Errata, <https://www.openbsd.org/errata80.html>
- Debian Security Tracker, CVE-2024-6387, <https://security-tracker.debian.org/tracker/CVE-2024-6387>
- BSI: Open Vulnerability Assessment System (OpenVAS), <https://www.bsi.bund.de>
- Greenbone Community Containers, <https://greenbone.github.io/docs/latest/22.4/container/index.html>
- FIRST: Probability, Percentiles, and Binning. How to understand and interpret EPSS Scores, <https://www.first.org/epss/articles/prob_percentile_bins>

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
