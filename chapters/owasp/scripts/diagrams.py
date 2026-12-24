"""Draws the diagrams of this chapter. Run all chapters with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 520, "Weg einer Webanfrage und die zehn Risiken", "Browser, Webproxy, Anwendung, Datenbank. Unter jeder Station stehen die Risiken, die dort entstehen, mit ihrem englischen Namen und einer deutschen Erklärung.")
pic.box(10, 30, 120, 80, ["Browser", "nicht vertrauen"], "red"); pic.box(170, 30, 140, 80, ["Webproxy", "TLS endet hier"], "yellow"); pic.box(375, 30, 210, 80, ["Anwendung", "prüft und entscheidet"], "blue"); pic.box(700, 30, 140, 80, ["Datenbank"], "green")
pic.line((130, 70), (166, 70)); pic.line((310, 70), (371, 70)); pic.line((585, 70), (696, 70))
def risks(x, y, w, items):
    for i, (name, meaning) in enumerate(items):
        pic.box(x, y + i * 58, w, 52, [name, meaning], "white", size=13)
for x in (240, 480, 770): pic.line((x, 110), (x, 150), arrow=False, dashed=True)
risks(60, 150, 240, (("A02 Security Misconfiguration", "falsch eingerichtet"), ("A04 Cryptographic Failures", "schlecht verschlüsselt")))
risks(310, 150, 340, (("A01 Broken Access Control", "Darf die Person das?"), ("A07 Authentication Failures", "Ist sie es wirklich?"), ("A08 Software or Data Integrity Failures", "Unverändert?"), ("A10 Mishandling of Exceptional Conditions", "Was geschieht bei Fehlern?")))
risks(660, 150, 225, (("A05 Injection", "Eingabe wird zum Befehl"),))
pic.text(450, 415, "Betrifft alles", 16, True)
for x, w, name, meaning in ((15, 285, "A03 Software Supply Chain Failures", "fremde Bestandteile"), (310, 190, "A06 Insecure Design", "der Entwurf selbst"), (510, 375, "A09 Security Logging and Alerting Failures", "fehlende Protokolle und Alarme")):
    pic.box(x, 430, w, 62, [name, meaning], "gray", size=13)
pic.save("anfrageweg.svg")
