# Network and Command Line

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can display and judge addresses, routes, open ports
  and the programs behind them on Linux, Windows, macOS and OpenBSD.
- **Prerequisites:** Chapter @permission. You need your own computer, and for the exercise also a
  phone or a second computer in the same network.

## Opening scene
Jonas sets up a printer and looks at the small office server. He expects two services
and finds seven, one of them the database of a trainee's project that ended three years
ago.

## Outline and content
- The service nobody ordered
- How computers talk to each other
  Only what the later chapters need.
  - Four layers
  - The OSI model with seven layers
    A table with number, English name (German in brackets), task, data unit and examples.
    Encapsulation and PDU. A second table spells out the abbreviations. How the seven map to the
    four, that the model is no building plan, why TLS fits no layer exactly, and what "Layer 2",
    "Layer 3/4" and "Layer 7" mean on a product. The book keeps counting in four layers.
  - Addresses and networks
    A table with the addresses of the office network 192.168.10.0/24. All chapters of part II
    use it.
  - Routes
    In the office the default route points to the router.
  - Ports
  - TCP and UDP
  - DNS
- Do not fear the command line
  - How to read commands in this book
  - Four tools for every occasion
- Four questions, four systems
  Each question with the command for Linux, Windows, macOS and OpenBSD.
  - Question 1: Which addresses do I have?
  - Question 2: Where do my packets go?
  - Question 3: Who is listening on my computer?
  - Question 4: Who is my computer talking to right now?
  - Everything at a glance
    All of it in one table.
- Checking a single port from outside
  `nc` (on Debian from the package `netcat-openbsd`) and `Test-NetConnection`.
- Needed or not?
  Five questions for each service.
- Exercise: Taking stock

## Figures
- `layers.svg`: Four layers from the cable to the application, with protocols and tools Caption:
  "Four layers, their questions, and the tools for examining them."
- `osi-model.svg`: On the left the seven OSI layers, beside them on the right the four layers from
  figure @layers, with data units and examples Caption: "The four layers sum up the seven: at the
  top three become one, at the bottom two become one."
- `tcp-handshake.svg`: The TCP handshake in three steps, and the answers with a closed and a
  filtered port Caption: "Three ways in which setting up a connection can go. Later, nmap uses
  them to recognize the state of a port."

## Exercise
Works without the lab. The reader opens a port with `nc -l` (PowerShell: a `TcpListener`),
visits it with a phone, and then binds it to loopback only. From outside that looks like a
closed port. On Windows, the exception that the firewall made for PowerShell is deleted at the end.

- Step 1: Prediction (5 minutes)
- Step 2: Your own computer (15 minutes)
- Step 3: Open a door of your own (15 minutes)
- Step 4: The same door, only for you (10 minutes)
- Step 5: Decide (10 minutes)
- Step 6: Keep it

## Take care
Explain why a service on 127.0.0.1 is something else than one on 0.0.0.0. Chapters @nmap and @vulnerabilities
build on it.

## Tests
- `debian.sh`: the commands for Linux with the services of the office server, "refused" against
  "timed out", the door on port 8000, also on loopback only. The package of a program, asked by an
  ordinary user. Not covered: Windows and macOS (own files), a phone as the second device.
- `windows.ps1`: the commands for Windows about addresses, routes, ports and programs, and the own
  door on port 8000, and removing the exception for PowerShell. Not covered: ping, a second device, the
  question of the firewall itself.
- `macos.sh`: the commands for macOS about addresses, routes, ports and programs, and the own door.
  Not covered: ping, a second device.

## New terms
OSI model, encapsulation, PDU, MAC address, gateway, port, protocol, TCP handshake, UDP, listening
service, route, DNS, IPv6, loopback.

## Sources
- Microsoft: Get-NetTCPConnection, <https://learn.microsoft.com/en-us/powershell/module/nettcpip/get-nettcpconnection>
- OpenBSD manual pages netstat(1) and fstat(1), <https://man.openbsd.org/netstat.1>, <https://man.openbsd.org/fstat.1>
- ITU-T: Recommendation X.200, Information technology, Open Systems Interconnection, Basic Reference Model: The basic model, July 1994, identical with ISO/IEC 7498-1:1994, <https://www.itu.int/ITU-T/recommendations/rec.aspx?rec=2820>
- IETF: RFC 1122, Requirements for Internet Hosts, Communication Layers, sections 1.1.3 and 1.3.3, October 1989, <https://datatracker.ietf.org/doc/html/rfc1122>

Further reading: OpenBSD FAQ, part 6: Networking, <https://www.openbsd.org/faq/faq6.html>.
