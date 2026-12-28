# Die Firewall auf jedem Rechner

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du auf Linux und Windows eingehenden Verkehr
  sperren, eine Ausnahme für ein einzelnes Gerät anlegen und beides nachweisen, und du weißt,
  was die Firewall von macOS kann und was nicht.
- **Prerequisites:** Kapitel @network-and-command-line und @nmap. Für die Übung brauchst du
  deinen eigenen Rechner und ein zweites Gerät im selben Netz.

## Opening scene
Malware runs on one office computer. The router does its duty: nobody comes in from outside, and
the guest network is separate. So the program looks around in its own network. By evening twelve
computers are infected, and no packet went through the firewall.

## Outline and content
- Zwei Schreibtische weiter
- Dieselbe Aufgabe für alle
  SSH only from Jonas's computer, everything else incoming blocked. Note how each system decides
  which rule wins.
- Linux
  `ufw` only, with the measured result from three places. nftables and firewalld are in section
  @the-host-firewall-on-servers.
- Windows
  - Profile
  - Die Aufgabe lösen
    `New-NetFirewallRule`, finding wider rules that already exist, why a block rule for "all
    others" is wrong.
  - Protokoll
  - Was auf jedem Windows-Arbeitsplatz lohnt
    Which ports to close between workplaces.
- macOS
  `socketfilterfw`, and what it cannot do. `--blockapp` has no effect and gives no error when
  the program is not in the list yet. pf is in section @pf-is-not-always-the-same-pf.
- Dieselben Aufgaben im Vergleich
  One table for the three systems.
- Übung: Die Firewall auf deinem Rechner

## Figures
- `network-and-host.svg`: Die Firewall im Router sieht nur Verkehr zwischen den Netzen, die
  Host-Firewalls schützen innerhalb des Büronetzes. Caption: „Zwischen zwei Rechnern im selben
  Netz steht keine Netzfirewall. Dort zählt nur die Firewall auf dem Rechner.“

## Exercise
Works without the lab: the port from chapter @network-and-command-line, tested from a second
device with and without an exception.

- Teil A: Bestandsaufnahme (20 Minuten)
- Teil B: Die eigene Tür (30 Minuten)
- Teil C: Wer muss wen erreichen? (15 Minuten)

## Take care
Run Windows and macOS commands on real systems or mark them. State that the effect was not
measured from a second machine if it was not.

## Tests
- `debian.sh`: ufw as printed, measured from three places, and the three attempts of the exercise.
  Not covered: Windows and macOS (own files), a restart.
- `windows.ps1`: the commands for the Windows firewall and what they set. Not covered: the effect of
  the rules, measured from a second computer.
- `macos.sh`: the commands of the Application Firewall, and that blocking a program that is not in
  the list has no effect and reports no error. Not covered: the effect, measured from a second
  computer.

## New terms
Host-Firewall (host-based firewall), Profil (firewall profile), Gruppenrichtlinie (Group
Policy), Laterale Bewegung (lateral movement).

## Sources
- Microsoft: Windows Firewall rules, <https://learn.microsoft.com/windows/security/operating-system-security/network-security/windows-firewall/rules>
- Microsoft: New-NetFirewallRule, <https://learn.microsoft.com/en-us/powershell/module/netsecurity/new-netfirewallrule>
- Apple Community: Protokollschalter von socketfilterfw unter macOS 26, <https://discussions.apple.com/thread/256159586>
