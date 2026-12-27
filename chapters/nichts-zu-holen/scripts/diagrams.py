"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(760, 400, "Das Postfach als Generalschlüssel", "Vier Konten schicken neue Passwörter an dasselbe Postfach. Wer es öffnet, kommt an alle vier.")
pic.box(20, 150, 150, 100, ["Fremder", "hat dein", "Mail-Passwort"], "red")
pic.box(290, 135, 170, 130, ["Dein Postfach", "„Hier ist der Link", "für ein neues", "Passwort“"], "yellow", size=14)
accounts = [["Onlineshop"], ["Soziales Netzwerk"], ["Fotos in der Cloud"], ["Telefonkonto"]]
pic.line((170, 200), (286, 200), color="red")
for i, name in enumerate(accounts):
    y = 20 + i * 95
    pic.box(560, y, 180, 70, name, "blue")
    pic.line((460, 200), (510, 200), (510, y + 35), (556, y + 35), color="red")
pic.save("generalschluessel.svg")
