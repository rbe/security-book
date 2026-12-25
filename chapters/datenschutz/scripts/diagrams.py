"""Draws the diagrams of this chapter. Run all chapters with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 400, "Zwei Blickwinkel auf dieselben Daten", "Links fragt die IT-Sicherheit nach dem Schaden für die Organisation, rechts der Datenschutz nach dem Schaden für die Menschen. In der Mitte stehen gemeinsame Maßnahmen.")
pic.text(140, 30, "IT-Sicherheit", 17, True); pic.text(450, 30, "Gemeinsam", 17, True); pic.text(760, 30, "Datenschutz", 17, True)
pic.box(20, 50, 240, 90, ["Schützt die Organisation", "Was passiert uns?"], "blue"); pic.box(640, 50, 240, 90, ["Schützt die Menschen", "Was passiert ihnen?"], "green")
pic.box(330, 50, 240, 150, ["Dieselben Daten", "Vertraulichkeit", "Integrität", "Verfügbarkeit"], "yellow")
pic.line((260, 95), (326, 95)); pic.line((640, 95), (574, 95))
pic.box(20, 230, 240, 130, ["Nur hier", "Baupläne, Rezepte", "Schaden für den Betrieb"], "blue", dashed=True)
pic.box(330, 230, 240, 130, ["Gleiche Maßnahmen", "Verschlüsselung", "Zugriffsrechte", "Datensicherung"], "white")
pic.box(640, 230, 240, 130, ["Nur hier", "Zweck, Sparsamkeit", "Transparenz", "Rechte der Betroffenen"], "green", dashed=True)
pic.save("zwei-blickwinkel.svg")
