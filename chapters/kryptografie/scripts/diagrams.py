"""Draws the diagrams of this chapter. Run all chapters with: make diagrams"""
from svg import Drawing

pic = Drawing(820, 400, "Die Vertrauenskette", "Die Wurzelstelle unterschreibt das Zertifikat der Zwischenstelle, diese das Serverzertifikat. Der Browser vertraut der Wurzelstelle, weil sie in seiner Liste steht.")
pic.box(40, 20, 330, 85, ["Wurzelstelle (root CA)", "unterschreibt sich selbst"], "yellow")
pic.box(40, 155, 330, 85, ["Zwischenstelle (intermediate CA)", "beauftragt von der Wurzel"], "blue")
pic.box(40, 290, 330, 85, ["Server www.example.org", "Name, Schlüssel, Gültigkeit"], "green")
pic.line((130, 105), (130, 151)); pic.line((130, 240), (130, 286))
pic.text(145, 134, "unterschreibt", anchor="start"); pic.text(145, 269, "unterschreibt", anchor="start")
pic.box(520, 20, 270, 85, ["Liste im Browser", "Stellen, denen er vertraut"], "gray")
pic.box(520, 290, 270, 85, ["Browser prüft", "von unten nach oben"], "white")
pic.line((516, 62), (374, 62), dashed=True); pic.text(445, 50, "enthält")
pic.line((516, 332), (374, 332)); pic.line((440, 332), (440, 197), (374, 197)); pic.line((440, 197), (440, 80), (374, 80))
pic.save("vertrauenskette.svg")

pic = Drawing(820, 440, "Ablauf einer TLS-Verbindung", "Der Client sendet Client Hello mit dem Namen der Website im Klartext. Nach der Antwort des Servers sind Zertifikat und Daten verschlüsselt.")
pic.box(40, 15, 150, 44, "Client", "blue"); pic.box(630, 15, 150, 44, "Server", "green")
pic.raw('<rect x="20" y="75" width="780" height="135" rx="8" fill="#f9e1de" opacity=".55"/><rect x="20" y="220" width="780" height="205" rx="8" fill="#e3f1e5" opacity=".7"/>')
pic.line((115, 59), (115, 420), arrow=False, width=1.5); pic.line((705, 59), (705, 420), arrow=False, width=1.5)
pic.text(35, 97, "lesbar", 15, True, "start", "red")
def message(y, r, t, g=False):
    a, c = (115, 705) if r else (705, 115)
    pic.line((a, y), (c, y), color="green" if g else "dark"); pic.text(410, y - 9, t)
message(135, 1, "Client Hello: www.example.org (SNI), mein Schlüsselanteil"); message(192, 0, "Server Hello: mein Schlüsselanteil")
pic.text(410, 243, "ab hier verschlüsselt", 15, True, color="green")
message(285, 0, "Zertifikat und Nachweis des privaten Schlüssels", True); message(340, 1, "Anfrage: Startseite bitte", True); message(395, 0, "Antwort: Inhalt der Seite", True)
pic.save("tls-ablauf.svg")

pic = Drawing(880, 400, "Gegenseitiges TLS", "Der Server zeigt sein Zertifikat, der Client prüft es. Dann zeigt der Client sein Zertifikat, der Server prüft es gegen die eigene Zertifizierungsstelle. Erst danach erreicht die Anfrage die Anwendung.")
pic.box(20, 40, 170, 330, ["Client", "Gerät von Jonas", "", "prüft den", "Namen des Servers"], "blue"); pic.box(490, 40, 170, 330, ["Server", "", "fragt: Hat unsere", "eigene Stelle", "unterschrieben?"], "green"); pic.box(740, 40, 125, 150, ["Anwendung", "erst jetzt", "erreichbar"], "yellow")
pic.line((490, 85), (194, 85)); pic.text(342, 74, "1. Zertifikat des Servers")
pic.line((190, 160), (486, 160), color="green"); pic.text(340, 149, "2. Zertifikat des Clients", 15, True)
pic.line((190, 235), (486, 235), color="green"); pic.text(340, 224, "3. Anfrage"); pic.line((660, 115), (736, 115), color="green")
pic.line((190, 325), (310, 325), color="red", dashed=True); pic.cross(330, 325); pic.text(340, 300, "ohne Zertifikat: Abbruch", italic=True)
pic.save("client-zertifikat.svg")

pic = Drawing(900, 400, "Warum FIDO2 gegen Phishing hilft", "Links tippt ein Mensch den Einmalcode auf der falschen Seite ein, der Angreifer reicht ihn an die echte Seite weiter. Rechts gibt es für den falschen Namen keinen Eintrag, der Schlüssel unterschreibt nicht.")
for x, t1, k in ((20, "Code vom Telefon", 0), (470, "Sicherheitsschlüssel", 1)):
    pic.text(x + 205, 30, t1, 17, True); pic.box(x, 50, 150, 80, ["Mensch"], "blue"); pic.box(x + 260, 50, 150, 80, ["Falsche Seite", "spaarkasse"], "red"); pic.box(x + 260, 230, 150, 80, ["Echte Seite", "sparkasse"], "green")
    if k == 0:
        pic.line((x + 150, 90), (x + 256, 90), color="red"); pic.text(x + 203, 78, "Code"); pic.line((x + 335, 130), (x + 335, 226), color="red"); pic.text(x + 320, 184, "weitergereicht", anchor="end"); pic.text(x + 205, 360, "Der Angreifer ist angemeldet", 16, True, color="red")
    else:
        pic.box(x, 230, 150, 80, ["Schlüssel", "kennt nur sparkasse"], "yellow", size=13); pic.line((x + 75, 130), (x + 75, 226)); pic.line((x + 150, 90), (x + 190, 90), color="red", dashed=True); pic.cross(x + 210, 90)
        pic.line((x + 150, 270), (x + 256, 270), color="green"); pic.text(x + 203, 258, "ja"); pic.text(x + 205, 360, "Für die falsche Seite gibt es nichts", 16, True, color="green")
pic.save("fido2.svg")
