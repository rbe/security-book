# Chapter 23: Reagieren und verbessern

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du bei einem Sicherheitsvorfall in der
  richtigen Reihenfolge handeln und besitzt eine Notfallkarte, einen Plan für den
  Notbetrieb und einen Jahresplan.
- **Prerequisites:** Kapitel 1, 11, 16 und 19.

## Opening scene
Friday, 16:40. The alarm from chapter 19 appears on Jonas's phone: a connection from the
DMZ into the LAN was blocked, the twelfth in five minutes. He is about to do the wrong
things: switch off, update, delete, hope.

## Outline and content
- 23.1 Freitag, 16:40 Uhr
- 23.2 Ereignis oder Vorfall?
  Three levels (gering, ernst, Notfall) and who decides.
- 23.3 Der Ablauf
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
- 23.4 Melden
  A table with recipient, trigger and deadline (DSGVO 72 hours, BSI-Gesetz 24 and 72 hours
  and one month, insurance, partners).
  - NIS-2: mehr als melden
    The ten points of § 30 (2) BSIG with the chapter that covers each, and what § 38 asks of
    the management. Say where the book covers a point only in part.
  - Anzeige
    Police contact points (ZAC).
  - Lösegeld
- 23.5 Reden
  One person speaks, a draft for the first day.
- 23.6 Die Notfallkarte
  One printed page: start a log, whom to call, disconnect but do not switch off, delete nothing
  and pay nothing, who helps, deadlines, where the sealed envelope with the passwords lies.
- 23.7 Arbeiten, während die IT steht
  A table per service: longest bearable outage, substitute until then, order of restoring.
  Dependencies between services, a paper folder.
  - Wenn nur der Strom weg ist
    UPS, tested once a year.
- 23.8 Der Jahresplan
  Collects every recurring check that the earlier chapters ask for, with its chapter number.
- 23.9 Wo anfangen?
  A real network that has grown for years. The rows of the first two tables have "Fertig, wenn"
  and the chapter.
  - Die erste Woche
    By day: restore a file, a copy off the network, second factor, updates, call-back rule and
    emergency card. No firewall rule yet.
  - Der erste Monat
    By week: inventory, tidying up, a network for guests and old devices, the list of risks.
  - Das erste Vierteljahr
    The larger things in order: backup, shared drives, zones, alarms.
  - Damit niemand flucht
    How to change things without stopping the work.
- 23.10 Übung: Der Vorfall am Tisch

## Figures
- `ablauf.svg`: Fünf Schritte vom Erkennen bis zum Auswerten
  mit den Aufgaben von Technik und Leitung, die Schritte auch auf Englisch. Caption: „Technik und Leitung
  arbeiten gleichzeitig. Jeder Schritt hat auf beiden Seiten eine Aufgabe.“

## Exercise
Part A reads six situations aloud. Part C writes the one-page card from what part A and B
showed. Part D tries one substitute for real. Part E starts with the first week from 23.9.

- Teil A: Durchspielen (60 Minuten)
- Teil B: Lücken notieren (15 Minuten)
- Teil C: Notfallkarte (30 Minuten)
- Teil D: Ein Tag ohne Server (45 Minuten)
- Teil E: Jahresplan (30 Minuten)

## Take care
Check deadlines against the text of the laws. The box "Zum Stand" says that they hold for
Germany and are no legal advice.

## New terms
Sicherheitsvorfall (security incident), Eindämmung (containment), Beweissicherung (evidence
preservation), Nachbereitung (lessons learned), Notbetrieb (fallback operation),
NIS-2 (NIS 2 Directive).

## Sources
- NIST SP 800-61 Revision 3: Incident Response Recommendations and Considerations for Cybersecurity Risk Management, April 2025, <https://csrc.nist.gov/pubs/sp/800/61/r3/final>
- Europäischer Datenschutzausschuss: Leitfaden für kleine Unternehmen, Datenschutzverletzungen, <https://edpb.europa.eu/sme-data-protection-guide/data-breaches_de>
- Zentrale Ansprechstellen Cybercrime der Polizeien, <https://www.allianz-fuer-cybersicherheit.de/ACS/ZACs>
- Polizei Nordrhein-Westfalen: Informationsblatt Ransomware, 2022, <https://polizei.nrw>
- BSI: IT-Notfallkarte „Verhalten bei IT-Notfällen“, <https://www.bsi.bund.de>
- BSI-Gesetz, § 32 Meldepflichten, <https://www.gesetze-im-internet.de/bsig_2025/__32.html>
- BSI-Gesetz, § 28 Besonders wichtige Einrichtungen und wichtige Einrichtungen, <https://www.gesetze-im-internet.de/bsig_2025/__28.html>
- BSI-Gesetz, § 30 Risikomanagementmaßnahmen, <https://www.gesetze-im-internet.de/bsig_2025/__30.html>
- BSI-Gesetz, § 38 Pflichten der Geschäftsleitung, <https://www.gesetze-im-internet.de/bsig_2025/__38.html>
