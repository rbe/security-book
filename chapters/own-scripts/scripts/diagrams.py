"""Draws the diagram of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(960, 300, "The way of the secret", "At the top, the password is in the script and in the argument: all signed-in users, Git and the backup see it. At the bottom, it is in a file of root. systemd hands a copy to the one service, the portal gets it in the header.")
pic.text(20, 40, "before", 16, bold=True, anchor="start")
pic.box(20, 60, 190, 70, ["Script", "Password in line 3"], "red"); pic.box(300, 60, 250, 70, ["Process list", "curl -u report:secret …"], "red")
pic.box(640, 60, 290, 70, ["Reading along", "all users, Git, backup"], "yellow")
pic.line((210, 95), (296, 95)); pic.line((550, 95), (636, 95), color="red")
pic.text(20, 180, "after", 16, bold=True, anchor="start")
pic.box(20, 200, 200, 70, ["File, permissions 600", "belongs to root"], "green"); pic.box(300, 200, 250, 70, ["Service in the fence", "copy only for this run"], "blue")
pic.box(640, 200, 290, 70, ["Portal", "gets the token"], "white")
pic.line((220, 235), (296, 235)); pic.line((550, 235), (636, 235), color="green")
pic.text(253, 222, "systemd", 14)
pic.save("path-of-the-secret.svg")
