# Data Protection in the Office

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can say for a system in your network which personal
  data it processes, fill in the record for it, inform the people concerned, set a deletion
  deadline and prove that it is kept. You recognize when a project needs a more thorough check.
- **Prerequisites:** Chapters @risks and @permission. For the exercise you need only something to
  write with.

## Opening scene
After the incident Jonas records every web access, forever. Half a year later the
office manager wants to know from the log who is looking at job sites. A tool against
attackers has become surveillance of twelve people: no purpose written down, too much
data, no end date.

## Outline and content
Only the English edition has a box "Outside Germany" before the opening scene: the GDPR holds in
the whole EU, and which parts of the chapter are German.

- The log that knew too much
- Two views of the same data
  IT security protects the organization, data protection protects the people.
  - Seven goals instead of three
    The protection goals of the Standard Data Protection Model (SDM).
  - Where the two get in each other's way
  - The protection requirement from two directions
- The rules: GDPR, BDSG and state law
  Data protection as a fundamental right (EU Charter Art. 8, the 1983 census ruling) and the
  rule that processing is forbidden without a permission.
  - What is personal data?
  - Pseudonymous or anonymous?
    Four examples from a log and the relative view of the European Court of Justice
    (C-413/23 P).
  - Specially protected: Art. 9
    What falls under it, also by inference; the exceptions a technician meets; Art. 6 is
    needed as well; legitimate interest is not an exception; what follows for protection
    requirement, record, DPIA and measures (§ 22 BDSG). Art. 10 (offenses) gets one paragraph.
  - Seven principles, translated into technology
  - Nothing works without a legal basis
    With care for employee data. The works council is asked before a log is switched on.
  - What are the penalties?
    Fines.
- Who is responsible for what?
  - When is a data protection officer mandatory?
    § 38 BDSG.
  - Where to look things up
    Two sentences on the DSK and its short papers. More is in part III.
  - What is about to change
    One box for all pending bills, each with its date.
- What you have to deliver
  - The record of processing activities
    With a filled example and a line "Informed on".
  - The information sheet
    Art. 13 GDPR: what it must say, and half a page filled in for the security log and the guest Wi-Fi.
  - Technical and organizational measures
    A table that points to other chapters.
  - Who may do what? The authorization concept
    Roles against data for the personnel files; joining, moving, yearly comparison.
  - Encryption: on the road and on the shelf
    In transit, at rest and per file with separate keys: against whom each one helps and
    against whom it does not. None protects from the organization itself.
  - From the start and out of the box
    Privacy by design and by default (Art. 25), as pairs "Instead of / better".
  - Contracts with service providers
  - AI services in the office
    A colleague pastes client letters into a chat service with a private account. Closed
    system, business account, no training, a person checks. Deleting the names is rarely
    enough. Ranking people, such as applicants, needs a DPIA and touches Art. 22 GDPR. A rule
    on half a page. Assistants see what their account sees. AI literacy under Art. 4 of the AI
    Act as amended in 2026.
  - The deletion concept
    Data type, start, period, action; the retention periods of HGB and AO (10, 8 and 6
    years, from the end of the calendar year; § 257 HGB binds merchants only, § 147 AO
    covers tax records). Backup and archive are two things: the backup keeps 90 days and one version
    per month for a year, the archive keeps what the law demands. Proof through the oldest entry.
    Chapters @office-backup, @office-cloud and @accounts-and-people use the same periods.
  - Rights of the people concerned
    Art. 15 to 18, 20, 21: what the person can ask for and what the system must be able to
    do, limits, how to refuse a request (reasons and the right to complain, Art. 12), and a
    procedure in six steps.
  - When something happens
    One sentence, the rest is in chapter @emergency.
  - When that is not enough
    Four signs that a project needs the check in section @the-data-protection-impact-assessment. Say
    that they are the book's own short version. Three results say what to do next, so that the exercise needs
    nothing from part III.
- Exercise: Your first record

## Figures
- `two-views.svg`: On the left, IT security looks at the damage to the organization, on the right,
  data protection looks at the harm to people, and in the middle are the measures they share
  Caption: "Both protect the same data, but not the same interests."

## Exercise
Step 1 looks at what a system really stores. Step 3 rates it from both views. Step 4 looks for the
oldest entry; the counter-check is an entry from today. Sample solution: the guest Wi-Fi of the
planning office.

- Step 1: Look (15 minutes)
- Step 2: The record and the sheet (30 minutes)
- Step 3: Two ratings (10 minutes)
- Step 4: Prove the deadline (15 minutes)
- Step 5: Is that enough? (10 minutes)

## Take care
State openly that no lawyer reviewed the chapter. Check the current state of three open
changes and date each one: the bill removing § 38 BDSG, the EU Digital Omnibus, and Omnibus
IV (record of processing). Read every article in the original law and compare each legal
statement with its wording, not with a summary. EUR-Lex refuses scripts; the Publications
Office of the EU serves the same texts at `https://publications.europa.eu/resource/celex/`
plus the CELEX number. Say which standards were available only as a description (ISO, DIN).
Check the retention periods in § 257 HGB and § 147 AO; they were shortened for vouchers once
already. Keep the licence note for the SDM.
One link to the chapter `understanding-ai` of *Art of Coding*, at the AI services (rules in `../book.md`).

## New terms
data protection, informational self-determination, personal data, special categories of personal
data, pseudonymization, anonymization, GDPR, BDSG, purpose limitation, data minimization,
protection goal, Standard Data Protection Model, records of processing activities, technical and
organizational measures, authorization concept, encryption in transit, encryption at rest, data
protection by design, deletion concept, processing on behalf of a controller, DSK.

