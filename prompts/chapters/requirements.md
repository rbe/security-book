# Which Rules Apply

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can give reasons why a requirement applies to your
  organization or a project, go through one topic in the catalog of Grundschutz++, and decide whether
  a project needs an impact assessment.
- **Prerequisites:** Chapters @risks and @data-protection. For Part B of the exercise you need a
  computer with `curl` and `jq`, for everything else only something to write with.

## Opening scene
The office may plan a substation for the municipal utility. First comes a questionnaire with 64
lines: NIS-2, risk method, impact assessment, two boxes and an empty column "Proof". Jonas
ticks "yes" where he has heard the word before. This chapter answers row 9 (NIS-2). Rows 17 (method)
and 31 (impact assessment for personnel data) lead to chapter @one-analysis, where the form goes back.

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
    The threshold analysis in three steps, and the nine criteria. Art. 10 GDPR in one paragraph, and
    what the lists of the DSK bind.
  - How does it work?
  - An excerpt as an example
    With the levels low, medium, high.
- Exercise: Does it apply to you?

## Figures
- `dpia.svg`: Decision path: standard case in the law, mandatory list of the DSK, two or more
  criteria, otherwise note the reasons Caption: "The preliminary check is called a threshold
  analysis. A no is written down as well."

## Exercise
Part B: five requirements from group NOT.4, each with its state and proof; "fulfilled" without proof
counts as open. Sample solution: the planning office and its guest Wi-Fi from the exercise of chapter
@data-protection. Chapter @one-analysis goes on with the same project.

- Part A: What applies to you? (15 minutes)
- Part B: One topic from the catalog (20 minutes)
- Part C: Threshold analysis (15 minutes)

## Take care
State openly that no lawyer reviewed the chapter. Read every article in the original law. EUR-Lex
refuses scripts; chapter file `data-protection.md` names the way around. Check the current state of
the EU Digital Omnibus (national DPIA lists). Keep the licence notes for the catalog. The joint
analysis and the SDM are in chapter @one-analysis.

## Tests
- `debian.sh`: the two queries of the BSI catalog Grundschutz++ with jq. If the first check fails,
  the BSI has moved or changed the catalog: look at the chapter again.

## New terms
NIS-2, Grundschutz++, IT-Grundschutz, data protection impact assessment, threshold analysis.

## Sources
- BSI Act (BSIG), Section 28 (which entities are covered, in German), <https://www.gesetze-im-internet.de/bsig_2025/__28.html>
- BSI Act (BSIG), Section 30 (risk management measures, in German), <https://www.gesetze-im-internet.de/bsig_2025/__30.html>
- BSI Act (BSIG), Section 38 (duties of management, in German), <https://www.gesetze-im-internet.de/bsig_2025/__38.html>
- BSI Standard 300-1: Methodik Grundschutz++, version 1.0, October 20, 2026, published on October 26, 2026 (in German), especially section 4 and annex 3 (criteria 14, 15, 27 to 30), <https://www.bsi.bund.de/dok/grundschutz-plus-plus>
- BSI: Anwenderkatalog Grundschutz++ (user catalog, in German), as of December 18, 2026, Stand-der-Technik-Bibliothek, <https://github.com/BSI-Bund/Stand-der-Technik-Bibliothek>, license CC BY-SA 4.0. All numbers were counted from this file. On data protection as an interface, see GC.9.1. The English versions of single requirements in this chapter are our own translation.
- HiSolutions: Grundschutz++ kompakt, Der Anwenderkatalog nach BSI-Standard 300-1 (the catalog in brief, in German), fall 2026, <https://www.hisolutions.com/fileadmin/PDF/Knowhow-to-go/Know-how2go__Grundschutz___Anwenderkatalog_nach_BSI-Standard_300-1_Benjamin-Neweling.pdf>
- NIST: Cybersecurity Framework 2.0, Resource & Overview Guide (SP 1299), February 2024, <https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.1299.pdf>
- Art. 10, 35 and 36 GDPR, official text: <https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32016R0679>
- Datenschutzkonferenz: Liste von Verarbeitungsvorgängen nach Art. 35 Abs. 4 DS-GVO für den nichtöffentlichen Bereich (list of processing that needs an impact assessment, in German), version 1.1, October 17, 2018, <https://datenschutz-hamburg.de/fileadmin/user_upload/HmbBfDI/Datenschutz/Informationen/DSFA_Muss-Liste_fuer_den_nicht-oeffentlicher_Bereich_-_Stand_17.10.2018.pdf>. The nine criteria come from the working paper WP 248 rev. 01 that is named there.
- Datenschutzkonferenz: Geschäftsordnung (rules of procedure, in German), as of February 2024, section A, <https://www.datenschutzkonferenz-online.de/media/dsk/Geschaeftsordnung_DSK_Stand_Februar-2024.pdf>
- European Commission: Proposal COM(2025) 837, November 19, 2025, <https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=CELEX:52025PC0837>
- Council of the EU: negotiating mandate, document 14756/26, October 22, 2026, <https://data.consilium.europa.eu/doc/document/ST-14756-2026-INIT/en/pdf>, and press release of October 21, 2026
- European Parliament: procedure 2025/0360(COD), as of October 27, 2026, <https://oeil.europarl.europa.eu/oeil/en/procedure-file?reference=2025/0360(COD)>
