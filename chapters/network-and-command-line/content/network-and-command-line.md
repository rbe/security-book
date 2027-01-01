# Network and Command Line

**Learning goal:** After this chapter you can display and judge addresses, routes, open ports and the programs behind them on Linux, Windows, macOS and OpenBSD.

**Prerequisites:** Chapter @permission. You need your own computer, and for the exercise also a phone or a second computer in the same network.

> **Tested with:** The commands from the overview in section @four-questions-four-systems ran in December 2026 (except `ping` on Windows and macOS) on Linux, Windows 11, Windows Server 2025, macOS 26 and OpenBSD 8.0. The commands that remove the exception of the Windows firewall in the exercise ran on Windows 11 and Windows Server 2025. The Linux output shown comes from a replica of the office network and may differ in detail from yours.

## The service nobody ordered

The planning office is getting a new network printer. While he is at it, Jonas checks which programs on the small office server are waiting for connections. He expects two: the file share and the remote access. He finds seven. One of them is a database that a former intern installed for a project. The project ended three years ago, the database is still running, and it accepts connections from the whole network.

Nobody has done anything wrong. It is just that nobody has looked. Looking is exactly what this chapter is about. You do not need special tools for it, because every operating system comes with the necessary commands. What you need is an idea of what the output means.

## How computers talk to each other

### Four layers

A message on the network is packed like a letter in several envelopes. Every envelope answers a different question, and at every stop only the outer one that this stop has to read is opened.

![Four layers from the cable to the application, with protocols and tools](../images/layers.svg)

*Figure: Four layers, their questions, and the tools for examining them.*

| Layer | Question | Example |
|---|---|---|
| **Application** | What is being said? | "Send me the home page" (HTTP, Hypertext Transfer Protocol) |
| **Transport** | To which program? | TCP, port 443 |
| **Internet** | To which computer? | `192.168.10.10` |
| **Link** | To which card in the same network? | The hardware address of the network card, the **MAC address** (media access control) |

When something is not working, ask your way up from the bottom: Is the cable plugged in? Does the computer have an address? Can the other computer be reached? Is a program listening there? Does it give a sensible answer? If you start at the top, you look for the mistake in the web server although the plug has been pulled.

Protective measures, too, work on certain layers. A packet filter like pf reads mainly the internet and transport layers. It sees *that* somebody is talking to port 443, but not *what about*.

### The OSI model with seven layers

In manuals, offers and exams you will meet a finer division. The **OSI model** (Open Systems Interconnection) of the standards organization ISO divides the same distance into seven layers, from 1 at the cable to 7 at the application [3].

![On the left the seven OSI layers, beside them on the right the four layers from figure @layers, with data units and examples](../images/osi-model.svg)

*Figure: The four layers sum up the seven: at the top three become one, at the bottom two become one.*

| No. | Layer | Task | Data unit | Examples |
|---|---|---|---|---|
| 7 | **Application** | Give programs access to the services on the network | Data | HTTP, DNS, SMTP, SSH, web proxy |
| 6 | **Presentation** | Translate, compress and encrypt data so that both sides understand the same thing | Data | Character sets, MIME, JPEG, TLS (see below) |
| 5 | **Session** | Begin, organize and end a conversation between programs | Data | NetBIOS, RPC |
| 4 | **Transport** | Bring data from end to end to the right program, with TCP completely and in the right order | Segment (TCP), datagram (UDP) | TCP, UDP, SCTP |
| 3 | **Network** | Find the way through several networks with logical addresses | Packet | IP, ICMP, OSPF, router |
| 2 | **Data Link** | Bring data from card to card in the same network and detect transmission errors | Frame | Ethernet, Wi-Fi, switch |
| 1 | **Physical** | Transmit bits as electricity, light or radio waves | Bit, symbol | Copper, fiber, radio, hub, repeater |

Detecting transmission errors on layer 2 is not a protection in the sense of this book. It helps against a crackling line, not against an attacker.

On the way down, every message gets one envelope after the other. This is called **encapsulation**. A TCP segment is inside an IP packet, and this is inside an Ethernet frame. The general term for all these units is **PDU** (protocol data unit). The internet standard, too, uses segment, packet and frame in this sense [4]. In everyday life everything is often called a "packet", in this book as well.

You will meet some abbreviations from the table again later, others only in manuals:

