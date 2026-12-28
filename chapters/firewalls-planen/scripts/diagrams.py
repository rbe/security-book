"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(880, 390, "Zustandsverfolgung", "Der Client beginnt eine Verbindung, die Regel erlaubt sie und ein Zustand entsteht. Die Antwort passt zum Zustand. Eine fremde Anfrage von außen hat weder Regel noch Zustand und wird gesperrt.")
pic.box(20, 40, 150, 320, ["Client", "10.10.10.10"], "blue"); pic.box(710, 40, 150, 320, ["Server", "10.10.30.10"], "green")
pic.box(340, 40, 200, 90, ["Regel", "LAN darf zu Port 3000"], "white"); pic.box(340, 165, 200, 90, ["Zustandstabelle", "(state table)", "Verbindung gemerkt"], "yellow")
pic.line((170, 85), (336, 85), color="green"); pic.line((540, 85), (706, 85), color="green"); pic.text(253, 72, "1. Anfrage"); pic.line((440, 130), (440, 161))
pic.line((706, 210), (544, 210), color="green"); pic.line((336, 210), (174, 210), color="green"); pic.text(623, 197, "2. Antwort")
pic.line((706, 320), (460, 320), color="red"); pic.cross(440, 320); pic.text(600, 306, "3. eigene Anfrage"); pic.text(300, 326, "keine Regel, kein Zustand", italic=True)
pic.save("zustandstabelle.svg")

pic = Drawing(880, 450, "Zonen und erlaubte Richtungen", "Vom LAN gehen erlaubte Pfeile zur Firewall und zur DMZ, vom Gastnetz einer zur DMZ. Von der DMZ geht kein Pfeil ins LAN oder Gastnetz.")
pic.box(30, 40, 230, 120, ["LAN", "vertrauenswürdig", "10.10.10.0/24"], "blue"); pic.box(30, 290, 230, 120, ["Gastnetz", "nicht vertrauenswürdig", "10.10.20.0/24"], "gray")
pic.box(620, 165, 230, 120, ["DMZ", "gilt als gefährdet", "10.10.30.0/24"], "yellow"); pic.box(370, 175, 120, 100, ["fw", "Firewall"], "red")
pic.line((260, 80), (740, 80), (740, 161), color="green"); pic.text(500, 68, "SSH und Anwendung")
pic.line((260, 370), (740, 370), (740, 289), color="green"); pic.text(500, 392, "nur Anwendung")
pic.line((260, 130), (430, 130), (430, 171), color="green"); pic.text(345, 120, "SSH")
pic.line((145, 286), (145, 164), color="red", dashed=True); pic.cross(145, 225); pic.line((616, 225), (560, 225), color="red", dashed=True); pic.cross(535, 225)
pic.save("zonen.svg")

HEIGHT = 650


def zones(pic, y, finance):
    def box(x, top, w, h, *rest, **more):
        pic.box(x, y + top, w, h, *rest, **more)

    def arrow(*points):
        pic.line(*((px, y + py) for px, py in points), color="green")

    def blocked(x):
        pic.line((x, y + 440), (x, y + 392), color="red", dashed=True, arrow=False)
        pic.cross(x, y + 374)

    title = "Neun Zonen: mit Personal und Finanzen" if finance else "Acht Zonen: mit Protokollen"
    pic.text(10, y + 28, title, 21, bold=True, anchor="start")
    box(10, 50, 740, 74, ["1 Administration (management)", "1 Rechner der IT, verwaltet alle Zonen außer Gäste"], "red", size=17)
    box(765, 50, 85, 74, ["Internet"], "white", size=16, dashed=True)
    box(10, 200, 110, 150, ["2 Geräte", "(devices)", "Drucker", "Kameras"], "gray", size=17)
    box(175, 200, 110, 150, ["3 Server", "Dateien"] if finance else ["3 Server", "Dateien,", "auch", "Gehälter"], "green", size=17)
    if finance:
        box(335, 200, 160, 98, ["9 Personal,", "Finanzen", "(HR, finance)", "eigener Server"], "yellow", bold=2, size=16)
    box(545, 200, 120, 150, ["4 Sicherung", "(backup)"], "red", size=17)
    box(715, 200, 135, 150, ["5 DMZ", "Webserver"], "gray", size=17)
    box(10, 440, 740, 74, ["6 Arbeitsplätze (LAN)", "10 Rechner" if finance else "12 Rechner, auch Personal und Finanzen"], "blue", size=17)
    box(765, 440, 85, 74, ["7 Gäste", "(guests)"], "gray", size=16)
    senders = "Die Zonen 1 bis 6 und 9" if finance else "Die Zonen 1 bis 6"
    box(10, 560, 840, 74, ["8 Protokolle (logs)", senders + " liefern hier ab. Von hier beginnt keine Verbindung."], "yellow", size=17)
    for x in (65, 230, 605, 735) + ((415,) if finance else ()):
        arrow((x, 124), (x, 196))
    arrow((147, 124), (147, 436))
    arrow((807, 124), (807, 196))
    arrow((807, 440), (807, 354))
    for x, label, anchor, dx in ((65, "drucken", "end", -4), (230, "Dateien", "start", 10), (735, "Website", "end", -10)):
        arrow((x, 440), (x, 354))
        pic.text(x + dx, y + 402, label, 15, anchor=anchor)
    blocked(605)
    if finance:
        blocked(415)
        arrow((545, 250), (499, 250))
        pic.text(521, y + 234, "holt", 15)
    arrow((545, 325), (289, 325))
    pic.text(415, y + 318, "holt ab", 15)
    arrow((665, 275), (711, 275))
    pic.text(689, y + 259, "holt", 15)
    arrow((380, 514), (380, 556))
    pic.text(392, y + 542, "Protokolle", 15, anchor="start")


pic = Drawing(860, 2 * HEIGHT + 100, "Acht und neun Zonen im Vergleich", "Beide Aufteilungen haben eine eigene Zone für Protokolle, und die Administration erreicht die Arbeitsplätze. In der zweiten haben Personal und Finanzen eine eigene Zone, in die nur Administration und Datensicherung dürfen.")
zones(pic, 0, False)
zones(pic, HEIGHT + 20, True)
for n, line in enumerate(("Pfeil: Wer darf die Verbindung beginnen? Immer durch die Firewall.", "Ohne Pfeil: gesperrt, bis auf das Abliefern und Verwalten bei Zone 8.", "Wege von innen ins Internet sind nicht gezeigt.")):
    pic.text(10, 2 * HEIGHT + 38 + 24 * n, line, 16, anchor="start", italic=True)
pic.save("zonen-buero.svg")
