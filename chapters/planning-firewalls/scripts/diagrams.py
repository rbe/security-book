"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(880, 390, "Stateful inspection", "The client begins a connection, the rule allows it, and a state is created. The answer matches the state. A strange request from outside has neither rule nor state and is blocked.")
pic.box(20, 40, 150, 320, ["Client", "10.10.10.10"], "blue"); pic.box(710, 40, 150, 320, ["Server", "10.10.30.10"], "green")
pic.box(340, 40, 200, 90, ["Rule", "LAN may go to port 3000"], "white"); pic.box(340, 165, 200, 90, ["State table", "connection remembered"], "yellow")
pic.line((170, 85), (336, 85), color="green"); pic.line((540, 85), (706, 85), color="green"); pic.text(253, 72, "1. Request"); pic.line((440, 130), (440, 161))
pic.line((706, 210), (544, 210), color="green"); pic.line((336, 210), (174, 210), color="green"); pic.text(623, 197, "2. Answer")
pic.line((706, 320), (460, 320), color="red"); pic.cross(440, 320); pic.text(600, 306, "3. request of its own"); pic.text(300, 326, "no rule, no state", italic=True)
pic.save("state-table.svg")

pic = Drawing(880, 450, "Zones and allowed directions", "From the LAN, allowed arrows go to the firewall and to the DMZ, from the guest network one goes to the DMZ. No arrow goes from the DMZ into the LAN or the guest network.")
pic.box(30, 40, 230, 120, ["LAN", "trusted", "10.10.10.0/24"], "blue"); pic.box(30, 290, 230, 120, ["Guest network", "not trusted", "10.10.20.0/24"], "gray")
pic.box(620, 165, 230, 120, ["DMZ", "regarded as at risk", "10.10.30.0/24"], "yellow"); pic.box(370, 175, 120, 100, ["fw", "Firewall"], "red")
pic.line((260, 80), (740, 80), (740, 161), color="green"); pic.text(500, 68, "SSH and application")
pic.line((260, 370), (740, 370), (740, 289), color="green"); pic.text(500, 392, "only application")
pic.line((260, 130), (430, 130), (430, 171), color="green"); pic.text(345, 120, "SSH")
pic.line((145, 286), (145, 164), color="red", dashed=True); pic.cross(145, 225); pic.line((616, 225), (560, 225), color="red", dashed=True); pic.cross(535, 225)
pic.save("zones.svg")

HEIGHT = 650


def zones(pic, y, finance):
    def box(x, top, w, h, *rest, **more):
        pic.box(x, y + top, w, h, *rest, **more)

    def arrow(*points):
        pic.line(*((px, y + py) for px, py in points), color="green")

    def blocked(x):
        pic.line((x, y + 440), (x, y + 392), color="red", dashed=True, arrow=False)
        pic.cross(x, y + 374)

    title = "Nine zones: with HR and finance" if finance else "Eight zones: with logs"
    pic.text(10, y + 28, title, 21, bold=True, anchor="start")
    box(10, 50, 740, 74, ["1 Administration", "1 IT computer, manages all zones except guests"], "red", size=17)
    box(765, 50, 85, 74, ["Internet"], "white", size=16, dashed=True)
    box(10, 200, 110, 150, ["2 Devices", "printers", "cameras"], "gray", size=17)
    box(175, 200, 110, 150, ["3 Server", "Files"] if finance else ["3 Server", "Files,", "also", "salaries"], "green", size=17)
    if finance:
        box(335, 200, 160, 98, ["9 HR,", "finance", "own server"], "yellow", bold=2, size=16)
    box(545, 200, 120, 150, ["4 Backup"], "red", size=17)
    box(715, 200, 135, 150, ["5 DMZ", "Web server"], "gray", size=17)
    box(10, 440, 740, 74, ["6 Workplaces (LAN)", "10 computers" if finance else "12 computers, HR and finance too"], "blue", size=17)
    box(765, 440, 85, 74, ["7 Guests"], "gray", size=16)
    senders = "Zones 1 to 6 and 9 deliver here. No connection begins from here." if finance else "Zones 1 to 6 deliver here. No connection begins from here."
    box(10, 560, 840, 74, ["8 Logs", senders], "yellow", size=17)
    for x in (65, 230, 605, 735) + ((415,) if finance else ()):
        arrow((x, 124), (x, 196))
    arrow((147, 124), (147, 436))
    arrow((807, 124), (807, 196))
    arrow((807, 440), (807, 354))
    for x, label, anchor, dx in ((65, "print", "end", -4), (230, "Files", "start", 10), (735, "Website", "end", -10)):
        arrow((x, 440), (x, 354))
        pic.text(x + dx, y + 402, label, 15, anchor=anchor)
    blocked(605)
    if finance:
        blocked(415)
        arrow((545, 250), (499, 250))
        pic.text(521, y + 234, "fetches", 15)
    arrow((545, 325), (289, 325))
    pic.text(415, y + 318, "fetches them", 15)
    arrow((665, 275), (711, 275))
    pic.text(689, y + 259, "fetches", 15)
    arrow((380, 514), (380, 556))
    pic.text(392, y + 542, "logs", 15, anchor="start")


pic = Drawing(860, 2 * HEIGHT + 100, "Eight and nine zones compared", "Both divisions have a zone of their own for logs, and the administration reaches the workplaces. In the second, HR and finance have a zone of their own that only administration and backup may enter.")
zones(pic, 0, False)
zones(pic, HEIGHT + 20, True)
for n, line in enumerate(("Arrow: who may begin the connection? Always through the firewall.", "No arrow: blocked, except for delivering and managing at zone 8.", "Ways from inside to the internet are not shown.")):
    pic.text(10, 2 * HEIGHT + 38 + 24 * n, line, 16, anchor="start", italic=True)
pic.save("office-zones.svg")
