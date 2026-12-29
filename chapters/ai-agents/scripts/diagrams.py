"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 350, "The loop of an agent", "The task goes to the program, the program asks the model, the model names a tool. The program calls the tool, and the result goes back to the model. Foreign text comes in with the result.")
pic.box(20, 60, 150, 80, ["Task", "from Mira"], "blue")
pic.box(270, 50, 200, 100, ["Program", "asks, checks,", "calls, logs"], "green")
pic.box(640, 60, 230, 80, ["Language model", "chooses the next step"], "yellow")
pic.line((170, 100), (266, 100))
pic.line((470, 80), (636, 80)); pic.text(553, 68, "text so far")
pic.line((636, 122), (474, 122)); pic.text(555, 146, '"send: …"')
pic.box(270, 240, 200, 80, ["Tools", "read, open, send"], "gray")
pic.line((330, 150), (330, 236)); pic.text(318, 200, "calls", anchor="end")
pic.line((410, 240), (410, 154)); pic.text(422, 200, "result", anchor="start")
pic.box(640, 240, 230, 80, ["Mail, web page, PDF", "foreign text"], "red")
pic.line((636, 280), (474, 280), color="red"); pic.text(555, 268, "comes in")
pic.text(20, 205, "Limits belong here:", 15, True, "start", "green"); pic.line((190, 188), (264, 146), color="green", dashed=True)
pic.save("agent-loop.svg")

pic = Drawing(900, 330, "Three properties of an agent", "Three boxes, private data, foreign text and a way out, all lead to one box: a stranger gets the data. Below each box stands how to take it away.")
for x, lines, without in ((20, ["Private data", "mailbox, folders"], ["an account of its own", "that sees little"]),
                          (320, ["Foreign text", "mail, web, PDF"], ["only documents", "of your own"]),
                          (620, ["A way out", "send, open, upload"], ["no sending, no", "foreign addresses"])):
    pic.box(x, 130, 260, 75, lines, "yellow")
    pic.line((x + 130, 130), (x + 130, 84), color="red")
    pic.box(x, 245, 260, 65, without, "green", 0); pic.line((x + 130, 245), (x + 130, 209), color="green")
pic.box(20, 20, 860, 60, ["All three together: a stranger gets the data"], "red")
pic.save("three-properties.svg")
