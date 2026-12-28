# Was ist in meinem Netz? Bestandsaufnahme mit nmap

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du dein eigenes Netz absuchen, daraus ein
  Bestandsverzeichnis erstellen und jeden von nmap gemeldeten Portzustand deuten.
- **Prerequisites:** Kapitel @erlaubnis und @netzwerk-und-kommandozeile. Gescannt wird nur, was
  dir gehört oder wofür du eine schriftliche Erlaubnis hast. Halte deshalb die Geräteliste und
  die Testerlaubnis aus Kapitel @erlaubnis bereit.

## Opening scene
For the insurance Jonas writes down sixteen devices. A scan, this time only of the own
network and with the boss's consent, finds thirty-one: phones, a television, the climate
control, a forgotten repeater and the previous tenant's camera.

## Outline and content
- Wie viele Geräte hast du?
  Also how to install nmap on each system.
- Was ein Portscan tut
  The states open, closed, filtered and open|filtered.
- Erster Schritt: Wer ist da?
  `-sL`, `-sn`. The maker behind the MAC address, and why phones show none. The office
  server is a Dell, not the NAS.
- Zweiter Schritt: Welche Türen gibt es?
  `-sS`, `-sT`, `-p`, `-sU`. Use `--reason` and `-oA` along the way.
  - Scanarten
  - Welche Ports?
  - Der schwierige Fall UDP
- Dritter Schritt: Was steckt dahinter?
  `-sV`, `-O`.
- Vierter Schritt: genauer nachfragen mit Skripten
  The Nmap Scripting Engine, with `smb-protocols` as the example.
- Rücksicht nehmen
  Speed, old devices, time of day, announcing it.
- Vom Scan zum Bestandsverzeichnis
  A table, and comparing two scans with `ndiff`.
- Übung: Dein Netz auf einem Blatt

## Figures
- `portzustaende.svg`: Anfrage und Antwort bei den Zuständen offen, geschlossen und gefiltert.
  Caption: „nmap sieht nur die Antwort. Der Zustand ist eine Schlussfolgerung.“

## Exercise
The reader's own network, at home or in the office, with the permission from chapter @erlaubnis.

- Teil A: Schätzen und zählen (20 Minuten)
- Teil B: Namen finden (30 Minuten)
- Teil C: Türen zählen (30 Minuten)
- Teil D: Innen und außen vergleichen (15 Minuten)

## Take care
The view from the other side (a capture of a scan) is in chapter @netzverkehr-analysieren.

## Tests
- `debian.sh`: every scan of the chapter in a copy of the office network, and the comparison with
  ndiff. Not covered: makers behind hardware addresses, printers and other sensitive devices.

## New terms
Hosterkennung (host discovery), Portscan (port scan), SYN-Scan (SYN scan), Versionserkennung
(version detection), Betriebssystemerkennung (OS detection), Nmap Scripting Engine (NSE),
Gefilterter Port (filtered port), Bestandsverzeichnis (asset inventory).

## Sources
- Nmap Reference Guide, Port Scanning Basics, <https://nmap.org/book/man-port-scanning-basics.html>
- Nmap Reference Guide, Port Scanning Techniques, <https://nmap.org/book/man-port-scanning-techniques.html>
- Nmap Reference Guide, Options Summary, <https://nmap.org/book/man-briefoptions.html>
- Nmap Network Scanning, Legal Issues, <https://nmap.org/book/legal-issues.html>
