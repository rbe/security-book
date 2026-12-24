# Chapter 21: Reagieren und verbessern

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du bei einem Sicherheitsvorfall in der
  richtigen Reihenfolge handeln und besitzt eine Notfallkarte und einen Jahresplan.
- **Prerequisites:** Kapitel 1, 10, 15 und 17.
- **Length:** about 2,800 words

## Opening scene
Friday, 16:40. The alarm from chapter 17 appears on Jonas's phone: a connection from the
DMZ into the LAN was blocked, the twelfth in five minutes. He is about to do the wrong
things: switch off, update, delete, hope.

## Outline and content
- 21.1 Freitag, 16:40 Uhr
- 21.2 Ereignis oder Vorfall?
  Three levels (gering, ernst, Notfall) and who decides.
- 21.3 Der Ablauf
  - Schritt 1: Erkennen und bestätigen
  - Schritt 2: Eindämmen
    Disconnect, do not switch off; block an address in pf and end its states in both
    directions.
  - Schritt 3: Spuren sichern
    Snapshot with memory.
  - Schritt 4: Wiederherstellen
    Rebuild, do not clean.
  - Schritt 5: Auswerten
    Without blame.
- 21.4 Melden
  A table with recipient, trigger and deadline (DSGVO 72 hours, BSI-Gesetz 24 and 72 hours
  and one month, insurance, partners).
  - Anzeige
    Police contact points (ZAC).
  - Lösegeld
- 21.5 Reden
  One person speaks, a draft for the first day.
- 21.6 Die Notfallkarte
- 21.7 Der Jahresplan
  Collects every recurring check that the earlier chapters ask for, with its chapter number.
- 21.8 Übung: Der Vorfall am Tisch

## Figures
- `ablauf.svg`: Fünf Schritte vom Erkennen bis zum Auswerten
  mit den Aufgaben von Technik und Leitung. Caption: „Technik und Leitung
  arbeiten gleichzeitig. Jeder Schritt hat auf beiden Seiten eine Aufgabe.“

## Exercise
Part C writes the one-page card from what part A and B showed.

- Teil A: Durchspielen (60 Minuten)
- Teil B: Lücken notieren (15 Minuten)
- Teil C: Notfallkarte (30 Minuten)
- Teil D: Jahresplan (30 Minuten)

## Take care
Check deadlines against the text of the laws.

## New terms
Sicherheitsvorfall (security incident), Eindämmung (containment), Beweissicherung (evidence
preservation), Nachbereitung (lessons learned).

## Sources
- NIST SP 800-61 Revision 3: Incident Response Recommendations and Considerations for Cybersecurity Risk Management, April 2025, <https://csrc.nist.gov/pubs/sp/800/61/r3/final>
- Europäischer Datenschutzausschuss: Leitfaden für kleine Unternehmen, Datenschutzverletzungen, <https://edpb.europa.eu/sme-data-protection-guide/data-breaches_de>
- Zentrale Ansprechstellen Cybercrime der Polizeien, <https://www.allianz-fuer-cybersicherheit.de/ACS/ZACs>
- Polizei Nordrhein-Westfalen: Informationsblatt Ransomware, 2022, <https://polizei.nrw>
- BSI: IT-Notfallkarte „Verhalten bei IT-Notfällen“, <https://www.bsi.bund.de>
- BSI-Gesetz, § 32 Meldepflichten, <https://www.gesetze-im-internet.de/bsig_2025/__32.html>
- BSI-Gesetz, § 28 Besonders wichtige Einrichtungen und wichtige Einrichtungen, <https://www.gesetze-im-internet.de/bsig_2025/__28.html>