| Abbreviation | In full | What it is good for |
|---|---|---|
| SMTP | Simple Mail Transfer Protocol | Passing mail on to the next mail server |
| MIME | Multipurpose Internet Mail Extensions | Stating what a mail or web page contains: text, picture, attachment |
| TLS | Transport Layer Security | Encrypting connections, see chapter @cryptography |
| NetBIOS | Network Basic Input/Output System | Older interface for names and sessions in Windows networks |
| RPC | remote procedure call | Calling a function on another computer |
| SCTP | Stream Control Transmission Protocol | A rarer relative of TCP, mainly in telephone networks |
| ICMP | Internet Control Message Protocol | Messages of the network, for example for `ping` |
| OSPF | Open Shortest Path First | How routers tell each other their routes |

A hub or repeater only refreshes the signal and passes it on to everybody. A switch, on the other hand, reads the destination address in the frame.

The OSI model describes which tasks there are. It is not a building plan for programs. The internet follows the simpler model with four layers [4], and so some protocols do not fit exactly into one OSI slot. TLS, for example, sits between transport and application, and depending on the textbook it is put on layer 5 or 6. Here it is on 6, because encryption is among the tasks there. It is worth arguing about only in an exam.

In everyday life you mainly need the numbers:

- A **layer 2 switch** knows only hardware addresses. A **layer 3 switch** can also route between networks, like a router.
- A **layer 3/4 firewall** decides by address and port, as pf does.
- A **layer 7 firewall** reads what is in the request. With encrypted connections it can do that only if it opens the encryption itself.

If somebody says that the fault is on "layer 8", they mean the human being in front of the screen. It is not in the standard.

This book goes on counting in four layers and names the OSI number where it is commonly used. In chapter @common-attacks you see on which layer which attack begins.

### Addresses and networks

An **IPv4 address** consists of four numbers between 0 and 255. The part after the slash says how many of its bits stand for the network. With `192.168.10.20/24`, the first 24 bits, which are the first three numbers, belong to the network. All addresses from `192.168.10.0` to `192.168.10.255` are in the same network and reach each other directly.

Three ranges are reserved for private networks and are not forwarded on the internet:

| Range | Notation | Typical use |
|---|---|---|
| `10.0.0.0` to `10.255.255.255` | `10.0.0.0/8` | Companies, universities, the lab in part @part-3 |
| `172.16.0.0` to `172.31.255.255` | `172.16.0.0/12` | Companies, containers |
| `192.168.0.0` to `192.168.255.255` | `192.168.0.0/16` | Routers for homes and small offices |

The planning office uses `192.168.10.0/24`. You will meet these addresses again and again in the examples of part @part-2. In your network they are different:

| Address | Device |
|---|---|
| `192.168.10.1` | Router |
| `192.168.10.10` | Office server with the file share |
| `192.168.10.20` | Jonas's computer |
| `192.168.10.21` | Mira's computer |
| `192.168.10.50` | Printer |

The successor of IPv4 is called **IPv6** (Internet Protocol version 6). Its addresses are much longer, for example `2001:db8::10`. For this chapter you have to remember two things. First, most devices today can be reached over IPv4 *and* IPv6. If you secure only one of them, you leave a door open. Second, every device gives itself an address that begins with `fe80::` and is valid only in its own network.

The address `127.0.0.1` (in IPv6 `::1`) is called **loopback**. It always means your own computer. A program that listens only there cannot be reached from outside.

### Routes

When a computer wants to reach somebody outside its own network, it sends the packet to a go-between, the **gateway**. Which one that is can be found in the **routing table**. It mostly contains a default **route** that applies to everything that is not specified more precisely. At home and in a small office, it points to the router. Manuals call this gateway the *default gateway*.

### Ports

Many programs run on one computer at the same time. So that a message arrives at the right one, it carries a **port number** between 0 and 65535. A web server usually waits on port 443, an SSH server (Secure Shell, remote access to the command line) on port 22. One says that the program is **listening** on this port.

The assignment is an agreement, not a must. A web server can also listen on port 2222. So never rely on the number alone.

### TCP and UDP

The two most important transport protocols differ like a phone call and a postcard.

**TCP** (Transmission Control Protocol) first sets up a connection. That happens in three steps, the **TCP handshake**: one side asks (SYN, synchronize), the other confirms and asks back (SYN-ACK), the first one confirms (ACK, acknowledge). After that, TCP makes sure that everything arrives completely and in the right order.

![The TCP handshake in three steps, and the answers with a closed and a filtered port](../images/tcp-handshake.svg)

