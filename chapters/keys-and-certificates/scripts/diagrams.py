"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(880, 400, "Mutual TLS", "The server shows its certificate, the client checks it. Then the client shows its certificate, and the server checks it against its own certificate authority. Only after that does the request reach the application.")
pic.box(20, 40, 170, 330, ["Client", "Jonas's device", "", "checks the name", "of the server"], "blue"); pic.box(490, 40, 170, 330, ["Server", "", "asks: did our", "own authority", "sign this?"], "green"); pic.box(740, 40, 125, 150, ["Application", "reachable", "only now"], "yellow")
pic.line((490, 85), (194, 85)); pic.text(342, 74, "1. Certificate of the server")
pic.line((190, 160), (486, 160), color="green"); pic.text(340, 149, "2. Certificate of the client", 15, True)
pic.line((190, 235), (486, 235), color="green"); pic.text(340, 224, "3. Request"); pic.line((660, 115), (736, 115), color="green")
pic.line((190, 325), (310, 325), color="red", dashed=True); pic.cross(330, 325); pic.text(340, 300, "without a certificate: ended", italic=True)
pic.save("client-certificate.svg")
