"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(760, 330, "Drei Kopien an zwei Orten", "Zu Hause liegen das Original und eine Festplatte in der Schublade. Eine dritte Kopie liegt außer Haus, bei Verwandten oder in einem Onlinespeicher.")
pic.box(10, 40, 470, 270, "", "gray", dashed=True)
pic.text(245, 28, "Zu Hause", 17, bold=True)
pic.box(35, 125, 170, 100, ["1. Original", "auf Telefon", "oder Rechner"], "blue")
pic.box(290, 125, 170, 100, ["2. Festplatte", "abgezogen, in", "der Schublade"], "green")
pic.box(540, 40, 210, 270, "", "gray", dashed=True)
pic.text(645, 28, "Außer Haus", 17, bold=True)
pic.box(560, 125, 170, 100, ["3. Kopie", "bei Verwandten", "oder online"], "green")
pic.line((205, 175), (286, 175), color="green")
pic.line((120, 225), (120, 270), (645, 270), (645, 229), color="green")
pic.save("three-copies.svg")
