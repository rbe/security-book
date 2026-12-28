"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 470, "One input, five receivers", "On the left the input, in the middle the application. Arrows lead to five receivers. Next to each one are the attack and the protection.")
pic.box(10, 185, 130, 100, ["Input", "text from", "strangers"], "red"); pic.box(185, 185, 140, 100, ["Application", "checks whether", "it makes sense"], "blue")
pic.line((140, 235), (181, 235), color="red")
pic.text(465, 28, "Receiver", 16, True); pic.text(730, 28, "Attack and protection", 16, True)
for i, (receiver, attack, protection) in enumerate((
        ("Database", "SQL injection", "placeholders"),
        ("Command line", "Command injection", "no shell, arguments one by one"),
        ("Template", "Template injection", "input only as a value"),
        ("File system", "Path traversal", "number instead of name, check the path"),
        ("Browser", "Cross-site scripting (XSS)", "encode, to suit the place"))):
    y = 45 + i * 84
    pic.line((325, 235), (386, y + 34)); pic.box(390, y, 150, 68, receiver, "gray")
    pic.line((540, y + 34), (571, y + 34), arrow=False); pic.box(575, y, 310, 68, [attack, protection], "green")
pic.save("receivers.svg")

pic = Drawing(900, 400, "Forged request (CSRF)", "The foreign page triggers a request in the boss's browser. The browser adds the cookie. The application checks the origin and rejects it.")
pic.box(20, 40, 230, 90, ["Foreign page", "“office chairs”"], "red"); pic.box(330, 130, 220, 130, ["The boss's browser", "has the cookie", "of the application"], "blue"); pic.box(650, 130, 230, 130, ["Application", "Cookie valid?", "Its own origin?"], "yellow")
pic.line((250, 85), (440, 85), (440, 126), color="red"); pic.text(345, 72, "1. triggers request", color="red")
pic.line((550, 195), (646, 195), color="red"); pic.text(598, 160, "2. order", 14, color="red"); pic.text(598, 180, "+ cookie", 14, color="red")
pic.box(20, 220, 230, 90, ["Own page", "button “Approve”"], "green"); pic.line((250, 265), (290, 265), (290, 225), (326, 225), color="green")
pic.line((765, 260), (765, 306)); pic.box(330, 310, 550, 70, ["Cookie valid, origin foreign: reject", "Cookie valid, origin its own: execute"], "white", 0)
pic.save("csrf.svg")

pic = Drawing(900, 360, "The server as a messenger (SSRF)", "The attacker does not reach the internal service directly. They give its address to the application. The list of allowed targets and the firewall stop the request.")
pic.box(15, 130, 150, 90, ["Attacker"], "red"); pic.box(330, 110, 190, 130, ["Application", "“load logo from ...”", "list of allowed", "targets (allowlist)"], "blue"); pic.box(720, 130, 165, 90, ["Internal service", "10.10.10.10"], "green")
pic.line((165, 175), (326, 175), color="red"); pic.text(247, 150, "internal", 14); pic.text(247, 167, "address", 14)
pic.line((520, 175), (596, 175), color="red", arrow=False); pic.box(600, 110, 50, 130, ["pf"], "yellow"); pic.line((650, 175), (716, 175), dashed=True); pic.cross(683, 175)
pic.line((90, 130), (90, 50), (800, 50), (800, 126), dashed=True); pic.cross(445, 50); pic.text(445, 30, "direct way blocked")
pic.text(425, 275, "1st barrier: only known targets", 15, True); pic.text(625, 315, "2nd barrier: web may not go into the LAN", 15, True); pic.line((625, 298), (625, 244))
pic.save("ssrf.svg")
