> **Status:** drawn from the finished chapter on 2026-12-23. It was not used for the
> first edition.

# Chapter 8: Firewalls verstehen und planen

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/08-firewalls-planen/content/08-firewalls-planen.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du für ein Netz mit
  drei Zonen eine Regelmatrix erstellen und jede Regel begründen.
- **Prerequisites (as printed):** Kapitel 1, 4 und 7. Lege deine Risikoliste aus
  Kapitel 1 bereit. Einen Rechner brauchst du diesmal kaum.
- **Length in the first edition:** about 2,600 words

## Opening scene
The service provider retires and Jonas gets the old firewall: 140 rules, named "temp",
"test2" and "Hr. Krause Drucker NEU". He dares not delete any. What is missing is not
technology but the plan.

## What the chapter must cover
- What a firewall does, stateful inspection, application-layer firewalls, and what a
  firewall cannot do.
- Four principles: default deny; separate what does not belong together; the way out
  is a way too; every rule has a reason and a name.
- Two common errors: NAT is protection, and IPv6 does not concern us.
- From need to rule matrix in five steps, for the lab: matrix, reasons, proof table
  with the nmap state expected for each cell (rules 1 to 5 in `03-kapitel.md`).
- Drop or reject; where to put the firewall, with the P-A-P structure of the BSI;
  the plan on one page.

## Outline
- 8.1 Hundertvierzig Regeln und keine Ahnung
- 8.2 Was eine Firewall tut
  - Was eine Firewall nicht kann
- 8.3 Vier Grundsätze
  - Grundsatz 1: Verboten ist, was nicht erlaubt ist
  - Grundsatz 2: Trennen, was nicht zusammengehört
  - Grundsatz 3: Auch der Weg nach draußen ist ein Weg
  - Grundsatz 4: Jede Regel hat einen Grund und einen Namen
- 8.4 Zwei verbreitete Irrtümer
- 8.5 Vom Bedarf zur Regelmatrix
  - Schritt 1: Zonen festlegen
  - Schritt 2: Bedarf sammeln
  - Schritt 3: Matrix ausfüllen
  - Schritt 4: Jede Regel begründen
  - Schritt 5: Nachweis planen
- 8.6 Verwerfen oder ablehnen?
- 8.7 Wohin mit der Firewall?
- 8.8 Der Plan auf einer Seite
- 8.9 Übung: Deine Regelmatrix
- 8.10 Zusammenfassung

## Figures
- `zustandstabelle.svg` (Abbildung 8.1): Zustandstabelle: Die Anfrage erzeugt
  einen Eintrag, die Antwort passt dazu, eine fremde Anfrage nicht. Caption:
  „Nur die erste Anfrage braucht eine Regel. Die Antwort passt zum gemerkten
  Zustand.“
- `zonen.svg` (Abbildung 8.2): Drei Zonen mit erlaubten und gesperrten
  Verbindungsrichtungen. Caption: „Pfeile zeigen, wer eine Verbindung beginnen
  darf. Von der DMZ geht kein Pfeil aus.“

## Exercise
Add rule 6, plan the own network with at most five zones, compare with the five
risks, play devil's advocate.

Parts as printed: Teil A: Labor (20 Minuten); Teil B: Dein Netz (60 Minuten); Teil C: Gegenprobe (15 Minuten); Teil D: Anwalt des Teufels (10 Minuten).

## Take care
Rules come from the need, not from ports. No pf syntax yet.

## New terms
Paketfilter (packet filter), Zustandsverfolgung (stateful inspection),
Application-Layer-Firewall (application-layer firewall), Default Deny (default
deny), Zone (zone), DMZ (demilitarized zone), Netzsegmentierung (network
segmentation), NAT (network address translation), Portweiterleitung (port
forwarding), Regelmatrix (rule matrix).

## Sources of the first edition
Open each one again and check whether there is a newer version.

- BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine NET.1.1 Netzarchitektur und -design (A4 Netztrennung in Zonen, A18 P-A-P-Struktur für die Internet-Anbindung) sowie NET.3.2 Firewall (A2 Festlegen der Firewall-Regeln, A16 Aufbau einer „P-A-P“-Struktur), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/09_NET_Netze_und_Kommunikation/NET_1_1_Netzarchitektur_und_design_Edition_2023.pdf?__blob=publicationFile> und <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/09_NET_Netze_und_Kommunikation/NET_3_2_Firewall_Edition_2023.pdf?__blob=publicationFile>
- OpenBSD PF User’s Guide, <https://www.openbsd.org/faq/pf/>