*Figure: Three ways in which setting up a connection can go. Later, nmap uses them to recognize the state of a port.*

Memorize these three. Everything in this book that has to do with scans and firewalls builds on them:

- **Somebody is listening:** a SYN-ACK comes back.
- **Nobody is listening:** a refusal comes back at once (RST, reset). So the computer is there.
- **A firewall drops the packet:** nothing comes back. The sender waits and tries several times.

**UDP** (User Datagram Protocol) sends single messages without setting up a connection and without confirmation. That is fast, and it is enough for DNS requests, voice or video. But it makes UDP harder to test: if there is no answer, that can mean many things.

### DNS

People remember names, computers need addresses. **DNS** (Domain Name System) translates between the two. When DNS fails, often "the internet is broken", although only the translation is missing. DNS is interesting for security for two reasons: whoever forges the answers leads people to false servers. And whoever reads the requests knows where somebody wants to go, even if the actual connection is encrypted.

## Do not fear the command line

The command line has three advantages that count for this book. Commands can be written down and repeated. They work over a remote connection. And their output can be filtered and compared.

### How to read commands in this book

| Character at the beginning of the line | Meaning |
|---|---|
| `$` | Normal user on Linux, macOS or OpenBSD |
| `#` | Administrator (`root`) on these systems |
| `PS>` | PowerShell on Windows |

You do not type the character itself. Lines without one are output. For commands with `#`, put `sudo` in front on Linux and macOS, and `doas` on OpenBSD. To do that, `doas` needs the file `/etc/doas.conf` once, for example with the line `permit persist :wheel`. There is more about it in section @the-seven-steps. Until then, and on a Debian without `sudo`, you become the administrator with `su -` and the password of `root`. On Windows, open PowerShell "as administrator".

Beside every command and every file it says where they belong: first the computer, for example `web` from the lab in part @part-3, then the operating system, then the program. If there is no computer, the command suits any with this system. `admin/web` means: one part on the one, one part on the other.

### Four tools for every occasion

**Help.** `man ss` opens the manual for `ss`. In PowerShell it is `Get-Help Get-NetTCPConnection`. If that shows only a short version, `Update-Help` as administrator loads the detailed texts. Make it a habit to look up unknown options before you run a command from the internet.

**Passing on.** The vertical bar `|` passes the output of one command on to the next: `ss -tln | grep 443` shows only lines with "443".

**Saving.** `>` writes the output to a file: `ss -tuln > ports.txt`. Careful, an existing file is replaced. `>>` appends.

**Comparing.** `diff old.txt new.txt` shows what has changed. Together with saving, this becomes a simple but effective way to keep watch.

> **Tip:** Do not copy a command that you do not understand into a window with administrator rights. That goes for commands from this book too.

## Four questions, four systems

With every unknown computer, the same questions come up. Only the commands have different names.

### Question 1: Which addresses do I have?

| System | Command |
|---|---|
| Linux | `ip -br addr` |
| Windows | `Get-NetIPAddress` |
| macOS | `ifconfig` |
| OpenBSD | `ifconfig` |

On the office server, a Linux computer, it looks like this:

```console {on="Debian 13"}
$ ip -br addr
lo               UNKNOWN        127.0.0.1/8
ens18            UP             192.168.10.10/24
```

`lo` is the loopback interface, `ens18` the network card. `UP` means turned on. The `UNKNOWN` for `lo` is normal, because loopback has no cable whose state could be given.

If you find more addresses than you expected, look into it. Common harmless reasons are VPN programs and containers. Another reason can be a second network that nobody knew about.

### Question 2: Where do my packets go?

| System | Command |
|---|---|
| Linux | `ip route` |
| Windows | `Get-NetRoute -AddressFamily IPv4` |
| macOS | `netstat -rn -f inet` |
| OpenBSD | `route -n show -inet` |

```console {on="Debian 13"}
$ ip route
default via 192.168.10.1 dev ens18
192.168.10.0/24 dev ens18 proto kernel scope link src 192.168.10.10
```

The first line is the default route: everything unknown goes to `192.168.10.1`, the router. The second says that your own network can be reached directly.

On Linux you can also ask about a particular destination. On Jonas's computer, this gives the following for a neighboring device and for an address on the internet:

```console {on="Debian 13"}
$ ip route get 192.168.10.10
192.168.10.10 dev ens18 src 192.168.10.20 uid 1000
$ ip route get 192.0.2.10
192.0.2.10 via 192.168.10.1 dev ens18 src 192.168.10.20 uid 1000
```

