"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(880, 360, "Port states in nmap", "A table as a picture: SYN is followed by SYN-ACK, nmap reports open. SYN is followed by RST, nmap reports closed. SYN is followed by nothing, nmap reports filtered.")
for x, t in ((110, "nmap asks"), (440, "Answer"), (755, "nmap reports")): pic.text(x, 30, t, 16, True)
for i, (a, z1, c, e, f) in enumerate((("SYN-ACK from the target", "open", "green", "a program is listening", "green"), ("RST from the target", "closed", "yellow", "no program", "dark"), ("none, or an error message", "filtered", "red", "something is in front", "red"))):
    y = 50 + i * 102
    pic.box(20, y, 180, 80, "SYN", "blue"); pic.box(320, y, 240, 80, a, c, 0, dashed=i == 2); pic.box(660, y, 190, 80, [z1, e], c)
    pic.line((200, y + 40), (316, y + 40)); pic.line((560, y + 40), (656, y + 40), color=f)
pic.save("port-states.svg")
