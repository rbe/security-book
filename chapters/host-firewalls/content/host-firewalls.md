# The Firewall on Every Computer

**Learning goal:** After this chapter you can block incoming traffic on Linux and Windows, create an exception for a single device and prove both, and you know what the firewall of macOS can and cannot do.

**Prerequisites:** Chapters @network-and-command-line and @nmap. For the exercise you need your own computer and a second device in the same network.

> **Tested with:** The commands for Windows ran in December 2026 on Windows 11 (25H2) and Windows Server 2025, those for macOS on macOS 26. The effect of the rules on Windows was not measured from a second computer. The rules for `ping` and for the Windows workplaces were compared with Microsoft's documentation and have not run yet.

## Two desks away

Since yesterday, malware has been running on a computer in the planning office. The router does its duty: nobody gets in from outside, and the guest network is separate. So the program looks around in its own network. There are eleven other workplaces, all with the same file share, all with the same local administrator password. By the evening, twelve computers are infected. Not a single packet of all this went through the firewall in the router.

What stays in the same network goes directly from computer to computer. You saw that in the routing table in chapter @network-and-command-line. When an attacker moves from computer to computer on the inside, that is called **lateral movement**.

What helps against it is a **host-based firewall**, a packet filter on every single computer. Every common operating system comes with one.

![The firewall in the router sees only traffic between the networks, the host-based firewalls protect within the office network](../images/network-and-host.svg)

*Figure: Between two computers in the same network, there is no network firewall. There, only the firewall on the computer counts.*

The firewall in the router, in more general terms the **network firewall**, and the host-based firewall do not replace each other:

| | Network firewall | Host-based firewall |
|---|---|---|
| Protects | Networks from each other | One computer from all the others |
| Knows | Addresses and ports | The program as well |
| After a break-in on the computer | Still works | Can be switched off by the attacker |
| On the road in a hotel | Is missing | Travels with you |

## The same task for all

So that you can compare, we solve the same task on every system:

> Everything incoming is blocked. Only SSH (TCP 22) is allowed, and only from Jonas's computer, `192.168.10.20`. Everything outgoing is allowed. `ping` is answered.

The proof is always the same: from Jonas's computer, port 22 is open, from Mira's it is filtered.

One difference regularly leads to mistakes, so it comes first. What happens if several rules match?

| System | What decides |
|---|---|
| `ufw` on Linux | the **first** matching rule |
| Windows firewall | **blocking** wins over allowing, no matter what the order is [1] |
| macOS | the setting for the *program*, the firewall does not know addresses and ports |

Whoever carries a set of rules over from one system to another without thinking builds in holes.

> **Careful:** If you are working on a computer remotely, you can lock yourself out with a single rule. Leave the old connection open, test in a *new* one, and do this only if you can walk over there if need be.

## Linux

The packet filter is in the Linux kernel. To operate it, the program `ufw` (uncomplicated firewall) is enough. It is there on Ubuntu and quickly installed on Debian:

```console {on="Debian 13, ufw"}
# ufw default deny incoming
# ufw default allow outgoing
# ufw allow from 192.168.10.20 to any port 22 proto tcp
# ufw enable
# ufw status verbose
```

The order is deliberate: first the exception for SSH, then switch it on. `ufw status numbered` numbers the rules, `ufw delete 2` removes the second. With its default settings, a system with `ufw` answers `ping`.

In our copy of the office network, this gave exactly the planned result, measured with `nmap -Pn -p 22,445`:

| From | Port 22 | Port 445 |
|---|---|---|
| Jonas (192.168.10.20) | open | filtered |
| Mira (192.168.10.21) | filtered | filtered |
| Guest network | filtered | filtered |

So the file share at port 445 is blocked for *everybody*. On a workplace, that is right. On the office server, it would need a permission of its own for the whole office network: `ufw allow from 192.168.10.0/24 to any port 445 proto tcp`.

