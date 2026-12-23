"""Draws the diagrams of chapter 17. Run all chapters with: make diagrams"""
import sys
from pathlib import Path

CHAPTER = Path(__file__).resolve().parents[1]
IMAGES = CHAPTER / "images"
sys.path.insert(0, str(CHAPTER.parents[1] / "tools"))
from svg import Drawing

pic = Drawing(880, 470, "Entscheidungsweg für Warnmeldungen", "Vier Fragen nacheinander: Haben wir das, trifft es zu, kommt jemand heran, wird es ausgenutzt. Jede Antwort führt zu einer Frist.")
f = ((["1. Haben wir das?"], "nein", ["Fertig"], "green"), (["2. Trifft es auf Version", "und Einstellung zu?"], "nein", ["Fertig, kurz notieren"], "green"), (["3. Kommen Fremde heran?", "(Internet, Gastnetz)"], "nein", ["Schwerwiegend: 2 Wochen", "sonst reguläres Update"], "blue"), (["4. Wird es schon", "ausgenutzt?"], "nein", ["Schwerwiegend: 3 Tage", "sonst reguläres Update"], "yellow"))
for i, (fr, n, z, c) in enumerate(f):
    y = 20 + i * 92
    pic.box(60, y, 290, 62, fr, "gray"); pic.line((350, y + 31), (516, y + 31)); pic.text(433, y + 22, n, 15); pic.box(520, y, 300, 62, z, c)
    pic.line((205, y + 62), (205, y + 88)); pic.text(222, y + 81, "ja", 15, anchor="start")
pic.box(60, 388, 290, 62, ["Sofort handeln"], "red"); pic.line((350, 419), (516, 419)); pic.box(520, 388, 300, 62, ["Danach prüfen:", "War schon jemand da?"], "red")
pic.save(IMAGES / "entscheidung.svg")
