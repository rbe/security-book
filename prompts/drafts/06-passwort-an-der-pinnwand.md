# Draft chapter 6 (part I): Das Passwort an der Pinnwand

Read Part A and step 3 of `../buch.md` first. Where this file differs, this file wins.
The text goes to `drafts/06-passwort-an-der-pinnwand/`. The number 6 is its place in the
planned part I, "Sicher im Alltag".

## Reader and tone
- Uses a computer, a phone and Wi-Fi at home. Has never opened a command line.
- No command line, no lab, no technical term that the reader does not need to find a menu.
- The story is seen through Mira, a colleague in the planning office who is not
  responsible for IT. Jonas appears only at the edge.
- One idea per section, everyday comparisons (front door key, fuse box key), dry humour.
- No long menu paths, because every router names its menus differently. Give the words to
  look for.

## Frame
- **Learning goal:** Nach diesem Kapitel kannst du dein WLAN so einrichten, dass Besuch
  ins Internet kommt, aber nicht an deine Geräte. Und du kannst es mit zwei Telefonen
  beweisen.
- **Prerequisites:** none. A router the reader may change, and an hour.
- **Box "Zum Stand":** the steps follow the BSI and a maker's manual and were not tried on
  a real router.

## Opening scene
A knitting pattern lies in the office printer on Monday. The neighbour's tablet printed it:
the note with the Wi-Fi password has hung in the meeting room for six years. In the evening
Mira finds the same kind of note on the fridge at home.

## Outline and content
- 6.1 Die Strickanleitung
- 6.2 Was so ein Passwort öffnet
  Table: what somebody can and cannot do with the Wi-Fi password. A trusted guest can bring
  an infected device.
- 6.3 Zwei Passwörter, die ständig verwechselt werden
  Wi-Fi password and router password.
  - So kommst du an die Einstellungen
    Four settings: own router password, automatic updates, WPA2 or WPA3, no access from outside.
  - Und das WLAN-Passwort selbst?
    At least 20 characters. Changing it means every device needs it again.
- 6.4 Ein eigenes Netz für den Besuch
  Six steps to the guest network.
  - Wer gehört wohin?
    Smart devices and guests should not share the guest network. A TV that shows files from
    the home network stays in the home network.
- 6.5 Weitergeben ohne Pinnwand
  QR code, phone to phone, note in the drawer. The BSI advises against putting up even the
  guest password; the office does it as a stated compromise.
- 6.6 Im Netz der anderen
  Four habits: mobile network for banking, `https://`, stop at browser warnings, forget
  foreign networks.

## Figures
- 6.1 `zwei-netze.svg`: one router, two networks. Home network to own devices and Internet,
  guest network only to the Internet, the way to the devices crossed out.

## Exercise
6.7 Der Beweis mit zwei Telefonen. Set up, predict, test, tidy up. Three attempts, each from
the home and the guest network: open a website (counter-test), find the printer, open the
router page. The second phone has mobile data and Bluetooth off.

## Take care
- Some routers show their login page in the guest network, too.
- A printer with Wi-Fi Direct can be found without the home network.
- A working website in the guest network does not prove the separation.

## New terms
Router, WLAN, WPA2, WPA3, Heimnetz, Gastnetz

## Outlook
Mira's photos exist only once: chapter 7. How the office does it: chapter 17.

## Sources
- BSI: Sicherheitstipps für privates und öffentliches WLAN; Wegweiser kompakt, 8 Tipps für
  ein sicheres Heimnetzwerk; Schritt für Schritt zum Gäste-WLAN; Smarthome
- FRITZ!: WLAN-Gastzugang in FRITZ!Box einrichten (Wissensdokument 294)
- Verbraucherzentrale: Öffentliche WLAN-Netze sicher nutzen
