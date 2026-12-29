"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(760, 330, "Three copies in two places", "The original and a hard disk in the drawer are at home. A third copy is away from home, with relatives or in cloud storage.")
pic.box(10, 40, 470, 270, "", "gray", dashed=True)
pic.text(245, 28, "At home", 17, bold=True)
pic.box(35, 125, 170, 100, ["1. Original", "on the phone", "or computer"], "blue")
pic.box(290, 125, 170, 100, ["2. Hard disk", "unplugged, in", "the drawer"], "green")
pic.box(540, 40, 210, 270, "", "gray", dashed=True)
pic.text(645, 28, "Away from home", 17, bold=True)
pic.box(560, 125, 170, 100, ["3. Copy", "with relatives", "or online"], "green")
pic.line((205, 175), (286, 175), color="green")
pic.line((120, 225), (120, 270), (645, 270), (645, 229), color="green")
pic.save("three-copies.svg")
