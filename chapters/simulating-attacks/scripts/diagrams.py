"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 400, "Kill chain with detection and defense", "Four attack steps side by side: password guessing, exploiting a vulnerability, movement between zones, exfiltration. Below each one are a detection and a defense.")
pic.text(12, 75, "Attack", 16, True, anchor="start"); pic.text(12, 200, "Detection", 16, True, anchor="start"); pic.text(12, 330, "Defense", 16, True, anchor="start")
for i, (a, e, w) in enumerate(((["Password guessing"], ["failed attempts,", "then a success", "Chapter @monitoring"], ["only keys,", "connection limit", "Chapters @running-pf and @hardening-servers"]),
    (["Exploiting a", "vulnerability"], ["unusual", "behavior of the", "service", "Chapter @monitoring"], ["updates, few", "services and rights", "Chapters @hardening-servers and @vulnerabilities"]),
    (["Movement", "between zones"], ["connection that", "the matrix", "rules out", "Chapters @running-pf and @monitoring"], ["zones and", "host firewalls", "Chapters @planning-firewalls to @university-network"]),
    (["Exfiltration"], ["amount, destination", "and time", "Chapter @monitoring"], ["outgoing only", "what is necessary", "Chapters @planning-firewalls and @setting-up-pf"]))):
    x = 115 + i * 196
    pic.box(x, 30, 172, 80, a, "red", len(a)); pic.box(x, 145, 172, 105, e, "yellow", 0); pic.box(x, 280, 172, 95, w, "green", 0)
    pic.line((x + 86, 110), (x + 86, 145), arrow=False, dashed=True); pic.line((x + 86, 250), (x + 86, 280), arrow=False, dashed=True)
    if i < 3: pic.line((x + 172, 70), (x + 192, 70))
pic.save("attack-chain.svg")
