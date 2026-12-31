# VPN einrichten und betreiben

**Lernziel:** Nach diesem Kapitel kannst du einen Fernzugang und eine Standortkopplung einrichten und den Zugriff im Tunnel auf das Nötige begrenzen.

**Voraussetzungen:** Kapitel @keys-and-certificates, @traffic-analysis, @setting-up-pf und @running-pf.

> **Zum Stand:** Die Befehle folgen den Handbuchseiten für OpenBSD 8.0 [1, 2] und der FAQ zu VPN [3]. Die Regeln für den Tunnel gelten für pf auf **OpenBSD**. Der Tunnel wurde zwischen OpenBSD 8.0 und einem Linux-Client aufgebaut und mit nmap geprüft. Die Verbindung zweier Standorte und das Beispiel für `iked` wurden nur auf gültige Konfiguration geprüft, nicht mit einer echten Gegenstelle. Die Wartungszone lief auf OpenBSD 8.0 zwischen nachgebildeten Netzen in einer einzigen Maschine. Die Kästen mit nftables liefen auf Debian 13 mit nftables 1.1.3 zwischen nachgebildeten Netzen. An der Stelle des Tunnels stand dabei eine gewöhnliche Verbindung mit dem Namen `wg0`.

## Der bequeme Fernzugang {#the-convenient-remote-access}

Die Geschichte spielt vor Kapitel @planning-firewalls, als noch der Dienstleister die Firewall betreute. Während eines Schneesturms muss im Planungsbüro plötzlich jeder von zu Hause arbeiten. Der Dienstleister hilft am Telefon: Er öffnet auf der Firewall den Port für die Fernsteuerung von Windows (Remote Desktop, RDP) und leitet ihn auf drei Arbeitsplätze weiter. Zehn Minuten, alles läuft, alle sind dankbar.

Der Schnee schmilzt, die Weiterleitung bleibt. Jeder im Internet kann nun Passwörter an diesen drei Rechnern ausprobieren, Tag und Nacht. Im Protokoll stehen nach einer Woche vierzigtausend Fehlversuche. Zum Glück sieht Jonas irgendwann nach.

Ein VPN wäre in derselben Zeit eingerichtet gewesen. Es stellt eine einzige, gut geprüfte Tür vor alle anderen.

## Was ein VPN ist und was nicht {#what-a-vpn-is-and-what-it-is-not}

Ein **VPN** (virtual private network) verbindet Geräte über ein fremdes Netz so, als hingen sie an einem gemeinsamen Kabel. Die Pakete werden verschlüsselt und in andere Pakete verpackt. Diese verpackte Strecke heißt **Tunnel** (tunnel).

![Verschlüsselte Strecke zwischen Laptop und Firewall, danach unverschlüsselt im internen Netz](../images/tunnel.de.svg)

*Abbildung: Der Tunnel schützt die Strecke zwischen seinen beiden Enden. Dahinter gelten wieder die normalen Regeln.*

| Ein VPN schützt vor | Ein VPN schützt nicht vor |
|---|---|
| Mitlesen im Hotel-WLAN oder beim Anbieter | Schadsoftware auf dem Laptop |
| Veränderung unterwegs | Fehlern im internen Netz |
| Öffentlich erreichbaren internen Diensten | Gestohlenen Geräten und Zugangsdaten |
| | Neugier des VPN-Betreibers selbst |

Die letzte Zeile betrifft kommerzielle Angebote, die mit „anonymem Surfen“ werben. Sie verschieben das Vertrauen nur vom Internetanbieter zum VPN-Anbieter. In diesem Kapitel betreibst du beide Enden selbst.

Am gefährlichsten ist der Satz: „Wer im VPN ist, ist drin.“ Ein VPN beantwortet die Frage, *wer* anklopft. Was diese Person dann darf, regelt weiterhin die Firewall. Wie teuer es wird, das zu vergessen, zeigt die Fallstudie in Kapitel @university-network.

### Zwei Arten

![Fernzugang für einzelne Geräte und Standortkopplung zwischen zwei Netzen](../images/vpn-types.de.svg)

*Abbildung: Beim Fernzugang verbinden sich Geräte, bei der Standortkopplung Netze.*

