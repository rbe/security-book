# What Is in My Network? Taking Stock with nmap

**Learning goal:** After this chapter you can scan your own network, build an inventory from the result, and interpret every port state that nmap reports.

**Prerequisites:** Chapters @permission and @network-and-command-line. You scan only what belongs to you or what you have written permission for. So keep the device list and the permission to test from chapter @permission at hand.

> **Tested with:** The outputs shown come from a copy of the office network with nmap 7.95 on Debian 13, December 2026, those over IPv6 from the same network rebuilt in a virtual machine. They are shortened.

## How many devices do you have?

The planning office's insurance company wants to know how many devices are in the network, and Jonas is to answer. Twelve computers, one server, two printers, the router: sixteen, he writes. To be on the safe side, he scans the office network, this time only their own and with the boss's consent. Thirty-one devices answer.

Among them are phones, a television in the meeting room, the climate control, a forgotten Wi-Fi repeater and a camera that the previous tenant left hanging. Each of them is a small computer with software that nobody updates.

You cannot protect what you do not know about. So an **asset inventory** is the starting point of almost every security concept. The tool for it is called **nmap**. It sends packets to many addresses and ports and concludes from the answers who is there and what is running there.

nmap does not come with the system. You install it on the computer *from which* you search:

| System | Installation |
|---|---|
| Debian, Ubuntu | `sudo apt install nmap` |
| macOS with Homebrew | `brew install nmap` |
| Windows | the program from <https://nmap.org>. In December 2026, `winget` knew only the old version 7.80 |
| OpenBSD | `pkg_add nmap` |

If a command in this chapter starts with a `#`, it needs administrator rights. On Windows, you open PowerShell as administrator for that.

## What a port scan does

A **port scan** queries many ports of a computer one after the other. You know the principle from chapter @network-and-command-line. A connection request can end in three ways. nmap turns them into **port states**:

![Request and answer in the states open, closed and filtered](../images/port-states.svg)

*Figure: nmap sees only the answer. The state is a conclusion.*

| State | Observation | Meaning |
|---|---|---|
| **open** | SYN-ACK | A program accepts connections |
| **closed** | RST | The computer can be reached, but there is no program at this port |
| **filtered** | No answer, or an error message from somewhere on the way | Something prevents nmap from reaching the port |
| **open\|filtered** | No answer with UDP | Cannot be told apart |

Two more states, `unfiltered` and `closed|filtered`, appear only with special kinds of scans [1].

Two points are often misunderstood:

**The states describe the view from here and now.** The same port can be open from your desk and filtered from the guest Wi-Fi. With every scan, write down *where* it came from.

**"Closed" is not protection, it is chance.** Nobody is listening *at the moment*. If somebody starts a program at this port tomorrow, it is open. With "filtered", somebody is standing in front of it. You need this difference in chapter @host-firewalls to prove that your firewall works.

## Step one: who is there?

**Host discovery** looks for computers without checking any ports:

```console {on="Debian 13, nmap"}
# nmap -sn 192.168.10.0/24
Nmap scan report for 192.168.10.1
Host is up (0.000066s latency).
MAC Address: 3C:37:12:5A:0E:91 (AVM Audiovisuelles Marketing und Computersysteme GmbH)
Nmap scan report for 192.168.10.10
Host is up (0.0000080s latency).
MAC Address: 18:66:DA:7C:19:D4 (Dell)
Nmap scan report for 192.168.10.50
Host is up (0.000029s latency).
MAC Address: 00:1B:A9:C4:02:6F (Brother industries)
...
Nmap done: 256 IP addresses (5 hosts up) scanned in 28.01 seconds
```

You know which network to enter from question 1 in chapter @network-and-command-line: your own address, with a zero at the end and `/24` after it, if your network is the same size as this one.

