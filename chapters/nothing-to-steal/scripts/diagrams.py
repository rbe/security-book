"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(760, 400, "The mailbox as a master key", "Four accounts send new passwords to the same mailbox. Whoever opens it gets into all four.")
pic.box(20, 150, 150, 100, ["Stranger", "has your", "mail password"], "red")
pic.box(290, 135, 170, 130, ["Your mailbox", '"Here is the link', "for a new", 'password"'], "yellow", size=14)
accounts = [["Online shop"], ["Social network"], ["Photos in the cloud"], ["Phone account"]]
pic.line((170, 200), (286, 200), color="red")
for i, name in enumerate(accounts):
    y = 20 + i * 95
    pic.box(560, y, 180, 70, name, "blue")
    pic.line((460, 200), (510, 200), (510, y + 35), (556, y + 35), color="red")
pic.save("master-key.svg")
