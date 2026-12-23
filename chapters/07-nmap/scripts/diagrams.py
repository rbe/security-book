"""Draws the diagrams of chapter 7. Run all chapters with: make diagrams"""
import sys
from pathlib import Path

CHAPTER = Path(__file__).resolve().parents[1]
IMAGES = CHAPTER / "images"
sys.path.insert(0, str(CHAPTER.parents[1] / "tools"))
from svg import Drawing

pic = Drawing(880, 360, "Portzustände bei nmap", "Tabelle in Bildform: Auf SYN folgt SYN-ACK, nmap meldet open. Auf SYN folgt RST, nmap meldet closed. Auf SYN folgt nichts, nmap meldet filtered.")
for x, t in ((110, "nmap fragt"), (440, "Antwort"), (755, "nmap meldet")): pic.text(x, 30, t, 16, True)
for i, (a, z1, c, e, f) in enumerate((("SYN-ACK vom Ziel", "open", "green", "Programm lauscht", "#2f6b3a"), ("RST vom Ziel", "closed", "yellow", "kein Programm", "#334155"), ("keine oder Fehlermeldung", "filtered", "red", "etwas steht davor", "#9b2c1f"))):
    y = 50 + i * 102
    pic.box(20, y, 180, 80, "SYN", "blue"); pic.box(320, y, 240, 80, a, c, 0, dashed=i == 2); pic.box(660, y, 190, 80, [z1, e], c)
    pic.line((200, y + 40), (316, y + 40)); pic.line((560, y + 40), (656, y + 40), color=f)
pic.save(IMAGES / "portzustaende.svg")
