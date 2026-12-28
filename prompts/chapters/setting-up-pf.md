# pf auf OpenBSD einrichten

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du eine Regelmatrix als `pf.conf` umsetzen,
  prüfen und laden, ohne dich auszusperren.
- **Prerequisites:** Kapitel @lab, @nmap und @planning-firewalls. Du brauchst die Regelmatrix und die Nachweistabelle
  aus Abschnitt @from-the-need-to-the-rule-matrix.

## Opening scene
Jonas changes a rule at home over SSH and the cursor stops. The new file lacks the line
that allows remote access, and the office is forty minutes away.

## Outline and content
- Fünf Sekunden Stille
- Warum OpenBSD
  One whole, read code, secure by default. Two limits: packages, and six-month releases of which
  only the two newest are maintained.
- Wie pf denkt
  - Eine Regel lesen
  - Die letzte passende Regel gewinnt
    And `quick`.
  - Zustände gibt es geschenkt
  - Ein Paket kommt zweimal vorbei
    A forwarded packet passes twice.
  - Und unter Linux?
    Chains and hooks, four differences to pf, Alpine and Debian side by side. After this, a box
    "Dasselbe mit nftables" follows each pf example.
- Bausteine für lesbare Regeln
  Macros, lists and tables.
- Die Matrix wird zum Regelwerk
  - Schritt 1: Weiterleitung dauerhaft einschalten
  - Schritt 2: Die alte Datei aufheben
    As `pf.conf.good`.
  - Schritt 3: Das Regelwerk schreiben
    Print the whole file.
  - Schritt 4: Prüfen, ohne zu laden
    `pfctl -nf`.
  - Schritt 5: Laden mit Rettungsleine
    The 120-second lifeline.
  - Schritt 6: Ansehen, was gilt
- Der Nachweis
  From every zone, table row by table row.
- Vom Labor zum echten Anschluss
  - Adressen übersetzen
    `nat-to`.
  - Einen Dienst veröffentlichen
    `rdr-to`.
  - Unmögliche Adressen sperren
    Also uRPF.
  - Adressen vergeben und Namen auflösen
    `dhcpd` and `unbound`. `unbound` listens only on the firewall itself until `interface` and
    `access-control` are set.
  - Der Namensserver prüft und filtert
    `unbound` on OpenBSD validates DNSSEC as delivered. Proof with a good name, a broken one and
    the broken one with `+cd`. `domain-insecure` for one domain. Blocking with `local-zone ...
    always_nxdomain`; a filtering provider as `forward-zone` can lead to `SERVFAIL`. Port 853 is
    closed, DoH on 443 gets through.
  - Der Weg vom Büro ins Internet
    Rules 21 to 25 for DNS, time, web and mail, with `! <internal>`. For two weeks rule 20
    allows and logs the rest; it stands first, so it only matches what no other rule covers.
    Then a proof table, and `pfctl -F states`, because connections that exist when the rules
    are loaded go on. Servers reach only DNS and their update sources (rules 26 and 27),
    through the table `<updates>` that `cron` refills every hour. Say that port 443 stays open.
  - Was bei IPv6 anders ist
    With the rules.
- Häufige Fehler
  One table.
- Übung: Von der Matrix zum bestandenen Test

## Figures
- `rule-evaluation.svg`: Ein Paket durchläuft die Regeln, einmal
  ohne und einmal mit quick. Caption: „Ohne `quick` entscheidet die letzte
  passende Regel, mit `quick` die erste.“
- `router.svg`: Router mit Internetanschluss, LAN und DMZ sowie
  den Diensten dhcpd und unbound. Caption: „OpenBSD als Router für ein kleines
  Büro.“

## Exercise
Part A implements the rule set and proves it. Part B adds rule 6. Part D predicts the effect
of rule order.

- Teil A: Umsetzen (45 Minuten)
- Teil B: Erweitern (20 Minuten)
- Teil C: Aussperren üben (15 Minuten)
- Teil D: Reihenfolge (15 Minuten)
- Teil E: Dieselbe Matrix mit Linux (60 Minuten, freiwillig)

## Take care
The boxes with nftables carry the same rule numbers as pf. The rule set must give the same proof table
as pf, on Debian and with the tools of Alpine. Rule 20 stands last in nftables, first in pf.

Run the rule set on the current OpenBSD release and test it from every zone. Mark what was
only checked for syntax: in the first edition NAT and the other examples for a real internet
line in section @from-the-lab-to-the-real-line, except the IPv6 rules and rules 20 to 27. Those rules ran between simulated
networks inside one machine; `ntpd` and `cron` were not part of that test. Validation and blocking in `unbound` ran on OpenBSD
8.0 with an own signed zone.

## Tests
- `debian.sh`: the boxes for nftables with fw as a Debian machine: every field of the proof
  table, false senders, the lifeline, translation and publishing, the way out with the proof
  table, IPv6. Not covered: Alpine, rule 20 over two weeks, a real internet line. IPv6 is only
  checked where the kernel of the container has it.
- `lab.sh`: the rule set and every field of the proof table, the lifeline, parts B to D of the
  exercise, the rules for the way into the internet, IPv6, validation and blocking in unbound. Not
  covered: a real internet line, ntpd, cron, dnssec.works, a filtering DNS provider.

## New terms
Regelwerk (ruleset), Makro (macro), Tabelle (table), Zustandstabelle (state table),
Antispoofing (antispoofing), Adressfälschung (spoofing), uRPF (unicast reverse path
forwarding), Paketweiterleitung (IP forwarding),
Kette (chain),
Haken (hook).

## Sources
- OpenBSD PF User’s Guide, <https://www.openbsd.org/faq/pf/>, besonders „Packet Filtering“, „Tables“, „Network Address Translation“, „Traffic Redirection“ und „Building a Router“
- OpenBSD-Handbuchseite pf.conf(5), <https://man.openbsd.org/pf.conf.5>
- OpenBSD-Handbuchseite pfctl(8), <https://man.openbsd.org/pfctl.8>
- OpenBSD-Handbuchseite unbound.conf(5), <https://man.openbsd.org/unbound.conf.5>
- OpenBSD FAQ: Introduction, <https://www.openbsd.org/faq/faq1.html>
- OpenBSD: Security, <https://www.openbsd.org/security.html>
- OpenBSD FAQ: System Management, <https://www.openbsd.org/faq/faq10.html>, und Package Management, <https://www.openbsd.org/faq/faq15.html>
- nftables: Dokumentation der Anweisungen, Abschnitt „Verdict statement“, <https://git.netfilter.org/nftables/tree/doc/statements.txt>
- Alpine Linux: Nftables, <https://wiki.alpinelinux.org/wiki/Nftables>

Zum Weiterlesen: Peter N. M. Hansteen, *The Book of PF*, 4. Auflage, No Starch Press 2026.
