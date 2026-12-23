> **Status:** new, 2026-12-23. The wording of the first chapter prompt was not
> kept. The section "Subagents" is original; the rest was drawn from the finished
> chapters, the plan and the decisions.

## Goal
Each chapter brings the reader to a goal they can test: they can do something
afterwards that they could not do before, and they can prove that it works.

## Situation
The plan (`00-buchplan.md`) is approved and the repository builds.
This prompt holds the rules for all chapters. What a single chapter contains is in
`kapitel/NN-*.md`. Chapter 21 is made with `04-glossar.md`.

## Task
Write chapter `[NN]` in German to `chapters/NN-name/content/NN-name.md`, using
`kapitel/NN-name.md`. Draw its figures with `chapters/NN-name/scripts/diagrams.py`
and add its terms to `chapters/21-glossar/scripts/glossary.txt`.
Write the chapters in order, 1 to 20.

## Material
### House style
Every chapter has this shape:

1. `# Kapitel N: Titel`, then `**Lernziel:** Nach diesem Kapitel kannst du ...`
   and `**Voraussetzungen:** ...`.
2. Where it matters, a box `> **Zum Stand:** ...`: what was tested on which
   version and when, and what was not.
3. Section N.1 opens with a short scene from everyday work that shows the problem.
   The chapter returns to it later.
4. Numbered sections `## N.M`, with unnumbered `###` headings below them.
5. Figures: the image with a descriptive alternative text, then an italic line
   `*Abbildung N.M: ...*` that says what to see in it.
6. Boxes for the few most important points: `> **Merksatz:**`,
   `> **Praxistipp:**`, `> **Vorsicht:**`.
7. `## N.x Übung: ...` in parts or steps with minutes, a `<details>` block with
   `<summary>Lösungshinweise</summary>`, then `### So prüfst du deine Lösung`.
8. `## N.y Zusammenfassung` with a few bullets, then `### Kontrollfragen` (about
   five, answers in `<details>`), `### Neue Begriffe` (a comma-separated list that
   ends with "Kurze Erklärungen stehen im Glossar (Kapitel 21).") and
   `### Ausblick` with the bridge to the next chapter.
9. `## Quellen`: a numbered list, cited in the text as [1], [2].

Language: address the reader as "du" in lower case. Short sentences, everyday
comparisons, dry humour now and then, no marketing words. Many small tables.
A new term is **bold** at first mention, with the English word in brackets, and
is explained at once.
Length: 2,000 to 6,000 words, as much as the learning goal needs.

Commands: `$` is a normal user, `#` is root, `PS>` is PowerShell. Outputs are real
and shortened, never invented. Comments in code examples may be German, without
umlauts.

### The idea that runs through the book
A measure without proof is a hope. Every measure ends with a proof (*Nachweis*),
the expected result is written down before the test, and every test that should
fail has a counter-check (*Gegenprobe*) that should succeed.

### People and places
- An invented planning office (*Planungsbüro*) with twelve staff. Jonas looks
  after its IT on the side. *Die Chefin* decides and pays. An external service
  provider looked after the firewall before Jonas did.
- The case study is the Akira attack on the Berliner Hochschule für Technik in
  February 2024, from its public post-mortem report. It is told in chapter 14 and
  used again in 15, 16 and 19.
- Prof. Lind leads the physics institute in chapter 14.

### The lab (built in chapter 2, used everywhere)
| Machine | Role | Address |
|---|---|---|
| `fw` (VM 201) | OpenBSD 8.0, 1 GB RAM, 32 GB disk | `vio0` 10.10.10.1, `vio1` 10.10.20.1, `vio2` 10.10.30.1 |
| `admin` (211) | Debian 13, administration, in the LAN | 10.10.10.10 |
| `gast` (221) | Debian 13, guest network | 10.10.20.10 |
| `web` (231) | Debian 13 with Podman, Juice Shop on port 3000, DMZ | 10.10.30.10 |
| `wacht` | log collector with rsyslog and OpenSMTPD, from chapter 16 | 10.10.10.20 |

- Bridges `vmbr10` (LAN), `vmbr20` (guests) and `vmbr30` (DMZ) have no network card
  and no address on the Proxmox host. The lab has no way to the internet: tools
  are installed in the Debian template (900, `debian-vorlage`) beforehand.
