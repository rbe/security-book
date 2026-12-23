> **Status:** new, 2026-12-23, drawn from the finished chapter and its generator.

## Goal
Readers look up any term of the book, see its English name for use with manuals, and
find the chapter that explains it. A self-test shows which terms they still confuse.

## Situation
Chapters 1 to 20 are finished. Each one lists its terms under "Neue Begriffe", and
`chapters/21-glossar/scripts/glossary.txt` has collected them. `glossary.py` exists
(see `02-repository.md`).

## Task
1. Give every term in `glossary.txt` one German sentence that a newcomer understands
   without the chapter. Format: `chapter|German|English|explanation`.
2. Write `intro.md`: learning goal, "keine" as prerequisite, how to read an entry,
   and the heading "21.1 Begriffe von A bis Z".
3. Write `self-test.md`: section 21.2 with the twelve pairs below and folded answers
   that name the chapter, "So prüfst du deine Lösung", and 21.3 "Wie es weitergeht",
   a short end that asks the reader to restore one file from their backup today.
4. Run `make glossary`.

## Material
The first edition has 181 terms. They are listed under "New terms" in the chapter
prompts.

The twelve pairs: Schwachstelle und Risiko; Integrität und Authentizität;
Verschlüsselung und Hashfunktion; digitale Signatur und Signatur in der
Angriffserkennung; geschlossener und gefilterter Port; NAT und Firewallregel;
Netzfirewall und Host-Firewall; Fehlalarm und übersehener Angriff; CVE und CVSS;
Anmeldung und Zugriffskontrolle; Schutzbedarf und Schutzklasse; IT-Sicherheit und
Datenschutz.

## Done when
1. `make glossary` finishes without an error: every term from "Neue Begriffe" is in
   the glossary, and the other way round.
2. No explanation uses another special term that has no entry, except everyday words.
3. No explanation contradicts its chapter.

## Rules
- Use your own words. Do not copy definitions from standards.
- One sentence per term, because a glossary is for looking up, not for learning.
- Change `glossary.txt`, `intro.md` or `self-test.md`, never `21-glossar.md`, because
  the generator overwrites it.

## Questions and uncertainty
If a term is used in two meanings in the book, tell me instead of choosing one.

## Report
Number of terms, result of `make glossary`, and every term whose chapter you had to
correct.
