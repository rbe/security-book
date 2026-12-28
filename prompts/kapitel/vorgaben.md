# Vorgaben für größere Vorhaben

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du begründen, welche Vorgaben für ein Vorhaben
  gelten, die Risiken für die Organisation und für die Menschen in einer gemeinsamen Analyse
  behandeln und aus einem Ziel eine Maßnahme machen, die sich prüfen lässt.
- **Prerequisites:** Kapitel @risiken und @datenschutz. Für Teil B der Übung brauchst du einen
  Rechner mit `curl` und `jq`, für alles andere nur etwas zu schreiben.

## Opening scene
The office may plan a substation for the municipal utility. First comes a questionnaire with 64
lines: NIS-2, risk method, impact assessment, two boxes and an empty column "Nachweis". Jonas
ticks "ja" where he has heard the word before. The chapter ends with the form going back: eleven
times "nein", and a proof behind every "ja".

## Outline and content
- Der Fragebogen mit 64 Zeilen
- Welche Vorgabe gilt für dich?
  One table: NIS-2 and DSFA are duties, Grundschutz++ and the SDM are tools.
- NIS-2: zehn Punkte und eine Unterschrift
  Label `nis-2`. Who falls under the BSI-Gesetz (§ 28), the ten points of § 30 (2) BSIG with the
  chapter that covers each (say where the book covers a point only in part), what § 38 asks of
  the management, and why clients ask an office that is not covered.
- Grundschutz++: ein Kreislauf zum Nachschlagen
  BSI-Standard 300-1, the user catalogue as an open OSCAL file, two queries with `jq` (the list of
  a topic, the wording of one requirement), a mapping table to the chapters of this book, and a
  box on how long the old Kompendium still counts. Count the numbers in the catalogue file
  yourself.
  - Der Blick nach Amerika
    The six functions of the NIST Cybersecurity Framework 2.0 next to the four phases of chapter
    @risiken.
- Die Datenschutz-Folgenabschätzung
  - Brauche ich eine?
    The threshold analysis in three steps, and the nine criteria.
  - Wie läuft sie ab?
  - Ein Ausschnitt als Beispiel
    With the levels gering, mittel, hoch.
- Eine Risikoanalyse, zwei Fragen
  The mnemonic "data protection asks what can happen to whom, IT security asks how to solve
  it" and where it is too simple; the four types of risk from CON.2.
  - So läuft die gemeinsame Analyse
    Six steps in which description, scenarios and measures are shared while rating and
    decision stay separate; no average of the two ratings.
  - Das Beispiel: die digitale Personalakte
    Digital personnel files with a cloud provider. Three encryption measures answer three
    different readers, and measures create new risks.
  - Umsetzen oder annehmen?
    Who may accept what: management accepts its own risks, but a high risk to people means
    change, stop or ask the authority first (Art. 36), and a missing legal basis is no risk
    at all.
  - Gibt es Rahmenwerke dafür?
    Frameworks that connect both, with a judgement for whom each one is useful. Say that the
    recommended way is the book's own proposal.
- Mit dem SDM von der Pflicht zur Maßnahme
  From the original text of the SDM and with the same personnel files. Opening scene: Jonas
  ticks off the authorization concept, while sick notes lie in the mailbox and the scanner
  and the calendar says "Reha".
  - Schritt 1: Vorbereiten
    The legal question first; purpose and what is not a purpose.
  - Schritt 2: Zerlegen
    Four phases, nine groups of operations; data, systems, processes.
  - Schritt 3: Schutzbedarf der Menschen bestimmen
    Risk without measures. Measures lower the risk, never the need. The level counts for all
    components.
  - Schritt 4: Aus Zielen Sollwerte machen
    A testable target value for each of the seven goals.
  - Schritt 5: Maßnahmen wählen, mit Bausteinen
    From chapter D1 and the building blocks: list all of them, work through building block
    60 with its numbers; the five extra steps for high risk.
  - Schritt 6: Umsetzen, messen, entscheiden
    Compare target and actual value.
  - Zurück in die gemeinsame Tabelle
    Which column of the shared table each result fills; add the two rows the method
    found.
  - Wie viel davon brauchst du?
    How much of the SDM cube a small office needs.
- Übung: Vier Vorgaben, eine Tabelle

