# Firewalls verstehen und planen

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du ein Netz in Zonen aufteilen, dafür eine
  Regelmatrix erstellen und jede Regel begründen.
- **Prerequisites:** Kapitel @risiken, @netzwerk-und-kommandozeile, @nmap und @netzverkehr-analysieren. Lege deine Risikoliste aus Kapitel @risiken bereit. Einen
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
- Welche Zonen braucht ein Büro?
  - Sechs Fragen an jedes Gerät
    Who reaches it, how bad, who manages it, updates, what it opens, what must survive.
  - Acht Zonen für ein kleines Büro
    Decided by the author: Administration, Geräte, Server, Datensicherung, DMZ, Arbeitsplätze, Gäste,
    Protokolle. The table that compares one network, guests only, five, seven and eight zones for an
    invented office with 27 devices: count the devices that can be reached from a camera, the web server
    and a workplace, over several stations. Starting with fewer is fine; say in which order. The zone of
    the IT is called "Administration", not "Verwaltung".
  - Eine neunte Zone für Personal und Finanzen
    Only for offices that do this work in-house, and what it does not solve.
  - Wann eine Zone mehr schadet als nützt
    Three mistakes in thinking, after ASD. What the BSI asks for.
- Wer darf die Verbindung beginnen?
  The more trusted zone starts the connection. Not a rule of the BSI, except for the DMZ.
  - Wenn die schwächere Zone etwas braucht
    Turn it round, put something in between, or allow it narrowly, in this order.
  - Mehr als eine DMZ
  - Heizung, Aufzug, Maschine: OT
    One page: how OT differs, own zone, nothing at the internet, reading is not controlling.
- Zwei verbreitete Irrtümer
  NAT is protection, and IPv6 does not concern us.
- Vom Bedarf zur Regelmatrix
  For the lab, with rules 1 to 5 of the matrix in `../buch.md`.
  - Schritt 1: Zonen festlegen
    Seven stations from the list to the written plan. The lab keeps its three zones.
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
- `zonen-buero.svg`: eight zones, and below them the same with the ninth for HR and finance, with
  arrows for who may start a connection. Caption: „Acht Zonen für das kleine Büro, darunter die
  Variante mit Personal und Finanzen. Zur Datensicherung führt von den Arbeitsplätzen kein Weg.“

## Exercise
Part A adds rule 6. Part B plans the own network, starting from the eight zones. Part C plays a
break-in on paper and finds the entries where the weaker zone starts. Part D compares the plan with the
five risks from chapter @risiken. Part E plays devil's advocate.

- Teil A: Labor (20 Minuten)
- Teil B: Dein Netz (60 Minuten)
- Teil C: Einbruch auf Papier (20 Minuten)
- Teil D: Gegenprobe (15 Minuten)
- Teil E: Anwalt des Teufels (10 Minuten)

## Take care
Rules come from the need, not from ports. No pf syntax yet.

## Tests
- `lab.sh`: the planned proof table against the finished rule set of chapter "pf-einrichten", and
  that drop and return look to nmap as the chapter says.

## New terms
Paketfilter (packet filter), Zustandsverfolgung (stateful inspection),
Application-Layer-Firewall (application-layer firewall), Default Deny (default deny), Zone
(zone), DMZ (demilitarized zone), Netzsegmentierung (network segmentation), NAT (network
address translation), Regelmatrix (rule matrix).

## Sources
- BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine NET.1.1 Netzarchitektur und -design (A4 Netztrennung in Zonen, A18 P-A-P-Struktur für die Internet-Anbindung) sowie NET.3.2 Firewall (A2 Festlegen der Firewall-Regeln, A16 Aufbau einer „P-A-P“-Struktur), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/09_NET_Netze_und_Kommunikation/NET_1_1_Netzarchitektur_und_design_Edition_2023.pdf?__blob=publicationFile> und <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/09_NET_Netze_und_Kommunikation/NET_3_2_Firewall_Edition_2023.pdf?__blob=publicationFile>
- OpenBSD PF User’s Guide, <https://www.openbsd.org/faq/pf/>
- BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein NET.1.1, Anforderungen A5, A6, A10, A11, A21, A23 und A36, Fundstelle wie in Quelle 1
- BSI: Grundschutz++, Katalog, Praktik ARCH.2 Netzdesign, <https://www.bsi.bund.de/dok/grundschutz-plus-plus>
- ASD (Australian Signals Directorate): Network segmentation and segregation, Anti-patterns, <https://www.cyber.gov.au/business-government/protecting-devices-systems/hardening-systems-applications/network-hardening/network-segmentation-and-segregation-anti-patterns>
- BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein IND.1 Prozessleit- und Automatisierungstechnik, Anforderungen A5 und A9, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
- Solarserver: Vernetzte Steuerungssysteme, BSI fordert gesicherte Zugänge, 14. Oktober 2026, <https://www.solarserver.de/2026/10/14/vernetzte-steuerungssysteme-bsi-nennt-schutzmassnahmen/>
