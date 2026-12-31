# Responding and Improving

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can act in the right order during a security incident,
  and you have a yearly plan that brings together all the checks of a larger network.
- **Prerequisites:** Chapters @emergency, @running-pf, @hardening-servers, @central-login and
  @monitoring. The emergency card, the reporting duties and the fallback operation from chapter
  @emergency apply here too. This chapter adds what the technicians do in a network with servers and zones.

## Opening scene
Friday, 16:40. The alarm from chapter @monitoring appears on Jonas's phone: a connection from the
DMZ into the LAN was blocked, the twelfth in five minutes. He is about to do the wrong
things: switch off, update, delete, hope.

## Outline and content
- Friday, 16:40
- Event or incident?
  Three levels (minor, serious, emergency) and who decides.
  The outage of .de on 5 May 2026 as an incident that looked like an attack: ask whether others
  have it too, and give a workaround an end date.
- The steps of incident response
  - Step 1: Detect and confirm
  - Step 2: Contain
    Disconnect, do not switch off; block an address in pf, save table and states in a file, and only
    then end the states in both directions.
  - Step 3: Preserve evidence
    Snapshot with memory. Stop the deletion on the collection point.
  - Step 4: Recover
    Rebuild, do not clean. For the domain see "When the domain itself was taken over" in chapter @central-login.
  - Step 5: Evaluate
    Without blame.
- A ruleset for the emergency
  Separates all zones. Save table and states, load, end the states. The entries of the
  table stay in memory without effect, only a restart empties it (measured). The same with nftables.
- Reporting when the BSI Act applies
  Only the second clock: 24 hours, 72 hours, one month. Everyone else is in section
  @whom-you-call-and-what-you-report.
  A box "Outside Germany", only in the English edition, names NIS 2 and the national authority.
  - What is added to the card
    Three lines for a network with its own firewall, among them the emergency rule set.
- The yearly plan
  Only what servers add to the calendar in section @the-office-calendar, with the chapter.
- Exercise: The incident at the table

## Figures
- `steps.svg`: Five steps from detecting to evaluating, with the tasks of technicians and
  management Caption: "Technicians and management work at the same time. Every step has a task on
  both sides."

## Exercise
Part A reads six situations aloud. Part C writes and tries an emergency rule set in the lab.

- Part A: Playing it through (60 minutes)
- Part B: Noting gaps (15 minutes)
- Part C: The "emergency" ruleset (45 minutes)
- Part D: Yearly plan (20 minutes)

## Take care
Boxes with nftables for containment and for the emergency rule set.

- The states are evidence, and `pfctl -k` and `conntrack -D` destroy it. In every example, saving comes first.
- Check deadlines against the text of the laws. The box "Tested with" says that they hold for Germany and
  are no legal advice.
- The emergency card, the first quarter of an hour, reporting for everyone, working without IT and
  "Where to start?" belong to chapter @emergency.
- The emergency rule set ran on OpenBSD 8.0 in a virtual machine.

## Tests
- `debian.sh`: the boxes for nftables: containing web, the connections saved before they end, and the
  "emergency" rule set that ends every connection except the ones of the administration. Not
  covered: Alpine.
- `lab.sh`: isolating one computer, the emergency rule set from all four zones, evidence on fw saved
  before the states end. Not covered: the snapshot with memory on Proxmox VE, everything that people
  decide.

## New terms
security incident, containment, evidence preservation, lessons learned.

## Sources
- NIST SP 800-61 Revision 3: Incident Response Recommendations and Considerations for Cybersecurity Risk Management, April 2025, <https://csrc.nist.gov/pubs/sp/800/61/r3/final>
- BSI-Gesetz, Section 32, reporting duties, <https://www.gesetze-im-internet.de/bsig_2025/__32.html> (in German)
- DENIC: Final Report: DNS Outage of 5 May 2026, June 11, 2026, <https://blog.denic.de/en/final-report-dns-outage-of-5-may-2026/>
