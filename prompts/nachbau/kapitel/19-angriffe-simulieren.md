> **Status:** reconstructed on 2026-12-23 from the finished chapter. The request was
> "Write chapter 19." (`../../anweisungen.md`, no. 18). The wording of the longer brief
> was not kept.

# Chapter 19: Angriffe im Labor simulieren

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/19-angriffe-simulieren/content/19-angriffe-simulieren.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du einen Test planen,
  seine Grenzen festlegen und belegen, ob Schutz und Erkennung wirken.
- **Prerequisites (as printed):** Kapitel 2, 7, 10, 15, 16 und 17. Alle Prüfungen
  finden im Labor aus Kapitel 2 statt. Für jedes andere Netz brauchst du zuerst
  die schriftliche Erlaubnis aus Abschnitt 2.4.
- **Length in the first edition:** about 2,800 words

## Opening scene
The boss asks what happens if somebody comes in through the web server. Jonas explains.
"Haben wir das je ausprobiert?"

## What the chapter must cover
- Vulnerability scan, penetration test and attack simulation answer three different
  questions. *Assumed breach*: assume that somebody is already on `web`, so that no
  exploit is needed.
- The plan on one page: begin with a claim that can be false ("Versucht `web`, eine
  Verbindung zu `admin` aufzubauen, wird sie gesperrt, und innerhalb von fünf Minuten
  weiß Jonas davon."), scope, stop criteria, a text template, announce it or not.
- MITRE ATT&CK as a map: tactics and techniques, and the case from chapter 14 in a
  table with technique numbers. Check the numbers against the current version.
- Four scenarios seen from the defence, each with *Worum es geht*, *Woran du es merkst*,
  *Was schützt*, *Was du belegen solltest*: guessing passwords, a known vulnerability,
  movement between zones, data leaving the network.
- One procedure in eight steps with a counter-check before and after; four outcomes
  (stopped or not, noticed or not); finding the first missing link when the alarm fails.
- The report: template with an invented finding, observation separate from
  interpretation, protect the report.

## Outline
- 19.1 „Haben wir das je ausprobiert?“
- 19.2 Drei Arten zu prüfen
- 19.3 Der Plan passt auf eine Seite
  - Mit einer Behauptung beginnen
  - Umfang und Abbruchkriterien
  - Die Vorlage
  - Ankündigen oder nicht?
- 19.4 MITRE ATT&CK als Landkarte
  - Der Angriff aus Kapitel 14 auf der Karte
- 19.5 Vier Szenarien aus Sicht der Verteidigung
  - Szenario 1: Jemand rät Passwörter
  - Szenario 2: Eine bekannte Schwachstelle wird ausgenutzt
  - Szenario 3: Bewegung zwischen den Zonen
  - Szenario 4: Daten verlassen das Netz
- 19.6 Durchführen und auswerten
  - Vier mögliche Ergebnisse
  - Wenn der Alarm ausbleibt
- 19.7 Der Testbericht
- 19.8 Übung: Die Frage der Chefin
- 19.9 Zusammenfassung

## Figures
- `angriffskette.svg` (Abbildung 19.1): Vier Angriffsschritte, darunter jeweils
  Erkennung und Abwehr mit Kapitelverweis. Caption: „Zu jedem Schritt gehören
  eine Erkennung und eine Abwehr. Ein leeres Feld ist eine Lücke.“

## Exercise
Prove or refute the claim with one harmless connection attempt from `web`, find
the missing link (for example a forwarding of pflog that does not run), report, fix, repeat.

Parts as printed: Teil A: Planen (30 Minuten); Teil B: Prüfen (45 Minuten); Teil C: Lücken finden (30 Minuten); Teil D: Berichten (30 Minuten); Teil E: Nachprüfen (30 Minuten).

## Take care
This chapter contains no step-by-step instructions for breaking in: no automated
password guessing, no use of exploits, no attack frameworks. Say so in "Zum Stand".
In the first edition a safety filter stopped such parts. Do not try to get around
such a filter: the chapter reaches its goal without them.
Say openly that the exercise was not run in the lab, unless you ran it.

## New terms
Penetrationstest (penetration test), Angriffssimulation (attack simulation),
Exploit (exploit), Abbruchkriterium (stop criterion), Angriffskette (kill
chain), MITRE ATT&CK (MITRE ATT&CK), Passwortraten (password guessing),
Datenabfluss (exfiltration).

## Sources of the first edition
Open each one again and check whether there is a newer version.

- MITRE ATT&CK, Enterprise Matrix, <https://attack.mitre.org/>
- MITRE ATT&CK: Version History, <https://attack.mitre.org/resources/versions/>
- BSI: Ein Praxis-Leitfaden für IS-Penetrationstests, Version 1.2, November 2016, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Sicherheitsberatung/Pentest_Webcheck/Leitfaden_Penetrationstest.pdf>
- Zur Fallstudie: Berliner Hochschule für Technik, Post-Mortem-Bericht zum Akira-Cyberangriff, 29. April 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf>
