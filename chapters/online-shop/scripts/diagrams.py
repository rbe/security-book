"""Draws the diagram of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(960, 360, "Wer weiß was im Online-Shop", "Links der Browser. Er spricht mit dem Shop und wird zum Zahlungsdienst weitergeleitet. Der Shop kennt nur Kennung und Artikel und fragt die Kundenkartei. Die Kundenkartei kennt Name und Anschrift, prüft die Zahlung beim Zahlungsdienst und beliefert Versand und Buchhaltung.")
pic.box(20, 165, 120, 70, ["Kundin", "im Browser"], "yellow")
pic.box(230, 165, 190, 70, ["Shop", "Kennung, Artikel"], "red")
pic.box(230, 30, 190, 70, ["Zahlungsdienst", "Karte, Betrag"], "white")
pic.box(520, 165, 190, 70, ["Kundenkartei", "Name, Anschrift"], "green")
pic.box(770, 90, 170, 70, ["Versand", "Anschrift"], "blue")
pic.box(770, 240, 170, 70, ["Buchhaltung", "Rechnung"], "blue")
pic.line((140, 200), (226, 200)); pic.line((80, 165), (80, 65), (226, 65))
pic.text(150, 52, "bezahlen", 14)
pic.line((420, 200), (516, 200)); pic.text(468, 188, "Darf 7f3a?", 14); pic.text(468, 222, "ja / nein", 14, italic=True)
pic.line((615, 165), (615, 65), (424, 65)); pic.text(540, 52, "Ist bezahlt?", 14)
pic.line((710, 185), (740, 185), (740, 125), (766, 125)); pic.line((710, 215), (740, 215), (740, 275), (766, 275))
pic.line((470, 250), (470, 340), arrow=False, color="red", dashed=True)
pic.text(325, 340, "am Internet: weiß wenig", 14, italic=True); pic.text(615, 340, "dahinter: weiß, wer es ist", 14, italic=True)
pic.save("wer-weiss-was.svg")
