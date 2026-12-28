"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 400, "Angriffskette mit Erkennung und Abwehr", "Vier Angriffsschritte nebeneinander: Passwortraten, Schwachstelle ausnutzen, Bewegung zwischen Zonen, Datenabfluss. Darunter steht je eine Erkennung und eine Abwehr.")
pic.text(12, 75, "Angriff", 16, True, anchor="start"); pic.text(12, 200, "Erkennung", 16, True, anchor="start"); pic.text(12, 330, "Abwehr", 16, True, anchor="start")
for i, (a, e, w) in enumerate(((["Passwortraten", "(password guessing)"], ["Fehlversuche,", "dann ein Erfolg", "Kapitel @monitoring"], ["nur Schlüssel,", "Verbindungsgrenze", "Kapitel @running-pf und @hardening-servers"]),
    (["Schwachstelle", "ausnutzen", "(exploitation)"], ["ungewohntes", "Verhalten des", "Dienstes", "Kapitel @monitoring"], ["Updates, wenige", "Dienste und Rechte", "Kapitel @hardening-servers und @vulnerabilities"]),
    (["Bewegung", "zwischen Zonen", "(lateral movement)"], ["laut Matrix", "unmögliche", "Verbindung", "Kapitel @running-pf und @monitoring"], ["Zonen und", "Host-Firewalls", "Kapitel @planning-firewalls bis @university-network"]),
    (["Datenabfluss", "(exfiltration)"], ["Menge, Ziel", "und Uhrzeit", "Kapitel @monitoring"], ["ausgehend nur", "das Nötige", "Kapitel @planning-firewalls und @setting-up-pf"]))):
    x = 115 + i * 196
    pic.box(x, 30, 172, 80, a, "red", len(a) - 1); pic.box(x, 145, 172, 105, e, "yellow", 0); pic.box(x, 280, 172, 95, w, "green", 0)
    pic.line((x + 86, 110), (x + 86, 145), arrow=False, dashed=True); pic.line((x + 86, 250), (x + 86, 280), arrow=False, dashed=True)
    if i < 3: pic.line((x + 172, 70), (x + 192, 70))
pic.save("attack-chain.svg")
