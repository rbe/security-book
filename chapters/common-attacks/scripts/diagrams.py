"""Draws the diagrams of this chapter. Run with: make diagrams"""
from svg import Drawing

pic = Drawing(900, 400, "Five points of attack", "From left to right: person, account, path, program, availability. Below each station are the attacks that begin there.")
points = ((["Person", "reads, clicks,", "decides"], ["Phishing", "CEO fraud", "ClickFix", "infected attachment"]),
          (["Account", "name and", "password"], ["Brute force", "Password spraying", "Credential stuffing"]),
          (["Path", "line, radio,", "names"], ["Man-in-the-middle", "ARP spoofing", "DNS spoofing", "fake Wi-Fi"]),
          (["Program", "processes", "input"], ["Buffer overflow", "Injection, XSS", "Zero-day", "Supply chain"]),
          (["Availability", "line and", "capacity"], ["DoS", "DDoS"]))
for i, (station, attacks) in enumerate(points):
    x = 12 + i * 178
    pic.box(x, 50, 160, 95, station, "blue")
    if i < 4: pic.line((x + 160, 97), (x + 176, 97))
    pic.box(x, 200, 160, 130, attacks, "red", 0)
    pic.line((x + 80, 200), (x + 80, 149), color="red")
pic.text(450, 28, "How somebody works with a service", 16, True); pic.text(450, 368, "Where the attacks begin", 16, True, color="red")
pic.save("points-of-attack.svg")

pic = Drawing(900, 400, "A phishing attack", "The attacker sends a message. The victim enters their password on the fake site. That site passes it on to the real one. The attacker is signed in.")
pic.box(30, 40, 190, 85, ["Attacker"], "red"); pic.box(30, 265, 190, 85, ["Mira", "reads her mail"], "blue")
pic.box(390, 265, 190, 85, ["Fake site", "looks genuine"], "red"); pic.box(680, 265, 190, 85, ["Real site", "Mailbox"], "green")
pic.line((125, 125), (125, 261), color="red"); pic.text(140, 188, '1. "Your mailbox is full,', anchor="start"); pic.text(140, 208, 'please sign in here"', anchor="start")
pic.line((220, 307), (386, 307)); pic.text(303, 294, "2. password, code")
pic.line((580, 307), (676, 307), color="red"); pic.text(628, 294, "3. passed"); pic.text(628, 330, "on at once")
pic.line((220, 82), (775, 82), (775, 261), color="red"); pic.text(500, 69, "4. signs in as Mira, reads along, writes to her contacts")
pic.text(450, 385, "A security key interrupts step 2: for the wrong name, it gives nothing away", 15, True, color="green")
pic.save("phishing.svg")

pic = Drawing(900, 360, "A ransomware attack", "Five steps: getting in, spreading, copying data, deleting the backup, encrypting. Below each step is what stops it.")
steps = ((["1. Getting in", "email, account,", "vulnerability"], ["Filters, updates,", "second factor"]), (["2. Spreading", "from computer", "to computer"], ["Zones, separate", "passwords"]),
         (["3. Copying", "data flows", "out"], ["outgoing: only", "what is needed"]), (["4. Backup", "find it and", "delete it"], ["A copy that", "nobody deletes"]), (["5. Encrypting", "and demanding", "money"], ["Restore,", "practiced before"]))
for i, (step, stop) in enumerate(steps):
    x = 12 + i * 178
    pic.box(x, 40, 155, 95, step, "red")
    if i < 4: pic.line((x + 155, 87), (x + 174, 87), color="red")
    pic.box(x, 200, 155, 75, stop, "green", 0); pic.line((x + 77, 200), (x + 77, 139), color="green")
pic.line((12, 312), (700, 312), both=True); pic.text(356, 335, "often days: time to notice"); pic.text(802, 317, "often only hours", 15, True, color="red")
pic.save("ransomware.svg")

