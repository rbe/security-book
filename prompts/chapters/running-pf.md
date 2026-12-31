# Running pf

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can change rules during operation, find faults with
  the help of the logs and restore the previous state.
- **Prerequisites:** Chapters @traffic-analysis, @nmap and @setting-up-pf. The ruleset from
  chapter @setting-up-pf is running on `fw`.

## Opening scene
Friday, 16:00. A colleague cannot reach the map service, "since yesterday". Jonas
changed a rule yesterday, or was it the day before? And what stood there before?

## Outline and content
- "Nothing has worked since yesterday"
- Seeing: the log of pf
  `pflog0` and `/var/log/pflog` with `tcpdump`.
  - Filtering the log
  - What should be recorded?
- Seeing: states and counters
  `pfctl -ss`, `-si`, `-vvsr`.
- Acting: tables and limits
  Tables at run time.
  - Blocking addresses without reloading
  - Blocking excessive connections automatically
    `max-src-conn-rate` and `overload`, on a service in the DMZ that is published (SFTP for customers, port 2222 to `web`).
    Say that port 22 of the firewall stays closed to the internet.
- Tidying: anchors
  - authpf: rules for people who have signed in
- Changing without fear
  - The procedure
  - Keeping old versions
    Version control.
  - The rollback plan
  - Cleaning up is part of it
- Finding faults with a system
  As a decision tree.
- When the firewall fails
  CARP and pfsync as an overview.
- Looking after the firewall itself
  Updates with `syspatch` and `sysupgrade`.
- pf is not always the same pf
  OpenBSD, FreeBSD (base of OPNsense) and macOS compared.
  - pf on macOS
    Only as a note.
- Exercise: Three mistakes

## Figures
- `finding-faults.svg`: Decision tree for finding faults in pf Caption: "From the complaint to the
  cause with four questions at most."
- `carp.svg`: Two firewalls share an address, pfsync transfers the states Caption: "Both firewalls
  share one address. If the active one fails, the other takes over."

## Exercise
A trainee "improved" the rule set: the reader finds three faults from pflog, not by reading the
file.

- Task (60 minutes)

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
  covered: authpf, syspatch and sysupgrade. The pair of firewalls runs in "university-network".

## New terms
anchor, pflog, connection limit, rollback plan, CARP, pfsync.

## Sources
- OpenBSD PF User’s Guide, <https://www.openbsd.org/faq/pf/>, sections "Logging", "Anchors", "Tables", "authpf" and "Firewall Redundancy with CARP and pfsync"
- OpenBSD manual pages pfctl(8), pflogd(8), changelist(5), <https://man.openbsd.org>
- FreeBSD 15.0 Release Notes, <https://www.freebsd.org/releases/15.0R/relnotes/>
- Apple: TN3165, Packet Filter is not API, <https://developer.apple.com/documentation/technotes/tn3165-packet-filter-is-not-api>
- Apple Developer Forums: PF rules issue on macOS 15, <https://developer.apple.com/forums/thread/776914>

Further reading: Peter N. M. Hansteen, *The Book of PF*, 4th edition, No Starch Press 2026.
