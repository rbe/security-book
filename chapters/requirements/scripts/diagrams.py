"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 460, "Threshold analysis", "Three questions in turn: standard case in the law, mandatory list, two or more criteria. One yes leads to the impact assessment, three times no to written reasons.")
for i, z in enumerate((["1. Standard case under", "Art. 35(3)?"], ["2. On the mandatory list", "of the authority?"], ["3. Two or more", "of the nine criteria?"])):
    y = 20 + i * 112
    pic.box(40, y, 290, 72, z, "blue", 2); pic.line((330, y + 36), (506, y + 36), color="red"); pic.text(418, y + 26, "yes", 15, True)
    pic.line((185, y + 72), (185, y + 108)); pic.text(200, y + 96, "no", 15, True, "start")
pic.box(510, 20, 350, 296, ["Impact assessment", "Describe", "Check the necessity", "Rate the risks for people", "Decide on measures", "", "Residual risk still high?", "Ask the authority before the start"], "red")
pic.box(40, 356, 290, 72, ["No DPIA", "Note reasons and date"], "green")
pic.box(510, 356, 350, 72, ["At every change", "check again"], "yellow"); pic.line((330, 392), (506, 392), dashed=True); pic.line((685, 316), (685, 352), dashed=True)
pic.save("dpia.svg")
