# Chapter 18: Webanwendungen und OWASP

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/18-owasp/content/18-owasp.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du Schwächen einer
  Webanwendung den zehn OWASP-Risiken zuordnen und je Risiko eine Gegenmaßnahme
  nennen.
- **Prerequisites (as printed):** Kapitel 2, 5, 6 und 16. Geübt wird
  ausschließlich an der absichtlich verwundbaren Anwendung Juice Shop im Labor.
- **Length in the first edition:** about 3,200 words

## Opening scene
A customer sees `.../rechnung?nr=1041` in the address bar, tries 1040 out of curiosity
and has another customer's invoice. Everything else in this book was in place and did
not help.

## What the chapter must cover
- What OWASP is (and that ZAP left it in 2023); the path of a request; everything that
  comes from the browser can be invented.
- All ten categories of the Top 10:2025 with the pattern *Was es ist*, *Woran man es
  erkennt*, *Was hilft*. Short Python examples for A01, A05 and A10, the one for A05
  really run with SQLite. A closing table links each one to a chapter.
- ZAP: passive against active, the baseline scan in the lab, what a scanner misses.
- For those who do not program: ASVS in the contract, six questions to every vendor,
  the IS-Webcheck of the BSI, reading a C5 report (type 1 and 2, duties of the
  customer), the web proxy and web application firewall.

## Outline
- 18.1 Eine Zahl in der Adresszeile
- 18.2 Was OWASP ist
- 18.3 Der Weg einer Anfrage
- 18.4 Die zehn Risiken
  - A01: Broken Access Control (fehlerhafte Zugriffskontrolle)
  - A02: Security Misconfiguration (Fehlkonfiguration)
  - A03: Software Supply Chain Failures (Schwächen in der Lieferkette)
  - A04: Cryptographic Failures (Schwächen bei der Verschlüsselung)
  - A05: Injection (Einschleusen von Befehlen)
  - A06: Insecure Design (unsicherer Entwurf)
  - A07: Authentication Failures (Schwächen bei der Anmeldung)
  - A08: Software or Data Integrity Failures (fehlende Prüfung auf Unversehrtheit)
  - A09: Security Logging and Alerting Failures (fehlende Protokolle und Alarme)
  - A10: Mishandling of Exceptional Conditions (falscher Umgang mit Ausnahmefällen)
  - Alle zehn auf einen Blick
- 18.5 Prüfen mit ZAP
  - Was ein Scanner nicht findet
- 18.6 Wenn du nicht selbst programmierst
  - Prüfen lassen: der IS-Webcheck
  - Cloud-Dienste einkaufen: BSI C5
  - Schutz davor: der Webproxy
- 18.7 Übung: Juice Shop
- 18.8 Zusammenfassung

## Figures
- `anfrageweg.svg` (Abbildung 18.1): Eine Webanfrage vom Browser über Webproxy
  und Anwendung zur Datenbank mit den zehn Risiken. Caption: „Wo auf dem Weg
  einer Anfrage welches der zehn Risiken entsteht.“

## Exercise
The browser runs on `buero` in the lab (section 2.7), never on the reader's own computer.
Use Juice Shop as a customer, find one example each for A01, A02 and A05,
compare with ZAP, look for traces, question a vendor.

Parts as printed: Teil A: Kennenlernen (20 Minuten); Teil B: Selbst prüfen (60 Minuten); Teil C: Prüfen lassen (30 Minuten); Teil D: Spuren suchen (30 Minuten); Teil E: Anbieter prüfen (20 Minuten).

## Take care
Everything runs only against Juice Shop in the lab. Do not print solutions to its challenges beyond a hint.

## New terms
OWASP (Open Worldwide Application Security Project), Zugriffskontrolle (access
control), Injection (injection), Cross-Site-Scripting (cross-site scripting,
XSS), Fehlkonfiguration (security misconfiguration), Software-Lieferkette
(software supply chain), Unsicherer Entwurf (insecure design), Sitzung
(session), Web Application Firewall (web application firewall, WAF), ASVS (Application Security Verification Standard), IS-Webcheck (web
security check), C5 (Cloud Computing Compliance Criteria Catalogue).

## Sources of the first edition
Open each one again and check whether there is a newer version.

- OWASP Top 10:2025, <https://top10.owasp.org/2025/>
- ZAP: ZAP is no longer an OWASP project, <https://www.zaproxy.org/docs/nowaspzap/>
- ZAP Baseline Scan, <https://www.zaproxy.org/docs/docker/baseline-scan/>
- OWASP Web Security Testing Guide, Version 4.2, <https://wstg.owasp.org/v4.2/>
- OWASP Application Security Verification Standard 5.0.0, <https://github.com/OWASP/ASVS>
- OWASP Cheat Sheet Series, <https://cheatsheetseries.owasp.org>
- BSI: Ein Praxis-Leitfaden für den IS-Webcheck, Version 1.6, 31. Januar 2020, <https://epflicht.ulb.uni-bonn.de/download/pdf/594006>
- BSI: Cloud Computing Compliance Criteria Catalogue (C5:2026), deutsche Fassung, Version 1.1.1, Erstveröffentlichung am 7. April 2026, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/CloudComputing/Anforderungskatalog/2026/C5_2026.pdf?__blob=publicationFile>
