"""Draws the diagram of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(960, 340, "Two firewalls and one account", "The internet reaches the rented server only through the provider's firewall and then through the server's own. A second server in the private network gets past the provider's firewall and meets only the server's own. The account with the provider stands above everything: it can change and delete firewall, server and snapshots.")
pic.box(20, 185, 130, 70, ["Internet", "and office"], "yellow")
pic.box(230, 60, 710, 260, [], "gray", dashed=True); pic.text(850, 86, "at the provider", 14, italic=True)
pic.box(260, 185, 170, 70, ["Firewall", "of the provider"], "red")
pic.box(500, 185, 170, 70, ["Server", "its own firewall"], "green"); pic.box(750, 185, 170, 70, ["second server", "private network"], "blue")
pic.line((150, 220), (256, 220)); pic.line((430, 220), (496, 220)); pic.line((750, 220), (674, 220), color="red")
pic.text(710, 285, "may be unfiltered", 14, italic=True)
pic.box(460, 20, 250, 60, ["Provider account", "changes and deletes all"], "yellow")
pic.line((585, 80), (585, 181), dashed=True); pic.line((500, 80), (345, 181), dashed=True); pic.line((670, 80), (835, 181), dashed=True)
pic.save("provider-firewall.svg")
