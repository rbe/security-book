"""Draws the diagram of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(960, 340, "Zwei Firewalls und ein Konto", "Das Internet erreicht den gemieteten Server nur durch die Firewall des Anbieters und danach durch die eigene. Ein zweiter Server im privaten Netz kommt an der Firewall des Anbieters vorbei und trifft nur auf die eigene. Das Konto beim Anbieter steht über allem: Es kann Firewall, Server und Schnappschüsse ändern und löschen.")
pic.box(20, 185, 130, 70, ["Internet", "und Büro"], "yellow")
pic.box(230, 60, 710, 260, [], "gray", dashed=True); pic.text(850, 86, "beim Anbieter", 14, italic=True)
pic.box(260, 185, 170, 70, ["Firewall", "des Anbieters"], "red")
pic.box(500, 185, 170, 70, ["Server", "eigene Firewall"], "green"); pic.box(750, 185, 170, 70, ["zweiter Server", "privates Netz"], "blue")
pic.line((150, 220), (256, 220)); pic.line((430, 220), (496, 220)); pic.line((750, 220), (674, 220), color="red")
pic.text(710, 285, "je nach Anbieter ungefiltert", 14, italic=True)
pic.box(460, 20, 250, 60, ["Konto beim Anbieter", "ändert und löscht alles"], "yellow")
pic.line((585, 80), (585, 181), dashed=True); pic.line((500, 80), (345, 181), dashed=True); pic.line((670, 80), (835, 181), dashed=True)
pic.save("firewall-des-anbieters.svg")
