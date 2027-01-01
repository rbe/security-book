# The Firewall on Every Computer

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can block incoming traffic on Linux and Windows,
  create an exception for a single device and prove both, and you know what the firewall of macOS
  can and cannot do.
- **Prerequisites:** Chapters @network-and-command-line and @nmap. For the exercise you need your
  own computer and a second device in the same network.

## Opening scene
Malware runs on one office computer. The router does its duty: nobody comes in from outside, and
the guest network is separate. So the program looks around in its own network. By evening twelve
computers are infected, and no packet went through the firewall.

## Outline and content
- Two desks away
- The same task for all
  SSH only from Jonas's computer, everything else incoming blocked. Note how each system decides
  which rule wins.
- Linux
  `ufw` only, with the measured result from three places. nftables and firewalld are in section
  @the-host-firewall-on-servers.
- Windows
  - Profiles
  - Solving the task
    `New-NetFirewallRule`, two rules for `ping`, finding wider rules that already exist, why a block rule for "all
    others" is wrong.
  - Log
  - What pays off on every Windows workplace
    139, 445, 3389, 5985 and 5986 only from Jonas's computer: find the existing exceptions by port (TCP and UDP, Remote Desktop uses both), because
    their names depend on the language, and narrow them. Proof with nmap from Mira's and Jonas's computer.
- macOS
  `socketfilterfw`, and what it cannot do. `--blockapp` has no effect and gives no error when
  the program is not in the list yet. pf is in section @pf-is-not-always-the-same-pf.
- The same tasks compared
  One table for the three systems.
- Exercise: The firewall on your computer

## Figures
- `network-and-host.svg`: The firewall in the router sees only traffic between the networks, the
  host-based firewalls protect within the office network Caption: "Between two computers in the
  same network, there is no network firewall. There, only the firewall on the computer counts."

## Exercise
Works without the lab: the port from chapter @network-and-command-line, tested from a second
device with and without an exception.

- Part A: Taking stock (20 minutes)
- Part B: Your own door (30 minutes)
- Part C: Who has to reach whom? (15 minutes)

## Take care
Run Windows and macOS commands on real systems or mark them. State that the effect was not
measured from a second machine if it was not.

## Tests
- `debian.sh`: ufw as printed, measured from three places, and the three attempts of the exercise.
  The scan of a workplace, against a Linux computer with the same rule.
  Not covered: Windows and macOS (own files), a restart.
- `windows.ps1`: the commands for the Windows firewall and what they set. Not covered: the effect of
  the rules, measured from a second computer.
- `macos.sh`: the commands of the Application Firewall, and that blocking a program that is not in
  the list has no effect and reports no error. Not covered: the effect, measured from a second
  computer.

## New terms
host-based firewall, firewall profile, Group Policy, lateral movement.

## Sources
- Microsoft: Windows Firewall rules, <https://learn.microsoft.com/windows/security/operating-system-security/network-security/windows-firewall/rules>
- Microsoft: New-NetFirewallRule, <https://learn.microsoft.com/en-us/powershell/module/netsecurity/new-netfirewallrule>
- Microsoft: Set-NetFirewallRule, <https://learn.microsoft.com/en-us/powershell/module/netsecurity/set-netfirewallrule>, and Get-NetFirewallPortFilter, <https://learn.microsoft.com/en-us/powershell/module/netsecurity/get-netfirewallportfilter>
- Apple Community: log switches of socketfilterfw on macOS 26, <https://discussions.apple.com/thread/256159586>
