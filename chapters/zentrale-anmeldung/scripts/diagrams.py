"""Draws the diagrams of this chapter. Run all chapters with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 440, "Drei Ebenen, drei Konten", "Oben der Anmeldeserver, in der Mitte die Server, unten die Arbeitsplätze. Zu jeder Ebene gehört ein eigenes Konto. Die Anmeldung eines Administratorkontos auf einer Ebene darunter ist durchgestrichen.")
rows = (("Ebene 0", ["Anmeldeserver", "Sicherung, Proxmox"], "red", ["Administrator", "selten, aus dem Umschlag"]),
        ("Ebene 1", ["Server", "Dateien, Anwendungen"], "yellow", ["jonas-adm", "verwaltet Server"]),
        ("Ebene 2", ["Arbeitsplätze", "Post, Browser, Büro"], "green", ["mira, jonas", "tägliche Arbeit"]))
pic.text(330, 35, "Konto", 16, True); pic.text(710, 35, "darf sich nur hier anmelden", 16, True)
for i, (level, machines, color, account) in enumerate(rows):
    y = 55 + i * 125
    pic.text(35, y + 35, level, 16, True, anchor="start"); pic.text(35, y + 56, f"(tier {i})", anchor="start")
    pic.box(200, y, 260, 75, account, "white"); pic.box(580, y, 260, 75, machines, color)
    pic.line((460, y + 37), (576, y + 37), color="green")
    if i < 2:
        pic.line((440, y + 77), (576, y + 140), color="red", dashed=True); pic.cross(508, y + 108)
pic.text(450, 415, "Wer einen Arbeitsplatz übernimmt, findet dort kein Konto für die Ebenen darüber.", 15, italic=True)
pic.save("ebenen.svg")
