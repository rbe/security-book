> **Status:** reconstructed on 2026-12-23 from the finished repository. The
> requests behind it are quoted in `../anweisungen.md` (no. 9, 11, 18 and 19).

## Goal
The book is written in Markdown and built as HTML, Word, LibreOffice and PDF
from one repository. Everything that belongs to a chapter lies together, so that
I can edit one chapter without searching.

## Situation
The repository starts empty, except for `prompts/` and `00-buchplan.md`.
The chapters follow later. Until then, test the build with a short sample chapter
that has a table, a code block, a figure, a `<details>` block and a quote box, and
remove it afterwards.
Tools: GNU make, pandoc 3, Python 3 (standard library only), XeLaTeX,
`rsvg-convert` (librsvg) and the DejaVu fonts.

## Task
1. Set up the folders, the Makefile and the pandoc filter.
2. Write the Python helper for the diagrams and the glossary generator.
3. Write a German `README.md`: state of the book, table of contents, how to
   build, how to edit diagrams and glossary, what each folder holds.

## Material
### Layout
```
00-buchplan.md          the plan
Makefile
metadata.yaml           title and settings for pandoc
chapters/NN-name/
  content/NN-name.md    the text
  images/*.svg          the figures
  scripts/diagrams.py   draws the figures of this chapter
chapters/21-glossar/scripts/
  glossary.txt, glossary.py, intro.md, self-test.md
tools/                  shared: svg.py, book.lua, book.css, pdf.tex,
                        reference.docx, reference.odt
prompts/
build/                  results, not in Git
```
`.gitignore`: `build/`, `__pycache__/`, `*.ppm`.

### metadata.yaml
Title "IT-Sicherheit für das eigene Netz", subtitle "Planen, schützen, prüfen
mit OpenBSD, Linux, Windows und macOS", `lang: de-DE`, table of contents with
depth 2 and the title "Inhalt". For PDF: class `scrreprt`, A4, 11pt, margin
25mm, `numbers=noenddot`, DejaVu Serif, Sans and Sans Mono (mono scaled to 0.8),
coloured links.

### Makefile targets
| Target | What it does |
|---|---|
| `all` | all four formats, as `build/it-sicherheit.*` |
| `html` | one file with embedded images and `tools/book.css` |
| `docx`, `odt` | with the style templates `tools/reference.*` |
| `pdf` | through XeLaTeX with `tools/pdf.tex`, numbered sections, contents with depth 1 |
| `check` | finds missing images and broken SVG files |
| `open-marks` | lists open `[PRÜFEN` marks |
| `diagrams` | runs every `chapters/*/scripts/diagrams.py` |
| `glossary` | rebuilds chapter 21 and checks its terms |
| `release` | `check`, then stops at open marks, then `all` |
| `clean`, `help` | delete the results; list the targets |

Chapters, images and diagram scripts are found by wildcard, so that a new chapter
needs no change in the Makefile. Pandoc reads
`markdown+lists_without_preceding_blankline+rebase_relative_paths`, because the
image links are relative to the chapter file.

### tools/book.lua (pandoc filter)
- `<details>` and `<summary>` fold in HTML. In the other formats the summary
  becomes a bold line and the content stays visible.
- An italic line "Abbildung N.M: ..." directly after an image becomes the caption.
- Images fill the text width.
- Table columns get widths by content, so that long cells wrap in PDF and Word.
- For PDF, "Kapitel N:" and "N.M" are removed from the headings, because LaTeX
  numbers them itself. Headings without a number stay unnumbered.

### tools/pdf.tex
Long command lines wrap, figures stay where they are in the text, captions are
small, italic and without an automatic label.

### tools/svg.py
A class `Drawing(width, height, title, description)` with `box`, `text`, `line`
(arrow, dashed, both ends), `cross`, `raw` and `save`. Boxes have rounded corners
and the text sits in the middle. It prints a warning when a text is wider than its
box. Every SVG has `<title>` and `<desc>`, a white background and Helvetica.
Colours (fill, stroke): blue `#e0ecf8`, `#1d4e89`; green `#e3f1e5`, `#2f6b3a`;
yellow `#fdf0d5`, `#8a5a00`; red `#f9e1de`, `#9b2c1f`; gray `#f1f5f9`, `#64748b`;
white `#ffffff`, `#1d4e89`.

### Glossary generator
`glossary.txt` has one term per line: `chapter|German|English|explanation`.
`glossary.py` builds `content/21-glossar.md` from `intro.md`, the sorted terms and
`self-test.md`. It sorts umlauts like the base letter and stops with an error when
a term is missing from the list "Neue Begriffe" of its chapter, or the other way
round.

## Done when
1. `make all` builds all four formats without an error or a missing character.
2. `make check` reports no missing image and no broken SVG, and it does report a
   broken link when you put one in as a test.
3. `make diagrams glossary` leaves no difference in Git when nothing was edited.
4. You looked at several PDF pages: no command, table or heading runs over the
   margin.
5. No file from `build/` and no test image is in Git.

## Rules
- File names, folders, comments and messages in scripts and in the Makefile are
  in English, except that chapter names, figure names and the book's own words
  stay German. The text of the book is German.
- Content, images and scripts of a chapter stay together in its folder. Shared
  code goes to `tools/`.
- Do not add a dependency beyond the tools above, because readers should be able
  to build the book with the packages of their system.

## Questions and uncertainty
If something is unclear and a wrong guess would waste the work, ask me first.
If you do not know something, say "I don't know". Do not guess.

## Report
At the end, tell me what you created, which builds you ran and with what result,
and what you did not check.
