# pf betreiben

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du Regeln im laufenden Betrieb ändern, Fehler
  anhand der Protokolle finden und den alten Stand wiederherstellen.
- **Prerequisites:** Kapitel @netzverkehr-analysieren, @nmap und @pf-einrichten. Das Regelwerk
  aus Kapitel @pf-einrichten läuft auf `fw`.

## Opening scene
Friday, 16:00. A colleague cannot reach the map service, "since yesterday". Jonas
changed a rule yesterday, or was it the day before? And what stood there before?

## Outline and content
- „Seit gestern geht nichts mehr“
- Sehen: das Protokoll von pf
  `pflog0` and `/var/log/pflog` with `tcpdump`.
  - Das Protokoll filtern
  - Was soll man aufzeichnen?
- Sehen: Zustände und Zähler
  `pfctl -ss`, `-si`, `-vvsr`.
- Handeln: Tabellen und Grenzen
  Tables at run time.
  - Adressen ohne Neuladen sperren
  - Übermäßige Verbindungen automatisch sperren
    `max-src-conn-rate` and `overload`.
- Ordnen: Anker
  - authpf: Regeln für angemeldete Personen
- Ändern ohne Angst
  - Der Ablauf
  - Alte Stände aufheben
    Version control.
  - Der Rückfallplan
  - Aufräumen gehört dazu
- Fehlersuche mit System
  As a decision tree.
- Wenn die Firewall ausfällt
  CARP and pfsync as an overview.
- Die Firewall selbst pflegen
  Updates with `syspatch` and `sysupgrade`.
- pf ist nicht gleich pf
  OpenBSD, FreeBSD (base of OPNsense) and macOS compared.
  - pf auf macOS
    Only as a note.
- Übung: Drei Fehler

## Figures
- `fehlersuche.svg`: Entscheidungsbaum für die Fehlersuche an pf. Caption: „Von der Beschwerde
  zur Ursache mit höchstens vier Fragen.“
- `carp.svg`: Zwei Firewalls teilen sich eine Adresse, pfsync überträgt die Zustände. Caption:
  „Beide Firewalls teilen sich eine Adresse. Fällt die aktive aus, übernimmt die andere.“

## Exercise
A trainee "improved" the rule set: the reader finds three faults from pflog, not by reading the
file.

- Aufgabe (60 Minuten)

## Take care
Each pf example has a box with nftables: log, states, blocking, connection limit, chains instead of
anchors, way back. `keepalived` and `conntrackd` are only named, and the box says they are untested.

Fault 1 needs two steps: a table with `persist` keeps its entries when the file is loaded again.
The third fault shows only after the first two are fixed. Test the faulty rule set before
you print it. `authpf`, `syspatch` and `sysupgrade` were not run; say so.

## Tests
- `debian.sh`: the boxes for nftables: the commands for states, blocking an address, the list is
  empty after loading, the limit for connections, a chain of its own, a file with a mistake
  changes nothing. Not covered: the lines in the log (the kernel only writes them for its own
  network), Alpine, keepalived and conntrackd.
- `lab.sh`: reading and filtering the log, blocking without reloading, connection limit, anchors,
  the three faults of the exercise, keeping old versions, syntax of the CARP and macOS examples. Not
  covered: authpf, syspatch and sysupgrade. The pair of firewalls runs in "hochschulnetz".

## New terms
Anker (anchor), pflog, Verbindungsgrenze (connection limit), Rückfallplan (rollback plan), CARP
(Common Address Redundancy Protocol), pfsync.

## Sources
- OpenBSD PF User’s Guide, <https://www.openbsd.org/faq/pf/>, Abschnitte „Logging“, „Anchors“, „Tables“, „authpf“ und „Firewall Redundancy with CARP and pfsync“
- OpenBSD-Handbuchseiten pfctl(8), pflogd(8), changelist(5), <https://man.openbsd.org>
- FreeBSD 15.0 Release Notes, <https://www.freebsd.org/releases/15.0R/relnotes/>
- Apple: TN3165, Packet Filter is not API, <https://developer.apple.com/documentation/technotes/tn3165-packet-filter-is-not-api>
- Apple Developer Forums: PF rules issue on macOS 15, <https://developer.apple.com/forums/thread/776914>

Zum Weiterlesen: Peter N. M. Hansteen, *The Book of PF*, 4. Auflage, No Starch Press 2026.
