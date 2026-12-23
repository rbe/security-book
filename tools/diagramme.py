"""Erzeugt die Diagramme ab Kapitel 3. Aufruf: python3 tools/diagramme.py"""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
from svg import Bild

# --- Kapitel 3
b = Bild(900, 400, "Zwei Blickwinkel auf dieselben Daten", "Links fragt die IT-Sicherheit nach dem Schaden für die Organisation, rechts der Datenschutz nach dem Schaden für die Menschen. In der Mitte stehen gemeinsame Maßnahmen.")
b.text(140, 30, "IT-Sicherheit", 17, True); b.text(450, 30, "Gemeinsam", 17, True); b.text(760, 30, "Datenschutz", 17, True)
b.box(20, 50, 240, 90, ["Schützt die Organisation", "Was passiert uns?"], "blau"); b.box(640, 50, 240, 90, ["Schützt die Menschen", "Was passiert ihnen?"], "gruen")
b.box(330, 50, 240, 150, ["Dieselben Daten", "Vertraulichkeit", "Integrität", "Verfügbarkeit"], "gelb")
b.linie((260, 95), (326, 95)); b.linie((640, 95), (574, 95))
b.box(20, 230, 240, 130, ["Nur hier", "Baupläne, Rezepte", "Schaden für den Betrieb"], "blau", gestrichelt=True)
b.box(330, 230, 240, 130, ["Gleiche Maßnahmen", "Verschlüsselung", "Zugriffsrechte", "Datensicherung"], "weiss")
b.box(640, 230, 240, 130, ["Nur hier", "Zweck, Sparsamkeit", "Transparenz", "Rechte der Betroffenen"], "gruen", gestrichelt=True)
b.speichern("03-zwei-blickwinkel.svg")

b = Bild(900, 460, "Schwellwertanalyse", "Drei Fragen nacheinander: gesetzlicher Regelfall, Muss-Liste, zwei oder mehr Kriterien. Ein Ja führt zur Folgenabschätzung, dreimal Nein zur schriftlichen Begründung.")
for i, z in enumerate((["1. Regelfall nach", "Art. 35 Abs. 3?"], ["2. Auf der Muss-Liste", "der Aufsicht?"], ["3. Zwei oder mehr", "der neun Kriterien?"])):
    y = 20 + i * 112
    b.box(40, y, 290, 72, z, "blau", 2); b.linie((330, y + 36), (506, y + 36), farbe="#9b2c1f"); b.text(418, y + 26, "ja", 15, True)
    b.linie((185, y + 72), (185, y + 108)); b.text(200, y + 96, "nein", 15, True, "start")
b.box(510, 20, 350, 296, ["Folgenabschätzung", "Beschreiben", "Notwendigkeit prüfen", "Risiken für Menschen bewerten", "Maßnahmen festlegen", "", "Restrisiko noch hoch?", "Aufsicht vor dem Start fragen"], "rot")
b.box(40, 356, 290, 72, ["Keine DSFA", "Begründung und Datum notieren"], "gruen")
b.box(510, 356, 350, 72, ["Bei jeder Änderung", "erneut prüfen"], "gelb"); b.linie((330, 392), (506, 392), gestrichelt=True); b.linie((685, 316), (685, 352), gestrichelt=True)
b.speichern("03-dsfa.svg")

# --- Kapitel 4
b = Bild(860, 400, "Die vier Netzwerkschichten", "Vier Schichten übereinander: Anwendung, Transport, Internet, Netzzugang. Zu jeder stehen Frage, Protokolle und Werkzeuge.")
for x, t in ((95, "Schicht"), (315, "Frage"), (535, "Protokolle"), (745, "Werkzeuge")): b.text(x, 32, t, 16, True)
for i, (n, f, p, w, c) in enumerate((("Anwendung", "Was wird gesagt?", "HTTP, DNS, SSH", "curl, dig, openssl", "gruen"),
    ("Transport", "An welches Programm?", "TCP, UDP", "ss, netstat, nc, nmap", "gelb"),
    ("Internet", "An welchen Rechner?", "IPv4, IPv6, ICMP", "ip, ping, traceroute", "blau"),
    ("Netzzugang", "An welche Karte?", "Ethernet, WLAN", "ip link, ifconfig", "grau"))):
    y = 50 + i * 78
    b.box(15, y, 160, 62, n, c); b.box(195, y, 240, 62, f, c, 0); b.box(455, y, 170, 62, p, c, 0); b.box(645, y, 200, 62, w, c, 0)
b.text(430, 388, "Fehlersuche von unten nach oben", 16, True, farbe="#9b2c1f")
b.speichern("04-schichten.svg")

b = Bild(900, 400, "Drei Verläufe eines Verbindungsaufbaus", "Links gelingt der Handshake mit SYN, SYN-ACK, ACK. In der Mitte antwortet der Server mit RST. Rechts verwirft eine Firewall die Anfrage.")
for k, (t, u) in enumerate((("Jemand lauscht", "Verbindung steht"), ("Niemand lauscht", "sofort abgelehnt"), ("Firewall verwirft", "Zeit läuft ab"))):
    x = 20 + k * 300
    b.text(x + 130, 28, t, 17, True)
    b.box(x, 48, 90, 40, "Client", "blau"); b.box(x + 170, 48, 90, 40, "Server", "gruen")
    b.linie((x + 45, 88), (x + 45, 340), pfeil=False, breite=1.5); b.linie((x + 215, 88), (x + 215, 340), pfeil=False, breite=1.5)
    if k == 0:
        for y, a, z, l in ((130, 45, 215, "SYN"), (195, 215, 45, "SYN-ACK"), (260, 45, 215, "ACK")):
            b.linie((x + a, y), (x + z, y + 22), farbe="#2f6b3a"); b.text(x + 130, y - 4, l, 15, True)
    if k == 1:
        b.linie((x + 45, 130), (x + 215, 152)); b.text(x + 130, 126, "SYN", 15, True)
        b.linie((x + 215, 195), (x + 45, 217), farbe="#9b2c1f"); b.text(x + 130, 191, "RST", 15, True)
    if k == 2:
        b.b.append(f'<rect x="{x+123}" y="105" width="14" height="225" fill="#f9e1de" stroke="#9b2c1f" stroke-width="2"/>')
        for y in (130, 195, 260):
            b.linie((x + 45, y), (x + 118, y + 10)); b.text(x + 82, y - 8, "SYN", 15, True)
    b.text(x + 130, 375, u, 16, farbe="#334155", kursiv=True)
