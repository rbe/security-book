"""Draws the diagrams of chapter 11. Run all chapters with: make diagrams"""
import sys
from pathlib import Path

CHAPTER = Path(__file__).resolve().parents[1]
IMAGES = CHAPTER / "images"
sys.path.insert(0, str(CHAPTER.parents[1] / "tools"))
from svg import Drawing

pic = Drawing(900, 300, "Was der Tunnel schützt", "Laptop und Firewall sind durch einen verschlüsselten Tunnel über das Internet verbunden. Hinter der Firewall läuft der Verkehr im internen Netz weiter und wird von pf geprüft.")
pic.box(20, 95, 150, 100, ["Laptop", "10.10.40.2"], "blue"); pic.box(490, 95, 150, 100, ["fw", "Tunnelende, pf"], "red"); pic.box(740, 95, 140, 100, ["web", "10.10.30.10"], "green")
pic.raw('<rect x="170" y="112" width="320" height="66" fill="#e3f1e5" stroke="#2f6b3a" stroke-width="2"/>')
pic.line((174, 145), (486, 145), color="#2f6b3a"); pic.text(330, 134, "verschlüsselt durch fremde Netze", 15); pic.line((640, 145), (736, 145)); pic.text(688, 132, "Regel 8", 15)
pic.text(330, 215, "Lauscher sieht nur UDP an Port 51820", 15, italic=True); pic.text(688, 225, "hier gelten die", 15, italic=True); pic.text(688, 245, "normalen Regeln", 15, italic=True)
pic.save(IMAGES / "tunnel.svg")

pic = Drawing(900, 360, "Fernzugang und Standortkopplung", "Links verbinden sich zwei einzelne Geräte mit der Firewall des Büros. Rechts verbinden zwei Firewalls ihre Netze dauerhaft.")
pic.text(215, 28, "Fernzugang", 17, True); pic.text(675, 28, "Standortkopplung", 17, True)
pic.box(20, 60, 140, 70, ["Laptop", "unterwegs"], "blue"); pic.box(20, 230, 140, 70, ["Telefon", "zu Hause"], "blue"); pic.box(290, 60, 130, 240, ["Firewall", "Büro"], "red")
pic.line((160, 95), (286, 95), color="#2f6b3a"); pic.line((160, 265), (286, 265), color="#2f6b3a"); pic.text(223, 82, "Tunnel", 15); pic.text(223, 252, "Tunnel", 15)
pic.box(480, 60, 160, 70, ["Netz Büro", "10.10.10.0/24"], "blue"); pic.box(480, 230, 160, 70, ["Firewall", "Büro"], "red"); pic.box(720, 60, 160, 70, ["Netz Zweigstelle", "10.20.10.0/24"], "blue"); pic.box(720, 230, 160, 70, ["Firewall", "Zweigstelle"], "red")
pic.line((560, 134), (560, 226), both=True); pic.line((800, 134), (800, 226), both=True); pic.line((644, 265), (716, 265), both=True, color="#2f6b3a"); pic.text(680, 252, "Tunnel", 15)
pic.text(215, 340, "Geräte verbinden sich einzeln", 15, italic=True); pic.text(680, 340, "Rechner merken nichts davon", 15, italic=True)
pic.save(IMAGES / "vpn-arten.svg")
