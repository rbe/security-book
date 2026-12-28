# Häufige Angriffe verstehen

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du die häufigsten Angriffe auf Menschen, Konten,
  Netze und Programme erklären, ihre Anzeichen nennen und zu jedem die Maßnahme finden, die ihn
  aufhält.
- **Prerequisites:** Kapitel @risiken, @netzwerk-und-kommandozeile und @kryptografie. Für die
  Übung genügen dein eigener Rechner und dein eigener Router.

## Opening scene
A large customer sends a questionnaire: "Are you protected against these attacks?" Eleven
words, a box for yes and one for no. Jonas ticks yes eleven times, because there is a
firewall. The chefin asks what a buffer overflow is. Section @angriffe-kommen-selten-allein returns to the form.

## Outline and content
Every attack gets a short text, a figure, *Woran du es merkst* and *Was schützt* with the
number of the chapter that holds the defence. Refer to existing explanations, do not repeat
them.

- Elf Kästchen
- Fünf Stellen, an denen Angriffe ansetzen
  Human, account, path, program, availability. The DBIR figure on the first way in, with its
  limits.
  - Dieselben Angriffe im OSI-Modell
    A table: layer, attacks, what helps there. The layers have the names of section
    @wie-rechner-miteinander-sprechen. Phishing has no layer.
  - Welche Stelle gibt am häufigsten nach?
- Angriffe auf Menschen
  - Phishing
    The false page passes the input on at once. A table of variants: spear phishing, smishing,
    vishing, quishing, CEO fraud.
  - Schadsoftware und Erpressung
    Encryption is the last step. ClickFix.
- Angriffe auf Konten
  Brute force, password spraying, credential stuffing.
  - Vor der Tür oder zu Hause
    Online and offline guessing, with calculated times for eight characters.
- Angriffe auf den Weg
  Man-in-the-middle is known from chapter @kryptografie. New is how somebody gets into the middle.
  - ARP-Spoofing: die falsche Hausnummer im eigenen Netz
  - DNS-Spoofing: das falsche Telefonbuch
    Three places: router setting, forged answer, account at the registrar. Only in the third
    case does the attacker get a valid certificate.
  - Der falsche Zugangspunkt
    Detection and defence are in section @angriffe-verstehen-erkennen-abwehren.
- Angriffe auf Programme
  - Pufferüberlauf
    One wrong and one right line of C, and the real abort by the stack protector.
  - Eingaben, die zu Befehlen werden
    Injection and XSS in words, CSRF and SSRF in one sentence each. The examples are in chapters
    @owasp and @fremde-eingaben.
  - Zero-Day: die Lücke ohne Korrektur
    A point in time, not a kind of bug. The time after the fix is the larger problem.
  - Der Umweg über den Lieferanten
    The case of `xz`.
- Angriffe auf die Erreichbarkeit
  DoS, DDoS, botnet, reflection. Who can help depends on what is overloaded.
- Angriffe kommen selten allein
  The case from chapter @hochschulnetz as a sequence, and a table: measure, works against,
  chapter.
- Übung: Die Liste für dein Netz

## Figures
- `ansatzpunkte.svg`: Fünf Ansatzpunkte zwischen Mensch und Server: Mensch, Konto, Weg, Programm
  und Erreichbarkeit, darunter die passenden Angriffe. Caption: „Ein Mensch meldet sich an, die
  Daten reisen durchs Netz, ein Programm verarbeitet sie. An jeder Station setzt eine andere
  Gruppe von Angriffen an.“
- `phishing.svg`: Ablauf eines Phishing-Angriffs in vier Schritten von der Nachricht bis zum
  Missbrauch des Kontos. Caption: „Die falsche Seite reicht die Eingaben sofort an die echte
  weiter. Das Opfer landet oft wirklich in seinem Postfach und bemerkt nichts.“
- `erpressung.svg`: Fünf Schritte eines Erpressungsangriffs: Einstieg, Ausbreitung, Kopieren,
  Sicherung löschen, Verschlüsseln. Caption: „Die Verschlüsselung ist der letzte Schritt. Vorher
  liegen oft Tage, in denen sich der Angriff bemerken und stoppen lässt.“
- `passwortangriffe.svg`: Drei Muster nebeneinander: viele Passwörter für ein Konto, ein
  Passwort für viele Konten, gestohlene Paare auf einer anderen Website. Caption: „Dieselbe
  Anmeldeseite, drei Muster. Eine Sperre nach zehn Fehlversuchen stoppt nur das linke.“
- `mitm.svg`: Oben die gedachte direkte Verbindung, unten der Umweg über den Angreifer, dazu das
  Ergebnis mit und ohne geprüftes Zertifikat. Caption: „Der Angreifer braucht zwei Dinge: einen
  Platz in der Mitte und ein Opfer, das die Gegenseite nicht prüft.“
- `arp-spoofing.svg`: Links die richtige Zuordnung zur Firewall, rechts die gefälschte Antwort,
  die den Verkehr zum Angreifer lenkt. Caption: „Eine einzige falsche Zuordnung genügt, und der
  gesamte Verkehr ins Internet nimmt den Umweg.“
- `dns-spoofing.svg`: Drei Stellen, an denen die Antwort auf eine DNS-Frage verfälscht werden
  kann: Einstellung im Router, Antwort unterwegs, Eintrag beim Anbieter der Domain. Caption:
  „Die Frage ist harmlos, die Antwort kann an drei Stellen verfälscht werden.“
