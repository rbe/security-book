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

pic = Drawing(900, 610, "Gemeinsame Risikoanalyse", "Erst wird das Vorhaben beschrieben und rechtlich geprüft. Danach werden gemeinsame Szenarien getrennt für Organisation und Menschen bewertet. Beide Bewertungen führen zu einer Maßnahmenliste. Für das Restrisiko gelten zwei verschiedene Regeln.")
pic.box(270, 15, 360, 62, ["1. Einmal beschreiben", "Daten, Systeme, Beteiligte"], "yellow")
pic.line((450, 77), (450, 101))
pic.box(270, 105, 360, 62, ["2. Rechtlich erlaubt?", "Zweck, Art. 6, bei Bedarf Art. 9 und 10"], "yellow")
pic.line((630, 136), (696, 136), color="#9b2c1f"); pic.text(662, 126, "nein", 15, True)
pic.box(700, 105, 185, 62, ["Stopp", "Vorhaben ändern"], "red")
pic.line((450, 167), (450, 191)); pic.text(464, 184, "ja", 15, True, "start")
pic.box(270, 195, 360, 62, ["3. Szenarien sammeln", "auch: Alles läuft wie geplant"], "yellow")
pic.line((270, 226), (190, 226), (190, 285)); pic.line((630, 226), (710, 226), (710, 285))
pic.box(20, 289, 340, 76, ["4a. Schaden für die Organisation", "gering, mittel oder hoch"], "blue")
pic.box(540, 289, 340, 76, ["4b. Schaden für die Menschen", "gering, mittel oder hoch"], "green")
pic.text(450, 332, "kein Mittelwert", 15, True)
pic.line((190, 365), (190, 416), (266, 416)); pic.line((710, 365), (710, 416), (634, 416))
pic.box(270, 385, 360, 62, ["5. Eine Maßnahmenliste", "Schafft eine davon ein neues Risiko?"], "yellow")
pic.line((270, 435), (190, 435), (190, 493)); pic.line((630, 435), (710, 435), (710, 493))
pic.box(20, 497, 340, 98, ["6a. Restrisiko der Organisation", "Die Leitung darf es annehmen,", "schriftlich und mit Termin"], "blue")
pic.box(540, 497, 340, 98, ["6b. Restrisiko der Menschen", "Hoch: ändern, aufgeben", "oder vorher die Aufsicht fragen"], "green")
pic.save(IMAGES / "gemeinsame-analyse.svg")