b.speichern("04-tcp-handshake.svg")

# --- Kapitel 5
b = Bild(820, 400, "Die Vertrauenskette", "Die Wurzelstelle unterschreibt das Zertifikat der Zwischenstelle, diese das Serverzertifikat. Der Browser vertraut der Wurzelstelle, weil sie in seiner Liste steht.")
b.box(40, 20, 330, 85, ["Wurzelstelle", "unterschreibt sich selbst"], "gelb")
b.box(40, 155, 330, 85, ["Zwischenstelle", "beauftragt von der Wurzel"], "blau")
b.box(40, 290, 330, 85, ["Server www.example.org", "Name, Schlüssel, Gültigkeit"], "gruen")
b.linie((130, 105), (130, 151)); b.linie((130, 240), (130, 286))
b.text(145, 134, "unterschreibt", anker="start"); b.text(145, 269, "unterschreibt", anker="start")
b.box(520, 20, 270, 85, ["Liste im Browser", "Stellen, denen er vertraut"], "grau")
b.box(520, 290, 270, 85, ["Browser prüft", "von unten nach oben"], "weiss")
b.linie((516, 62), (374, 62), gestrichelt=True); b.text(445, 50, "enthält", 15)
b.linie((516, 332), (374, 332)); b.linie((440, 332), (440, 197), (374, 197)); b.linie((440, 197), (440, 80), (374, 80))
b.speichern("05-vertrauenskette.svg")

b = Bild(820, 440, "Ablauf einer TLS-Verbindung", "Der Client sendet Client Hello mit dem Namen der Website im Klartext. Nach der Antwort des Servers sind Zertifikat und Daten verschlüsselt.")
b.box(40, 15, 150, 44, "Client", "blau"); b.box(630, 15, 150, 44, "Server", "gruen")
b.b.append('<rect x="20" y="75" width="780" height="135" rx="8" fill="#f9e1de" opacity=".55"/><rect x="20" y="220" width="780" height="205" rx="8" fill="#e3f1e5" opacity=".7"/>')
b.linie((115, 59), (115, 420), pfeil=False, breite=1.5); b.linie((705, 59), (705, 420), pfeil=False, breite=1.5)
b.text(35, 97, "lesbar", 15, True, "start", "#9b2c1f")
def z(y, r, t, g=False):
    a, c = (115, 705) if r else (705, 115)
    b.linie((a, y), (c, y), farbe="#2f6b3a" if g else "#334155"); b.text(410, y - 9, t, 15)
z(135, 1, "Hallo, ich möchte zu www.example.org, mein Schlüsselanteil"); z(192, 0, "Hallo, mein Schlüsselanteil")
b.text(410, 243, "ab hier verschlüsselt", 15, True, farbe="#2f6b3a")
z(285, 0, "Zertifikat und Nachweis des privaten Schlüssels", True); z(340, 1, "Anfrage: Startseite bitte", True); z(395, 0, "Antwort: Inhalt der Seite", True)
b.speichern("05-tls-ablauf.svg")

b = Bild(880, 400, "Gegenseitiges TLS", "Der Server zeigt sein Zertifikat, der Client prüft es. Dann zeigt der Client sein Zertifikat, der Server prüft es gegen die eigene Zertifizierungsstelle. Erst danach erreicht die Anfrage die Anwendung.")
b.box(20, 40, 170, 330, ["Client", "Gerät von Jonas", "", "prüft den", "Namen des Servers"], "blau"); b.box(490, 40, 170, 330, ["Server", "", "fragt: Hat unsere", "eigene Stelle", "unterschrieben?"], "gruen"); b.box(740, 40, 125, 150, ["Anwendung", "erst jetzt", "erreichbar"], "gelb")
b.linie((490, 85), (194, 85)); b.text(342, 74, "1. Zertifikat des Servers", 15)
b.linie((190, 160), (486, 160), farbe="#2f6b3a"); b.text(340, 149, "2. Zertifikat des Clients", 15, True)
b.linie((190, 235), (486, 235), farbe="#2f6b3a"); b.text(340, 224, "3. Anfrage", 15); b.linie((660, 115), (736, 115), farbe="#2f6b3a")
b.linie((190, 325), (310, 325), farbe="#9b2c1f", gestrichelt=True); b.kreuz(330, 325); b.text(340, 300, "ohne Zertifikat: Abbruch", 15, kursiv=True)
b.speichern("05-client-zertifikat.svg")

