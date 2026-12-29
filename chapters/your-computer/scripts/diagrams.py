"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(760, 230, "Two accounts on one computer", "Mail, browser and documents run in the everyday account. A program that wants to install itself has to get past the password prompt, and only then does it reach the administrator account.")
pic.box(20, 20, 200, 130, ["Everyday account", "(standard user)", "Mail, browser,", "documents"], "green")
pic.box(300, 30, 160, 110, ["Password prompt", '"May the program', 'install itself?"'], "yellow", size=14)
pic.box(540, 20, 200, 130, ["Administrator account", "for installing", "programs and", "settings"], "red")
pic.line((220, 85), (296, 85))
pic.line((460, 85), (536, 85), color="green")
pic.text(498, 73, "yes", 15)
pic.line((380, 140), (380, 180), color="red")
pic.text(380, 205, "no: nothing happens", 15)
pic.save("two-accounts.svg")
