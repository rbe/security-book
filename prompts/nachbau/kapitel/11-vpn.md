> **Status:** drawn from the finished chapter on 2026-12-23. It was not used for the
> first edition.

# Chapter 11: VPN einrichten und betreiben

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/11-vpn/content/11-vpn.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du einen Fernzugang
  und eine Standortkopplung einrichten und den Zugriff im Tunnel auf das Nötige
  begrenzen.
- **Prerequisites (as printed):** Kapitel 5, 6, 9 und 10.
- **Length in the first edition:** about 2,700 words

## Opening scene
In a snowstorm everybody must work from home. The service provider forwards remote
desktop to three computers. The story plays before chapter 8.

## What the chapter must cover
- What a VPN protects and what not; remote access against site-to-site; WireGuard
  against IPsec.
- WireGuard remote access in six steps, laptop on the guest network: extend the
  matrix (rules 7 and 8), keys and `wg0` on `fw`, the client file, the peer, the pf
  rules, three proofs.
- `AllowedIPs` contains the LAN although it stays blocked, so that the third proof
  really goes through the tunnel.
- Everything through the tunnel or only what is needed; the second factor.
- Connecting sites with WireGuard and with `iked`; how much trust a branch gets.
- Operation: one key per device, lost devices, clearing up, MTU. Clients for the other
  systems.

## Outline
- 11.1 Der bequeme Fernzugang
- 11.2 Was ein VPN ist und was nicht
  - Zwei Arten
  - Zwei Techniken
- 11.3 WireGuard: die Idee
- 11.4 Fernzugang einrichten
  - Schritt 1: Plan ergänzen
  - Schritt 2: Schlüssel und Schnittstelle auf `fw`
  - Schritt 3: Schlüssel und Datei auf dem Laptop
  - Schritt 4: Den Laptop auf `fw` bekannt machen
  - Schritt 5: Regeln
  - Schritt 6: Verbinden und nachweisen
- 11.5 Alles durch den Tunnel oder nur das Nötige?
- 11.6 Der zweite Faktor
- 11.7 Standorte koppeln
  - Mit WireGuard
  - Mit IPsec und iked
  - Wie viel Vertrauen?
- 11.8 Betrieb
  - Wenn der Tunnel steht, aber Seiten hängen
- 11.9 Clients für Linux, Windows und macOS
- 11.10 Übung: Der begrenzte Tunnel
- 11.11 Zusammenfassung

## Figures
- `tunnel.svg` (Abbildung 11.1): Verschlüsselte Strecke zwischen Laptop und
  Firewall, danach unverschlüsselt im internen Netz. Caption: „Der Tunnel
  schützt die Strecke zwischen seinen beiden Enden. Dahinter gelten wieder die
  normalen Regeln.“
- `vpn-arten.svg` (Abbildung 11.2): Fernzugang für einzelne Geräte und
  Standortkopplung zwischen zwei Netzen. Caption: „Beim Fernzugang verbinden
  sich Geräte, bei der Standortkopplung Netze.“

## Exercise
Build the tunnel, capture it inside and outside, lock out a stolen laptop
against the clock, explain it to the boss.

Parts as printed: Teil A: Aufbauen (60 Minuten); Teil B: Mitschneiden (15 Minuten); Teil C: Der Ernstfall (15 Minuten); Teil D: Nachdenken (10 Minuten).

## Take care
Only the remote access can be tested in the lab. Say that the site-to-site examples were checked for syntax only.

## New terms
VPN (virtual private network), Tunnel (tunnel), WireGuard (WireGuard), IPsec
(Internet Protocol Security), IKEv2 (Internet Key Exchange version 2),
Fernzugang (remote access), Standortkopplung (site-to-site VPN), Geteilter
Tunnel (split tunneling), Mehr-Faktor-Authentisierung (multi-factor
authentication).

## Sources of the first edition
Open each one again and check whether there is a newer version.

- OpenBSD-Handbuchseite wg(4), <https://man.openbsd.org/wg.4>
- OpenBSD-Handbuchseite ifconfig(8), Abschnitt WireGuard, <https://man.openbsd.org/ifconfig.8>
- OpenBSD FAQ, Teil 17: Virtual Private Networks, <https://www.openbsd.org/faq/faq17.html>
- WireGuard: Quick Start, <https://www.wireguard.com/quickstart/>
- WireGuard: Installation, <https://www.wireguard.com/install/>
