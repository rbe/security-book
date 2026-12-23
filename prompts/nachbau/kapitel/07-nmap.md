> **Status:** drawn from the finished chapter on 2026-12-23. It was not used for the
> first edition.

# Chapter 7: Das eigene Netz mit nmap prüfen

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/07-nmap/content/07-nmap.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du ein
  Bestandsverzeichnis deines Netzes erstellen und jeden von nmap gemeldeten
  Portzustand deuten.
- **Prerequisites (as printed):** Kapitel 2, 4 und 6. Gescannt wird nur, was dir
  gehört oder wofür du eine schriftliche Erlaubnis hast.
- **Length in the first edition:** about 2,400 words

## Opening scene
For the insurance Jonas writes down sixteen devices. A scan, this time only of the own
network and with the boss's consent, finds thirty-one: phones, a television, the climate
control, a forgotten repeater and the previous tenant's camera.

## What the chapter must cover
- What a port scan does and the states open, closed, filtered (and open|filtered).
- Four steps: who is there (`-sL`, `-sn`), which doors (`-sS`, `-sT`, `-p`, `-sU`),
  what is behind them (`-sV`, `-O`), asking more closely with the scripting engine.
  `--reason` and `-oA` along the way.
- Consideration: speed, old devices, time of day, announcing it.
- What the scan looks like from the other side, in a capture on `web`.
- From the scan to the inventory (a table) and comparing two scans with `ndiff`.

## Outline
- 7.1 Wie viele Geräte hast du?
- 7.2 Was ein Portscan tut
- 7.3 Erster Schritt: Wer ist da?
- 7.4 Zweiter Schritt: Welche Türen gibt es?
  - Scanarten
  - Welche Ports?
  - Der schwierige Fall UDP
- 7.5 Dritter Schritt: Was steckt dahinter?
- 7.6 Vierter Schritt: genauer nachfragen mit Skripten
- 7.7 Rücksicht nehmen
- 7.8 So sieht ein Scan von der anderen Seite aus
- 7.9 Vom Scan zum Bestandsverzeichnis
- 7.10 Übung: Bestand und Gegenprobe
- 7.11 Zusammenfassung

## Figures
- `portzustaende.svg` (Abbildung 7.1): Anfrage und Antwort bei den Zuständen
  offen, geschlossen und gefiltert. Caption: „nmap sieht nur die Antwort. Der
  Zustand ist eine Schlussfolgerung.“

## Exercise
Record the lab, watch the scan from the other side, compare inside and outside,
optionally the own home network.

Parts as printed: Teil A: Das Labor erfassen (30 Minuten); Teil B: Beide Seiten (20 Minuten); Teil C: Innen und außen vergleichen (15 Minuten); Teil D: Dein eigenes Netz (30 Minuten, freiwillig).

## New terms
Hosterkennung (host discovery), Portscan (port scan), SYN-Scan (SYN scan),
Versionserkennung (version detection), Betriebssystemerkennung (OS detection),
Nmap Scripting Engine (NSE), Gefilterter Port (filtered port),
Bestandsverzeichnis (asset inventory).

## Sources of the first edition
Open each one again and check whether there is a newer version.

- Nmap Reference Guide, Port Scanning Basics, <https://nmap.org/book/man-port-scanning-basics.html>
- Nmap Reference Guide, Port Scanning Techniques, <https://nmap.org/book/man-port-scanning-techniques.html>
- Nmap Reference Guide, Options Summary, <https://nmap.org/book/man-briefoptions.html>
- Nmap Network Scanning, Legal Issues, <https://nmap.org/book/legal-issues.html>