- **Fernzugang** (remote access): Ein einzelnes Gerät von unterwegs verbindet sich mit dem Netz.
- **Standortkopplung** (site-to-site VPN): Zwei Router verbinden dauerhaft zwei Netze. Die Rechner dahinter merken davon nichts.

### Zwei Techniken

| | **WireGuard** | **IPsec** mit **IKEv2** |
|---|---|---|
| Aufbau | Sehr klein, wenige Einstellungen | Umfangreicher Standard mit vielen Varianten |
| Anmeldung | Schlüsselpaar je Gerät | Schlüssel, Zertifikate oder Benutzername |
| Clients | Linux, Windows, macOS, Mobilgeräte über eine eigene App | In vielen Betriebssystemen eingebaut |
| Geräte anderer Hersteller | Zunehmend | Fast alle |
| Auf OpenBSD | `wg(4)`, Teil des Systems | `iked(8)`, Teil des Systems |
| Stärke | Einfach zu verstehen, daher schwer falsch zu machen | Passt sich an fast jede Gegenstelle an |

IPsec steht für Internet Protocol Security, IKEv2 für Internet Key Exchange version 2. Über IKEv2 weisen sich beide Seiten aus und handeln die Schlüssel aus, IPsec verschlüsselt danach die Pakete.

Faustregel: WireGuard, wenn du beide Enden bestimmst. IPsec, wenn die Gegenseite ein fremdes Gerät oder eine Vorgabe mitbringt.

## WireGuard: die Idee {#wireguard-the-idea}

WireGuard kennt keine Benutzernamen und keine Einwahl. Jedes Gerät hat ein Schlüsselpaar wie bei SSH. Beide Seiten tragen den öffentlichen Schlüssel der anderen ein und dazu, welche Adressen im Tunnel zu diesem Schlüssel gehören.

Diese Liste heißt **AllowedIPs**, auf OpenBSD `wgaip`. Sie hat zwei Aufgaben:

- **Beim Senden** ist sie ein Wegweiser: Pakete an diese Adressen gehen an diesen Schlüssel.
- **Beim Empfangen** ist sie eine Kontrolle: Von diesem Schlüssel werden nur Pakete mit diesen Absenderadressen angenommen.

Trägst du auf der Firewall für einen Laptop genau eine Adresse ein, kann er sich im Tunnel nicht als jemand anderes ausgeben. Deine pf-Regeln dürfen sich dann auf die Adresse verlassen.

WireGuard antwortet außerdem nur auf Pakete, die mit einem bekannten Schlüssel erzeugt wurden. Ein Scan bekommt keine Antwort und kann nicht unterscheiden, ob dort ein VPN läuft oder nichts.

## Fernzugang einrichten {#setting-up-remote-access}

Im Labor spielt `guest` den Laptop in einem fremden Netz. Das passt gut, denn vom Gastnetz aus ist nach Kapitel @setting-up-pf fast alles gesperrt. Der Tunnel bekommt ein eigenes Netz, `10.10.40.0/24`.

### Schritt 1: Plan ergänzen

Wie immer zuerst die Matrix. Neu ist die Zone *Fernzugang*:

| von ↓ / nach → | Firewall | LAN | Gastnetz | DMZ |
|---|---|---|---|---|
| **Gastnetz** | Ping (2), WireGuard, UDP 51820 (7) | – | entfällt | Anwendung (5) |
| **Fernzugang** | Ping (2) | – | – | SSH zu `web` (8) |

### Schritt 2: Schlüssel und Schnittstelle auf `fw`

Der private Schlüssel ist eine zufällige Folge von 32 Bytes:

```console {on="fw, OpenBSD 8.0, WireGuard"}
# umask 077
# openssl rand -base64 32
```

Lege damit die Datei `/etc/hostname.wg0` an:

```text {on="fw, OpenBSD 8.0, WireGuard" file="/etc/hostname.wg0"}
wgkey PRIVATE_KEY_FW
wgport 51820
inet 10.10.40.1 255.255.255.0
```

Schalte die Schnittstelle ein und lies den öffentlichen Schlüssel ab:

```console {on="fw, OpenBSD 8.0, WireGuard"}
# chmod 640 /etc/hostname.wg0
# sh /etc/netstart wg0
# ifconfig wg0 | grep wgpubkey
```

### Schritt 3: Schlüssel und Datei auf dem Laptop

Auf `guest`. Das Paket `wireguard-tools` ist aus der Vorlage schon vorhanden:

