"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(760, 330, "Go there yourself", "The link in the message may lead to a false site. Your own way through an app, a bookmark or a known number always leads to the real one.")
pic.box(20, 115, 170, 100, ["Message", '"Urgent! Please', 'pay at once!"'], "yellow")
pic.box(290, 30, 170, 90, ["Link in it", "chosen by", "the sender"], "red")
pic.box(290, 210, 170, 90, ["Your own way", "app, bookmark,", "known number"], "green")
pic.box(560, 30, 180, 90, ["Where to?", "perhaps to the", "false site"], "red")
pic.box(560, 210, 180, 90, ["The real one", "bank, parcel service,", "family"], "green")
pic.line((190, 145), (240, 145), (240, 75), (286, 75), color="red", dashed=True)
pic.line((190, 185), (240, 185), (240, 255), (286, 255), color="green")
pic.line((460, 75), (556, 75), color="red", dashed=True)
pic.line((460, 255), (556, 255), color="green")
pic.save("go-there-yourself.svg")
