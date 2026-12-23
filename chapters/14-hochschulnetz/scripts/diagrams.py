"""Draws the diagrams of chapter 14. Run all chapters with: make diagrams"""
import sys
from pathlib import Path

CHAPTER = Path(__file__).resolve().parents[1]
IMAGES = CHAPTER / "images"
sys.path.insert(0, str(CHAPTER.parents[1] / "tools"))
from svg import Drawing

pic = Drawing(900, 440, "Der Angriffsweg der Fallstudie", "Gestohlenes Konto, VPN, Labore, Server des Rechenzentrums, Virtualisierung. Unter jeder Station steht die Maßnahme, die den Weg unterbrochen hätte.")
stations = (("1. Konto", "gestohlenes", "Passwort"), ("2. VPN", "ohne zweiten", "Faktor"), ("3. Labore", "schwache", "Admin-Konten"), ("4. Server", "gleiches", "Passwort"), ("5. Virtuali-", "sierung: 252", "Server aus"))
measures = (("Zweiter Faktor", "am VPN"), ("Rolle begrenzt", "die Ziele"), ("Labore einzeln", "trennen"), ("Sprungrechner,", "eigene Zone"))
for i, s in enumerate(stations):
    x = 15 + i * 180
    pic.box(x, 40, 145, 105, list(s), "red" if i else "gray")
    if i < 4:
        pic.line((x + 145, 92), (x + 176, 92), color="#9b2c1f"); xx = x + 162
        pic.line((xx, 226), (xx, 112), color="#2f6b3a"); pic.box(xx - 78, 230, 156, 72, list(measures[i]), "green", 0)
pic.text(450, 345, "Jede grüne Maßnahme unterbricht den Weg an ihrer Stelle", 16, True, color="#2f6b3a")
pic.box(150, 370, 600, 50, "Überwachung (Kapitel 16) hätte die sechs Tage sichtbar gemacht", "yellow", 0)
pic.save(IMAGES / "angriffsweg.svg")

pic = Drawing(900, 560, "Zonen einer Hochschule", "Links die Nutzernetze, in der Mitte die Firewall und der Webproxy, rechts Datenbanken und Technikverwaltung. Nutzer erreichen nur den Webproxy, dieser die Datenbank. Die Technikverwaltung ist nur über den Sprungrechner erreichbar.")
pic.text(120, 28, "Nutzernetze", 16, True)
for i, (n, c) in enumerate((("Verwaltung", "blue"), ("Studierende", "blue"), ("Labor Physik", "yellow"), ("Labor Informatik", "yellow"), (["Fernzugang", "nach Rolle getrennt"], "blue"), ("Gäste", "gray"))):
    pic.box(20, 45 + i * 80, 200, 58, n, c)
    if i < 5: pic.line((220, 74 + i * 80), (346, 74 + i * 80), color="#2f6b3a")
pic.box(350, 45, 110, 378, ["fw", "Zonen", "und Anker"], "red"); pic.line((220, 474), (405, 474), arrow=False); pic.line((405, 474), (405, 427))
pic.line((460, 120), (536, 120), color="#2f6b3a"); pic.text(498, 108, "443", 15)
pic.box(540, 75, 150, 90, ["Webproxy", "Zone Server"], "green"); pic.line((690, 120), (736, 120), color="#2f6b3a"); pic.box(740, 75, 145, 90, ["Datenbanken", "nur vom Proxy"], "green")
pic.box(540, 225, 150, 80, ["Haustechnik", "keine Nutzer"], "gray"); pic.line((460, 265), (505, 265), color="#9b2c1f", dashed=True); pic.cross(520, 265)
pic.box(740, 340, 145, 100, ["Technik-", "verwaltung", "Insel"], "red"); pic.box(540, 350, 150, 80, ["Sprungrechner", "zweiter Faktor"], "yellow"); pic.line((460, 390), (536, 390)); pic.line((690, 390), (736, 390))
pic.text(640, 505, "Gäste kommen nur ins Internet", 15, italic=True)
pic.save(IMAGES / "campus-zonen.svg")

pic = Drawing(880, 430, "Zentrale Grenzen und Anker", "Ein Paket durchläuft zuerst die zentralen Grenzen, dann beim Ausgang den Anker des Zielinstituts. Die zentrale Stelle pflegt Stufe 1, jedes Institut nur seinen eigenen Anker.")
pic.box(20, 160, 120, 80, ["Paket", "aus Labor B"], "blue"); pic.box(200, 60, 250, 280, ["Stufe 1: Eingang", "Kern gesperrt (quick)", "Nutzer zum Webproxy", "Labor zu Labor möglich", "Studierende: nie"], "red")
pic.box(520, 40, 160, 100, ["Anker Physik", "Stufe 2: Ausgang"], "yellow"); pic.box(520, 260, 160, 100, ["Anker Informatik", "Stufe 2: Ausgang"], "yellow"); pic.box(740, 40, 125, 100, ["Labor", "Physik"], "green"); pic.box(740, 260, 125, 100, ["Labor", "Informatik"], "green")
pic.line((140, 200), (196, 200)); pic.line((450, 90), (516, 90)); pic.line((450, 310), (516, 310)); pic.line((680, 90), (736, 90), color="#2f6b3a"); pic.line((680, 310), (736, 310), color="#2f6b3a")
pic.text(325, 375, "pflegt: Rechenzentrum", 15, True); pic.text(600, 168, "pflegt: Physik", 15, True); pic.text(600, 388, "pflegt: Informatik", 15, True)
pic.save(IMAGES / "anker.svg")