b = Bild(900, 400, "Warum FIDO2 gegen Phishing hilft", "Links tippt ein Mensch den Einmalcode auf der falschen Seite ein, der Angreifer reicht ihn an die echte Seite weiter. Rechts gibt es für den falschen Namen keinen Eintrag, der Schlüssel unterschreibt nicht.")
for x, t1, k in ((20, "Code vom Telefon", 0), (470, "Sicherheitsschlüssel", 1)):
    b.text(x + 205, 30, t1, 17, True); b.box(x, 50, 150, 80, ["Mensch"], "blau"); b.box(x + 260, 50, 150, 80, ["Falsche Seite", "spaarkasse"], "rot"); b.box(x + 260, 230, 150, 80, ["Echte Seite", "sparkasse"], "gruen")
    if k == 0:
        b.linie((x + 150, 90), (x + 256, 90), farbe="#9b2c1f"); b.text(x + 203, 78, "Code", 15); b.linie((x + 335, 130), (x + 335, 226), farbe="#9b2c1f"); b.text(x + 320, 184, "weitergereicht", 15, anker="end"); b.text(x + 205, 360, "Der Angreifer ist angemeldet", 16, True, farbe="#9b2c1f")
    else:
        b.box(x, 230, 150, 80, ["Schlüssel", "kennt nur sparkasse"], "gelb", gr=13); b.linie((x + 75, 130), (x + 75, 226)); b.linie((x + 150, 90), (x + 190, 90), farbe="#9b2c1f", gestrichelt=True); b.kreuz(x + 210, 90)
        b.linie((x + 150, 270), (x + 256, 270), farbe="#2f6b3a"); b.text(x + 203, 258, "ja", 15); b.text(x + 205, 360, "Für die falsche Seite gibt es nichts", 16, True, farbe="#2f6b3a")
b.speichern("05-fido2.svg")

# --- Kapitel 6
b = Bild(880, 330, "Drei Messpunkte", "Ein Paket geht vom Client zur Firewall und weiter zum Server. Gemessen wird beim Client, an beiden Seiten der Firewall und beim Server.")
b.box(20, 60, 150, 80, ["admin", "Client"], "blau"); b.box(350, 60, 180, 80, ["fw", "Firewall"], "rot"); b.box(710, 60, 150, 80, ["web", "Server"], "gruen")
b.linie((170, 100), (346, 100)); b.linie((530, 100), (706, 100), gestrichelt=True)
b.text(258, 88, "Anfrage", 15); b.text(618, 88, "kommt sie an?", 15); b.text(320, 124, "vio0", 15); b.text(556, 124, "vio2", 15)
for x, n, t in ((95, "A", ["Messpunkt A", "Verlässt die Anfrage", "den Rechner?"]), (440, "B", ["Messpunkt B", "Hinein an vio0,", "hinaus an vio2?"]), (785, "C", ["Messpunkt C", "Kommt sie an?", "Antwortet er?"])):
    w = 175 if n != "B" else 180
    xx = min(max(x - w / 2, 8), 880 - w - 8)
    b.linie((x, 208), (x, 146)); b.box(xx, 210, w, 100, t, "gelb")
b.speichern("06-messpunkte.svg")

# --- Kapitel 7
b = Bild(880, 360, "Portzustände bei nmap", "Tabelle in Bildform: Auf SYN folgt SYN-ACK, nmap meldet open. Auf SYN folgt RST, nmap meldet closed. Auf SYN folgt nichts, nmap meldet filtered.")
for x, t in ((110, "nmap fragt"), (440, "Antwort"), (755, "nmap meldet")): b.text(x, 30, t, 16, True)
for i, (a, z1, c, e, f) in enumerate((("SYN-ACK vom Ziel", "open", "gruen", "Programm lauscht", "#2f6b3a"), ("RST vom Ziel", "closed", "gelb", "kein Programm", "#334155"), ("keine oder Fehlermeldung", "filtered", "rot", "etwas steht davor", "#9b2c1f"))):
    y = 50 + i * 102
    b.box(20, y, 180, 80, "SYN", "blau"); b.box(320, y, 240, 80, a, c, 0, gestrichelt=i == 2); b.box(660, y, 190, 80, [z1, e], c)
    b.linie((200, y + 40), (316, y + 40)); b.linie((560, y + 40), (656, y + 40), farbe=f)
b.speichern("07-portzustaende.svg")

# --- Kapitel 8
b = Bild(880, 390, "Zustandsverfolgung", "Der Client beginnt eine Verbindung, die Regel erlaubt sie und ein Zustand entsteht. Die Antwort passt zum Zustand. Eine fremde Anfrage von außen hat weder Regel noch Zustand und wird gesperrt.")
b.box(20, 40, 150, 320, ["Client", "10.10.10.10"], "blau"); b.box(710, 40, 150, 320, ["Server", "10.10.30.10"], "gruen")
b.box(340, 40, 200, 90, ["Regel", "LAN darf zu Port 3000"], "weiss"); b.box(340, 165, 200, 90, ["Zustandstabelle", "Verbindung gemerkt"], "gelb")
b.linie((170, 85), (336, 85), farbe="#2f6b3a"); b.linie((540, 85), (706, 85), farbe="#2f6b3a"); b.text(253, 72, "1. Anfrage", 15); b.linie((440, 130), (440, 161))
b.linie((706, 210), (544, 210), farbe="#2f6b3a"); b.linie((336, 210), (174, 210), farbe="#2f6b3a"); b.text(623, 197, "2. Antwort", 15)
b.linie((706, 320), (460, 320), farbe="#9b2c1f"); b.kreuz(440, 320); b.text(600, 306, "3. eigene Anfrage", 15); b.text(300, 326, "keine Regel, kein Zustand", 15, kursiv=True)
b.speichern("08-zustandstabelle.svg")