```console {on="guest, Debian 13, WireGuard"}
# umask 077
# wg genkey | tee /etc/wireguard/private | wg pubkey
```

Ausgegeben wird der *öffentliche* Schlüssel. Der private bleibt in der Datei. Lege nun `/etc/wireguard/office.conf` an:

```text {on="guest, Debian 13, WireGuard" file="/etc/wireguard/office.conf"}
[Interface]
PrivateKey = PRIVATE_KEY_LAPTOP
Address = 10.10.40.2/32

[Peer]
PublicKey = PUBLIC_KEY_FW
Endpoint = 10.10.20.1:51820
AllowedIPs = 10.10.10.0/24, 10.10.30.0/24
PersistentKeepalive = 25
```

`AllowedIPs` bestimmt hier, welche Ziele durch den Tunnel gehen. Alles andere nimmt den gewöhnlichen Weg. Das LAN steht mit in der Liste, obwohl es gesperrt bleibt. Nur so läuft der dritte Nachweis in Schritt 6 wirklich durch den Tunnel. `PersistentKeepalive` schickt alle 25 Sekunden ein kleines Paket. Das hält die Verbindung offen, wenn der Laptop hinter einem Router mit Adressübersetzung sitzt [4].

### Schritt 4: Den Laptop auf `fw` bekannt machen

Ergänze `/etc/hostname.wg0` um eine Zeile vor `inet`:

```text {on="fw, OpenBSD 8.0, WireGuard"}
wgpeer PUBLIC_KEY_LAPTOP wgaip 10.10.40.2/32 wgdescr "jonas-laptop"
```

Die Beschreibung am Ende hilft dir, wenn du in zwei Jahren wissen willst, wem dieser Schlüssel gehört. Lade die Schnittstelle neu mit `sh /etc/netstart wg0`.

### Schritt 5: Regeln

In `/etc/pf.conf`, bei den übrigen Regeln:

```text {on="fw, OpenBSD 8.0, pf"}
remote = "10.10.40.0/24"

# --- Remote access ---
pass in on $guest inet proto udp to ($guest) port 51820    # (7)
pass in on wg0 inet proto tcp from $remote to $web port 22 # (8)
```

Auf einer echten Firewall steht in Regel 7 statt `$guest` die äußere Schnittstelle, also `egress`. Prüfen, laden mit Rettungsleine, wie in Kapitel @setting-up-pf.

> **Dasselbe mit nftables: der Tunnel.** WireGuard gibt es für beide Systeme. Unter Linux steht die Konfiguration von `fw` in `/etc/wireguard/wg0.conf`, aufgebaut wie die des Laptops. Die Regeln:
>
> ```text {on="Debian 13, nftables"}
>     # input
>     # (7)
>     iifname $guest udp dport 51820 accept
> ```
>
> ```text {on="Debian 13, nftables"}
>     # forward
>     # (8)
>     iifname "wg0" ip saddr 10.10.40.0/24 ip daddr $web tcp dport 22 accept
> ```

Widerstehe der Versuchung, `set skip on wg0` zu schreiben. Das findet man in vielen Anleitungen. Es nimmt den Tunnel von *allen* Regeln aus und macht aus dem Fernzugang einen Generalschlüssel.

### Schritt 6: Verbinden und nachweisen

```console {on="guest, Debian 13, WireGuard"}
# wg-quick up office
# wg show
```

Die Zeile *latest handshake* zeigt, ob beide Seiten einander erkannt haben. Fehlt sie, ist fast immer ein Schlüssel vertauscht oder Port 51820 gesperrt. Führe dann die Nachweise auf `guest`:

| Versuch durch den Tunnel | Erwartung | Regel |
|---|---|---|
| `nmap -Pn -p 22 10.10.30.10` | open | 8 |
| `nmap -Pn -p 3000 10.10.30.10` | filtered | keine |
| `nmap -Pn -p 22 10.10.10.10` | filtered | keine |

Beim zweiten Versuch lohnt es sich nachzudenken. Aus dem Gastnetz *ohne* Tunnel ist Port 3000 offen (Regel 5), *mit* Tunnel gesperrt. Die Absenderadresse ist jetzt eine andere, also gilt eine andere Zeile der Matrix.

Schneide zum Schluss mit, was ein Lauscher im Gastnetz sieht: `tcpdump -ni ens18` zeigt nur noch UDP-Pakete an Port 51820.

