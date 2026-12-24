# Chapter 8: Das eigene Netz mit nmap prüfen

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du ein Bestandsverzeichnis deines Netzes
  erstellen und jeden von nmap gemeldeten Portzustand deuten.
- **Prerequisites:** Kapitel 2, 4 und 7. Gescannt wird nur, was dir gehört oder wofür du
  eine schriftliche Erlaubnis hast.
- **Length:** about 2,400 words

## Opening scene
For the insurance Jonas writes down sixteen devices. A scan, this time only of the own
network and with the boss's consent, finds thirty-one: phones, a television, the climate
control, a forgotten repeater and the previous tenant's camera.

## Outline and content
- 8.1 Wie viele Geräte hast du?
- 8.2 Was ein Portscan tut
  The states open, closed, filtered and open|filtered.
- 8.3 Erster Schritt: Wer ist da?
  `-sL`, `-sn`.
- 8.4 Zweiter Schritt: Welche Türen gibt es?
  `-sS`, `-sT`, `-p`, `-sU`. Use `--reason` and `-oA` along the way.
  - Scanarten
  - Welche Ports?
  - Der schwierige Fall UDP
- 8.5 Dritter Schritt: Was steckt dahinter?
  `-sV`, `-O`.
- 8.6 Vierter Schritt: genauer nachfragen mit Skripten
  The Nmap Scripting Engine.
- 8.7 Rücksicht nehmen
  Speed, old devices, time of day, announcing it.
- 8.8 So sieht ein Scan von der anderen Seite aus
  In a capture on `web`.
- 8.9 Vom Scan zum Bestandsverzeichnis
  A table, and comparing two scans with `ndiff`.
- 8.10 Übung: Bestand und Gegenprobe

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
