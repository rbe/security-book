# Rules for work in this repository

For everybody who changes the book, people and AI alike. The full rules are in [`prompts/book.md`](prompts/book.md), Part A.

- **Always update docs and prompts after implementing a new idea or a change** (rule by Ralf, 29 December 2026). It belongs to the same pull request. Go through this list:
  - `CONTENTS.md`: titles, sections, order
  - `prompts/plan.md`: the entry of the chapter, required items, decisions in section 3, tools in section 4
  - `prompts/chapters/LABEL.md`: goal, outline, figures, exercise, tests, terms, sources
  - `prompts/book.md`: rules that hold for every chapter, the lab, the build and the look of the book
  - `prompts/README.md`: how the prompts are used
  - `README.md`: topics, state, the sections from "Change a chapter or a program" to "When a job is red", structure
  - `ROADMAP.md`: remove an idea that is now in the book
- **Every reference is a link, never only text** (rule by Ralf, 30 December 2026): chapters, sections, figures, parts of the book and of an exercise, steps, rules, sources, glossary terms, other books and web addresses. The build makes most of them, "References are links" in `prompts/book.md` says how. `make check` stops at one that leads nowhere, and `make links` lists where "step 3" and "rule 7" lead.
- Compare with the chapter itself, not with memory. Then run `make diagrams glossary check`. The check finds differences in titles, sections, goals, terms, sources and tests, in the order of the topics in `README.md`, and in the machines and rule numbers of the lab, but not a topic that is missing in the plan.
- **English only for now:** write no `.de.` files, and keep the German titles and names of terms. [The German edition](README.md#the-german-edition) says why, and how it starts again. Then the rule is English first, the German chapter from it, then `make translated CHAPTER=LABEL`.
- Change code only here, in the chapters. The repository `security-book-examples` is generated with `make export EXAMPLES=../security-book-examples`, which runs `make code` and also removes what is no longer in the book. [Export the programs](README.md#export-the-programs) has the steps, and both pull requests are merged right after each other.
- Show long files in pieces of about 15 lines with the same label, and explain each piece. The house style in step 3 of `prompts/book.md` has the rules.
- Figures and the glossary are generated too. Change their sources.
