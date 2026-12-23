"""Draws the diagrams of chapter 20. Run all chapters with: make diagrams"""
import sys
from pathlib import Path

CHAPTER = Path(__file__).resolve().parents[1]
IMAGES = CHAPTER / "images"
sys.path.insert(0, str(CHAPTER.parents[1] / "tools"))
from svg import Drawing

pic = Drawing(900, 400, "Ablauf bei einem Sicherheitsvorfall", "Fünf Schritte: erkennen, eindämmen, Spuren sichern, wiederherstellen, auswerten. Oben die Aufgaben der Technik, unten die der Leitung.")
s = (("1. Erkennen", ["Protokoll", "beginnen,", "bestätigen"], ["erreichbar", "sein, Stufe", "festlegen"]), ("2. Eindämmen", ["trennen,", "nicht", "ausschalten"], ["Abschaltung", "anordnen"]), ("3. Sichern", ["Speicher,", "Protokolle,", "Platten"], ["Meldungen,", "Anzeige,", "Fachleute"]), ("4. Herstellen", ["neu aufbauen,", "Daten zurück"], ["Reihenfolge", "festlegen,", "informieren"]), ("5. Auswerten", ["Ursache und", "Lücken"], ["Geld und", "Termine", "zusagen"]))
pic.text(28, 95, "Technik", 16, True, anchor="start"); pic.text(28, 330, "Leitung", 16, True, anchor="start")
for i, (t, o, u) in enumerate(s):
    x = 110 + i * 157
    pic.box(x, 40, 138, 95, o, "blue", 0); pic.box(x, 175, 138, 60, t, "red"); pic.box(x, 275, 138, 95, u, "yellow", 0)
    pic.line((x + 69, 135), (x + 69, 175), arrow=False); pic.line((x + 69, 235), (x + 69, 275), arrow=False)
    if i < 4: pic.line((x + 138, 205), (x + 153, 205))
pic.save(IMAGES / "ablauf.svg")
