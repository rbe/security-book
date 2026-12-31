# Confining Services and Containers

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can confine a service and a container so tightly that
  an intruder can do little in them, and check whether both still work afterwards and from where
  they can be reached.
- **Prerequisites:** Chapters @lab, @setting-up-pf and @hardening-servers.

## Opening scene
nginx has a hole, the update is in after an hour. Mira asks what someone could have done during
that hour. Jonas opens a shell as the user of nginx and looks around: home folders, `/tmp`, the
database, the internet. The web server needs none of it, and nobody had forbidden it.

## Outline and content
- The hour before the update
- What a hijacked service can still do
  Four fences: files, network, rights, kernel. Explain capability and system call.
- Programs that confine themselves
  `pledge` and `unveil`, seen with `ps`. Table: the counterparts on Linux and who takes care of
  them.
- Putting a fence around a Linux service
  - The fence
    One complete drop-in file for nginx on Debian, tested as printed.
  - Too tight, and what then
    nginx fails with an empty `CapabilityBoundingSet=`. Table of the three messages.
  - What the score says
    `systemd-analyze security` counts switches. Alpine has OpenRC and fewer switches.
- Tightening containers
  Measured table: default and tight. The Juice Shop does not stand `--read-only`.
  - Without administrator rights
    The two race conditions in runc of November 2025, and why user namespaces helped.
  - Six rules for operation
  - As a service, with all switches in one file
    A Quadlet file for the Juice Shop.
- Containers and the host firewall
  Measured from another machine: Docker gets past `ufw`, Podman 5.4 does not, the rule set of
  chapter @hardening-servers stops all three. `flush ruleset` also deletes the rules of Podman
  and Docker, and nmap still says `open`.
- The host below it all
  Proxmox: who reaches port 8006, no applications, no second bridge between zones. Its own
  firewall lets the whole local network in.
- Exercise: Confining a web server and a container

## Figures
- `four-fences.svg`: A service with four fences: files, network, privileges and kernel Caption:
  "Four fences around a service. Whoever takes over the service stands in the same cage."
- `path-to-the-container.svg`: The way of a packet to the container: past ufw, but through the
  chain forward Caption: "Docker redirects the packet before `ufw` applies its rules for incoming
  connections. A chain `forward` of your own with `policy drop` stops it all the same."

## Exercise
Everything on `web`, apart from the list of processes on `fw`. The reader predicts before
measuring and goes too far on purpose once.

- Part A: What OpenBSD already does (10 minutes)
- Part B: Fencing in nginx (45 minutes)
- Part C: Tightening the Juice Shop (45 minutes)
- Part D: The wrong port (20 minutes)

## Take care
No instructions for breaking out of a container. No AppArmor profiles of one's own. Kubernetes
has its own chapter, @kubernetes. The firewall of Proxmox is only read up, and the box says so.
The image of Juice Shop is pinned: `docker.io/bkimminich/juice-shop:v20.5.0`, the same version as in the template of chapter
@lab and in `tests/lab.sh`.
One link to the chapter `containers` of *Art of Coding*, at the containers (rules in `../book.md`).

## Tests
- `lab.sh`: nginx behind the fence with its grades and error messages, the table about containers,
  the Juice Shop as a service, the table about containers and host firewalls with Docker and Podman,
  what "flush ruleset" breaks, and processes with pledge on OpenBSD. Not covered: automatic updates
  of images, the firewall of Proxmox VE, OpenRC.

## New terms
pledge, unveil, seccomp, Landlock, capability, system call.

## Sources
- OpenBSD manual page pledge(2), <https://man.openbsd.org/pledge.2>
- OpenBSD manual page unveil(2), <https://man.openbsd.org/unveil.2>
- Linux kernel: Landlock, <https://docs.kernel.org/userspace-api/landlock.html>
- Debian manual page systemd.exec(5), <https://manpages.debian.org/trixie/systemd/systemd.exec.5.en.html>
- OpenRC: supervise-daemon(8), <https://manpages.debian.org/trixie/openrc/supervise-daemon.8.en.html>
- BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine SYS.1.5 and SYS.1.6, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4> (modules on virtualization and containers, in German)
- Podman: podman-container.unit(5), <https://docs.podman.io/en/latest/markdown/podman-container.unit.5.html>
- Docker: Packet filtering and firewalls, <https://docs.docker.com/engine/network/packet-filtering-firewalls/>
- Proxmox VE: pve-firewall(8), <https://pve.proxmox.com/pve-docs/pve-firewall.8.html>
- runc: container breakout vulnerabilities, oss-security, November 5, 2025, <https://www.openwall.com/lists/oss-security/2025/11/05/3>
