# Chapter 10: pf auf OpenBSD einrichten

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du eine Regelmatrix als `pf.conf` umsetzen,
  prüfen und laden, ohne dich auszusperren.
- **Prerequisites:** Kapitel 2, 8 und 9. Du brauchst die Regelmatrix und die Nachweistabelle
  aus Abschnitt 9.5.
- **Length:** about 3,800 words

## Opening scene
Jonas changes a rule at home over SSH and the cursor stops. The new file lacks the line
that allows remote access, and the office is forty minutes away.

## Outline and content
- 10.1 Fünf Sekunden Stille
- 10.2 Wie pf denkt
  - Eine Regel lesen
  - Die letzte passende Regel gewinnt
    And `quick`.
  - Zustände gibt es geschenkt
  - Ein Paket kommt zweimal vorbei
    A forwarded packet passes twice.
- 10.3 Bausteine für lesbare Regeln
  Macros, lists and tables.
- 10.4 Die Matrix wird zum Regelwerk
  - Schritt 1: Weiterleitung dauerhaft einschalten
  - Schritt 2: Die alte Datei aufheben
    As `pf.conf.gut`.
  - Schritt 3: Das Regelwerk schreiben
    Print the whole file.
  - Schritt 4: Prüfen, ohne zu laden
    `pfctl -nf`.
  - Schritt 5: Laden mit Rettungsleine
    The 120-second lifeline.
  - Schritt 6: Ansehen, was gilt
- 10.5 Der Nachweis
  From every zone, table row by table row.
- 10.6 Vom Labor zum echten Anschluss
  - Adressen übersetzen
    `nat-to`.
  - Einen Dienst veröffentlichen
    `rdr-to`.
  - Unmögliche Adressen sperren
    Also uRPF.
  - Adressen vergeben und Namen auflösen
    `dhcpd` and `unbound`.
  - Der Weg vom Büro ins Internet
    Rules 21 to 25 for DNS, time, web and mail, with `! <intern>`. For two weeks rule 20
    allows and logs the rest; it stands first, so it only matches what no other rule covers.
    Then a proof table, and `pfctl -F states`, because connections that exist when the rules
    are loaded go on. Servers reach only DNS and their update sources (rules 26 and 27),
    through the table `<updates>` that `cron` refills every hour. Say that port 443 stays open.
  - Was bei IPv6 anders ist
    With the rules.
- 10.7 Häufige Fehler
  One table.
- 10.8 Übung: Von der Matrix zum bestandenen Test

## Figures
- `regelauswertung.svg`: Ein Paket durchläuft die Regeln, einmal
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

## Take care
Run the rule set on the current OpenBSD release and test it from every zone. Mark what was
only checked for syntax: in the first edition NAT and the other examples for a real internet
line in 10.6, except the IPv6 rules and rules 20 to 27. Those rules ran between simulated
networks inside one machine; `ntpd` and `cron` were not part of that test.

## New terms
Regelwerk (ruleset), Makro (macro), Tabelle (table), Zustandstabelle (state table),
Antispoofing (antispoofing), Adressfälschung (spoofing), uRPF (unicast reverse path
forwarding), Paketweiterleitung (IP forwarding).

## Sources
- OpenBSD PF User’s Guide, <https://www.openbsd.org/faq/pf/>, besonders „Packet Filtering“, „Tables“, „Network Address Translation“, „Traffic Redirection“ und „Building a Router“
- OpenBSD-Handbuchseite pf.conf(5), <https://man.openbsd.org/pf.conf.5>
- OpenBSD-Handbuchseite pfctl(8), <https://man.openbsd.org/pfctl.8>

Zum Weiterlesen: Peter N. M. Hansteen, *The Book of PF*, 4. Auflage, No Starch Press 2026.