The way to the office server is direct, the way to the internet goes `via` the router. Remember the difference: what goes directly does not pass any firewall in the router. On macOS and OpenBSD, `route -n get 192.0.2.10` does the same.

### Question 3: Who is listening on my computer?

This is the most important of the four questions. Every listening service is a door.

| System | Command |
|---|---|
| Linux | `ss -tulpn` as `root` |
| Windows | `Get-NetTCPConnection -State Listen` |
| macOS | `lsof -nP -iTCP -sTCP:LISTEN` as `root` |
| OpenBSD | `netstat -ln -f inet` and `fstat` |

With `ss`, the letters stand for: `t` TCP, `u` UDP, `l` only listening ones, `p` show the program, `n` numbers instead of names. The office server returns this, shortened by a few lines:

```console {on="Debian 13"}
# ss -tulpn
Netid State  Recv-Q Send-Q Local Address:Port Peer Address:PortProcess
tcp   LISTEN 0      200          0.0.0.0:5432      0.0.0.0:*    users:(("postgres",pid=7313,fd=6))
tcp   LISTEN 0      50           0.0.0.0:445       0.0.0.0:*    users:(("smbd",pid=7304,fd=27))
tcp   LISTEN 0      128          0.0.0.0:22        0.0.0.0:*    users:(("sshd",pid=7301,fd=6))
```

`smbd` is the file share, `sshd` the remote access and `postgres` the intern's database. What matters is the column *Local Address*. It says for whom the door is open:

| Entry | Meaning |
|---|---|
| `127.0.0.1:5432` | Can be reached only from your own computer |
| `192.168.10.10:445` | Can be reached only through this one address |
| `0.0.0.0:22` | Can be reached through all IPv4 addresses of the computer |
| `[::]:22` or `*:22` | Can be reached through all addresses, on most systems including IPv4 |

A database that is used only by a program on the same computer belongs on `127.0.0.1`. If it says `0.0.0.0` there, it is open to the whole network. That was exactly the problem in the planning office.

On Windows, the output shows only the number of the process. With a small extension you also get the name:

```console {on="Windows 11"}
PS> Get-NetTCPConnection -State Listen |
      Select-Object LocalAddress, LocalPort,
        @{n='Program'; e={(Get-Process -Id $_.OwningProcess).ProcessName}} |
      Sort-Object LocalPort
```

The command knows only TCP [1]. For UDP there is `Get-NetUDPEndpoint`.

On OpenBSD, `netstat -ln -f inet` shows the listening ports, but not the program. `fstat` tells you that. It lists all open files and connections with the user and the program [2]:

```console {on="OpenBSD 8.0"}
# fstat | grep internet
```

In the output, look for the port number after the colon.

### Question 4: Who is my computer talking to right now?

| System | Command |
|---|---|
| Linux | `ss -tpn state established` as `root` |
| Windows | `Get-NetTCPConnection -State Established` |
| macOS | `lsof -nP -iTCP -sTCP:ESTABLISHED` as `root` |
| OpenBSD | `netstat -n -f inet` |

On a workstation this list is long, because browsers and programs constantly keep connections open. It gets interesting on servers. A print server that keeps a permanent connection to an unknown address abroad deserves an explanation.

### Everything at a glance

| Task | Linux | Windows | macOS | OpenBSD |
|---|---|---|---|---|
| Addresses | `ip -br addr` | `Get-NetIPAddress` | `ifconfig` | `ifconfig` |
| Routes | `ip route` | `Get-NetRoute` | `netstat -rn` | `route -n show` |
| Listening services | `ss -tulpn` | `Get-NetTCPConnection` | `lsof -i` | `netstat -ln` |
| Can it be reached? | `ping` | `ping` | `ping` | `ping` |
| Check one port | `nc -vz` | `Test-NetConnection` | `nc -vz` | `nc -vz` |
| Look up names | `dig` or `host` | `Resolve-DnsName` | `dig` | `dig` or `host` |
| Trace the route | `tracepath` | `tracert` | `traceroute` | `traceroute` |

## Checking a single port from outside

So far you have looked *on* the computer. Whether a service can really be reached is something you learn only from outside, because there may be a firewall in between.

The program `nc` (netcat) sets up a connection to a port. macOS and OpenBSD come with it. Debian and Ubuntu have two versions with different options. This book uses the one from OpenBSD:

