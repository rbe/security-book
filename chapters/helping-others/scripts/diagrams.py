"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(760, 330, "Who calls whom", "At the top, a stranger calls Helga and wants to get into her device, and she hangs up. At the bottom, Helga calls Mira at the number she knows, and only then does Mira help.")
pic.box(20, 30, 200, 90, ["Somebody calls", '"Microsoft", "the bank",', '"Mira sent me"'], "red")
pic.box(300, 30, 160, 90, ["Helga", "did not ask", "for help"], "yellow")
pic.box(540, 30, 200, 90, ["Her device", "nobody gets in"], "gray")
pic.box(20, 210, 200, 90, ["Helga calls", "at the number", "on her paper"], "green")
pic.box(300, 210, 160, 90, ["Mira", "answers and", "helps"], "green")
pic.box(540, 210, 200, 90, ["Her device", "Mira gets in, and Helga", "watches"], "green")
pic.line((220, 75), (296, 75), color="red", dashed=True)
pic.line((460, 75), (536, 75), color="red", dashed=True)
pic.cross(498, 75)
pic.line((220, 255), (296, 255), color="green")
pic.line((460, 255), (536, 255), color="green")
pic.save("who-calls-whom.svg")