## Sources
- DSK: Das Standard-Datenschutzmodell (the Standard Data Protection Model, in German), version 3.1a (version 3.1 adopted on May 14, 2024), section C1, <https://www.datenschutz-mv.de/static/DS/Dateien/Datenschutzmodell/SDM-Methode-V31a.pdf>. Attribution as the license requires: Konferenz der unabhängigen Datenschutzaufsichtsbehörden des Bundes und der Länder (Datenschutzkonferenz), Datenlizenz Deutschland – Namensnennung – Version 2.0 (<https://www.govdata.de/dl-de/by-2-0>). Content summarized, translated and applied to an example of our own.
- Federal Commissioner for Data Protection and Freedom of Information (BfDI): Die Grundlagen des Datenschutzrechts (foundations of data protection law, in German), <https://www.bfdi.bund.de/DE/Buerger/Inhalte/Allgemein/Datenschutz/GrundlagenDatenschutzrecht.html>; Federal Constitutional Court, judgment of December 15, 1983, 1 BvR 209/83 and others, headnote 1 (in German), <https://www.bundesverfassungsgericht.de/SharedDocs/Entscheidungen/DE/1983/12/rs19831215_1bvr020983.html>
- Bundesdatenschutzgesetz (BDSG), §§ 1, 22, 26 and 34 (in German), <https://www.gesetze-im-internet.de/bdsg_2018/>. English translation, as of June 2021: <https://www.gesetze-im-internet.de/englisch_bdsg/>
- European Court of Justice, judgment of September 4, 2025, C-413/23 P, paras. 76 to 86, <https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:62023CJ0413>. It concerned the data protection regulation for the institutions of the EU (2018/1725), which uses the same term. On anonymous data: recital 26 GDPR
- GDPR, Art. 9, 10, 12, 15 to 21, 25 and 34, official text as in source 16
- DSK: Kurzpapier Nr. 17, Besondere Kategorien personenbezogener Daten (short paper on special categories, in German), as of March 27, 2018, <https://www.datenschutzkonferenz-online.de/media/kp/dsk_kpnr_17.pdf>
- European Court of Justice, judgment of October 4, 2024, C-21/23 (Lindenapotheke), paras. 83 to 90, <https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:62023CJ0021>
- Data Protection Commissioner of Hesse: Handreichung zum Beschäftigtendatenschutz nach dem Urteil C-34/21 (employee data after the ruling, in German), May 2023, <https://datenschutz.hessen.de/sites/datenschutz.hessen.de/files/2023-05/handreichung_beschaeftigtendatenschutz_eugh-urteil.pdf>
- Section 87(1) no. 6 of the Works Constitution Act (BetrVG), in German, <https://www.gesetze-im-internet.de/betrvg/__87.html>
- § 38 BDSG (in German), <https://www.gesetze-im-internet.de/bdsg_2018/__38.html>
- Asshoff Legal: Datenschutzbeauftragter abgeschafft? § 38 BDSG (in German), as of December 8, 2026, <https://asshoff.legal/artikel/datenschutzbeauftragter-pflicht-abschaffung-38-bdsg-buerokratieabbau-2026.html>; Federal Government: Ergebnisse der Kabinettssitzung vom 9. Dezember 2026 (results of the cabinet meeting, in German), <https://www.bundesregierung.de/breg-de/aktuelles/bundeskabinett-ergebnisse-2464072>
- Council of the EU: regulation "Omnibus IV", PE-CONS 49/26, procedure 2025/0130(COD), <https://data.consilium.europa.eu/doc/document/PE-49-2026-INIT/en/pdf>; list of "A" items of December 11, 2026, document 16927/26, <https://data.consilium.europa.eu/doc/document/ST-16927-2026-INIT/en/pdf>
- European Commission: proposal COM(2025) 837, November 19, 2025, <https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=CELEX:52025PC0837>
- Council of the EU: negotiating mandate, document 14756/26, October 22, 2026, <https://data.consilium.europa.eu/doc/document/ST-14756-2026-INIT/en/pdf>, and press release of October 21, 2026
- European Parliament: procedure 2025/0360(COD), as of October 27, 2026, <https://oeil.europarl.europa.eu/oeil/en/procedure-file?reference=2025/0360(COD)>
- GDPR, Art. 13 and Chapter IV (Art. 25, 28, 30, 32, 33 and 35), official text: <https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32016R0679>
- DSK: Orientierungshilfe Künstliche Intelligenz und Datenschutz (guidance on AI and data protection, in German), version 1.0, May 6, 2024, sections 1.7, 1.9, 2.2, 2.4, 2.5, 3.1 and 3.3, <https://www.datenschutz-bayern.de/dsbk-ent/DSK_OH_KI_und_Datenschutz.pdf>
- Regulation (EU) 2024/1689 (AI Act), Art. 4 as amended by Regulation (EU) 2026/1744 of July 8, 2026, Art. 1 point 5, <https://eur-lex.europa.eu/eli/reg/2026/1744/oj/eng>
- DIN EN ISO/IEC 27555:2025-09, guidelines on personally identifiable information deletion, replaces DIN 66398:2016-05, <https://www.dinmedia.de/en/standard/din-en-iso-iec-27555/390032326>. The text of the standard was not available to us.
- § 257 HGB (in German), <https://www.gesetze-im-internet.de/hgb/__257.html>; § 147 AO (in German), <https://www.gesetze-im-internet.de/ao_1977/__147.html>
- § 15 Abs. 4 AGG (equal treatment act, in German), <https://www.gesetze-im-internet.de/agg/__15.html>; § 61b ArbGG (labor courts act, in German), <https://www.gesetze-im-internet.de/arbgg/__61b.html>
