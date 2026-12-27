# Webanwendungen und OWASP

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du Schwächen einer Webanwendung den zehn
  OWASP-Risiken zuordnen und je Risiko eine Gegenmaßnahme nennen.
- **Prerequisites:** Kapitel @labor, @kryptografie, @netzverkehr-analysieren und @ueberwachen. Geübt wird ausschließlich an der absichtlich
  verwundbaren Anwendung Juice Shop im Labor.

## Opening scene
A customer sees `.../rechnung?nr=1041` in the address bar, tries 1040 out of curiosity
and has another customer's invoice. Everything else in this book was in place and did
not help.

## Outline and content
- Eine Zahl in der Adresszeile
- Was OWASP ist
  And that ZAP left it in 2023.
- Der Weg einer Anfrage
  Everything that comes from the browser can be invented.
- Die zehn Risiken
  The Top 10:2025, each with the pattern *Was es ist*, *Woran man es erkennt*, *Was hilft*.
  Short Python examples for A01, A05 and A10, the one for A05 really run with SQLite.
  Only the overview: A01 names CSRF and SSRF, A05 shows SQL injection and one paragraph on XSS, A07 the
  session. The other kinds of injection, and cookies, are in chapter @fremde-eingaben.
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
    A table that links each one to a chapter.
- Prüfen mit ZAP
  Passive against active, the baseline scan in the lab.
  - Was ein Scanner nicht findet
- Wenn du nicht selbst programmierst
  ASVS in the contract, six questions to every vendor.
  - Prüfen lassen: der IS-Webcheck
    From the BSI.
  - Cloud-Dienste einkaufen: BSI C5
    Reading a C5 report (type 1 and 2, duties of the customer).
  - Schutz davor: der Webproxy
    And the web application firewall.
- Übung: Juice Shop

## Figures
- `anfrageweg.svg`: Eine Webanfrage vom Browser über Webproxy
  und Anwendung zur Datenbank mit den zehn Risiken, jedes mit englischem Namen und deutscher Erklärung. Caption: „Wo auf dem Weg
  einer Anfrage welches der zehn Risiken entsteht.“

## Exercise
The browser runs on `buero` in the lab (section @das-labor-aufbau), never on the reader's own computer.
Part A uses Juice Shop as a customer. Part B finds one example each for A01, A02 and A05.
Part C compares with ZAP.

- Teil A: Kennenlernen (20 Minuten)
- Teil B: Selbst prüfen (60 Minuten)
- Teil C: Prüfen lassen (30 Minuten)
- Teil D: Spuren suchen (30 Minuten)
- Teil E: Anbieter prüfen (20 Minuten)

## Take care
Everything runs only against Juice Shop in the lab. Do not print solutions to its challenges
beyond a hint. Name the document and version for all OWASP content, because the lists change
between editions.

## New terms
OWASP (Open Worldwide Application Security Project), Zugriffskontrolle (access control),
Injection (injection), Cross-Site-Scripting (cross-site scripting, XSS), Fehlkonfiguration
(security misconfiguration), Software-Lieferkette (software supply chain), SBOM (software bill of materials), Unsicherer
Entwurf (insecure design), Sitzung (session), Web Application Firewall (web application
firewall, WAF), ASVS (Application Security Verification Standard), IS-Webcheck (web security
check), C5 (Cloud Computing Compliance Criteria Catalogue).

## Sources
- OWASP Top 10:2025, <https://top10.owasp.org/2025/>
- ZAP: ZAP is no longer an OWASP project, <https://www.zaproxy.org/docs/nowaspzap/>
- ZAP Baseline Scan, <https://www.zaproxy.org/docs/docker/baseline-scan/>
- OWASP Web Security Testing Guide, Version 4.2, <https://wstg.owasp.org/v4.2/>
- OWASP Application Security Verification Standard 5.0.0, <https://github.com/OWASP/ASVS>
- OWASP Cheat Sheet Series, <https://cheatsheetseries.owasp.org>
- BSI: Ein Praxis-Leitfaden für den IS-Webcheck, Version 1.6, 31. Januar 2020, <https://epflicht.ulb.uni-bonn.de/download/pdf/594006>
- BSI: Cloud Computing Compliance Criteria Catalogue (C5:2026), deutsche Fassung, Version 1.1.1, Erstveröffentlichung am 7. April 2026, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/CloudComputing/Anforderungskatalog/2026/C5_2026.pdf?__blob=publicationFile>
