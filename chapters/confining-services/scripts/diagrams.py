"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(880, 400, "Vier Zäune um einen Dienst", "Ein Dienst in der Mitte. Vier Zäune trennen ihn von Dateien, Netz, Rechten und Kernel. Jeder Zaun lässt nur durch, was der Dienst braucht.")
pic.box(270, 65, 340, 290, [], "gray", dashed=True); pic.text(440, 88, "grün: das Nötige, rot: alles andere", 15)
pic.box(340, 100, 200, 230, ["Dienst", "oder der Einbrecher", "darin"], "yellow")
pic.box(20, 85, 180, 80, ["Dateien", "ProtectSystem"], "blue")
pic.box(20, 255, 180, 80, ["Netz", "RestrictAddress-", "Families"], "blue")
pic.box(680, 85, 180, 80, ["Rechte", "Capability-", "BoundingSet"], "blue")
pic.box(680, 255, 180, 80, ["Kernel", "SystemCallFilter"], "blue")
for y in (115, 285):
    for start, end, fence in ((340, 206, 270), (540, 674, 610)):
        pic.line((start, y), (end, y), color="green")
        pic.line((start, y + 28), (fence, y + 28), color="red", dashed=True, arrow=False)
        pic.cross(fence, y + 28)
pic.text(440, 380, "Gebaut vom Programm selbst (pledge, unveil) oder von außen (systemd, Podman)", 15, italic=True)
pic.save("four-fences.svg")

pic = Drawing(880, 330, "Der Weg eines Pakets zum Container", "Ein Paket von außen erreicht den Host. Docker leitet es um. Es läuft nicht durch die Kette input, in der ufw seine Freigaben prüft, sondern durch die Kette forward zum Container.")
pic.box(20, 130, 130, 70, ["Paket", "an Port 8080"], "yellow")
pic.box(210, 130, 160, 70, ["Umleitung", "durch Docker"], "white")
pic.box(450, 60, 190, 70, ["Kette input", "Freigaben von ufw"], "gray")
pic.box(450, 210, 190, 70, ["Kette forward", "policy drop"], "red")
pic.box(720, 60, 140, 70, ["Dienst auf", "dem Host"], "blue"); pic.box(720, 210, 140, 70, ["Container", "Port 80"], "blue")
pic.line((150, 165), (206, 165))
pic.line((370, 150), (410, 150), (410, 95), (446, 95), dashed=True); pic.line((370, 180), (410, 180), (410, 245), (446, 245), color="red")
pic.line((640, 95), (716, 95), dashed=True); pic.line((640, 245), (680, 245), color="red", arrow=False); pic.cross(684, 245)
pic.text(545, 155, "nicht umgeleitet", 14, italic=True); pic.text(545, 310, "umgeleitet: hier wird entschieden", 14, italic=True)
pic.save("path-to-the-container.svg")