## Alles durch den Tunnel oder nur das Nötige? {#everything-through-the-tunnel-or-only-what-is-needed}

Beim **geteilten Tunnel** (split tunneling) geht nur der Verkehr zum Büro durch das VPN, alles andere direkt ins Internet. Das Gegenteil erreichst du mit `AllowedIPs = 0.0.0.0/0, ::/0`.

| | Geteilt | Alles |
|---|---|---|
| Belastung der Büroleitung | gering | hoch |
| Schutz im fremden WLAN | nur für Bürodienste | für alles |
| Private Nutzung | läuft nicht über das Büro | läuft über das Büro, heikel beim Datenschutz |
| Überwachung | Lücken | vollständig |

Für ein kleines Büro ist die geteilte Fassung meist angemessen. Vergiss IPv6 nicht: Wer nur `0.0.0.0/0` einträgt, schickt den IPv6-Verkehr weiterhin am Tunnel vorbei.

Ein Sonderfall ist **DNS**. Fragt der Laptop weiter den Namensserver des Hotels, erfährt dieser alle internen Namen, die du aufrufst, und kann sie nicht einmal auflösen. Trage mit `DNS = 10.10.40.1` im Abschnitt `[Interface]` den Namensserver des Büros ein und erlaube Port 53 aus dem Tunnel zur Firewall.

## Der zweite Faktor {#the-second-factor}

WireGuard erkennt ein *Gerät*, keinen *Menschen*. Wer den Laptop oder die Schlüsseldatei stiehlt, ist im VPN. **Mehr-Faktor-Authentisierung** (multi-factor authentication) verlangt zusätzlich etwas anderes, etwa einen Code vom Telefon oder einen Sicherheitsschlüssel wie den YubiKey (Abschnitt @yubikey-keys-you-can-touch). WireGuard selbst kennt so etwas nicht. Du hast drei Möglichkeiten:

1. **Dahinter prüfen.** Der Tunnel führt nur zu Diensten, die selbst einen zweiten Faktor verlangen. Für kleine Netze ist das oft die einfachste Lösung.
2. **Dazwischen prüfen.** Nach dem Verbinden erlaubt die Firewall zunächst nur die Anmeldung, zum Beispiel mit `authpf` aus Kapitel @running-pf. Erst danach öffnen sich weitere Wege.
3. **Davor prüfen.** VPN-Lösungen, die eine Anmeldung mit zweitem Faktor eingebaut haben, etwa auf der Grundlage von IPsec oder TLS.

Hängt an deinem VPN mehr als eine Handvoll vertrauter Personen, ist der zweite Faktor keine Kür mehr.

## Standorte koppeln {#connecting-sites}

Das Büro eröffnet eine Zweigstelle mit dem Netz `10.20.10.0/24`.

### Mit WireGuard

Beide Firewalls tragen einander als `wgpeer` ein. Bei `wgaip` steht jetzt nicht eine einzelne Adresse, sondern das ganze Netz der Gegenseite samt ihrer Tunneladresse:

```text {on="fw, OpenBSD 8.0, WireGuard"}
wgpeer PUBLIC_KEY_BRANCH wgendpoint 198.51.100.7 51820 wgaip 10.10.41.2/32 wgaip 10.20.10.0/24 wgdescr "branch"
!route add -inet 10.20.10.0/24 10.10.41.2
```

Die zweite Zeile legt beim Einschalten die Route an. In die andere Richtung gilt dasselbe spiegelbildlich.

### Mit IPsec und iked

Ist die Gegenseite ein fremdes Gerät, führt oft kein Weg an IPsec vorbei. OpenBSD bringt dafür `iked` mit. Die beiden Seiten tauschen ihre öffentlichen Schlüssel aus, `iked` legt sie unter `/etc/iked/pubkeys/` ab. Die Konfiguration in `/etc/iked.conf` ist kurz:

```text {on="fw, OpenBSD 8.0, iked" file="/etc/iked.conf"}
ikev2 "branch" active esp \
        from 10.10.10.0/24 to 10.20.10.0/24 \
        peer 198.51.100.7 \
        srcid office.example.org
```

Prüfe die Datei, starte den Dienst und sieh dir die Verbindung an:

