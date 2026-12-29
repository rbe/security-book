"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(820, 400, "The chain of trust", "The root CA signs the certificate of the intermediate CA, which signs the server certificate. The browser trusts the root CA because it is in its list.")
pic.box(40, 20, 330, 85, ["Root CA", "signs itself"], "yellow")
pic.box(40, 155, 330, 85, ["Intermediate CA", "authorized by the root"], "blue")
pic.box(40, 290, 330, 85, ["Server www.example.org", "Name, key, validity"], "green")
pic.line((130, 105), (130, 151)); pic.line((130, 240), (130, 286))
pic.text(145, 134, "signs", anchor="start"); pic.text(145, 269, "signs", anchor="start")
pic.box(520, 20, 270, 85, ["List in the browser", "Authorities it trusts"], "gray")
pic.box(520, 290, 270, 85, ["Browser verifies", "from the bottom up"], "white")
pic.line((516, 62), (374, 62), dashed=True); pic.text(445, 50, "contains")
pic.line((516, 332), (374, 332)); pic.line((440, 332), (440, 197), (374, 197)); pic.line((440, 197), (440, 80), (374, 80))
pic.save("chain-of-trust.svg")

pic = Drawing(820, 440, "Steps of a TLS connection", "The client sends Client Hello with the name of the website in plaintext. After the server's answer, the certificate and data are encrypted.")
pic.box(40, 15, 150, 44, "Client", "blue"); pic.box(630, 15, 150, 44, "Server", "green")
pic.raw('<rect x="20" y="75" width="780" height="135" rx="8" fill="#f9e1de" opacity=".55"/><rect x="20" y="220" width="780" height="205" rx="8" fill="#e3f1e5" opacity=".7"/>')
pic.line((115, 59), (115, 420), arrow=False, width=1.5); pic.line((705, 59), (705, 420), arrow=False, width=1.5)
pic.text(35, 97, "readable", 15, True, "start", "red")
def message(y, r, t, g=False):
    a, c = (115, 705) if r else (705, 115)
    pic.line((a, y), (c, y), color="green" if g else "dark"); pic.text(410, y - 9, t)
message(135, 1, "Client Hello: www.example.org (SNI), my key share"); message(192, 0, "Server Hello: my key share")
pic.text(410, 243, "encrypted from here on", 15, True, color="green")
message(285, 0, "Certificate and proof of the private key", True); message(340, 1, "Request: the home page, please", True); message(395, 0, "Answer: content of the page", True)
pic.save("tls-steps.svg")

pic = Drawing(900, 400, "Why FIDO2 helps against phishing", "On the left, a person enters the one-time code on the fake site, and the attacker passes it on to the real site. On the right, there is no entry for the wrong name, and the key does not sign.")
for x, t1, k in ((20, "Code from the phone", 0), (470, "Security key", 1)):
    pic.text(x + 205, 30, t1, 17, True); pic.box(x, 50, 150, 80, ["Person"], "blue"); pic.box(x + 260, 50, 150, 80, ["Fake site", "spaarkasse"], "red"); pic.box(x + 260, 230, 150, 80, ["Real site", "sparkasse"], "green")
    if k == 0:
        pic.line((x + 150, 90), (x + 256, 90), color="red"); pic.text(x + 203, 78, "Code"); pic.line((x + 335, 130), (x + 335, 226), color="red"); pic.text(x + 320, 184, "passed on", anchor="end"); pic.text(x + 205, 360, "The attacker is signed in", 16, True, color="red")
    else:
        pic.box(x, 230, 150, 80, ["Key", "knows only sparkasse"], "yellow", size=13); pic.line((x + 75, 130), (x + 75, 226)); pic.line((x + 150, 90), (x + 190, 90), color="red", dashed=True); pic.cross(x + 210, 90)
        pic.line((x + 150, 270), (x + 256, 270), color="green"); pic.text(x + 203, 258, "yes"); pic.text(x + 205, 360, "There is nothing for the fake site", 16, True, color="green")
pic.save("fido2.svg")
