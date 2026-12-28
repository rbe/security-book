# What You May Test

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can say for every device in your network whether you
  may test it and who else has to agree, and you can get that consent in writing.
- **Prerequisites:** Chapter @risks. You need only something to write with.

## Opening scene
On a Friday Jonas scans the network of the whole building, which two other companies
share. He finds a storage device at the tax office upstairs, logs in with the factory
password, warns them on Monday, and gets a letter from a lawyer. A printer is down too.
He crossed three borders without noticing.

## Outline and content
- Well meant and still forbidden
- The most important laws
  §§ 202a, 202b, 202c, 303a and 303b StGB in one table with an example each.
  - The word on which everything depends: "unauthorized"
  - Are the tools themselves forbidden?
    The 2009 decision of the Bundesverfassungsgericht.
  - Does it protect you that you only wanted to help?
    The state of the reform for security research.
  - And a simple port scan?
    A box "Outside Germany", only in the English edition, names laws of this kind in other
    countries.
- Who can give permission at all?
  A table by situation, university and hoster included.
  - Four questions before every test
  - What you can test right away
    Which devices at home and in the office need nobody's consent, as a table.
- The written permission
  A one-page template as text.
  - Hiring professionals: the IS penetration test
    What to agree when you buy one, according to the BSI guide.
- Data you see along the way
  TDDDG and data protection.
  - If you find a gap by chance
    With the BSI reporting form.
    A box "Outside Germany", only in the English edition, points to the coordinated disclosure of
    the national authority.
- Exercise: The checklist for your network

## Figures
- `four-questions.svg`: Four questions one after the other: permission, scope, failure and data.
  Four times yes leads to the test, every no leads back to clearing things up Caption: "A single
  no is enough, and the test waits."

## Exercise
The list says for every device who owns it, who runs it, whose data it holds and whether the
reader may test it. Chapter @nmap uses it. Part C has four cases. The proof: somebody who was not
there can say for three addresses whether testing is allowed; one of them is on no list, and the
answer is no.

- Part A: What belongs to whom? (20 minutes)
- Part B: Permission (20 minutes)
- Part C: Decide (10 minutes)

## Take care
This chapter belongs to part II. It needs no lab; for trying things out, invented people and test
data are enough. State openly that no lawyer reviewed it.

## New terms
permission to test, scope, IS penetration test.

## Sources
The Federal Ministry of Justice offers an English translation of the Criminal Code at <https://www.gesetze-im-internet.de/englisch_stgb/>. It is not official and may be behind the German text.

- § 202a StGB (in German), <https://www.gesetze-im-internet.de/stgb/__202a.html>
- § 202b StGB (in German), <https://www.gesetze-im-internet.de/stgb/__202b.html>
- § 202c StGB (in German), <https://www.gesetze-im-internet.de/stgb/__202c.html>
- § 303a StGB (in German), <https://www.gesetze-im-internet.de/stgb/__303a.html>
- § 303b StGB (in German), <https://www.gesetze-im-internet.de/stgb/__303b.html>
- Federal Constitutional Court (Bundesverfassungsgericht), order of May 18, 2009, 2 BvR 2233/07 and others, press release no. 67/2009 (in German), <https://www.bundesverfassungsgericht.de/SharedDocs/Pressemitteilungen/DE/2009/bvg09-067.html>
- Federal Ministry of Justice: Referentenentwurf zur Modernisierung des Computerstrafrechts (draft bill on computer crime, in German), November 2024, information paper at <https://www.bmjv.de>
- Gesellschaft für Informatik: Policy Brief zur Reform des Computerstrafrechts (in German), October 14, 2026, <https://gi.de/meldung/policy-brief-reform-des-computerstrafrechts>
- Nmap Network Scanning, section "Legal Issues", <https://nmap.org/book/legal-issues.html>
- DFN association: Benutzungsordnung DFNInternet (rules of use, in German), section 3.1, <https://www.dfn.de/dienste/network-and-communication-services/dfninternet/benutzungsordnung-dfninternet>
- BSI: Ein Praxis-Leitfaden für IS-Penetrationstests (guide to penetration tests, in German), version 1.2, November 2016, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Sicherheitsberatung/Pentest_Webcheck/Leitfaden_Penetrationstest.pdf>
- § 3 TDDDG (in German), <https://www.gesetze-im-internet.de/ttdsg/__3.html>
- BSI: Schwachstelle melden (reporting a vulnerability, in German), <https://www.bsi.bund.de/Schwachstellenmeldung>; the legal basis is § 5 BSIG (in German), <https://www.gesetze-im-internet.de/bsig_2025/__5.html>