Fedora and Red Hat use `firewalld` instead, and on servers the rules are often written directly for `nftables`. Section @the-host-firewall-on-servers shows both. Decide on *one* tool per computer. Two at the same time lead to rules that nobody can follow any more.

## Windows

The Windows firewall has been switched on by default for a long time and blocks incoming connections for which there is no rule. The problem is rarely the default setting, but the long list of exceptions that builds up over the years.

### Profiles

Windows distinguishes between three **firewall profiles**: *Domain*, *Private* and *Public*. Different rules apply depending on how a network is classified. Almost everybody has answered the question whether their PC should be discoverable in this network without knowing that they were choosing the profile.

```console {on="Windows 11"}
PS> Get-NetConnectionProfile
PS> Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction, LogBlocked
```

If `DefaultInboundAction` has the value `NotConfigured`, nothing has been specified. Then the default applies, and it blocks.

### Solving the task

```console {on="Windows 11"}
PS> Set-NetFirewallProfile -All -Enabled True -DefaultInboundAction Block -DefaultOutboundAction Allow
PS> New-NetFirewallRule -DisplayName "SSH from Jonas" -Direction Inbound `
      -Protocol TCP -LocalPort 22 -RemoteAddress 192.168.10.20 -Action Allow
PS> New-NetFirewallRule -DisplayName "Ping" -Direction Inbound `
      -Protocol ICMPv4 -IcmpType 8 -Action Allow
PS> New-NetFirewallRule -DisplayName "Ping, IPv6" -Direction Inbound `
      -Protocol ICMPv6 -IcmpType 128 -Action Allow
```

The last two rules answer `ping`. Without them, Windows mostly stays silent. The numbers 8 and 128 stand for the question of `ping` in IPv4 and IPv6. Microsoft's documentation explains the parameters [2]. If the installed SSH service creates a wider rule of its own, the new one has no effect: the old one still allows SSH for everybody. So look for existing permissions for the same port:

```console {on="Windows 11"}
PS> Get-NetFirewallRule -Direction Inbound -Action Allow -Enabled True |
      Where-Object { ($_ | Get-NetFirewallPortFilter).LocalPort -contains '22' } |
      Select-Object DisplayName, Profile
PS> Disable-NetFirewallRule -DisplayName "NAME OF THE OLD RULE"
```

The reflex to create an additional *blocking rule* for "everybody else" instead leads you astray. Blocking always wins, so Jonas would be locked out too.

### Log

```console {on="Windows 11"}
PS> Set-NetFirewallProfile -All -LogBlocked True
```

The file is usually `%SystemRoot%\System32\LogFiles\Firewall\pfirewall.log`.

### What pays off on every Windows workplace

Workplaces almost never have to reach each other directly. If you block the ports for the file share (SMB, 445), remote control (Remote Desktop, 3389) and remote management (WinRM, 5985 and 5986) *between* them, you take the most important paths away from the attacker in section @two-desks-away. They stay allowed only from the computer that looks after the others, in our office Jonas's. Port 139 belongs to the list too, because the file share can also be reached there.

A blocking rule does not help, because it would lock Jonas out as well. Instead you narrow the exceptions that exist. Windows brings them along, and their names depend on the language of the system. So the first two commands search by port, for UDP too, because Remote Desktop uses 3389 in both ways:

```console {on="Windows 11"}
PS> $ports = '139', '445', '3389', '5985', '5986'
PS> $doors = Get-NetFirewallPortFilter -Protocol TCP, UDP |
      Where-Object { $_.LocalPort | Where-Object { $_ -in $ports } } |
      Get-NetFirewallRule | Where-Object { $_.Direction -eq 'Inbound' -and $_.Action -eq 'Allow' }