```console {on="Debian 13"}
# apt install netcat-openbsd
```

With `-z` it closes it again at once, `-v` explains the result, `-w` limits the waiting time in seconds. If you try it on a port where nobody is listening, the answer comes immediately:

```console {on="Debian 13"}
$ nc -vz -w 3 192.168.10.10 8080
nc: connect to 192.168.10.10 port 8080 (tcp) failed: Connection refused
```

If a firewall drops the packets on the way, it takes until the waiting time is over:

```console {on="Debian 13"}
$ nc -vz -w 3 192.168.10.10 443
nc: connect to 192.168.10.10 port 443 (tcp) timed out: Operation now in progress
```

*Connection refused* means: the computer can be reached, but nobody lives behind this door. *Timed out* means: somebody has swallowed the request. With these two messages alone, you can narrow down many faults.

On Windows the command is:

```console {on="Windows 11"}
PS> Test-NetConnection 192.168.10.10 -Port 443
```

In the output, look at the line `TcpTestSucceeded`.

## Needed or not?

A list of listening services is only the beginning. Five questions belong to every entry:

1. **Which program is it?** If you do not know the name, look in the manual or in the package manager. On Debian, `dpkg -S bin/sshd` tells you which package a program belongs to. It answers an ordinary user too, who often cannot start such a program.
2. **What is it needed for, and by whom?** "It has always been there" is not an answer.
3. **Does it have to listen on the network?** Often `127.0.0.1` is enough.
4. **Does everybody on the network have to reach it?** If not, that is a case for the firewall.
5. **Who keeps it up to date?** A service that nobody is responsible for is a risk.

If there is no answer left after question 2, turn the service off. Wait a week to see whether anybody complains. Only then remove it.

| System | Stop a service and do not start it anymore |
|---|---|
| Linux with systemd | `systemctl disable --now NAME` |
| Windows | `Stop-Service NAME; Set-Service NAME -StartupType Disabled` |
| macOS | For built-in services the System Settings, section "Sharing" |
| OpenBSD | `rcctl stop NAME; rcctl disable NAME` |

Never do this on a server while you are working through its remote access, without a second way in. Whoever stops `sshd` while signed in over SSH will notice at the latest when they try to connect again.

## Exercise: Taking stock

**Goal:** a rated list of all listening services on your own computer, and a door that you have opened and closed again yourself.

**Step 1: Prediction (5 minutes).** *Before* you look, write down which services you expect on your computer. Then compare with reality.

**Step 2: Your own computer (15 minutes).** Run the command from question 3 and enter every service:

```text
| Port | Protocol | Address | Program | What for? | Needed? | Reachable from where? |
|------|----------|---------|---------|-----------|---------|-----------------------|
|      |          |         |         |           |         |                       |
```

If you look after a server that you may sign in to, repeat it there.

**Step 3: Open a door of your own (15 minutes).** Find out the address of your computer with question 1. Then let `nc` listen on port 8000, on Linux and macOS like this:

```console {on="Linux, macOS"}
$ nc -l 8000
```

On Windows, PowerShell does the job. If the firewall asks, allow access for *private* networks:

```console {on="Windows 11"}
PS> $door = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Any, 8000)
PS> $door.Start()
PS> $door.Pending()
```

`Pending()` answers `True` as soon as somebody is standing at the door. Look for the new door in a second window with the command from question 3. Then, on a phone in the same Wi-Fi, type `http://ADDRESS:8000` in the browser, with the address of your computer. No page appears, because nobody answers. What do you see in the window of `nc`?

**Step 4: The same door, only for you (10 minutes).** Stop `nc` with Ctrl+C and let it listen on loopback only:

```console {on="Linux, macOS"}
$ nc -l 127.0.0.1 8000
```

On Windows, first close with `$door.Stop()` and then replace `Any` with `Loopback`. Write down what you expect. Then try again with the phone, and after that in the browser of the computer itself with `http://127.0.0.1:8000`. Close the door at the end.

If you allowed the access on Windows, the firewall has kept an exception for PowerShell. It holds for every port that PowerShell opens from now on, so delete it. As administrator, look at the exceptions for this program first, and then remove them:

```console {on="Windows 11"}
PS> $program = (Get-Process -Id $PID).Path
PS> $exceptions = Get-NetFirewallApplicationFilter |
      Where-Object Program -eq $program | Get-NetFirewallRule
PS> $exceptions | Select-Object DisplayName, Profile, Action
PS> $exceptions | Remove-NetFirewallRule
```