b = Bild(880, 450, "Zonen und erlaubte Richtungen", "Vom LAN gehen erlaubte Pfeile zur Firewall und zur DMZ, vom Gastnetz einer zur DMZ. Von der DMZ geht kein Pfeil ins LAN oder Gastnetz.")
b.box(30, 40, 230, 120, ["LAN", "vertrauenswürdig", "10.10.10.0/24"], "blau"); b.box(30, 290, 230, 120, ["Gastnetz", "nicht vertrauenswürdig", "10.10.20.0/24"], "grau")
b.box(620, 165, 230, 120, ["DMZ", "gilt als gefährdet", "10.10.30.0/24"], "gelb"); b.box(370, 175, 120, 100, ["fw", "Firewall"], "rot")
b.linie((260, 80), (740, 80), (740, 161), farbe="#2f6b3a"); b.text(500, 68, "SSH und Anwendung", 15)
b.linie((260, 370), (740, 370), (740, 289), farbe="#2f6b3a"); b.text(500, 392, "nur Anwendung", 15)
b.linie((260, 130), (430, 130), (430, 171), farbe="#2f6b3a"); b.text(345, 120, "SSH", 15)
b.linie((145, 286), (145, 164), farbe="#9b2c1f", gestrichelt=True); b.kreuz(145, 225); b.linie((616, 225), (560, 225), farbe="#9b2c1f", gestrichelt=True); b.kreuz(535, 225)
b.speichern("08-zonen.svg")

# --- Kapitel 9
b = Bild(900, 420, "Regelauswertung in pf", "Links ohne quick: Alle vier Regeln werden gelesen, die letzte passende entscheidet und lässt durch. Rechts mit quick: Bei der zweiten Regel endet die Suche und das Paket wird gesperrt.")
for x, t in ((225, "ohne quick"), (675, "mit quick")): b.text(x, 28, t, 17, True)
for x, r, e in ((25, (("block all", "passt", "gelb"), ("block from gesperrt", "passt", "gelb"), ("pass to port 22", "passt, letzte", "gruen"), ("pass to port 3000", "passt nicht", "grau")), ("durchgelassen", "gruen")),
                (475, (("block all", "passt", "gelb"), ("block quick from gesperrt", "passt, Ende", "rot"), ("pass to port 22", "nicht gelesen", "grau"), ("pass to port 3000", "nicht gelesen", "grau")), ("gesperrt", "rot"))):
    for i, (n, s, c) in enumerate(r):
        y = 48 + i * 72
        b.box(x, y, 235, 50, n, c, 0, gestrichelt=s == "nicht gelesen"); b.text(x + 250, y + 31, s, 15, anker="start", kursiv=True)
        if i < 3 and not (x == 475 and i >= 1): b.linie((x + 117, y + 50), (x + 117, y + 68))
    b.box(x + 60, 350, 280, 50, "Ergebnis: " + e[0], e[1])
b.speichern("09-regelauswertung.svg")

b = Bild(880, 400, "OpenBSD als Router", "Der Router verbindet das Internet mit LAN und DMZ. Auf ihm laufen pf, dhcpd und unbound.")
b.box(20, 150, 150, 90, ["Internet", "beliebige Absender"], "grau"); b.box(280, 60, 270, 270, ["fw", "pf: Regeln und NAT", "dhcpd: Adressen", "unbound: Namen"], "rot")
b.box(670, 60, 190, 100, ["LAN", "Arbeitsplätze"], "blau"); b.box(670, 230, 190, 100, ["DMZ", "Webserver"], "gelb")
b.linie((170, 195), (276, 195), beide=True); b.linie((550, 110), (666, 110), beide=True); b.linie((550, 280), (666, 280))
b.text(223, 182, "egress", 15); b.text(608, 97, "vio0", 15); b.text(608, 267, "vio2", 15); b.text(440, 372, "Nach außen erscheinen alle unter einer Adresse, hinein geht es nur in die DMZ", 15, kursiv=True)
b.speichern("09-router.svg")

# --- Kapitel 10
b = Bild(900, 500, "Fehlersuche an pf", "Entscheidungsbaum: Kommt das Paket an, sperrt pf es, geht es hinaus, kommt eine Antwort. Jede Abzweigung nennt die Ursache.")
for i, (f, n, u) in enumerate((("Kommt das Paket an der Firewall an?", "nein", ["Vor der Firewall suchen", "Route, Kabel, Zielname"]), ("Steht eine Sperre in pflog?", "ja", ["Genannte Regel prüfen", "Reihenfolge, Tabelle"]),
    ("Geht es an der anderen Seite hinaus?", "nein", ["Sperre ohne log oder", "Weiterleitung aus"]), ("Kommt eine Antwort zurück?", "nein", ["Hinter der Firewall suchen", "Dienst, Rückweg"]))):
    y = 15 + i * 108
    b.box(30, y, 380, 68, f, "blau", 0, 16); b.box(580, y, 290, 68, u, "gelb")
    b.linie((410, y + 34), (576, y + 34)); b.text(493, y + 24, n, 15, True)
    b.linie((220, y + 68), (220, y + 104)); b.text(232, y + 92, "ja" if n == "nein" else "nein", 15, True, "start")
b.box(30, 447, 380, 42, "Netz in Ordnung: Anwendung prüfen", "gruen", 0)
b.speichern("10-fehlersuche.svg")

