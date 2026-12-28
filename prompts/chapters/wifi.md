# WLAN und Router im Büro

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du ein WLAN mit getrenntem Gastnetz einrichten,
  veraltete Verfahren abschalten, den Router nach außen schließen und beides nachweisen.
- **Prerequisites:** Kapitel @network-and-command-line und @nmap. Du brauchst einen Router
  oder Zugangspunkt (access point, AP), den du **selbst** verwalten darfst, ein Notebook mit
  nmap und ein Telefon.

## Opening scene
The note with the Wi-Fi password is known from chapter @pinboard. In the router Jonas finds
something worse: a port forwarding called "Notfall" that a service provider set up four years
ago. Since then the remote access of the office server has been open to the internet.

## Outline and content
- Eine Freigabe für den Notfall
- Die Funkstrecke schützen
  - Welches Verfahren?
    Open, WEP, WPA, WPA2, WPA3 with SAE.
  - Geschützte Verwaltungsrahmen
  - Was du abschalten solltest
  - Was nichts bringt
- Ein Passwort für alle oder eine Anmeldung je Person?
  A table: one password, one per person or device, 802.1X. The last one only as a pointer to
  section @wi-fi-with-a-personal-login.
- Angriffe verstehen, erkennen, abwehren
  Each attack with *Erkennen* and *Abwehren* only.
  - Der falsche Zugangspunkt
    Evil twin.
  - Die erzwungene Abmeldung
    Deauthentication.
  - Das erratene Passwort
- Dahinter trennen
  The guest function of the router. VLANs in a few sentences, no pf.
  - Gäste voneinander trennen
  - Wohin mit Fernseher, Drucker und Thermostat?
    A box with the six questions of chapter @planning-firewalls in short.
  - Das Telefon ist auch ein Computer
    Calls at the office's expense, advice of the Bundesnetzagentur, no internet means no telephone.
- Der Router: die Tür zur Straße
  Remote administration, port forwarding, UPnP, IPv6.
  - Ein Namensserver, der filtert
    Start with the guest network. Four questions first: may the office use it, who reads the log, what
    happens when it fails, who releases a name. Who asks past it. Proof with a blocked and a normal name.
- Von draußen ins Büro
  A table of ways in. VPN in the router, five things that count.
  - Nachsehen, was von außen offen ist
    A scan of the own public address through the phone. Warn about DS-Lite: the address may
    belong to the provider.
- Übung: Gastnetz und Router auf dem Prüfstand

## Figures
- `wifi-zones.svg`: Zwei Funknetze eines Zugangspunkts laufen getrennt durch die Firewall.
  Caption: „Zwei Funknetze, ein Gerät, zwei Zonen. Getrennt wird dort, wo beide Wege
  zusammenlaufen, und nicht im Funk.“

## Exercise
On the reader's own router. The proof is what is not reachable from the guest network and from
the street.

- Schritt 1: Bestandsaufnahme (15 Minuten)
- Schritt 2: Einrichten (45 Minuten)
- Schritt 3: Vorhersage
- Schritt 4: Nachweis (30 Minuten)
- Schritt 5: Von der Straße aus (20 Minuten)
- Schritt 6: Der Filter (20 Minuten, nur wenn du einen einsetzen darfst)
- Schritt 7: Aufräumen

## Take care
Setting up, measuring and the DNS filter were not tried on a real router; say so. No instructions for carrying
out the attacks.

## New terms
Portweiterleitung (port forwarding), UPnP (Universal Plug and Play), Zugangspunkt (access
point), WPA2 (Wi-Fi Protected Access 2), WPA3 (Wi-Fi Protected Access 3), SAE (Simultaneous
Authentication of Equals), Geschützte Verwaltungsrahmen (protected management frames), SSID
(service set identifier), Falscher Zugangspunkt (evil twin),
DNS-Filter (DNS filter),
DNS over TLS (DNS over TLS (DoT)).

## Sources
- BSI: Wegweiser kompakt, 8 Tipps für ein sicheres Heimnetzwerk, 18. September 2023, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Publikationen/Broschueren/Wegweiser_Checklisten_Flyer/Wegweiser_kompakt_Router_einrichten.pdf?__blob=publicationFile>
- Sophos: Hindsight #2, Block public-facing Remote Desktop Protocol (RDP), mit Zahlen aus dem Active Adversary Playbook 2021, <https://www.sophos.com/de-de/blog/hindsight-2-block-public-facing-remote-desktop-protocol-rdp>
- BSI: Tipps für sicheres mobiles Arbeiten, 14. April 2021, Abschnitt 7, <https://www.allianz-fuer-cybersicherheit.de/SharedDocs/Downloads/DE/BSI/Cyber-Sicherheit/Themen/empfehlung_home_office.pdf?__blob=publicationFile&v=9>
- FRITZ!: Was ist DS-Lite und wie funktioniert es?, Wissensdokument 1611, <https://fritz.com/apps/knowledge-base/FRITZ-Box-7590/1611_Was-ist-DS-Lite-und-wie-funktioniert-es?market=de-de>
- DNS4EU: For Public, abgerufen am 28. Dezember 2026, <https://joindns4.eu/for-public>
- FRITZ!Box 6690 Cable, Hilfe: DNS-Server, abgerufen am 28. Dezember 2026, <https://service.avm.de/help/en/FRITZ-Box-6690-Cable/019p2/hilfe_internet_dnsserver>
- Apple: iCloud Private Relay Overview, Dezember 2021, <https://www.apple.com/icloud/docs/iCloud_Private_Relay_Overview_Dec2021.pdf>
- Bundesnetzagentur: Router-Hacking, abgerufen am 28. Dezember 2026, <https://bundesnetzagentur.de/DE/Vportal/TK/Aerger/Faelle/RouterHacking/start.html>
