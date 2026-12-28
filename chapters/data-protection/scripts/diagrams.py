"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 400, "Two views of the same data", "On the left, IT security asks about the damage to the organization, on the right, data protection asks about the damage to people. In the middle are shared measures.")
pic.text(140, 30, "IT security", 17, True); pic.text(450, 30, "Shared", 17, True); pic.text(760, 30, "Data protection", 17, True)
pic.box(20, 50, 240, 90, ["Protects the organization", "What happens to us?"], "blue"); pic.box(640, 50, 240, 90, ["Protects people", "What happens to them?"], "green")
pic.box(330, 50, 240, 150, ["The same data", "Confidentiality", "Integrity", "Availability"], "yellow")
pic.line((260, 95), (326, 95)); pic.line((640, 95), (574, 95))
pic.box(20, 230, 240, 130, ["Only here", "Building plans, recipes", "Damage to the business"], "blue", dashed=True)
pic.box(330, 230, 240, 130, ["The same measures", "Encryption", "Access rights", "Backup"], "white")
pic.box(640, 230, 240, 130, ["Only here", "Purpose, minimization", "Transparency", "Rights of the persons"], "green", dashed=True)
pic.save("two-views.svg")
