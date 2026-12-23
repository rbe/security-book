> **Status:** drawn from the finished chapter on 2026-12-23. It was not used for the
> first edition.

# Chapter 1: Sicherheit als Prozess

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/01-sicherheit-als-prozess/content/01-sicherheit-als-prozess.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du für dein Netz die
  fünf größten Risiken benennen, bewerten und nach Dringlichkeit ordnen.
- **Prerequisites (as printed):** keine. Du brauchst nur etwas zu schreiben und
  etwa eine Stunde für die Übung.
- **Length in the first edition:** about 5,100 words

## Opening scene
An office with twelve staff buys a good firewall. Four months later all project files
are encrypted: an attachment that looked like an invoice, outgoing traffic that was
allowed, a drive everybody could write to, and the backup on the same drive. Four
circumstances, not one mistake. The firewall worked without a fault.

## What the chapter must cover
- The Schutzziele and how they compete; threat, vulnerability and risk told apart
  with one sentence pattern that the exercise reuses.
- Schutzbedarf (normal and hoch, as in Grundschutz++) and Schutzklassen with
  Sicherheitsstufen from DIN 66399, and why these two are not the same thing.
- Attacker groups with motive and typical way in; mistakes count too.
- The threat model with four questions, and drawing boundaries.
- Risk rating with the four levels of frequency and damage and the matrix from
  BSI-Standard 200-3; a column "Einstufung" and a column "Nachweis".
- Four ways to treat a risk, defence in depth, cost against benefit.
- Security as a cycle. Then Grundschutz++: BSI-Standard 300-1, the user catalogue
  as an open OSCAL file, one query with `jq`, a small mapping table to the chapters
  of this book, and a box on how long the old Kompendium still counts. Count the
  numbers in the catalogue file yourself.
- A worked solution: the five risks of the planning office. Number 5 is
  the visitor who reaches the file share over the shared Wi-Fi; rule 5 in chapter 8
  refers to it.

## Outline
- 1.1 Warum eine Firewall allein nicht reicht
- 1.2 Was geschützt werden soll: die Schutzziele
  - Die Ziele stehen in Konkurrenz
  - Schutzbedarf: Wie schlimm wäre es?
  - Schutzklassen: Wie wird vernichtet?
  - Drei Wörter, die leicht verrutschen
- 1.3 Bedrohung, Schwachstelle, Risiko
  - Was das für die Praxis heißt
- 1.4 Wer greift an?
  - „Bei uns ist doch nichts zu holen“
  - Versehen zählen mit
- 1.5 Das Bedrohungsmodell: vier Fragen
  - Grenzen ziehen
- 1.6 Risiken bewerten
  - Typische Fehler beim Bewerten
- 1.7 Vier Arten, mit einem Risiko umzugehen
- 1.8 Gestaffelte Verteidigung
- 1.9 Nutzen und Aufwand abwägen
- 1.10 Der Kreislauf
  - Wie oft dreht sich der Kreis?
  - Wenn du es gründlicher brauchst: Grundschutz++
- 1.11 Übung: Deine Risikoliste
- 1.12 Zusammenfassung

## Figures
- `kreislauf.svg` (Abbildung 1.1): Kreislauf mit den vier Phasen Planen,
  Schützen, Erkennen und Reagieren. Caption: „Sicherheit als Kreislauf. Jede
  Phase liefert der nächsten etwas: Prioritäten, Restrisiko, Alarm, Lehren.“

## Exercise
The reader ends with five rated risks for their own network. Chapters 8 and 20
use the list again.

Parts as printed: Schritt 1: Bestände (10 Minuten); Schritt 2: Wege (10 Minuten); Schritt 3: Risiken (15 Minuten); Schritt 4: Bewerten (15 Minuten); Schritt 5: Auswählen (10 Minuten).

## Take care
Take figures on attacks from the BSI situation report and name the report.

## New terms
Schutzziel (security objective), Vertraulichkeit (confidentiality), Integrität
(integrity), Verfügbarkeit (availability), Authentizität (authenticity),
Bedrohung (threat), Schwachstelle (vulnerability), Risiko (risk), Restrisiko
(residual risk), Bedrohungsmodell (threat model), Gestaffelte Verteidigung
(defense in depth), Schutzbedarf (protection requirement), IT-Grundschutz
(IT-Grundschutz), Schutzklasse (protection class), Sicherheitsstufe (security
level), Grundschutz++ (Grundschutz++).

## Sources of the first edition
Open each one again and check whether there is a newer version.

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