- `falsches-wlan.svg`: Zwei WLANs mit demselben Namen, der Laptop wählt das stärkere Signal des
  Angreifers. Caption: „Ein Netzname ist kein Ausweis. Das Gerät sieht zweimal denselben Namen
  und nimmt das stärkere Signal.“
- `pufferueberlauf.svg`: Speicher als Reihe von Kästchen: oben passt der Name, unten läuft er
  über und überschreibt Schutzwert und Rücksprungadresse. Caption: „Wie ein Formular mit acht
  Kästchen, bei dem jemand einfach auf dem Nachbarfeld weiterschreibt. Dort steht, wo das
  Programm weitermachen soll.“
- `einschleusen.svg`: Links trifft eine Eingabe als Befehl auf die Datenbank, rechts trifft ein
  Kommentar als Programmcode auf die Browser anderer Besucher. Caption: „Derselbe Fehler, zwei
  Opfer. Links gehorcht die Datenbank des Betreibers, rechts der Browser eines Besuchers.“
- `zero-day.svg`: Zeitachse: Lücke entsteht, wird ausgenutzt, Korrektur erscheint, Korrektur
  wird eingespielt. Vor der Korrektur Zero-Day, danach hausgemachte Lücke. Caption: „Den gelben
  Abschnitt bestimmt der Hersteller, den roten du.“
- `lieferkette.svg`: Ein veränderter Baustein gelangt über den Hersteller und das normale Update
  zu vielen Kunden. Caption: „Das Update ist echt, der Absender stimmt, die Signatur auch.
  Verändert wurde das Programm davor.“
- `ddos.svg`: Ein Angreifer steuert ein Botnetz, dessen Anfragen die Leitung füllen, sodass die
  Kundin den Server nicht mehr erreicht. Caption: „Der Engpass ist die Leitung. Was die Firewall
  dahinter verwirft, hat den Platz schon verbraucht.“

## Exercise
Part A has six short cases with the violated Schutzziel; one looks like a zero-day but is not.
Part B compares the remembered hardware address of the reader's own router with its label. Part
D is a table with proof and date; empty fields go to the list of risks from chapter @risiken.

- Teil A: Welcher Angriff ist das? (20 Minuten)
- Teil B: Wer ist mein Gateway? (15 Minuten)
- Teil C: Mehrfach verwendet? (20 Minuten)
- Teil D: Deine Liste (45 Minuten)

## Take care
- Explain the principle and stop there: no exploit code, no attack tools, no steps for carrying
  out an attack.
- Say which numbers are assumed or calculated, and which come from a second-hand source.
- Machines, rules and tools of the lab stay as they are.
- The outputs in sections @angriffe-auf-den-weg and @angriffe-auf-programme come from own runs
  under Linux.

## Tests
- `debian.sh`: the output for the neighbour table and for the program with the too small buffer, and
  that the corrected line does not fail. Not covered: everything else. The chapter explains attacks,
  this test does not carry any out.

## New terms
Zero-Day-Lücke (zero-day), Social Engineering (social engineering), Schadsoftware (malware),
Erpressungssoftware (ransomware), ClickFix, Brute Force (brute force), Password Spraying
(password spraying), Credential Stuffing (credential stuffing), ARP (Address Resolution
Protocol), ARP-Spoofing (ARP spoofing, ARP cache poisoning), DNS-Spoofing (DNS spoofing), DNSSEC
(DNS Security Extensions), Pufferüberlauf (buffer overflow), Denial of Service (denial of
service, DoS), DDoS (distributed denial of service), Botnetz (botnet).

## Sources
- Verizon: Vulnerability exploitation top breach entry point, 2026 industry-wide DBIR finds, <https://www.verizon.com/about/news/breach-industry-wide-dbir-finds>
- BSI: Social Engineering, abgerufen am 24. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Cyber-Sicherheitslage/Methoden-der-Cyber-Kriminalitaet/Social-Engineering/social-engineering_node.html>
- Zahlen des Verizon DBIR 2026 zu Erpressungssoftware und Updates nach: Help Net Security, 20. Mai 2026, <https://helpnetsecurity.com/2026/05/20/verizon-2026-dbir-findings>
- Microsoft: Think before you Click(Fix), Analyzing the ClickFix social engineering technique, 21. August 2025, <https://www.microsoft.com/en-us/security/blog/2025/08/21/think-before-you-clickfix-analyzing-the-clickfix-social-engineering-technique/>
- OWASP: Credential Stuffing Prevention Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Credential_Stuffing_Prevention_Cheat_Sheet.html>
- MITRE ATT&CK: T1557.002 ARP Cache Poisoning, <https://attack.mitre.org/techniques/T1557/002>
- IETF: RFC 5452, Measures for Making DNS More Resilient against Forged Answers, Januar 2009, <https://datatracker.ietf.org/doc/html/rfc5452>
- MITRE: 2025 CWE Top 25 Most Dangerous Software Weaknesses, <https://cwe.mitre.org/top25/archive/2025/2025_top25_list.html>
- OpenBSD: Innovations, <https://www.openbsd.org/innovations.html>
- Debian Security Tracker: CVE-2024-3094, <https://security-tracker.debian.org/tracker/CVE-2024-3094>
- Landesamt für Sicherheit in der Informationstechnik (Bayern): Leitfaden zur Abwehr von Distributed Denial of Service (DDoS) - Angriffen, Version 1.0, 18. August 2023, <https://lsi.bayern.de/mam/aktuelles/ddos-prevention-leitfaden_v1_0.pdf>. Eine Übersicht des BSI steht unter <https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Informationen-und-Empfehlungen/Empfehlungen-nach-Gefaehrdungen/DDoS/ddos_node.html>
