# Netzverkehr analysieren

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du eine Verbindung mitschneiden, erklären, warum
  sie gelingt oder scheitert, und einen Portscan im Mitschnitt erkennen.
- **Prerequisites:** Kapitel @erlaubnis, @nmap, @labor und @schluessel-und-zertifikate. Du
  arbeitest nur im Labor. Außerhalb gelten die Regeln aus Abschnitt
  @daten-die-du-nebenbei-siehst.

## Opening scene
The project software has not loaded since Monday. The vendor blames the firewall, the
service provider the server, Jonas the cable. Ten seconds of capture settle it: the
server refuses at once, so an update had switched the service off.

## Outline and content
- Drei Meinungen und ein Mitschnitt
- Wo man messen muss
  A table and a figure of the measuring points; why the wrong point is the most common error in
  thinking.
- tcpdump: mitschneiden auf der Kommandozeile
  The first call.
  - Filter, die du ständig brauchst
  - Nützliche Optionen
- Drei Verbindungen lesen
  The three side by side.
  - Fall 1: Die Verbindung gelingt
  - Fall 2: Der Dienst fehlt
    Reset.
  - Fall 3: Jemand verwirft das Paket
    Silence.
  - Merkhilfe
- Was ein Lauscher sieht
  HTTP against HTTPS.
- Wireshark: dieselben Daten, besser sortiert
  - Zwei Arten von Filtern
    Capture filters against display filters.
  - Drei Funktionen für den Anfang
- Eine Störung Schritt für Schritt eingrenzen
- So sieht ein Scan von der anderen Seite aus
  In a capture on `web`: one source, many ports, short time.
- Übung: Der Vergleich

## Figures
- `messpunkte.svg`: Drei Messpunkte im Labornetz und was an ihnen sichtbar ist. Caption:
  „Derselbe Verbindungsversuch, drei Messpunkte. Erst der Vergleich zeigt, wo ein Paket verloren
  geht.“

## Exercise
Part B produces the three cases. Part C measures one of them at three points at once. Part E
watches a scan from both sides.

- Teil A: Klartext und verschlüsselt (30 Minuten)
- Teil B: Drei Verläufe (20 Minuten)
- Teil C: Der richtige Messpunkt (20 Minuten)
- Teil D: Das Labor erfassen (30 Minuten)
- Teil E: Beide Seiten eines Scans (20 Minuten)

## Take care
Switch forwarding on `fw` on for this chapter and say how to switch it off again.
The rule set that OpenBSD ships answers for every address behind it, so `nmap -sn` reports all of
them. The hint for part D names the way out, `nmap -sn -PE`.

## Tests
- `lab.sh`: the three cases as they look in a capture, where the packet stops, what an eavesdropper
  sees with and without TLS, the inventory of the lab before there are rules, a scan seen from web.
  Not covered: Wireshark with its windows.

## New terms
Paket (packet), Mitschnitt (packet capture), Mitschnittfilter (capture filter), Anzeigefilter
(display filter), Promiscuous Mode (promiscuous mode), Metadaten (metadata).

## Sources
- tcpdump: Handbuch und Filtersprache, <https://www.tcpdump.org/manpages/>
- Wireshark User’s Guide, <https://www.wireshark.org/docs/wsug_html_chunked/>
