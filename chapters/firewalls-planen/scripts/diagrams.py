"""Draws the diagrams of this chapter. Run all chapters with: make diagrams"""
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
