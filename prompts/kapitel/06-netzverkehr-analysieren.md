# Chapter 6: Netzverkehr analysieren

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du eine Verbindung mitschneiden und
  erklären, warum sie gelingt oder scheitert.
- **Prerequisites:** Kapitel 2, 4 und 5. Du arbeitest nur im Labor. Außerhalb gelten die
  Regeln aus Abschnitt 2.5.
- **Length:** about 2,600 words

## Opening scene
The project software has not loaded since Monday. The vendor blames the firewall, the
service provider the server, Jonas the cable. Ten seconds of capture settle it: the
server refuses at once, so an update had switched the service off.

## Outline and content
- 6.1 Drei Meinungen und ein Mitschnitt
- 6.2 Wo man messen muss
  A table and a figure of the measuring points; why the wrong point is the most common error
  in thinking.
- 6.3 tcpdump: mitschneiden auf der Kommandozeile
  The first call.
  - Filter, die du ständig brauchst
  - Nützliche Optionen
- 6.4 Drei Verbindungen lesen
  The three side by side.
  - Fall 1: Die Verbindung gelingt
  - Fall 2: Der Dienst fehlt
    Reset.
  - Fall 3: Jemand verwirft das Paket
    Silence.
  - Merkhilfe
- 6.5 Was ein Lauscher sieht
  HTTP against HTTPS.
- 6.6 Wireshark: dieselben Daten, besser sortiert
  - Zwei Arten von Filtern
    Capture filters against display filters.
  - Drei Funktionen für den Anfang
- 6.7 Eine Störung Schritt für Schritt eingrenzen
- 6.8 Übung: Der Vergleich

## Figures
- `messpunkte.svg`: Drei Messpunkte im Labornetz und was an
  ihnen sichtbar ist. Caption: „Derselbe Verbindungsversuch, drei Messpunkte.
  Erst der Vergleich zeigt, wo ein Paket verloren geht.“

## Exercise
Part B produces the three cases. Part C measures one of them at three points at once.

- Teil A: Klartext und verschlüsselt (30 Minuten)
- Teil B: Drei Verläufe (20 Minuten)
- Teil C: Der richtige Messpunkt (20 Minuten)

## Take care
Switch forwarding on `fw` on for this chapter and say how to switch it off again.

## New terms
Paket (packet), Mitschnitt (packet capture), Mitschnittfilter (capture filter),
Anzeigefilter (display filter), Promiscuous Mode (promiscuous mode), Metadaten (metadata).

## Sources
- tcpdump: Handbuch und Filtersprache, <https://www.tcpdump.org/manpages/>
- Wireshark User’s Guide, <https://www.wireshark.org/docs/wsug_html_chunked/>
