# Chapter 4: Netzwerk und Kommandozeile

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du auf Linux, Windows, macOS und OpenBSD
  Adressen, Routen, offene Ports und die zugehörigen Programme anzeigen und beurteilen.
- **Prerequisites:** Kapitel 2. Du brauchst das Labor und deinen eigenen Rechner.

## Opening scene
Jonas sets up a printer and looks at the small office server. He expects two services
and finds seven, one of them the database of a trainee's project that ended three years
ago.

## Outline and content
- 4.1 Der Dienst, den niemand bestellt hat
- 4.2 Wie Rechner miteinander sprechen
  Only what the later chapters need.
  - Vier Schichten
  - Das OSI-Modell mit sieben Schichten
    A table with number, English name (German in brackets), task, data unit and examples.
    Encapsulation and PDU. A second table spells out the abbreviations. How the seven map to
    the four, that the model is no building plan, why TLS fits no layer exactly, and what "Layer 2", "Layer 3/4" and "Layer 7" mean on a product. The book
    keeps counting in four layers.
  - Adressen und Netze
  - Routen
  - Ports
  - TCP und UDP
  - DNS
- 4.3 Keine Angst vor der Kommandozeile
  - So liest du Befehle in diesem Buch
  - Vier Werkzeuge für jede Gelegenheit
- 4.4 Vier Fragen, vier Systeme
  Each question with the command for Linux, Windows, macOS and OpenBSD.
  - Frage 1: Welche Adressen habe ich?
  - Frage 2: Wohin gehen meine Pakete?
  - Frage 3: Wer lauscht auf meinem Rechner?
  - Frage 4: Mit wem spricht mein Rechner gerade?
  - Alles auf einen Blick
    All of it in one table.
- 4.5 Einen einzelnen Port von außen prüfen
  `nc` and `Test-NetConnection`.
- 4.6 Nötig oder unnötig?
  Five questions for each service.
- 4.7 Übung: Bestandsaufnahme

## Figures
- `schichten.svg`: Vier Schichten vom Kabel bis zur Anwendung
  mit Protokollen und Werkzeugen. Caption: „Vier Schichten, ihre Fragen und die
  Werkzeuge, mit denen man sie untersucht.“
- `osi-modell.svg`: seven OSI layers with their data units, the four layers beside them,
  examples for each. Caption:
  „Die vier Schichten fassen die sieben zusammen: oben drei zu einer, unten zwei zu einer.“
- `tcp-handshake.svg`: Der TCP-Handshake in drei Schritten sowie
  die Antworten bei geschlossenem und gefiltertem Port. Caption: „Drei mögliche
  Verläufe eines Verbindungsaufbaus. An ihnen erkennt nmap später den Zustand
  eines Ports.“

## Exercise
The result is a rated list of the listening services on the reader's computer and on `web`.

- Schritt 1: Vorhersage (5 Minuten)
- Schritt 2: Eigener Rechner (15 Minuten)
- Schritt 3: Labormaschine (10 Minuten)
- Schritt 4: Innen und außen (10 Minuten)
- Schritt 5: Entscheiden (10 Minuten)
- Schritt 6: Aufheben

## Take care
Explain why a service on 127.0.0.1 is something else than one on 0.0.0.0. Chapters 8 and 20
build on it.

## New terms
OSI-Modell (OSI model), Kapselung (encapsulation), PDU (protocol data unit), MAC-Adresse
(media access control address), Gateway (gateway), Port (port), Protokoll (protocol), TCP-Handshake (TCP handshake), UDP
(User Datagram Protocol), Lauschender Dienst (listening service), Route (route), DNS (Domain
Name System), IPv6 (Internet Protocol version 6), Loopback (loopback).

## Sources
- Microsoft: Get-NetTCPConnection, <https://learn.microsoft.com/en-us/powershell/module/nettcpip/get-nettcpconnection>
- OpenBSD-Handbuchseiten netstat(1) und fstat(1), <https://man.openbsd.org/netstat.1>, <https://man.openbsd.org/fstat.1>
- OpenBSD FAQ, Teil 6: Networking, <https://www.openbsd.org/faq/faq6.html>
- ITU-T: Empfehlung X.200, Information technology, Open Systems Interconnection, Basic Reference Model: The basic model, Juli 1994, wortgleich mit ISO/IEC 7498-1:1994, <https://www.itu.int/ITU-T/recommendations/rec.aspx?rec=2820>
- IETF: RFC 1122, Requirements for Internet Hosts, Communication Layers, Abschnitte 1.1.3 und 1.3.3, Oktober 1989, <https://datatracker.ietf.org/doc/html/rfc1122>
