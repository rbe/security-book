> **Status:** drawn from the finished chapter on 2026-12-23. It was not used for the
> first edition.

# Chapter 9: pf auf OpenBSD einrichten

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/09-pf-einrichten/content/09-pf-einrichten.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du eine Regelmatrix
  als `pf.conf` umsetzen, prüfen und laden, ohne dich auszusperren.
- **Prerequisites (as printed):** Kapitel 2, 7 und 8. Du brauchst die Regelmatrix
  und die Nachweistabelle aus Abschnitt 8.5.
- **Length in the first edition:** about 3,100 words

## Opening scene
Jonas changes a rule at home over SSH and the cursor stops. The new file lacks the line
that allows remote access, and the office is forty minutes away.

## What the chapter must cover
- How pf thinks: reading a rule, the last matching rule wins, `quick`, states come for
  free, a forwarded packet passes twice.
- Macros, lists and tables.
- The matrix becomes a rule set in six steps: make forwarding permanent, keep the old
  file as `pf.conf.gut`, write the rules, check with `pfctl -nf`, load with the
  120-second lifeline, look at what is active. Print the whole file.
- The proof from every zone, table row by table row.
- From the lab to a real line: `nat-to`, `rdr-to`, impossible addresses, uRPF,
  `dhcpd` and `unbound`, and the IPv6 rules.
- Common mistakes in one table.

## Outline
- 9.1 Fünf Sekunden Stille
- 9.2 Wie pf denkt
  - Eine Regel lesen
  - Die letzte passende Regel gewinnt
  - Zustände gibt es geschenkt
  - Ein Paket kommt zweimal vorbei
- 9.3 Bausteine für lesbare Regeln
- 9.4 Die Matrix wird zum Regelwerk
  - Schritt 1: Weiterleitung dauerhaft einschalten
  - Schritt 2: Die alte Datei aufheben
  - Schritt 3: Das Regelwerk schreiben
  - Schritt 4: Prüfen, ohne zu laden
  - Schritt 5: Laden mit Rettungsleine
  - Schritt 6: Ansehen, was gilt
- 9.5 Der Nachweis
- 9.6 Vom Labor zum echten Anschluss
  - Adressen übersetzen
  - Einen Dienst veröffentlichen
  - Unmögliche Adressen sperren
  - Adressen vergeben und Namen auflösen
  - Was bei IPv6 anders ist
- 9.7 Häufige Fehler
- 9.8 Übung: Von der Matrix zum bestandenen Test
- 9.9 Zusammenfassung

## Figures
- `regelauswertung.svg` (Abbildung 9.1): Ein Paket durchläuft die Regeln, einmal
  ohne und einmal mit quick. Caption: „Ohne `quick` entscheidet die letzte
  passende Regel, mit `quick` die erste.“
- `router.svg` (Abbildung 9.2): Router mit Internetanschluss, LAN und DMZ sowie
  den Diensten dhcpd und unbound. Caption: „OpenBSD als Router für ein kleines
  Büro.“

## Exercise
Implement and prove, add rule 6, practise locking yourself out, predict the
effect of rule order.

Parts as printed: Teil A: Umsetzen (45 Minuten); Teil B: Erweitern (20 Minuten); Teil C: Aussperren üben (15 Minuten); Teil D: Reihenfolge (15 Minuten).

## Take care
Run the rule set on the current OpenBSD release and test it from every zone. Mark what was only checked for syntax.

## New terms
Regelwerk (ruleset), Makro (macro), Tabelle (table), Zustandstabelle (state
table), Antispoofing (antispoofing), Adressfälschung (spoofing), uRPF (unicast
reverse path forwarding), Paketweiterleitung (IP forwarding).

## Sources of the first edition
Open each one again and check whether there is a newer version.

- OpenBSD PF User’s Guide, <https://www.openbsd.org/faq/pf/>, besonders „Packet Filtering“, „Tables“, „Network Address Translation“, „Traffic Redirection“ und „Building a Router“
- OpenBSD-Handbuchseite pf.conf(5), <https://man.openbsd.org/pf.conf.5>
- OpenBSD-Handbuchseite pfctl(8), <https://man.openbsd.org/pfctl.8>

Zum Weiterlesen: Peter N. M. Hansteen, *The Book of PF*, 4. Auflage, No Starch Press 2026.
