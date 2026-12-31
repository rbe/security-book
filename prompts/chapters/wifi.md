# Wi-Fi and Router in the Office

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can set up a Wi-Fi with a separate guest network,
  switch off obsolete methods, close the router to the outside, and prove both.
- **Prerequisites:** Chapters @network-and-command-line and @nmap. You need a router or access
  point (AP) that you may manage **yourself**, a laptop with nmap, and a phone.

## Opening scene
The note with the Wi-Fi password is known from chapter @pinboard. In the router Jonas finds
something worse: a port forwarding called "Emergency" that a service provider set up four years
ago. Since then the remote access of the office server has been open to the internet.

## Outline and content
- A port forwarding for emergencies
- Protecting the radio link
  - Which method?
    Open, WEP, WPA, WPA2, WPA3 with SAE.
  - Protected management frames
  - What you should switch off
  - What does not help
- One password for all, or a login per person?
  A table: one password, one per person or device, 802.1X. The last one only as a pointer to
  section @wi-fi-with-a-personal-login.
- Attacks: understand, notice, prevent
  Each attack with *Notice* and *Prevent* only.
  - The fake access point
    Evil twin.
  - The forced sign-off
    Deauthentication.
  - The guessed password
- Separating what comes behind it
  The guest function of the router. VLANs in a few sentences, no pf.
  - Separating guests from each other
  - Where do the television, the printer and the thermostat go?
    A box with the six questions of chapter @planning-firewalls in short.
  - The phone is a computer too
    Calls at the office's expense, advice of the Bundesnetzagentur, no internet means no telephone.
- The router: the door to the street
  Remote administration, port forwarding, UPnP, IPv6.
  - A name server that filters
    Start with the guest network. Four questions first: may the office use it, who reads the log, what
    happens when it fails, who releases a name. Who asks past it. Proof with a blocked and a normal name.
- Into the office from outside
  A table of ways in. VPN in the router, five things that count.
  - Looking at what is open from outside
    A scan of the own public address through the phone. Warn about DS-Lite: the address may
    belong to the provider. The branch for IPv6: test the global address of one computer that offers a
    service, inside and through the phone.
- Exercise: Putting the guest network and the router to the test

## Figures
- `wifi-zones.svg`: Two radio networks of one access point run separately through the firewall
  Caption: "Two radio networks, one device, two zones. The separation is made where the two paths
  meet, and not in the radio."

## Exercise
On the reader's own router. The proof is what is not reachable from the guest network and from
the street.

- Step 1: Taking stock (15 minutes)
- Step 2: Setting it up (45 minutes)
- Step 3: Prediction
- Step 4: Proof (30 minutes)
- Step 5: From the street (20 minutes)
- Step 6: The filter (20 minutes, only if you may use one)
- Step 7: Tidying up

## Take care
Setting up, measuring and the DNS filter were not tried on a real router; say so. No instructions for carrying
out the attacks.

## New terms
access point, WPA2, WPA3, SAE, protected management frames, SSID, evil twin, port forwarding,
UPnP, DNS filter, DNS over TLS.

## Sources
- BSI: Wegweiser kompakt, 8 Tipps für ein sicheres Heimnetzwerk (8 tips for a secure home network, in German), September 18, 2023, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Publikationen/Broschueren/Wegweiser_Checklisten_Flyer/Wegweiser_kompakt_Router_einrichten.pdf?__blob=publicationFile>
- Sophos: Hindsight #2, Block public-facing Remote Desktop Protocol (RDP), with figures from the Active Adversary Playbook 2021, <https://www.sophos.com/de-de/blog/hindsight-2-block-public-facing-remote-desktop-protocol-rdp>
- BSI: Tipps für sicheres mobiles Arbeiten (tips for secure mobile work, in German), April 14, 2021, section 7, <https://www.allianz-fuer-cybersicherheit.de/SharedDocs/Downloads/DE/BSI/Cyber-Sicherheit/Themen/empfehlung_home_office.pdf?__blob=publicationFile&v=9>
- FRITZ!: Was ist DS-Lite und wie funktioniert es? (what DS-Lite is and how it works, in German), knowledge base document 1611, <https://fritz.com/apps/knowledge-base/FRITZ-Box-7590/1611_Was-ist-DS-Lite-und-wie-funktioniert-es?market=de-de>
- DNS4EU: For Public, retrieved on December 28, 2026, <https://joindns4.eu/for-public>
- FRITZ!Box 6690 Cable, help: DNS Server, retrieved on December 28, 2026, <https://service.avm.de/help/en/FRITZ-Box-6690-Cable/019p2/hilfe_internet_dnsserver>
- Apple: iCloud Private Relay Overview, December 2021, <https://www.apple.com/icloud/docs/iCloud_Private_Relay_Overview_Dec2021.pdf>
- Bundesnetzagentur: Router-Hacking (in German), retrieved on December 28, 2026, <https://bundesnetzagentur.de/DE/Vportal/TK/Aerger/Faelle/RouterHacking/start.html>
