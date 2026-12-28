"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(880, 400, "Four fences around a service", "A service in the middle. Four fences separate it from files, network, privileges and kernel. Every fence lets through only what the service needs.")
pic.box(270, 65, 340, 290, [], "gray", dashed=True); pic.text(440, 88, "green: what is needed, red: everything else", 15)
pic.box(340, 100, 200, 230, ["Service", "or the intruder", "inside it"], "yellow")
pic.box(20, 85, 180, 80, ["Files", "ProtectSystem"], "blue")
pic.box(20, 255, 180, 80, ["Network", "RestrictAddress-", "Families"], "blue")
pic.box(680, 85, 180, 80, ["Privileges", "Capability-", "BoundingSet"], "blue")
pic.box(680, 255, 180, 80, ["Kernel", "SystemCallFilter"], "blue")
for y in (115, 285):
    for start, end, fence in ((340, 206, 270), (540, 674, 610)):
        pic.line((start, y), (end, y), color="green")
        pic.line((start, y + 28), (fence, y + 28), color="red", dashed=True, arrow=False)
        pic.cross(fence, y + 28)
pic.text(440, 380, "Built by the program itself (pledge, unveil) or from the outside (systemd, Podman)", 15, italic=True)
pic.save("four-fences.svg")

pic = Drawing(880, 330, "The way of a packet to the container", "A packet from outside reaches the host. Docker redirects it. It does not run through the chain input, where ufw checks its permissions, but through the chain forward to the container.")
pic.box(20, 130, 130, 70, ["Packet", "to port 8080"], "yellow")
pic.box(210, 130, 160, 70, ["Redirection", "by Docker"], "white")
pic.box(450, 60, 190, 70, ["Chain input", "permissions of ufw"], "gray")
pic.box(450, 210, 190, 70, ["Chain forward", "policy drop"], "red")
pic.box(720, 60, 140, 70, ["Service on", "the host"], "blue"); pic.box(720, 210, 140, 70, ["Container", "Port 80"], "blue")
pic.line((150, 165), (206, 165))
pic.line((370, 150), (410, 150), (410, 95), (446, 95), dashed=True); pic.line((370, 180), (410, 180), (410, 245), (446, 245), color="red")
pic.line((640, 95), (716, 95), dashed=True); pic.line((640, 245), (680, 245), color="red", arrow=False); pic.cross(684, 245)
pic.text(545, 155, "not redirected", 14, italic=True); pic.text(545, 310, "redirected: the decision is made here", 14, italic=True)
pic.save("path-to-the-container.svg")