In the line `MAC Address`, the brackets show the maker to whom this hardware address has been assigned. That is often the best clue to what the device is: a maker of printers rarely sells cameras. The first one here, AVM, makes the FRITZ!Box, a router that is very common in Germany. Phones and tablets, however, often report with a random address that does not match any maker. They do that so that they cannot be recognized again.

In your own network, nmap asks for the hardware addresses (ARP) to do this. Practically every device answers that, even if it ignores `ping`. It does not work across routers. There, nmap sends several kinds of requests and relies on one of them being answered.

Some computers answer none of them and seem to be switched off. With `-Pn` you skip the discovery and treat all addresses as present. That takes a long time for whole networks, but it helps with one particular target behind a firewall.

If you only want to see beforehand *which* addresses would be affected, use `-sL`. This call lists the targets without sending them anything. It is the best insurance against typing errors:

```console {on="Debian 13, nmap"}
$ nmap -sL -n 192.168.10.0/28
```

## Step two: which doors are there?

```console {on="Debian 13, nmap"}
# nmap -sS --reason -p 22,80,443,445 192.168.10.10
PORT    STATE  SERVICE      REASON
22/tcp  open   ssh          syn-ack ttl 64
80/tcp  closed http         reset ttl 64
443/tcp closed https        reset ttl 64
445/tcp open   microsoft-ds syn-ack ttl 64
```

Get used to `--reason`. The last column names the observation from which nmap derives the state: `syn-ack` for open, `reset` for closed. That way you can follow how the result came about.

At this point, the column *SERVICE* is only a guess. nmap looks the port number up in a list.

### Kinds of scans

| Option | Name | What happens | Rights |
|---|---|---|---|
| `-sS` | **SYN scan** | Sends a request and breaks off after the answer, the connection is never completed | Administrator |
| `-sT` | Connect scan | Sets up the connection completely | Ordinary user |
| `-sU` | UDP scan | Sends UDP packets | Administrator |

The SYN scan is fast and the default for administrators [2]. Without administrator rights, nmap switches to the connect scan by itself. That one is more likely to leave entries in the logs of the target, because a real connection is made.

### Which ports?

If you do not say anything, nmap checks the 1000 most common TCP ports. That is enough for an overview, but it misses services on unusual numbers. The database at port 5432 is found, a service at port 48123 is not.

| Option | Meaning |
|---|---|
| `-F` | Only the 100 most common ports |
| `-p 22,443` | Only these |
| `-p 1-1024` | A range |
| `-p-` | All 65535 |
| `--top-ports 200` | The 200 most common |

You find more options in the summary in the manual [3]. Check important computers with `-p-` at least once. That is exactly where the forgotten services hide.

### The difficult case of UDP

With UDP, silence means almost nothing. Open services often answer only a question that they understand, and a firewall is silent too:

```console {on="Debian 13, nmap"}
# nmap -sU --reason -p 53,161 192.168.10.10
PORT    STATE  SERVICE REASON
53/udp  closed domain  port-unreach ttl 64
161/udp closed snmp    port-unreach ttl 64
```

Here it was clear, because the computer explicitly reported that the ports cannot be reached. If that message does not come, you see `open|filtered`. UDP scans also take a long time, because many systems send only a limited number of such messages. Limit yourself to a few important ports, such as 53 (DNS), 123 (time, NTP), 161 (managing network devices, SNMP) and 1194 or 51820 (VPN).

## Step three: what is behind them?

**Version detection** talks to the service and compares its answers with a database:

```console {on="Debian 13, nmap"}
# nmap -sV -p 22,445,5432 192.168.10.10
PORT     STATE SERVICE     VERSION
22/tcp   open  ssh         OpenSSH 10.0p2 Debian 7+deb13u4 (protocol 2.0)
445/tcp  open  netbios-ssn Samba smbd 4
5432/tcp open  postgresql  PostgreSQL DB 9.6.0 or later
```

