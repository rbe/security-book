> **Status:** drawn from the finished chapter on 2026-12-23. It was not used for the
> first edition.

# Chapter 12: WLAN absichern

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/12-wlan/content/12-wlan.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du ein WLAN mit
  getrenntem Gastnetz einrichten, veraltete Verfahren abschalten und die
  Trennung nachweisen.
- **Prerequisites (as printed):** Kapitel 2, 5, 7 und 9. Für die Übung brauchst du
  einen **eigenen** WLAN-Zugangspunkt. Funk lässt sich im virtuellen Labor nicht
  nachbilden.
- **Length in the first edition:** about 2,100 words

## Opening scene
A note in the meeting room shows the Wi-Fi name and a password that is six years old.
Customers, craftsmen, the former trainee and the neighbour's tablet know it, and all of
them land in the same network as the file share.

## What the chapter must cover
- Which method (open, WEP, WPA, WPA2, WPA3 with SAE), protected management frames,
  what to switch off, what brings nothing.
- One password for all or one login per person (802.1X, EAP-TLS, eduroam) and its
  weak point, the unchecked certificate.
- Three attacks, each with *Erkennen* and *Abwehren* only: evil twin, forced
  deauthentication, guessed password.
- Separation behind the radio with VLANs and pf, with the trap of `quick`; guests
  among themselves; television, printer and thermostat.
- OpenBSD as client and as access point, and where drivers set limits.

## Outline
- 12.1 Das Passwort an der Pinnwand
- 12.2 Die Funkstrecke schützen
  - Welches Verfahren?
  - Geschützte Verwaltungsrahmen
  - Was du abschalten solltest
  - Was nichts bringt
- 12.3 Ein Passwort für alle oder eine Anmeldung je Person?
  - Der wunde Punkt von 802.1X
- 12.4 Angriffe verstehen, erkennen, abwehren
  - Der falsche Zugangspunkt
  - Die erzwungene Abmeldung
  - Das erratene Passwort
- 12.5 Dahinter trennen
  - Gäste voneinander trennen
  - Wohin mit Fernseher, Drucker und Thermostat?
- 12.6 OpenBSD und WLAN
  - Als Client
  - Als Zugangspunkt
- 12.7 Übung: Das Gastnetz auf dem Prüfstand
- 12.8 Zusammenfassung

## Figures
- `wlan-zonen.svg` (Abbildung 12.1): Zwei Funknetze eines Zugangspunkts laufen
  getrennt durch die Firewall. Caption: „Zwei Funknetze, ein Gerät, zwei Zonen.
  Die Trennung geschieht an der Firewall, nicht im Funk.“

## Exercise
Set up a guest network on real hardware and prove from there what is not
reachable.

Parts as printed: Schritt 1: Bestandsaufnahme (15 Minuten); Schritt 2: Einrichten (45 Minuten); Schritt 3: Vorhersage; Schritt 4: Nachweis (30 Minuten); Schritt 5: Aufräumen.

## Take care
Radio cannot be built in the virtual lab. No instructions for carrying out the attacks.

## New terms
Zugangspunkt (access point), WPA2 (Wi-Fi Protected Access 2), WPA3 (Wi-Fi
Protected Access 3), SAE (Simultaneous Authentication of Equals), Geschützte
Verwaltungsrahmen (protected management frames), 802.1X (IEEE 802.1X), Falscher
Zugangspunkt (evil twin), Gastnetz (guest network).

## Sources of the first edition
Open each one again and check whether there is a newer version.

- BSI: Wegweiser kompakt, 8 Tipps für ein sicheres Heimnetzwerk, 18. September 2023, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Publikationen/Broschueren/Wegweiser_Checklisten_Flyer/Wegweiser_kompakt_Router_einrichten.pdf?__blob=publicationFile>
- RWTH Aachen, IT Center: Warum das Zertifikat bei eduroam geprüft werden muss, <https://blog.rwth-aachen.de/itc/?p=16057>
- eduroam Configuration Assistant Tool, <https://cat.eduroam.org>
- OpenBSD-Handbuchseite ifconfig(8), <https://man.openbsd.org/ifconfig.8>
- OpenBSD FAQ, Teil 6: Networking, <https://www.openbsd.org/faq/faq6.html>