pic = Drawing(900, 430, "Three ways to attack passwords", "Brute force: many passwords for one account. Password spraying: one password for many accounts. Credential stuffing: stolen pairs from another service.")
for i, (name, left, right, note, defence) in enumerate((
        ("Brute force", ["123456", "summer26", "password1"], ["jonas"], ["many passwords,", "one account"], ["A brake helps"]),
        ("Password spraying", ["summer26"], ["jonas", "mira", "boss"], ["one password,", "many accounts"], ["A brake does not help"]),
        ("Credential stuffing", ["mira: Rk7…", "ute: w9T…", "jan: hello"], ["mira", "ute", "jan"], ["stolen pairs from", "another service"], ["A brake hardly helps"]))):
    x = 15 + i * 298
    pic.text(x + 137, 30, name, 17, True)
    ys = lambda n: [150] if n == 1 else [80, 150, 220]
    for y, word in zip(ys(len(left)), left): pic.box(x, y - 22, 115, 44, word, "red", 0)
    for y, word in zip(ys(len(right)), right): pic.box(x + 185, y - 22, 90, 44, word, "blue", 0)
    if len(left) == len(right):
        for y in ys(3): pic.line((x + 115, y), (x + 181, y), color="red")
    else:
        for a in ys(len(left)):
            for b in ys(len(right)): pic.line((x + 115, a), (x + 181, b), color="red")
    pic.text(x + 137, 280, note[0]); pic.text(x + 137, 301, note[1])
    pic.box(x + 32, 320, 210, 38, defence, "yellow", 0)
pic.box(15, 375, 870, 42, "A second factor helps against all three", "green")
pic.save("password-attacks.svg")

pic = Drawing(900, 420, "The attacker in the middle", "At the top the connection between laptop and bank as people imagine it. At the bottom it runs through the attacker. Without a check, the attacker reads along, with a checked certificate the connection is broken off.")
pic.box(30, 40, 170, 70, ["Laptop"], "blue"); pic.box(700, 40, 170, 70, ["Bank"], "green"); pic.line((200, 75), (696, 75), both=True, color="green"); pic.text(450, 62, "What it looks like to both sides")
pic.box(30, 190, 170, 80, ["Laptop", '"You are the bank"'], "blue"); pic.box(365, 190, 170, 80, ["Attacker", "reads and changes"], "red"); pic.box(700, 190, 170, 80, ["Bank", '"You are the laptop"'], "green")
pic.line((200, 230), (361, 230), both=True, color="red"); pic.line((535, 230), (696, 230), both=True, color="red"); pic.text(450, 172, "What really happens", 15, True, color="red")
pic.box(30, 320, 405, 75, ["Certificate not checked or clicked away", "The attacker reads everything"], "red"); pic.box(465, 320, 405, 75, ["Certificate checked", "Warning, no connection is made"], "green")
pic.save("mitm.svg")

pic = Drawing(900, 430, "ARP spoofing", "On the left, the computer asks for the hardware address of the gateway and gets the right one. On the right, the attacker answers with their own, and the traffic takes the detour through them.")
for x, title in ((20, "Normal"), (470, "With a forged answer")): pic.text(x + 205, 28, title, 17, True)
for x in (20, 470):
    pic.box(x, 50, 410, 48, '"Who has 192.168.10.1?"', "gray", 0)
    pic.box(x, 200, 130, 90, ["Computer", "192.168.10.20"], "blue"); pic.box(x + 280, 200, 130, 90, ["Router", "card …0e:91"], "green")
