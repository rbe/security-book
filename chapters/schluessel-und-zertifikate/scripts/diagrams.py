"""Draws the diagrams of this chapter. Run all chapters with: make diagrams"""
from svg import Drawing

pic = Drawing(880, 400, "Gegenseitiges TLS", "Der Server zeigt sein Zertifikat, der Client prüft es. Dann zeigt der Client sein Zertifikat, der Server prüft es gegen die eigene Zertifizierungsstelle. Erst danach erreicht die Anfrage die Anwendung.")
pic.box(20, 40, 170, 330, ["Client", "Gerät von Jonas", "", "prüft den", "Namen des Servers"], "blue"); pic.box(490, 40, 170, 330, ["Server", "", "fragt: Hat unsere", "eigene Stelle", "unterschrieben?"], "green"); pic.box(740, 40, 125, 150, ["Anwendung", "erst jetzt", "erreichbar"], "yellow")
pic.line((490, 85), (194, 85)); pic.text(342, 74, "1. Zertifikat des Servers")
pic.line((190, 160), (486, 160), color="green"); pic.text(340, 149, "2. Zertifikat des Clients", 15, True)
pic.line((190, 235), (486, 235), color="green"); pic.text(340, 224, "3. Anfrage"); pic.line((660, 115), (736, 115), color="green")
pic.line((190, 325), (310, 325), color="red", dashed=True); pic.cross(330, 325); pic.text(340, 300, "ohne Zertifikat: Abbruch", italic=True)
pic.save("client-zertifikat.svg")
