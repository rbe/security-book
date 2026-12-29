"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 400, "Steps in a security incident", "Five steps: detect, contain, preserve evidence, recover, evaluate. Above are the tasks of the technicians, below those of management.")
s = ((["1. Detect"], ["begin a", "record,", "confirm"], ["be", "reachable,", "set the level"]), (["2. Contain"], ["disconnect,", "do not", "switch off"], ["order the", "shutdown"]), (["3. Evidence"], ["memory,", "logs,", "disks"], ["reports,", "complaint,", "professionals"]), (["4. Recover"], ["rebuild,", "restore data"], ["set the", "order,", "inform people"]), (["5. Evaluate"], ["cause and", "gaps"], ["commit", "money and", "dates"]))
pic.text(8, 95, "Technicians", 16, True, anchor="start"); pic.text(8, 330, "Management", 16, True, anchor="start")
for i, (t, o, u) in enumerate(s):
    x = 110 + i * 157
    pic.box(x, 40, 138, 95, o, "blue", 0); pic.box(x, 175, 138, 60, t, "red"); pic.box(x, 275, 138, 95, u, "yellow", 0)
    pic.line((x + 69, 135), (x + 69, 175), arrow=False); pic.line((x + 69, 235), (x + 69, 275), arrow=False)
    if i < 4: pic.line((x + 138, 205), (x + 153, 205))
pic.save("steps.svg")
