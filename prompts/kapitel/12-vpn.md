# Chapter 12: VPN einrichten und betreiben

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du einen Fernzugang und eine
  Standortkopplung einrichten und den Zugriff im Tunnel auf das Nötige begrenzen.
- **Prerequisites:** Kapitel 5, 7, 10 und 11.
- **Length:** about 2,700 words

## Opening scene
In a snowstorm everybody must work from home. The service provider forwards remote
desktop to three computers. The story plays before chapter 9.

## Outline and content
- 12.1 Der bequeme Fernzugang
- 12.2 Was ein VPN ist und was nicht
  - Zwei Arten
    Remote access against site-to-site.
  - Zwei Techniken
    WireGuard against IPsec.
- 12.3 WireGuard: die Idee
- 12.4 Fernzugang einrichten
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
- 12.5 Alles durch den Tunnel oder nur das Nötige?
- 12.6 Der zweite Faktor
- 12.7 Standorte koppeln
  - Mit WireGuard
  - Mit IPsec und iked
  - Wie viel Vertrauen?
    How much trust a branch gets.
- 12.8 Betrieb
  One key per device, lost devices, clearing up.
  - Wenn der Tunnel steht, aber Seiten hängen
    MTU.
- 12.9 Clients für Linux, Windows und macOS
- 12.10 Übung: Der begrenzte Tunnel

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
against the clock. Part D explains it to the boss.

- Teil A: Aufbauen (60 Minuten)
- Teil B: Mitschneiden (15 Minuten)
- Teil C: Der Ernstfall (15 Minuten)
- Teil D: Nachdenken (10 Minuten)

## Take care
Only the remote access can be tested in the lab. Say that the site-to-site examples,
WireGuard and IPsec, were checked for syntax only.

## New terms
VPN (virtual private network), Tunnel (tunnel), WireGuard, IPsec (Internet Protocol
Security), IKEv2 (Internet Key Exchange version 2), Fernzugang (remote access),
Standortkopplung (site-to-site VPN), Geteilter Tunnel (split tunneling),
Mehr-Faktor-Authentisierung (multi-factor authentication).

## Sources
- OpenBSD-Handbuchseite wg(4), <https://man.openbsd.org/wg.4>
- OpenBSD-Handbuchseite ifconfig(8), Abschnitt WireGuard, <https://man.openbsd.org/ifconfig.8>
- OpenBSD FAQ, Teil 17: Virtual Private Networks, <https://www.openbsd.org/faq/faq17.html>
- WireGuard: Quick Start, <https://www.wireguard.com/quickstart/>
- WireGuard: Installation, <https://www.wireguard.com/install/>