```console {on="fw, OpenBSD 8.0, iked"}
# iked -n
# rcctl enable iked
# rcctl start iked
# ipsecctl -sa
```

`iked -n` prüft nur die Datei. `ipsecctl -sa` zeigt, ob die Verbindung besteht. Bleibt sie aus, startest du den Dienst mit `iked -dv` im Vordergrund und liest mit. In pf brauchst du auf beiden Seiten UDP 500 und 4500 sowie das Protokoll ESP (Encapsulating Security Payload), in dem die verschlüsselten Pakete stecken. Den entschlüsselten Verkehr filterst du an der Schnittstelle `enc0`.

### Wie viel Vertrauen?

Technisch verschmelzen die Netze. Organisatorisch solltest du sie weiter als getrennte Zonen behandeln. Die Zweigstelle bekommt eine eigene Zeile in der Matrix. Wird dort eingebrochen, steht der Einbrecher sonst sofort auch im Hauptbüro.

## Betrieb {#operation}

**Ein Schlüssel je Gerät,** nie geteilt, mit Beschreibung. Führe eine Liste:

| Beschreibung | Person | Tunneladresse | Ausgegeben | Zuletzt gesehen |
|---|---|---|---|---|
| jonas-laptop | Jonas | 10.10.40.2 | 22.12.2026 | heute |

**Verlorene Geräte sperren.** Das geht sofort und ohne die anderen zu stören:

```console {on="fw, OpenBSD 8.0, WireGuard"}
# ifconfig wg0 -wgpeer PUBLIC_KEY_LAPTOP
```

Entferne danach auch die Zeile aus `/etc/hostname.wg0`, sonst ist der Schlüssel nach dem nächsten Neustart wieder gültig. Übe diesen Ablauf, bevor du ihn brauchst.

**Aufräumen.** Sieh dir mit `ifconfig wg0` die letzten Verbindungen an. Wer sich ein halbes Jahr nicht gemeldet hat, braucht den Zugang vermutlich nicht.

**Protokollieren.** Schreibe Regel 7 und 8 mit `log`, damit du später sagen kannst, wann sich wer verbunden hat. Sichere diese Protokolle außerhalb der Firewall.

**Die alte Tür schließen.** Der häufigste Fehler beim Einrichten eines VPN ist, die Portweiterleitungen stehen zu lassen, die es ersetzen soll. Prüfe von außen mit nmap.

### Wenn der Tunnel steht, aber Seiten hängen

Kleine Anfragen gehen, große Dateien oder manche Websites bleiben stehen. Meist passen die Pakete nicht mehr, weil die Verpackung Platz braucht. Die größte erlaubte Paketgröße heißt MTU (maximum transmission unit). Abhilfe schafft eine Begrenzung in pf. `max-mss` gilt für den Inhalt eines TCP-Segments (maximum segment size):

```text {on="fw, OpenBSD 8.0, pf"}
match on wg0 scrub (max-mss 1360)
```

> **Dasselbe mit nftables: hängende Seiten.** Diese Zeile steht in `forward` als erste, noch vor `ct state`:
>
> ```text {on="Debian 13, nftables"}
>     oifname "wg0" tcp flags syn tcp option maxseg size set 1360
> ```

## Ein Zugang, der nur auf Zuruf offen ist {#an-access-that-opens-only-on-call}

Die Firma, die `web` betreut, braucht zweimal im Jahr einen Zugang. Den Rest der Zeit soll er zu sein. Dafür bekommt sie eine eigene **Wartungszone** (maintenance zone) im Tunnel, `10.10.41.0/24`, und die Regeln dazu liegen in einem Anker, der im Alltag leer ist (Abschnitt @tidying-anchors).

In `/etc/hostname.wg0` kommen eine zweite Adresse und der Schlüssel des Technikers hinzu:

```text {on="fw, OpenBSD 8.0, WireGuard"}
inet alias 10.10.41.1 255.255.255.0
wgpeer PUBLIC_KEY_TECHNICIAN wgaip 10.10.41.2/32
```

In `/etc/pf.conf` steht hinter Regel 8 nur der leere Platz:

```text {on="fw, OpenBSD 8.0, pf"}
maintenance = "10.10.41.0/24"
anchor "maintenance" in on wg0 from $maintenance                         # (15)
```

Die eigentliche Regel wartet in `/etc/pf.maintenance`:

