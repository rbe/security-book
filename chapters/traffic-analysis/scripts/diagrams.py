"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(880, 330, "Three measuring points", "A packet goes from the client to the firewall and on to the server. The measuring is done at the client, on both sides of the firewall and at the server.")
pic.box(20, 60, 150, 80, ["admin", "Client"], "blue"); pic.box(350, 60, 180, 80, ["fw", "Firewall"], "red"); pic.box(710, 60, 150, 80, ["web", "Server"], "green")
pic.line((170, 100), (346, 100)); pic.line((530, 100), (706, 100), dashed=True)
pic.text(258, 88, "Request"); pic.text(618, 88, "does it arrive?"); pic.text(320, 124, "vio0"); pic.text(556, 124, "vio2")
for x, left, width, t in ((95, 8, 175, ["Measuring point A", "Does the request leave", "the computer?"]), (440, 350.0, 180, ["Measuring point B", "In at vio0,", "out at vio2?"]), (785, 697, 175, ["Measuring point C", "Does it arrive?", "Does it answer?"])):
    pic.line((x, 208), (x, 146)); pic.box(left, 210, width, 100, t, "yellow")
pic.save("measuring-points.svg")
