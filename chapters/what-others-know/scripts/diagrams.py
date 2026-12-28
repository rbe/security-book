"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(760, 300, "Drei Quellen, ein Bild von dir", "Was du selbst teilst, was andere über dich teilen und was nebenbei entsteht, ergibt zusammen ein Bild von dir. Werbung, Firmen, Betrüger und Bekannte benutzen es.")
sources = [(["Du selbst", "Fotos, Beiträge, KI-Chat"], "blue"), (["Andere", "Familie, Verein, Bekannte"], "yellow"),
           (["Nebenbei", "Cookies, Werbe-ID, Standort"], "gray")]
for i, (lines, color) in enumerate(sources):
    y = 15 + i * 95
    pic.box(10, y, 240, 76, lines, color)
    pic.line((250, y + 38), (316, 118 + i * 32))
pic.box(320, 95, 150, 110, ["Ein Bild", "von dir"], "red")
pic.line((470, 150), (536, 150))
pic.box(540, 75, 210, 150, ["Wer es benutzt", "Werbung, Firmen,", "Betrüger,", "Frau Brandt"], "white")
pic.save("three-sources.svg")
