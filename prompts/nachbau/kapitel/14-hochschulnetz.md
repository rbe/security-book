# Chapter 14: Große Netze absichern am Beispiel einer Hochschule

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/14-hochschulnetz/content/14-hochschulnetz.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du ein Netz mit
  vielen Nutzergruppen, Anwendungen und Datenarten in Zonen aufteilen, die
  Regeln auf mehrere Zuständige verteilen und die Trennung nachweisen.
- **Prerequisites (as printed):** Kapitel 1 und 8 bis 13.
- **Length in the first edition:** about 4,100 words

## Opening scene
Six days in February 2024: how the attackers at the Berliner Hochschule für Technik
went from one stolen account to 252 virtual servers. Retell it as a timeline from
the public report and look for the places where separation would have stopped them.

## What the chapter must cover
- Why large networks are different (table: property and consequence).
- First the data, then the network: Schutzbedarf (normal, hoch, sehr hoch) per
  application and who uses it from where.
- Eleven zones as VLANs 110 (Verwaltung), 120 (Studierende), 130 (Labor Physik), 140
  (Labor Informatik), 150 (Server), 160 (Datenbanken), 170 (Haustechnik), 180 (Gäste),
  190 (Technikverwaltung), 200 (Fernzugang Beschäftigte), 210 (Fernzugang Studierende).
  The VPN needs one zone per role, or the firewall cannot tell students from staff.
  Explain in a few sentences how the VPN puts a person into the right zone.
- Two-stage rule set: central limits on the way in, institutes decide on the way out
  to their own network, in their own anchor. A `quick` rule protects the core (rules
  10 to 13). An anchor can narrow the frame but never widen it.
  Rule 12 names only the staff VPN, and both VPN zones are in `antispoof`.
- The proof: scan from the student network with and without zones, in one table. Repeat
  it from the student VPN with an anchor that lets any source in.
- Web proxy, three tiers, access by role, Zero Trust as a direction, limits of pf.
- Science DMZ for large research data; two firewalls with CARP and pfsync (the
  address order in `hostname.pfsync0` and the two extra pass rules matter).
- People and exceptions: end date in the rule, a small shell script that finds expired
  ones, old devices, who decides what. Rolling it out in five steps.

## Outline
- 14.1 Sechs Tage im Februar
- 14.2 Warum große Netze anders sind
- 14.3 Erst die Daten, dann das Netz
- 14.4 Die Zonen
  - VLANs auf OpenBSD
- 14.5 Das Regelwerk: zentral begrenzen, vor Ort entscheiden
  - Der Nachweis: Wie weit kommt ein gestohlenes Konto?
- 14.6 Anwendungen und Daten schützen
  - Der Webproxy als Empfang
  - Drei Ebenen
  - Zugriff nach Rolle statt nach Standort
  - Wo pf an Grenzen stößt
- 14.7 Forschungsdaten: der Sonderweg
- 14.8 Zwei Firewalls
- 14.9 Der schwierige Teil: Menschen und Ausnahmen
  - Ausnahmen mit Ablaufdatum
  - Alte Geräte
  - Wer entscheidet?
- 14.10 Einführen, ohne den Betrieb zu stoppen
- 14.11 Übung: Der gestohlene Zugang
- 14.12 Zusammenfassung

## Figures
- `angriffsweg.svg` (Abbildung 14.1): Weg der Angreifer vom VPN über Labore zu
  den Servern und die Stellen, an denen Trennung ihn unterbricht. Caption: „Der
  Weg der Angreifer. An jeder markierten Stelle hätte eine Grenze ihn
  unterbrochen oder sichtbar gemacht.“
- `campus-zonen.svg` (Abbildung 14.2): Zonen eines Hochschulnetzes und erlaubte
  Wege zwischen ihnen. Caption: „Zonen einer Hochschule. Kein Nutzernetz
  erreicht Datenbanken oder die Verwaltung der Technik direkt.“
- `anker.svg` (Abbildung 14.3): Hauptregelwerk mit zentralen Grenzen und je
  einem Anker pro Institut. Caption: „Zwei Stufen. Die Anker der Institute
  können zentrale Grenzen nicht aufheben.“

## Exercise
Plan zones, build them on `vmbr40`, be the stolen account, try to break out of
an anchor, switch one firewall off.

Parts as printed: Teil A: Planen (60 Minuten); Teil B: Aufbauen (3 Stunden); Teil C: Angreifen (45 Minuten); Teil D: Das Institut (30 Minuten); Teil E: Ausfall (60 Minuten, für Fortgeschrittene).

## Take care
Build the zones, the anchors and the firewall pair and measure them. Check that
`antispoof` drops a staff address that arrives from the student VPN, and run the scan
once without pf as counter-check. Say that assigning VPN addresses by group was not
tested, unless you tested it. Use only facts from the public report for the case.

## New terms
VLAN (virtual LAN), Sprungrechner (jump host), Vorgeschalteter Webproxy (reverse
proxy), Science DMZ (Science DMZ), Zero Trust (zero trust), Ausnahme mit
Ablaufdatum (time-limited exception), Delegierte Regelpflege (delegated
administration).

## Sources of the first edition
Open each one again and check whether there is a newer version.

- Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, 29. April 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf>. Die Uhrzeiten im Bericht sind in UTC angegeben.
- NIST SP 800-207: Zero Trust Architecture, August 2020, <https://csrc.nist.gov/pubs/sp/800/207/final>
- Dart u. a.: The Science DMZ. A Network Design Pattern for Data-Intensive Science, <https://escholarship.org/uc/item/9h875207>
- OpenBSD PF User’s Guide, Abschnitte „Anchors“ und „Firewall Redundancy with CARP and pfsync“, <https://www.openbsd.org/faq/pf/>
- BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine NET.1.1 und NET.3.2, <https://www.bsi.bund.de>
