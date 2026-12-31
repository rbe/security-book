"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 300, "What the tunnel protects", "Laptop and firewall are connected over the internet through an encrypted tunnel. Behind the firewall, the traffic goes on in the internal network and is checked by pf.")
pic.box(20, 95, 150, 100, ["Laptop", "10.10.40.2"], "blue"); pic.box(490, 95, 150, 100, ["fw", "tunnel end, pf"], "red"); pic.box(740, 95, 140, 100, ["web", "10.10.30.10"], "green")
pic.box(170, 112, 320, 66, [], "green", rx=0)
pic.line((174, 145), (486, 145), color="green"); pic.text(330, 134, "encrypted through foreign networks"); pic.line((640, 145), (736, 145)); pic.text(688, 132, "rule 8")
pic.text(330, 215, "Eavesdropper sees only UDP to port 51820", italic=True); pic.text(688, 225, "here the normal", italic=True); pic.text(688, 245, "rules apply", italic=True)
pic.save("tunnel.svg")

pic = Drawing(900, 360, "Remote access and site-to-site VPN", "On the left, two single devices connect to the firewall of the office. On the right, two firewalls connect their networks permanently.")
pic.text(215, 28, "Remote access", 17, True); pic.text(675, 28, "Site-to-site VPN", 17, True)
pic.box(20, 60, 140, 70, ["Laptop", "on the road"], "blue"); pic.box(20, 230, 140, 70, ["Phone", "at home"], "blue"); pic.box(290, 60, 130, 240, ["Firewall", "office"], "red")
pic.line((160, 95), (286, 95), color="green"); pic.line((160, 265), (286, 265), color="green"); pic.text(223, 82, "Tunnel"); pic.text(223, 252, "Tunnel")
pic.box(480, 60, 160, 70, ["Office network", "10.10.10.0/24"], "blue"); pic.box(480, 230, 160, 70, ["Firewall", "office"], "red"); pic.box(720, 60, 160, 70, ["Branch network", "10.30.10.0/24"], "blue"); pic.box(720, 230, 160, 70, ["Firewall", "branch"], "red")
pic.line((560, 134), (560, 226), both=True); pic.line((800, 134), (800, 226), both=True); pic.line((644, 265), (716, 265), both=True, color="green"); pic.text(680, 252, "Tunnel")
pic.text(215, 340, "Devices connect one by one", italic=True); pic.text(680, 340, "Computers notice nothing", italic=True)
pic.save("vpn-types.svg")