b = Bild(880, 380, "Zwei Firewalls mit CARP und pfsync", "Das LAN benutzt die gemeinsame Adresse 10.10.10.1. Firewall A ist aktiv, Firewall B steht bereit. Beide gleichen über pfsync die Zustände ab.")
b.box(20, 145, 170, 90, ["LAN", "Gateway 10.10.10.1"], "blau"); b.box(350, 30, 200, 100, ["Firewall A", "aktiv"], "gruen"); b.box(350, 250, 200, 100, ["Firewall B", "in Reserve"], "grau", gestrichelt=True); b.box(700, 145, 160, 90, ["Andere Netze", "DMZ, Internet"], "gelb")
b.linie((190, 175), (270, 175), (270, 80), (346, 80), farbe="#2f6b3a"); b.linie((550, 80), (780, 80), (780, 141), farbe="#2f6b3a")
b.linie((190, 210), (270, 210), (270, 300), (346, 300), gestrichelt=True); b.linie((550, 300), (780, 300), (780, 239), gestrichelt=True)
b.linie((450, 134), (450, 246), beide=True); b.text(465, 186, "pfsync:", 15, True, "start"); b.text(465, 206, "Zustände abgleichen", 15, anker="start")
b.speichern("10-carp.svg")

# --- Kapitel 11
b = Bild(900, 300, "Was der Tunnel schützt", "Laptop und Firewall sind durch einen verschlüsselten Tunnel über das Internet verbunden. Hinter der Firewall läuft der Verkehr im internen Netz weiter und wird von pf geprüft.")
b.box(20, 95, 150, 100, ["Laptop", "10.10.40.2"], "blau"); b.box(490, 95, 150, 100, ["fw", "Tunnelende, pf"], "rot"); b.box(740, 95, 140, 100, ["web", "10.10.30.10"], "gruen")
b.b.append('<rect x="170" y="112" width="320" height="66" fill="#e3f1e5" stroke="#2f6b3a" stroke-width="2"/>')
b.linie((174, 145), (486, 145), farbe="#2f6b3a"); b.text(330, 134, "verschlüsselt durch fremde Netze", 15); b.linie((640, 145), (736, 145)); b.text(688, 132, "Regel 8", 15)
b.text(330, 215, "Lauscher sieht nur UDP an Port 51820", 15, kursiv=True); b.text(688, 225, "hier gelten die", 15, kursiv=True); b.text(688, 245, "normalen Regeln", 15, kursiv=True)
b.speichern("11-tunnel.svg")

b = Bild(900, 360, "Fernzugang und Standortkopplung", "Links verbinden sich zwei einzelne Geräte mit der Firewall des Büros. Rechts verbinden zwei Firewalls ihre Netze dauerhaft.")
b.text(215, 28, "Fernzugang", 17, True); b.text(675, 28, "Standortkopplung", 17, True)
b.box(20, 60, 140, 70, ["Laptop", "unterwegs"], "blau"); b.box(20, 230, 140, 70, ["Telefon", "zu Hause"], "blau"); b.box(290, 60, 130, 240, ["Firewall", "Büro"], "rot")
b.linie((160, 95), (286, 95), farbe="#2f6b3a"); b.linie((160, 265), (286, 265), farbe="#2f6b3a"); b.text(223, 82, "Tunnel", 15); b.text(223, 252, "Tunnel", 15)
b.box(480, 60, 160, 70, ["Netz Büro", "10.10.10.0/24"], "blau"); b.box(480, 230, 160, 70, ["Firewall", "Büro"], "rot"); b.box(720, 60, 160, 70, ["Netz Zweigstelle", "10.20.10.0/24"], "blau"); b.box(720, 230, 160, 70, ["Firewall", "Zweigstelle"], "rot")
b.linie((560, 134), (560, 226), beide=True); b.linie((800, 134), (800, 226), beide=True); b.linie((644, 265), (716, 265), beide=True, farbe="#2f6b3a"); b.text(680, 252, "Tunnel", 15)
b.text(215, 340, "Geräte verbinden sich einzeln", 15, kursiv=True); b.text(680, 340, "Rechner merken nichts davon", 15, kursiv=True)
b.speichern("11-vpn-arten.svg")

# --- Kapitel 12
b = Bild(900, 360, "Zwei Funknetze, zwei Zonen", "Ein Zugangspunkt strahlt Büro-WLAN und Gast-WLAN aus. Über ein Kabel mit zwei VLANs gelangen sie getrennt zur Firewall. Gäste erreichen nur das Internet.")
b.box(20, 50, 150, 80, ["Notebook", "WLAN Büro"], "blau"); b.box(20, 230, 150, 80, ["Besucher", "WLAN Gast"], "grau"); b.box(250, 50, 130, 260, ["Zugangspunkt", "zwei Netze"], "gelb"); b.box(520, 50, 130, 260, ["fw", "pf"], "rot")
b.box(740, 50, 140, 80, ["LAN", "Server, Drucker"], "gruen"); b.box(740, 230, 140, 80, ["Internet"], "grau")
b.linie((170, 90), (246, 90), gestrichelt=True); b.linie((170, 270), (246, 270), gestrichelt=True)
b.linie((380, 90), (516, 90)); b.linie((380, 270), (516, 270)); b.text(448, 78, "VLAN 10", 15); b.text(448, 258, "VLAN 20", 15)
b.linie((650, 90), (736, 90), farbe="#2f6b3a"); b.linie((650, 270), (736, 270), farbe="#2f6b3a"); b.linie((650, 235), (735, 135), farbe="#9b2c1f", gestrichelt=True); b.kreuz(690, 188)
b.speichern("12-wlan-zonen.svg")

