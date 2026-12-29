"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(760, 210, "What to do when the phone is gone", "Four steps in a fixed order: call, locate and lock, block the SIM card, accounts and police report. The first two need a phone that is online.")
steps = [(["1. Call", "Anybody there?"], "green"), (["2. Lock", "locate and mark", "as lost"], "green"),
         (["3. SIM card", "provider or", "116 116"], "yellow"), (["4. Accounts", "mailbox, bank,", "police report"], "blue")]
for i, (lines, color) in enumerate(steps):
    x = 15 + i * 188
    pic.box(x, 20, 166, 100, lines, color)
    if i:
        pic.line((x - 22, 70), (x - 4, 70))
pic.line((15, 145), (369, 145), arrow=False, color="green")
pic.text(192, 172, "works only while it is online", 15)
pic.save("phone-gone.svg")
