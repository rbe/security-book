"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 500, "Finding faults in pf", "Decision tree: does the packet arrive, does pf block it, does it go out, does an answer come. Every branch names the cause.")
for i, (f, n, u) in enumerate((("Does the packet reach the firewall?", "no", ["Look before the firewall", "Route, cable, destination name"]), ("Is there a block in pflog?", "yes", ["Check the rule it names", "Order, table"]),
    ("Does it go out on the other side?", "no", ["Block without log, or", "forwarding switched off"]), ("Does an answer come back?", "no", ["Look behind the firewall", "Service, way back"]))):
    y = 15 + i * 108
    pic.box(30, y, 380, 68, f, "blue", 0, 16); pic.box(580, y, 290, 68, u, "yellow")
    pic.line((410, y + 34), (576, y + 34)); pic.text(493, y + 24, n, 15, True)
    pic.line((220, y + 68), (220, y + 104)); pic.text(232, y + 92, "yes" if n == "no" else "no", 15, True, "start")
pic.box(30, 447, 380, 42, "Network is fine: check the application", "green", 0)
pic.save("finding-faults.svg")

pic = Drawing(880, 380, "Two firewalls with CARP and pfsync", "The LAN uses the common address 10.10.10.1. Firewall A is active, firewall B stands by. Both synchronize the states over pfsync.")
pic.box(20, 145, 170, 90, ["LAN", "Gateway 10.10.10.1"], "blue"); pic.box(350, 30, 200, 100, ["Firewall A", "active"], "green"); pic.box(350, 250, 200, 100, ["Firewall B", "in reserve"], "gray", dashed=True); pic.box(700, 145, 160, 90, ["Other networks", "DMZ, Internet"], "yellow")
pic.line((190, 175), (270, 175), (270, 80), (346, 80), color="green"); pic.line((550, 80), (780, 80), (780, 141), color="green")
pic.line((190, 210), (270, 210), (270, 300), (346, 300), dashed=True); pic.line((550, 300), (780, 300), (780, 239), dashed=True)
pic.line((450, 134), (450, 246), both=True); pic.text(465, 186, "pfsync:", 15, True, "start"); pic.text(465, 206, "sync the states", anchor="start")
pic.save("carp.svg")
