# The Lab

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you own a sealed-off lab in which you may try out
  everything from this book, and you can prove that it does not reach your real network.
- **Prerequisites:** Chapter @permission. You need a computer on which Proxmox VE is already
  running, and access to its command line. Chapter @network-and-command-line explains addresses,
  networks and ports.

## Opening scene
In the lunch break Jonas switches off an old protocol on the file server, installs the updates
and restarts it. The scanner stops, then the projects are gone. Three changes at once, no way
back, and twelve people who want to work. He had the permission. He lacked a place where mistakes
cost nothing, and a way back.

## Outline and content
- Just quickly over lunch
- The lab plan
  - Virtual machine or container?
    And why vulnerable apps run in a VM.
- Building the lab
  Keep the label `building-the-lab`; many chapters use it. Six steps on Proxmox VE. Commands
  with `qm`.
  - Step 1: Three networks without an exit
    IPv6 switched off on the host.
  - Step 2: The firewall with OpenBSD
    The machine `fw`.
  - Step 3: A template for the Debian machines
    With all tools for the later chapters, services that start by themselves switched off, the images of
    Juice Shop (pinned version) and ZAP, and a clone of `rbe/security-book-examples` in `/opt`: the one way for
    files into the lab.
  - Step 4: Assigning addresses
  - Step 5: Starting the vulnerable application
    Juice Shop with Podman.
  - Step 6: The way back
    Snapshots.
  - From chapter @central-login on: a workplace with a browser
    The optional fifth machine `office`. It is installed on `vmbr0` and then moved to the LAN.
  - All machines of the lab
    A table: number, name, bridge and address, memory, the chapter that adds it, when it may be switched off. Below it the
    honest sum. `make check` compares it with the commands of the chapters and adds up the memory, and the tests take the
    addresses from it.
- Proving the separation
  Three pings with a counter-check, and a look at the bridges from the host.
  - If something is wrong
    A table of causes.
  - Lab rules
    Five rules.
- Exercise: Your lab

## Figures
- `lab-network.svg`: Lab network with the firewall fw and three networks, separated from the
  production network Caption: "The lab. There is no connection between the lab bridges and the
  production network."
- `vm-and-container.svg`: Comparison: virtual machines each have a kernel of their own, containers
  share one Caption: "A virtual machine brings its own kernel, containers share the kernel of
  their host."

## Exercise
Part B deletes something on `web` and rolls back. Part C has three ideas that do or do not
belong in the lab: real customer data, five minutes on `vmbr0`, an update tested for the office.
Part D records the normal state: services on `web`, the port from inside and outside, the
hardware address of `fw`. Later chapters compare with it.

- Part A: Building (about 2 to 3 hours)
- Part B: The way back (10 minutes)
- Part C: Deciding (10 minutes)
- Part D: The normal state (30 minutes)

## Take care
The use of the Proxmox web interface was not checked; say so. Forwarding on `fw` stays off
here. Chapter @traffic-analysis switches it on; chapter @setting-up-pf makes it permanent.
Before a new edition, look for the current version of Juice Shop, and change it here, in chapter @confining-services and
in `../book.md` together. Try the installation of the template and the line that switches the services off.

## New terms
isolated lab, virtual machine, snapshot, hypervisor, container.

## Sources
- Proxmox VE Storage, table "Available storage types", <https://pve.proxmox.com/pve-docs/chapter-pvesm.html>

Technical basics: Proxmox VE Administration Guide, <https://pve.proxmox.com/pve-docs/>; OpenBSD FAQ, part 4 (installation) and part 6 (networking), <https://www.openbsd.org/faq/>; Podman documentation, <https://docs.podman.io>; OWASP Juice Shop, <https://hub.docker.com/r/bkimminich/juice-shop>.
