# Assessing Risks

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can name the five greatest risks to your network,
  rate them, and put them in order of urgency.
- **Prerequisites:** none. You need only something to write with, and about an hour for the
  exercise.

## Opening scene
An office with twelve staff buys a good firewall. Four months later all project files
are encrypted: an attachment that looked like an invoice, outgoing traffic that was
allowed, a drive everybody could write to, and the backup on the same drive. Four
circumstances, not one mistake. The firewall worked without a fault.

## Outline and content
- Why a firewall alone is not enough
  End with the box "Outside Germany": the BSI is the German authority, and readers elsewhere
  look up their own (CISA, NCSC, ANSSI). Only the English edition has this box.
- What to protect: the security objectives
  The objectives and how they compete.
  - The objectives compete
  - Protection requirement: how bad would it be?
    Two levels, normal and high, as in Grundschutz++.
  - Protection classes: how is it destroyed?
    With the security levels from DIN 66399, and why protection class and protection requirement
    are not the same thing.
  - Three terms that are easy to mix up
- Threat, vulnerability, risk
  Told apart with one sentence pattern that the exercise reuses.
  - What this means in practice
- Who attacks?
  Groups with motive and typical way in.
  - "There is nothing to steal here"
  - Mistakes count too
- The threat model: four questions
  - Drawing borders
- Rating risks
  The four levels of frequency and damage and the matrix from BSI Standard 200-3; a column
  "Rating" and a column "Proof".
  - Common mistakes when rating
- Four ways to treat a risk
  Management can accept only risks it carries itself. Harm to other people must be reduced or
  avoided; point to section @one-risk-analysis-two-questions.
- Defense in depth
- Weighing benefit and effort
- The cycle
  - How often does the wheel turn?
    End with a pointer to chapter @requirements for readers who need a recognized method.
- Exercise: Your risk list
  - Sample solution for the planning office
    The five risks of the planning office. Number 5 is the visitor who reaches the network drive
    over the shared Wi-Fi; rule 5 in chapter @planning-firewalls refers to it.

## Figures
- `cycle.svg`: Cycle with the four phases Plan, Protect, Detect and Respond. Caption: "Security as
  a cycle. Each phase hands something to the next: priorities, residual risk, alarm, lessons."

## Exercise
The reader ends with five rated risks for their own network. Chapters @common-attacks,
@planning-firewalls and @responding use the list again.

- Step 1: Assets (10 minutes)
- Step 2: Ways in (10 minutes)
- Step 3: Risks (15 minutes)
- Step 4: Rate (15 minutes)
- Step 5: Choose (10 minutes)

## Take care
Take figures on attacks from the BSI situation report and name the report. The number 160
for new gaps a day also appears in chapter @vulnerabilities; take it from the same report.

## New terms
security objective, confidentiality, integrity, availability, authenticity, protection
requirement, protection class, security level, threat, vulnerability, risk, residual risk,
threat model, defense in depth.

## Sources
- BSI Standard 300-1: Methodik Grundschutz++, version 1.0, October 20, 2026, published on October 26, 2026 (in German), <https://www.bsi.bund.de/dok/grundschutz-plus-plus>. The levels of the protection requirement are in section 2.6.
- Deutsches Ärzteblatt: Datenträgervernichtung nach DIN 66399 (destroying media, in German), <https://www.aerzteblatt.de/archiv/149244>
- TU Braunschweig: Datenträgervernichtung nach DIN 66399, December 2018 (in German), <https://www.tu-braunschweig.de/fileadmin/Redaktionsgruppen/Stabsstellen/Datenschutz/Infotexte_und_Rundschreiben/datentraegervernichtung_nach_din_66399_121218.pdf>
- BSI situation report 2026 (Lagebericht), presented on November 19, 2026, statement on blackmail cases quoted from MS Aktuell (in German), <https://ms-aktuell.de/welt/bsi-lagebericht-cyberangriffe-20-11-2026/>
- BSI press release on the situation report 2026, quoted by Silicon Saxony (in German), <https://silicon-saxony.de/bsi-bsi-jahreslagebericht-cybersicherheitslage-in-deutschland-ist-angespannt-bis-kritisch/>
- BSI Standard 200-3: Risikoanalyse auf der Basis von IT-Grundschutz, version 1.0, October 2017 (in German). Levels from tables 8 and 9, matrix from figure 3 (p. 26 f.), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/BSI_Standards/standard_200_3.pdf?__blob=publicationFile>

Further reading: Bruce Schneier, *Secrets and Lies. Digital Security in a Networked World*, 15th Anniversary Edition, Wiley 2015.
