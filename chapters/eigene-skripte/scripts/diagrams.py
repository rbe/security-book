"""Draws the diagram of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(960, 300, "Der Weg des Geheimnisses", "Oben steht das Passwort im Skript und im Argument: Alle angemeldeten Benutzer, Git und die Sicherung sehen es. Unten liegt es in einer Datei von root. systemd reicht eine Kopie an den einen Dienst, das Portal bekommt sie in der Kopfzeile.")
pic.text(20, 40, "vorher", 16, bold=True, anchor="start")
pic.box(20, 60, 190, 70, ["Skript", "Passwort in Zeile 3"], "red"); pic.box(300, 60, 250, 70, ["Prozessliste", "curl -u bericht:geheim …"], "red")
pic.box(640, 60, 290, 70, ["Mitleser", "alle Benutzer, Git, Sicherung"], "yellow")
pic.line((210, 95), (296, 95)); pic.line((550, 95), (636, 95), color="red")
pic.text(20, 180, "nachher", 16, bold=True, anchor="start")
pic.box(20, 200, 190, 70, ["Datei, Rechte 600", "gehört root"], "green"); pic.box(300, 200, 250, 70, ["Dienst im Zaun", "Kopie nur für diesen Lauf"], "blue")
pic.box(640, 200, 290, 70, ["Portal", "bekommt das Token"], "white")
pic.line((210, 235), (296, 235)); pic.line((550, 235), (636, 235), color="green")
pic.text(253, 222, "systemd", 14)
pic.save("weg-des-geheimnisses.svg")
