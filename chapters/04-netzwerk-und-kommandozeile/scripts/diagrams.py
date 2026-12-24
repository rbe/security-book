"""Draws the diagrams of chapter 4. Run all chapters with: make diagrams"""
from svg import Drawing

pic = Drawing(860, 400, "Die vier Netzwerkschichten", "Vier Schichten übereinander: Anwendung, Transport, Internet, Netzzugang. Zu jeder stehen Frage, Protokolle und Werkzeuge.")
for x, t in ((95, "Schicht"), (315, "Frage"), (535, "Protokolle"), (745, "Werkzeuge")): pic.text(x, 32, t, 16, True)
for i, (n, f, p, w, c) in enumerate((("Anwendung", "Was wird gesagt?", "HTTP, DNS, SSH", "curl, dig, openssl", "green"),
    ("Transport", "An welches Programm?", "TCP, UDP", "ss, netstat, nc, nmap", "yellow"),
    ("Internet", "An welchen Rechner?", "IPv4, IPv6, ICMP", "ip, ping, traceroute", "blue"),
    ("Netzzugang", "An welche Karte?", "Ethernet, WLAN", "ip link, ifconfig", "gray"))):
    y = 50 + i * 78
    pic.box(15, y, 160, 62, n, c); pic.box(195, y, 240, 62, f, c, 0); pic.box(455, y, 170, 62, p, c, 0); pic.box(645, y, 200, 62, w, c, 0)
pic.text(430, 388, "Fehlersuche von unten nach oben", 16, True, color="red")
pic.save("schichten.svg")

pic = Drawing(860, 470, "Das OSI-Modell und die vier Schichten", "Links die sieben OSI-Schichten von 7 Anwendung bis 1 Bitübertragung. In der Mitte die vier Schichten: Anwendung umfasst 7 bis 5, Transport 4, Internet 3, Netzzugang 2 und 1. Rechts Beispiele.")
for x, t in ((135, "OSI: sieben Schichten"), (400, "Internet: vier Schichten"), (690, "Beispiele")): pic.text(x, 30, t, 16, True)
layers = (("7  Anwendung", "HTTP, DNS, SSH", "green"), ("6  Darstellung", "Zeichensatz, Datenformat", "green"), ("5  Sitzung", "Gespräch beginnen und beenden", "green"),
          ("4  Transport", "TCP, UDP, Port 443", "yellow"), ("3  Vermittlung", "IP-Adresse 10.10.30.10, Router", "blue"),
          ("2  Sicherung", "Hardwareadresse, Switch, WLAN", "gray"), ("1  Bitübertragung", "Kabel, Glasfaser, Funk", "gray"))
for i, (name, example, color) in enumerate(layers):
    y = 48 + i * 54
    pic.box(15, y, 240, 46, name, color); pic.box(540, y, 300, 46, example, color, 0)
for name, first, count, color in (("Anwendung", 0, 3, "green"), ("Transport", 3, 1, "yellow"), ("Internet", 4, 1, "blue"), ("Netzzugang", 5, 2, "gray")):
    y, h = 48 + first * 54, count * 54 - 8
    pic.box(300, y, 200, h, name, color)
    for i in range(first, first + count): pic.line((255, 71 + i * 54), (300, 71 + i * 54), arrow=False, width=1.5)
pic.text(430, 455, "Je höher die Schicht, desto näher am Menschen", 15, color="dark", italic=True)
pic.save("osi-modell.svg")

pic = Drawing(900, 400, "Drei Verläufe eines Verbindungsaufbaus", "Links gelingt der Handshake mit SYN, SYN-ACK, ACK. In der Mitte antwortet der Server mit RST. Rechts verwirft eine Firewall die Anfrage.")
for k, (t, u) in enumerate((("Jemand lauscht", "Verbindung steht"), ("Niemand lauscht", "sofort abgelehnt"), ("Firewall verwirft", "Zeit läuft ab"))):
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
        pic.raw(f'<rect x="{x+123}" y="105" width="14" height="225" fill="#f9e1de" stroke="#9b2c1f" stroke-width="2"/>')
        for y in (130, 195, 260):
            pic.line((x + 45, y), (x + 118, y + 10)); pic.text(x + 82, y - 8, "SYN", 15, True)
    pic.text(x + 130, 375, u, 16, color="dark", italic=True)
pic.save("tcp-handshake.svg")
