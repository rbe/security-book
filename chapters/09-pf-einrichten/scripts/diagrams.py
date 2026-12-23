"""Draws the diagrams of chapter 9. Run all chapters with: make diagrams"""
import sys
from pathlib import Path

CHAPTER = Path(__file__).resolve().parents[1]
IMAGES = CHAPTER / "images"
sys.path.insert(0, str(CHAPTER.parents[1] / "tools"))
from svg import Drawing

pic = Drawing(900, 420, "Regelauswertung in pf", "Links ohne quick: Alle vier Regeln werden gelesen, die letzte passende entscheidet und lässt durch. Rechts mit quick: Bei der zweiten Regel endet die Suche und das Paket wird gesperrt.")
for x, t in ((225, "ohne quick"), (675, "mit quick")): pic.text(x, 28, t, 17, True)
for x, r, e in ((25, (("block all", "passt", "yellow"), ("block from gesperrt", "passt", "yellow"), ("pass to port 22", "passt, letzte", "green"), ("pass to port 3000", "passt nicht", "gray")), ("durchgelassen", "green")),
                (475, (("block all", "passt", "yellow"), ("block quick from gesperrt", "passt, Ende", "red"), ("pass to port 22", "nicht gelesen", "gray"), ("pass to port 3000", "nicht gelesen", "gray")), ("gesperrt", "red"))):
    for i, (n, s, c) in enumerate(r):
        y = 48 + i * 72
        pic.box(x, y, 235, 50, n, c, 0, dashed=s == "nicht gelesen"); pic.text(x + 250, y + 31, s, 15, anchor="start", italic=True)
        if i < 3 and not (x == 475 and i >= 1): pic.line((x + 117, y + 50), (x + 117, y + 68))
    pic.box(x + 60, 350, 280, 50, "Ergebnis: " + e[0], e[1])
pic.save(IMAGES / "regelauswertung.svg")

pic = Drawing(880, 400, "OpenBSD als Router", "Der Router verbindet das Internet mit LAN und DMZ. Auf ihm laufen pf, dhcpd und unbound.")
pic.box(20, 150, 150, 90, ["Internet", "beliebige Absender"], "gray"); pic.box(280, 60, 270, 270, ["fw", "pf: Regeln und NAT", "dhcpd: Adressen", "unbound: Namen"], "red")
pic.box(670, 60, 190, 100, ["LAN", "Arbeitsplätze"], "blue"); pic.box(670, 230, 190, 100, ["DMZ", "Webserver"], "yellow")
pic.line((170, 195), (276, 195), both=True); pic.line((550, 110), (666, 110), both=True); pic.line((550, 280), (666, 280))
pic.text(223, 182, "egress", 15); pic.text(608, 97, "vio0", 15); pic.text(608, 267, "vio2", 15); pic.text(440, 372, "Nach außen erscheinen alle unter einer Adresse, hinein geht es nur in die DMZ", 15, italic=True)
pic.save(IMAGES / "router.svg")