# --- Kapitel 13
b = Bild(880, 380, "Netzfirewall und Host-Firewall", "Der befallene Rechner A erreicht Rechner B im selben LAN direkt. Nur die Host-Firewall auf B stoppt ihn. Zur DMZ steht die Netzfirewall dazwischen.")
b.b.append('<rect x="15" y="15" width="450" height="350" rx="10" fill="#eef5fc" stroke="#1d4e89" stroke-width="2"/>'); b.text(240, 42, "LAN, eine Zone", 16, True)
b.box(40, 60, 190, 90, ["Rechner A", "befallen"], "rot"); b.box(250, 255, 190, 90, ["Rechner B", "mit Host-Firewall"], "gruen"); b.box(40, 255, 190, 90, ["Rechner C", "ohne Host-Firewall"], "gelb")
b.linie((95, 150), (95, 251), farbe="#9b2c1f"); b.text(108, 208, "erreicht", 15, anker="start"); b.linie((230, 120), (345, 120), (345, 225), farbe="#9b2c1f"); b.kreuz(345, 238)
b.box(520, 60, 130, 90, ["fw", "Netzfirewall"], "rot"); b.box(720, 60, 140, 90, ["DMZ", "web"], "gelb"); b.linie((230, 85), (516, 85), farbe="#9b2c1f"); b.linie((650, 105), (716, 105), farbe="#9b2c1f", gestrichelt=True); b.kreuz(684, 105)
b.text(670, 210, "Die Netzfirewall sieht den", 15, kursiv=True); b.text(670, 232, "Verkehr im LAN nie", 15, kursiv=True)
b.speichern("13-netz-und-host.svg")

# --- Kapitel 14
b = Bild(900, 440, "Der Angriffsweg der Fallstudie", "Gestohlenes Konto, VPN, Labore, Server des Rechenzentrums, Virtualisierung. Unter jeder Station steht die Maßnahme, die den Weg unterbrochen hätte.")
st = (("1. Konto", "gestohlenes", "Passwort"), ("2. VPN", "ohne zweiten", "Faktor"), ("3. Labore", "schwache", "Admin-Konten"), ("4. Server", "gleiches", "Passwort"), ("5. Virtuali-", "sierung: 252", "Server aus"))
ma = (("Zweiter Faktor", "am VPN"), ("Rolle begrenzt", "die Ziele"), ("Labore einzeln", "trennen"), ("Sprungrechner,", "eigene Zone"))
for i, s in enumerate(st):
    x = 15 + i * 180
    b.box(x, 40, 145, 105, list(s), "rot" if i else "grau")
    if i < 4:
        b.linie((x + 145, 92), (x + 176, 92), farbe="#9b2c1f"); xx = x + 162
        b.linie((xx, 226), (xx, 112), farbe="#2f6b3a"); b.box(xx - 78, 230, 156, 72, list(ma[i]), "gruen", 0)
b.text(450, 345, "Jede grüne Maßnahme unterbricht den Weg an ihrer Stelle", 16, True, farbe="#2f6b3a")
b.box(150, 370, 600, 50, "Überwachung (Kapitel 16) hätte die sechs Tage sichtbar gemacht", "gelb", 0)
b.speichern("14-angriffsweg.svg")

b = Bild(900, 560, "Zonen einer Hochschule", "Links die Nutzernetze, in der Mitte die Firewall und der Webproxy, rechts Datenbanken und Technikverwaltung. Nutzer erreichen nur den Webproxy, dieser die Datenbank. Die Technikverwaltung ist nur über den Sprungrechner erreichbar.")
b.text(120, 28, "Nutzernetze", 16, True)
for i, (n, c) in enumerate((("Verwaltung", "blau"), ("Studierende", "blau"), ("Labor Physik", "gelb"), ("Labor Informatik", "gelb"), ("Fernzugang", "blau"), ("Gäste", "grau"))):
    b.box(20, 45 + i * 80, 200, 58, n, c); 
    if i < 5: b.linie((220, 74 + i * 80), (346, 74 + i * 80), farbe="#2f6b3a")
b.box(350, 45, 110, 378, ["fw", "Zonen", "und Anker"], "rot"); b.linie((220, 474), (405, 474), pfeil=False); b.linie((405, 474), (405, 427))
b.linie((460, 120), (536, 120), farbe="#2f6b3a"); b.text(498, 108, "443", 15)
b.box(540, 75, 150, 90, ["Webproxy", "Zone Server"], "gruen"); b.linie((690, 120), (736, 120), farbe="#2f6b3a"); b.box(740, 75, 145, 90, ["Datenbanken", "nur vom Proxy"], "gruen")
b.box(540, 225, 150, 80, ["Haustechnik", "keine Nutzer"], "grau"); b.linie((460, 265), (505, 265), farbe="#9b2c1f", gestrichelt=True); b.kreuz(520, 265)
b.box(740, 340, 145, 100, ["Technik-", "verwaltung", "Insel"], "rot"); b.box(540, 350, 150, 80, ["Sprungrechner", "zweiter Faktor"], "gelb"); b.linie((460, 390), (536, 390)); b.linie((690, 390), (736, 390))
b.text(640, 505, "Gäste kommen nur ins Internet", 15, kursiv=True)
b.speichern("14-campus-zonen.svg")

b = Bild(880, 430, "Zentrale Grenzen und Anker", "Ein Paket durchläuft zuerst die zentralen Grenzen, dann beim Ausgang den Anker des Zielinstituts. Die zentrale Stelle pflegt Stufe 1, jedes Institut nur seinen eigenen Anker.")
b.box(20, 160, 120, 80, ["Paket", "aus Labor B"], "blau"); b.box(200, 60, 250, 280, ["Stufe 1: Eingang", "Kern gesperrt (quick)", "Nutzer zum Webproxy", "Labor zu Labor möglich", "Studierende: nie"], "rot")
b.box(520, 40, 160, 100, ["Anker Physik", "Stufe 2: Ausgang"], "gelb"); b.box(520, 260, 160, 100, ["Anker Informatik", "Stufe 2: Ausgang"], "gelb"); b.box(740, 40, 125, 100, ["Labor", "Physik"], "gruen"); b.box(740, 260, 125, 100, ["Labor", "Informatik"], "gruen")
b.linie((140, 200), (196, 200)); b.linie((450, 90), (516, 90)); b.linie((450, 310), (516, 310)); b.linie((680, 90), (736, 90), farbe="#2f6b3a"); b.linie((680, 310), (736, 310), farbe="#2f6b3a")
b.text(325, 375, "pflegt: Rechenzentrum", 15, True); b.text(600, 168, "pflegt: Physik", 15, True); b.text(600, 388, "pflegt: Informatik", 15, True)
b.speichern("14-anker.svg")

