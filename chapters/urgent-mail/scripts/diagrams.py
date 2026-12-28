"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(760, 330, "Selbst hingehen", "Der Link aus der Nachricht führt vielleicht zu einer falschen Seite. Der eigene Weg über App, Lesezeichen oder bekannte Nummer führt immer zur echten Stelle.")
pic.box(20, 115, 170, 100, ["Nachricht", "„Dringend! Bitte", "sofort zahlen!“"], "yellow")
pic.box(290, 30, 170, 90, ["Link darin", "gewählt vom", "Absender"], "red")
pic.box(290, 210, 170, 90, ["Eigener Weg", "App, Lesezeichen,", "bekannte Nummer"], "green")
pic.box(560, 30, 180, 90, ["Wohin?", "vielleicht zur", "falschen Seite"], "red")
pic.box(560, 210, 180, 90, ["Echte Stelle", "Bank, Paketdienst,", "Familie"], "green")
pic.line((190, 145), (240, 145), (240, 75), (286, 75), color="red", dashed=True)
pic.line((190, 185), (240, 185), (240, 255), (286, 255), color="green")
pic.line((460, 75), (556, 75), color="red", dashed=True)
pic.line((460, 255), (556, 255), color="green")
pic.save("go-there-yourself.svg")
