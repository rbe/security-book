"""Draws the diagrams of chapter 6. Run all chapters with: make diagrams"""
import sys
from pathlib import Path

CHAPTER = Path(__file__).resolve().parents[1]
IMAGES = CHAPTER / "images"
sys.path.insert(0, str(CHAPTER.parents[1] / "tools"))
from svg import Drawing

pic = Drawing(880, 330, "Drei Messpunkte", "Ein Paket geht vom Client zur Firewall und weiter zum Server. Gemessen wird beim Client, an beiden Seiten der Firewall und beim Server.")
pic.box(20, 60, 150, 80, ["admin", "Client"], "blue"); pic.box(350, 60, 180, 80, ["fw", "Firewall"], "red"); pic.box(710, 60, 150, 80, ["web", "Server"], "green")
pic.line((170, 100), (346, 100)); pic.line((530, 100), (706, 100), dashed=True)
pic.text(258, 88, "Anfrage", 15); pic.text(618, 88, "kommt sie an?", 15); pic.text(320, 124, "vio0", 15); pic.text(556, 124, "vio2", 15)
for x, n, t in ((95, "A", ["Messpunkt A", "Verlässt die Anfrage", "den Rechner?"]), (440, "B", ["Messpunkt B", "Hinein an vio0,", "hinaus an vio2?"]), (785, "C", ["Messpunkt C", "Kommt sie an?", "Antwortet er?"])):
    w = 175 if n != "B" else 180
    xx = min(max(x - w / 2, 8), 880 - w - 8)
    pic.line((x, 208), (x, 146)); pic.box(xx, 210, w, 100, t, "yellow")
pic.save(IMAGES / "messpunkte.svg")