```text {on="fw, OpenBSD 8.0, pf" file="/etc/pf.maintenance"}
pass in log on wg0 inet proto tcp from 10.10.41.2 to 10.10.30.10 port 22
```

Der Techniker ruft an, du rufst zurück und öffnest für zwei Stunden. Den Schluss planst du gleich mit, bevor du öffnest:

```console {on="fw, OpenBSD 8.0, pf"}
# echo 'pfctl -a maintenance -F rules; pfctl -k 10.10.41.2' | at now + 2 hours
# pfctl -a maintenance -f /etc/pf.maintenance
```

Ist er früher fertig, schließt du von Hand:

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -a maintenance -F rules
# pfctl -k 10.10.41.2
```

> **Dasselbe mit nftables: die Wartungstür.** In `forward` steht `iifname "wg0" ip saddr 10.10.41.0/24 jump maintenance`, und die Kette `maintenance` ist leer. Öffnen und schließen:
>
> ```console {on="Debian 13, nftables"}
> # nft add rule inet fw maintenance ip saddr 10.10.41.2 ip daddr 10.10.30.10 tcp dport 22 accept
> # nft flush chain inet fw maintenance
> # conntrack -D -s 10.10.41.2
> ```

Die Verbindung eigens zu beenden, ist nötig. In unserem Test auf OpenBSD 8.0 kam nach der ersten keine *neue* Verbindung mehr zustande, die offene Sitzung lief aber weiter. Erst `pfctl -k` beendete sie. `pfctl -a maintenance -sr` zeigt jederzeit, ob die Tür offen steht. Was der Techniker *auf* `web` getan hat, steht nicht im Protokoll von pf. Dafür brauchst du sein eigenes Konto dort.

## Clients für Linux, Windows und macOS {#clients-for-linux-windows-and-macos}

Unter Linux genügt die Datei aus Schritt 3 mit `wg-quick`. Für einen dauerhaften Tunnel gibt es `systemctl enable --now wg-quick@office`. Für Windows, macOS, iOS und Android bietet das WireGuard-Projekt eigene Apps an, die dieselbe Datei einlesen [5]. Auf dem Telefon geht es noch einfacher: Dort kannst du die Konfiguration als QR-Code abfotografieren.

Erzeuge die Schlüssel am besten auf dem Gerät selbst und lass dir nur den *öffentlichen* schicken. Verschickst du fertige Konfigurationsdateien, reist der private Schlüssel mit, oft durch ein ungeschütztes Postfach.

## Übung: Der begrenzte Tunnel

**Teil A: Aufbauen (60 Minuten).** Richte den Fernzugang nach Abschnitt @setting-up-remote-access ein und führe alle drei Nachweise.

**Teil B: Mitschneiden (15 Minuten).** Baue durch den Tunnel eine SSH-Verbindung zu `web` auf. Schneide gleichzeitig auf `fw` an `vio1` und an `wg0` mit. Erkläre den Unterschied.

**Teil C: Der Ernstfall (15 Minuten).** Der Laptop ist gestohlen. Stoppe die Zeit, bis der Zugang nachweislich gesperrt ist. Wie weist du es nach? Lade die Schnittstelle danach neu und prüfe noch einmal.

**Teil D: Auf Zuruf (45 Minuten).** `guest` spielt den Techniker. Richte die Wartungszone ein, mit einem zweiten Schlüsselpaar und der Adresse `10.10.41.2`. Miss Port 22 auf `web` dreimal: vor dem Öffnen, danach und nach dem Schließen. Halte beim Schließen eine Sitzung offen und beobachte sie nach jeder der beiden Zeilen.

**Teil E: Nachdenken (10 Minuten).** Die Chefin möchte vom Tunnel aus „einfach alles wie im Büro“. Schreibe zwei Sätze, die ihr erklären, warum du nur bestimmte Dienste freigibst.

<details>
<summary>Lösungshinweise</summary>

**Teil B:** An `vio1` siehst du nur verschlüsselte UDP-Pakete zwischen `10.10.20.10` und `10.10.20.1`. An `wg0` erscheint die eigentliche SSH-Verbindung von `10.10.40.2` zu `10.10.30.10`. Der Tunnel endet auf der Firewall, deshalb kann pf dort filtern.

**Teil C:** Nachweis ist, dass die SSH-Verbindung durch den Tunnel nicht mehr zustande kommt, *und* als Gegenprobe, dass ein anderes eingetragenes Gerät weiterhin funktioniert. Ist nach dem Neuladen der Zugang wieder da, hast du den Eintrag in der Datei vergessen.

**Teil D:** Erwartet sind filtered, open, filtered. Die offene Sitzung überlebt `-F rules` und endet mit `-k`: Sie reagiert nicht mehr. Ist Port 22 schon vor dem Öffnen offen, stammt die Verbindung aus `10.10.40.0/24` und passt auf Regel 8. Prüfe dann die Adresse im Tunnel.

**Teil E:** Zum Beispiel: „Dein Laptop reist und kann verloren gehen oder sich etwas einfangen. Wer ihn dann benutzt, soll nur an bestimmte Dienste kommen und nicht an unser ganzes Büro.“

</details>

### So prüfst du deine Lösung

- Alle drei Nachweise stimmen, auch die beiden gesperrten.
- In `pf.conf` kommt kein `skip on wg0` vor.
- Das Sperren eines Geräts dauert unter fünf Minuten und übersteht einen Neustart.

## Zusammenfassung

- Ein VPN schützt eine Strecke. Was am Ende erlaubt ist, regelt die Firewall.
- Fernzugang verbindet Geräte, Standortkopplung verbindet Netze.
- Bei WireGuard ist ein Schlüsselpaar je Gerät die ganze Anmeldung. AllowedIPs ist Wegweiser und Kontrolle zugleich.
- Der Tunnel bekommt eine eigene Zeile in der Regelmatrix.
- Ein Gerät ist kein Mensch: Für mehr als eine kleine Gruppe gehört ein zweiter Faktor dazu.
- Das Sperren eines verlorenen Geräts muss geübt sein.
- Ein Dienstleister bekommt eine eigene Zone, die nur auf Zuruf offen ist.

### Kontrollfragen

1. Jemand schlägt vor, den Fernzugang an Port 443 statt 51820 zu legen, „damit man ihn nicht findet“. Was hältst du davon?
2. Der Tunnel steht, der Handshake ist frisch, aber `web` ist nicht erreichbar. Wo suchst du zuerst?
3. Warum trägst du auf der Firewall für einen Laptop `/32` und nicht `/24` ein?
4. Ein Mitarbeiter richtet sich auf dem privaten Rechner dieselbe Konfigurationsdatei ein. Was ist das Problem?

<details>
<summary>Antworten</summary>

1. Als Schutz bringt es nichts, denn WireGuard antwortet Unbekannten ohnehin nicht. Es kann aber praktisch sein, wenn fremde Netze ungewöhnliche Ports sperren.
2. Im pflog. Der Tunnel funktioniert, also liegt es sehr wahrscheinlich an einer Regel auf `wg0` oder an `AllowedIPs` auf dem Laptop.
3. Damit das Gerät nur seine eigene Tunneladresse benutzen und sich nicht als ein anderes ausgeben kann.
4. Zwei Geräte teilen sich einen Schlüssel. Sie stören sich gegenseitig, und ein Verlust lässt sich nicht einzeln sperren. Außerdem hat ein nicht verwalteter Rechner jetzt Zugang.

</details>

### Neue Begriffe

VPN, Tunnel, WireGuard, IPsec, IKEv2, Fernzugang, Standortkopplung, Geteilter Tunnel, Mehr-Faktor-Authentisierung, Wartungszone. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Der Weg von draußen ist gesichert. Kapitel @university-network setzt Zonen, pf, VPN, WLAN und Host-Firewalls zu einem großen Ganzen zusammen, an einem Ort, der es niemandem leicht macht: einer Hochschule.

## Quellen {-}

1. OpenBSD-Handbuchseite wg(4), <https://man.openbsd.org/wg.4>
2. OpenBSD-Handbuchseite ifconfig(8), Abschnitt WireGuard, <https://man.openbsd.org/ifconfig.8>
3. OpenBSD FAQ, Teil 17: Virtual Private Networks, <https://www.openbsd.org/faq/faq17.html>
4. WireGuard: Quick Start, <https://www.wireguard.com/quickstart/>
5. WireGuard: Installation, <https://www.wireguard.com/install/>

<!-- translated from 4a190bd0c01300d4590a6a95fd02ec2c04f85196 -->
