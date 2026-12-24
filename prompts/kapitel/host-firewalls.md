# Firewalls auf Linux, Windows und macOS

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du auf jedem dieser Systeme per
  Kommandozeile eingehenden Verkehr sperren, eine Ausnahme anlegen und beides nachweisen.
- **Prerequisites:** Kapitel @netzwerk-und-kommandozeile, @firewalls-planen und @pf-einrichten.

## Opening scene
Malware runs on one office computer. The network firewall does its duty between the
zones, so the program looks around inside its own zone. By evening twelve computers are
infected. In the rule matrix the diagonal said "entfällt": that is the gap.

## Outline and content
- Zwei Schreibtische weiter
- Dieselbe Aufgabe für alle
  SSH only from 10.10.10.0/24, everything else incoming blocked. Note how each system
  decides the order of its rules.
- Linux
  - Der einfache Weg: ufw
  - Der Weg mit Zonen: firewalld
  - Der direkte Weg: nft
    One complete file.
- Windows
  - Profile
  - Die Aufgabe lösen
    `New-NetFirewallRule`, finding wider rules that already exist, why a block rule for "all
    others" is wrong.
  - Protokoll
  - Was auf jedem Windows-Arbeitsplatz lohnt
    Which ports to close between workplaces.
- macOS
  - Die Application Firewall
    `socketfilterfw` comes first; what it cannot do. `--blockapp` has no effect and gives no
    error when the program is not in the list yet.
  - pf auf macOS
    Only as a note.
- pf ist nicht gleich pf
  OpenBSD, FreeBSD (base of OPNsense) and macOS compared.
- Dieselben Aufgaben im Vergleich
  One table for all systems.
- Übung: Die Firewall auf dem Rechner

## Figures
- `netz-und-host.svg`: Die Netzfirewall sieht nur Verkehr
  zwischen den Zonen, die Host-Firewalls schützen innerhalb der Zone. Caption:
  „Zwischen zwei Rechnern im selben Netz steht keine Netzfirewall. Dort zählt
  nur die Firewall auf dem Rechner.“

## Exercise
Part A uses nftables on `gast` and tests from two zones. Part C predicts the rule order.
Part D is about the diagonal of the matrix.

- Teil A: Linux (30 Minuten)
- Teil B: Dein Arbeitsrechner (20 Minuten)
- Teil C: Reihenfolge (15 Minuten)
- Teil D: Die Lücke in der Diagonale (15 Minuten)

## Take care
Run Windows and macOS commands on real systems or mark them. State that the effect was not
measured from a second machine if it was not.

## New terms
Host-Firewall (host-based firewall), nftables, Profil (firewall profile), Gruppenrichtlinie (Group Policy), Laterale Bewegung
(lateral movement).

## Sources
- Microsoft: Windows Firewall rules, <https://learn.microsoft.com/windows/security/operating-system-security/network-security/windows-firewall/rules>
- Apple Community: Protokollschalter von socketfilterfw unter macOS 26, <https://discussions.apple.com/thread/256159586>
- Apple: TN3165, Packet Filter is not API, <https://developer.apple.com/documentation/technotes/tn3165-packet-filter-is-not-api>
- Apple Developer Forums: PF rules issue on macOS 15, <https://developer.apple.com/forums/thread/776914>
- Microsoft: New-NetFirewallRule, <https://learn.microsoft.com/en-us/powershell/module/netsecurity/new-netfirewallrule>
- FreeBSD 15.0 Release Notes, <https://www.freebsd.org/releases/15.0R/relnotes/>