"Something at port 22" has become a particular program in a particular version. With the other two, nmap knows the program, but the version only roughly. And there it is again at port 5432, the intern's database. With information like this, you search for known vulnerabilities. Chapter @vulnerabilities shows how that works.

Do not trust the version blindly. Linux distributions often carry fixes over into older versions without changing the main number. So an OpenSSH 10.0 with the addition `7+deb13u4` can contain fixes that, going by the number 10.0, should be missing.

With `-O`, nmap also tries to recognize the operating system (**OS detection**). The result is an estimate, and with devices behind a firewall it is often wrong.

## Step four: a closer look with scripts

nmap comes with about 600 small programs that ask specific questions. Together they are called the **Nmap Scripting Engine** (NSE). `-sC` runs a standard selection, with `--script` you choose yourself:

```console {on="Debian 13, nmap"}
# nmap --script smb-protocols -p 445 192.168.10.10
445/tcp open  microsoft-ds

Host script results:
| smb-protocols:
|   dialects:
|     2:0:2
|     2:1:0
|     3:0:0
|     3:0:2
|_    3:1:1
```

The question was which versions of the protocol the file share still speaks. If the list contained `NT LM 0.12`, the obsolete version 1 would still be switched on and should be switched off.

In your own network, these scripts are useful, for example:

| Script | Question |
|---|---|
| `ssl-cert` | Which certificates expire soon? |
| `ssl-enum-ciphers` | Which TLS versions and methods are still allowed? |
| `ssh2-enum-algos` | Which methods does the SSH server offer? |
| `http-title` | Which web interfaces are there? |
| `smb-protocols` | Does the file share still speak obsolete versions? |

The scripts are divided into categories. `default` and `safe` are harmless. Be careful with `intrusive`, `brute`, `dos` and `exploit`: they can disturb services, lock accounts or exploit vulnerabilities. Look at a script you do not know beforehand:

```console {on="Debian 13, nmap"}
$ nmap --script-help ssl-enum-ciphers
```

## The second address: IPv6

All scans so far used IPv4. Most devices also have an IPv6 address, and a firewall that knows only IPv4 leaves this second way open. With `-6`, nmap checks it. All kinds of scans from this chapter work the same way [5].

Searching the whole network does not work any more. An IPv4 network with `/24` has 256 addresses. An ordinary IPv6 network with `/64` has 2⁶⁴, and at a million addresses per second a sweep would take more than 500,000 years. It would find only what happens to have a low number. So you need the addresses first. Take them from two places:

- **the device list** of your router, which mostly shows both addresses
- **the neighbor table** of your computer. It knows whoever has talked to you just now. The address `ff02::1` means "everybody in this network", so ask it first:

```console {on="Debian 13"}
$ ping -c 2 ff02::1%ens18
$ ip -6 neigh
fe80::3e37:12ff:fe5a:e91 dev ens18 lladdr 3c:37:12:5a:0e:91 DELAY
fe80::1a66:daff:fe7c:19d4 dev ens18 lladdr 18:66:da:7c:19:d4 DELAY
fe80::21b:a9ff:fec4:26f dev ens18 lladdr 00:1b:a9:c4:02:6f DELAY
```

The hardware addresses after `lladdr` tell you who is who: router, server and printer from the first step. After the `%` stands your network card, because addresses with `fe80::` are valid only behind it. You can scan them in the same way: `nmap -6 -F fe80::1a66:daff:fe7c:19d4%ens18`. Windows computers mostly do not answer this question. For them, use the device list, or look on the computer itself with question 1 from section @four-questions-four-systems.

Then compare both ways to the same computer. `2001:db8:10::10` stands for the global address of the office server, from the device list. Here somebody has blocked the file share, but only for IPv4:

```console {on="Debian 13, nmap"}
# nmap --reason -p 22,445 192.168.10.10
PORT    STATE    SERVICE      REASON
22/tcp  open     ssh          syn-ack ttl 64
445/tcp filtered microsoft-ds no-response
# nmap -6 --reason -p 22,445 2001:db8:10::10
PORT    STATE SERVICE      REASON
22/tcp  open  ssh          syn-ack ttl 64
445/tcp open  microsoft-ds syn-ack ttl 64
```

