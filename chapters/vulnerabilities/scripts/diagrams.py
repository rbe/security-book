"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(880, 470, "Decision path for advisories", "Four questions one after the other: Do we have this, does it apply, can anybody get at it, is it being exploited. Every answer leads to a deadline.")
f = ((["1. Do we have this?"], "no", ["Done"], "green"), (["2. Does it apply to our", "version and settings?"], "no", ["Done, make a short note"], "green"), (["3. Can strangers get at it?", "(internet, guest network)"], "no", ["Serious: 2 weeks", "otherwise regular update"], "blue"), (["4. Is it already being", "exploited?"], "no", ["Serious: 3 days", "otherwise regular update"], "yellow"))
for i, (fr, n, z, c) in enumerate(f):
    y = 20 + i * 92
    pic.box(60, y, 290, 62, fr, "gray"); pic.line((350, y + 31), (516, y + 31)); pic.text(433, y + 22, n); pic.box(520, y, 300, 62, z, c)
    pic.line((205, y + 62), (205, y + 88)); pic.text(222, y + 81, "yes", anchor="start")
pic.box(60, 388, 290, 62, ["Act immediately"], "red"); pic.line((350, 419), (516, 419)); pic.box(520, 388, 300, 62, ["Then check:", "Has somebody already been here?"], "red")
pic.save("decision.svg")
