"""Draws the diagrams of this chapter. Run all chapters with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 400, "Drei Kopien an zwei Orten", "Das NAS holt jede Nacht die Daten vom Büroserver und darf dort nur lesen. Jeden Freitag entsteht eine Kopie auf einer von zwei USB-Platten, die danach in einem anderen Haus liegt. Der Server hat keinen Weg zum NAS.")
pic.box(20, 50, 600, 290, "", "gray"); pic.text(320, 80, "Büro", 16, True)
pic.box(690, 50, 190, 290, "", "gray"); pic.text(785, 80, "bei der Chefin", 16, True)
pic.box(50, 120, 180, 100, ["Büroserver", "Original"], "yellow")
pic.box(410, 120, 180, 100, ["NAS", "jede Nacht,", "90 Tage"], "blue")
pic.box(705, 130, 160, 80, ["Platte A", "abgezogen"], "green")
pic.box(410, 260, 180, 60, ["Platte B", "im Schrank"], "green")
pic.line((410, 145), (234, 145)); pic.text(320, 134, "meldet sich an", 13)
pic.line((230, 190), (406, 190), color="green"); pic.text(320, 180, "nur lesen (pull)", 13, color="green")
pic.line((140, 220), (140, 290), (406, 290), color="green"); pic.text(270, 280, "jeden Freitag", 13, color="green")
pic.line((590, 290), (785, 290), (785, 214), both=True); pic.text(655, 280, "Tausch", 13)
pic.text(450, 378, "Gegen Erpresser im Netz hilft die Platte, die in keinem Rechner steckt.", 15, italic=True)
pic.save("drei-orte.svg")
