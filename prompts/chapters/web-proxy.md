# The Web Proxy as a Doorkeeper

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can put a web proxy in front of a web application that
  you cannot change. The proxy limits requests, puts a login in front, and checks attack patterns
  and files. You can also decide whether the office should open and check its outgoing traffic
  too.
- **Prerequisites:** Chapters @lab, @keys-and-certificates, @confining-services, @owasp and
  @untrusted-input. On the Proxmox host, you need another 4 GB of memory and 20 GB of space.

## Opening scene
The time recording program is from 2014, nobody maintains it, and everybody shall use it from
home. Jonas has no source code. Jonas can't change a comma in the application, but can put
somebody in front of it.

## Outline and content
- A program nobody maintains any more
- One place that everything has to pass
  Four stations and what each one misses. Two conditions: no way around, and headers from
  outside are claims.
- The doorkeeper in the lab
  A new machine `proxy` in the DMZ. Rules 16 to 18. All configuration is printed completely, long files in pieces. The
  trap: one `proxy_set_header` in a block removes the inherited ones, measured.
  - Step 1: The machine
  - Step 2: Rules and names
  - Step 3: A certificate
  - Step 4: The headers for the application
  - Step 5: What the proxy adds to the answers
    `answers.conf`: HSTS (explained, one day first), `nosniff`, `frame-ancestors`, the full Content
    Security Policy only as Report-Only, `proxy_cookie_flags`. What each line can break.
  - Step 6: The proxy
  - Step 7: Closing the way past
- Limiting requests
  Count by the address of the connection. 429 instead of 503. Dry run first.
- Putting the login in front
  OAuth and OpenID Connect side by side, the flow in four steps.
  - In the lab: Dex and OAuth2 Proxy
    Two files, handed in as secrets. Exact redirect address, PKCE, trusted proxies.
    CVE-2026-40575 as the warning.
  - What the login does not solve
- Detecting attack patterns
  Coraza with CRS 4. Table: watch and block. The foreign basket passes.
  - Introducing it in four steps
    Watch, false alarms with one narrow exception, block, stricter levels.
- Checking files from strangers
  What ClamAV reports as OK. One signature of our own shows how a scanner works.
  - An intake that checks
    `intake.py` whole, as a fenced service. No scanner, no upload.
- Checking outgoing traffic
  Forward proxy that opens TLS.
  - Is it worth it?
    For and against. The book advises the small office not to.
  - What must be settled beforehand
    Works council, openness, private use, impact assessment, exceptions.
    A box "Outside Germany", only in the English edition, says what holds elsewhere.
  - In the lab: Squid with a virus scanner
    `peek`, `splice`, `bump`; the bank stays closed; the log shows the difference.
- Exercise: Measure first, then believe

## Figures
- `stations.svg`: A request goes through four checks at the web proxy before it reaches the
  application. The direct way is blocked Caption: "Four stations in front of an application. All
  four are worthless if somebody can walk around them."
- `opening-tls.svg`: The inspecting proxy between workplace and internet: for most sites there are
  two encrypted stretches with open text in between. The connection to the bank passes through
  unopened Caption: "One encrypted stretch becomes two. In between, everything is open, passwords
  included."

## Exercise
On `proxy`, with the Juice Shop as the application nobody can change. Every part has a
counter-check: around the proxy, a forged header, a foreign basket, a scanner that is stopped.

- Part A: The way past and the answers (40 minutes)
- Part B: The login (60 minutes)
- Part C: Patterns (45 minutes)
- Part D: Files (30 minutes)
- Part E: Opening the way out (60 minutes)

## Take care
No instructions for getting past a WAF. The part on opening TLS is not legal advice. Say that
the direct way to the internet (rule 23) stays open until only `proxy` may go out. The virus
test file is a harmless text with a signature of our own.

## Tests
- `debian.sh`: login, headers and the header trap, the lines added to the answers, both limits, the table and the exception for
  the web application firewall, the table for the virus scanner, uploads, the table for the way
  out through Squid, no way around the proxy, parts B to E of the exercise. Not covered: a
  browser, the Juice Shop itself (a small program stands for it), Podman (only the files of the
  images are used), the units of systemd, the rules for pf, the large database of ClamAV.

## New terms
HTTP Strict Transport Security, rate limiting, OpenID Connect, PKCE, Core Rule Set, forward proxy, TLS inspection, ICAP.

## Sources
- IETF: RFC 9700, Best Current Practice for OAuth 2.0 Security, sections 2.1 and 4.13, <https://rfc-editor.org/rfc/rfc9700.html>
- MDN: Strict-Transport-Security, <https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Strict-Transport-Security>. Further header lines are in the HTTP Headers Cheat Sheet by OWASP, <https://cheatsheetseries.owasp.org/cheatsheets/HTTP_Headers_Cheat_Sheet.html>
- nginx: Module ngx_http_headers_module, <https://nginx.org/en/docs/http/ngx_http_headers_module.html>
- nginx: Module ngx_http_proxy_module, <https://nginx.org/en/docs/http/ngx_http_proxy_module.html>
- nginx: Module ngx_http_limit_req_module, <https://nginx.org/r/limit_req>
- OpenID Foundation: How OpenID Connect Works, <https://openid.net/foundation/how-connect-works/>
- nginx: Module ngx_http_oidc_module, <https://nginx.org/en/docs/http/ngx_http_oidc_module.html>
- OSV: CVE-2026-40575, <https://osv.dev/vulnerability/CVE-2026-40575>
- OWASP CRS: Migrating CRS 3 to 4, Part 7: Engines, May 11, 2026, <https://coreruleset.org/20260511/migrating-crs-3-to-4-part-7-engines/>
- WAFFLED: Exploiting Parsing Discrepancies to Bypass Web Application Firewalls, 2025 (abstract), <https://arxiv.org/abs/2503.10846v1>
- BSI: IT-Grundschutz-Kompendium, Edition 2023, modules APP.3.2 and NET.3.2, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4> (in German)
- Section 87 BetrVG, <https://www.gesetze-im-internet.de/betrvg/__87.html> (in German)
- UIMC: Privatnutzung, report on the guidance paper of the Federal Network Agency, October 28, 2025, <https://www.uimc.de/privatnutzung-bnetzag/> (private use at work, in German)
- de lege data: report on the 2024 annual report of the data protection authority of North Rhine-Westphalia, July 2024, <https://www.delegedata.de/2024/07/endlich-keine-anwendbarkeit-des-fernmeldegeheimnisses-fuer-arbeitgeber-bei-erlaubter-geduldeter-privater-nutzung-von-betrieblichen-e-mail-oder-internetdiensten-datenschutzbehoerde-nrw/> (in German)
- Squid: ssl_bump, <http://www.squid-cache.org/Doc/config/ssl_bump/>
