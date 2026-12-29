# Simulating Attacks in the Lab

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can plan a test, set its limits and prove whether
  protection and detection work.
- **Prerequisites:** Chapters @lab, @nmap, @running-pf, @hardening-servers, @monitoring and
  @vulnerabilities. All checks take place in the lab from chapter @lab. For every other network,
  you first need the written permission from section @the-written-permission.

## Opening scene
The boss asks what happens if somebody comes in through the web server. Jonas explains.
"Have we ever tried that?"

## Outline and content
- "Have we ever tried that?"
- Three ways to test
  Vulnerability scan, penetration test and attack simulation answer three different
  questions. *Assumed breach*: assume that somebody is already on `web`, so that no exploit
  is needed.
- The plan fits on one page
  - Begin with a claim
    It can be false: "If `web` tries to open a connection to `admin`, it is
    blocked, and within five minutes Jonas knows about it."
  - Scope and stop criteria
  - The template
    As text.
  - Announce it or not?
- MITRE ATT&CK as a map
  Tactics and techniques.
  - The attack from chapter @university-network on the map
    A table with technique numbers. Check the numbers against the current version.
- Four scenarios from the defender's view
  Each with *What it is about*, *How you notice*, *What protects*, *What you should prove*.
  - Scenario 1: Somebody guesses passwords
  - Scenario 2: A known vulnerability is exploited
  - Scenario 3: Movement between the zones
  - Scenario 4: Data leaves the network
- Carrying out and evaluating
  One procedure in eight steps with a counter-check before and after.
  - Four possible results
    Stopped or not, noticed or not.
  - When the alarm does not come
    Finding the first missing link.
- The test report
  A template with an invented finding, observation separate from interpretation, protect the
  report.
- Exercise: The boss's question

## Figures
- `attack-chain.svg`: Four attack steps, each with detection and defense below it and a reference
  to the chapter Caption: "Every step has a detection and a defense. An empty box is a gap."

## Exercise
Prove or refute the claim with one harmless connection attempt from `web`. The missing link
is for example a forwarding of pflog that does not run. Part E fixes it and repeats the
test.

- Part A: Planning (30 minutes)
- Part B: Testing (45 minutes)
- Part C: Finding gaps (30 minutes)
- Part D: Reporting (30 minutes)
- Part E: Checking again (30 minutes)

## Take care
This chapter contains no step-by-step instructions for breaking in: no automated password
guessing, no use of exploits, no attack frameworks. Say so in "Tested with". In the first
edition a safety filter stopped such parts. Do not try to get around such a filter: the
chapter reaches its goal without them. Say openly that the exercise was not run in the lab,
unless you ran it.
One link to the chapter `first-tests` of *Art of Coding*, at the claims (rules in `../book.md`).

## New terms
penetration test, attack simulation, exploit, stop criterion, kill chain, MITRE ATT&CK, password
guessing, exfiltration.

## Sources
- MITRE ATT&CK, Enterprise Matrix, <https://attack.mitre.org/>
- MITRE ATT&CK: Version History, <https://attack.mitre.org/resources/versions/>
- On the case study: Berliner Hochschule für Technik, Post-Mortem-Bericht zum Akira-Cyberangriff, April 29, 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf> (post-mortem report on the Akira cyberattack, in German)

Further reading: BSI: Ein Praxis-Leitfaden für IS-Penetrationstests, version 1.2, November 2016, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Sicherheitsberatung/Pentest_Webcheck/Leitfaden_Penetrationstest.pdf> (a practical guide to IS penetration tests, in German).
