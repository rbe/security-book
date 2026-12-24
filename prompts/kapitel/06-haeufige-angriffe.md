# Chapter 6: Häufige Angriffe verstehen

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du die häufigsten Angriffe auf Menschen,
  Konten, Netze und Programme erklären, ihre Anzeichen nennen und zu jedem die Maßnahme
  finden, die ihn aufhält.
- **Prerequisites:** Kapitel 1, 4 und 5. Für Teil B der Übung brauchst du die Labormaschinen
  `admin` und `fw` aus Kapitel 2.
- **Length:** about 4,500 words

## Opening scene
A large customer sends a questionnaire: "Are you protected against these attacks?" Eleven
words, a box for yes and one for no. Jonas ticks yes eleven times, because there is a
firewall. The chefin asks what a buffer overflow is. Section 6.8 returns to the form.

## Outline and content
Every attack gets a short text, a figure, *Woran du es merkst* and *Was schützt* with the
number of the chapter that holds the defence. Refer to existing explanations, do not repeat
them.

- 6.1 Elf Kästchen
- 6.2 Fünf Stellen, an denen Angriffe ansetzen
  Human, account, path, program, availability. The DBIR figure on the first way in, with its
  limits.
  - Dieselben Angriffe im OSI-Modell
    A table: layer, attacks, what helps there. Phishing has no layer.
  - Welche Stelle gibt am häufigsten nach?
- 6.3 Angriffe auf Menschen
  - Phishing
    The false page passes the input on at once. A table of variants: spear phishing, smishing,
    vishing, quishing, CEO fraud.
  - Schadsoftware und Erpressung
    Encryption is the last step. ClickFix.
- 6.4 Angriffe auf Konten
  Brute force, password spraying, credential stuffing.
  - Vor der Tür oder zu Hause
    Online and offline guessing, with calculated times for eight characters.
- 6.5 Angriffe auf den Weg
  Man-in-the-middle is known from 5.3. New is how somebody gets into the middle.
  - ARP-Spoofing: die falsche Hausnummer im eigenen Netz
  - DNS-Spoofing: das falsche Telefonbuch
    Three places: router setting, forged answer, account at the registrar. Only in the third
    case does the attacker get a valid certificate.
  - Der falsche Zugangspunkt
    Detection and defence are in 13.4.
- 6.6 Angriffe auf Programme
  - Pufferüberlauf
    One wrong and one right line of C, and the real abort by the stack protector.
  - Eingaben, die zu Befehlen werden
    Injection and XSS in words. The code example is in chapter 21.
  - Zero-Day: die Lücke ohne Korrektur
    A point in time, not a kind of bug. The time after the fix is the larger problem.
  - Der Umweg über den Lieferanten
    The case of `xz`.
- 6.7 Angriffe auf die Erreichbarkeit
  DoS, DDoS, botnet, reflection. Who can help depends on what is overloaded.
- 6.8 Angriffe kommen selten allein
  The case from chapter 15 as a sequence, and a table: measure, works against, chapter.
- 6.9 Übung: Die Liste für dein Netz

## Figures
- `ansatzpunkte.svg`: five places and their attacks.
- `phishing.svg`: message, false page, passing on, misuse.
- `erpressung.svg`: five steps, below each what stops it.
- `passwortangriffe.svg`: three patterns side by side.
- `mitm.svg`: the imagined and the real connection, with and without a checked certificate.
- `arp-spoofing.svg`: right and forged answer.
- `dns-spoofing.svg`: three places, below each the defence.
- `falsches-wlan.svg`: two networks with one name.
- `pufferueberlauf.svg`: memory as a row of boxes, with guard value and return address.
- `einschleusen.svg`: injection and XSS, one mistake and two victims.
- `zero-day.svg`: timeline from the flaw to the installed fix.
- `lieferkette.svg`: a changed component reaches many customers in a genuine update.
- `ddos.svg`: a botnet fills the line in front of the firewall.

The caption says what to conclude from the figure.

## Exercise
- Teil A: Welcher Angriff ist das? (20 Minuten): six short cases with the violated
  Schutzziel. One looks like a zero-day but is not.
- Teil B: Wer ist mein Gateway? (15 Minuten): compare `ip neigh` on `admin` with the console
  of `fw`.
- Teil C: Mehrfach verwendet? (20 Minuten)
- Teil D: Deine Liste (45 Minuten): a table with proof and date. Empty fields go to the list of
  risks from chapter 1.

## Take care
- Explain the principle and stop there: no exploit code, no attack tools, no steps for carrying
  out an attack.
- Say which numbers are assumed or calculated, and which come from a second-hand source.
- Machines, rules and tools of the lab stay as they are.

## New terms
Social Engineering (social engineering), Phishing (phishing), Schadsoftware (malware),
Erpressungssoftware (ransomware), ClickFix (ClickFix), Brute Force (brute force), Password
Spraying (password spraying), Credential Stuffing (credential stuffing), ARP (Address
Resolution Protocol), ARP-Spoofing (ARP spoofing), DNS-Spoofing (DNS spoofing), DNSSEC (DNS
Security Extensions), Pufferüberlauf (buffer overflow), Zero-Day-Lücke (zero-day), Denial of
Service (DoS), DDoS (distributed denial of service), Botnetz (botnet).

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
