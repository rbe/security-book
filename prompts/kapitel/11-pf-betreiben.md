# Chapter 11: pf betreiben

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du Regeln im laufenden Betrieb ändern,
  Fehler anhand der Protokolle finden und den alten Stand wiederherstellen.
- **Prerequisites:** Kapitel 7, 8 und 10. Das Regelwerk aus Kapitel 10 läuft auf `fw`.
- **Length:** about 2,800 words

## Opening scene
Friday, 16:00. A colleague cannot reach the map service, "since yesterday". Jonas
changed a rule yesterday, or was it the day before? And what stood there before?

## Outline and content
- 11.1 „Seit gestern geht nichts mehr“
- 11.2 Sehen: das Protokoll von pf
  `pflog0` and `/var/log/pflog` with `tcpdump`.
  - Das Protokoll filtern
  - Was soll man aufzeichnen?
- 11.3 Sehen: Zustände und Zähler
  `pfctl -ss`, `-si`, `-vvsr`.
- 11.4 Handeln: Tabellen und Grenzen
  Tables at run time.
  - Adressen ohne Neuladen sperren
  - Übermäßige Verbindungen automatisch sperren
    `max-src-conn-rate` and `overload`.
- 11.5 Ordnen: Anker
  - authpf: Regeln für angemeldete Personen
- 11.6 Ändern ohne Angst
  - Der Ablauf
  - Alte Stände aufheben
    Version control.
  - Der Rückfallplan
  - Aufräumen gehört dazu
- 11.7 Fehlersuche mit System
  As a decision tree.
- 11.8 Wenn die Firewall ausfällt
  CARP and pfsync as an overview.
- 11.9 Die Firewall selbst pflegen
  Updates with `syspatch` and `sysupgrade`.
- 11.10 Übung: Drei Fehler

## Figures
- `fehlersuche.svg`: Entscheidungsbaum für die Fehlersuche an
  pf. Caption: „Von der Beschwerde zur Ursache mit höchstens vier Fragen.“
- `carp.svg`: Zwei Firewalls teilen sich eine Adresse, pfsync
  überträgt die Zustände. Caption: „Beide Firewalls teilen sich eine Adresse.
  Fällt die aktive aus, übernimmt die andere.“

## Exercise
A trainee "improved" the rule set: the reader finds three faults from pflog, not by reading
the file.

- Aufgabe (60 Minuten)

## Take care
The third fault shows only after the first two are fixed. Test the faulty rule set before
you print it. `authpf`, `syspatch` and `sysupgrade` were not run; say so.

## New terms
Anker (anchor), pflog, Verbindungsgrenze (connection limit), Rückfallplan (rollback plan),
CARP (Common Address Redundancy Protocol), pfsync.

## Sources
- OpenBSD PF User’s Guide, <https://www.openbsd.org/faq/pf/>, Abschnitte „Logging“, „Anchors“, „Tables“, „authpf“ und „Firewall Redundancy with CARP and pfsync“
- OpenBSD-Handbuchseiten pfctl(8), pflogd(8), changelist(5), <https://man.openbsd.org>

Zum Weiterlesen: Peter N. M. Hansteen, *The Book of PF*, 4. Auflage, No Starch Press 2026.
