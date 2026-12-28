"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(760, 430, "One password for everything, and separate passwords", "At the top, the stolen password also works at the shop and in the mailbox. At the bottom, every account has its own password, and only the garden shop is affected.")
rows = [(20, "The same password everywhere", "red", ["Tulip2019!"] * 3),
        (230, "A separate one for each account", "green", ["Password A", "Password B", "Password C"])]
for y, heading, color, passwords in rows:
    pic.text(20, y + 16, heading, 17, bold=True, anchor="start")
    pic.box(20, y + 60, 190, 90, ["Garden shop", passwords[0], "stolen"], "red")
    pic.box(330, y + 60, 180, 90, ["Big shop", passwords[1]], color)
    pic.box(560, y + 60, 180, 90, ["Mailbox", passwords[2]], color)
    if color == "red":
        pic.line((210, y + 90), (326, y + 90), color="red")
        pic.line((115, y + 150), (115, y + 175), (650, y + 175), (650, y + 154), color="red")
    else:
        pic.line((210, y + 105), (326, y + 105), color="red", dashed=True)
        pic.cross(268, y + 105)
pic.save("one-key.svg")
