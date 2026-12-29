"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(760, 400, "Home network and guest network", "One router creates two Wi-Fi networks. The home network leads to the internet and to the printer and photos. The guest network leads only to the internet.")
pic.box(20, 60, 180, 90, ["Your phone", "in your", "home network"], "blue")
pic.box(20, 260, 180, 90, ["Visitor's phone", "in the", "guest network"], "yellow", size=14)
pic.box(310, 60, 130, 290, ["Router", "two networks"], "gray")
pic.box(560, 60, 180, 90, ["Your devices", "Printer, photos,", "computers"], "green")
pic.box(560, 260, 180, 90, ["Internet"], "white")
pic.line((200, 105), (306, 105), dashed=True)
pic.line((200, 305), (306, 305), dashed=True)
pic.line((440, 90), (556, 90), color="green")
pic.line((440, 125), (485, 125), (485, 285), (556, 285), color="green")
pic.line((440, 320), (556, 320), color="green")
pic.line((440, 235), (600, 235), (600, 156), color="red", dashed=True)
pic.cross(600, 200)
pic.save("two-networks.svg")