PS> $doors | Select-Object DisplayName, Enabled, Profile
PS> $doors | Set-NetFirewallRule -RemoteAddress 192.168.10.20
```

The third command shows what was found, and the fourth lets only Jonas's computer in [3]. The rules that are switched off are narrowed too. If somebody turns on Remote Desktop later, it should open only for Jonas. Scan again when that happens. A program with an exception for *all* ports is not in this list. Only the proof finds it.

If a workplace shares its own printer or folder with others, that ends here. Such things belong on the office server. Jonas's computer needs a fixed address, which you set in the router.

**The proof** comes from outside. `ADDRESS` is a third workplace. Scan it once from Jonas's computer and once from Mira's:

```console {on="Windows 11, nmap"}
PS> nmap -Pn -p 139,445,3389,5985,5986 ADDRESS
```

| From | Expectation |
|---|---|
| Mira (192.168.10.21) | all five `filtered` |
| Jonas (192.168.10.20) | 445 `open`, and every other service that is switched on |

Jonas's row is the counter-check. If 445 is `filtered` there too, the file share is not running on this workplace, or its address is wrong. Then Mira's result proves nothing. If no folder was ever shared there, switch on file and printer sharing in the network settings for the length of the test, and switch it off again afterwards. Repeat the scan after a large Windows update and whenever somebody has changed the sharing settings.

In a domain, the jointly managed group of Windows computers from chapter @central-login, you distribute this centrally with a **Group Policy**.

On the internet you will often still find the older command `netsh advfirewall`. It still works:

```console {on="Windows 11"}
PS> netsh advfirewall firewall add rule name="SSH from Jonas" dir=in action=allow protocol=TCP localport=22 remoteip=192.168.10.20
```

## macOS

The **Application Firewall** of macOS decides by *programs*, not by ports and addresses, and only for incoming connections. In the system settings it is called "Firewall". On the command line, you operate it with `socketfilterfw`:

```console {on="macOS 26"}
# FW=/usr/libexec/ApplicationFirewall/socketfilterfw
# $FW --setglobalstate on
# $FW --setstealthmode on
# $FW --getglobalstate
# $FW --listapps
```

*Stealth mode* leaves unrequested messages unanswered. With `--blockapp PATH` you block a single program. If it is not in the list from `--listapps`, you add it first with `--add PATH`. Otherwise the command has no effect and does not report an error either. `--setblockall on` blocks everything except the most necessary services.

This does *not* solve our sample task: the Application Firewall cannot express "only from `192.168.10.20`". For a laptop, it is the right choice all the same. macOS contains a second packet filter, pf, for special cases (section @pf-is-not-always-the-same-pf). In addition, switch off everything you do not need under "Sharing".

The options change between versions. For example, newer versions no longer have the switches for the log [4], and neither does macOS 26. `$FW -h` shows what your version knows.

Whoever looks after several Macs distributes the setting with a device management system (mobile device management, MDM).

## The same tasks compared

| Task | Linux (`ufw`) | Windows | macOS |
|---|---|---|---|
| Is it on? | `ufw status verbose` | `Get-NetFirewallProfile` | `$FW --getglobalstate` |
| Show exceptions | `ufw status numbered` | `Get-NetFirewallRule` | `$FW --listapps` |
| Remove an exception | `ufw delete NUMBER` | `Disable-NetFirewallRule` | `$FW --remove PATH` |
| Narrow an exception to one sender | delete it and write it anew with `from` | `Set-NetFirewallRule -RemoteAddress` | – |
| Look at what was blocked | `journalctl -k` | `pfirewall.log` | – |
| Save the rules | Copy the folder `/etc/ufw` | `netsh advfirewall export FILE` | – |

## Exercise: The firewall on your computer

**Part A: Taking stock (20 minutes).** Check the firewall of your own system: Is it on? Which exceptions are there? Delete at least one whose purpose you do not know. Write down beforehand what it was called, so that you can bring it back.

**Part B: Your own door (30 minutes).** Open a door at port 8000, as in the exercise of chapter @network-and-command-line. Call it up from your phone or a second computer, once with the block switched on and once with an exception only for this device. Write down the result beforehand:

| No. | State | Attempt from the second device | Expectation |
|---|---|---|---|
| 1 | Block on, no exception | `http://ADDRESS:8000` | nothing arrives |
| 2 | Exception for the second device | the same | the request appears in the window with `nc` |
| 3 | Exception for a *different* address | the same | nothing arrives |

