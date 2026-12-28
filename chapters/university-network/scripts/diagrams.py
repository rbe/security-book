"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 440, "The way of the attack in the case study", "Stolen account, VPN, labs, servers of the computing center, virtualization. Below every station is the measure that would have interrupted the way.")
stations = (("1. Account", "stolen", "password"), ("2. VPN", "no second", "factor"), ("3. Labs", "weak", "admin accounts"), ("4. Servers", "same", "password"), ("5. Virtuali-", "zation: 252", "servers off"))
measures = (("Second factor", "for the VPN"), ("The role limits", "the destinations"), ("Separate every", "single lab"), ("Jump host,", "zone of its own"))
for i, s in enumerate(stations):
    x = 15 + i * 180
    pic.box(x, 40, 145, 105, list(s), "red" if i else "gray")
    if i < 4:
        pic.line((x + 145, 92), (x + 176, 92), color="red"); xx = x + 162
        pic.line((xx, 226), (xx, 112), color="green"); pic.box(xx - 78, 230, 156, 72, list(measures[i]), "green", 0)
pic.text(450, 345, "Every green measure interrupts the way at its place", 16, True, color="green")
pic.box(150, 370, 600, 50, "Monitoring (chapter @monitoring) would have made the six days visible", "yellow", 0)
pic.save("attack-path.svg")

pic = Drawing(900, 560, "Zones of a university", "On the left the user networks, in the middle the firewall and the web proxy, on the right databases and management. Users reach only the web proxy, the web proxy reaches the database. Management can be reached only through the jump host.")
pic.text(120, 28, "User networks", 16, True)
for i, (n, c) in enumerate((("Administration", "blue"), ("Students", "blue"), ("Physics lab", "yellow"), ("Computer science lab", "yellow"), (["Remote access", "separated by role"], "blue"), ("Guests", "gray"))):
    pic.box(20, 45 + i * 80, 200, 58, n, c)
    if i < 5: pic.line((220, 74 + i * 80), (346, 74 + i * 80), color="green")
pic.box(350, 45, 110, 378, ["fw", "zones", "and anchors"], "red"); pic.line((220, 474), (405, 474), arrow=False); pic.line((405, 474), (405, 427))
pic.line((460, 120), (536, 120), color="green"); pic.text(498, 108, "443")
pic.box(540, 75, 150, 90, ["Web proxy", "zone Servers"], "green"); pic.line((690, 120), (736, 120), color="green"); pic.box(740, 75, 145, 90, ["Databases", "proxy only"], "green")
pic.box(540, 225, 170, 80, ["Building services", "no users"], "gray"); pic.line((460, 265), (505, 265), color="red", dashed=True); pic.cross(520, 265)
pic.box(740, 340, 145, 100, ["Manage-", "ment", "island"], "red", 2); pic.box(540, 350, 150, 80, ["Jump host", "second factor"], "yellow"); pic.line((460, 390), (536, 390)); pic.line((690, 390), (736, 390))
pic.text(640, 505, "Guests get only to the internet", italic=True)
pic.save("campus-zones.svg")

pic = Drawing(880, 430, "Central borders and anchors", "A packet first passes the central borders, then, on the way out, the anchor of the target institute. The central office maintains stage 1, every institute only its own anchor.")
pic.box(20, 160, 120, 80, ["Packet", "from lab B"], "blue"); pic.box(200, 60, 250, 280, ["Stage 1: way in", "core blocked (quick)", "users to the web proxy", "lab to lab possible", "students: never"], "red")
pic.box(515, 40, 170, 100, ["Anchor physics", "Stage 2: way out"], "yellow"); pic.box(515, 260, 170, 100, ["Anchor informatics", "Stage 2: way out"], "yellow"); pic.box(735, 40, 135, 100, ["Lab", "physics"], "green"); pic.box(735, 260, 135, 100, ["Lab", "computer science"], "green")
pic.line((140, 200), (196, 200)); pic.line((450, 90), (511, 90)); pic.line((450, 310), (511, 310)); pic.line((685, 90), (731, 90), color="green"); pic.line((685, 310), (731, 310), color="green")
pic.text(325, 375, "maintained by: computing center", 15, True); pic.text(600, 168, "maintained by: physics", 15, True); pic.text(600, 388, "maintained by: computer science", 15, True)
pic.save("anchors.svg")
