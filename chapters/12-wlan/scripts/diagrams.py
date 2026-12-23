"""Draws the diagrams of chapter 12. Run all chapters with: make diagrams"""
import sys
from pathlib import Path

CHAPTER = Path(__file__).resolve().parents[1]
IMAGES = CHAPTER / "images"
sys.path.insert(0, str(CHAPTER.parents[1] / "tools"))
from svg import Drawing

pic = Drawing(900, 360, "Zwei Funknetze, zwei Zonen", "Ein Zugangspunkt strahlt Büro-WLAN und Gast-WLAN aus. Über ein Kabel mit zwei VLANs gelangen sie getrennt zur Firewall. Gäste erreichen nur das Internet.")
pic.box(20, 50, 150, 80, ["Notebook", "WLAN Büro"], "blue"); pic.box(20, 230, 150, 80, ["Besucher", "WLAN Gast"], "gray"); pic.box(250, 50, 130, 260, ["Zugangspunkt", "zwei Netze"], "yellow"); pic.box(520, 50, 130, 260, ["fw", "pf"], "red")
pic.box(740, 50, 140, 80, ["LAN", "Server, Drucker"], "green"); pic.box(740, 230, 140, 80, ["Internet"], "gray")
pic.line((170, 90), (246, 90), dashed=True); pic.line((170, 270), (246, 270), dashed=True)
pic.line((380, 90), (516, 90)); pic.line((380, 270), (516, 270)); pic.text(448, 78, "VLAN 10", 15); pic.text(448, 258, "VLAN 20", 15)
pic.line((650, 90), (736, 90), color="#2f6b3a"); pic.line((650, 270), (736, 270), color="#2f6b3a"); pic.line((650, 235), (735, 135), color="#9b2c1f", dashed=True); pic.cross(690, 188)
pic.save(IMAGES / "wlan-zonen.svg")
