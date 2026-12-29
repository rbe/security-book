"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 470, "Four questions before every test", "Four questions from top to bottom: permission, scope, outage and data. Four times yes leads to the test. One no or one I do not know always leads to: do not begin yet, clear it up.")
for i, (question, detail) in enumerate((
        ("1. Permission", "Is it mine, or do I have it in writing?"),
        ("2. Scope", "Are addresses and systems settled?"),
        ("3. Outage", "Can somebody help at once?"),
        ("4. Data", "Is it clear what happens to it?"))):
    y = 20 + i * 92
    pic.box(40, y, 440, 62, [question, detail], "blue")
    pic.line((480, y + 31), (616, y + 31), color="red"); pic.text(548, y + 21, "no", 15, True)
    pic.line((260, y + 62), (260, y + 88)); pic.text(274, y + 82, "yes", 15, True, "start")
pic.box(620, 20, 240, 338, ["Do not begin yet", "", "First clear up:", "Who may permit it?", "What is missing in the form?", "", '"I do not know"', "counts as no"], "red")
pic.box(40, 388, 440, 62, ["Test", "only within the agreed scope"], "green")
pic.save("four-questions.svg")
