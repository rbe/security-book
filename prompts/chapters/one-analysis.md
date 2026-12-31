# One Analysis for the Organization and for People

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can treat the risks for the organization and for people
  in one shared analysis, and turn a goal into a measure that can be tested.
- **Prerequisites:** Chapters @risks, @data-protection and @requirements. You need only something to
  write with.

## Opening scene
The office wants to put the personnel files into the cloud. Jonas fills in the risk list, the data
protection officer the impact assessment. Both hold "encryption", with different dates. The boss asks
whether she is paying twice. The chapter ends with the questionnaire of chapter @requirements going back:
eleven times "no", and a proof behind every "yes".

## Outline and content
A box "Outside Germany", only in the English edition, says what does not depend on the German methods.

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
    Only the two that the book uses, the SDM and Grundschutz++. The others (NIST Privacy Framework, ISO/IEC
    27701, LINDDUN) are further reading. Say that the recommended way is the book's own proposal.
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
- Exercise: One table for your project

## Figures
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
Goes on with the project from the exercise of chapter @requirements. Part A is a small joint analysis with
three scenarios. Part B turns one measure into a target value with tasks for data, systems and processes.
Sample solution: the planning office and its guest Wi-Fi.

- Part A: Shared analysis (20 minutes)
- Part B: A target value (15 minutes)

## Take care
State openly that no lawyer reviewed the chapter. Check the list and the versions of the SDM building
blocks, and whether the SDM covers Grundschutz++ by now. Keep the licence notes for the SDM. The levels are
low, medium and high.

## New terms
SDM cube, catalog of reference measures, target value.

## Sources
- BSI: IT-Grundschutz-Kompendium, edition 2023, module CON.2 Datenschutz (data protection, in German), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/03_CON_Konzepte_und_Vorgehensweisen/CON_2_Datenschutz_Edition_2023.pdf?__blob=publicationFile&v=3>
- Datenschutzkonferenz: Das Standard-Datenschutzmodell (in German), version 3.1a (version 3.1 adopted on May 14, 2024), sections A1, C1, D1 to D4, E1 and E6, <https://www.datenschutz-mv.de/static/DS/Dateien/Datenschutzmodell/SDM-Methode-V31a.pdf>. Credit: Konferenz der unabhängigen Datenschutzaufsichtsbehörden des Bundes und der Länder (Datenschutzkonferenz), Datenlizenz Deutschland – Namensnennung – Version 2.0 (<https://www.govdata.de/dl-de/by-2-0>). Content summarized, translated and applied to an example of our own.
- BSI Standard 300-1: Methodik Grundschutz++, version 1.0, October 20, 2026, published on October 26, 2026 (in German), especially section 4 and annex 3 (criteria 14, 15, 27 to 30), <https://www.bsi.bund.de/dok/grundschutz-plus-plus>
- Art. 36 GDPR, official text: <https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32016R0679>
- Bayerischer Landesbeauftragter für den Datenschutz: Risikoanalyse und Datenschutz-Folgenabschätzung (risk analysis and impact assessment, in German), version 1.0, May 1, 2022, chapter IV.5, <https://www.datenschutz-bayern.de/dsfa/OH_Risiko.pdf>. On harm and risk levels also: Datenschutzkonferenz, Kurzpapier Nr. 18, April 26, 2018, <https://lfd.niedersachsen.de/download/130405>
- BSI: Anwenderkatalog Grundschutz++ (user catalog, in German), as of December 18, 2026, Stand-der-Technik-Bibliothek, <https://github.com/BSI-Bund/Stand-der-Technik-Bibliothek>, license CC BY-SA 4.0. On data protection as an interface, see GC.9.1.
- Martin Rost, Unabhängiges Landeszentrum für Datenschutz Schleswig-Holstein: Wie viel IT-Grundschutz steckt im SDM? (how much IT-Grundschutz is in the SDM, in German), talk of September 8, 2025, <https://www.datenschutzzentrum.de/uploads/sommerakademie/2025/SAK2025_IB09_SDMITGS.pdf>
- Datenschutzkonferenz: Bausteine zum Standard-Datenschutzmodell (modules, in German), retrieved on December 23, 2026, <https://www.datenschutz-mv.de/datenschutz/datenschutzmodell/>. Used in the text: module 60 "Löschen und Vernichten", version 1.0a of September 2, 2020. License and note on changes as in source 2.

Further reading: NIST: Privacy Framework 1.1, December 8, 2026, <https://nvlpubs.nist.gov/nistpubs/CSWP/NIST.CSWP.40.pdf>, which draws data protection and security as two circles that overlap. ISO/IEC 27701:2025, <https://www.iso.org/standard/27701>, a management system for data protection that fits ISO/IEC 27001 and must be paid for. LINDDUN next to STRIDE, two lists of questions for teams that develop software, described in MDN Web Docs: Threat modeling frameworks, <https://developer.mozilla.org/en-US/docs/Web/Security/Threat_modeling/Frameworks>.
