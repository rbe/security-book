# Das eigene Netz mit nmap prüfen

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du ein Bestandsverzeichnis deines Netzes
  erstellen und jeden von nmap gemeldeten Portzustand deuten.
- **Prerequisites:** Kapitel @erlaubnis, @netzwerk-und-kommandozeile und @netzverkehr-analysieren. Gescannt wird nur, was dir gehört oder wofür du
  eine schriftliche Erlaubnis hast. Geübt wird im Labor, das du in Kapitel @labor aufbaust,
  am Anfang von Teil III.

## Opening scene
For the insurance Jonas writes down sixteen devices. A scan, this time only of the own
network and with the boss's consent, finds thirty-one: phones, a television, the climate
control, a forgotten repeater and the previous tenant's camera.

## Outline and content
- Wie viele Geräte hast du?
- Was ein Portscan tut
  The states open, closed, filtered and open|filtered.
- Erster Schritt: Wer ist da?
  `-sL`, `-sn`.
- Zweiter Schritt: Welche Türen gibt es?
  `-sS`, `-sT`, `-p`, `-sU`. Use `--reason` and `-oA` along the way.
  - Scanarten
  - Welche Ports?
  - Der schwierige Fall UDP
- Dritter Schritt: Was steckt dahinter?
  `-sV`, `-O`.
- Vierter Schritt: genauer nachfragen mit Skripten
  The Nmap Scripting Engine.
- Rücksicht nehmen
  Speed, old devices, time of day, announcing it.
- So sieht ein Scan von der anderen Seite aus
  In a capture on `web`.
- Vom Scan zum Bestandsverzeichnis
  A table, and comparing two scans with `ndiff`.
- Übung: Bestand und Gegenprobe

## Figures
- `portzustaende.svg`: Anfrage und Antwort bei den Zuständen
  offen, geschlossen und gefiltert. Caption: „nmap sieht nur die Antwort. Der
  Zustand ist eine Schlussfolgerung.“

## Exercise
Part B watches the scan from the other side.

- Teil A: Das Labor erfassen (30 Minuten)
- Teil B: Beide Seiten (20 Minuten)
- Teil C: Innen und außen vergleichen (15 Minuten)
- Teil D: Dein eigenes Netz (30 Minuten, freiwillig)

## New terms
Hosterkennung (host discovery), Portscan (port scan), SYN-Scan (SYN scan), Versionserkennung
(version detection), Betriebssystemerkennung (OS detection), Nmap Scripting Engine (NSE),
Gefilterter Port (filtered port), Bestandsverzeichnis (asset inventory).

## Sources
- Nmap Reference Guide, Port Scanning Basics, <https://nmap.org/book/man-port-scanning-basics.html>
- Nmap Reference Guide, Port Scanning Techniques, <https://nmap.org/book/man-port-scanning-techniques.html>
- Nmap Reference Guide, Options Summary, <https://nmap.org/book/man-briefoptions.html>
- Nmap Network Scanning, Legal Issues, <https://nmap.org/book/legal-issues.html>
