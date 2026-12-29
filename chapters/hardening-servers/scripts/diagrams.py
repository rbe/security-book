"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(880, 400, "Attack surface before and after hardening", "On the left a server with six ways in from outside, on the right the same server with two ways in. Four were removed or blocked.")
pic.text(215, 30, "Before", 18, True); pic.text(660, 30, "After", 18, True)
before = ("SSH with password", "web service", "old print service", "database open", "account from the past", "missing updates")
for i, z in enumerate(before):
    y = 50 + i * 56
    pic.box(15, y, 200, 42, z, "red"); pic.line((215, y + 21), (291, y + 21), color="red")
pic.box(295, 50, 120, 322, ["Server"], "gray")
after = (("SSH with key", 1), ("web service", 1), ("print service removed", 0), ("database only local", 0), ("account locked", 0), ("updates run by themselves", 0))
for i, (z, remains) in enumerate(after):
    y = 50 + i * 56
    pic.box(460, y, 210, 42, z, "yellow" if remains else "green", bool(remains), dashed=not remains)
    if remains: pic.line((670, y + 21), (741, y + 21))
pic.box(745, 50, 120, 322, ["Server"], "gray")
pic.save("attack-surface.svg")
