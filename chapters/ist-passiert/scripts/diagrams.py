"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(760, 190, "Die erste Stunde", "Fünf Schritte nacheinander: trennen, Geld sperren, Postfach sichern, andere warnen, aufschreiben und anzeigen.")
steps = [(["1. Trennen", "auflegen,", "Internet aus"], "red"), (["2. Geld", "116 116,", "dann die Bank"], "red"),
         (["3. Postfach", "von anderem", "Gerät aus"], "yellow"), (["4. Warnen", "Familie und", "Kontakte"], "yellow"),
         (["5. Notizen", "aufschreiben,", "anzeigen"], "green")]
for i, (lines, color) in enumerate(steps):
    x = 8 + i * 151
    pic.box(x, 15, 130, 100, lines, color)
    if i:
        pic.line((x - 21, 65), (x - 4, 65))
pic.line((8, 140), (742, 140), color="dark")
pic.text(65, 168, "sofort", 15)
pic.text(690, 168, "noch heute", 15)
pic.save("erste-stunde.svg")
