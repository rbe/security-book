> **Status:** drawn from the finished chapter on 2026-12-23. It was not used for the
> first edition.

# Chapter 10: pf betreiben

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/10-pf-betreiben/content/10-pf-betreiben.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du Regeln im
  laufenden Betrieb ändern, Fehler anhand der Protokolle finden und den alten
  Stand wiederherstellen.
- **Prerequisites (as printed):** Kapitel 6, 7 und 9. Das Regelwerk aus Kapitel 9
  läuft auf `fw`.
- **Length in the first edition:** about 2,800 words

## Opening scene
Friday, 16:00. A colleague cannot reach the map service, "since yesterday". Jonas
changed a rule yesterday, or was it the day before? And what stood there before?

## What the chapter must cover
- Reading the log of pf (`pflog0`, `/var/log/pflog`) with `tcpdump`, filtering it,
  deciding what to log.
- States and counters (`pfctl -ss`, `-si`, `-vvsr`).
- Tables at run time; connection limits with `max-src-conn-rate` and `overload`.
- Anchors, `authpf`.
- Changing without fear: the procedure, version control, the rollback plan, tidying up.
- Fault finding as a decision tree.
- CARP and pfsync as an overview, then updates with `syspatch` and `sysupgrade`.

## Outline
- 10.1 „Seit gestern geht nichts mehr“
- 10.2 Sehen: das Protokoll von pf
  - Das Protokoll filtern
  - Was soll man aufzeichnen?
- 10.3 Sehen: Zustände und Zähler
- 10.4 Handeln: Tabellen und Grenzen
  - Adressen ohne Neuladen sperren
  - Übermäßige Verbindungen automatisch sperren
- 10.5 Ordnen: Anker
  - authpf: Regeln für angemeldete Personen
- 10.6 Ändern ohne Angst
  - Der Ablauf
  - Alte Stände aufheben
  - Der Rückfallplan
  - Aufräumen gehört dazu
- 10.7 Fehlersuche mit System
- 10.8 Wenn die Firewall ausfällt
- 10.9 Die Firewall selbst pflegen
- 10.10 Übung: Drei Fehler
- 10.11 Zusammenfassung

## Figures
- `fehlersuche.svg` (Abbildung 10.1): Entscheidungsbaum für die Fehlersuche an
  pf. Caption: „Von der Beschwerde zur Ursache in höchstens vier Schritten.“
- `carp.svg` (Abbildung 10.2): Zwei Firewalls teilen sich eine Adresse, pfsync
  überträgt die Zustände. Caption: „Beide Firewalls teilen sich eine Adresse.
  Fällt die aktive aus, übernimmt die andere.“

## Exercise
A trainee "improved" the rule set: the reader finds three faults from pflog, not
by reading the file.

Parts as printed: Aufgabe (60 Minuten).

## Take care
The third fault shows only after the first two are fixed. Test the faulty rule set before you print it.

## New terms
Anker (anchor), pflog (pflog), Verbindungsgrenze (connection limit),
Rückfallplan (rollback plan), CARP (Common Address Redundancy Protocol), pfsync
(pfsync).

## Sources of the first edition
Open each one again and check whether there is a newer version.

- OpenBSD PF User’s Guide, <https://www.openbsd.org/faq/pf/>, Abschnitte „Logging“, „Anchors“, „Tables“, „authpf“ und „Firewall Redundancy with CARP and pfsync“
- OpenBSD-Handbuchseiten pfctl(8), pflogd(8), changelist(5), <https://man.openbsd.org>

Zum Weiterlesen: Peter N. M. Hansteen, *The Book of PF*, 4. Auflage, No Starch Press 2026.
