# Chapter 13: WLAN absichern

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du ein WLAN mit getrenntem Gastnetz
  einrichten, veraltete Verfahren abschalten und die Trennung nachweisen.
- **Prerequisites:** Kapitel 2, 5, 8 und 10. Für die Übung brauchst du einen **eigenen**
  WLAN-Zugangspunkt. Funk lässt sich im virtuellen Labor nicht nachbilden.

## Opening scene
A note in the meeting room shows the Wi-Fi name and a password that is six years old.
Customers, craftsmen, the former trainee and the neighbour's tablet know it, and all of
them land in the same network as the file share.

## Outline and content
- 13.1 Das Passwort an der Pinnwand
- 13.2 Die Funkstrecke schützen
  - Welches Verfahren?
    Open, WEP, WPA, WPA2, WPA3 with SAE.
  - Geschützte Verwaltungsrahmen
  - Was du abschalten solltest
  - Was nichts bringt
- 13.3 Ein Passwort für alle oder eine Anmeldung je Person?
  802.1X, EAP-TLS, eduroam.
  - Der wunde Punkt von 802.1X
    The unchecked certificate.
- 13.4 Angriffe verstehen, erkennen, abwehren
  Each attack with *Erkennen* and *Abwehren* only.
  - Der falsche Zugangspunkt
    Evil twin.
  - Die erzwungene Abmeldung
    Deauthentication.
  - Das erratene Passwort
- 13.5 Dahinter trennen
  VLANs and pf, with the trap of `quick`.
  - Gäste voneinander trennen
  - Wohin mit Fernseher, Drucker und Thermostat?
- 13.6 OpenBSD und WLAN
  And where drivers set limits.
  - Als Client
  - Als Zugangspunkt
- 13.7 Übung: Das Gastnetz auf dem Prüfstand

## Figures
- `wlan-zonen.svg`: Zwei Funknetze eines Zugangspunkts laufen
  getrennt durch die Firewall. Caption: „Zwei Funknetze, ein Gerät, zwei Zonen.
  Die Trennung geschieht an der Firewall, nicht im Funk.“

## Exercise
On real hardware. The proof is what is not reachable from the guest network.

- Schritt 1: Bestandsaufnahme (15 Minuten)
- Schritt 2: Einrichten (45 Minuten)
- Schritt 3: Vorhersage
- Schritt 4: Nachweis (30 Minuten)
- Schritt 5: Aufräumen

## Take care
Radio cannot be built in the virtual lab. No instructions for carrying out the attacks.

## New terms
Zugangspunkt (access point), WPA2 (Wi-Fi Protected Access 2), WPA3 (Wi-Fi Protected Access
3), SAE (Simultaneous Authentication of Equals), Geschützte Verwaltungsrahmen (protected
management frames), 802.1X (IEEE 802.1X), RADIUS (Remote Authentication Dial-In User
Service), SSID (service set identifier), Falscher Zugangspunkt (evil twin), Gastnetz (guest
network).

## Sources
- BSI: Wegweiser kompakt, 8 Tipps für ein sicheres Heimnetzwerk, 18. September 2023, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Publikationen/Broschueren/Wegweiser_Checklisten_Flyer/Wegweiser_kompakt_Router_einrichten.pdf?__blob=publicationFile>
- RWTH Aachen, IT Center: Warum das Zertifikat bei eduroam geprüft werden muss, <https://blog.rwth-aachen.de/itc/?p=16057>
- eduroam Configuration Assistant Tool, <https://cat.eduroam.org>
- OpenBSD-Handbuchseite ifconfig(8), <https://man.openbsd.org/ifconfig.8>
- OpenBSD FAQ, Teil 6: Networking, <https://www.openbsd.org/faq/faq6.html>
