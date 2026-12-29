# Requirements for Larger Projects

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can give reasons why a requirement applies to a
  project, treat the risks for the organization and for people in one shared analysis, and turn a
  goal into a measure that can be tested.
- **Prerequisites:** Chapters @risks and @data-protection. For Part B of the exercise you need a
  computer with `curl` and `jq`, for everything else only something to write with.

## Opening scene
The office may plan a substation for the municipal utility. First comes a questionnaire with 64
lines: NIS-2, risk method, impact assessment, two boxes and an empty column "Proof". Jonas
ticks "yes" where he has heard the word before. The chapter ends with the form going back: eleven
times "no", and a proof behind every "yes".

## Outline and content
- The questionnaire with 64 rows
- Which requirement applies to you?
  A box "Outside Germany", only in the English edition, says which of the frameworks hold elsewhere
  and what others name in their place.
  One table: NIS-2 and DPIA are duties, Grundschutz++ and the SDM are tools.
- NIS-2: ten points and a signature
  Label `nis-2`. Who falls under the BSI Act (BSI-Gesetz) (§ 28), the ten points of § 30 (2) BSIG with the
  chapter that covers each (say where the book covers a point only in part), what § 38 asks of
  the management, and why clients ask an office that is not covered.
- Grundschutz++: a cycle to look things up in
  BSI Standard 300-1, the user catalog as an open OSCAL file, two queries with `jq` (the list of
  a topic, the wording of one requirement), a mapping table to the chapters of this book, and a
  box on how long the old Compendium still counts. Count the numbers in the catalog file
  yourself.
  - A look at America
    The six functions of the NIST Cybersecurity Framework 2.0 next to the four phases of chapter
    @risks.
- The data protection impact assessment
  - Do I need one?
    The threshold analysis in three steps, and the nine criteria.
  - How does it work?
  - An excerpt as an example
    With the levels low, medium, high.
- One risk analysis, two questions
  The mnemonic "data protection asks what can happen to whom, IT security asks how to solve
  it" and where it is too simple; the four types of risk from CON.2.
  - How the shared analysis works
    Six steps in which description, scenarios and measures are shared while rating and
    decision stay separate; no average of the two ratings.
  - The example: the digital personnel file
    Digital personnel files with a cloud provider. Three encryption measures answer three
    different readers, and measures create new risks.
  - Act or accept?
    Who may accept what: management accepts its own risks, but a high risk to people means
    change, stop or ask the authority first (Art. 36), and a missing legal basis is no risk
    at all.
  - Are there frameworks for this?
    Frameworks that connect both, with a judgement for whom each one is useful. Say that the
    recommended way is the book's own proposal.
- From duty to measure with the SDM
  From the original text of the SDM and with the same personnel files. Opening scene: Jonas
  ticks off the authorization concept, while sick notes lie in the mailbox and the scanner
  and the calendar says "rehab".
  - Step 1: Prepare
    The legal question first; purpose and what is not a purpose.
  - Step 2: Break down
    Four phases, nine groups of operations; data, systems, processes.
  - Step 3: Determine the protection requirement of the people
    Risk without measures. Measures lower the risk, never the need. The level counts for all
    components.
  - Step 4: Turn goals into target values
    A testable target value for each of the seven goals.
  - Step 5: Choose measures, with modules
    From chapter D1 and the building blocks: list all of them, work through building block
    60 with its numbers; the five extra steps for high risk.
  - Step 6: Implement, measure, decide
    Compare target and actual value.
  - Back to the shared table
    Which column of the shared table each result fills; add the two rows the method
    found.
  - How much of this do you need?
    How much of the SDM cube a small office needs.
- Exercise: Four requirements, one table

## Figures
- `dpia.svg`: Decision path: standard case in the law, mandatory list of the DSK, two or more
  criteria, otherwise note the reasons Caption: "The preliminary check is called a threshold
  analysis. A no is written down as well."
- `joint-analysis.svg`: Course of the shared analysis: describe, legal check, scenarios, two
  separate ratings, one list of measures, two different rules for the residual risk Caption:
  "Description, scenarios and measures are shared. The rating and the decision about the rest stay
  separate."
- `sdm-steps.svg`: Working with the SDM: prepare, break down, determine the protection
  requirement, set target values, choose measures, implement and measure, and beside them the
  column of the shared table that each step fills. Deviations lead back to planning. Caption: say
  that the six steps are the book's own division and that the SDM uses a plan, do, check, act
  cycle.

## Exercise
Part B: five requirements from group NOT.4, each with its state and proof; "fulfilled" without proof
counts as open. Part D is a small joint analysis with three scenarios. Part E turns one measure
into a target value with tasks for data, systems and processes. Sample solution: the planning
office and its guest Wi-Fi from the exercise of chapter @data-protection.

- Part A: What applies to you? (15 minutes)
- Part B: One topic from the catalog (20 minutes)
- Part C: Threshold analysis (15 minutes)
- Part D: Shared analysis (20 minutes)
- Part E: A target value (15 minutes)

## Take care
State openly that no lawyer reviewed the chapter. Read every article in the original law. EUR-Lex
refuses scripts; chapter file `data-protection.md` names the way around. Check the current state of
the EU Digital Omnibus (national DPIA lists), the list and the versions of the SDM building
blocks, and whether the SDM covers Grundschutz++ by now. Keep the licence notes for the SDM and
the catalog. Say which standards were available only as a description (ISO).

## Tests
- `debian.sh`: the two queries of the BSI catalog Grundschutz++ with jq. If the first check fails,
  the BSI has moved or changed the catalog: look at the chapter again.

