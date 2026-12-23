> **Status:** drawn from the finished chapter on 2026-12-23. It was not used for the
> first edition.

# Chapter 6: Netzverkehr analysieren

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/06-netzverkehr-analysieren/content/06-netzverkehr-analysieren.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du eine Verbindung
  mitschneiden und erklären, warum sie gelingt oder scheitert.
- **Prerequisites (as printed):** Kapitel 2, 4 und 5. Du arbeitest nur im Labor.
  Außerhalb gelten die Regeln aus Abschnitt 2.5.
- **Length in the first edition:** about 2,600 words

## Opening scene
The project software has not loaded since Monday. The vendor blames the firewall, the
service provider the server, Jonas the cable. Ten seconds of capture settle it: the
server refuses at once, so an update had switched the service off.

## What the chapter must cover
- Where to measure: a table and a figure of the measuring points; why the wrong
  point is the most common error in thinking.
- `tcpdump`: first call, the filters you always need, useful options.
- Reading three connections side by side: it works, the service is missing (reset),
  somebody drops the packet (silence).
- What an eavesdropper sees: HTTP against HTTPS.
- Wireshark: capture filters against display filters, three functions to start with.
- Narrowing down a fault step by step.

## Outline
- 6.1 Drei Meinungen und ein Mitschnitt
- 6.2 Wo man messen muss
- 6.3 tcpdump: mitschneiden auf der Kommandozeile
  - Filter, die du ständig brauchst
  - Nützliche Optionen
- 6.4 Drei Verbindungen lesen
  - Fall 1: Die Verbindung gelingt
  - Fall 2: Der Dienst fehlt
  - Fall 3: Jemand verwirft das Paket
  - Merkhilfe
- 6.5 Was ein Lauscher sieht
- 6.6 Wireshark: dieselben Daten, besser sortiert
  - Zwei Arten von Filtern
  - Drei Funktionen für den Anfang
- 6.7 Eine Störung Schritt für Schritt eingrenzen
- 6.8 Übung: Der Vergleich
- 6.9 Zusammenfassung

## Figures
- `messpunkte.svg` (Abbildung 6.1): Drei Messpunkte im Labornetz und was an
  ihnen sichtbar ist. Caption: „Derselbe Verbindungsversuch, drei Messpunkte.
  Erst der Vergleich zeigt, wo ein Paket verloren geht.“

## Exercise
Capture plain and encrypted traffic, produce the three cases, measure one at
three points at once.

Parts as printed: Teil A: Klartext und verschlüsselt (30 Minuten); Teil B: Drei Verläufe (20 Minuten); Teil C: Der richtige Messpunkt (20 Minuten).

## Take care
Switch forwarding on `fw` on for this chapter and say how to switch it off again.

## New terms
Paket (packet), Mitschnitt (packet capture), Mitschnittfilter (capture filter),
Anzeigefilter (display filter), Promiscuous Mode (promiscuous mode), Metadaten
(metadata).

## Sources of the first edition
Open each one again and check whether there is a newer version.

- tcpdump: Handbuch und Filtersprache, <https://www.tcpdump.org/manpages/>
- Wireshark User’s Guide, <https://www.wireshark.org/docs/wsug_html_chunked/>
