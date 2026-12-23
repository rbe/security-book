"""Draws the diagrams of chapter 18. Run all chapters with: make diagrams"""
import sys
from pathlib import Path

CHAPTER = Path(__file__).resolve().parents[1]
IMAGES = CHAPTER / "images"
sys.path.insert(0, str(CHAPTER.parents[1] / "tools"))
from svg import Drawing

pic = Drawing(900, 430, "Weg einer Webanfrage und die zehn Risiken", "Browser, Webproxy, Anwendung, Datenbank. Unter jeder Station stehen die Risiken, die dort entstehen.")
pic.box(15, 50, 140, 90, ["Browser", "nicht vertrauen"], "red"); pic.box(225, 50, 150, 90, ["Webproxy", "TLS endet hier"], "yellow"); pic.box(445, 50, 210, 90, ["Anwendung", "prüft und entscheidet"], "blue"); pic.box(735, 50, 150, 90, ["Datenbank"], "green")
pic.line((155, 95), (221, 95)); pic.line((375, 95), (441, 95)); pic.line((655, 95), (731, 95))
pic.box(195, 190, 210, 75, ["A02 Einrichtung", "A04 Verschlüsselung"], "white", 0); pic.line((300, 140), (300, 190), arrow=False, dashed=True)
pic.box(435, 190, 230, 145, ["A01 Darf die Person das?", "A07 Ist sie es wirklich?", "A08 Unverändert?", "A10 Was bei Fehlern?"], "white", 0); pic.line((550, 140), (550, 190), arrow=False, dashed=True)
pic.box(695, 190, 190, 75, ["A05 Eingabe wird", "zum Befehl"], "white", 0); pic.line((790, 140), (790, 190), arrow=False, dashed=True)
pic.box(15, 365, 870, 48, "Betrifft alles: A03 fremde Bestandteile, A06 der Entwurf, A09 Protokolle und Alarme", "gray", 0)
pic.save(IMAGES / "anfrageweg.svg")
