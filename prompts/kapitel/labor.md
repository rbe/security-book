# Das Labor

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel besitzt du ein abgeschottetes Labor, in dem du alles
  aus diesem Buch ausprobieren darfst, und kannst beweisen, dass es dein echtes Netz nicht
  erreicht.
- **Prerequisites:** Kapitel @erlaubnis. Du brauchst einen Rechner, auf dem Proxmox VE bereits
  läuft, und Zugang zu dessen Kommandozeile. Adressen, Netze und Ports erklärt Kapitel
  @netzwerk-und-kommandozeile.

## Opening scene
In the lunch break Jonas switches off an old protocol on the file server, installs the updates
and restarts it. The scanner stops, then the projects are gone. Three changes at once, no way
back, and twelve people who want to work. He had the permission. He lacked a place where mistakes
cost nothing, and a way back.

## Outline and content
- Nur schnell in der Mittagspause
- Der Plan
  - Virtuelle Maschine oder Container?
    And why vulnerable apps run in a VM.
- Der Aufbau
  Keep the label `das-labor-aufbau`; many chapters use it. Six steps on Proxmox VE. Commands
  with `qm`.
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
    The optional fifth machine `buero`. It is installed on `vmbr0` and then moved to the LAN.
- Die Trennung nachweisen
  Three pings with a counter-check, and a look at the bridges from the host.
  - Wenn etwas nicht stimmt
    A table of causes.
  - Laborregeln
    Five rules.
- Übung: Dein Labor

## Figures
- `labornetz.svg`: Labornetz mit der Firewall fw und drei Netzen, getrennt vom Produktivnetz.
  Caption: „Das Labor. Zwischen den Laborbrücken und dem Produktivnetz gibt es keine
  Verbindung.“
- `vm-und-container.svg`: Vergleich: Virtuelle Maschinen haben je einen eigenen Kernel,
  Container teilen sich einen. Caption: „Eine virtuelle Maschine bringt ihren eigenen Kernel
  mit, Container teilen sich den Kernel ihres Hosts.“

## Exercise
Part B deletes something on `web` and rolls back. Part C has three ideas that do or do not
belong in the lab: real customer data, five minutes on `vmbr0`, an update tested for the office.
Part D records the normal state: services on `web`, the port from inside and outside, the
hardware address of `fw`. Later chapters compare with it.

- Teil A: Aufbauen (etwa 2 bis 3 Stunden)
- Teil B: Der Rückweg (10 Minuten)
- Teil C: Entscheiden (10 Minuten)
- Teil D: Der Normalzustand (30 Minuten)

## Take care
The use of the Proxmox web interface was not checked; say so. Forwarding on `fw` stays off
here. Chapter @netzverkehr-analysieren switches it on; chapter @pf-einrichten makes it permanent.

## New terms
Isoliertes Labor (isolated lab), Virtuelle Maschine (virtual machine), Sicherungspunkt
(snapshot), Hypervisor (hypervisor), Container (container).

## Sources
- Proxmox VE Storage, Tabelle „Available storage types“, <https://pve.proxmox.com/pve-docs/chapter-pvesm.html>

Technische Grundlagen: Proxmox VE Administration Guide, <https://pve.proxmox.com/pve-docs/>; OpenBSD FAQ, Teil 4 (Installation) und Teil 6 (Netzwerk), <https://www.openbsd.org/faq/>; Podman-Dokumentation, <https://docs.podman.io>; OWASP Juice Shop, <https://hub.docker.com/r/bkimminich/juice-shop>.
