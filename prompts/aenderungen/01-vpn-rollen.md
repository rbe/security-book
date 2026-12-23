# Change 01: Separate VPN users by role (chapter 14)

> **Status:** written afterwards, from the work that was done. Ralf chose "All five, chapter 14 first" from a list of five changes proposed after the review of the whole book.

## Goal

The ruleset in chapter 14 keeps its promise: students never reach a lab, whatever an institute writes in its own file. This must also hold when they come in through the VPN.

## Situation

All VPN users share one zone (VLAN 200), and rule 12 lets this zone reach the labs. If an institute opens its anchor to all networks, a stolen student account reaches the lab through the VPN. This is the attack path of the case study. The VPN zone is also missing from `antispoof`.

## Task

1. Split the VPN zone into staff (VLAN 200, `10.20.200.0/24`) and students (VLAN 210, `10.20.210.0/24`) in the zone table, the text, the ruleset and the diagram.
2. Name only the staff zone in rule 12. Both zones may reach the web proxy (rule 10).
3. Add both zones to `antispoof`.
4. Explain in two or three sentences how a VPN puts a person into the right zone, and why one shared zone is not enough.
5. State the measured result in the section on the stolen account.

## Material

- `chapters/14-hochschulnetz/content/14-hochschulnetz.md`, sections 14.4 and 14.5
- `chapters/14-hochschulnetz/scripts/diagrams.py`
- OpenBSD 8.0 in two virtual machines: a firewall with all VLANs, and a machine that plays one host per zone in its own routing domain

## Done when

- `pfctl -nf` accepts the ruleset exactly as printed in the chapter.
- With an anchor that lets *any* source reach the physics lab, nmap shows: the old ruleset lets the shared VPN zone in; the new one lets staff in and shows `filtered` for students, from the pool rooms and from the VPN.
- Without pf, all targets are open (counter-check).
- A packet with a staff address from the student VPN zone is dropped by `antispoof`.
- `make diagrams check all` runs without errors.

## Rules

- Book text in German, reader addressed as "Du", script comments and names in English. Comments inside the printed ruleset stay German without umlauts, as before.
- Change only what this correction needs. Keep rule numbers and VLAN numbers of the other zones.
- Report as measured only what was measured.

## Questions and uncertainty

The test does not include a VPN server that assigns addresses by group. The text describes this step but gives no configuration for it.

## Report

Name the changed sections, the measured results before and after, and what was not tested.
