# What Is in My Network? Taking Stock with nmap

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can scan your own network, build an inventory from the
  result, and interpret every port state that nmap reports.
- **Prerequisites:** Chapters @permission and @network-and-command-line. You scan only what
  belongs to you or what you have written permission for. So keep the device list and the
  permission to test from chapter @permission at hand.

## Opening scene
For the insurance Jonas writes down sixteen devices. A scan, this time only of the own
network and with the boss's consent, finds thirty-one: phones, a television, the climate
control, a forgotten repeater and the previous tenant's camera.

## Outline and content
- How many devices do you have?
  Also how to install nmap on each system.
- What a port scan does
  The states open, closed, filtered and open|filtered.
- Step one: who is there?
  `-sL`, `-sn`. The maker behind the MAC address, and why phones show none. The office
  server is a Dell, not the NAS.
- Step two: which doors are there?
  `-sS`, `-sT`, `-p`, `-sU`. Use `--reason` and `-oA` along the way.
  - Kinds of scans
  - Which ports?
  - The difficult case of UDP
- Step three: what is behind them?
  `-sV`, `-O`.
- Step four: a closer look with scripts
  The Nmap Scripting Engine, with `smb-protocols` as the example.
- The second address: IPv6
  `-6`, why a /64 cannot be searched, addresses from the device list or the neighbor table, the same
  computer compared over both ways.
- Being considerate
  Speed, old devices, time of day, announcing it.
- From the scan to the inventory
  A table, also with version and end of support, and comparing two scans with `ndiff`.
- Exercise: Your network on one sheet

## Figures
- `port-states.svg`: Request and answer in the states open, closed and filtered Caption: "nmap
  sees only the answer. The state is a conclusion."

## Exercise
The reader's own network, at home or in the office, with the permission from chapter @permission.

- Part A: Estimating and counting (20 minutes)
- Part B: Finding names (30 minutes)
- Part C: Counting doors (30 minutes)
- Part D: Comparing inside and outside (15 minutes)

## Take care
The view from the other side (a capture of a scan) is in chapter @traffic-analysis.

## Tests
- `debian.sh`: every scan of the chapter in a copy of the office network, and the comparison with
  ndiff. The IPv6 part runs only where the kernel has IPv6, otherwise it is listed as skipped. Not covered: makers behind hardware addresses, printers and other sensitive devices.

## New terms
host discovery, port scan, SYN scan, version detection, OS detection, Nmap Scripting Engine,
filtered port, asset inventory.

## Sources
- Nmap Reference Guide, Port Scanning Basics, <https://nmap.org/book/man-port-scanning-basics.html>
- Nmap Reference Guide, Port Scanning Techniques, <https://nmap.org/book/man-port-scanning-techniques.html>
- Nmap Reference Guide, Options Summary, <https://nmap.org/book/man-briefoptions.html>
- Nmap Network Scanning, Legal Issues, <https://nmap.org/book/legal-issues.html>
- Nmap Reference Guide, Miscellaneous Options, <https://nmap.org/book/man-misc-options.html>. Read in the manual page that belongs to the program.
