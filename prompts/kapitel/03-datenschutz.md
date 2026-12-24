# Chapter 3: Datenschutz und IT-Sicherheit

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du für ein System in deinem Netz sagen,
  welche personenbezogenen Daten es verarbeitet, das Verzeichnis dafür ausfüllen und
  begründet entscheiden, ob eine Datenschutz-Folgenabschätzung nötig ist. Du kannst die
  Risiken eines Projekts für die Organisation und für die Menschen in einer gemeinsamen
  Analyse behandeln und mit dem Standard-Datenschutzmodell aus einem Ziel eine prüfbare
  Maßnahme machen.
- **Prerequisites:** Kapitel 1 und 2. Für die Übung brauchst du nur etwas zu schreiben.
- **Length:** about 11,000 words

## Opening scene
After the incident Jonas records every web access, forever. Half a year later the
office manager wants to know from the log who is looking at job sites. A tool against
attackers has become surveillance of twelve people: no purpose written down, too much
data, no end date.

## Outline and content
- 3.1 Das Protokoll, das zu viel wusste
- 3.2 Zwei Blickwinkel auf dieselben Daten
  IT security protects the organisation, data protection protects the people.
  - Sieben Ziele statt drei
    The Gewährleistungsziele of the Standard-Datenschutzmodell (SDM).
  - Wo sich beide in die Quere kommen
  - Schutzbedarf aus zwei Richtungen
- 3.3 Die Regeln: DSGVO, BDSG und Landesrecht
  Data protection as a fundamental right (EU Charter Art. 8, the 1983 census ruling) and the
  rule that processing is forbidden without a permission.
  - Was sind personenbezogene Daten?
  - Pseudonym oder anonym?
    Four examples from a log and the relative view of the European Court of Justice
    (C-413/23 P).
  - Besonders geschützt: Art. 9 und Art. 10
    What falls under them, also by inference; the exceptions a technician meets; Art. 6 is
    needed as well; legitimate interest is not an exception; criminal record certificates
    and incident files; what follows for Schutzbedarf, record, DSFA and measures (§ 22
    BDSG).
  - Sieben Grundsätze, in Technik übersetzt
  - Ohne Rechtsgrundlage geht nichts
    With care for employee data.
  - Was droht?
    Fines.
- 3.4 Wer ist wofür zuständig?
  - Wann ist eine Datenschutzbeauftragte Pflicht?
    § 38 BDSG.
  - Die Datenschutzkonferenz (DSK)
- 3.5 Was du liefern musst
  - Das Verzeichnis von Verarbeitungstätigkeiten
    With a filled example.
  - Technische und organisatorische Maßnahmen
    A table that points to other chapters and to Grundschutz++.
  - Wer darf was? Das Berechtigungskonzept
    Roles against data for the personnel files; joining, moving, yearly comparison.
  - Verschlüsseln: unterwegs und im Regal
    In transit, at rest and per file with separate keys: against whom each one helps and
    against whom it does not. None protects from the organisation itself.
  - Von Anfang an und ab Werk
    Privacy by design and by default (Art. 25), as pairs "Statt / besser".
  - Verträge mit Dienstleistern
  - KI-Dienste im Büro
    A colleague pastes client letters into a chat service with a private account. Closed
    system, business account, no training, a person checks. Deleting the names is rarely
    enough. Ranking people, such as applicants, needs a DSFA and touches Art. 22 DSGVO. A rule
    on half a page. Assistants see what their account sees. AI literacy under Art. 4 of the AI
    Act as amended in 2026.
  - Das Löschkonzept
    Data type, start, period, action; the retention periods of HGB and AO (10, 8 and 6
    years, from the end of the calendar year; § 257 HGB binds merchants only, § 147 AO
    covers tax records); locking instead of deleting; backups; proof through the oldest
    entry.
  - Rechte der Betroffenen
    Art. 15 to 18, 20, 21: what the person can ask for and what the system must be able to
    do, limits, how to refuse a request (reasons and the right to complain, Art. 12), and a
    procedure in six steps.
  - Wenn etwas passiert
    Breaches.
- 3.6 Die Datenschutz-Folgenabschätzung
  - Brauche ich eine?
    The threshold analysis in three steps, and the nine criteria.
  - Wie läuft sie ab?
  - Ein Ausschnitt als Beispiel
    With the levels gering, mittel, hoch.
