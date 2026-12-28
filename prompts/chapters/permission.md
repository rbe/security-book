# Was du testen darfst

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du für jedes Gerät in deinem Netz sagen, ob du
  es prüfen darfst und wer sonst zustimmen muss, und du kannst dir diese Zustimmung schriftlich
  holen.
- **Prerequisites:** Kapitel @risks. Du brauchst nur etwas zu schreiben.

## Opening scene
On a Friday Jonas scans the network of the whole building, which two other companies
share. He finds a storage device at the tax office upstairs, logs in with the factory
password, warns them on Monday, and gets a letter from a lawyer. A printer is down too.
He crossed three borders without noticing.

## Outline and content
- Gut gemeint und trotzdem verboten
- Die wichtigsten Vorschriften
  §§ 202a, 202b, 202c, 303a and 303b StGB in one table with an example each.
  - Das Wort, an dem alles hängt: „unbefugt“
  - Sind die Werkzeuge selbst verboten?
    The 2009 decision of the Bundesverfassungsgericht.
  - Schützt es, wenn man nur helfen will?
    The state of the reform for security research.
  - Und ein einfacher Portscan?
- Wer darf überhaupt erlauben?
  A table by situation, university and hoster included.
  - Vier Fragen vor jedem Test
  - Was du sofort prüfen kannst
    Which devices at home and in the office need nobody's consent, as a table.
- Die schriftliche Erlaubnis
  A one-page template as text.
  - Fachleute beauftragen: der IS-Penetrationstest
    What to agree when you buy one, according to the BSI guide.
- Daten, die du nebenbei siehst
  TDDDG and data protection.
  - Wenn du zufällig eine Lücke findest
    With the BSI reporting form.
- Übung: Die Prüfliste für dein Netz

## Figures
- `four-questions.svg`: Vier Fragen nacheinander: Erlaubnis, Umfang, Ausfall und Daten. Viermal Ja
  führt zum Test, jedes Nein zurück zum Klären. Caption: „Ein einziges Nein genügt, und der Test
  wartet.“

## Exercise
The list says for every device who owns it, who runs it, whose data it holds and whether the
reader may test it. Chapter @nmap uses it. Part C has four cases. The proof: somebody who was not
there can say for three addresses whether testing is allowed; one of them is on no list, and the
answer is no.

- Teil A: Wem gehört was? (20 Minuten)
- Teil B: Erlaubnis (20 Minuten)
- Teil C: Entscheiden (10 Minuten)

## Take care
This chapter belongs to part II. It needs no lab; for trying things out, invented people and test
data are enough. State openly that no lawyer reviewed it.

## New terms
Testerlaubnis (permission to test), Testumfang (scope), IS-Penetrationstest (penetration test).

## Sources
- § 202a StGB, <https://www.gesetze-im-internet.de/stgb/__202a.html>
- § 202b StGB, <https://www.gesetze-im-internet.de/stgb/__202b.html>
- § 202c StGB, <https://www.gesetze-im-internet.de/stgb/__202c.html>
- § 303a StGB, <https://www.gesetze-im-internet.de/stgb/__303a.html>
- § 303b StGB, <https://www.gesetze-im-internet.de/stgb/__303b.html>
- Bundesverfassungsgericht, Beschluss vom 18. Mai 2009, 2 BvR 2233/07 u. a., Pressemitteilung Nr. 67/2009, <https://www.bundesverfassungsgericht.de/SharedDocs/Pressemitteilungen/DE/2009/bvg09-067.html>
- Bundesministerium der Justiz: Referentenentwurf zur Modernisierung des Computerstrafrechts, November 2024, Informationspapier auf <https://www.bmjv.de>
- Gesellschaft für Informatik: Policy Brief zur Reform des Computerstrafrechts, 14. Oktober 2026, <https://gi.de/meldung/policy-brief-reform-des-computerstrafrechts>
- Nmap Network Scanning, Abschnitt „Legal Issues“, <https://nmap.org/book/legal-issues.html>
- DFN-Verein: Benutzungsordnung DFNInternet, Abschnitt 3.1, <https://www.dfn.de/dienste/network-and-communication-services/dfninternet/benutzungsordnung-dfninternet>
- BSI: Ein Praxis-Leitfaden für IS-Penetrationstests, Version 1.2, November 2016, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Sicherheitsberatung/Pentest_Webcheck/Leitfaden_Penetrationstest.pdf>
- § 3 TDDDG, <https://www.gesetze-im-internet.de/ttdsg/__3.html>
- BSI: Schwachstelle melden, <https://www.bsi.bund.de/Schwachstellenmeldung>; Rechtsgrundlage ist § 5 BSIG, <https://www.gesetze-im-internet.de/bsig_2025/__5.html>
