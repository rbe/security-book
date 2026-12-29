# Understanding Common Attacks

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can explain the most common attacks on people,
  accounts, networks and programs, name their signs, and find the measure that stops each of them.
- **Prerequisites:** Chapters @risks, @network-and-command-line and @cryptography. Your own
  computer and your own router are enough for the exercise.

## Opening scene
A large customer sends a questionnaire: "Are you protected against these attacks?" Eleven
words, a box for yes and one for no. Jonas ticks yes eleven times, because there is a
firewall. The boss asks what a buffer overflow is. Section @attacks-rarely-come-alone returns to the form.

## Outline and content
Every attack gets a short text, a figure, *How you notice it* and *What protects you* with the
number of the chapter that holds the defense. Refer to existing explanations, do not repeat
them.

- Eleven boxes
- Five places where attacks begin
  Human, account, path, program, availability. The DBIR figure on the first way in, with its
  limits.
  - The same attacks in the OSI model
    A table: layer, attacks, what helps there. The layers have the names of section
    @how-computers-talk-to-each-other. Phishing has no layer.
  - Which place gives way most often?
- Attacks on people
  - Phishing
    The false page passes the input on at once. A table of variants: spear phishing, smishing,
    vishing, quishing, CEO fraud.
  - Malware and extortion
    Encryption is the last step. ClickFix.
- Attacks on accounts
  Brute force, password spraying, credential stuffing.
  - At the door or at home
    Online and offline guessing, with calculated times for eight characters.
- Attacks on the path
  Man-in-the-middle is known from chapter @cryptography. New is how somebody gets into the middle.
  - ARP spoofing: the wrong house number in your own network
  - DNS spoofing: the wrong phone book
    Three places: router setting, forged answer, account at the registrar. Only in the third
    case does the attacker get a valid certificate.
  - The fake access point
    Detection and defense are in section @attacks-understand-notice-prevent.
- Attacks on programs
  - Buffer overflow
    One wrong and one right line of C, and the real abort by the stack protector.
  - Use after free
    A hotel key after checkout. A few lines of C print the role `admin`. Rank and exploited
    vulnerabilities from the lists of MITRE.
  - Input that turns into commands
    Injection and XSS in words, CSRF and SSRF in one sentence each. The examples are in chapters
    @owasp and @untrusted-input.
  - Faster than the check
    Race condition and TOCTOU, one table with the shop, the script and the container.
  - Zero-day: the vulnerability without a fix
    A point in time, not a kind of bug. The time after the fix is the larger problem.
  - The detour through the supplier
    The case of `xz`.
- Attacks on availability
  DoS, DDoS, botnet, reflection. Who can help depends on what is overloaded.
- Attacks rarely come alone
  The case from chapter @university-network as a sequence, and a table: measure, works against,
  chapter.
- Exercise: The list for your network

## Figures
- `points-of-attack.svg`: Five points of attack between a person and a server: person, account,
  path, program and availability, with the matching attacks below Caption: "A person signs in, the
  data travels through the network, a program processes it. At every station, a different group of
  attacks begins."
- `phishing.svg`: A phishing attack in four steps, from the message to the misuse of the account
  Caption: "The fake site passes the input on to the real one at once. The victim often really
  ends up in their mailbox and notices nothing."
- `ransomware.svg`: Five steps of a ransomware attack: getting in, spreading, copying, deleting
  the backup, encrypting Caption: "The encryption is the last step. Before it there are often days
  in which the attack can be noticed and stopped."
- `password-attacks.svg`: Three patterns side by side: many passwords for one account, one
  password for many accounts, stolen pairs on another website Caption: "The same sign-in page,
  three patterns. A lockout after ten failed attempts stops only the one on the left."
- `mitm.svg`: At the top the direct connection people imagine, at the bottom the detour through
  the attacker, with the result with and without a checked certificate Caption: "The attacker
  needs two things: a place in the middle and a victim who does not check the other side."
- `arp-spoofing.svg`: On the left the correct assignment to the router, on the right the forged
  answer that directs the traffic to the attacker Caption: "A single wrong assignment is enough,
  and all traffic to the internet takes the detour."
- `dns-spoofing.svg`: Three places where the answer to a DNS question can be falsified: the
  setting in the router, the answer on its way, the entry at the registrar of the domain Caption:
  "The question is harmless, the answer can be falsified in three places."
- `evil-twin.svg`: Two Wi-Fi networks with the same name, the laptop chooses the attacker's
  stronger signal Caption: "A network name is not an ID card. The device sees the same name twice
  and takes the stronger signal."
- `buffer-overflow.svg`: Memory as a row of boxes: at the top the name fits, at the bottom it
  overflows and overwrites the guard value and the return address Caption: "Like a form with eight
  boxes, where somebody simply writes on into the next field. That field says where the program is
  to continue."
- `use-after-free.svg`: Three states of one place in memory: the role guest moves in, the place is
  given back, the text of a stranger moves in, and the old address still leads there Caption: "The
  address stays the same, the guest changes. The program believes it is reading the role, and it reads
  what somebody else has put there."
