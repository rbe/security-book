"""Draws the diagrams of this chapter. Run all chapters with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 400, "Fünf Ansatzpunkte für Angriffe", "Von links nach rechts: Mensch, Konto, Weg, Programm, Erreichbarkeit. Unter jeder Station stehen die Angriffe, die dort ansetzen.")
points = ((["Mensch", "liest, klickt,", "entscheidet"], ["Phishing", "Chef-Betrug", "ClickFix", "verseuchter Anhang"]),
          (["Konto", "Name und", "Passwort"], ["Brute Force", "Password Spraying", "Credential Stuffing"]),
          (["Weg", "Leitung, Funk,", "Namen"], ["Man-in-the-Middle", "ARP-Spoofing", "DNS-Spoofing", "falsches WLAN"]),
          (["Programm", "verarbeitet", "Eingaben"], ["Pufferüberlauf", "Injection, XSS", "Zero-Day", "Lieferkette"]),
          (["Erreichbarkeit", "Leitung und", "Leistung"], ["DoS", "DDoS"]))
for i, (station, attacks) in enumerate(points):
    x = 12 + i * 178
    pic.box(x, 50, 160, 95, station, "blue")
    if i < 4: pic.line((x + 160, 97), (x + 176, 97))
    pic.box(x, 200, 160, 130, attacks, "red", 0)
    pic.line((x + 80, 200), (x + 80, 149), color="red")
pic.text(450, 28, "So arbeitet jemand mit einem Dienst", 16, True); pic.text(450, 368, "Hier setzen die Angriffe an", 16, True, color="red")
pic.save("ansatzpunkte.svg")

pic = Drawing(900, 400, "Ablauf eines Phishing-Angriffs", "Der Angreifer schickt eine Nachricht. Das Opfer gibt sein Passwort auf der falschen Seite ein. Diese reicht es an die echte Seite weiter. Der Angreifer ist angemeldet.")
pic.box(30, 40, 190, 85, ["Angreifer"], "red"); pic.box(30, 265, 190, 85, ["Mira", "liest ihre Post"], "blue")
pic.box(390, 265, 190, 85, ["Falsche Seite", "sieht echt aus"], "red"); pic.box(680, 265, 190, 85, ["Echte Seite", "Postfach"], "green")
pic.line((125, 125), (125, 261), color="red"); pic.text(140, 188, "1. „Ihr Postfach ist voll,", anchor="start"); pic.text(140, 208, "bitte hier anmelden“", anchor="start")
pic.line((220, 307), (386, 307)); pic.text(303, 294, "2. Passwort, Code")
pic.line((580, 307), (676, 307), color="red"); pic.text(628, 294, "3. sofort"); pic.text(628, 330, "weiter")
pic.line((220, 82), (775, 82), (775, 261), color="red"); pic.text(500, 69, "4. meldet sich als Mira an, liest mit, schreibt an ihre Kontakte")
pic.text(450, 385, "Ein Sicherheitsschlüssel unterbricht Schritt 2: Für den falschen Namen gibt er nichts heraus", 15, True, color="green")
pic.save("phishing.svg")

pic = Drawing(900, 360, "Ablauf eines Erpressungsangriffs", "Fünf Schritte: Einstieg, Ausbreitung, Daten kopieren, Sicherung löschen, verschlüsseln. Unter jedem Schritt steht, was ihn aufhält.")
steps = ((["1. Einstieg", "Anhang, Konto,", "Schwachstelle"], ["Filter, Updates,", "zweiter Faktor"]), (["2. Ausbreitung", "von Rechner", "zu Rechner"], ["Zonen, eigene", "Passwörter"]),
         (["3. Kopieren", "Daten fließen", "hinaus"], ["ausgehend nur", "das Nötige"]), (["4. Sicherung", "suchen und", "löschen"], ["Kopie, die", "niemand löscht"]), (["5. Verschlüsseln", "und Geld", "verlangen"], ["Rücksicherung,", "vorher geübt"]))
for i, (step, stop) in enumerate(steps):
    x = 12 + i * 178
    pic.box(x, 40, 155, 95, step, "red")
    if i < 4: pic.line((x + 155, 87), (x + 174, 87), color="red")
    pic.box(x, 200, 155, 75, stop, "green", 0); pic.line((x + 77, 200), (x + 77, 139), color="green")
pic.line((12, 312), (700, 312), both=True); pic.text(356, 335, "oft Tage: Zeit zum Bemerken"); pic.text(802, 317, "oft nur Stunden", 15, True, color="red")
pic.save("erpressung.svg")

pic = Drawing(900, 430, "Drei Arten, Passwörter anzugreifen", "Brute Force: viele Passwörter für ein Konto. Password Spraying: ein Passwort für viele Konten. Credential Stuffing: gestohlene Paare eines anderen Dienstes.")
for i, (name, left, right, note, defence) in enumerate((
        ("Brute Force", ["123456", "sommer26", "passwort1"], ["jonas"], ["viele Passwörter,", "ein Konto"], ["Bremse hilft"]),
        ("Password Spraying", ["sommer26"], ["jonas", "mira", "chefin"], ["ein Passwort,", "viele Konten"], ["Bremse hilft nicht"]),
        ("Credential Stuffing", ["mira: Rk7…", "ute: w9T…", "jan: hallo"], ["mira", "ute", "jan"], ["gestohlene Paare", "eines anderen Dienstes"], ["Bremse hilft kaum"]))):
    x = 15 + i * 298
    pic.text(x + 137, 30, name, 17, True)
    ys = lambda n: [150] if n == 1 else [80, 150, 220]
    for y, word in zip(ys(len(left)), left): pic.box(x, y - 22, 115, 44, word, "red", 0)
    for y, word in zip(ys(len(right)), right): pic.box(x + 185, y - 22, 90, 44, word, "blue", 0)
    if len(left) == len(right):
        for y in ys(3): pic.line((x + 115, y), (x + 181, y), color="red")
    else:
        for a in ys(len(left)):
            for b in ys(len(right)): pic.line((x + 115, a), (x + 181, b), color="red")
    pic.text(x + 137, 280, note[0]); pic.text(x + 137, 301, note[1])
    pic.box(x + 32, 320, 210, 38, defence, "yellow", 0)
pic.box(15, 375, 870, 42, "Ein zweiter Faktor hilft gegen alle drei", "green")
pic.save("passwortangriffe.svg")

pic = Drawing(900, 420, "Der Angreifer in der Mitte", "Oben die gedachte Verbindung zwischen Laptop und Bank. Unten läuft sie über den Angreifer. Ohne Prüfung liest er mit, mit geprüftem Zertifikat bricht die Verbindung ab.")
pic.box(30, 40, 170, 70, ["Laptop"], "blue"); pic.box(700, 40, 170, 70, ["Bank"], "green"); pic.line((200, 75), (696, 75), both=True, color="green"); pic.text(450, 62, "So sieht es für beide aus")
pic.box(30, 190, 170, 80, ["Laptop", "„Du bist die Bank“"], "blue"); pic.box(365, 190, 170, 80, ["Angreifer", "liest und ändert"], "red"); pic.box(700, 190, 170, 80, ["Bank", "„Du bist der Laptop“"], "green")
pic.line((200, 230), (361, 230), both=True, color="red"); pic.line((535, 230), (696, 230), both=True, color="red"); pic.text(450, 172, "So läuft es wirklich", 15, True, color="red")
pic.box(30, 320, 405, 75, ["Zertifikat nicht geprüft oder weggeklickt", "Der Angreifer liest alles mit"], "red"); pic.box(465, 320, 405, 75, ["Zertifikat geprüft", "Warnung, die Verbindung kommt nicht zustande"], "green")
pic.save("mitm.svg")

pic = Drawing(900, 430, "ARP-Spoofing", "Links fragt der Rechner nach der Hardwareadresse des Gateways und bekommt die richtige. Rechts antwortet der Angreifer mit seiner eigenen, und der Verkehr nimmt den Umweg über ihn.")
for x, title in ((20, "Normal"), (470, "Mit gefälschter Antwort")): pic.text(x + 205, 28, title, 17, True)
for x in (20, 470):
    pic.box(x, 50, 410, 48, "„Wer hat 192.168.10.1?“", "gray", 0)
    pic.box(x, 200, 130, 90, ["Rechner", "192.168.10.20"], "blue"); pic.box(x + 280, 200, 130, 90, ["Router", "Karte …0e:91"], "green")
pic.line((300, 150), (85, 150), (85, 196), color="green"); pic.text(312, 155, "„Ich, …0e:91“", anchor="start"); pic.line((150, 245), (296, 245), color="green"); pic.text(223, 232, "Verkehr")
pic.box(610, 330, 130, 80, ["Angreifer", "Karte …66:0a"], "red")
pic.line((750, 150), (535, 150), (535, 196), color="red"); pic.text(762, 155, "„Ich, …66:0a“", anchor="start", color="red")
pic.line((535, 290), (535, 370), (606, 370), color="red"); pic.line((740, 370), (815, 370), (815, 294), color="red")
pic.line((600, 245), (655, 245), color="dark", dashed=True, arrow=False); pic.cross(675, 245); pic.line((695, 245), (746, 245), color="dark", dashed=True, arrow=False)
pic.text(225, 370, "Die Antwort trägt keine Unterschrift.", italic=True); pic.text(225, 392, "Der Rechner merkt sie sich trotzdem.", italic=True)
pic.save("arp-spoofing.svg")

pic = Drawing(900, 400, "Drei Stellen für falsche DNS-Antworten", "Der Laptop fragt den Router, dieser den Namensserver, dieser den Eintrag der Domain. An jeder Stelle kann die Antwort verfälscht werden.")
pic.text(450, 28, "„Welche Adresse hat bank.example?“", 16, True)
for x, box, color in ((15, ["Laptop"], "blue"), (245, ["Router", "nennt den", "Namensserver"], "gray"), (480, ["Namensserver", "sucht und", "merkt sich"], "gray"), (735, ["Eintrag", "beim Verwalter", "der Domain"], "gray")):
    pic.box(x, 55, 150, 95, box, color)
for a, b in ((165, 241), (395, 476), (630, 731)): pic.line((a, 102), (b, 102), both=True)
for x, aim, lines in ((210, 320, ["1. Einstellung", "zeigt auf fremden", "Namensserver"]), (485, 680, ["2. Gefälschte", "Antwort ist schneller", "als die echte"]), (705, 810, ["3. Konto beim", "Verwalter ist", "übernommen"])):
    pic.box(x, 200, 175, 95, lines, "red"); pic.line((min(x + 160, aim), 200), (aim, 154 if aim != 680 else 112), color="red")
for x, text in ((210, ["Router: eigenes", "Passwort, Updates"]), (485, ["DNSSEC, zufälliger", "Port"]), (705, ["zweiter Faktor am", "Domainkonto"])): pic.box(x, 320, 175, 60, text, "green", 0)
pic.text(15, 252, "Fälschung", 16, True, "start", "red"); pic.text(15, 355, "Abwehr", 16, True, "start", "green")
pic.save("dns-spoofing.svg")

pic = Drawing(900, 330, "Der falsche Zugangspunkt", "Zwei Zugangspunkte senden denselben Namen. Der Laptop verbindet sich mit dem stärkeren Signal, das vom Angreifer kommt.")
pic.box(370, 125, 160, 80, ["Laptop", "sucht „Buero“"], "blue"); pic.box(30, 40, 190, 80, ["Echtes WLAN", "Name: „Buero“"], "green"); pic.box(655, 40, 235, 80, ["Falsches WLAN (evil twin)", "Name: „Buero“"], "red")
pic.line((366, 150), (224, 90), dashed=True, arrow=False); pic.text(290, 98, "schwach", anchor="start")
pic.line((534, 150), (651, 90), color="red", width=5); pic.text(596, 98, "stark", anchor="end", color="red")
pic.box(680, 215, 190, 80, ["Angreifer", "sitzt in der Mitte"], "red"); pic.line((775, 120), (775, 211), color="red")
pic.box(30, 225, 500, 60, ["Abwehr: Zertifikat des WLANs prüfen, WPA3, HTTPS, VPN"], "green", 0)
pic.save("falsches-wlan.svg")

pic = Drawing(900, 440, "Pufferüberlauf", "Oben passt der Name Jonas in acht Felder. Unten ist die Eingabe zu lang und überschreibt den Schutzwert und die Rücksprungadresse dahinter.")
def memory(y, letters, guard, target, bad):
    for i in range(8):
        pic.box(40 + i * 52, y, 48, 56, letters[i] if i < len(letters) else "", "blue", 0, 17)
    pic.box(466, y, 170, 56, guard, "red" if bad else "yellow", 0); pic.box(646, y, 220, 56, target, "red" if bad else "green", 0)
pic.text(246, 75, "Puffer: Platz für 8 Zeichen", 15, True); pic.text(551, 57, "Schutzwert", 15, True); pic.text(551, 77, "(stack canary)"); pic.text(756, 57, "Rücksprungadresse", 15, True); pic.text(756, 77, "(return address)")
pic.text(40, 35, "Eingabe „Jonas“ passt", 17, True, "start", "green"); memory(90, "Jonas", "unverändert", "zurück ins Programm", False)
pic.text(40, 205, "Eingabe „Jonas-aus-dem-Planungsbuero“ läuft über", 17, True, "start", "red"); memory(225, "Jonas-au", "s-dem-Pl", "anungsbuero", True)
pic.line((246, 300), (860, 300), color="red"); pic.text(553, 323, "schreibt einfach weiter", color="red")
pic.box(40, 350, 400, 68, ["Ohne Schutz", "Das Programm springt, wohin die Eingabe zeigt"], "red"); pic.box(466, 350, 400, 68, ["Mit geprüftem Schutzwert", "Das Programm bricht vor dem Sprung ab"], "green")
pic.save("pufferueberlauf.svg")

pic = Drawing(900, 400, "Eingaben, die zu Befehlen werden", "Links Injection: Die Eingabe wird Teil des Datenbankbefehls. Rechts Cross-Site-Scripting: Ein Kommentar wird im Browser anderer Besucher als Programm ausgeführt.")
for x, title, first, second, third, victim in ((20, "Injection", ["Suchfeld", "Eingabe mit", "Befehlsteil"], ["Anwendung", "setzt sie in", "den Befehl ein"], ["Datenbank", "führt ihn aus"], "die Daten im System"),
        (470, "Cross-Site-Scripting", ["Kommentarfeld", "Text mit", "Programmcode"], ["Anwendung", "zeigt ihn", "unverändert an"], ["Browser", "führt ihn aus"], "andere Besucher")):
    pic.text(x + 205, 30, title, 17, True)
    pic.box(x, 50, 175, 95, first, "red"); pic.box(x + 235, 50, 175, 95, second, "yellow"); pic.box(x + 235, 200, 175, 80, third, "red")
    pic.line((x + 175, 97), (x + 231, 97), color="red"); pic.line((x + 322, 145), (x + 322, 196), color="red")
    pic.text(x + 105, 235, "Opfer:", 15, True); pic.text(x + 105, 256, victim)
pic.box(20, 320, 410, 55, "Abwehr: Befehl und Daten getrennt übergeben", "green", 0); pic.box(470, 320, 410, 55, "Abwehr: bei der Ausgabe zu Text machen", "green", 0)
pic.save("einschleusen.svg")

pic = Drawing(900, 330, "Lebenslauf einer Lücke", "Zeitachse mit vier Ereignissen: Lücke entsteht, Angreifer nutzt sie aus, Korrektur erscheint, du spielst sie ein. Zwischen Ausnutzung und Korrektur liegt der Zero-Day, danach die Zeit bis zum Update.")
for x, width, text, color in ((60, 200, ["unbekannt"], "gray"), (264, 230, ["Zero-Day", "keine Korrektur"], "yellow"), (498, 230, ["bekannt und offen", "Update fehlt"], "red"), (732, 130, ["geschlossen"], "green")):
    pic.box(x, 110, width, 70, text, color)
for x, lines in ((60, ["Lücke", "entsteht"]), (262, ["Angreifer", "nutzt sie aus"]), (496, ["Korrektur (Patch)", "erscheint"]), (730, ["Du spielst", "sie ein"])):
    pic.text(x, 45, lines[0], 15, True); pic.text(x, 65, lines[1], 15, True); pic.line((x, 74), (x, 106))
pic.text(379, 215, "Hier helfen Zonen,"); pic.text(379, 236, "wenige Dienste, Alarme"); pic.text(613, 215, "Hier hilft das Update:"); pic.text(613, 236, "Du bestimmst die Länge", 15, True, color="red")
pic.line((60, 275), (862, 275)); pic.text(460, 302, "Zeit")
pic.save("zero-day.svg")

pic = Drawing(900, 370, "Angriff über die Lieferkette", "Der Angreifer verändert einen Baustein. Der Hersteller baut ihn ein und verteilt ein echtes Update an drei Kunden.")
pic.box(20, 40, 160, 75, ["Angreifer"], "red"); pic.box(20, 200, 160, 85, ["Baustein", "verändert"], "red"); pic.line((100, 115), (100, 196), color="red")
pic.box(270, 200, 170, 85, ["Hersteller", "baut ihn ein"], "yellow"); pic.line((180, 242), (266, 242), color="red")
pic.box(520, 200, 130, 85, ["Update", "echt signiert"], "yellow"); pic.line((440, 242), (516, 242), color="red")
for i, name in enumerate(("Planungsbüro", "Hochschule", "Stadtwerk")):
    y = 60 + i * 110
    pic.box(740, y, 145, 70, name, "blue"); pic.line((650, 242), (695, 242), (695, y + 35), (736, y + 35), color="red")
pic.box(270, 40, 380, 75, ["Abwehr beim Kunden", "wissen, was läuft; wenig installieren; Zonen"], "green")
pic.save("lieferkette.svg")

pic = Drawing(900, 420, "DDoS-Angriff", "Der Angreifer steuert ein Botnetz. Dessen Verkehr füllt die Leitung zur Firewall. Die Anfrage der Kundin kommt nicht durch. Nur der Anbieter vor der Leitung kann filtern.")
pic.box(15, 130, 120, 70, ["Angreifer"], "red")
for i, name in enumerate(("Kamera", "Router", "PC", "Fernseher")):
    y = 30 + i * 72
    pic.box(200, y, 120, 50, name, "yellow", 0); pic.line((135, 165), (196, y + 25), color="red", width=1.5, dashed=True); pic.line((320, y + 25), (401, 140 + i * 16), color="red", width=4)
pic.text(260, 330, "Botnetz", 15, True)
pic.box(405, 105, 120, 120, ["Anbieter", "kann filtern"], "green")
pic.raw('<rect x="525" y="130" width="140" height="70" fill="#f9e1de" stroke="#9b2c1f" stroke-width="2"/>'); pic.text(595, 161, "Leitung", 15, True); pic.text(595, 181, "voll", 15, True, color="red")
pic.box(665, 120, 90, 90, ["Firewall"], "blue"); pic.box(800, 120, 90, 90, ["Server"], "blue"); pic.line((755, 165), (796, 165))
pic.box(200, 350, 120, 50, "Kundin", "white", 0); pic.line((320, 375), (465, 375), (465, 262), dashed=True); pic.cross(465, 246)
pic.text(490, 380, "kommt nicht mehr durch", anchor="start", italic=True); pic.text(710, 240, "sperrt zu spät", italic=True)
pic.save("ddos.svg")
