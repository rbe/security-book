> **Status:** drawn from the finished chapter on 2026-12-23. It was not used for the
> first edition.

# Chapter 13: Firewalls auf Linux, Windows und macOS

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/13-host-firewalls/content/13-host-firewalls.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du auf jedem dieser
  Systeme per Kommandozeile eingehenden Verkehr sperren, eine Ausnahme anlegen
  und beides nachweisen.
- **Prerequisites (as printed):** Kapitel 4, 8 und 9.
- **Length in the first edition:** about 2,500 words

## Opening scene
Malware runs on one office computer. The network firewall does its duty between the
zones, so the program looks around inside its own zone. By evening twelve computers are
infected. In the rule matrix the diagonal said "entfällt": that is the gap.

## What the chapter must cover
- One task for all systems: SSH only from 10.10.10.0/24, everything else incoming
  blocked. Note how each system decides the order of its rules.
- Linux: `ufw`, `firewalld`, `nft` (one complete file).
- Windows: profiles, `New-NetFirewallRule`, finding wider rules that already exist,
  why a block rule for "all others" is wrong, logging, which ports to close between
  workplaces.
- macOS: `socketfilterfw` first and what it cannot do; pf on macOS only as a note.
- pf is not pf: OpenBSD, FreeBSD (base of OPNsense) and macOS compared.
- The same tasks for all systems in one table.

## Outline
- 13.1 Zwei Schreibtische weiter
- 13.2 Dieselbe Aufgabe für alle
- 13.3 Linux
  - Der einfache Weg: ufw
  - Der Weg mit Zonen: firewalld
  - Der direkte Weg: nft
- 13.4 Windows
  - Profile
  - Die Aufgabe lösen
  - Protokoll
  - Was auf jedem Windows-Arbeitsplatz lohnt
- 13.5 macOS
  - Die Application Firewall
  - pf auf macOS
- 13.6 pf ist nicht gleich pf
- 13.7 Dieselben Aufgaben im Vergleich
- 13.8 Übung: Die Firewall auf dem Rechner
- 13.9 Zusammenfassung

## Figures
- `netz-und-host.svg` (Abbildung 13.1): Die Netzfirewall sieht nur Verkehr
  zwischen den Zonen, die Host-Firewalls schützen innerhalb der Zone. Caption:
  „Zwischen zwei Rechnern im selben Netz steht keine Netzfirewall. Dort zählt
  nur die Firewall auf dem Rechner.“

## Exercise
nftables on `gast`, tested from two zones; check the own computer; predict rule
order; the diagonal of the matrix.

Parts as printed: Teil A: Linux (30 Minuten); Teil B: Dein Arbeitsrechner (20 Minuten); Teil C: Reihenfolge (15 Minuten); Teil D: Die Lücke in der Diagonale (15 Minuten).

## Take care
Run Windows and macOS commands on real systems or mark them. State that the effect was not measured from a second machine if it was not.

## New terms
Host-Firewall (host-based firewall), nftables (nftables), Profil (firewall
profile), Laterale Bewegung (lateral movement).

## Sources of the first edition
Open each one again and check whether there is a newer version.

- Microsoft: Windows Firewall rules, <https://learn.microsoft.com/windows/security/operating-system-security/network-security/windows-firewall/rules>
- Apple Community: Protokollschalter von socketfilterfw unter macOS 26, <https://discussions.apple.com/thread/256159586>
- Apple: TN3165, Packet Filter is not API, <https://developer.apple.com/documentation/technotes/tn3165-packet-filter-is-not-api>
- Apple Developer Forums: PF rules issue on macOS 15, <https://developer.apple.com/forums/thread/776914>
- Microsoft: New-NetFirewallRule, <https://learn.microsoft.com/en-us/powershell/module/netsecurity/new-netfirewallrule>
- FreeBSD 15.0 Release Notes, <https://www.freebsd.org/releases/15.0R/relnotes/>