- `injection.svg`: On the left, input arrives at the database as a command, on the right, a
  comment arrives as program code in the browsers of other visitors Caption: "The same mistake,
  two victims. On the left the operator's database obeys, on the right a visitor's browser."
- `race.svg`: Two clicks on the same voucher: both ask before either of them has redeemed it, both
  get a yes, and the voucher is used twice Caption: "Every single step is correct. The mistake is in
  the gap between asking and redeeming."
- `zero-day.svg`: Timeline: a vulnerability comes into being, is exploited, a fix appears, the fix
  is installed. Before the fix it is a zero-day, after it a homemade gap Caption: "The maker
  decides how long the yellow part is, you decide how long the red one is."
- `supply-chain.svg`: A changed component reaches many customers through the maker and the normal
  update Caption: "The update is genuine, the sender is right, and so is the signature. What was
  changed is the program before that."
- `ddos.svg`: An attacker controls a botnet whose requests fill the line, so that the customer can
  no longer reach the server Caption: "The bottleneck is the line. What the firewall behind it
  discards has already used up the space."

## Exercise
Part A has seven short cases with the violated security objective; one looks like a zero-day but is not.
Part B compares the remembered hardware address of the reader's own router with its label. Part
D is a table with proof and date; empty fields go to the list of risks from chapter @risks.

- Part A: Which attack is this? (20 minutes)
- Part B: Who is my gateway? (15 minutes)
- Part C: Used more than once? (20 minutes)
- Part D: Your list (45 minutes)

## Take care
- Explain the principle and stop there: no exploit code, no attack tools, no steps for carrying
  out an attack.
- Say which numbers are assumed or calculated, and which come from a second-hand source.
- Machines, rules and tools of the lab stay as they are.
- The outputs in sections @attacks-on-the-path and @attacks-on-programs come from own runs
  under Linux.
- One link to the chapter `memory` of *Art of Coding*, at use after free (rules in `../book.md`).
- Use after free: the C program is so small that it shows the mistake and nothing that can be used.

## Tests
- `debian.sh`: the output for the neighbor table and for the program with the too small buffer, and
  that the corrected line does not fail. The program that reads memory it has given back. Not covered: everything else. The chapter explains attacks,
  this test does not carry any out.

## New terms
social engineering, malware, ransomware, ClickFix, brute force, password spraying, credential
stuffing, ARP, ARP spoofing, DNS spoofing, DNSSEC, buffer overflow, use after free, race condition, zero-day, denial of service,
DDoS, botnet.

## Sources
- Verizon: Vulnerability exploitation top breach entry point, 2026 industry-wide DBIR finds, <https://www.verizon.com/about/news/breach-industry-wide-dbir-finds>
- BSI: Social Engineering (in German), retrieved on December 24, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Cyber-Sicherheitslage/Methoden-der-Cyber-Kriminalitaet/Social-Engineering/social-engineering_node.html>
- Figures from the Verizon DBIR 2026 on ransomware and updates according to: Help Net Security, May 20, 2026, <https://helpnetsecurity.com/2026/05/20/verizon-2026-dbir-findings>
- Microsoft: Think before you Click(Fix), Analyzing the ClickFix social engineering technique, August 21, 2025, <https://www.microsoft.com/en-us/security/blog/2025/08/21/think-before-you-clickfix-analyzing-the-clickfix-social-engineering-technique/>
- OWASP: Credential Stuffing Prevention Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Credential_Stuffing_Prevention_Cheat_Sheet.html>
- MITRE ATT&CK: T1557.002 ARP Cache Poisoning, <https://attack.mitre.org/techniques/T1557/002>
- IETF: RFC 5452, Measures for Making DNS More Resilient against Forged Answers, January 2009, <https://datatracker.ietf.org/doc/html/rfc5452>
- MITRE: 2025 CWE Top 25 Most Dangerous Software Weaknesses, <https://cwe.mitre.org/top25/archive/2025/2025_top25_list.html>
- OpenBSD: Innovations, <https://www.openbsd.org/innovations.html>
- Debian Security Tracker: CVE-2024-3094, <https://security-tracker.debian.org/tracker/CVE-2024-3094>
- Landesamt für Sicherheit in der Informationstechnik (Bavaria): Leitfaden zur Abwehr von Distributed Denial of Service (DDoS) - Angriffen (guide to fending off DDoS attacks, in German), version 1.0, August 18, 2023, <https://lsi.bayern.de/mam/aktuelles/ddos-prevention-leitfaden_v1_0.pdf>. The BSI has an overview in German at <https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Informationen-und-Empfehlungen/Empfehlungen-nach-Gefaehrdungen/DDoS/ddos_node.html>
- MITRE: 2025 CWE Top 10 KEV Weaknesses, <https://cwe.mitre.org/top25/archive/2025/2025_kev_list.html>

The speeds in the table in section @attacks-on-accounts are assumed, and the times are calculated from them. The examples in the exercise are made up.
