# Dienste und Container einsperren

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du einen Dienst und einen Container so
  einengen, dass ein Einbrecher darin wenig anfangen kann, und prüfen, ob beide danach noch
  arbeiten und von wo sie erreichbar sind.
- **Prerequisites:** Kapitel @lab, @setting-up-pf und @hardening-servers.

## Opening scene
nginx has a hole, the update is in after an hour. Mira asks what someone could have done during
that hour. Jonas opens a shell as the user of nginx and looks around: home folders, `/tmp`, the
database, the internet. The web server needs none of it, and nobody had forbidden it.

## Outline and content
- Die Stunde vor dem Update
- Was ein übernommener Dienst noch kann
  Four fences: files, network, rights, kernel. Explain capability and system call.
- Programme, die sich selbst einsperren
  `pledge` and `unveil`, seen with `ps`. Table: the counterparts on Linux and who takes care of
  them.
- Einen Dienst unter Linux einzäunen
  - Der Zaun
    One complete drop-in file for nginx on Debian, tested as printed.
  - Zu eng, und was dann
    nginx fails with an empty `CapabilityBoundingSet=`. Table of the three messages.
  - Was die Note sagt
    `systemd-analyze security` counts switches. Alpine has OpenRC and fewer switches.
- Container enger stellen
  Measured table: default and tight. The Juice Shop does not stand `--read-only`.
  - Ohne Administratorrechte
  - Sechs Regeln für den Betrieb
  - Als Dienst, mit allen Schaltern in einer Datei
    A Quadlet file for the Juice Shop.
- Container und die Host-Firewall
  Measured from another machine: Docker gets past `ufw`, Podman 5.4 does not, the rule set of
  chapter @hardening-servers stops all three. `flush ruleset` also deletes the rules of Podman
  and Docker, and nmap still says `open`.
- Der Host unter allem
  Proxmox: who reaches port 8006, no applications, no second bridge between zones. Its own
  firewall lets the whole local network in.
- Übung: Einen Webserver und einen Container einsperren

## Figures
- `four-fences.svg`: Ein Dienst mit vier Zäunen: Dateien, Netz, Rechte und Kernel. Caption:
  „Vier Zäune um einen Dienst. Wer den Dienst übernimmt, steht im selben Käfig.“
- `path-to-the-container.svg`: Der Weg eines Pakets zum Container: an ufw vorbei, aber durch die
  Kette forward. Caption: „Docker leitet das Paket um, bevor `ufw` seine Regeln für eingehende
  Verbindungen anwendet. Eine eigene Kette `forward` mit `policy drop` hält es trotzdem auf.“

## Exercise
Everything on `web`, apart from the list of processes on `fw`. The reader predicts before
measuring and goes too far on purpose once.

- Teil A: Was OpenBSD schon tut (10 Minuten)
- Teil B: nginx einzäunen (45 Minuten)
- Teil C: Den Juice Shop enger stellen (45 Minuten)
- Teil D: Der falsche Port (20 Minuten)

## Take care
No instructions for breaking out of a container. No AppArmor profiles of one's own. Kubernetes
has its own chapter, @kubernetes. The firewall of Proxmox is only read up, and the box says so.

## Tests
- `lab.sh`: nginx behind the fence with its grades and error messages, the table about containers,
  the Juice Shop as a service, the table about containers and host firewalls with Docker and Podman,
  what "flush ruleset" breaks, and processes with pledge on OpenBSD. Not covered: automatic updates
  of images, the firewall of Proxmox VE, OpenRC.

## New terms
pledge, unveil, seccomp, Landlock, Capability (capability), Systemaufruf (system call).

## Sources
- OpenBSD-Handbuchseite pledge(2), <https://man.openbsd.org/pledge.2>
- OpenBSD-Handbuchseite unveil(2), <https://man.openbsd.org/unveil.2>
- Linux-Kernel: Landlock, <https://docs.kernel.org/userspace-api/landlock.html>
- Debian-Handbuchseite systemd.exec(5), <https://manpages.debian.org/trixie/systemd/systemd.exec.5.en.html>
- OpenRC: supervise-daemon(8), <https://manpages.debian.org/trixie/openrc/supervise-daemon.8.en.html>
- BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine SYS.1.5 und SYS.1.6, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
- Podman: podman-container.unit(5), <https://docs.podman.io/en/latest/markdown/podman-container.unit.5.html>
- Docker: Packet filtering and firewalls, <https://docs.docker.com/engine/network/packet-filtering-firewalls/>
- Proxmox VE: pve-firewall(8), <https://pve.proxmox.com/pve-docs/pve-firewall.8.html>
