"""Draws the diagram of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(960, 360, "Who knows what in the online shop", "On the left the browser. It talks to the shop and is redirected to the payment service. The shop knows only identifier and item and asks the customer registry. The customer registry knows name and address, checks the payment with the payment service and supplies shipping and accounting.")
pic.box(20, 165, 120, 70, ["Customer", "in the browser"], "yellow")
pic.box(230, 165, 190, 70, ["Shop", "identifier, item"], "red")
pic.box(230, 30, 190, 70, ["Payment service", "card, amount"], "white")
pic.box(520, 165, 190, 70, ["Customer registry", "name, address"], "green")
pic.box(770, 90, 170, 70, ["Shipping", "address"], "blue")
pic.box(770, 240, 170, 70, ["Accounting", "invoice"], "blue")
pic.line((140, 200), (226, 200)); pic.line((80, 165), (80, 65), (226, 65))
pic.text(150, 52, "pay", 14)
pic.line((420, 200), (516, 200)); pic.text(468, 188, "May 7f3a?", 14); pic.text(468, 222, "yes / no", 14, italic=True)
pic.line((615, 165), (615, 65), (424, 65)); pic.text(540, 52, "Is it paid?", 14)
pic.line((710, 185), (740, 185), (740, 125), (766, 125)); pic.line((710, 215), (740, 215), (740, 275), (766, 275))
pic.line((470, 250), (470, 340), arrow=False, color="red", dashed=True)
pic.text(325, 340, "on the internet: knows little", 14, italic=True); pic.text(615, 340, "behind it: knows who it is", 14, italic=True)
pic.save("knowledge.svg")
