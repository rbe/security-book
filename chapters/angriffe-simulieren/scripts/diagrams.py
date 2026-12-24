"""Draws the diagrams of this chapter. Run all chapters with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 400, "Angriffskette mit Erkennung und Abwehr", "Vier Angriffsschritte nebeneinander: Passwortraten, Schwachstelle ausnutzen, Bewegung zwischen Zonen, Datenabfluss. Darunter steht je eine Erkennung und eine Abwehr.")
pic.text(12, 75, "Angriff", 16, True, anchor="start"); pic.text(12, 200, "Erkennung", 16, True, anchor="start"); pic.text(12, 330, "Abwehr", 16, True, anchor="start")
for i, (a, e, w) in enumerate(((["Passwortraten", "(password guessing)"], ["Fehlversuche,", "dann ein Erfolg", "Kapitel @ueberwachen"], ["nur Schlüssel,", "Verbindungsgrenze", "Kapitel @pf-betreiben und @systeme-haerten"]),
    (["Schwachstelle", "ausnutzen", "(exploitation)"], ["ungewohntes", "Verhalten des", "Dienstes", "Kapitel @ueberwachen"], ["Updates, wenige", "Dienste und Rechte", "Kapitel @systeme-haerten und @schwachstellen"]),
    (["Bewegung", "zwischen Zonen", "(lateral movement)"], ["laut Matrix", "unmögliche", "Verbindung", "Kapitel @pf-betreiben und @ueberwachen"], ["Zonen und", "Host-Firewalls", "Kapitel @firewalls-planen bis @hochschulnetz"]),
    (["Datenabfluss", "(exfiltration)"], ["Menge, Ziel", "und Uhrzeit", "Kapitel @ueberwachen"], ["ausgehend nur", "das Nötige", "Kapitel @firewalls-planen und @pf-einrichten"]))):
    x = 115 + i * 196
    pic.box(x, 30, 172, 80, a, "red", len(a) - 1); pic.box(x, 145, 172, 105, e, "yellow", 0); pic.box(x, 280, 172, 95, w, "green", 0)
    pic.line((x + 86, 110), (x + 86, 145), arrow=False, dashed=True); pic.line((x + 86, 250), (x + 86, 280), arrow=False, dashed=True)
    if i < 3: pic.line((x + 172, 70), (x + 192, 70))
pic.save("angriffskette.svg")
