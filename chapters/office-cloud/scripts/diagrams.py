"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 430, "Who takes care of what?", "With a server of its own, the office is responsible for all seven layers. In the cloud, the provider takes over the building, devices, operating system and program. Settings, accounts and data stay with the office.")
pic.text(345, 40, "your own server", 16, True); pic.text(695, 40, "cloud service", 16, True)
layers = [("Data and its backup", 1), ("Accounts and rights", 1), ("Settings", 1),
          ("Program and updates", 0), ("Operating system", 0), ("Devices and disks", 0), ("Building and power", 0)]
for i, (layer, ours) in enumerate(layers):
    y = 60 + i * 45
    pic.box(200, y, 290, 38, layer, "yellow", bold=0)
    pic.box(550, y, 290, 38, layer, "yellow" if ours else "blue", bold=0)
pic.text(100, 125, "always", 15, True); pic.text(100, 147, "stays with you", 15, True)
pic.text(100, 285, "you hand over", 15, True)
pic.line((30, 191), (870, 191), arrow=False, dashed=True)
pic.box(255, 388, 26, 22, "", "yellow"); pic.text(290, 405, "Office", 14, anchor="start")
pic.box(395, 388, 26, 22, "", "blue"); pic.text(430, 405, "Cloud provider", 14, anchor="start")
pic.save("shared-duties.svg")
