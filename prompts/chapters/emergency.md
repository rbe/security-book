# Where to Start, and What to Do in an Emergency

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you know where to begin in an office network that has
  grown over the years, and you have an emergency card, a plan for fallback operation and a
  calendar with the checks of the year.
- **Prerequisites:** Chapters @risks, @workplaces and @office-backup. For the exercise you need
  two to five people, one of them from the management.

## Opening scene
Monday, 7:50. Mira is the first in the office, and her screen shows a ransom note. Jonas is at
the dentist and cannot be reached. Next to the network cupboard hangs a sheet of paper that says
KEEP CALM. The chapter first covers the weeks before, so that this sheet exists, and then the Monday
itself.

## Outline and content
- Monday, 7:50
- Where to start?
  An office network that has grown for years. The rows of the first two tables have "Done
  when" and the chapter.
  - The first week
    By day: restore a file, a copy off the network, second factor, updates, call-back rule and
    emergency card. No firewall rule yet.
  - The first month
    By week: inventory, tidying up, a network for guests and old devices, the list of risks.
  - The first three months
    The larger things in order: NAS that fetches, shared drives, phones, host firewalls. Then a
    pointer to part III for offices that outgrow this.
  - So that nobody curses
    How to change things without stopping the work.
- One page for the boss to sign
  The policy as a one-page text with roles, three rules, exceptions and a signature.
- The first quarter of an hour
  One table: write down, unplug the network, do not switch off, call instead of mailing, save
  the copies, delete nothing. The one exception for the mains plug.
  - And then?
    Four sentences for the clean-up, whoever does it: new installation, cause first, all
    passwords, only data from the backup. How to choose a helper on a quiet day.
- Whom you call and what you report
  A table with recipient, trigger and deadline (GDPR 72 hours, insurance, partners). The
  BSI-Gesetz only as a pointer to section @nis-2-ten-points-and-a-signature.
  A box "Outside Germany", only in the English edition, says where the report goes in other
  countries.
  - Reporting to the police
    Police contact points (ZAC).
  - Ransom
  - Talking
    One person speaks, a draft for the first day.
- The emergency card
  One printed page: start a log, whom to call, disconnect but do not switch off, delete nothing
  and pay nothing, who helps, deadlines, where the sealed envelope with the passwords lies.
- Working while the IT is down
  A table per service: longest bearable outage, substitute until then, order of restoring.
  Dependencies between services, a paper folder.
  - If only the power is out
    UPS, tested once a year.
- The office calendar
  Collects every recurring check that the chapters of part II ask for, with its chapter.
- Exercise: Monday at the table

## Exercise
Part A reads six situations aloud. Part C writes the one-page card. Part D tries one substitute
for real. Part E starts with the first week.

- Part A: Playing it through (45 minutes)
- Part B: Noting gaps (15 minutes)
- Part C: Emergency card (30 minutes)
- Part D: A day without the server (45 minutes)
- Part E: The calendar (20 minutes)

## Take care
- Check deadlines against the text of the laws. The box "Tested with" says that they hold for Germany and
  are no legal advice.
- Everything must work without the lab, without pf and without an administrator in the room.
- If a chapter of part II gets a new recurring check, add it to the calendar.

## New terms
fallback operation, UPS.

## Sources
- BSI: Ich habe einen Vorfall, Checkliste Technik (I have an incident, checklist for IT staff, in German), retrieved on December 25, 2026, <https://www.bsi.bund.de/DE/IT-Sicherheitsvorfall/Unternehmen/Ich-habe-einen-IT-Sicherheitsvorfall-Checkliste-Technik/ich-habe-einen-it-sicherheitsvorfall-checkliste-technik_node.html>
- European Data Protection Board: data protection guide for small business, Data breaches, <https://edpb.europa.eu/sme-data-protection-guide/data-breaches_en>
- Central contact points for cybercrime of the police forces (in German), <https://www.allianz-fuer-cybersicherheit.de/ACS/ZACs>
- Police of North Rhine-Westphalia: Informationsblatt Ransomware (information sheet on ransomware, in German), 2022, <https://polizei.nrw>
- BSI: IT-Notfallkarte "Verhalten bei IT-Notfällen" (IT emergency card, in German), <https://www.bsi.bund.de/dok/13035678>
- BSI: IT-Grundschutz-Kompendium, 2023 edition, module ISMS.1 Sicherheitsmanagement (security management, in German), requirements A1, A3 and A4, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
