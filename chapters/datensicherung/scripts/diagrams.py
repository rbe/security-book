"""Draws the diagrams of this chapter. Run all chapters with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 390, "Weg der Datensicherung", "Der Sicherungsrechner tresor holt die Daten lesend vom Server web und legt Versionen ab. Danach schickt er neue Versionen an den Rechner fern an einem anderen Ort, der nur das Hinzufügen erlaubt. Der Server web hat keinen Weg zu tresor.")
pic.box(30, 90, 210, 120, ["web", "Projektdaten", "unter /srv"], "yellow")
pic.box(345, 90, 210, 120, ["tresor", "Abbild und", "Versionen, 90 Tage"], "blue")
pic.box(660, 90, 210, 120, ["fern", "zweite Kopie", "an anderem Ort"], "green")
pic.line((345, 125), (244, 125)); pic.text(294, 112, "meldet sich an", 13)
pic.line((240, 175), (341, 175), color="green"); pic.text(292, 197, "nur lesen", 13, color="green")
pic.line((555, 150), (656, 150), color="green"); pic.text(606, 137, "neue Versionen", 13, color="green"); pic.text(606, 172, "nur hinzufügen", 13, color="green")
pic.line((135, 210), (135, 270), (450, 270), (450, 214), color="red", dashed=True); pic.cross(292, 270)
pic.text(292, 305, "kein Weg vom Server zur Sicherung", 14, color="red")
pic.line((520, 210), (520, 270), (765, 270), (765, 214), color="red", dashed=True); pic.cross(642, 270)
pic.text(642, 305, "löschen wird verweigert", 14, color="red")
pic.text(135, 60, "DMZ", 15, True); pic.text(450, 60, "Technikverwaltung", 15, True); pic.text(765, 60, "Zweigstelle", 15, True)
pic.text(450, 360, "Wer web übernimmt, erreicht keine Kopie. Wer tresor übernimmt, kann die auf fern nicht löschen.", 15, italic=True)
pic.save("sicherungsweg.svg")
