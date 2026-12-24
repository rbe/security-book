# Firewalls verstehen und planen

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du für ein Netz mit drei Zonen eine
  Regelmatrix erstellen und jede Regel begründen.
- **Prerequisites:** Kapitel @sicherheit-als-prozess, @netzwerk-und-kommandozeile und @nmap. Lege deine Risikoliste aus Kapitel @sicherheit-als-prozess bereit. Einen
  Rechner brauchst du diesmal kaum.

## Opening scene
The service provider retires and Jonas gets the old firewall: 140 rules, named "temp",
"test2" and "Hr. Krause Drucker NEU". He dares not delete any. What is missing is not
technology but the plan.

## Outline and content
- Hundertvierzig Regeln und keine Ahnung
- Was eine Firewall tut
  Stateful inspection and application-layer firewalls.
  - Was eine Firewall nicht kann
- Vier Grundsätze
  - Grundsatz 1: Verboten ist, was nicht erlaubt ist
  - Grundsatz 2: Trennen, was nicht zusammengehört
  - Grundsatz 3: Auch der Weg nach draußen ist ein Weg
  - Grundsatz 4: Jede Regel hat einen Grund und einen Namen
- Zwei verbreitete Irrtümer
  NAT is protection, and IPv6 does not concern us.
- Vom Bedarf zur Regelmatrix
  For the lab, with rules 1 to 5 of the matrix in `../buch.md`.
  - Schritt 1: Zonen festlegen
  - Schritt 2: Bedarf sammeln
  - Schritt 3: Matrix ausfüllen
  - Schritt 4: Jede Regel begründen
  - Schritt 5: Nachweis planen
    A proof table with the nmap state expected for each cell.
- Verwerfen oder ablehnen?
- Wohin mit der Firewall?
  With the P-A-P structure of the BSI.
- Der Plan auf einer Seite
- Übung: Deine Regelmatrix

## Figures
- `zustandstabelle.svg`: Zustandstabelle: Die Anfrage erzeugt
  einen Eintrag, die Antwort passt dazu, eine fremde Anfrage nicht. Caption:
  „Nur die erste Anfrage braucht eine Regel. Die Antwort passt zum gemerkten
  Zustand.“
- `zonen.svg`: Drei Zonen mit erlaubten und gesperrten
  Verbindungsrichtungen. Caption: „Pfeile zeigen, wer eine Verbindung beginnen
  darf. Von der DMZ geht kein Pfeil aus.“

## Exercise
Part A adds rule 6. Part B plans the own network with at most five zones. Part C compares it
with the five risks from chapter @sicherheit-als-prozess. Part D plays devil's advocate.

- Teil A: Labor (20 Minuten)
- Teil B: Dein Netz (60 Minuten)
- Teil C: Gegenprobe (15 Minuten)
- Teil D: Anwalt des Teufels (10 Minuten)

## Take care
Rules come from the need, not from ports. No pf syntax yet.

## New terms
Paketfilter (packet filter), Zustandsverfolgung (stateful inspection),
Application-Layer-Firewall (application-layer firewall), Default Deny (default deny), Zone
(zone), DMZ (demilitarized zone), Netzsegmentierung (network segmentation), NAT (network
address translation), Portweiterleitung (port forwarding), Regelmatrix (rule matrix).

## Sources
- BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine NET.1.1 Netzarchitektur und -design (A4 Netztrennung in Zonen, A18 P-A-P-Struktur für die Internet-Anbindung) sowie NET.3.2 Firewall (A2 Festlegen der Firewall-Regeln, A16 Aufbau einer „P-A-P“-Struktur), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/09_NET_Netze_und_Kommunikation/NET_1_1_Netzarchitektur_und_design_Edition_2023.pdf?__blob=publicationFile> und <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/09_NET_Netze_und_Kommunikation/NET_3_2_Firewall_Edition_2023.pdf?__blob=publicationFile>
- OpenBSD PF User’s Guide, <https://www.openbsd.org/faq/pf/>
