# Der Webproxy als Türsteher

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du vor eine Webanwendung, die du nicht ändern
  kannst, einen Webproxy stellen, der Anfragen begrenzt, die Anmeldung davorsetzt,
  Angriffsmuster und Dateien prüft, und du kannst entscheiden, ob das Büro auch seinen
  ausgehenden Verkehr öffnen und prüfen soll.
- **Prerequisites:** Kapitel @labor, @schluessel-und-zertifikate, @dienste-einsperren, @owasp
  und @fremde-eingaben. Du brauchst auf dem Proxmox-Host weitere 4 GB Arbeitsspeicher und 20 GB
  Platz.

## Opening scene
The time recording program is from 2014, nobody maintains it, and everybody shall use it from
home. Jonas has no source code. Jonas can't change a comma in the application, but can put
somebody in front of it.

## Outline and content
- Ein Programm, das niemand mehr pflegt
- Eine Stelle, an der alles vorbeimuss
  Four stations and what each one misses. Two conditions: no way around, and headers from
  outside are claims.
- Der Türsteher im Labor
  A new machine `proxy` in the DMZ. Rules 16 to 18. All configuration is printed whole. The
  trap: one `proxy_set_header` in a block removes the inherited ones, measured.
  - Schritt 1: Die Maschine
  - Schritt 2: Regeln und Namen
  - Schritt 3: Ein Zertifikat
  - Schritt 4: Die Kopfzeilen
  - Schritt 5: Der Proxy
  - Schritt 6: Den Weg vorbei schließen
- Anfragen begrenzen
  Count by the address of the connection. 429 instead of 503. Dry run first.
- Die Anmeldung davorsetzen
  OAuth and OpenID Connect side by side, the flow in four steps.
  - Im Labor: Dex und OAuth2 Proxy
    Two files, handed in as secrets. Exact redirect address, PKCE, trusted proxies.
    CVE-2026-40575 as the warning.
  - Was die Anmeldung nicht löst
- Angriffsmuster erkennen
  Coraza with CRS 4. Table: watch and block. The foreign basket passes.
  - Einführen in vier Schritten
    Watch, false alarms with one narrow exception, block, stricter levels.
- Dateien von Fremden prüfen
  What ClamAV reports as OK. One signature of our own shows how a scanner works.
  - Eine Annahme, die prüft
    `annahme.py` whole, as a fenced service. No scanner, no upload.
- Den ausgehenden Verkehr prüfen
  Forward proxy that opens TLS.
  - Lohnt sich das?
    For and against. The book advises the small office not to.
  - Was vorher geklärt sein muss
    Works council, openness, private use, impact assessment, exceptions.
  - Im Labor: Squid mit Virenscanner
    `peek`, `splice`, `bump`; the bank stays closed; the log shows the difference.
- Übung: Erst messen, dann glauben

## Figures
- `stationen.svg`: Eine Anfrage geht durch vier Prüfungen am Webproxy, bevor sie die Anwendung
  erreicht. Der direkte Weg ist gesperrt. Caption: „Vier Stationen vor einer Anwendung. Alle
  vier sind wertlos, wenn jemand außen herumgehen kann.“
- `tls-oeffnen.svg`: Der prüfende Proxy zwischen Arbeitsplatz und Internet: Für die meisten
  Seiten sind es zwei verschlüsselte Strecken mit offenem Text dazwischen. Die Verbindung zur
  Bank läuft ungeöffnet hindurch. Caption: „Aus einer verschlüsselten Strecke werden zwei.
  Dazwischen liegt alles offen, auch Passwörter.“

## Exercise
On `proxy`, with the Juice Shop as the application nobody can change. Every part has a
counter-check: around the proxy, a forged header, a foreign basket, a scanner that is stopped.

- Teil A: Der Weg vorbei (30 Minuten)
- Teil B: Die Anmeldung (60 Minuten)
- Teil C: Muster (45 Minuten)
- Teil D: Dateien (30 Minuten)
- Teil E: Den Weg hinaus öffnen (60 Minuten)

## Take care
No instructions for getting past a WAF. The part on opening TLS is not legal advice. Say that
the direct way to the internet (rule 23) stays open until only `proxy` may go out. The virus
test file is a harmless text with a signature of our own.

## Tests
- `debian.sh`: login, headers and the header trap, both limits, the table and the exception for
  the web application firewall, the table for the virus scanner, uploads, the table for the way
  out through Squid, no way around the proxy, parts B to E of the exercise. Not covered: a
  browser, the Juice Shop itself (a small program stands for it), Podman (only the files of the
  images are used), the units of systemd, the rules for pf, the large database of ClamAV.

## New terms
Rate Limiting (rate limiting), OpenID Connect (OpenID Connect, OIDC), PKCE (Proof Key for Code
Exchange), Core Rule Set (core rule set, CRS), Forward Proxy (forward proxy), TLS Inspection
(TLS inspection), ICAP (Internet Content Adaptation Protocol).

## Sources
- IETF: RFC 9700, Best Current Practice for OAuth 2.0 Security, Abschnitte 2.1 und 4.13, <https://rfc-editor.org/rfc/rfc9700.html>
- nginx: Module ngx_http_proxy_module, <https://nginx.org/en/docs/http/ngx_http_proxy_module.html>
- nginx: Module ngx_http_limit_req_module, <https://nginx.org/r/limit_req>
- OpenID Foundation: How OpenID Connect Works, <https://openid.net/foundation/how-connect-works/>
- nginx: Module ngx_http_oidc_module, <https://nginx.org/en/docs/http/ngx_http_oidc_module.html>
- OSV: CVE-2026-40575, <https://osv.dev/vulnerability/CVE-2026-40575>
- OWASP CRS: Migrating CRS 3 to 4, Part 7: Engines, 11. Mai 2026, <https://coreruleset.org/20260511/migrating-crs-3-to-4-part-7-engines/>
- WAFFLED: Exploiting Parsing Discrepancies to Bypass Web Application Firewalls, 2025 (Zusammenfassung), <https://arxiv.org/abs/2503.10846v1>
- BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine APP.3.2 und NET.3.2, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
- § 87 BetrVG, <https://www.gesetze-im-internet.de/betrvg/__87.html>
- UIMC: Privatnutzung, Bericht über das Hinweispapier der Bundesnetzagentur, 28. Oktober 2025, <https://www.uimc.de/privatnutzung-bnetzag/>
- de lege data: Bericht über den Jahresbericht 2024 der LDI NRW, Juli 2024, <https://www.delegedata.de/2024/07/endlich-keine-anwendbarkeit-des-fernmeldegeheimnisses-fuer-arbeitgeber-bei-erlaubter-geduldeter-privater-nutzung-von-betrieblichen-e-mail-oder-internetdiensten-datenschutzbehoerde-nrw/>
- Squid: ssl_bump, <http://www.squid-cache.org/Doc/config/ssl_bump/>
