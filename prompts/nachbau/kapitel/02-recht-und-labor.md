# Chapter 2: Recht, Erlaubnis und Labor

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/02-recht-und-labor/content/02-recht-und-labor.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du entscheiden, ob
  ein Test erlaubt ist, und besitzt ein abgeschottetes Labor, in dem du alles
  aus diesem Buch ausprobieren darfst.
- **Prerequisites (as printed):** Kapitel 1. Für das Labor brauchst du einen
  Rechner, auf dem Proxmox VE bereits läuft, und Zugang zu dessen Kommandozeile.
  Netzwerkbegriffe erklärt Kapitel 4 genauer. Hier genügt es, den Schritten zu
  folgen.
- **Length in the first edition:** about 5,200 words

## Opening scene
On a Friday Jonas scans the network of the whole building, which two other companies
share. He finds a storage device at the tax office upstairs, logs in with the factory
password, warns them on Monday, and gets a letter from a lawyer. A printer is down too.
He crossed three borders without noticing.

## What the chapter must cover
- §§ 202a, 202b, 202c, 303a and 303b StGB in one table with an example each; the
  word "unbefugt"; the 2009 decision of the Bundesverfassungsgericht on tools; the
  state of the reform for security research; port scans.
- Who may give permission (table by situation, university and hoster included) and
  four questions before every test.
- A one-page permission template as text, then what to agree when you buy an
  IS-Penetrationstest according to the BSI guide.
- Data seen in passing (TDDDG, data protection) and what to do when you find a hole
  by accident, with the BSI reporting form.
- The lab in six steps on Proxmox VE: three bridges without an exit (IPv6 switched
  off on the host), OpenBSD as `fw`, a Debian template with all tools for the later
  chapters, addresses, Juice Shop with Podman, snapshots. Commands with `qm`.
- One optional fifth machine, `buero`, with a browser, needed from chapter 16 on. It is
  installed on `vmbr0` and then moved to the LAN.
- Virtual machine against container, and why vulnerable apps run in a VM.
- The proof of separation: three pings with a counter-check, a look at the bridges
  from the host, a table of causes, five lab rules.

## Outline
- 2.1 Gut gemeint und trotzdem verboten
- 2.2 Die wichtigsten Vorschriften
  - Das Wort, an dem alles hängt: „unbefugt“
  - Sind die Werkzeuge selbst verboten?
  - Schützt es, wenn man nur helfen will?
  - Und ein einfacher Portscan?
- 2.3 Wer darf überhaupt erlauben?
  - Vier Fragen vor jedem Test
- 2.4 Die schriftliche Erlaubnis
  - Fachleute beauftragen: der IS-Penetrationstest
- 2.5 Daten, die du nebenbei siehst
  - Wenn du zufällig eine Lücke findest
- 2.6 Das Labor: Plan
  - Virtuelle Maschine oder Container?
- 2.7 Das Labor: Aufbau
  - Schritt 1: Drei Netze ohne Ausgang
  - Schritt 2: Die Firewall mit OpenBSD
  - Schritt 3: Eine Vorlage für die Debian-Maschinen
  - Schritt 4: Adressen vergeben
  - Schritt 5: Die verwundbare Anwendung starten
  - Schritt 6: Der Weg zurück
  - Ab Kapitel 16: ein Arbeitsplatz mit Browser
- 2.8 Die Trennung nachweisen
  - Wenn etwas nicht stimmt
  - Laborregeln
- 2.9 Übung: Labor und Erlaubnis
- 2.10 Zusammenfassung

## Figures
- `labornetz.svg` (Abbildung 2.1): Labornetz mit der Firewall fw und drei
  Netzen, getrennt vom Produktivnetz. Caption: „Das Labor. Zwischen den
  Laborbrücken und dem Produktivnetz gibt es keine Verbindung.“
- `vm-und-container.svg` (Abbildung 2.2): Vergleich: Virtuelle Maschinen haben
  je einen eigenen Kernel, Container teilen sich einen. Caption: „Eine virtuelle
  Maschine bringt ihren eigenen Kernel mit, Container teilen sich den Kernel
  ihres Hosts.“

## Exercise
Build the lab, delete something on `web` and roll back, fill in the permission,
decide four cases.

Parts as printed: Teil A: Labor (etwa 2 bis 3 Stunden); Teil B: Der Rückweg (10 Minuten); Teil C: Erlaubnis (20 Minuten); Teil D: Entscheiden (10 Minuten).

## Take care
Forwarding on `fw` stays off here. Chapter 6 switches it on; chapter 9 makes it permanent.

## New terms
Testerlaubnis (permission to test), Testumfang (scope), Isoliertes Labor
(isolated lab), Virtuelle Maschine (virtual machine), Sicherungspunkt
(snapshot), Hypervisor (hypervisor), Container (container), IS-Penetrationstest
(penetration test).

## Sources of the first edition
Open each one again and check whether there is a newer version.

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
