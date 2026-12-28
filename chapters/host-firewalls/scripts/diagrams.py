"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(880, 380, "Network firewall and host-based firewall", "The infected computer A reaches computer B in the same network directly. Only the host-based firewall on B stops it. The network firewall stands between them and the guest network.")
pic.raw('<rect x="15" y="15" width="450" height="350" rx="10" fill="#eef5fc" stroke="#1d4e89" stroke-width="2"/>'); pic.text(240, 42, "Office network", 16, True)
pic.box(40, 60, 190, 90, ["Computer A", "infected"], "red"); pic.box(250, 255, 190, 90, ["Computer B", "with host firewall"], "green"); pic.box(40, 255, 190, 90, ["Computer C", "without host firewall"], "yellow")
pic.line((95, 150), (95, 251), color="red"); pic.text(108, 208, "reaches", anchor="start"); pic.line((230, 120), (345, 120), (345, 225), color="red"); pic.cross(345, 238)
pic.box(520, 60, 130, 90, ["Router", "Network firewall"], "red"); pic.box(720, 60, 140, 90, ["Guest network"], "yellow"); pic.line((230, 85), (516, 85), color="red"); pic.line((650, 105), (716, 105), color="red", dashed=True); pic.cross(684, 105)
pic.text(670, 210, "The network firewall never sees", italic=True); pic.text(670, 232, "traffic in the office network", italic=True)
pic.save("network-and-host.svg")
