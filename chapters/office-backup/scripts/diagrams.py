"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 400, "Three copies in two places", "Every night, the NAS fetches the data from the office server and may only read there. Every Friday, a copy is made on one of two USB disks, which is then kept in a different building. The server has no way to the NAS.")
pic.box(20, 50, 600, 290, "", "gray"); pic.text(320, 80, "Office", 16, True)
pic.box(690, 50, 190, 290, "", "gray"); pic.text(785, 80, "at the boss's home", 16, True)
pic.box(50, 120, 180, 100, ["Office server", "original"], "yellow")
pic.box(410, 120, 180, 100, ["NAS", "every night,", "90 days"], "blue")
pic.box(705, 130, 160, 80, ["Disk A", "disconnected"], "green")
pic.box(410, 260, 180, 60, ["Disk B", "in the cabinet"], "green")
pic.line((410, 145), (234, 145)); pic.text(320, 134, "signs in", 13)
pic.line((230, 190), (406, 190), color="green"); pic.text(320, 180, "read only (pull)", 13, color="green")
pic.line((140, 220), (140, 290), (406, 290), color="green"); pic.text(270, 280, "every Friday", 13, color="green")
pic.line((590, 290), (785, 290), (785, 214), both=True); pic.text(655, 280, "swap", 13)
pic.text(450, 378, "Against extortionists in the network, the disk that is not plugged into any computer helps.", 15, italic=True)
pic.save("three-places.svg")