Attempt 2 is the counter-check. On macOS, you replace the exception by address with allowing and blocking the program, and attempt 3 does not apply. At the end, delete all the rules of the exercise.

**Part C: Who has to reach whom? (15 minutes).** Take your inventory and draw a table: on the left all devices in the office network, at the top the same ones again. Enter who *really* has to reach whom. Which exceptions on the computers follow from that? If there are Windows workplaces, narrow their exceptions as in section @windows and scan one of them from two others.

<details>
<summary>Hints</summary>

**Part B:** On Linux, the exception is `ufw allow from ADDRESS to any port 8000 proto tcp`, on Windows a rule as in section @windows with `-LocalPort 8000`. If something arrives in attempt 1 all the same, check on Windows whether PowerShell already has an exception of its own. It is created when you answer the firewall's question with "Allow", and it holds for all senders. If attempt 2 stays silent, check the phone's address: some devices change it from network to network.

**Part C:** Between workplaces, the table mostly stays empty. What is filled in are the columns for printers and servers and the row of the computer that looks after the others.

</details>

### How to check your solution

- All three attempts in part B were measured, not just configured.
- After a restart, the rules still apply.
- From an ordinary workplace, the ports for sharing and remote control of another one are `filtered`, and from the computer that looks after them at least one is `open`.
- For every system, you can say who wins if several rules match.
- No exception is left over from the exercise.

## Summary

- Within a network, the firewall in the router has no effect. There, only the host-based firewall protects you.
- Workplaces almost never have to reach each other. Blocking this slows lateral movement down.
- Linux: the first matching rule decides, and there is only one tool per computer.
- Windows: blocking always wins. Look for old, wide permissions and switch them off, or narrow them to one sender.
- macOS: the firewall decides by programs, not by addresses.
- What counts is what has been measured from a second device.

### Review questions

1. An attacker has administrator rights on a computer. What use is its own host-based firewall now, and what use are those of the neighbors?
2. On Windows there is a rule "allow SSH from Jonas" and one "block SSH for everybody". Which one applies?
3. Your laptop is in a hotel's Wi-Fi. Which profile should Windows use there, and why?
4. You check your new block with `nmap 127.0.0.1` on the computer itself and find port 8000 open. Does the block have no effect?

<details>
<summary>Answers</summary>

1. The attacker can switch its own off. Those of the neighbors still work and prevent the attacker from spreading from there.
2. Blocked, for Jonas too. Explicit blocking takes precedence.
3. *Public*. It has the fewest exceptions. In a hotel, strangers are in the same network, and there is no network firewall in between.
4. This does not tell you. Traffic to your own computer goes over loopback, and host-based firewalls let that through. You have to measure from another device.

</details>

### New terms

host-based firewall, firewall profile, Group Policy, lateral movement. Short explanations are in the glossary (chapter @glossary).

### What comes next

In the office, every computer now also protects itself from its neighbor. What else it needs, namely updates, narrow rights and rules for phones, is in chapter @workplaces. If you want to separate the networks themselves with a firewall of your own, the way there begins in part @part-3.

## Sources {-}

1. Microsoft: Windows Firewall rules, <https://learn.microsoft.com/windows/security/operating-system-security/network-security/windows-firewall/rules>
2. Microsoft: New-NetFirewallRule, <https://learn.microsoft.com/en-us/powershell/module/netsecurity/new-netfirewallrule>
3. Microsoft: Set-NetFirewallRule, <https://learn.microsoft.com/en-us/powershell/module/netsecurity/set-netfirewallrule>, and Get-NetFirewallPortFilter, <https://learn.microsoft.com/en-us/powershell/module/netsecurity/get-netfirewallportfilter>
4. Apple Community: log switches of socketfilterfw on macOS 26, <https://discussions.apple.com/thread/256159586>
