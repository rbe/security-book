# Prompts

The book can be made again with these prompts. There are two kinds, and the book plan:

| File | Content |
|---|---|
| [`book.md`](book.md) | The prompt for the whole book: Part A with decisions, the language of the book, rules, lab and fixed terms, then steps 1 to 7 from the plan to the final edit |
| [`chapters/LABEL.md`](chapters/) | One prompt for each chapter except the glossary: learning goal, outline with content, figures, exercise, tests, terms and sources |
| [`plan.md`](plan.md) | The book plan, the result of step 1 together with the [table of contents](../CONTENTS.md). When you rebuild the book, step 1 writes both anew |

Only the current version of each prompt is here. Older ones are in the Git history.

## Rebuild the book

Work through the seven steps in `book.md` in order. This works best with a model that can write files and run commands, for example Claude Code. The whole folder `prompts/` must be in the repository. Calls as examples:

```text
Read Part A and step 1 of prompts/book.md and do step 1.
```

```text
Read Part A and step 3 of prompts/book.md, then prompts/chapters/planning-firewalls.md,
and write chapter `planning-firewalls`.
```

Step 4, the translation, waits ([The German edition](../README.md#the-german-edition)). The call is then:

```text
Read Part A and step 4 of prompts/book.md, then translate chapter `planning-firewalls`.
```

## What to expect

- **The same book, not the same wording.** Structure, topics, examples, lab, figures and sources are fixed. The model writes the sentences anew each time.
- **The prompts describe the state of December 2026.** Versions, laws and links change. Step 6 names what to look at first.
- **Checking the commands** takes OpenBSD, Proxmox VE, Windows and macOS. Step 6 checks what did not run while writing.
- **Chapter `simulating-attacks` stays without instructions for breaking in.** A safety filter stopped such parts the first time. The prompt is prepared for that.
- **Nobody has tried the rebuild.** The prompts were derived from the finished book, its decisions and earlier versions, and compared with the book. The book has not been made again with them yet.

## Keep them up to date

This is a general rule by Ralf: after every new idea or change, docs and prompts are updated. [`CLAUDE.md`](../CLAUDE.md) lists all files to go through. When the book changes, the matching prompt changes in the same pull request, so that it describes the result: what concerns one chapter goes into its file, everything else into `book.md`. Every fact stands in one place only. `make check` reports when the learning goal, prerequisites, outline, sources or tests in a chapter file no longer match the chapter, when a chapter is missing in the list of required items in `plan.md`, when it is missing or in the wrong place under "Topics" in the README of the repository, and when the machines or the rule matrix of the lab in `book.md` differ from the chapters. Prompts for single changes and old versions are not added. Internal identifiers, links to sessions and email addresses do not belong here, because the repository may be published with the book.