- The Debian interface is `ens18`. The snapshot is called "sauber".
- WireGuard uses 10.10.40.0/24 (firewall .1, laptop .2) and UDP 51820. The branch
  office is 10.20.10.0/24.
- Chapter 14 uses the VLAN-aware bridge `vmbr40` and the VLANs 110 to 210 with
  10.20.VLAN.0/24.

### The rule matrix (planned in 8, built in 9, extended later)
| No. | From | To | Allowed |
|---|---|---|---|
| 1 | LAN | firewall | SSH |
| 2 | all | firewall | ping |
| 3 | LAN | `web` | SSH |
| 4 | LAN | `web` | 3000 |
| 5 | guests | `web` | 3000 |
| 6 | LAN | `gast` | SSH (exercise 8.9) |
| 7 | guests | firewall | UDP 51820 (chapter 11) |
| 8 | tunnel | `web` | SSH (chapter 11) |
| 10 to 13 | university zones | | chapter 14 |
| none | guests, `web` | `wacht` | TCP 514 (chapter 16) |

Everything else is blocked and logged. `pf.conf` uses `set block-policy drop`,
`block log all`, `antispoof`, the table `<gesperrt>` (later also `<rateversuche>`),
rule numbers as comments and `pass out inet`. IPv6 is blocked on purpose until
section 9.6. New rules are loaded with a lifeline that restores `pf.conf.gut` after
120 seconds.

### Terms that must not vary
Passwort (not Kennwort), Host (not Gastgeber), Technikverwaltung (not Technikzone),
Sicherungspunkt for snapshot, Einstufung for the result of a risk rating, Zone,
Regelmatrix, Nachweistabelle, Gegenprobe.
Risk levels in the DSFA example are gering, mittel, hoch.

## Subagents
- Write chapter 1 yourself first and show it to me. After my approval, it is the
  model for style and depth, because separate agents otherwise drift apart.
- Then use one subagent per chapter, at most 4 at the same time, because each
  one adds cost.
- Give each subagent the approved plan, chapter 1, the glossary list, the rules
  and the primary sources for its chapter, because it does not know this
  conversation.
- Write a chapter only after the chapters it depends on are finished.
- Write the glossary yourself at the end, and check terms, cross-references and
  repetition across all chapters, because no subagent sees the whole book.

## Done when
1. A reader who knows only the earlier chapters can follow the text and do the
   exercise in the lab as it stands at that point.
2. Every figure, section and exercise that the text mentions exists, numbers run
   without gaps, and every [n] has an entry under "Quellen".
3. Every item in the chapter prompt is covered.
4. The terms under "Neue Begriffe" are the terms in `glossary.txt` for the chapter.
5. `make check glossary html` runs without an error, and you looked at every figure.

## Good example
<example>
Der Befehl `ping` schickt einem Rechner eine Anfrage und wartet auf Antwort. Ein
ausbleibendes Echo allein beweist aber wenig. Vielleicht ist die Netzwerkkarte
falsch eingerichtet, und `ping` würde *überhaupt nichts* erreichen.
</example>
Not like this: "ping ist ein wichtiges und mächtiges Werkzeug, mit dem sich die
Konnektivität umfassend überprüfen lässt."

## Rules
- Take syntax, versions, numbers and legal statements from the primary sources
  named in the chapter prompt. Where you cannot check one, write
  `[PRÜFEN: what and where]` in the text, because a visible gap is better than a
  confident mistake.
- Name the operating system for every pf example, because pf on OpenBSD differs
  from pf on FreeBSD and macOS.
- Attacks happen only in the isolated lab. Explain each one from the defender's
  side: how to notice it, what protects, how to prove the protection. Give no
  instructions for breaking into systems.
- Say in legal parts that they are no legal advice, and in chapter 3 that no
  lawyer reviewed it, because readers must know how far they can rely on it.
- Use your own words, examples and diagrams, because the books and standards are
  protected by copyright. Name the licence where you use an open catalogue.
- Refer to other sections by number, and only backwards for knowledge the reader
  needs now.
- Do not state in the text that something was run, unless you ran it.

## Questions and uncertainty
If something is unclear and a wrong guess would waste the work, ask me first.
If you do not know something, say "I don't know". Do not guess.

## Report
At the end, tell me:
- what you wrote, and where
- which commands you ran on which system, and which you only took from sources
- the open [PRÜFEN] marks and what each one needs
