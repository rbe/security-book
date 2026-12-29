"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 520, "Path of a web request and the ten risks", "Browser, web proxy, application, database. Under each station are the risks that arise there, with a short explanation.")
pic.box(10, 30, 120, 80, ["Browser", "do not trust"], "red"); pic.box(170, 30, 140, 80, ["Web proxy", "TLS ends here"], "yellow"); pic.box(375, 30, 210, 80, ["Application", "checks and decides"], "blue"); pic.box(700, 30, 140, 80, ["Database"], "green")
pic.line((130, 70), (166, 70)); pic.line((310, 70), (371, 70)); pic.line((585, 70), (696, 70))
def risks(x, y, w, items):
    for i, (name, meaning) in enumerate(items):
        pic.box(x, y + i * 58, w, 52, [name, meaning], "white", size=13)
for x in (240, 480, 770): pic.line((x, 110), (x, 150), arrow=False, dashed=True)
risks(60, 150, 240, (("A02 Security Misconfiguration", "set up wrongly"), ("A04 Cryptographic Failures", "badly encrypted")))
risks(310, 150, 340, (("A01 Broken Access Control", "Is this person allowed to?"), ("A07 Authentication Failures", "Is it really them?"), ("A08 Software or Data Integrity Failures", "Unchanged?"), ("A10 Mishandling of Exceptional Conditions", "What happens when it fails?")))
risks(660, 150, 225, (("A05 Injection", "Input becomes a command"),))
pic.text(450, 415, "Affects everything", 16, True)
for x, w, name, meaning in ((15, 285, "A03 Software Supply Chain Failures", "other people's components"), (310, 190, "A06 Insecure Design", "the design itself"), (510, 375, "A09 Security Logging and Alerting Failures", "missing logs and alarms")):
    pic.box(x, 430, w, 62, [name, meaning], "gray", size=13)
pic.save("request-path.svg")