# --- Kapitel 15
b = Bild(880, 400, "Angriffsfläche vor und nach der Härtung", "Links ein Server mit sechs Zugängen von außen, rechts derselbe Server mit zwei Zugängen. Vier wurden entfernt oder gesperrt.")
b.text(215, 30, "Vorher", 18, True); b.text(660, 30, "Nachher", 18, True)
zug = ("SSH mit Passwort", "Webdienst", "alter Druckdienst", "Datenbank offen", "Konto von früher", "fehlende Updates")
for i, z in enumerate(zug):
    y = 50 + i * 56
    b.box(15, y, 200, 42, z, "rot"); b.linie((215, y + 21), (291, y + 21), farbe="#9b2c1f")
b.box(295, 50, 120, 322, ["Server"], "grau")
nach = (("SSH mit Schlüssel", 1), ("Webdienst", 1), ("Druckdienst entfernt", 0), ("Datenbank nur lokal", 0), ("Konto gesperrt", 0), ("Updates laufen selbst", 0))
for i, (z, an) in enumerate(nach):
    y = 50 + i * 56
    b.box(460, y, 210, 42, z, "gelb" if an else "gruen", bool(an), gestrichelt=not an)
    if an: b.linie((670, y + 21), (741, y + 21))
b.box(745, 50, 120, 322, ["Server"], "grau")
b.speichern("15-angriffsflaeche.svg")

# --- Kapitel 16
b = Bild(900, 330, "Vom Ereignis zum Menschen", "Sechs Glieder: Ereignis, Aufzeichnung, Sammelstelle, Regel, Benachrichtigung, Handlung. Darunter steht, was jeweils schiefgehen kann.")
k = ((["Ereignis", "auf Rechner"], "grau", ["passiert", "ohnehin"]), (["Aufzeich-", "nung"], "blau", ["nicht ein-", "geschaltet"]), (["Sammel-", "stelle"], "rot", ["nur lokal,", "gelöscht"]), (["Regel"], "gelb", ["zu grob oder", "zu fein"]), (["Mensch"], "gruen", ["liest es", "nicht mehr"]), (["Handlung"], "gruen", ["weiß nicht,", "was tun"]))
for i, (t, f, s) in enumerate(k):
    x = 15 + i * 150
    b.box(x, 60, 118, 90, t, f)
    if i < 5: b.linie((x + 118, 105), (x + 146, 105))
    b.box(x, 215, 118, 70, s, "weiss", 0, gestrichelt=True); b.linie((x + 59, 150), (x + 59, 215), pfeil=False, gestrichelt=True)
b.text(450, 35, "So soll es laufen", 16, True); b.text(450, 312, "Daran scheitert es", 16, True)
b.speichern("16-protokollwege.svg")

b = Bild(880, 360, "Wohin mit dem Sensor", "Ein Sensor vor der Firewall sieht jeden Versuch aus dem Internet. Ein Sensor zwischen den internen Zonen sieht nur, was durchkam, und meldet selten.")
b.box(20, 130, 130, 90, ["Internet"], "grau"); b.box(350, 130, 120, 90, ["fw"], "rot"); b.box(700, 130, 160, 90, ["Interne", "Zonen"], "gruen")
b.linie((150, 175), (346, 175), beide=True); b.linie((470, 175), (696, 175), beide=True)
b.box(170, 25, 160, 62, ["Sensor davor"], "gelb"); b.linie((250, 87), (250, 171), gestrichelt=True); b.box(500, 25, 170, 62, ["Sensor dahinter"], "blau"); b.linie((585, 87), (585, 171), gestrichelt=True)
b.text(250, 265, "Tausende Meldungen am Tag", 15, True); b.text(250, 290, "kaum etwas davon ist wichtig", 15)
b.text(620, 265, "Ruhe ist der Normalfall", 15, True); b.text(620, 290, "jede Meldung zählt: hier beginnen", 15)
b.speichern("16-sensorplatz.svg")

# --- Kapitel 17
b = Bild(880, 470, "Entscheidungsweg für Warnmeldungen", "Vier Fragen nacheinander: Haben wir das, trifft es zu, kommt jemand heran, wird es ausgenutzt. Jede Antwort führt zu einer Frist.")
f = ((["1. Haben wir das?"], "nein", ["Fertig"], "gruen"), (["2. Trifft es auf Version", "und Einstellung zu?"], "nein", ["Fertig, kurz notieren"], "gruen"), (["3. Kommen Fremde heran?", "(Internet, Gastnetz)"], "nein", ["Schwerwiegend: 2 Wochen", "sonst reguläres Update"], "blau"), (["4. Wird es schon", "ausgenutzt?"], "nein", ["Schwerwiegend: 3 Tage", "sonst reguläres Update"], "gelb"))
for i, (fr, n, z, c) in enumerate(f):
    y = 20 + i * 92
    b.box(60, y, 290, 62, fr, "grau"); b.linie((350, y + 31), (516, y + 31)); b.text(433, y + 22, n, 15); b.box(520, y, 300, 62, z, c)
    b.linie((205, y + 62), (205, y + 88)); b.text(222, y + 81, "ja", 15, anker="start")