## Figures
- `dsfa.svg`: Entscheidungsweg: Gesetzlicher Regelfall,
  Muss-Liste der DSK, zwei oder mehr Kriterien, sonst Begründung festhalten.
  Caption: „Die Vorprüfung heißt Schwellwertanalyse. Auch ein Nein wird
  aufgeschrieben.“
- `gemeinsame-analyse.svg`: Ablauf der gemeinsamen Analyse:
  beschreiben, rechtliche Prüfung, Szenarien, zwei getrennte Bewertungen, eine
  Maßnahmenliste, zwei verschiedene Regeln für das Restrisiko. Caption: „Gemeinsam
  sind Beschreibung, Szenarien und Maßnahmen. Getrennt bleiben die Bewertung und die
  Entscheidung über den Rest.“
- `sdm-ablauf.svg`: Ablauf mit dem SDM: vorbereiten, zerlegen,
  Schutzbedarf bestimmen, Sollwerte festlegen, Maßnahmen wählen, umsetzen und messen,
  rechts daneben die Spalte der gemeinsamen Tabelle, die jeder Schritt füllt.
  Abweichungen führen zurück. Caption: say that the six steps are the book's own
  division and that the SDM uses a plan, do, check, act cycle.

## Exercise
Part B: five requirements from group NOT.4, each with its state and proof; "erfüllt" without proof
counts as open. Part D is a small joint analysis with three scenarios. Part E turns one measure
into a target value with tasks for data, systems and processes. Sample solution: the planning
office and its guest Wi-Fi from the exercise of chapter @datenschutz.

- Teil A: Was trifft dich? (15 Minuten)
- Teil B: Ein Thema aus dem Katalog (20 Minuten)
- Teil C: Schwellwertanalyse (15 Minuten)
- Teil D: Gemeinsame Analyse (20 Minuten)
- Teil E: Ein Sollwert (15 Minuten)

## Take care
State openly that no lawyer reviewed the chapter. Read every article in the original law. EUR-Lex
refuses scripts; chapter file `datenschutz.md` names the way around. Check the current state of
the EU Digital Omnibus (national DSFA lists), the list and the versions of the SDM building
blocks, and whether the SDM covers Grundschutz++ by now. Keep the licence notes for the SDM and
the catalogue. Say which standards were available only as a description (ISO).

## Tests
- `debian.sh`: the two queries of the BSI catalogue Grundschutz++ with jq. If the first check fails,
  the BSI has moved or changed the catalogue: look at the chapter again.

## New terms
NIS-2 (NIS 2 Directive), Grundschutz++, IT-Grundschutz, Datenschutz-Folgenabschätzung (data
protection impact assessment, DPIA), Schwellwertanalyse (threshold analysis), SDM-Würfel (SDM
cube), Referenzmaßnahmen-Katalog (catalogue of reference measures), Sollwert (target value).