The two results have to be the same. If they are not, a rule is missing for one of the two.

## Being considerate

A scan is harmless for a modern system. But there are devices that react to unusual requests by crashing: old printers, machine controls, medical technology, laboratory devices. That is how the company in chapter @permission lost its printer. The nmap manual calls such crashes rare but possible, and advises getting permission beforehand [4].

- **Feel your way forward.** First `-sn`, then a few ports, then more, and scripts last.
- **Leave out sensitive devices.** `--exclude 192.168.10.50` skips an address.
- **Slow down.** `-T2` is slower than the default `-T3`. Keep your hands off `-T5`, because it also makes the result less accurate.
- **Announce it.** Whoever looks after the monitoring should know when the scan runs and where it comes from.
- **Be reachable** while the scan is running.

## From the scan to the inventory

A single scan is a snapshot. Repetition makes it valuable. So always save the results:

```console {on="Debian 13, nmap"}
# nmap -sS -sV -oA inventory-2026-12-25 192.168.10.0/24
```

`-oA` writes three files: one for reading (`.nmap`), one for searching (`.gnmap`) and one for programs (`.xml`). You compare two points in time with `ndiff`. On Debian it is in a package of its own:

```console {on="Debian 13, nmap"}
$ ndiff inventory-2026-11-25.xml inventory-2026-12-25.xml
 192.168.10.10, 18:66:DA:7C:19:D4:
-Not shown: 996 closed ports
+Not shown: 997 closed ports
 PORT     STATE SERVICE    VERSION
-5432/tcp open  postgresql PostgreSQL DB 9.6.0 or later
```

Lines with a minus have disappeared, lines with a plus are new. Here Jonas has switched off the old database, and the comparison proves it. Every new device and every new port needs an explanation.

The inventory itself needs only a few columns:

| Address | Device | Version, updates until | Responsible | Services | Needed? | Last checked |
|---|---|---|---|---|---|---|
| `192.168.10.10` | Office server | Debian 13, August 2028 | Jonas | SSH, file share | yes | December 25, 2026 |
| `192.168.10.50` | Printer in the hallway | Firmware of March 2025, *ask the maker* | Mira | Printing, web interface | yes | December 25, 2026 |

