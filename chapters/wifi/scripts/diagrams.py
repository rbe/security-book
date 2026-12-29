"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 360, "Two radio networks, two zones", "One access point broadcasts the office Wi-Fi and the guest Wi-Fi. They reach the router separately. Guests can reach only the internet.")
pic.box(20, 50, 150, 80, ["Laptop", "office Wi-Fi"], "blue"); pic.box(20, 230, 150, 80, ["Visitor", "guest Wi-Fi"], "gray"); pic.box(250, 50, 130, 260, ["Access point", "(one device)", "two networks"], "yellow"); pic.box(520, 50, 130, 260, ["Router", "with firewall"], "red")
pic.box(740, 50, 140, 80, ["Office network", "server, printer"], "green"); pic.box(740, 230, 140, 80, ["Internet"], "gray")
pic.line((170, 90), (246, 90), dashed=True); pic.line((170, 270), (246, 270), dashed=True)
pic.line((380, 90), (516, 90)); pic.line((380, 270), (516, 270)); pic.text(448, 78, "network Office"); pic.text(448, 258, "network Guest")
pic.line((650, 90), (736, 90), color="green"); pic.line((650, 270), (736, 270), color="green"); pic.line((650, 235), (735, 135), color="red", dashed=True); pic.cross(690, 188)
pic.save("wifi-zones.svg")
