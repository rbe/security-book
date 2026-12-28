# Reagieren und verbessern

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du bei einem Sicherheitsvorfall in der richtigen
  Reihenfolge handeln und hast einen Jahresplan, der alle Prüfungen eines größeren Netzes
  zusammenfasst.
- **Prerequisites:** Kapitel @emergency, @running-pf, @hardening-servers und @monitoring. Die
  Notfallkarte, die Meldepflichten und der Notbetrieb aus Kapitel @emergency gelten auch hier.
  Dieses Kapitel ergänzt, was die Technik in einem Netz mit Servern und Zonen tut.

## Opening scene
Friday, 16:40. The alarm from chapter @monitoring appears on Jonas's phone: a connection from the
DMZ into the LAN was blocked, the twelfth in five minutes. He is about to do the wrong
things: switch off, update, delete, hope.

## Outline and content
- Freitag, 16:40 Uhr
- Ereignis oder Vorfall?
  Three levels (gering, ernst, Notfall) and who decides.
  The outage of .de on 5 May 2026 as an incident that looked like an attack: ask whether others
  have it too, and give a workaround an end date.
- Der Ablauf
  - Schritt 1: Erkennen und bestätigen
  - Schritt 2: Eindämmen
    Disconnect, do not switch off; block an address in pf and end its states in both directions.
  - Schritt 3: Spuren sichern
    Snapshot with memory.
  - Schritt 4: Wiederherstellen
    Rebuild, do not clean.
  - Schritt 5: Auswerten
    Without blame.
- Melden, wenn das BSI-Gesetz gilt
  Only the second clock: 24 hours, 72 hours, one month. Everyone else is in section
  @whom-you-call-and-what-you-report.
  - Was auf der Karte dazukommt
    Three lines for a network with its own firewall, among them an emergency rule set that was
    loaded once as a test.
- Der Jahresplan
  Only what servers add to the calendar in section @the-office-calendar, with the chapter.
- Übung: Der Vorfall am Tisch

## Figures
- `steps.svg`: Fünf Schritte vom Erkennen bis zum Auswerten mit den Aufgaben von Technik und
  Leitung. Caption: „Technik und Leitung arbeiten gleichzeitig. Jeder Schritt hat auf beiden
  Seiten eine Aufgabe.“

## Exercise
Part A reads six situations aloud. Part C writes and tries an emergency rule set in the lab.

- Teil A: Durchspielen (60 Minuten)
- Teil B: Lücken notieren (15 Minuten)
- Teil C: Das Regelwerk „Notfall“ (45 Minuten)
- Teil D: Jahresplan (20 Minuten)

## Take care
Boxes with nftables for containment and for the emergency rule set.

- Check deadlines against the text of the laws. The box "Zum Stand" says that they hold for Germany and
  are no legal advice.
- The emergency card, the first quarter of an hour, reporting for everyone, working without IT and
  "Wo anfangen?" belong to chapter @emergency.
- The emergency rule set ran on OpenBSD 8.0 in a virtual machine.

## Tests
- `debian.sh`: the boxes for nftables: containing web, and the rule set "Notfall" that ends
  every connection except the ones of the administration. Not covered: Alpine.
- `lab.sh`: isolating one computer, the emergency rule set from all four zones, evidence on fw. Not
  covered: the snapshot with memory on Proxmox VE, everything that people decide.

## New terms
Sicherheitsvorfall (security incident), Eindämmung (containment), Beweissicherung (evidence
preservation), Nachbereitung (lessons learned).

## Sources
- NIST SP 800-61 Revision 3: Incident Response Recommendations and Considerations for Cybersecurity Risk Management, April 2025, <https://csrc.nist.gov/pubs/sp/800/61/r3/final>
- BSI-Gesetz, § 32 Meldepflichten, <https://www.gesetze-im-internet.de/bsig_2025/__32.html>
- DENIC: Final Report: DNS Outage of 5 May 2026, 11. Juni 2026, <https://blog.denic.de/en/final-report-dns-outage-of-5-may-2026/>
