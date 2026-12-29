"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(760, 190, "The first hour", "Five steps one after the other: disconnect, block the money, secure the mailbox, warn others, write it down and report it.")
steps = [(["1. Disconnect", "hang up,", "internet off"], "red"), (["2. Money", "116 116, then", "the bank"], "red"),
         (["3. Mailbox", "from another", "device"], "yellow"), (["4. Warn", "family and", "contacts"], "yellow"),
         (["5. Notes", "write it down,", "report it"], "green")]
for i, (lines, color) in enumerate(steps):
    x = 8 + i * 151
    pic.box(x, 15, 130, 100, lines, color)
    if i:
        pic.line((x - 21, 65), (x - 4, 65))
pic.line((8, 140), (742, 140), color="dark")
pic.text(65, 168, "at once", 15)
pic.text(690, 168, "today", 15)
pic.save("first-hour.svg")
