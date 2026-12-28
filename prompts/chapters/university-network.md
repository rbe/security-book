# Große Netze absichern am Beispiel einer Hochschule

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du ein Netz mit vielen Nutzergruppen,
  Anwendungen und Datenarten in Zonen aufteilen, die Regeln auf mehrere Zuständige verteilen und
  die Trennung nachweisen.
- **Prerequisites:** Kapitel @risks, @wifi, @host-firewalls und @planning-firewalls bis @vpn.

## Opening scene
Six days in February 2024: how the attackers at the Berliner Hochschule für Technik
went from one stolen account to 252 virtual servers. Retell it as a timeline from
the public report and look for the places where separation would have stopped them.

## Outline and content
- Sechs Tage im Februar
- Warum große Netze anders sind
  A table: property and consequence.
- Erst die Daten, dann das Netz
  Schutzbedarf (normal, hoch, sehr hoch) per application and who uses it from where. A large
  organisation needs one level more than chapter @risks; say so.
- Die Zonen
  Eleven zones as VLANs with 10.20.VLAN.0/24 on the VLAN-aware bridge `vmbr40`: 110
  (Verwaltung), 120 (Studierende), 130 (Labor Physik), 140 (Labor Informatik), 150 (Server), 160
  (Datenbanken), 170 (Haustechnik), 180 (Gäste), 190 (Technikverwaltung), 200 (Fernzugang
  Beschäftigte), 210 (Fernzugang Studierende). The VPN needs one zone per role, or the firewall
  cannot tell students from staff. Explain in a few sentences how the VPN puts a person into the
  right zone.
  - VLANs auf OpenBSD
- Das Regelwerk: zentral begrenzen, vor Ort entscheiden
  Two stages: central limits on the way in, institutes decide on the way out to their own
  network, in their own anchor. Prof. Lind leads the physics institute. A `quick` rule protects
  the core (rules 10 to 13). An anchor can narrow the frame but never widen it. Rule 12 names
  only the staff VPN, and both VPN zones are in `antispoof`.
  - Der Nachweis: Wie weit kommt ein gestohlenes Konto?
    Scan from the student network with and without zones, in one table. Repeat it from the
    student VPN with an anchor that lets any source in.
- WLAN mit eigener Anmeldung
  802.1X, RADIUS, EAP-TLS, eduroam, also for network sockets.
  - Der wunde Punkt von 802.1X
    The unchecked certificate.
  - Regeln für ein Gast-WLAN
    VLAN and pf, with the trap of `quick`.
  - OpenBSD als Client und Zugangspunkt
    And where drivers set limits.
- Anwendungen und Daten schützen
  - Der Webproxy als Empfang
  - Drei Ebenen
  - Zugriff nach Rolle statt nach Standort
    Zero Trust as a direction.
  - Wo pf an Grenzen stößt
- Forschungsdaten: der Sonderweg
  Science DMZ for large research data.
- Zwei Firewalls
  CARP and pfsync. The address order in `hostname.pfsync0` and the two extra pass rules matter.
- Der schwierige Teil: Menschen und Ausnahmen
  - Ausnahmen mit Ablaufdatum
    End date in the rule, and a small shell script that finds expired ones.
  - Alte Geräte
  - Räume und Verteiler
    A list of technical rooms: what is in them, who has a key.
  - Der Switch passt mit auf
    Unused ports, port security, DHCP snooping, Dynamic ARP Inspection, each with its trap. The
    switch itself needs updates and a management network.
  - Wer entscheidet?
- Einführen, ohne den Betrieb zu stoppen
  Five steps.
- Übung: Der gestohlene Zugang

## Figures
- `attack-path.svg`: Weg der Angreifer vom VPN über Labore zu den Servern und die Stellen, an
  denen Trennung ihn unterbricht. Caption: „Der Weg der Angreifer. An jeder markierten Stelle
  hätte eine Grenze ihn unterbrochen oder sichtbar gemacht.“
- `campus-zones.svg`: Zonen eines Hochschulnetzes und erlaubte Wege zwischen ihnen. Caption:
  „Zonen einer Hochschule. Kein Nutzernetz erreicht Datenbanken oder die Verwaltung der Technik
  direkt.“
- `anchors.svg`: Hauptregelwerk mit zentralen Grenzen und je einem Anker pro Institut. Caption:
  „Zwei Stufen. Die Anker der Institute können zentrale Grenzen nicht aufheben.“

## Exercise
The zones are built on `vmbr40`. In part C the reader is the stolen account, in part D they try
to break out of an anchor, in part E they switch one firewall off.

- Teil A: Planen (60 Minuten)
- Teil B: Aufbauen (3 Stunden)
- Teil C: Angreifen (45 Minuten)
- Teil D: Das Institut (30 Minuten)
- Teil E: Ausfall (60 Minuten, für Fortgeschrittene)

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
  its anchor, the script for expired rules, the trap in the guest rules, the pair of firewalls with
  a running transfer. Not covered: 802.1X and RADIUS, addresses by group in the VPN, real switches
  and access points.

## New terms
802.1X (IEEE 802.1X), RADIUS (Remote Authentication Dial-In User Service), VLAN (virtual LAN),
Sprungrechner (jump host), Vorgeschalteter Webproxy (reverse proxy), Science DMZ, Zero Trust
(zero trust), Ausnahme mit Ablaufdatum (time-limited exception), Delegierte Regelpflege
(delegated administration).

## Sources
- Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, 29. April 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf>. Die Uhrzeiten im Bericht sind in UTC angegeben.
- BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine NET.1.1 und NET.3.2, <https://www.bsi.bund.de>
- OpenBSD PF User’s Guide, Abschnitte „Anchors“ und „Firewall Redundancy with CARP and pfsync“, <https://www.openbsd.org/faq/pf/>
- RWTH Aachen, IT Center: Warum das Zertifikat bei eduroam geprüft werden muss, <https://blog.rwth-aachen.de/itc/?p=16057>
- eduroam Configuration Assistant Tool, <https://cat.eduroam.org>
- OpenBSD-Handbuchseite ifconfig(8), <https://man.openbsd.org/ifconfig.8>
- OpenBSD FAQ, Teil 6: Networking, <https://www.openbsd.org/faq/faq6.html>
- NIST SP 800-207: Zero Trust Architecture, August 2020, <https://csrc.nist.gov/pubs/sp/800/207/final>
- Dart u. a.: The Science DMZ. A Network Design Pattern for Data-Intensive Science, <https://escholarship.org/uc/item/9h875207>
- BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein NET.3.1 Router und Switches, Anforderungen A1, A13 und A19, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
- Cisco: Troubleshoot Dynamic ARP Inspection (DAI), <https://www.cisco.com/c/en/us/support/docs/switches/lan-switch-software/222274-troubleshoot-dynamic-arp-inspection-dai.html>
