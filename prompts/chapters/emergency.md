# Wo anfangen, und was im Notfall

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** Nach diesem Kapitel weißt du, womit du in einem gewachsenen Büronetz
  anfängst, und du besitzt eine Notfallkarte, einen Plan für den Notbetrieb und einen Kalender
  mit den Prüfungen des Jahres.
- **Prerequisites:** Kapitel @risks, @workplaces und @office-backup. Für die Übung
  brauchst du zwei bis fünf Menschen, darunter jemand von der Leitung.

## Opening scene
Monday, 7:50. Mira is the first in the office, and her screen shows a ransom note. Jonas is at
the dentist and cannot be reached. Next to the network cupboard hangs a sheet of paper that says
RUHE. The chapter first covers the weeks before, so that this sheet exists, and then the Monday
itself.

## Outline and content
- Montag, 7:50 Uhr
- Wo anfangen?
  An office network that has grown for years. The rows of the first two tables have "Fertig,
  wenn" and the chapter.
  - Die erste Woche
    By day: restore a file, a copy off the network, second factor, updates, call-back rule and
    emergency card. No firewall rule yet.
  - Der erste Monat
    By week: inventory, tidying up, a network for guests and old devices, the list of risks.
  - Das erste Vierteljahr
    The larger things in order: NAS that fetches, shared drives, phones, host firewalls. Then a
    pointer to part III for offices that outgrow this.
  - Damit niemand flucht
    How to change things without stopping the work.
- Eine Seite, die die Chefin unterschreibt
  The policy as a one-page text with roles, three rules, exceptions and a signature.
- Die erste Viertelstunde
  One table: write down, unplug the network, do not switch off, call instead of mailing, save
  the copies, delete nothing. The one exception for the mains plug.
  - Und dann?
    Four sentences for the clean-up, whoever does it: new installation, cause first, all
    passwords, only data from the backup. How to choose a helper on a quiet day.
- Wen du anrufst und was du meldest
  A table with recipient, trigger and deadline (DSGVO 72 hours, insurance, partners). The
  BSI-Gesetz only as a pointer to section @nis-2-ten-points-and-a-signature.
  - Anzeige
    Police contact points (ZAC).
  - Lösegeld
  - Reden
    One person speaks, a draft for the first day.
- Die Notfallkarte
  One printed page: start a log, whom to call, disconnect but do not switch off, delete nothing
  and pay nothing, who helps, deadlines, where the sealed envelope with the passwords lies.
- Arbeiten, während die IT steht
  A table per service: longest bearable outage, substitute until then, order of restoring.
  Dependencies between services, a paper folder.
  - Wenn nur der Strom weg ist
    UPS, tested once a year.
- Der Kalender des Büros
  Collects every recurring check that the chapters of part II ask for, with its chapter.
- Übung: Montag am Tisch

## Exercise
Part A reads six situations aloud. Part C writes the one-page card. Part D tries one substitute
for real. Part E starts with the first week.

- Teil A: Durchspielen (45 Minuten)
- Teil B: Lücken notieren (15 Minuten)
- Teil C: Notfallkarte (30 Minuten)
- Teil D: Ein Tag ohne Server (45 Minuten)
- Teil E: Der Kalender (20 Minuten)

## Take care
- Check deadlines against the text of the laws. The box "Zum Stand" says that they hold for Germany and
  are no legal advice.
- Everything must work without the lab, without pf and without an administrator in the room.
- If a chapter of part II gets a new recurring check, add it to the calendar.

## New terms
Notbetrieb (fallback operation), USV (uninterruptible power supply).

## Sources
- BSI: Ich habe einen Vorfall, Checkliste Technik, abgerufen am 25. Dezember 2026, <https://www.bsi.bund.de/DE/IT-Sicherheitsvorfall/Unternehmen/Ich-habe-einen-IT-Sicherheitsvorfall-Checkliste-Technik/ich-habe-einen-it-sicherheitsvorfall-checkliste-technik_node.html>
- Europäischer Datenschutzausschuss: Leitfaden für kleine Unternehmen, Datenschutzverletzungen, <https://edpb.europa.eu/sme-data-protection-guide/data-breaches_de>
- Zentrale Ansprechstellen Cybercrime der Polizeien, <https://www.allianz-fuer-cybersicherheit.de/ACS/ZACs>
- Polizei Nordrhein-Westfalen: Informationsblatt Ransomware, 2022, <https://polizei.nrw>
- BSI: IT-Notfallkarte „Verhalten bei IT-Notfällen“, <https://www.bsi.bund.de/dok/13035678>
- BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein ISMS.1 Sicherheitsmanagement, Anforderungen A1, A3 und A4, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