## New terms
NIS-2, Grundschutz++, IT-Grundschutz, data protection impact assessment, threshold analysis, SDM
cube, catalog of reference measures, target value.

## Sources
- BSI Act (BSIG), Section 28 (which entities are covered, in German), <https://www.gesetze-im-internet.de/bsig_2025/__28.html>
- BSI Act (BSIG), Section 30 (risk management measures, in German), <https://www.gesetze-im-internet.de/bsig_2025/__30.html>
- BSI Act (BSIG), Section 38 (duties of management, in German), <https://www.gesetze-im-internet.de/bsig_2025/__38.html>
- BSI Standard 300-1: Methodik Grundschutz++, version 1.0, October 20, 2026, published on October 26, 2026 (in German), especially section 4 and annex 3 (criteria 14, 15, 27 to 30), <https://www.bsi.bund.de/dok/grundschutz-plus-plus>
- BSI: Anwenderkatalog Grundschutz++ (user catalog, in German), as of December 18, 2026, Stand-der-Technik-Bibliothek, <https://github.com/BSI-Bund/Stand-der-Technik-Bibliothek>, license CC BY-SA 4.0. All numbers were counted from this file. On data protection as an interface, see GC.9.1. The English versions of single requirements in this chapter are our own translation.
- HiSolutions: Grundschutz++ kompakt, Der Anwenderkatalog nach BSI-Standard 300-1 (the catalog in brief, in German), fall 2026, <https://www.hisolutions.com/fileadmin/PDF/Knowhow-to-go/Know-how2go__Grundschutz___Anwenderkatalog_nach_BSI-Standard_300-1_Benjamin-Neweling.pdf>
- NIST: Cybersecurity Framework 2.0, Resource & Overview Guide (SP 1299), February 2024, <https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.1299.pdf>
- Art. 35 GDPR, official text: <https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32016R0679>
- Datenschutzkonferenz: Liste von Verarbeitungsvorgängen nach Art. 35 Abs. 4 DS-GVO für den nichtöffentlichen Bereich (list of processing that needs an impact assessment, in German), version 1.1, October 17, 2018, <https://datenschutz-hamburg.de/fileadmin/user_upload/HmbBfDI/Datenschutz/Informationen/DSFA_Muss-Liste_fuer_den_nicht-oeffentlicher_Bereich_-_Stand_17.10.2018.pdf>. The nine criteria come from the working paper WP 248 rev. 01 that is named there.
- European Commission: Proposal COM(2025) 837, November 19, 2025, <https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=CELEX:52025PC0837>
- Council of the EU: negotiating mandate, document 14756/26, October 22, 2026, <https://data.consilium.europa.eu/doc/document/ST-14756-2026-INIT/en/pdf>, and press release of October 21, 2026
- European Parliament: procedure 2025/0360(COD), as of October 27, 2026, <https://oeil.europarl.europa.eu/oeil/en/procedure-file?reference=2025/0360(COD)>
- BSI: IT-Grundschutz-Kompendium, edition 2023, module CON.2 Datenschutz (data protection, in German), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/03_CON_Konzepte_und_Vorgehensweisen/CON_2_Datenschutz_Edition_2023.pdf?__blob=publicationFile&v=3>
- Datenschutzkonferenz: Das Standard-Datenschutzmodell (in German), version 3.1a (version 3.1 adopted on May 14, 2024), sections A1, C1, D1 to D4, E1 and E6, <https://www.datenschutz-mv.de/static/DS/Dateien/Datenschutzmodell/SDM-Methode-V31a.pdf>. Credit: Konferenz der unabhängigen Datenschutzaufsichtsbehörden des Bundes und der Länder (Datenschutzkonferenz), Datenlizenz Deutschland – Namensnennung – Version 2.0 (<https://www.govdata.de/dl-de/by-2-0>). Content summarized, translated and applied to an example of our own.
- Art. 36 GDPR, official text as in source 8
- Bayerischer Landesbeauftragter für den Datenschutz: Risikoanalyse und Datenschutz-Folgenabschätzung (risk analysis and impact assessment, in German), version 1.0, May 1, 2022, chapter IV.5, <https://www.datenschutz-bayern.de/dsfa/OH_Risiko.pdf>. On harm and risk levels also: Datenschutzkonferenz, Kurzpapier Nr. 18, April 26, 2018, <https://lfd.niedersachsen.de/download/130405>
- NIST: Privacy Framework 1.1 (CSWP 40), December 8, 2026, section 1.2, <https://nvlpubs.nist.gov/nistpubs/CSWP/NIST.CSWP.40.pdf>
- ISO/IEC 27701:2025, <https://www.iso.org/standard/27701>; ISO/IEC 27557:2022, <https://www.iso.org/standard/71675.html>; ISO/IEC 29134:2023, <https://www.iso.org/standard/86012.html>. Only the descriptions by ISO were evaluated, not the texts of the standards.
- MDN Web Docs: Threat modeling frameworks, <https://developer.mozilla.org/en-US/docs/Web/Security/Threat_modeling/Frameworks>
- Martin Rost, Unabhängiges Landeszentrum für Datenschutz Schleswig-Holstein: Wie viel IT-Grundschutz steckt im SDM? (how much IT-Grundschutz is in the SDM, in German), talk of September 8, 2025, <https://www.datenschutzzentrum.de/uploads/sommerakademie/2025/SAK2025_IB09_SDMITGS.pdf>
- Datenschutzkonferenz: Bausteine zum Standard-Datenschutzmodell (modules, in German), retrieved on December 23, 2026, <https://www.datenschutz-mv.de/datenschutz/datenschutzmodell/>. Used in the text: module 60 "Löschen und Vernichten", version 1.0a of September 2, 2020. License and note on changes as in source 14.