b.box(60, 388, 290, 62, ["Sofort handeln"], "rot"); b.linie((350, 419), (516, 419)); b.box(520, 388, 300, 62, ["Danach prüfen:", "War schon jemand da?"], "rot")
b.speichern("17-entscheidung.svg")

# --- Kapitel 18
b = Bild(900, 430, "Weg einer Webanfrage und die zehn Risiken", "Browser, Webproxy, Anwendung, Datenbank. Unter jeder Station stehen die Risiken, die dort entstehen.")
b.box(15, 50, 140, 90, ["Browser", "nicht vertrauen"], "rot"); b.box(225, 50, 150, 90, ["Webproxy", "TLS endet hier"], "gelb"); b.box(445, 50, 210, 90, ["Anwendung", "prüft und entscheidet"], "blau"); b.box(735, 50, 150, 90, ["Datenbank"], "gruen")
b.linie((155, 95), (221, 95)); b.linie((375, 95), (441, 95)); b.linie((655, 95), (731, 95))
b.box(195, 190, 210, 75, ["A02 Einrichtung", "A04 Verschlüsselung"], "weiss", 0); b.linie((300, 140), (300, 190), pfeil=False, gestrichelt=True)
b.box(435, 190, 230, 145, ["A01 Darf die Person das?", "A07 Ist sie es wirklich?", "A08 Unverändert?", "A10 Was bei Fehlern?"], "weiss", 0); b.linie((550, 140), (550, 190), pfeil=False, gestrichelt=True)
b.box(695, 190, 190, 75, ["A05 Eingabe wird", "zum Befehl"], "weiss", 0); b.linie((790, 140), (790, 190), pfeil=False, gestrichelt=True)
b.box(15, 365, 870, 48, "Betrifft alles: A03 fremde Bestandteile, A06 der Entwurf, A09 Protokolle und Alarme", "grau", 0)
b.speichern("18-anfrageweg.svg")

# --- Kapitel 19
b = Bild(900, 400, "Angriffskette mit Erkennung und Abwehr", "Vier Angriffsschritte nebeneinander: Passwortraten, Schwachstelle ausnutzen, Bewegung zwischen Zonen, Datenabfluss. Darunter steht je eine Erkennung und eine Abwehr.")
b.text(12, 75, "Angriff", 16, True, anker="start"); b.text(12, 200, "Erkennung", 16, True, anker="start"); b.text(12, 330, "Abwehr", 16, True, anker="start")
for i, (a, e, w) in enumerate(((["Passwortraten"], ["Fehlversuche,", "dann ein Erfolg", "Kapitel 16"], ["nur Schlüssel,", "Verbindungsgrenze", "Kapitel 10 und 15"]),
    (["Schwachstelle", "ausnutzen"], ["ungewohntes", "Verhalten des", "Dienstes", "Kapitel 16"], ["Updates, wenige", "Dienste und Rechte", "Kapitel 15 und 17"]),
    (["Bewegung", "zwischen Zonen"], ["laut Matrix", "unmögliche", "Verbindung", "Kapitel 10 und 16"], ["Zonen und", "Host-Firewalls", "Kapitel 8 bis 14"]),
    (["Datenabfluss"], ["Menge, Ziel", "und Uhrzeit", "Kapitel 16"], ["ausgehend nur", "das Nötige", "Kapitel 8 und 9"]))):
    x = 115 + i * 196
    b.box(x, 30, 172, 80, a, "rot", 2); b.box(x, 145, 172, 105, e, "gelb", 0); b.box(x, 280, 172, 95, w, "gruen", 0)
    b.linie((x + 86, 110), (x + 86, 145), pfeil=False, gestrichelt=True); b.linie((x + 86, 250), (x + 86, 280), pfeil=False, gestrichelt=True)
    if i < 3: b.linie((x + 172, 70), (x + 192, 70))
b.speichern("19-angriffskette.svg")

# --- Kapitel 20
b = Bild(900, 400, "Ablauf bei einem Sicherheitsvorfall", "Fünf Schritte: erkennen, eindämmen, Spuren sichern, wiederherstellen, auswerten. Oben die Aufgaben der Technik, unten die der Leitung.")
s = (("1. Erkennen", ["Protokoll", "beginnen,", "bestätigen"], ["erreichbar", "sein, Stufe", "festlegen"]), ("2. Eindämmen", ["trennen,", "nicht", "ausschalten"], ["Abschaltung", "anordnen"]), ("3. Sichern", ["Speicher,", "Protokolle,", "Platten"], ["Meldungen,", "Anzeige,", "Fachleute"]), ("4. Herstellen", ["neu aufbauen,", "Daten zurück"], ["Reihenfolge", "festlegen,", "informieren"]), ("5. Auswerten", ["Ursache und", "Lücken"], ["Geld und", "Termine", "zusagen"]))
b.text(28, 95, "Technik", 16, True, anker="start"); b.text(28, 330, "Leitung", 16, True, anker="start")
for i, (t, o, u) in enumerate(s):
    x = 110 + i * 157
    b.box(x, 40, 138, 95, o, "blau", 0); b.box(x, 175, 138, 60, t, "rot"); b.box(x, 275, 138, 95, u, "gelb", 0)
    b.linie((x + 69, 135), (x + 69, 175), pfeil=False); b.linie((x + 69, 235), (x + 69, 275), pfeil=False)
    if i < 4: b.linie((x + 138, 205), (x + 153, 205))
b.speichern("20-ablauf.svg")
