# Rules for work in this repository

For everybody who changes the book, people and AI alike. The full rules are in [`prompts/book.md`](prompts/book.md), Part A.

- **Always update docs and prompts after implementing a new idea or a change** (rule by Ralf, 29 December 2026). It belongs to the same pull request. Go through this list:
  - `CONTENTS.md`: titles, sections, order
  - `prompts/plan.md`: the entry of the chapter, required items, decisions in section 3, tools in section 4
  - `prompts/chapters/LABEL.md`: goal, outline, figures, exercise, tests, terms, sources
  - `prompts/book.md`: rules that hold for every chapter, the lab, the build and the look of the book
  - `prompts/README.md`: how the prompts are used
  - `README.md`: topics, state, build, structure
  - `ROADMAP.md`: remove an idea that is now in the book
- Compare with the chapter itself, not with memory. Then run `make diagrams glossary check`. The check finds differences in titles, sections, goals, terms, sources and tests, but not a topic that is missing in the plan.
- A change of content starts in the English chapter and is carried over to the German one. Then run `make translated CHAPTER=LABEL`.
- Change code only here, in the chapters. The repository `security-book-examples` is generated with `make export`.
- Figures and the glossary are generated too. Change their sources.
