"""Draws the diagrams of chapter 13. Run all chapters with: make diagrams"""
import sys
from pathlib import Path

CHAPTER = Path(__file__).resolve().parents[1]
IMAGES = CHAPTER / "images"
sys.path.insert(0, str(CHAPTER.parents[1] / "tools"))
from svg import Drawing

pic = Drawing(880, 380, "Netzfirewall und Host-Firewall", "Der befallene Rechner A erreicht Rechner B im selben LAN direkt. Nur die Host-Firewall auf B stoppt ihn. Zur DMZ steht die Netzfirewall dazwischen.")
pic.raw('<rect x="15" y="15" width="450" height="350" rx="10" fill="#eef5fc" stroke="#1d4e89" stroke-width="2"/>'); pic.text(240, 42, "LAN, eine Zone", 16, True)
pic.box(40, 60, 190, 90, ["Rechner A", "befallen"], "red"); pic.box(250, 255, 190, 90, ["Rechner B", "mit Host-Firewall"], "green"); pic.box(40, 255, 190, 90, ["Rechner C", "ohne Host-Firewall"], "yellow")
pic.line((95, 150), (95, 251), color="#9b2c1f"); pic.text(108, 208, "erreicht", 15, anchor="start"); pic.line((230, 120), (345, 120), (345, 225), color="#9b2c1f"); pic.cross(345, 238)
pic.box(520, 60, 130, 90, ["fw", "Netzfirewall"], "red"); pic.box(720, 60, 140, 90, ["DMZ", "web"], "yellow"); pic.line((230, 85), (516, 85), color="#9b2c1f"); pic.line((650, 105), (716, 105), color="#9b2c1f", dashed=True); pic.cross(684, 105)
pic.text(670, 210, "Die Netzfirewall sieht den", 15, italic=True); pic.text(670, 232, "Verkehr im LAN nie", 15, italic=True)
pic.save(IMAGES / "netz-und-host.svg")
