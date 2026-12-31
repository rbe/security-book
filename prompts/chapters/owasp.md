# Web Applications and OWASP

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can assign the weaknesses of a web application to the
  ten OWASP risks and name a countermeasure for each risk.
- **Prerequisites:** Chapters @lab, @cryptography, @traffic-analysis and @monitoring. You practice
  only on the deliberately vulnerable application Juice Shop in the lab.

## Opening scene
A client sees `.../invoice?nr=1041` in the address bar, tries 1040 out of curiosity
and has another client's invoice. Everything else in this book was in place and did
not help.

## Outline and content
- A number in the address bar
- What OWASP is
  And that ZAP left it in 2023.
- The path of a request
  Everything that comes from the browser can be invented.
- The ten risks
  The Top 10:2025, each with the pattern *What it is*, *How to recognize it*, *What helps*.
  Short Python examples for A01, A05 and A10, the one for A05 really run with SQLite.
  A06 shows two clicks on one voucher, wrong and right, with measured numbers.
  Only the overview: A01 names CSRF and SSRF, A05 shows SQL injection and one paragraph on XSS, A07 the
  session. The other kinds of injection, and cookies, are in chapter @untrusted-input.
  - A01: Broken Access Control
  - A02: Security Misconfiguration
  - A03: Software Supply Chain Failures
  - A04: Cryptographic Failures
  - A05: Injection
  - A06: Insecure Design
  - A07: Authentication Failures
  - A08: Software or Data Integrity Failures
  - A09: Security Logging and Alerting Failures
  - A10: Mishandling of Exceptional Conditions
  - All ten at a glance
    A table that links each one to a chapter.
- Testing with ZAP
  Passive against active, the baseline scan in the lab.
  - What a scanner does not find
- If you do not write the program yourself
  ASVS in the contract, six questions to every vendor.
  - Having it tested: the IS web check
    From the BSI. One paragraph on cloud providers points to the C5 report in chapter @office-cloud.
    A box "Outside Germany", only in the English edition, says what to ask for instead.
  - Protection in front of it: the web proxy
    And the web application firewall.
- Exercise: Juice Shop

## Figures
- `request-path.svg`: A web request from the browser through web proxy and application to the
  database, with the ten risks Caption: "Where each of the ten risks arises on the path of a
  request."

## Exercise
The browser runs on `office` in the lab (section @building-the-lab), never on the reader's own computer.
Part A uses Juice Shop as a customer. Part B finds one example each for A01, A02 and A05.
Part C compares with ZAP.

- Part A: Getting to know it (20 minutes)
- Part B: Testing by yourself (60 minutes)
- Part C: Having it tested (30 minutes)
- Part D: Looking for traces (30 minutes)
- Part E: Checking a vendor (20 minutes)
- Part F: One voucher, two clicks (15 minutes)

A snapshot of `web` before Part A, the way back at the end.

## Take care
The ZAP image and Juice Shop come from the template. `admin` is not created anew.
Everything runs only against Juice Shop in the lab. Do not print solutions to its challenges
beyond a hint. Name the document and version for all OWASP content, because the lists change
between editions.
Two links to *Art of Coding*: `databases` at A05, `concurrency` at A06 (rules in `../book.md`).

## Tests
- `debian.sh`: the examples for injection and for the voucher with SQLite. Not covered: ZAP and Juice Shop.

## New terms
OWASP, access control, injection, cross-site scripting, security misconfiguration, software supply
chain, SBOM, insecure design, session, web application firewall, ASVS, IS web check.

## Sources
- OWASP Top 10:2025, <https://top10.owasp.org/2025/>
- ZAP: ZAP is no longer an OWASP project, <https://www.zaproxy.org/docs/nowaspzap/>
- ZAP Baseline Scan, <https://www.zaproxy.org/docs/docker/baseline-scan/>
- OWASP Web Security Testing Guide, version 4.2, <https://wstg.owasp.org/v4.2/>
- OWASP Application Security Verification Standard 5.0.0, <https://github.com/OWASP/ASVS>
- OWASP Cheat Sheet Series, <https://cheatsheetseries.owasp.org>
- BSI: Ein Praxis-Leitfaden für den IS-Webcheck, version 1.6, January 31, 2020, <https://epflicht.ulb.uni-bonn.de/download/pdf/594006> (a practical guide to the IS web check, in German)
