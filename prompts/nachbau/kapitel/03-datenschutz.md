> **Status:** drawn from the finished chapter on 2026-12-23. It was not used for the
> first edition.

# Chapter 3: Datenschutz und IT-Sicherheit

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/03-datenschutz/content/03-datenschutz.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du für ein System in
  deinem Netz sagen, welche personenbezogenen Daten es verarbeitet, das
  Verzeichnis dafür ausfüllen und begründet entscheiden, ob eine
  Datenschutz-Folgenabschätzung nötig ist.
- **Prerequisites (as printed):** Kapitel 1 und 2. Für die Übung brauchst du nur
  etwas zu schreiben.
- **Length in the first edition:** about 4,300 words

## Opening scene
After the incident Jonas records every web access, forever. Half a year later the
office manager wants to know from the log who is looking at job sites. A tool against
attackers has become surveillance of twelve people: no purpose written down, too much
data, no end date.

## What the chapter must cover
- IT security protects the organisation, data protection protects the people. Where
  both agree and where they collide; the seven Gewährleistungsziele of the
  Standard-Datenschutzmodell; Schutzbedarf seen from both sides.
- DSGVO, BDSG and state law; what personal data are; the seven principles
  translated into technology; legal bases, with care for employee data; fines.
- Roles, when a data protection officer is mandatory (§ 38 BDSG), and the DSK
  (Datenschutzkonferenz).
- What the technician delivers: record of processing with a filled example, TOM,
  contracts with processors, deletion that really happens, rights, breaches.
- The DSFA: the threshold analysis in three steps, the nine criteria, how it runs,
  an excerpt as example with the levels gering, mittel, hoch.

## Outline
- 3.1 Das Protokoll, das zu viel wusste
- 3.2 Zwei Blickwinkel auf dieselben Daten
  - Sieben Ziele statt drei
  - Wo sich beide in die Quere kommen
  - Schutzbedarf aus zwei Richtungen
- 3.3 Die Regeln: DSGVO, BDSG und Landesrecht
  - Was sind personenbezogene Daten?
  - Sieben Grundsätze, in Technik übersetzt
  - Ohne Rechtsgrundlage geht nichts
  - Was droht?
- 3.4 Wer ist wofür zuständig?
  - Wann ist eine Datenschutzbeauftragte Pflicht?
  - Die Datenschutzkonferenz (DSK)
- 3.5 Was du liefern musst
  - Das Verzeichnis von Verarbeitungstätigkeiten
  - Technische und organisatorische Maßnahmen
  - Verträge mit Dienstleistern
  - Löschen, das wirklich stattfindet
  - Rechte der Betroffenen
  - Wenn etwas passiert
- 3.6 Die Datenschutz-Folgenabschätzung
  - Brauche ich eine?
  - Wie läuft sie ab?
  - Ein Ausschnitt als Beispiel
- 3.7 Übung: Dein erstes Verzeichnis
- 3.8 Zusammenfassung

## Figures
- `zwei-blickwinkel.svg` (Abbildung 3.1): Links blickt die IT-Sicherheit auf den
  Schaden für die Organisation, rechts der Datenschutz auf den Schaden für die
  Menschen, in der Mitte liegen gemeinsame Maßnahmen. Caption: „Beide schützen
  dieselben Daten, aber nicht dieselben Interessen.“
- `dsfa.svg` (Abbildung 3.2): Entscheidungsweg: Gesetzlicher Regelfall,
  Muss-Liste der DSK, zwei oder mehr Kriterien, sonst Begründung festhalten.
  Caption: „Die Vorprüfung heißt Schwellwertanalyse. Auch ein Nein wird
  aufgeschrieben.“

## Exercise
Look at what a system really stores, write its record, do the threshold
analysis, rate it twice.

Parts as printed: Schritt 1: Nachsehen (15 Minuten); Schritt 2: Verzeichnis (20 Minuten); Schritt 3: Schwellwertanalyse (15 Minuten); Schritt 4: Zwei Einstufungen (10 Minuten).

## Take care
Check the current state of three open changes and date each one: the bill removing
§ 38 BDSG, the EU Digital Omnibus, and Omnibus IV (record of processing).

