"""Draws the diagrams of chapter 15. Run all chapters with: make diagrams"""
import sys
from pathlib import Path

CHAPTER = Path(__file__).resolve().parents[1]
IMAGES = CHAPTER / "images"
sys.path.insert(0, str(CHAPTER.parents[1] / "tools"))
from svg import Drawing

pic = Drawing(880, 400, "Angriffsfläche vor und nach der Härtung", "Links ein Server mit sechs Zugängen von außen, rechts derselbe Server mit zwei Zugängen. Vier wurden entfernt oder gesperrt.")
pic.text(215, 30, "Vorher", 18, True); pic.text(660, 30, "Nachher", 18, True)
before = ("SSH mit Passwort", "Webdienst", "alter Druckdienst", "Datenbank offen", "Konto von früher", "fehlende Updates")
for i, z in enumerate(before):
    y = 50 + i * 56
    pic.box(15, y, 200, 42, z, "red"); pic.line((215, y + 21), (291, y + 21), color="#9b2c1f")
pic.box(295, 50, 120, 322, ["Server"], "gray")
after = (("SSH mit Schlüssel", 1), ("Webdienst", 1), ("Druckdienst entfernt", 0), ("Datenbank nur lokal", 0), ("Konto gesperrt", 0), ("Updates laufen selbst", 0))
for i, (z, remains) in enumerate(after):
    y = 50 + i * 56
    pic.box(460, y, 210, 42, z, "yellow" if remains else "green", bool(remains), dashed=not remains)
    if remains: pic.line((670, y + 21), (741, y + 21))
pic.box(745, 50, 120, 322, ["Server"], "gray")
pic.save(IMAGES / "angriffsflaeche.svg")