- 3.7 Eine Risikoanalyse, zwei Fragen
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
- 3.8 Mit dem SDM von der Pflicht zur Maßnahme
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
    Which column of the shared table in 3.7 each result fills; add the two rows the method
    found.
  - Wie viel davon brauchst du?
    How much of the SDM cube a small office needs.
- 3.9 Übung: Dein erstes Verzeichnis

## Figures
- `zwei-blickwinkel.svg`: Links blickt die IT-Sicherheit auf den
  Schaden für die Organisation, rechts der Datenschutz auf den Schaden für die
  Menschen, in der Mitte liegen gemeinsame Maßnahmen. Caption: „Beide schützen
  dieselben Daten, aber nicht dieselben Interessen.“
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
Step 1 looks at what a system really stores. Step 4 rates it from both views. Step 5 is a
small joint analysis with three scenarios. Step 6 turns one measure into a target value with
tasks for data, systems and processes.

- Schritt 1: Nachsehen (15 Minuten)
- Schritt 2: Verzeichnis (20 Minuten)
- Schritt 3: Schwellwertanalyse (15 Minuten)
- Schritt 4: Zwei Einstufungen (10 Minuten)
- Schritt 5: Gemeinsame Analyse (20 Minuten)
- Schritt 6: Ein Sollwert (15 Minuten)

## Take care
State openly that no lawyer reviewed the chapter. Check the current state of three open
changes and date each one: the bill removing § 38 BDSG, the EU Digital Omnibus, and Omnibus
IV (record of processing). Read every article in the original law and compare each legal
statement with its wording, not with a summary. EUR-Lex refuses scripts; the Publications
Office of the EU serves the same texts at `https://publications.europa.eu/resource/celex/`
plus the CELEX number. Say which standards were available only as a description (ISO, DIN).
Check the retention periods in § 257 HGB and § 147 AO; they were shortened for vouchers once
already. Check the list and the versions of the SDM building blocks, and whether the SDM
covers Grundschutz++ by now. Keep the licence note for the SDM.

## New terms
Datenschutz (data protection), Informationelle Selbstbestimmung (informational
self-determination), Personenbezogene Daten (personal data), Besondere Kategorien
personenbezogener Daten (special categories of personal data), Pseudonymisierung
(pseudonymisation), Anonymisierung (anonymisation), DSGVO (General Data Protection
Regulation, GDPR), BDSG (Federal Data Protection Act), Zweckbindung (purpose limitation),
Datenminimierung (data minimisation), Gewährleistungsziel (protection goal),
Standard-Datenschutzmodell (Standard Data Protection Model, SDM), SDM-Würfel (SDM cube),
Referenzmaßnahmen-Katalog (catalogue of reference measures), Sollwert (target value),
Verzeichnis von Verarbeitungstätigkeiten (records of processing activities), TOM (technical
and organisational measures), Berechtigungskonzept (authorization concept),
Transportverschlüsselung (encryption in transit), Verschlüsselung ruhender Daten (encryption
at rest), Datenschutz durch Technikgestaltung (data protection by design, privacy by
design), Löschkonzept (deletion concept), Auftragsverarbeitung (processing on behalf of a
controller), Datenschutzkonferenz (German Data Protection Conference, DSK),
Datenschutz-Folgenabschätzung (data protection impact assessment, DPIA), Schwellwertanalyse
(threshold analysis).

