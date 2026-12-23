> **Status:** drawn from the finished chapter on 2026-12-23. It was not used for the
> first edition.

# Chapter 4: Netzwerk und Kommandozeile

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/04-netzwerk-und-kommandozeile/content/04-netzwerk-und-kommandozeile.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du auf Linux,
  Windows, macOS und OpenBSD Adressen, Routen, offene Ports und die zugehörigen
  Programme anzeigen und beurteilen.
- **Prerequisites (as printed):** Kapitel 2. Du brauchst das Labor und deinen
  eigenen Rechner.
- **Length in the first edition:** about 3,100 words

## Opening scene
Jonas sets up a printer and looks at the small office server. He expects two services
and finds seven, one of them the database of a trainee's project that ended three years
ago.

## What the chapter must cover
- Four layers, addresses and networks, routes, ports, TCP and UDP, DNS. Only what the
  later chapters need.
- How to read the commands in this book; four tools for every occasion.
- Four questions on four systems, each with the command for Linux, Windows, macOS
  and OpenBSD: which addresses, where packets go, who listens, who talks to whom.
  Then all of it in one table.
- Checking one port from outside (`nc`, `Test-NetConnection`).
- Needed or not: five questions for each service.

## Outline
- 4.1 Der Dienst, den niemand bestellt hat
- 4.2 Wie Rechner miteinander sprechen
  - Vier Schichten
  - Adressen und Netze
  - Routen
  - Ports
  - TCP und UDP
  - DNS
- 4.3 Keine Angst vor der Kommandozeile
  - So liest du Befehle in diesem Buch
  - Vier Werkzeuge für jede Gelegenheit
- 4.4 Vier Fragen, vier Systeme
  - Frage 1: Welche Adressen habe ich?
  - Frage 2: Wohin gehen meine Pakete?
  - Frage 3: Wer lauscht auf meinem Rechner?
  - Frage 4: Mit wem spricht mein Rechner gerade?
  - Alles auf einen Blick
- 4.5 Einen einzelnen Port von außen prüfen
- 4.6 Nötig oder unnötig?
- 4.7 Übung: Bestandsaufnahme
- 4.8 Zusammenfassung

## Figures
- `schichten.svg` (Abbildung 4.1): Vier Schichten vom Kabel bis zur Anwendung
  mit Protokollen und Werkzeugen. Caption: „Vier Schichten, ihre Fragen und die
  Werkzeuge, mit denen man sie untersucht.“
- `tcp-handshake.svg` (Abbildung 4.2): Der TCP-Handshake in drei Schritten sowie
  die Antworten bei geschlossenem und gefiltertem Port. Caption: „Drei mögliche
  Verläufe eines Verbindungsaufbaus. An ihnen erkennt nmap später den Zustand
  eines Ports.“

## Exercise
A rated list of the listening services on the reader's computer and on `web`; a
prediction comes first.

Parts as printed: Schritt 1: Vorhersage (5 Minuten); Schritt 2: Eigener Rechner (15 Minuten); Schritt 3: Labormaschine (10 Minuten); Schritt 4: Innen und außen (10 Minuten); Schritt 5: Entscheiden (10 Minuten); Schritt 6: Aufheben.

## Take care
Explain why a service on 127.0.0.1 is something else than one on 0.0.0.0. Chapters 7 and 17 build on it.

## New terms
Port (port), Protokoll (protocol), TCP-Handshake (TCP handshake), UDP (User
Datagram Protocol), Lauschender Dienst (listening service), Route (route), DNS
(Domain Name System), IPv6 (Internet Protocol version 6), Loopback (loopback).

## Sources of the first edition
Open each one again and check whether there is a newer version.

- Microsoft: Get-NetTCPConnection, <https://learn.microsoft.com/en-us/powershell/module/nettcpip/get-nettcpconnection>
- OpenBSD-Handbuchseiten netstat(1) und fstat(1), <https://man.openbsd.org/netstat.1>, <https://man.openbsd.org/fstat.1>
- OpenBSD FAQ, Teil 6: Networking, <https://www.openbsd.org/faq/faq6.html>
