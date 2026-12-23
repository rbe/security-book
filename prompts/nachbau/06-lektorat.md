> **Status:** reconstructed on 2026-12-23. The offer that Ralf accepted is quoted in
> `../anweisungen.md` (no. 20). The rules, checks and limits are those the read-through
> used, written down again afterwards. The wording of the longer brief was not kept.

## Goal
The book reads as if one person had written it in one go. A reader who works through
it from chapter 1 to 21 never meets a wrong reference, a contradiction, a term with
two names or an exercise that does not work.

## Situation
The 21 chapters were written and corrected in several rounds, and chapters were added
and renumbered along the way. Every chapter was checked alone. Nobody has read the
whole book in order yet.

## Task
Read all chapters completely and in order, 1 to 21, as an editor. Read them yourself,
because consistency shows only to somebody who has seen everything.

1. Check consistency, repetition, terms and cross-references, and whether each chapter
   builds only on the ones before it.
2. Fix clear errors in one pull request.
3. List larger changes for me, each with place, problem, proposal and recommendation.
   Do not make them.

## Material
- The chapters, `00-buchplan.md`, `README.md`, `glossary.txt`
- House style, lab, rule matrix and fixed terms: `03-kapitel.md`

**A clear error** (fix it):
- a wrong section, figure, exercise, source or rule number
- a statement that contradicts another chapter or the rule set
- an exercise that cannot be done in the lab as it stands at that point
- a claim that is clearly overstated or ambiguous
- one thing with two names

**A larger change** (list it):
- new sections, moved or merged chapters, another emphasis
- new machines in the lab, a changed firewall design
- anything that needs a new test in the lab

**Deliberate, leave as it is:**
- the order of the chapters and the house style
- the notes on what was not tested, that no lawyer reviewed chapter 3, and that
  chapter 19 has no instructions for breaking in

What the first read-through found, as examples: Kennwort next to Passwort, a tunnel
test that did not go through the tunnel because the client's `AllowedIPs` lacked the
target network, a package installed on a machine without internet, recurring checks
missing from the yearly plan, a story that only fits the time before chapter 8.

## Done when
1. Every chapter was read completely. Name each one with the number of corrections.
2. Section, figure and exercise numbers exist and run without gaps; every [n] has an
   entry and every entry is used; every reference to a chapter fits what stands there.
   Check the numbers with a script, the meaning by reading.
3. For every exercise: tools are installed before they are needed, and machines and
   rules that later chapters need are still there.
4. The yearly plan in chapter 20 holds every recurring check that a chapter asks for.
5. The matrix, the rule set and the proof tables agree in chapters 8 to 11, 13, 14, 16.
6. The glossary builds, there is no open mark, no broken image, and all four formats
   build.

## Rules
- Do not reword tested commands and outputs for the sake of style, because then they are
  no longer tested. If a correction changes a command, run it again or say that it was
  not run.
- Do not smooth sentences that are only a matter of taste, because I want to see the real
  corrections in the difference.
- Change generated files at their source (`glossary.txt`, `diagrams.py`).
- Fix a term everywhere: text, figures, glossary, plan.

## Questions and uncertainty
If you cannot tell whether something is an error or intended, put it on the list and
leave the text alone.

## Report
- the corrections, grouped by kind, with the link to the pull request
- the list of larger changes, the most important first, each with a recommendation
- what you did not check, and which corrected steps were not run again