pic.line((300, 150), (85, 150), (85, 196), color="green"); pic.text(312, 155, '"I do, …0e:91"', anchor="start"); pic.line((150, 245), (296, 245), color="green"); pic.text(223, 232, "traffic")
pic.box(610, 330, 130, 80, ["Attacker", "card …66:0a"], "red")
pic.line((750, 150), (535, 150), (535, 196), color="red"); pic.text(762, 155, '"I do, …66:0a"', anchor="start", color="red")
pic.line((535, 290), (535, 370), (606, 370), color="red"); pic.line((740, 370), (815, 370), (815, 294), color="red")
pic.line((600, 245), (655, 245), color="dark", dashed=True, arrow=False); pic.cross(675, 245); pic.line((695, 245), (746, 245), color="dark", dashed=True, arrow=False)
pic.text(225, 370, "The answer carries no signature.", italic=True); pic.text(225, 392, "The computer remembers it all the same.", italic=True)
pic.save("arp-spoofing.svg")

pic = Drawing(900, 400, "Three places for false DNS answers", "The laptop asks the router, the router asks the name server, and that asks the entry of the domain. At each place, the answer can be falsified.")
pic.text(450, 28, '"What is the address of bank.example?"', 16, True)
for x, box, color in ((15, ["Laptop"], "blue"), (245, ["Router", "names the", "name server"], "gray"), (480, ["Name server", "searches and", "remembers"], "gray"), (735, ["Entry", "at the domain's", "registrar"], "gray")):
    pic.box(x, 55, 150, 95, box, color)
for a, b in ((165, 241), (395, 476), (630, 731)): pic.line((a, 102), (b, 102), both=True)
for x, aim, lines in ((210, 320, ["1. Setting", "points to a strange", "name server"]), (485, 680, ["2. Forged", "answer is faster", "than the real one"]), (705, 810, ["3. Account at", "the registrar", "taken over"])):
    pic.box(x, 200, 175, 95, lines, "red"); pic.line((min(x + 160, aim), 200), (aim, 154 if aim != 680 else 112), color="red")
for x, text in ((210, ["Router: its own", "password, updates"]), (485, ["DNSSEC, random", "port"]), (705, ["second factor for", "the domain account"])): pic.box(x, 320, 175, 60, text, "green", 0)
pic.text(15, 252, "Forgery", 16, True, "start", "red"); pic.text(15, 355, "Defense", 16, True, "start", "green")
pic.save("dns-spoofing.svg")

pic = Drawing(900, 330, "The fake access point", "Two access points broadcast the same name. The laptop connects to the stronger signal, which comes from the attacker.")
pic.box(370, 125, 160, 80, ["Laptop", 'looks for "Office"'], "blue"); pic.box(30, 40, 190, 80, ["Real Wi-Fi", 'Name: "Office"'], "green"); pic.box(655, 40, 235, 80, ["Fake Wi-Fi (evil twin)", 'Name: "Office"'], "red")
pic.line((366, 150), (224, 90), dashed=True, arrow=False); pic.text(290, 98, "weak", anchor="start")
pic.line((534, 150), (651, 90), color="red", width=5); pic.text(596, 98, "strong", anchor="end", color="red")
pic.box(680, 215, 190, 80, ["Attacker", "sits in the middle"], "red"); pic.line((775, 120), (775, 211), color="red")
pic.box(30, 225, 500, 60, ["Defense: check the certificate, WPA3, HTTPS, VPN"], "green", 0)
pic.save("evil-twin.svg")

pic = Drawing(900, 440, "Buffer overflow", "At the top, the name Jonas fits into eight fields. At the bottom, the input is too long and overwrites the guard value and the return address behind it.")
def memory(y, letters, guard, target, bad):
    for i in range(8):
        pic.box(40 + i * 52, y, 48, 56, letters[i] if i < len(letters) else "", "blue", 0, 17)
    pic.box(466, y, 170, 56, guard, "red" if bad else "yellow", 0); pic.box(646, y, 220, 56, target, "red" if bad else "green", 0)
