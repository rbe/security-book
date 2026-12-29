"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 420, "Rule evaluation in pf", "On the left without quick: all four rules are read, the last matching one decides and lets the packet through. On the right with quick: the search ends at the second rule and the packet is blocked.")
for x, t in ((225, "without quick"), (675, "with quick")): pic.text(x, 28, t, 17, True)
for x, r, e in ((25, (("block all", "matches", "yellow"), ("block from blocked", "matches", "yellow"), ("pass to port 22", "matches, the last", "green"), ("pass to port 3000", "no match", "gray")), ("Result: let through", "green")),
                (475, (("block all", "matches", "yellow"), ("block quick from blocked", "matches, end", "red"), ("pass to port 22", "not read", "gray"), ("pass to port 3000", "not read", "gray")), ("Result: blocked", "red"))):
    for i, (n, s, c) in enumerate(r):
        y = 48 + i * 72
        pic.box(x, y, 235, 50, n, c, 0, dashed=s == "not read"); pic.text(x + 250, y + 31, s, anchor="start", italic=True)
        if i < 3 and not (x == 475 and i >= 1): pic.line((x + 117, y + 50), (x + 117, y + 68))
    pic.box(x + 60, 350, 280, 50, e[0], e[1])
pic.save("rule-evaluation.svg")

pic = Drawing(880, 400, "OpenBSD as a router", "The router connects the internet with the LAN and the DMZ. pf, dhcpd and unbound run on it.")
pic.box(20, 150, 150, 90, ["Internet", "any senders"], "gray"); pic.box(280, 60, 270, 270, ["fw", "pf: rules and NAT", "dhcpd: addresses", "unbound: names"], "red")
pic.box(670, 60, 190, 100, ["LAN", "Workplaces"], "blue"); pic.box(670, 230, 190, 100, ["DMZ", "Web server"], "yellow")
pic.line((170, 195), (276, 195), both=True); pic.line((550, 110), (666, 110), both=True); pic.line((550, 280), (666, 280))
pic.text(223, 182, "egress"); pic.text(608, 97, "vio0"); pic.text(608, 267, "vio2"); pic.text(440, 372, "To the outside, all appear under one address, the way in leads only to the DMZ", italic=True)
pic.save("router.svg")
