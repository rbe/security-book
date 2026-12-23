"""Draws the diagrams of chapter 3. Run all chapters with: make diagrams"""
import sys
from pathlib import Path

CHAPTER = Path(__file__).resolve().parents[1]
IMAGES = CHAPTER / "images"
sys.path.insert(0, str(CHAPTER.parents[1] / "tools"))
from svg import Drawing

pic = Drawing(900, 400, "Zwei Blickwinkel auf dieselben Daten", "Links fragt die IT-Sicherheit nach dem Schaden für die Organisation, rechts der Datenschutz nach dem Schaden für die Menschen. In der Mitte stehen gemeinsame Maßnahmen.")
pic.text(140, 30, "IT-Sicherheit", 17, True); pic.text(450, 30, "Gemeinsam", 17, True); pic.text(760, 30, "Datenschutz", 17, True)
pic.box(20, 50, 240, 90, ["Schützt die Organisation", "Was passiert uns?"], "blue"); pic.box(640, 50, 240, 90, ["Schützt die Menschen", "Was passiert ihnen?"], "green")
pic.box(330, 50, 240, 150, ["Dieselben Daten", "Vertraulichkeit", "Integrität", "Verfügbarkeit"], "yellow")
pic.line((260, 95), (326, 95)); pic.line((640, 95), (574, 95))
pic.box(20, 230, 240, 130, ["Nur hier", "Baupläne, Rezepte", "Schaden für den Betrieb"], "blue", dashed=True)
pic.box(330, 230, 240, 130, ["Gleiche Maßnahmen", "Verschlüsselung", "Zugriffsrechte", "Datensicherung"], "white")
pic.box(640, 230, 240, 130, ["Nur hier", "Zweck, Sparsamkeit", "Transparenz", "Rechte der Betroffenen"], "green", dashed=True)
pic.save(IMAGES / "zwei-blickwinkel.svg")

pic = Drawing(900, 460, "Schwellwertanalyse", "Drei Fragen nacheinander: gesetzlicher Regelfall, Muss-Liste, zwei oder mehr Kriterien. Ein Ja führt zur Folgenabschätzung, dreimal Nein zur schriftlichen Begründung.")
for i, z in enumerate((["1. Regelfall nach", "Art. 35 Abs. 3?"], ["2. Auf der Muss-Liste", "der Aufsicht?"], ["3. Zwei oder mehr", "der neun Kriterien?"])):
    y = 20 + i * 112
    pic.box(40, y, 290, 72, z, "blue", 2); pic.line((330, y + 36), (506, y + 36), color="#9b2c1f"); pic.text(418, y + 26, "ja", 15, True)
    pic.line((185, y + 72), (185, y + 108)); pic.text(200, y + 96, "nein", 15, True, "start")
pic.box(510, 20, 350, 296, ["Folgenabschätzung", "Beschreiben", "Notwendigkeit prüfen", "Risiken für Menschen bewerten", "Maßnahmen festlegen", "", "Restrisiko noch hoch?", "Aufsicht vor dem Start fragen"], "red")
pic.box(40, 356, 290, 72, ["Keine DSFA", "Begründung und Datum notieren"], "green")
pic.box(510, 356, 350, 72, ["Bei jeder Änderung", "erneut prüfen"], "yellow"); pic.line((330, 392), (506, 392), dashed=True); pic.line((685, 316), (685, 352), dashed=True)
pic.save(IMAGES / "dsfa.svg")
