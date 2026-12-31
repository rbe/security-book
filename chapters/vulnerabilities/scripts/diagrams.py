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

pic = Drawing(900, 440, "Buffer overflow", "At the top, the name Jonas fits into eight fields. At the bottom, the input is too long and overwrites the guard value and the return address behind it.")
def memory(y, letters, guard, target, bad):
    for i in range(8):
        pic.box(40 + i * 52, y, 48, 56, letters[i] if i < len(letters) else "", "blue", 0, 17)
    pic.box(466, y, 170, 56, guard, "red" if bad else "yellow", 0); pic.box(646, y, 220, 56, target, "red" if bad else "green", 0)
pic.text(246, 75, "Buffer: space for 8 characters", 15, True); pic.text(551, 57, "Guard value", 15, True); pic.text(551, 77, "(stack canary)"); pic.text(756, 57, "Return address", 15, True); pic.text(756, 77, "(back to the caller)")
pic.text(40, 35, 'Input "Jonas" fits', 17, True, "start", "green"); memory(90, "Jonas", "unchanged", "back into the program", False)
pic.text(40, 205, 'Input "Jonas-from-the-planning-office" overflows', 17, True, "start", "red"); memory(225, "Jonas-fr", "om-the-p", "lanning-office", True)
pic.line((246, 300), (860, 300), color="red"); pic.text(553, 323, "simply keeps writing", color="red")
pic.box(40, 350, 400, 68, ["Without protection", "The program jumps where the input points"], "red"); pic.box(466, 350, 400, 68, ["With a checked guard value", "The program stops before the jump"], "green")
pic.save("buffer-overflow.svg")

pic = Drawing(900, 330, "Use after free", "Three states of the same place in memory. First the role guest lies there. Then the place is given back. Then the text of a stranger lies there, and the old address still leads to it.")
for x, title, content, color, note, link in (
        (20, "1. Moved in", ['"guest"'], "blue", "the role of the user", "dark"),
        (320, "2. Moved out", ["free"], "gray", "the memory is given back", "dark"),
        (620, "3. Somebody else moves in", ['"admin"'], "red", "the text of a stranger", "red")):
    pic.text(x + 130, 30, title, 17, True)
    pic.box(x + 30, 60, 200, 45, ["old address (the key)"], "yellow", 0)
    pic.line((x + 130, 105), (x + 130, 156), color=link)
    pic.box(x + 30, 160, 200, 70, content, color, 0, 18, dashed=color == "gray"); pic.text(x + 130, 255, note)
for x in (255, 555): pic.line((x, 195), (x + 90, 195))
pic.text(450, 305, "The program looks at the old address and reads: admin", 16, True, color="red")
pic.save("use-after-free.svg")

pic = Drawing(900, 420, "Faster than the check", "Two clicks run side by side in time. Both ask whether the voucher is unused and get a yes. Only then does each redeem it. Below, checking and redeeming is one step, and the second click comes too late.")
def click(y, name, steps):
    pic.box(20, y, 110, 46, name, "blue", 0)
    for x, width, words, color in steps: pic.box(x, y, width, 46, words, color, 0)
pic.text(20, 30, "Two steps: a gap between them", 17, True, "start", "red")
click(50, "1st click", ((160, 200, "unused? yes", "yellow"), (470, 200, "redeem", "red")))
click(110, "2nd click", ((240, 200, "unused? yes", "yellow"), (550, 200, "redeem", "red")))
pic.text(885, 110, "redeemed twice", 15, True, "end", "red")
pic.text(20, 215, "One step: nobody gets in between", 17, True, "start", "green")
click(235, "1st click", ((160, 300, "redeem, if unused: yes", "green"),))
click(295, "2nd click", ((470, 300, "redeem, if unused: no", "gray"),))
pic.text(885, 268, "redeemed once", 15, True, "end", "green")
pic.line((160, 375), (870, 375)); pic.text(515, 402, "Time")
pic.save("race.svg")
