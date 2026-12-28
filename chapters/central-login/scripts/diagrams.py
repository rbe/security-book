"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 440, "Three tiers, three accounts", "At the top the login server, in the middle the servers, at the bottom the workplaces. Every tier has an account of its own. The login of an administrator account on a tier below is crossed out.")
rows = (("Tier 0", ["Login server", "backup, Proxmox"], "red", ["Administrator", "rarely, from the envelope"]),
        ("Tier 1", ["Servers", "files, applications"], "yellow", ["jonas-adm", "manages servers"]),
        ("Tier 2", ["Workplaces", "email, browser, office"], "green", ["mira, jonas", "everyday work"]))
pic.text(330, 35, "Account", 16, True); pic.text(710, 35, "may sign in only here", 16, True)
for i, (level, machines, color, account) in enumerate(rows):
    y = 55 + i * 125
    pic.text(35, y + 43, level, 16, True, anchor="start")
    pic.box(200, y, 260, 75, account, "white"); pic.box(580, y, 260, 75, machines, color)
    pic.line((460, y + 37), (576, y + 37), color="green")
    if i < 2:
        pic.line((440, y + 77), (576, y + 140), color="red", dashed=True); pic.cross(508, y + 108)
pic.text(450, 415, "Whoever takes over a workplace finds no account there for the tiers above it.", 15, italic=True)
pic.save("tiers.svg")
