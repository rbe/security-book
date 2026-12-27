"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(760, 210, "Was tun, wenn das Telefon weg ist?", "Vier Schritte in fester Reihenfolge: anrufen, orten und sperren, SIM-Karte sperren, Konten und Anzeige. Die ersten zwei brauchen ein Telefon, das online ist.")
steps = [(["1. Anrufen", "Geht jemand ran?"], "green"), (["2. Sperren", "orten und als", "verloren markieren"], "green"),
         (["3. SIM-Karte", "Anbieter oder", "116 116"], "yellow"), (["4. Konten", "Postfach, Bank,", "Anzeige"], "blue")]
for i, (lines, color) in enumerate(steps):
    x = 15 + i * 188
    pic.box(x, 20, 166, 100, lines, color)
    if i:
        pic.line((x - 22, 70), (x - 4, 70))
pic.line((15, 145), (369, 145), arrow=False, color="green")
pic.text(192, 172, "geht nur, solange es online ist", 15)
pic.save("telefon-weg.svg")