**Step 5: Decide (10 minutes).** Answer the five questions from section @needed-or-not for the three services that surprised you most.

**Step 6: Keep it.** Save the output with the date in the file name, for example `ports-2026-12-22.txt`. In a month, compare with `diff`, on Windows with `Compare-Object`.

<details>
<summary>Hints</summary>

**Step 3:** The phone introduces itself. Its request appears in the window of `nc`, including the line `GET / HTTP/1.1` and the name of the browser. That is how little it takes to offer a service on the network. If the window stays empty, perhaps the two devices are not in the same network, for example because the phone is in the guest Wi-Fi. Or the firewall of your computer does not let anybody in. That is the subject of chapter @host-firewalls.

**Step 4:** The phone fails, the computer itself gets through. The list now says `127.0.0.1:8000` instead of `0.0.0.0:8000` or `*:8000`. With `nc -vz` from a second computer, the message is *Connection refused*, as if nothing were running there. If you measure only from outside, you do not see such a service.

**Step 5:** On workstations, the surprises are often services for finding devices on the network (mDNS on UDP port 5353), print services (port 631), and shares opened by games or music programs. On Windows, ports 135 and 445 belong to the system. You should not turn them off without thinking, but you can restrict them with the firewall in chapter @host-firewalls.

</details>

### How to check your solution

- Every entry has a program with a name. "Unknown" is allowed, but only with a date by which you will find out.
- For every service you can say whether it listens on all addresses or on loopback only.
- Your prediction from step 1 is beside it.
- Nothing is listening on port 8000 anymore, and on Windows there is no exception for PowerShell left in the firewall.

## Summary

- The network works in layers. Look for faults from the bottom up.
- The OSI model counts seven layers, the internet gets by with four. You will meet the numbers 2, 3, 4 and 7 all the time.
- An address leads to the computer, a port to the program.
- An attempt to connect can go three ways: accepted, refused or no answer.
- On every system you ask the same four questions: addresses, routes, listening services, existing connections.
- `0.0.0.0` means: open to all. `127.0.0.1` means: only for me.
- Listening and being reachable are two different things. Check inside *and* outside.
- A service whose purpose nobody knows is turned off.

### Review questions

1. `nc` reports *Connection refused*. Is the target computer turned on?
2. A database is listening on `127.0.0.1:5432`. Can a colleague access it from the computer next door?
3. Why is it not enough to secure a computer for IPv4 only?
4. You find a service on port 443. Is it certain to be a web server?
5. A dealer offers you a "layer 7 firewall". What does it see that a packet filter does not?

<details>
<summary>Answers</summary>

1. Yes, as a rule. Somebody sent the refusal, mostly the computer itself. But some firewalls refuse on its behalf.
2. No. This address can be reached only from the same computer.
3. Many devices can also be reached over IPv6. A rule that knows only IPv4 has no effect there.
4. No. Which service belongs to which port is only an agreement. How to find out the actual service is shown in chapter @nmap.
5. The content of the request, for example the page that is called up. The packet filter sees only addresses and ports. But with HTTPS, even the layer 7 firewall can look inside only if it opens the encryption itself.

</details>

### New terms

OSI model, encapsulation, PDU, MAC address, gateway, port, protocol, TCP handshake, UDP, listening service, route, DNS, IPv6, loopback. Short explanations are in the glossary (chapter @glossary).

### What comes next

You now know which doors there are. Chapter @cryptography deals with the locks: how encryption works, how to recognize a real server, and why a password alone is rarely enough.

## Sources {-}

1. Microsoft: Get-NetTCPConnection, <https://learn.microsoft.com/en-us/powershell/module/nettcpip/get-nettcpconnection>
2. OpenBSD manual pages netstat(1) and fstat(1), <https://man.openbsd.org/netstat.1>, <https://man.openbsd.org/fstat.1>
3. ITU-T: Recommendation X.200, Information technology, Open Systems Interconnection, Basic Reference Model: The basic model, July 1994, identical with ISO/IEC 7498-1:1994, <https://www.itu.int/ITU-T/recommendations/rec.aspx?rec=2820>
4. IETF: RFC 1122, Requirements for Internet Hosts, Communication Layers, sections 1.1.3 and 1.3.3, October 1989, <https://datatracker.ietf.org/doc/html/rfc1122>

Further reading: OpenBSD FAQ, part 6: Networking, <https://www.openbsd.org/faq/faq6.html>.