## Sources
- Datenschutzkonferenz: Das Standard-Datenschutzmodell, Version 3.1a (Version 3.1 beschlossen am 14. Mai 2024), Abschnitte A1, C1, D1 bis D4, E1 und E6, <https://www.datenschutz-mv.de/static/DS/Dateien/Datenschutzmodell/SDM-Methode-V31a.pdf>. Quellenvermerk: Konferenz der unabhängigen Datenschutzaufsichtsbehörden des Bundes und der Länder (Datenschutzkonferenz), Datenlizenz Deutschland – Namensnennung – Version 2.0 (<https://www.govdata.de/dl-de/by-2-0>). Inhalte zusammengefasst und auf ein eigenes Beispiel übertragen.
- Bundesdatenschutzgesetz, §§ 1, 22, 26 und 34, <https://www.gesetze-im-internet.de/bdsg_2018/>
- Hessischer Beauftragter für Datenschutz: Handreichung zum Beschäftigtendatenschutz nach dem Urteil C-34/21, Mai 2023, <https://datenschutz.hessen.de/sites/datenschutz.hessen.de/files/2023-05/handreichung_beschaeftigtendatenschutz_eugh-urteil.pdf>
- § 38 BDSG, <https://www.gesetze-im-internet.de/bdsg_2018/__38.html>
- Asshoff Legal: Datenschutzbeauftragter abgeschafft? § 38 BDSG, Stand 8. Dezember 2026, <https://asshoff.legal/artikel/datenschutzbeauftragter-pflicht-abschaffung-38-bdsg-buerokratieabbau-2026.html>; Bundesregierung: Ergebnisse der Kabinettssitzung vom 9. Dezember 2026, <https://www.bundesregierung.de/breg-de/aktuelles/bundeskabinett-ergebnisse-2464072>
- Datenschutzkonferenz: Geschäftsordnung, Stand Februar 2024, <https://www.datenschutzkonferenz-online.de/media/dsk/Geschaeftsordnung_DSK_Stand_Februar-2024.pdf>
- DSGVO, Kapitel IV (Art. 25, 28, 30, 32, 33 und 36), amtlicher Text: <https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:32016R0679>
- Art. 35 DSGVO, amtlicher Text wie bei Kapitel IV
- Datenschutzkonferenz: Liste von Verarbeitungsvorgängen nach Art. 35 Abs. 4 DS-GVO für den nichtöffentlichen Bereich, Version 1.1, 17. Oktober 2018, <https://datenschutz-hamburg.de/fileadmin/user_upload/HmbBfDI/Datenschutz/Informationen/DSFA_Muss-Liste_fuer_den_nicht-oeffentlicher_Bereich_-_Stand_17.10.2018.pdf>. Die neun Kriterien stammen aus dem dort genannten Arbeitspapier WP 248 rev. 01.
- Europäische Kommission: Vorschlag COM(2025) 837, 19. November 2025, <https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=CELEX:52025PC0837>
- Rat der EU: Verhandlungsmandat, Dokument 14756/26, 22. Oktober 2026, <https://data.consilium.europa.eu/doc/document/ST-14756-2026-INIT/en/pdf>, und Pressemitteilung vom 21. Oktober 2026
- Europäisches Parlament: Verfahren 2025/0360(COD), Stand 27. Oktober 2026, <https://oeil.europarl.europa.eu/oeil/en/procedure-file?reference=2025/0360(COD)>
- Rat der EU: Verordnung „Omnibus IV“, PE-CONS 49/26, Verfahren 2025/0130(COD), <https://data.consilium.europa.eu/doc/document/PE-49-2026-INIT/en/pdf>; Tagesordnung der A-Punkte vom 11. Dezember 2026, Dokument 16927/26, <https://data.consilium.europa.eu/doc/document/ST-16927-2026-INIT/en/pdf>
- Bundesbeauftragte für den Datenschutz und die Informationsfreiheit: Die Grundlagen des Datenschutzrechts, <https://www.bfdi.bund.de/DE/Buerger/Inhalte/Allgemein/Datenschutz/GrundlagenDatenschutzrecht.html>; Bundesverfassungsgericht, Urteil vom 15. Dezember 1983, 1 BvR 209/83 u. a., Leitsatz 1, <https://www.bundesverfassungsgericht.de/SharedDocs/Entscheidungen/DE/1983/12/rs19831215_1bvr020983.html>
- Europäischer Gerichtshof, Urteil vom 4. September 2025, C-413/23 P, Rn. 76 bis 86, <https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:62023CJ0413>. Es erging zur Datenschutzverordnung für die Organe der EU (2018/1725), die denselben Begriff verwendet. Zu anonymen Daten: Erwägungsgrund 26 DSGVO
- DSGVO, Art. 9, 10, 12, 15 bis 21, 25, 34 und 36, amtlicher Text wie bei Kapitel IV
- Datenschutzkonferenz: Kurzpapier Nr. 17, Besondere Kategorien personenbezogener Daten, Stand 27. März 2018, <https://www.datenschutzkonferenz-online.de/media/kp/dsk_kpnr_17.pdf>
- Europäischer Gerichtshof, Urteil vom 4. Oktober 2024, C-21/23 (Lindenapotheke), Rn. 83 bis 90, <https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:62023CJ0021>
- BSI-Standard 300-1: Methodik Grundschutz++, Version 1.0, 20. Oktober 2026, Abschnitt 4 und Anhang 3 (Kriterien 14, 15, 27 bis 30), <https://www.bsi.bund.de/dok/grundschutz-plus-plus>; Anwenderkatalog Grundschutz++, abgerufen am 23. Dezember 2026, darin zum Datenschutz als Schnittstelle GC.9.1, <https://github.com/BSI-Bund/Stand-der-Technik-Bibliothek>, Lizenz CC BY-SA 4.0
- DIN EN ISO/IEC 27555:2025-09, Leitlinien zur Löschung personenbezogener Daten, Ersatz für DIN 66398:2016-05, <https://www.dinmedia.de/en/standard/din-en-iso-iec-27555/390032326>. Der Text der Norm lag nicht vor.
- § 257 HGB, <https://www.gesetze-im-internet.de/hgb/__257.html>; § 147 AO, <https://www.gesetze-im-internet.de/ao_1977/__147.html>
- § 15 Abs. 4 AGG, <https://www.gesetze-im-internet.de/agg/__15.html>; § 61b ArbGG, <https://www.gesetze-im-internet.de/arbgg/__61b.html>
- BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein CON.2 Datenschutz, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/03_CON_Konzepte_und_Vorgehensweisen/CON_2_Datenschutz_Edition_2023.pdf?__blob=publicationFile&v=3>
- Bayerischer Landesbeauftragter für den Datenschutz: Risikoanalyse und Datenschutz-Folgenabschätzung, Version 1.0, 1. Mai 2022, Kapitel IV.5, <https://www.datenschutz-bayern.de/dsfa/OH_Risiko.pdf>. Zu Schäden und Risikostufen auch: Datenschutzkonferenz, Kurzpapier Nr. 18, 26. April 2018, <https://lfd.niedersachsen.de/download/130405>
- NIST: Privacy Framework 1.1 (CSWP 40), 8. Dezember 2026, Abschnitt 1.2, <https://nvlpubs.nist.gov/nistpubs/CSWP/NIST.CSWP.40.pdf>
- ISO/IEC 27701:2025, <https://www.iso.org/standard/27701>; ISO/IEC 27557:2022, <https://www.iso.org/standard/71675.html>; ISO/IEC 29134:2023, <https://www.iso.org/standard/86012.html>. Ausgewertet wurden nur die Beschreibungen der ISO, nicht die Normtexte.
- Datenschutzkonferenz: Orientierungshilfe Künstliche Intelligenz und Datenschutz, Version 1.0, 6. Mai 2024, Abschnitte 1.7, 1.9, 2.2, 2.4, 2.5, 3.1 und 3.3, <https://www.datenschutz-bayern.de/dsbk-ent/DSK_OH_KI_und_Datenschutz.pdf>
- Verordnung (EU) 2024/1689 (KI-Verordnung), Art. 4 in der Fassung der Verordnung (EU) 2026/1744 vom 8. Juli 2026, Art. 1 Nr. 5, <https://eur-lex.europa.eu/eli/reg/2026/1744/oj/deu>
- MDN Web Docs: Threat modeling frameworks, <https://developer.mozilla.org/en-US/docs/Web/Security/Threat_modeling/Frameworks>
- Martin Rost, Unabhängiges Landeszentrum für Datenschutz Schleswig-Holstein: Wie viel IT-Grundschutz steckt im SDM?, Vortrag vom 8. September 2025, <https://www.datenschutzzentrum.de/uploads/sommerakademie/2025/SAK2025_IB09_SDMITGS.pdf>
- Datenschutzkonferenz: Bausteine zum Standard-Datenschutzmodell, abgerufen am 23. Dezember 2026, <https://www.datenschutz-mv.de/datenschutz/datenschutzmodell/>. Im Text verwendet: Baustein 60 „Löschen und Vernichten“, Version 1.0a vom 2. September 2020. Lizenz und Veränderungshinweis wie beim SDM oben.
