"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 330, "From the event to the human", "Six links: event, recording, collection point, rule, notification, action. Below each one is what can go wrong.")
k = ((["Event", "on a computer"], "gray", ["happens", "anyway"]), (["Log", "entry"], "blue", ["not switched", "on"]), (["Collection", "point"], "red", ["only local,", "deleted"]), (["Rule"], "yellow", ["too coarse or", "too fine"]), (["Human"], "green", ["no longer", "reads it"]), (["Action"], "green", ["does not know", "what to do"]))
for i, (t, f, s) in enumerate(k):
    x = 15 + i * 150
    pic.box(x, 60, 118, 90, t, f)
    if i < 5: pic.line((x + 118, 105), (x + 146, 105))
    pic.box(x, 215, 118, 70, s, "white", 0, dashed=True); pic.line((x + 59, 150), (x + 59, 215), arrow=False, dashed=True)
pic.text(450, 35, "How it should work", 16, True); pic.text(450, 312, "Why it fails", 16, True)
pic.save("log-paths.svg")

pic = Drawing(880, 360, "Where to put the sensor", "A sensor in front of the firewall sees every attempt from the internet. A sensor between the internal zones sees only what got through, and rarely reports.")
pic.box(20, 130, 130, 90, ["Internet"], "gray"); pic.box(350, 130, 120, 90, ["fw"], "red"); pic.box(700, 130, 160, 90, ["Internal", "zones"], "green")
pic.line((150, 175), (346, 175), both=True); pic.line((470, 175), (696, 175), both=True)
pic.box(170, 25, 160, 62, ["Sensor in front"], "yellow"); pic.line((250, 87), (250, 171), dashed=True); pic.box(500, 25, 170, 62, ["Sensor behind"], "blue"); pic.line((585, 87), (585, 171), dashed=True)
pic.text(250, 265, "Thousands of messages a day", 15, True); pic.text(250, 290, "hardly any of them matter")
pic.text(620, 265, "Quiet is normal", 15, True); pic.text(620, 290, "every message counts: start here")
pic.save("sensor-position.svg")