## Sources
- BSI-Gesetz, § 28 Besonders wichtige Einrichtungen und wichtige Einrichtungen, <https://www.gesetze-im-internet.de/bsig_2025/__28.html>
- BSI-Gesetz, § 30 Risikomanagementmaßnahmen, <https://www.gesetze-im-internet.de/bsig_2025/__30.html>
- BSI-Gesetz, § 38 Pflichten der Geschäftsleitung, <https://www.gesetze-im-internet.de/bsig_2025/__38.html>
- BSI-Standard 300-1: Methodik Grundschutz++, Version 1.0, 20. Oktober 2026, veröffentlicht am 26. Oktober 2026, besonders Abschnitt 4 und Anhang 3 (Kriterien 14, 15, 27 bis 30), <https://www.bsi.bund.de/dok/grundschutz-plus-plus>
- BSI: Anwenderkatalog Grundschutz++, Stand 18. Dezember 2026, Stand-der-Technik-Bibliothek, <https://github.com/BSI-Bund/Stand-der-Technik-Bibliothek>, Lizenz CC BY-SA 4.0. Alle Zahlen sind aus dieser Datei ausgezählt. Zum Datenschutz als Schnittstelle siehe GC.9.1.
- HiSolutions: Grundschutz++ kompakt, Der Anwenderkatalog nach BSI-Standard 300-1, Herbst 2026, <https://www.hisolutions.com/fileadmin/PDF/Knowhow-to-go/Know-how2go__Grundschutz___Anwenderkatalog_nach_BSI-Standard_300-1_Benjamin-Neweling.pdf>
- NIST: Cybersecurity Framework 2.0, Resource & Overview Guide (SP 1299), Februar 2024, <https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.1299.pdf>
- Art. 35 DSGVO, amtlicher Text: <https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:32016R0679>
- Datenschutzkonferenz: Liste von Verarbeitungsvorgängen nach Art. 35 Abs. 4 DS-GVO für den nichtöffentlichen Bereich, Version 1.1, 17. Oktober 2018, <https://datenschutz-hamburg.de/fileadmin/user_upload/HmbBfDI/Datenschutz/Informationen/DSFA_Muss-Liste_fuer_den_nicht-oeffentlicher_Bereich_-_Stand_17.10.2018.pdf>. Die neun Kriterien stammen aus dem dort genannten Arbeitspapier WP 248 rev. 01.
- Europäische Kommission: Vorschlag COM(2025) 837, 19. November 2025, <https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=CELEX:52025PC0837>
- Rat der EU: Verhandlungsmandat, Dokument 14756/26, 22. Oktober 2026, <https://data.consilium.europa.eu/doc/document/ST-14756-2026-INIT/en/pdf>, und Pressemitteilung vom 21. Oktober 2026
- Europäisches Parlament: Verfahren 2025/0360(COD), Stand 27. Oktober 2026, <https://oeil.europarl.europa.eu/oeil/en/procedure-file?reference=2025/0360(COD)>
- BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein CON.2 Datenschutz, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/03_CON_Konzepte_und_Vorgehensweisen/CON_2_Datenschutz_Edition_2023.pdf?__blob=publicationFile&v=3>
- Datenschutzkonferenz: Das Standard-Datenschutzmodell, Version 3.1a (Version 3.1 beschlossen am 14. Mai 2024), Abschnitte A1, C1, D1 bis D4, E1 und E6, <https://www.datenschutz-mv.de/static/DS/Dateien/Datenschutzmodell/SDM-Methode-V31a.pdf>. Quellenvermerk: Konferenz der unabhängigen Datenschutzaufsichtsbehörden des Bundes und der Länder (Datenschutzkonferenz), Datenlizenz Deutschland – Namensnennung – Version 2.0 (<https://www.govdata.de/dl-de/by-2-0>). Inhalte zusammengefasst und auf ein eigenes Beispiel übertragen.
- Art. 36 DSGVO, amtlicher Text wie Quelle 8
- Bayerischer Landesbeauftragter für den Datenschutz: Risikoanalyse und Datenschutz-Folgenabschätzung, Version 1.0, 1. Mai 2022, Kapitel IV.5, <https://www.datenschutz-bayern.de/dsfa/OH_Risiko.pdf>. Zu Schäden und Risikostufen auch: Datenschutzkonferenz, Kurzpapier Nr. 18, 26. April 2018, <https://lfd.niedersachsen.de/download/130405>
- NIST: Privacy Framework 1.1 (CSWP 40), 8. Dezember 2026, Abschnitt 1.2, <https://nvlpubs.nist.gov/nistpubs/CSWP/NIST.CSWP.40.pdf>
- ISO/IEC 27701:2025, <https://www.iso.org/standard/27701>; ISO/IEC 27557:2022, <https://www.iso.org/standard/71675.html>; ISO/IEC 29134:2023, <https://www.iso.org/standard/86012.html>. Ausgewertet wurden nur die Beschreibungen der ISO, nicht die Normtexte.
- MDN Web Docs: Threat modeling frameworks, <https://developer.mozilla.org/en-US/docs/Web/Security/Threat_modeling/Frameworks>
- Martin Rost, Unabhängiges Landeszentrum für Datenschutz Schleswig-Holstein: Wie viel IT-Grundschutz steckt im SDM?, Vortrag vom 8. September 2025, <https://www.datenschutzzentrum.de/uploads/sommerakademie/2025/SAK2025_IB09_SDMITGS.pdf>
- Datenschutzkonferenz: Bausteine zum Standard-Datenschutzmodell, abgerufen am 23. Dezember 2026, <https://www.datenschutz-mv.de/datenschutz/datenschutzmodell/>. Im Text verwendet: Baustein 60 „Löschen und Vernichten“, Version 1.0a vom 2. September 2020. Lizenz und Veränderungshinweis wie bei Quelle 14.