## New terms
Datenschutz (data protection), Personenbezogene Daten (personal data),
Pseudonymisierung (pseudonymisation), DSGVO (General Data Protection Regulation,
GDPR), BDSG (Federal Data Protection Act), Zweckbindung (purpose limitation),
Datenminimierung (data minimisation), Gewährleistungsziel (protection goal),
Standard-Datenschutzmodell (Standard Data Protection Model, SDM), Verzeichnis
von Verarbeitungstätigkeiten (records of processing activities), TOM (technical
and organisational measures), Auftragsverarbeitung (processing on behalf of a
controller), Datenschutzkonferenz (German Data Protection Conference, DSK),
Datenschutz-Folgenabschätzung (data protection impact assessment, DPIA),
Schwellwertanalyse (threshold analysis).

## Sources of the first edition
Open each one again and check whether there is a newer version.

- Datenschutzkonferenz: Das Standard-Datenschutzmodell, Version 3.1a (Version 3.1 beschlossen am 14. Mai 2024), Abschnitt C1, <https://www.datenschutz-mv.de/static/DS/Dateien/Datenschutzmodell/SDM-Methode-V31a.pdf>
- Bundesdatenschutzgesetz, §§ 1 und 26, <https://www.gesetze-im-internet.de/bdsg_2018/>
- Hessischer Beauftragter für Datenschutz: Handreichung zum Beschäftigtendatenschutz nach dem Urteil C-34/21, Mai 2023, <https://datenschutz.hessen.de/sites/datenschutz.hessen.de/files/2023-05/handreichung_beschaeftigtendatenschutz_eugh-urteil.pdf>
- § 38 BDSG, <https://www.gesetze-im-internet.de/bdsg_2018/__38.html>
- Asshoff Legal: Datenschutzbeauftragter abgeschafft? § 38 BDSG, Stand 8. Dezember 2026, <https://asshoff.legal/artikel/datenschutzbeauftragter-pflicht-abschaffung-38-bdsg-buerokratieabbau-2026.html>; Bundesregierung: Ergebnisse der Kabinettssitzung vom 9. Dezember 2026, <https://www.bundesregierung.de/breg-de/aktuelles/bundeskabinett-ergebnisse-2464072>
- Datenschutzkonferenz: Geschäftsordnung, Stand Februar 2024, <https://www.datenschutzkonferenz-online.de/media/dsk/Geschaeftsordnung_DSK_Stand_Februar-2024.pdf>
- DSGVO, Kapitel IV (Art. 25, 28, 30, 32, 33 und 36), <https://www.buzer.de/gesetz/14095/b43733.htm>
- Art. 35 DSGVO, <https://lxgesetze.de/dsgvo/35>
- Datenschutzkonferenz: Liste von Verarbeitungsvorgängen nach Art. 35 Abs. 4 DS-GVO für den nichtöffentlichen Bereich, Version 1.1, 17. Oktober 2018, <https://datenschutz-hamburg.de/fileadmin/user_upload/HmbBfDI/Datenschutz/Informationen/DSFA_Muss-Liste_fuer_den_nicht-oeffentlicher_Bereich_-_Stand_17.10.2018.pdf>. Die neun Kriterien stammen aus dem dort genannten Arbeitspapier WP 248 rev. 01.
- Europäische Kommission: Vorschlag COM(2025) 837, 19. November 2025, <https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=CELEX:52025PC0837>
- Rat der EU: Verhandlungsmandat, Dokument 14756/26, 22. Oktober 2026, <https://data.consilium.europa.eu/doc/document/ST-14756-2026-INIT/en/pdf>, und Pressemitteilung vom 21. Oktober 2026
- Europäisches Parlament: Verfahren 2025/0360(COD), Stand 27. Oktober 2026, <https://oeil.europarl.europa.eu/oeil/en/procedure-file?reference=2025/0360(COD)>
- Rat der EU: Verordnung „Omnibus IV“, PE-CONS 49/26, Verfahren 2025/0130(COD), <https://data.consilium.europa.eu/doc/document/PE-49-2026-INIT/en/pdf>; Tagesordnung der A-Punkte vom 11. Dezember 2026, Dokument 16927/26, <https://data.consilium.europa.eu/doc/document/ST-16927-2026-INIT/en/pdf>