pic.text(246, 75, "Buffer: space for 8 characters", 15, True); pic.text(551, 57, "Guard value", 15, True); pic.text(551, 77, "(stack canary)"); pic.text(756, 57, "Return address", 15, True); pic.text(756, 77, "(back to the caller)")
pic.text(40, 35, 'Input "Jonas" fits', 17, True, "start", "green"); memory(90, "Jonas", "unchanged", "back into the program", False)
pic.text(40, 205, 'Input "Jonas-from-the-planning-office" overflows', 17, True, "start", "red"); memory(225, "Jonas-fr", "om-the-p", "lanning-office", True)
pic.line((246, 300), (860, 300), color="red"); pic.text(553, 323, "simply keeps writing", color="red")
pic.box(40, 350, 400, 68, ["Without protection", "The program jumps where the input points"], "red"); pic.box(466, 350, 400, 68, ["With a checked guard value", "The program stops before the jump"], "green")
pic.save("buffer-overflow.svg")

pic = Drawing(900, 400, "Input that turns into commands", "On the left injection: the input becomes part of the database command. On the right cross-site scripting: a comment is run as a program in the browser of other visitors.")
for x, title, first, second, third, victim in ((20, "Injection", ["Search field", "input with part", "of a command"], ["Application", "puts it into", "the command"], ["Database", "runs it"], "the data in the system"),
        (470, "Cross-site scripting", ["Comment field", "text with", "program code"], ["Application", "shows it", "as it is"], ["Browser", "runs it"], "other visitors")):
    pic.text(x + 205, 30, title, 17, True)
    pic.box(x, 50, 175, 95, first, "red"); pic.box(x + 235, 50, 175, 95, second, "yellow"); pic.box(x + 235, 200, 175, 80, third, "red")
    pic.line((x + 175, 97), (x + 231, 97), color="red"); pic.line((x + 322, 145), (x + 322, 196), color="red")
    pic.text(x + 105, 235, "Victim:", 15, True); pic.text(x + 105, 256, victim)
pic.box(20, 320, 410, 55, "Defense: pass command and data separately", "green", 0); pic.box(470, 320, 410, 55, "Defense: turn it into text on output", "green", 0)
pic.save("injection.svg")

pic = Drawing(900, 330, "The life of a vulnerability", "Timeline with four events: a vulnerability comes into being, attackers exploit it, a fix appears, you install it. Between the exploit and the fix is the zero-day, after it the time until the update.")
for x, width, text, color in ((60, 200, ["unknown"], "gray"), (264, 230, ["Zero-day", "no fix"], "yellow"), (498, 230, ["known and open", "update missing"], "red"), (732, 130, ["closed"], "green")):
    pic.box(x, 110, width, 70, text, color)
for x, lines in ((60, ["Vulnerability", "appears"]), (262, ["Attacker", "exploits it"]), (496, ["A fix (patch)", "is published"]), (730, ["You install", "the fix"])):
    pic.text(x, 45, lines[0], 15, True); pic.text(x, 65, lines[1], 15, True); pic.line((x, 74), (x, 106))
pic.text(379, 215, "What helps here: zones,"); pic.text(379, 236, "few services, alarms"); pic.text(613, 215, "What helps here: the update"); pic.text(613, 236, "You decide how long it is", 15, True, color="red")
pic.line((60, 275), (862, 275)); pic.text(460, 302, "Time")
pic.save("zero-day.svg")

pic = Drawing(900, 370, "Attack through the supply chain", "The attacker changes a component. The maker builds it in and distributes a genuine update to three customers.")
pic.box(20, 40, 160, 75, ["Attacker"], "red"); pic.box(20, 200, 160, 85, ["Component", "changed"], "red"); pic.line((100, 115), (100, 196), color="red")
pic.box(270, 200, 170, 85, ["Maker", "builds it in"], "yellow"); pic.line((180, 242), (266, 242), color="red")
pic.box(520, 200, 130, 85, ["Update", "genuinely signed"], "yellow"); pic.line((440, 242), (516, 242), color="red")
for i, name in enumerate(("Planning office", "University", "City utility")):
    y = 60 + i * 110
    pic.box(740, y, 145, 70, name, "blue"); pic.line((650, 242), (695, 242), (695, y + 35), (736, y + 35), color="red")
