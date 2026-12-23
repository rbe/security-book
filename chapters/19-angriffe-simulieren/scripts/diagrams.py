"""Draws the diagrams of chapter 19. Run all chapters with: make diagrams"""
import sys
from pathlib import Path

CHAPTER = Path(__file__).resolve().parents[1]
IMAGES = CHAPTER / "images"
sys.path.insert(0, str(CHAPTER.parents[1] / "tools"))
from svg import Drawing

pic = Drawing(900, 400, "Angriffskette mit Erkennung und Abwehr", "Vier Angriffsschritte nebeneinander: Passwortraten, Schwachstelle ausnutzen, Bewegung zwischen Zonen, Datenabfluss. Darunter steht je eine Erkennung und eine Abwehr.")
pic.text(12, 75, "Angriff", 16, True, anchor="start"); pic.text(12, 200, "Erkennung", 16, True, anchor="start"); pic.text(12, 330, "Abwehr", 16, True, anchor="start")
for i, (a, e, w) in enumerate(((["Passwortraten"], ["Fehlversuche,", "dann ein Erfolg", "Kapitel 16"], ["nur Schlüssel,", "Verbindungsgrenze", "Kapitel 10 und 15"]),
    (["Schwachstelle", "ausnutzen"], ["ungewohntes", "Verhalten des", "Dienstes", "Kapitel 16"], ["Updates, wenige", "Dienste und Rechte", "Kapitel 15 und 17"]),
    (["Bewegung", "zwischen Zonen"], ["laut Matrix", "unmögliche", "Verbindung", "Kapitel 10 und 16"], ["Zonen und", "Host-Firewalls", "Kapitel 8 bis 14"]),
    (["Datenabfluss"], ["Menge, Ziel", "und Uhrzeit", "Kapitel 16"], ["ausgehend nur", "das Nötige", "Kapitel 8 und 9"]))):
    x = 115 + i * 196
    pic.box(x, 30, 172, 80, a, "red", 2); pic.box(x, 145, 172, 105, e, "yellow", 0); pic.box(x, 280, 172, 95, w, "green", 0)
    pic.line((x + 86, 110), (x + 86, 145), arrow=False, dashed=True); pic.line((x + 86, 250), (x + 86, 280), arrow=False, dashed=True)
    if i < 3: pic.line((x + 172, 70), (x + 192, 70))
pic.save(IMAGES / "angriffskette.svg")
