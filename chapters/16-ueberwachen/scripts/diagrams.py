"""Draws the diagrams of chapter 16. Run all chapters with: make diagrams"""
import sys
from pathlib import Path

CHAPTER = Path(__file__).resolve().parents[1]
IMAGES = CHAPTER / "images"
sys.path.insert(0, str(CHAPTER.parents[1] / "tools"))
from svg import Drawing

pic = Drawing(900, 330, "Vom Ereignis zum Menschen", "Sechs Glieder: Ereignis, Aufzeichnung, Sammelstelle, Regel, Benachrichtigung, Handlung. Darunter steht, was jeweils schiefgehen kann.")
k = ((["Ereignis", "auf Rechner"], "gray", ["passiert", "ohnehin"]), (["Aufzeich-", "nung"], "blue", ["nicht ein-", "geschaltet"]), (["Sammel-", "stelle"], "red", ["nur lokal,", "gelöscht"]), (["Regel"], "yellow", ["zu grob oder", "zu fein"]), (["Mensch"], "green", ["liest es", "nicht mehr"]), (["Handlung"], "green", ["weiß nicht,", "was tun"]))
for i, (t, f, s) in enumerate(k):
    x = 15 + i * 150
    pic.box(x, 60, 118, 90, t, f)
    if i < 5: pic.line((x + 118, 105), (x + 146, 105))
    pic.box(x, 215, 118, 70, s, "white", 0, dashed=True); pic.line((x + 59, 150), (x + 59, 215), arrow=False, dashed=True)
pic.text(450, 35, "So soll es laufen", 16, True); pic.text(450, 312, "Daran scheitert es", 16, True)
pic.save(IMAGES / "protokollwege.svg")

pic = Drawing(880, 360, "Wohin mit dem Sensor", "Ein Sensor vor der Firewall sieht jeden Versuch aus dem Internet. Ein Sensor zwischen den internen Zonen sieht nur, was durchkam, und meldet selten.")
pic.box(20, 130, 130, 90, ["Internet"], "gray"); pic.box(350, 130, 120, 90, ["fw"], "red"); pic.box(700, 130, 160, 90, ["Interne", "Zonen"], "green")
pic.line((150, 175), (346, 175), both=True); pic.line((470, 175), (696, 175), both=True)
pic.box(170, 25, 160, 62, ["Sensor davor"], "yellow"); pic.line((250, 87), (250, 171), dashed=True); pic.box(500, 25, 170, 62, ["Sensor dahinter"], "blue"); pic.line((585, 87), (585, 171), dashed=True)
pic.text(250, 265, "Tausende Meldungen am Tag", 15, True); pic.text(250, 290, "kaum etwas davon ist wichtig", 15)
pic.text(620, 265, "Ruhe ist der Normalfall", 15, True); pic.text(620, 290, "jede Meldung zählt: hier beginnen", 15)
pic.save(IMAGES / "sensorplatz.svg")