Always enter a name under *Responsible*. A device that nobody is responsible for gets no updates. The third column says until when the maker delivers security updates (*end of support* in the makers' lists). After this date, a vulnerability stays open for good. So plan the replacement before it, and put the date in the calendar. The date for Debian comes from its package `distro-info-data`. The previous tenant's camera was taken down the same day.

> **Careful:** To an attacker, an inventory like this is worth its weight in gold. Do not put it on a network drive that everybody can read.

## Exercise: Your network on one sheet

The goal is an inventory of your own network, at home or in the office. Everybody concerned knows about it, and in the office the permission to test has been signed.

**Part A: Estimating and counting (20 minutes).** Write down how many devices you expect. Check with `-sL` that you have the right addresses, then search with `-sn`. How far off were you? Repeat the search in the evening when everybody is at home, or at lunchtime in the office.

**Part B: Finding names (30 minutes).** For every address, find out which device it is and who looks after it. The maker behind the hardware address, the device list in your router's interface and the plug help you: pull it and see who is missing. Do not do that with devices that belong to others or are in use.

**Part C: Counting doors (30 minutes).** Check the devices from part B that your permission covers with `nmap -F`, one after the other. Leave out sensitive ones. Repeat the scan with `-sV` on the two devices with the most open ports. Repeat it with `-6` on one device that has an IPv6 address. Enter everything in the inventory, look up the version and the end of support, and answer the column *Needed?*.

**Part D: Comparing inside and outside (15 minutes).** Scan your own computer from a *second* one. Compare the result with the list from chapter @network-and-command-line that you made *on* the computer. Do they match? If not, why?

<details>
<summary>Hints</summary>

**Part A:** Most people estimate too low. They forget televisions, smart plugs, speakers, the Wi-Fi repeater and visitors' phones. Sleeping devices do not answer, so the second round is worth it. If nmap finds only you and the router, you may be in the guest Wi-Fi, and the separation works.

**Part B:** If there is a device left that nobody knows, block it in the router and wait to see who complains. If nobody does, change the Wi-Fi password.

**Part C:** 80, 443, 515, 631 and 9100 are typical for a printer. On the router, 53 and the web interface are normal. If you find port 23 on a device, the unencrypted Telnet, it should be switched off or the device replaced.

**Part D:** `ss` shows services that listen only on `127.0.0.1`, nmap does not. What `ss` shows and nmap reports as `filtered` is held back by the computer's firewall. The other way round, nmap should show nothing that `ss` does not know. If something like that turns up, somebody else is answering for this address, and you should urgently find out who.

</details>

### How to check your solution

- Every line in the inventory has a responsible person.
- You have noted from which network the scan was made.
- Every device has a version and a date until which it gets updates, or a question to the maker.
- Every open port has a purpose, or a date by which you will clear it up.
- The result file has a date in its name, and the next round is in the calendar.

## Summary

- You can only protect what you know about. An inventory with responsible people is the beginning.
- nmap derives states from answers. `--reason` shows from which one.
- Open means: somebody is listening. Closed means: nobody at the moment. Filtered means: something is standing in front of it.
- There are four steps: hosts, ports, versions, scripts.
- An IPv6 network is too large to search. Take the addresses from the device list or the neighbor table, and scan with `-6`.
- A result holds only for the place from which the scan was made.
- Comparing two scans tells you more than either of them alone.

### Review questions

1. A port is `open` from inside and `filtered` from outside. Is that a contradiction?
2. From a defender's point of view, why is `closed` less reassuring than `filtered`?
3. nmap reports the service `http-proxy` at port 8080. How certain is that?
4. Why do you not search an IPv6 network with `nmap -6 -sn`, and what do you do instead?
5. Your scan of all ports finds an unknown service at port 48123 on a server. What do you do next?

<details>
<summary>Answers</summary>

1. No. That is how it should be if a firewall shields the service from the outside.
2. The port is closed only as long as no program is running there. A filtered port stays out of reach even if somebody starts a service by accident.
3. Without `-sV`, not at all. nmap has only looked up the usual meaning of the port number.
4. It has too many addresses, 2⁶⁴ in an ordinary network. You take the addresses from the router's device list or from the neighbor table and scan them one by one.
5. Find out the program behind it on the server with `ss -tulpn` and ask the five questions from section @needed-or-not. If you cannot find the program there, that is a serious sign of a break-in.

</details>

### New terms

host discovery, port scan, SYN scan, version detection, OS detection, Nmap Scripting Engine, filtered port, asset inventory. Short explanations are in the glossary (chapter @glossary).

### What comes next

You now know what is in your network. Some of the devices are there only because there is one Wi-Fi for everything. In chapter @wifi they get networks of their own, and you check which doors the router leaves open to the outside.

## Sources {-}

1. Nmap Reference Guide, Port Scanning Basics, <https://nmap.org/book/man-port-scanning-basics.html>
2. Nmap Reference Guide, Port Scanning Techniques, <https://nmap.org/book/man-port-scanning-techniques.html>
3. Nmap Reference Guide, Options Summary, <https://nmap.org/book/man-briefoptions.html>
4. Nmap Network Scanning, Legal Issues, <https://nmap.org/book/legal-issues.html>
5. Nmap Reference Guide, Miscellaneous Options, <https://nmap.org/book/man-misc-options.html>. Read in the manual page that belongs to the program.
