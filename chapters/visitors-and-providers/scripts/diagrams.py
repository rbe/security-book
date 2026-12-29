"""Draws the diagram of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 250, "Five stages with a service provider", "Choosing, agreeing, letting in, supervising and saying goodbye follow one another. Below each stage is what has to be there at the end.")
steps = [("Choose", "before the contract", "ten questions", "answered"), ("Agree", "at the signature", "answers", "in the contract"),
         ("Let in", "on the first day", "own account,", "second factor"), ("Supervise", "at every visit", "reason, name,", "date noted"),
         ("Say goodbye", "on the last day", "everything", "is blocked")]
for i, (name, english, first, second) in enumerate(steps):
    x = 15 + i * 178
    pic.box(x, 30, 158, 70, [name, english], "red" if i == 4 else "blue")
    pic.box(x, 135, 158, 80, [first, second], "yellow", bold=0)
    pic.line((x + 79, 100), (x + 79, 132))
    if i < 4:
        pic.line((x + 158, 65), (x + 176, 65))
pic.save("five-sections.svg")