pic.box(270, 40, 380, 75, ["Defense at the customer", "know what is running; install little; zones"], "green")
pic.save("supply-chain.svg")

pic = Drawing(900, 420, "DDoS attack", "The attacker controls a botnet. Its traffic fills the line to the firewall. The customer's request does not get through. Only the provider in front of the line can filter.")
pic.box(15, 130, 120, 70, ["Attacker"], "red")
for i, name in enumerate(("Camera", "Router", "PC", "Television")):
    y = 30 + i * 72
    pic.box(200, y, 120, 50, name, "yellow", 0); pic.line((135, 165), (196, y + 25), color="red", width=1.5, dashed=True); pic.line((320, y + 25), (401, 140 + i * 16), color="red", width=4)
pic.text(260, 330, "Botnet", 15, True)
pic.box(405, 105, 120, 120, ["Provider", "can filter"], "green")
pic.box(525, 130, 140, 70, [], "red", rx=0); pic.text(595, 161, "Line", 15, True); pic.text(595, 181, "full", 15, True, color="red")
pic.box(665, 120, 90, 90, ["Firewall"], "blue"); pic.box(800, 120, 90, 90, ["Server"], "blue"); pic.line((755, 165), (796, 165))
pic.box(200, 350, 120, 50, "Customer", "white", 0); pic.line((320, 375), (465, 375), (465, 262), dashed=True); pic.cross(465, 246)
pic.text(490, 380, "no longer gets through", anchor="start", italic=True); pic.text(710, 240, "blocks too late", italic=True)
pic.save("ddos.svg")

pic = Drawing(900, 330, "Use after free", "Three states of the same place in memory. First the role guest lies there. Then the place is given back. Then the text of a stranger lies there, and the old address still leads to it.")
for x, title, content, color, note, link in (
        (20, "1. Moved in", ['"guest"'], "blue", "the role of the user", "dark"),
        (320, "2. Moved out", ["free"], "gray", "the memory is given back", "dark"),
        (620, "3. Somebody else moves in", ['"admin"'], "red", "the text of a stranger", "red")):
    pic.text(x + 130, 30, title, 17, True)
    pic.box(x + 30, 60, 200, 45, ["old address (the key)"], "yellow", 0)
    pic.line((x + 130, 105), (x + 130, 156), color=link)
    pic.box(x + 30, 160, 200, 70, content, color, 0, 18, dashed=color == "gray"); pic.text(x + 130, 255, note)
for x in (255, 555): pic.line((x, 195), (x + 90, 195))
pic.text(450, 305, "The program looks at the old address and reads: admin", 16, True, color="red")
pic.save("use-after-free.svg")

pic = Drawing(900, 420, "Faster than the check", "Two clicks run side by side in time. Both ask whether the voucher is unused and get a yes. Only then does each redeem it. Below, checking and redeeming is one step, and the second click comes too late.")
def click(y, name, steps):
    pic.box(20, y, 110, 46, name, "blue", 0)
    for x, width, words, color in steps: pic.box(x, y, width, 46, words, color, 0)
pic.text(20, 30, "Two steps: a gap between them", 17, True, "start", "red")
click(50, "1st click", ((160, 200, "unused? yes", "yellow"), (470, 200, "redeem", "red")))
click(110, "2nd click", ((240, 200, "unused? yes", "yellow"), (550, 200, "redeem", "red")))
pic.text(885, 110, "redeemed twice", 15, True, "end", "red")
pic.text(20, 215, "One step: nobody gets in between", 17, True, "start", "green")
click(235, "1st click", ((160, 300, "redeem, if unused: yes", "green"),))
click(295, "2nd click", ((470, 300, "redeem, if unused: no", "gray"),))
pic.text(885, 268, "redeemed once", 15, True, "end", "green")
pic.line((160, 375), (870, 375)); pic.text(515, 402, "Time")
pic.save("race.svg")
