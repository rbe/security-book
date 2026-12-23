"""Draws the diagrams of chapter 10. Run all chapters with: make diagrams"""
import sys
from pathlib import Path

CHAPTER = Path(__file__).resolve().parents[1]
IMAGES = CHAPTER / "images"
sys.path.insert(0, str(CHAPTER.parents[1] / "tools"))
from svg import Drawing

pic = Drawing(900, 500, "Fehlersuche an pf", "Entscheidungsbaum: Kommt das Paket an, sperrt pf es, geht es hinaus, kommt eine Antwort. Jede Abzweigung nennt die Ursache.")
for i, (f, n, u) in enumerate((("Kommt das Paket an der Firewall an?", "nein", ["Vor der Firewall suchen", "Route, Kabel, Zielname"]), ("Steht eine Sperre in pflog?", "ja", ["Genannte Regel prüfen", "Reihenfolge, Tabelle"]),
    ("Geht es an der anderen Seite hinaus?", "nein", ["Sperre ohne log oder", "Weiterleitung aus"]), ("Kommt eine Antwort zurück?", "nein", ["Hinter der Firewall suchen", "Dienst, Rückweg"]))):
    y = 15 + i * 108
    pic.box(30, y, 380, 68, f, "blue", 0, 16); pic.box(580, y, 290, 68, u, "yellow")
    pic.line((410, y + 34), (576, y + 34)); pic.text(493, y + 24, n, 15, True)
    pic.line((220, y + 68), (220, y + 104)); pic.text(232, y + 92, "ja" if n == "nein" else "nein", 15, True, "start")
pic.box(30, 447, 380, 42, "Netz in Ordnung: Anwendung prüfen", "green", 0)
pic.save(IMAGES / "fehlersuche.svg")

pic = Drawing(880, 380, "Zwei Firewalls mit CARP und pfsync", "Das LAN benutzt die gemeinsame Adresse 10.10.10.1. Firewall A ist aktiv, Firewall B steht bereit. Beide gleichen über pfsync die Zustände ab.")
pic.box(20, 145, 170, 90, ["LAN", "Gateway 10.10.10.1"], "blue"); pic.box(350, 30, 200, 100, ["Firewall A", "aktiv"], "green"); pic.box(350, 250, 200, 100, ["Firewall B", "in Reserve"], "gray", dashed=True); pic.box(700, 145, 160, 90, ["Andere Netze", "DMZ, Internet"], "yellow")
pic.line((190, 175), (270, 175), (270, 80), (346, 80), color="#2f6b3a"); pic.line((550, 80), (780, 80), (780, 141), color="#2f6b3a")
pic.line((190, 210), (270, 210), (270, 300), (346, 300), dashed=True); pic.line((550, 300), (780, 300), (780, 239), dashed=True)
pic.line((450, 134), (450, 246), both=True); pic.text(465, 186, "pfsync:", 15, True, "start"); pic.text(465, 206, "Zustände abgleichen", 15, anchor="start")
pic.save(IMAGES / "carp.svg")
