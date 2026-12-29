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

pic = Drawing(900, 610, "Shared risk analysis", "First the project is described and checked legally. After that, shared scenarios are rated separately for organization and people. Both ratings lead to one list of measures. Two different rules apply to the residual risk.")
pic.box(270, 15, 360, 62, ["1. Describe once", "Data, systems, people involved"], "yellow")
pic.line((450, 77), (450, 101))
pic.box(270, 105, 360, 62, ["2. Legally allowed?", "Purpose, Art. 6, if needed Art. 9 and 10"], "yellow")
pic.line((630, 136), (696, 136), color="red"); pic.text(662, 126, "no", 15, True)
pic.box(700, 105, 185, 62, ["Stop", "change the project"], "red")
pic.line((450, 167), (450, 191)); pic.text(464, 184, "yes", 15, True, "start")
pic.box(270, 195, 360, 62, ["3. Collect scenarios", "also: everything runs as planned"], "yellow")
pic.line((270, 226), (190, 226), (190, 285)); pic.line((630, 226), (710, 226), (710, 285))
pic.box(20, 289, 340, 76, ["4a. Damage to the organization", "low, medium or high"], "blue")
pic.box(540, 289, 340, 76, ["4b. Harm to people", "low, medium or high"], "green")
pic.text(450, 332, "no average", 15, True)
pic.line((190, 365), (190, 416), (266, 416)); pic.line((710, 365), (710, 416), (634, 416))
pic.box(270, 385, 360, 62, ["5. One list of measures", "Does one of them create a new risk?"], "yellow")
pic.line((270, 435), (190, 435), (190, 493)); pic.line((630, 435), (710, 435), (710, 493))
pic.box(20, 497, 340, 98, ["6a. Residual risk of the organization", "Management may accept it,", "in writing and with a date"], "blue")
pic.box(540, 497, 340, 98, ["6b. Residual risk of the people", "High: change, give up", "or ask the authority first"], "green")
pic.save("joint-analysis.svg")

pic = Drawing(900, 580, "Working with the Standard Data Protection Model", "Six steps from top to bottom: prepare, break down, determine the protection requirement, set target values, choose measures, implement and measure. On the right is what each step contributes to the shared table. A deviation leads from the last step back to the second.")
pic.text(290, 28, "Step in the SDM", 17, True); pic.text(710, 28, "Contributes to the shared table", 17, True)
for i, (step, detail, result, color) in enumerate((
        ("1. Prepare", "Purpose, its limits, legal basis", ["Permission", "otherwise stop"], "red"),
        ("2. Break down", "Phases, data, systems, processes", ["Rows", "What can happen?"], "yellow"),
        ("3. Determine the requirement", "Risk without measures", ['Column "People"', "low, medium or high"], "green"),
        ("4. Set target values", "for each of the seven goals", ['Column "Proof"', "how you recognize success"], "yellow"),
        ("5. Choose measures", "Chapter D1 and modules", ['Column "Measure"', "with person and date"], "yellow"),
        ("6. Implement and measure", "Compare target and actual", ['Column "Proof"', "measured actual value"], "yellow"))):
    y = 45 + i * 88
    pic.box(120, y, 340, 62, [step, detail], "blue"); pic.box(560, y, 300, 62, result, color)
    pic.line((460, y + 31), (556, y + 31), dashed=True)
    if i < 5:
        pic.line((290, y + 62), (290, y + 84))
pic.line((120, 516), (50, 516), (50, 164), (116, 164), color="red"); pic.text(85, 335, "devi-", 15, True); pic.text(85, 355, "ates", 15, True)
pic.save("sdm-steps.svg")
