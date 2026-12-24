# Angriffe im Labor simulieren

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du einen Test planen, seine Grenzen
  festlegen und belegen, ob Schutz und Erkennung wirken.
- **Prerequisites:** Kapitel @recht-und-labor, @nmap, @pf-betreiben, @systeme-haerten, @ueberwachen und @schwachstellen. Alle Prüfungen finden im Labor aus
  Kapitel @recht-und-labor statt. Für jedes andere Netz brauchst du zuerst die schriftliche Erlaubnis aus
  Abschnitt @die-schriftliche-erlaubnis.

## Opening scene
The boss asks what happens if somebody comes in through the web server. Jonas explains.
"Haben wir das je ausprobiert?"

## Outline and content
- „Haben wir das je ausprobiert?“
- Drei Arten zu prüfen
  Vulnerability scan, penetration test and attack simulation answer three different
  questions. *Assumed breach*: assume that somebody is already on `web`, so that no exploit
  is needed.
- Der Plan passt auf eine Seite
  - Mit einer Behauptung beginnen
    It can be false: "Versucht `web`, eine Verbindung zu `admin` aufzubauen, wird sie
    gesperrt, und innerhalb von fünf Minuten weiß Jonas davon."
  - Umfang und Abbruchkriterien
  - Die Vorlage
    As text.
  - Ankündigen oder nicht?
- MITRE ATT&CK als Landkarte
  Tactics and techniques.
  - Der Angriff aus Kapitel @hochschulnetz auf der Karte
    A table with technique numbers. Check the numbers against the current version.
- Vier Szenarien aus Sicht der Verteidigung
  Each with *Worum es geht*, *Woran du es merkst*, *Was schützt*, *Was du belegen solltest*.
  - Szenario 1: Jemand rät Passwörter
  - Szenario 2: Eine bekannte Schwachstelle wird ausgenutzt
  - Szenario 3: Bewegung zwischen den Zonen
  - Szenario 4: Daten verlassen das Netz
- Durchführen und auswerten
  One procedure in eight steps with a counter-check before and after.
  - Vier mögliche Ergebnisse
    Stopped or not, noticed or not.
  - Wenn der Alarm ausbleibt
    Finding the first missing link.
- Der Testbericht
  A template with an invented finding, observation separate from interpretation, protect the
  report.
- Übung: Die Frage der Chefin

## Figures
- `angriffskette.svg`: Vier Angriffsschritte, darunter jeweils
  Erkennung und Abwehr mit Kapitelverweis. Caption: „Zu jedem Schritt gehören
  eine Erkennung und eine Abwehr. Ein leeres Feld ist eine Lücke.“

## Exercise
Prove or refute the claim with one harmless connection attempt from `web`. The missing link
is for example a forwarding of pflog that does not run. Part E fixes it and repeats the
test.

- Teil A: Planen (30 Minuten)
- Teil B: Prüfen (45 Minuten)
- Teil C: Lücken finden (30 Minuten)
- Teil D: Berichten (30 Minuten)
- Teil E: Nachprüfen (30 Minuten)

## Take care
This chapter contains no step-by-step instructions for breaking in: no automated password
guessing, no use of exploits, no attack frameworks. Say so in "Zum Stand". In the first
edition a safety filter stopped such parts. Do not try to get around such a filter: the
chapter reaches its goal without them. Say openly that the exercise was not run in the lab,
unless you ran it.

## New terms
Penetrationstest (penetration test), Angriffssimulation (attack simulation), Exploit
(exploit), Abbruchkriterium (stop criterion), Angriffskette (kill chain), MITRE ATT&CK,
Passwortraten (password guessing), Datenabfluss (exfiltration).

## Sources
- MITRE ATT&CK, Enterprise Matrix, <https://attack.mitre.org/>
- MITRE ATT&CK: Version History, <https://attack.mitre.org/resources/versions/>
- BSI: Ein Praxis-Leitfaden für IS-Penetrationstests, Version 1.2, November 2016, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Sicherheitsberatung/Pentest_Webcheck/Leitfaden_Penetrationstest.pdf>
- Zur Fallstudie: Berliner Hochschule für Technik, Post-Mortem-Bericht zum Akira-Cyberangriff, 29. April 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf>
