"""Draws the diagrams of this chapter. Run all chapters with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 470, "Vier Fragen vor jedem Test", "Vier Fragen von oben nach unten: Erlaubnis, Umfang, Ausfall und Daten. Viermal Ja führt zum Test. Ein Nein oder ein Weiß ich nicht führt jedes Mal zu Noch nicht anfangen, sondern klären.")
for i, (question, detail) in enumerate((
        ("1. Erlaubnis", "Gehört es mir, oder habe ich es schriftlich?"),
        ("2. Umfang (scope)", "Stehen Adressen und Systeme fest?"),
        ("3. Ausfall", "Kann jemand sofort helfen?"),
        ("4. Daten", "Ist geklärt, was mit ihnen geschieht?"))):
    y = 20 + i * 92
    pic.box(40, y, 440, 62, [question, detail], "blue")
    pic.line((480, y + 31), (616, y + 31), color="red"); pic.text(548, y + 21, "nein", 15, True)
    pic.line((260, y + 62), (260, y + 88)); pic.text(274, y + 82, "ja", 15, True, "start")
pic.box(620, 20, 240, 338, ["Noch nicht anfangen", "", "Erst klären:", "Wer darf erlauben?", "Was fehlt im Formular?", "", "„Weiß ich nicht“", "zählt als nein"], "red")
pic.box(40, 388, 440, 62, ["Testen", "nur im vereinbarten Umfang"], "green")
pic.save("vier-fragen.svg")
