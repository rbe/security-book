# Das Passwort an der Pinnwand

Read Part A and step 3 of `../book.md` first, "Rules for part I" included.

- **Learning goal:** Nach diesem Kapitel kannst du dein WLAN so einrichten, dass Besuch
  ins Internet kommt, aber nicht an deine Geräte. Und du kannst es mit zwei Telefonen
  beweisen.
- **Prerequisites:** keine. Du brauchst einen Router, an dem du etwas ändern darfst, und gut eine
  Stunde. Wohnst du zur Miete bei jemandem oder in einer WG, sprich vorher mit den anderen.
- **Box "Zum Stand":** the steps follow the BSI and a maker's manual and were not tried on
  a real router.

## Opening scene
A knitting pattern lies in the office printer on Monday. The neighbour's tablet printed it:
the note with the Wi-Fi password has hung in the meeting room for six years. In the evening
Mira finds the same kind of note on the fridge at home.

## Outline and content
- Die Strickanleitung
- Was so ein Passwort öffnet
  Table: what somebody can and cannot do with the Wi-Fi password. A trusted guest can bring
  an infected device.
- Zwei Passwörter, die ständig verwechselt werden
  Wi-Fi password and router password.
  - So kommst du an die Einstellungen
    Four settings: own router password, automatic updates, WPA2 or WPA3, no access from outside.
  - Und das WLAN-Passwort selbst?
    At least 20 characters. Changing it means every device needs it again.
- Ein eigenes Netz für den Besuch
  Six steps to the guest network.
  - Wer gehört wohin?
    Smart devices and guests should not share the guest network. A TV that shows files from
    the home network stays in the home network.
- Weitergeben ohne Pinnwand
  QR code, phone to phone, note in the drawer. The BSI advises against putting up even the
  guest password; the office does it as a stated compromise.
- Im Netz der anderen
  Four habits: mobile network for banking, `https://`, stop at browser warnings, forget
  foreign networks.
- Übung: Der Beweis mit zwei Telefonen

## Figures
- `two-networks.svg`: one router, two networks. Home network to own devices and Internet,
  guest network only to the Internet, the way to the devices crossed out.

## Exercise
Three attempts, each from the home and the guest network: open a website (counter-test), find the
printer, open the router page. The second phone has mobile data and Bluetooth off.

- Schritt 1: Einrichten (30 Minuten)
- Schritt 2: Vorhersagen (2 Minuten)
- Schritt 3: Prüfen (10 Minuten)
- Schritt 4: Aufräumen (30 Minuten, an einem ruhigen Abend)

## Take care
- Some routers show their login page in the guest network, too.
- A printer with Wi-Fi Direct can be found without the home network.
- A working website in the guest network does not prove the separation.
- The "Ausblick" says that Mira's photos exist only once (chapter @photos-gone), and that chapter
  @wifi shows how the office does it.

## New terms
Router (router), WLAN (Wi-Fi), Heimnetz (home network), Gastnetz (guest network). WPA2 and WPA3
are named only as words to recognise; chapter @wifi explains them.

## Sources
- BSI: Sicherheitstipps für privates und öffentliches WLAN, abgerufen am 24. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Cyber-Sicherheitsempfehlungen/Router-WLAN-VPN/Sicherheitstipps-fuer-privates-und-oeffentliches-WLAN/sicherheitstipps-fuer-privates-und-oeffentliches-wlan_node.html>
- BSI: Wegweiser kompakt, 8 Tipps für ein sicheres Heimnetzwerk, 18. September 2023, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Publikationen/Broschueren/Wegweiser_Checklisten_Flyer/Wegweiser_kompakt_Router_einrichten.pdf?__blob=publicationFile>
- BSI: Schritt für Schritt zum Gäste-WLAN, abgerufen am 24. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Cyber-Sicherheitsempfehlungen/Router-WLAN-VPN/Schritt-fuer-Schritt-zum-Gaeste-WLAN/Schritt-fuer-Schritt-zum-Gaeste-WLAN_node.html>
- FRITZ!: WLAN-Gastzugang in FRITZ!Box einrichten, Wissensdokument 294, <https://fritz.com/apps/knowledge-base/FRITZ-Box-7590/294_WLAN-Gastzugang-in-FRITZ-Box-einrichten?market=de-de>
- BSI: Smarthome, den Wohnraum sicher vernetzen, abgerufen am 24. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Internet-der-Dinge-Smart-leben/Smart-Home/smart-home_node.html>
- Verbraucherzentrale: Öffentliche WLAN-Netze sicher nutzen, Stand 26. Januar 2026, <https://www.verbraucherzentrale.de/wissen/digitale-welt/datenschutz/oeffentliche-wlannetze-sicher-nutzen-darauf-sollten-sie-achten-19264>
