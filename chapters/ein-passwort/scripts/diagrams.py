"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(760, 430, "Ein Passwort für alles und eigene Passwörter", "Oben gilt das gestohlene Passwort auch beim Händler und im Postfach. Unten hat jedes Konto ein eigenes Passwort, und nur der Gartenversand ist betroffen.")
rows = [(20, "Überall dasselbe Passwort", "red", ["Tulpe2019!"] * 3),
        (230, "Für jedes Konto ein eigenes", "green", ["Passwort A", "Passwort B", "Passwort C"])]
for y, heading, color, passwords in rows:
    pic.text(20, y + 16, heading, 17, bold=True, anchor="start")
    pic.box(20, y + 60, 190, 90, ["Gartenversand", passwords[0], "gestohlen"], "red")
    pic.box(330, y + 60, 180, 90, ["Großer Händler", passwords[1]], color)
    pic.box(560, y + 60, 180, 90, ["Postfach", passwords[2]], color)
    if color == "red":
        pic.line((210, y + 90), (326, y + 90), color="red")
        pic.line((115, y + 150), (115, y + 175), (650, y + 175), (650, y + 154), color="red")
    else:
        pic.line((210, y + 105), (326, y + 105), color="red", dashed=True)
        pic.cross(268, y + 105)
pic.save("ein-schluessel.svg")
