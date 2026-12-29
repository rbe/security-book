"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(860, 400, "The four network layers", "Four layers on top of each other: application, transport, internet, link. For each there are a question, protocols and tools.")
for x, t in ((95, "Layer"), (315, "Question"), (535, "Protocols"), (745, "Tools")): pic.text(x, 32, t, 16, True)
for i, (n, f, p, w, c) in enumerate(((["Application", "(programs)"], "What is said?", "HTTP, DNS, SSH", "curl, dig, openssl", "green"),
    (["Transport", "(ports)"], "To which program?", "TCP, UDP", "ss, netstat, nc, nmap", "yellow"),
    (["Internet", "(networks)"], "To which computer?", "IPv4, IPv6, ICMP", "ip, ping, traceroute", "blue"),
    (["Link", "(cards)"], "To which card?", "Ethernet, Wi-Fi", "ip link, ifconfig", "gray"))):
    y = 50 + i * 78
    pic.box(15, y, 160, 62, n, c); pic.box(195, y, 240, 62, f, c, 0); pic.box(455, y, 170, 62, p, c, 0); pic.box(645, y, 200, 62, w, c, 0)
pic.text(430, 388, "Look for faults from the bottom up", 16, True, color="red")
pic.save("layers.svg")

pic = Drawing(860, 470, "The OSI model and the four layers", "On the left the seven OSI layers: 7 Application, 6 Presentation, 5 Session, 4 Transport, 3 Network, 2 Data Link, 1 Physical. Beside them the data unit: data, segment or datagram, packet, frame, bit. Then the four layers: application covers 7 to 5, transport 4, internet 3, link 2 and 1. On the right examples.")
for x, t in ((115, "OSI: seven layers"), (296, "Data unit"), (485, "Internet: four layers"), (725, "Examples")): pic.text(x, 30, t, 16, True)
layers = (("7  Application", "what programs say", "HTTP, DNS, SMTP, SSH", "green"), ("6  Presentation", "how it is written", "Character set, MIME, JPEG, TLS", "green"), ("5  Session", "who talks when", "NetBIOS, RPC", "green"),
          ("4  Transport", "from program to program", "TCP, UDP, ports", "yellow"), ("3  Network", "from network to network", "IP addresses, ICMP, router", "blue"),
          ("2  Data Link", "from card to card", "MAC addresses, Wi-Fi, switch", "gray"), ("1  Physical", "signals on the line", "Copper, fiber, radio", "gray"))
for i, (name, german, example, color) in enumerate(layers):
    y = 48 + i * 54
    pic.box(15, y, 200, 46, [name, german], color); pic.box(605, y, 240, 46, example, color, 0)
    pic.line((371, y + 23), (400, y + 23), arrow=False, width=1.5)
for unit, first, count, color in ((["Data"], 0, 3, "green"), (["Segment (TCP)", "Datagram (UDP)"], 3, 1, "yellow"), (["Packet"], 4, 1, "blue"), (["Frame"], 5, 1, "gray"), (["Bit, symbol"], 6, 1, "gray")):
    pic.box(221, 48 + first * 54, 150, count * 54 - 8, unit, color, 0)
for name, first, count, color in ((["Application", "(programs)"], 0, 3, "green"), (["Transport"], 3, 1, "yellow"), (["Internet"], 4, 1, "blue"), (["Link", "(cards)"], 5, 2, "gray")):
    pic.box(400, 48 + first * 54, 170, count * 54 - 8, name, color)
pic.text(430, 455, "The higher the layer, the closer to people", 15, color="dark", italic=True)
pic.save("osi-model.svg")

pic = Drawing(900, 400, "Three ways a connection can begin", "On the left, the handshake succeeds with SYN, SYN-ACK, ACK. In the middle, the server answers with RST. On the right, a firewall discards the request.")
for k, (t, u) in enumerate((("Somebody is listening", "connection established"), ("Nobody is listening", "refused at once"), ("Firewall discards", "time runs out"))):
    x = 20 + k * 300
    pic.text(x + 130, 28, t, 17, True)
    pic.box(x, 48, 90, 40, "Client", "blue"); pic.box(x + 170, 48, 90, 40, "Server", "green")
    pic.line((x + 45, 88), (x + 45, 340), arrow=False, width=1.5); pic.line((x + 215, 88), (x + 215, 340), arrow=False, width=1.5)
    if k == 0:
        for y, a, z, l in ((130, 45, 215, "SYN"), (195, 215, 45, "SYN-ACK"), (260, 45, 215, "ACK")):
            pic.line((x + a, y), (x + z, y + 22), color="green"); pic.text(x + 130, y - 4, l, 15, True)
    if k == 1:
        pic.line((x + 45, 130), (x + 215, 152)); pic.text(x + 130, 126, "SYN", 15, True)
        pic.line((x + 215, 195), (x + 45, 217), color="red"); pic.text(x + 130, 191, "RST", 15, True)
    if k == 2:
        pic.box(x + 123, 105, 14, 225, [], "red", rx=0)
        for y in (130, 195, 260):
            pic.line((x + 45, y), (x + 118, y + 10)); pic.text(x + 82, y - 8, "SYN", 15, True)
    pic.text(x + 130, 375, u, 16, color="dark", italic=True)
pic.save("tcp-handshake.svg")
