# Securing Large Networks: The Example of a University

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can divide a network with many user groups,
  applications and kinds of data into zones, distribute the rules over several responsible people
  and prove the separation.
- **Prerequisites:** Chapters @risks, @wifi, @host-firewalls and @planning-firewalls to @vpn.

## Opening scene
Six days in February 2024: how the attackers at the Berliner Hochschule für Technik (BHT)
went from one stolen account to 252 virtual servers. Retell it as a timeline from
the public report and look for the places where separation would have stopped them.

## Outline and content
- Six days in February
- Why large networks are different
  A table: property and consequence.
- First the data, then the network
  Protection requirement (normal, high, very high) per application and who uses it from where. A large
  organization needs one level more than chapter @risks; say so.
- The zones of a university
  Eleven zones as VLANs with 10.20.VLAN.0/24 on the VLAN-aware bridge `vmbr40`: 110
  (administration), 120 (students), 130 (physics lab), 140 (computer science lab), 150 (servers),
  160 (databases), 170 (building services), 180 (guests), 190 (management), 200 (remote access
  for staff), 210 (remote access for students). The VPN needs one zone per role, or the firewall
  cannot tell students from staff. Explain in a few sentences how the VPN puts a person into the
  right zone.
  - VLANs on OpenBSD
    Chapter @setting-up-pf has explained the VLAN; here come tag, trunk and access port.
- The rule set: limits from the center, decisions on site
  Two stages: central limits on the way in, institutes decide on the way out to their own
  network, in their own anchor. Prof. Lind leads the physics institute. A `quick` rule protects
  the core (rules 10 to 13). An anchor can narrow the frame but never widen it. Rule 12 names
  the institutes and only the staff VPN, in pf and nftables alike, and both VPN zones are in `antispoof`.
  - The proof: how far does a stolen account get?
    Scan from the student network with and without zones, in one table. Repeat it from the
    student VPN with an anchor that lets any source in.
- Wi-Fi with a personal login
  802.1X, RADIUS, EAP-TLS, eduroam, also for network sockets.
  - The sore point of 802.1X
    The unchecked certificate.
  - Guests and visitors from elsewhere
    One paragraph: VLAN 180, the rules are in section "Rules for a guest Wi-Fi" of chapter @setting-up-pf.
- Protecting applications and data
  - The web proxy as a reception desk
  - Three layers
  - Access by role instead of by location
    Zero Trust as a direction.
  - Where pf reaches its limits
- Research data: the special route
  Science DMZ for large research data.
- Two firewalls
  CARP and pfsync. The address order in `hostname.pfsync0` and the two extra pass rules matter.
- The hard part: people and exceptions
  - Exceptions with an expiry date
    End date in the rule, and a small shell script that finds expired ones.
  - Old devices
  - Rooms and wiring closets
    A list of technical rooms: what is in them, who has a key.
  - The switch keeps watch too
    Unused ports, port security, DHCP snooping, Dynamic ARP Inspection, each with its trap. The
    switch itself needs updates and a management network.
  - Who decides?
- Introducing it without stopping the work
  Five steps.
- Exercise: The stolen account

## Figures
- `attack-path.svg`: Way of the attackers from the VPN through the labs to the servers, and the
  places where separation interrupts it Caption: "The way of the attackers. At every marked place,
  a border would have interrupted it or made it visible."
- `campus-zones.svg`: Zones of a university network and the permitted ways between them Caption:
  "Zones of a university. No user network reaches databases or the management zone directly."
- `anchors.svg`: Main ruleset with central borders and one anchor per institute Caption: "Two
  stages. The anchors of the institutes cannot lift central borders."

## Exercise
The zones are built on `vmbr40`. In part C the reader is the stolen account, in part D they try
to break out of an anchor, in part E they switch one firewall off.

- Part A: Planning (60 minutes)
- Part B: Building (3 hours)
- Part C: Attacking (45 minutes)
- Part D: The institute (30 minutes)
- Part E: Failure (60 minutes, for advanced readers)

Afterwards `fw` is rolled back, because chapter @monitoring uses the place of the extra card.

## Take care
A box with nftables shows the two stages as chains, and says that nothing stops a file from naming
another chain.

Build the zones, the anchors and the firewall pair and measure them. Check that `antispoof`
drops a staff address that arrives from the student VPN, and run the scan once without pf as
counter-check. Say that assigning VPN addresses by group was not tested, unless you tested
it. Use only facts from the public report for the case.

## Tests
- `debian.sh`: the box for nftables with two stages: the core stays closed whatever an institute
  writes into its chain, and the chain of an institute only opens the way into its own network.
  Not covered: real VLANs (cables with their names stand for them), 802.1X.
- `lab.sh`: VLANs, the flat network against the zones, what an institute can and cannot decide in
  its anchor, the block to the core at the firewall's own address, the script for expired rules, the pair of
  firewalls with a running transfer. Not covered: 802.1X and RADIUS, addresses by group in the VPN, real switches
  and access points.

## New terms
IEEE 802.1X, RADIUS, jump host, reverse proxy, Science DMZ, zero trust, time-limited exception,
delegated administration.

## Sources
- Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, April 29, 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf> (post-mortem report on the Akira cyberattack, in German). The times in the report are in UTC.
- BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine NET.1.1 and NET.3.2, <https://www.bsi.bund.de> (modules on network architecture and firewalls, in German)
- OpenBSD PF User’s Guide, sections "Anchors" and "Firewall Redundancy with CARP and pfsync", <https://www.openbsd.org/faq/pf/>
- RWTH Aachen, IT Center: Warum das Zertifikat bei eduroam geprüft werden muss, <https://blog.rwth-aachen.de/itc/?p=16057> (why the certificate must be checked with eduroam, in German)
- eduroam Configuration Assistant Tool, <https://cat.eduroam.org>
- NIST SP 800-207: Zero Trust Architecture, August 2020, <https://csrc.nist.gov/pubs/sp/800/207/final>
- Dart et al.: The Science DMZ. A Network Design Pattern for Data-Intensive Science, <https://escholarship.org/uc/item/9h875207>
- BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein NET.3.1 Router und Switches, requirements A1, A13 and A19, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4> (module on routers and switches, in German)
- Cisco: Troubleshoot Dynamic ARP Inspection (DAI), <https://www.cisco.com/c/en/us/support/docs/switches/lan-switch-software/222274-troubleshoot-dynamic-arp-inspection-dai.html>
