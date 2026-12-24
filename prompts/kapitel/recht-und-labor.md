# Recht, Erlaubnis und Labor

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du entscheiden, ob ein Test erlaubt ist, und
  besitzt ein abgeschottetes Labor, in dem du alles aus diesem Buch ausprobieren darfst.
- **Prerequisites:** Kapitel @sicherheit-als-prozess. Für das Labor brauchst du einen Rechner, auf dem Proxmox VE
  bereits läuft, und Zugang zu dessen Kommandozeile. Netzwerkbegriffe erklärt Kapitel @netzwerk-und-kommandozeile
  genauer. Hier genügt es, den Schritten zu folgen.

## Opening scene
On a Friday Jonas scans the network of the whole building, which two other companies
share. He finds a storage device at the tax office upstairs, logs in with the factory
password, warns them on Monday, and gets a letter from a lawyer. A printer is down too.
He crossed three borders without noticing.

## Outline and content
- Gut gemeint und trotzdem verboten
- Die wichtigsten Vorschriften
  §§ 202a, 202b, 202c, 303a and 303b StGB in one table with an example each.
  - Das Wort, an dem alles hängt: „unbefugt“
  - Sind die Werkzeuge selbst verboten?
    The 2009 decision of the Bundesverfassungsgericht.
  - Schützt es, wenn man nur helfen will?
    The state of the reform for security research.
  - Und ein einfacher Portscan?
- Wer darf überhaupt erlauben?
  A table by situation, university and hoster included.
  - Vier Fragen vor jedem Test
- Die schriftliche Erlaubnis
  A one-page template as text.
  - Fachleute beauftragen: der IS-Penetrationstest
    What to agree when you buy one, according to the BSI guide.
- Daten, die du nebenbei siehst
  TDDDG and data protection.
  - Wenn du zufällig eine Lücke findest
    With the BSI reporting form.
- Das Labor: Plan
  - Virtuelle Maschine oder Container?
    And why vulnerable apps run in a VM.
- Das Labor: Aufbau
  Six steps on Proxmox VE. Commands with `qm`.
  - Schritt 1: Drei Netze ohne Ausgang
    IPv6 switched off on the host.
  - Schritt 2: Die Firewall mit OpenBSD
    The machine `fw`.
  - Schritt 3: Eine Vorlage für die Debian-Maschinen
    With all tools for the later chapters.
  - Schritt 4: Adressen vergeben
  - Schritt 5: Die verwundbare Anwendung starten
    Juice Shop with Podman.
  - Schritt 6: Der Weg zurück
    Snapshots.
  - Ab Kapitel @zentrale-anmeldung: ein Arbeitsplatz mit Browser
    The optional fifth machine `buero`. It is installed on `vmbr0` and then moved to the
    LAN.
- Die Trennung nachweisen
  Three pings with a counter-check, and a look at the bridges from the host.
  - Wenn etwas nicht stimmt
    A table of causes.
  - Laborregeln
    Five rules.
- Übung: Labor und Erlaubnis

## Figures
- `labornetz.svg`: Labornetz mit der Firewall fw und drei
  Netzen, getrennt vom Produktivnetz. Caption: „Das Labor. Zwischen den
  Laborbrücken und dem Produktivnetz gibt es keine Verbindung.“
- `vm-und-container.svg`: Vergleich: Virtuelle Maschinen haben
  je einen eigenen Kernel, Container teilen sich einen. Caption: „Eine virtuelle
  Maschine bringt ihren eigenen Kernel mit, Container teilen sich den Kernel
  ihres Hosts.“

## Exercise
Part B deletes something on `web` and rolls back. Part D has four cases.

- Teil A: Labor (etwa 2 bis 3 Stunden)
- Teil B: Der Rückweg (10 Minuten)
- Teil C: Erlaubnis (20 Minuten)
- Teil D: Entscheiden (10 Minuten)

## Take care
The use of the Proxmox web interface was not checked; say so. Forwarding on `fw` stays off
here. Chapter @netzverkehr-analysieren switches it on; chapter @pf-einrichten makes it permanent.

## New terms
Testerlaubnis (permission to test), Testumfang (scope), Isoliertes Labor (isolated lab),
Virtuelle Maschine (virtual machine), Sicherungspunkt (snapshot), Hypervisor (hypervisor),
Container (container), IS-Penetrationstest (penetration test).

## Sources
- § 202a StGB, <https://www.gesetze-im-internet.de/stgb/__202a.html>
- § 202b StGB, <https://www.gesetze-im-internet.de/stgb/__202b.html>
- § 202c StGB, <https://www.gesetze-im-internet.de/stgb/__202c.html>
- § 303a StGB, <https://www.gesetze-im-internet.de/stgb/__303a.html>
- § 303b StGB, <https://www.gesetze-im-internet.de/stgb/__303b.html>
- Bundesverfassungsgericht, Beschluss vom 18. Mai 2009, 2 BvR 2233/07 u. a., Pressemitteilung Nr. 67/2009, <https://www.bundesverfassungsgericht.de/SharedDocs/Pressemitteilungen/DE/2009/bvg09-067.html>
- Bundesministerium der Justiz: Referentenentwurf zur Modernisierung des Computerstrafrechts, November 2024, Informationspapier auf <https://www.bmjv.de>
- Gesellschaft für Informatik: Policy Brief zur Reform des Computerstrafrechts, 14. Oktober 2026, <https://gi.de/meldung/policy-brief-reform-des-computerstrafrechts>
- Nmap Network Scanning, Abschnitt „Legal Issues“, <https://nmap.org/book/legal-issues.html>
- § 3 TDDDG, <https://www.gesetze-im-internet.de/ttdsg/__3.html>
- BSI: Ein Praxis-Leitfaden für IS-Penetrationstests, Version 1.2, November 2016, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Sicherheitsberatung/Pentest_Webcheck/Leitfaden_Penetrationstest.pdf>
- DFN-Verein: Benutzungsordnung DFNInternet, Abschnitt 3.1, <https://www.dfn.de/dienste/network-and-communication-services/dfninternet/benutzungsordnung-dfninternet>
- BSI: Schwachstelle melden, <https://www.bsi.bund.de/Schwachstellenmeldung>; Rechtsgrundlage ist § 5 BSIG, <https://www.gesetze-im-internet.de/bsig_2025/__5.html>
- Proxmox VE Storage, Tabelle „Available storage types“, <https://pve.proxmox.com/pve-docs/chapter-pvesm.html>

Technische Grundlagen: Proxmox VE Administration Guide, <https://pve.proxmox.com/pve-docs/>; OpenBSD FAQ, Teil 4 (Installation) und Teil 6 (Netzwerk), <https://www.openbsd.org/faq/>; Podman-Dokumentation, <https://docs.podman.io>; OWASP Juice Shop, <https://hub.docker.com/r/bkimminich/juice-shop>.
