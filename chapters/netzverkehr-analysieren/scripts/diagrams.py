"""Draws the diagrams of this chapter. Run all chapters with: make diagrams"""
from svg import Drawing

pic = Drawing(880, 330, "Drei Messpunkte", "Ein Paket geht vom Client zur Firewall und weiter zum Server. Gemessen wird beim Client, an beiden Seiten der Firewall und beim Server.")
pic.box(20, 60, 150, 80, ["admin", "Client"], "blue"); pic.box(350, 60, 180, 80, ["fw", "Firewall"], "red"); pic.box(710, 60, 150, 80, ["web", "Server"], "green")
pic.line((170, 100), (346, 100)); pic.line((530, 100), (706, 100), dashed=True)
pic.text(258, 88, "Anfrage"); pic.text(618, 88, "kommt sie an?"); pic.text(320, 124, "vio0"); pic.text(556, 124, "vio2")
for x, left, width, t in ((95, 8, 175, ["Messpunkt A", "Verlässt die Anfrage", "den Rechner?"]), (440, 350.0, 180, ["Messpunkt B", "Hinein an vio0,", "hinaus an vio2?"]), (785, 697, 175, ["Messpunkt C", "Kommt sie an?", "Antwortet er?"])):
    pic.line((x, 208), (x, 146)); pic.box(left, 210, width, 100, t, "yellow")
pic.save("messpunkte.svg")
