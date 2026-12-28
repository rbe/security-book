# VPN einrichten und betreiben

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du einen Fernzugang und eine
  Standortkopplung einrichten und den Zugriff im Tunnel auf das Nötige begrenzen.
- **Prerequisites:** Kapitel @schluessel-und-zertifikate, @netzverkehr-analysieren, @pf-einrichten und @pf-betreiben.

## Opening scene
In a snowstorm everybody must work from home. The service provider forwards remote
desktop to three computers. The story plays before chapter @firewalls-planen.

## Outline and content
- Der bequeme Fernzugang
- Was ein VPN ist und was nicht
  - Zwei Arten
    Remote access against site-to-site.
  - Zwei Techniken
    WireGuard against IPsec.
- WireGuard: die Idee
- Fernzugang einrichten
  The laptop is on the guest network.
  - Schritt 1: Plan ergänzen
    Rules 7 and 8.
  - Schritt 2: Schlüssel und Schnittstelle auf `fw`
    `wg0`.
  - Schritt 3: Schlüssel und Datei auf dem Laptop
    `AllowedIPs` contains the LAN although it stays blocked, so that the third proof really
    goes through the tunnel.
  - Schritt 4: Den Laptop auf `fw` bekannt machen
  - Schritt 5: Regeln
  - Schritt 6: Verbinden und nachweisen
    Three proofs.
- Alles durch den Tunnel oder nur das Nötige?
- Der zweite Faktor
- Standorte koppeln
  - Mit WireGuard
  - Mit IPsec und iked
  - Wie viel Vertrauen?
    How much trust a branch gets.
- Betrieb
  One key per device, lost devices, clearing up.
  - Wenn der Tunnel steht, aber Seiten hängen
    MTU.
- Ein Zugang, der nur auf Zuruf offen ist
  Maintenance zone 10.10.41.0/24 (rule 15) and an anchor that is empty until the technician
  calls. The end is planned first with `at`. `pfctl -F rules` alone leaves the open session
  alive, `pfctl -k` ends it.
- Clients für Linux, Windows und macOS
- Übung: Der begrenzte Tunnel

## Figures
- `tunnel.svg`: Verschlüsselte Strecke zwischen Laptop und
  Firewall, danach unverschlüsselt im internen Netz. Caption: „Der Tunnel
  schützt die Strecke zwischen seinen beiden Enden. Dahinter gelten wieder die
  normalen Regeln.“
- `vpn-arten.svg`: Fernzugang für einzelne Geräte und
  Standortkopplung zwischen zwei Netzen. Caption: „Beim Fernzugang verbinden
  sich Geräte, bei der Standortkopplung Netze.“

## Exercise
Part B captures the traffic inside and outside the tunnel. Part C locks out a stolen laptop
against the clock. Part D opens and closes the maintenance access, with a session left open. Part E explains the
limits of the tunnel to the boss.

- Teil A: Aufbauen (60 Minuten)
- Teil B: Mitschneiden (15 Minuten)
- Teil C: Der Ernstfall (15 Minuten)
- Teil D: Auf Zuruf (45 Minuten)
- Teil E: Nachdenken (10 Minuten)

## Take care
Boxes with nftables for the tunnel rules, the segment size and the maintenance door.

Only the remote access can be tested in the lab. Say that the site-to-site examples,
WireGuard and IPsec, were checked for syntax only.

## Tests
- `debian.sh`: the boxes for nftables: rules 7 and 8, the line against hanging pages, opening
  and closing the maintenance door while someone is connected. Not covered: WireGuard itself
  under Linux: a cable with the name wg0 stands for the tunnel.
- `lab.sh`: remote access with WireGuard and its three proofs, what an eavesdropper sees, the stolen
  laptop, the maintenance zone with an open session, the MTU rule, valid site-to-site files. Not
  covered: a tunnel between two sites, IPsec with a real partner, clients on Windows, macOS and
  phones.

## New terms
VPN (virtual private network), Tunnel (tunnel), WireGuard, IPsec (Internet Protocol
Security), IKEv2 (Internet Key Exchange version 2), Fernzugang (remote access),
Standortkopplung (site-to-site VPN), Geteilter Tunnel (split tunneling),
Mehr-Faktor-Authentisierung (multi-factor authentication),
Wartungszone (maintenance zone).

## Sources
- OpenBSD-Handbuchseite wg(4), <https://man.openbsd.org/wg.4>
- OpenBSD-Handbuchseite ifconfig(8), Abschnitt WireGuard, <https://man.openbsd.org/ifconfig.8>
- OpenBSD FAQ, Teil 17: Virtual Private Networks, <https://www.openbsd.org/faq/faq17.html>
- WireGuard: Quick Start, <https://www.wireguard.com/quickstart/>
- WireGuard: Installation, <https://www.wireguard.com/install/>
