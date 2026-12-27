"""Draws the diagrams of this chapter. Run all chapters with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 470, "Eine Eingabe, fünf Empfänger", "Links die Eingabe, in der Mitte die Anwendung. Pfeile führen zu fünf Empfängern. Neben jedem stehen der Angriff und der Schutz.")
pic.box(10, 185, 130, 100, ["Eingabe", "Text von", "Fremden"], "red"); pic.box(185, 185, 140, 100, ["Anwendung", "prüft, ob es", "sinnvoll ist"], "blue")
pic.line((140, 235), (181, 235), color="red")
pic.text(465, 28, "Empfänger", 16, True); pic.text(730, 28, "Angriff und Schutz", 16, True)
for i, (receiver, attack, protection) in enumerate((
        ("Datenbank", "SQL Injection", "Platzhalter"),
        ("Kommandozeile", "Command Injection", "ohne Shell, Argumente einzeln"),
        ("Vorlage", "Template Injection", "Eingabe nur als Wert"),
        ("Dateisystem", "Path Traversal", "Nummer statt Name, Pfad prüfen"),
        ("Browser", "Cross-Site-Scripting (XSS)", "umwandeln, passend zur Stelle"))):
    y = 45 + i * 84
    pic.line((325, 235), (386, y + 34)); pic.box(390, y, 150, 68, receiver, "gray")
    pic.line((540, y + 34), (571, y + 34), arrow=False); pic.box(575, y, 310, 68, [attack, protection], "green")
pic.save("empfaenger.svg")

pic = Drawing(900, 400, "Untergeschobene Anfrage (CSRF)", "Die fremde Seite löst im Browser der Chefin eine Anfrage aus. Der Browser legt das Cookie bei. Die Anwendung prüft die Herkunft und lehnt ab.")
pic.box(20, 40, 230, 90, ["Fremde Seite", "„Bürostühle“"], "red"); pic.box(330, 130, 220, 130, ["Browser der Chefin", "hat das Cookie", "der Anwendung"], "blue"); pic.box(650, 130, 230, 130, ["Anwendung", "Cookie gültig?", "Herkunft (origin) eigen?"], "yellow")
pic.line((250, 85), (440, 85), (440, 126), color="red"); pic.text(345, 72, "1. löst Anfrage aus", color="red")
pic.line((550, 195), (646, 195), color="red"); pic.text(598, 160, "2. Auftrag", 14, color="red"); pic.text(598, 180, "+ Cookie", 14, color="red")
pic.box(20, 220, 230, 90, ["Eigene Seite", "Knopf „Freigeben“"], "green"); pic.line((250, 265), (290, 265), (290, 225), (326, 225), color="green")
pic.line((765, 260), (765, 306)); pic.box(330, 310, 550, 70, ["Cookie gültig, Herkunft fremd: ablehnen", "Cookie gültig, Herkunft eigen: ausführen"], "white", 0)
pic.save("csrf.svg")

pic = Drawing(900, 360, "Der Server als Bote (SSRF)", "Der Angreifer erreicht den internen Dienst nicht direkt. Er nennt der Anwendung dessen Adresse. Die Liste erlaubter Ziele und die Firewall halten die Anfrage auf.")
pic.box(15, 130, 150, 90, ["Angreifer"], "red"); pic.box(330, 110, 190, 130, ["Anwendung", "„Logo laden von ...“", "Liste erlaubter", "Ziele (allowlist)"], "blue"); pic.box(720, 130, 165, 90, ["Interner Dienst", "10.10.10.10"], "green")
pic.line((165, 175), (326, 175), color="red"); pic.text(247, 150, "interne", 14); pic.text(247, 167, "Adresse", 14)
pic.line((520, 175), (596, 175), color="red", arrow=False); pic.box(600, 110, 50, 130, ["pf"], "yellow"); pic.line((650, 175), (716, 175), dashed=True); pic.cross(683, 175)
pic.line((90, 130), (90, 50), (800, 50), (800, 126), dashed=True); pic.cross(445, 50); pic.text(445, 30, "direkter Weg gesperrt")
pic.text(425, 275, "1. Sperre: nur bekannte Ziele", 15, True); pic.text(625, 315, "2. Sperre: web darf nicht ins LAN", 15, True); pic.line((625, 298), (625, 244))
pic.save("ssrf.svg")
