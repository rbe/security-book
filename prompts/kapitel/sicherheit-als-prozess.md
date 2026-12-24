# Sicherheit als Prozess

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du für dein Netz die fünf größten Risiken
  benennen, bewerten und nach Dringlichkeit ordnen.
- **Prerequisites:** keine. Du brauchst nur etwas zu schreiben und etwa eine Stunde für die
  Übung.

## Opening scene
An office with twelve staff buys a good firewall. Four months later all project files
are encrypted: an attachment that looked like an invoice, outgoing traffic that was
allowed, a drive everybody could write to, and the backup on the same drive. Four
circumstances, not one mistake. The firewall worked without a fault.

## Outline and content
- Warum eine Firewall allein nicht reicht
- Was geschützt werden soll: die Schutzziele
  The Schutzziele and how they compete.
  - Die Ziele stehen in Konkurrenz
  - Schutzbedarf: Wie schlimm wäre es?
    Two levels, normal and hoch, as in Grundschutz++.
  - Schutzklassen: Wie wird vernichtet?
    With the Sicherheitsstufen from DIN 66399, and why Schutzklasse and Schutzbedarf are not
    the same thing.
  - Drei Wörter, die leicht verrutschen
- Bedrohung, Schwachstelle, Risiko
  Told apart with one sentence pattern that the exercise reuses.
  - Was das für die Praxis heißt
- Wer greift an?
  Groups with motive and typical way in.
  - „Bei uns ist doch nichts zu holen“
  - Versehen zählen mit
- Das Bedrohungsmodell: vier Fragen
  - Grenzen ziehen
- Risiken bewerten
  The four levels of frequency and damage and the matrix from BSI-Standard 200-3; a column
  "Einstufung" and a column "Nachweis".
  - Typische Fehler beim Bewerten
- Vier Arten, mit einem Risiko umzugehen
  Management can accept only risks it carries itself; for harm to other people point to
  section @eine-risikoanalyse-zwei-fragen.
- Gestaffelte Verteidigung
- Nutzen und Aufwand abwägen
- Der Kreislauf
  - Wie oft dreht sich der Kreis?
  - Wenn du es gründlicher brauchst: Grundschutz++
    BSI-Standard 300-1, the user catalogue as an open OSCAL file, one query with `jq`, a
    small mapping table to the chapters of this book, and a box on how long the old
    Kompendium still counts. Count the numbers in the catalogue file yourself.
- Übung: Deine Risikoliste
  - Beispiellösung für das Planungsbüro
    The five risks of the planning office. Number 5 is the visitor who reaches the file share
    over the shared Wi-Fi; rule 5 in chapter @firewalls-planen refers to it.

## Figures
- `kreislauf.svg`: Kreislauf mit den vier Phasen Planen,
  Schützen, Erkennen und Reagieren (Plan, Protect, Detect, Respond). Caption: „Sicherheit als Kreislauf. Jede
  Phase liefert der nächsten etwas: Prioritäten, Restrisiko, Alarm, Lehren.“

## Exercise
The reader ends with five rated risks for their own network. Chapters @firewalls-planen and @reagieren use the list
again.

- Schritt 1: Bestände (10 Minuten)
- Schritt 2: Wege (10 Minuten)
- Schritt 3: Risiken (15 Minuten)
- Schritt 4: Bewerten (15 Minuten)
- Schritt 5: Auswählen (10 Minuten)

## Take care
Take figures on attacks from the BSI situation report and name the report. The number 160
for new gaps a day also appears in chapter @schwachstellen; take it from the same report.

## New terms
Schutzziel (security objective), Vertraulichkeit (confidentiality), Integrität (integrity),
Verfügbarkeit (availability), Authentizität (authenticity), Bedrohung (threat),
Schwachstelle (vulnerability), Risiko (risk), Restrisiko (residual risk), Bedrohungsmodell
(threat model), Gestaffelte Verteidigung (defense in depth), Schutzbedarf (protection
requirement), IT-Grundschutz, Schutzklasse (protection class), Sicherheitsstufe (security
level), Grundschutz++.

## Sources
- BSI-Lagebericht 2026, vorgestellt am 19. November 2026, Angabe zu Erpressungsfällen nach: MS Aktuell, <https://ms-aktuell.de/welt/bsi-lagebericht-cyberangriffe-20-11-2026/>
- BSI-Pressemitteilung zum Lagebericht 2026, wiedergegeben bei Silicon Saxony, <https://silicon-saxony.de/bsi-bsi-jahreslagebericht-cybersicherheitslage-in-deutschland-ist-angespannt-bis-kritisch/>
- BSI-Standard 200-3: Risikoanalyse auf der Basis von IT-Grundschutz, Version 1.0, Oktober 2017. Stufen nach den Tabellen 8 und 9, Matrix nach Abbildung 3 (S. 26 f.), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/BSI_Standards/standard_200_3.pdf?__blob=publicationFile>
- NIST: Cybersecurity Framework 2.0, Resource & Overview Guide (SP 1299), Februar 2024, <https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.1299.pdf>
- BSI: Anwenderkatalog Grundschutz++, Stand 18. Dezember 2026, Stand-der-Technik-Bibliothek, <https://github.com/BSI-Bund/Stand-der-Technik-Bibliothek>, Lizenz CC BY-SA 4.0. Alle Zahlen sind aus dieser Datei ausgezählt.
- HiSolutions: Grundschutz++ kompakt, Der Anwenderkatalog nach BSI-Standard 300-1, Herbst 2026, <https://www.hisolutions.com/fileadmin/PDF/Knowhow-to-go/Know-how2go__Grundschutz___Anwenderkatalog_nach_BSI-Standard_300-1_Benjamin-Neweling.pdf>
- BSI-Standard 300-1: Methodik Grundschutz++, Version 1.0, 20. Oktober 2026, veröffentlicht am 26. Oktober 2026, <https://www.bsi.bund.de/dok/grundschutz-plus-plus>. Zu den Schutzbedarfskategorien siehe dort Abschnitt 2.6.
- Deutsches Ärzteblatt: Datenträgervernichtung nach DIN 66399, <https://www.aerzteblatt.de/archiv/149244>
- TU Braunschweig: Datenträgervernichtung nach DIN 66399, Dezember 2018, <https://www.tu-braunschweig.de/fileadmin/Redaktionsgruppen/Stabsstellen/Datenschutz/Infotexte_und_Rundschreiben/datentraegervernichtung_nach_din_66399_121218.pdf>

Zum Weiterlesen: Bruce Schneier, *Secrets and Lies. Digital Security in a Networked World*, 15th Anniversary Edition, Wiley 2015.
