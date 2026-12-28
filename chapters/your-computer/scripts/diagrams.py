"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(760, 230, "Zwei Konten auf einem Rechner", "Im Alltagskonto laufen Mail, Browser und Dokumente. Will sich ein Programm einbauen, muss es an der Passwortabfrage vorbei, erst dann erreicht es das Administratorkonto.")
pic.box(20, 20, 200, 130, ["Alltagskonto", "(standard user)", "Mail, Browser,", "Dokumente"], "green")
pic.box(300, 30, 160, 110, ["Passwortabfrage", "„Darf das Programm", "sich einbauen?“"], "yellow", size=14)
pic.box(540, 20, 200, 130, ["Administratorkonto", "(administrator)", "Programme und", "Einstellungen"], "red")
pic.line((220, 85), (296, 85))
pic.line((460, 85), (536, 85), color="green")
pic.text(498, 73, "ja", 15)
pic.line((380, 140), (380, 180), color="red")
pic.text(380, 205, "nein: Es passiert nichts", 15)
pic.save("two-accounts.svg")
