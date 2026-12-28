"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 390, "The way of the backup", "The backup computer vault fetches the data from the server web, reading only, and stores versions. After that, it sends new versions to the computer offsite in another place, which only permits adding. The server web has no way to vault.")
pic.box(30, 90, 210, 120, ["web", "project data", "under /srv"], "yellow")
pic.box(345, 90, 210, 120, ["vault", "image and", "versions, 90 days"], "blue")
pic.box(660, 90, 210, 120, ["offsite", "second copy", "in another place"], "green")
pic.line((345, 125), (244, 125)); pic.text(294, 112, "signs in", 13)
pic.line((240, 175), (341, 175), color="green"); pic.text(292, 197, "read only", 13, color="green")
pic.line((555, 150), (656, 150), color="green"); pic.text(606, 137, "new versions", 13, color="green"); pic.text(606, 172, "append only", 13, color="green")
pic.line((135, 210), (135, 270), (450, 270), (450, 214), color="red", dashed=True); pic.cross(292, 270)
pic.text(292, 305, "no way from the server to the backup", 14, color="red")
pic.line((520, 210), (520, 270), (765, 270), (765, 214), color="red", dashed=True); pic.cross(642, 270)
pic.text(642, 305, "deleting is refused", 14, color="red")
pic.text(135, 60, "DMZ", 15, True); pic.text(450, 60, "Management", 15, True); pic.text(765, 60, "Branch", 15, True)
pic.text(450, 360, "Whoever takes over web reaches no copy. Whoever takes over vault cannot delete the one on offsite.", 15, italic=True)
pic.save("backup-path.svg")
