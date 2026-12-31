# pf betreiben

**Lernziel:** Nach diesem Kapitel kannst du Regeln im laufenden Betrieb ändern, Fehler anhand der Protokolle finden und den alten Stand wiederherstellen.

**Voraussetzungen:** Kapitel @traffic-analysis, @nmap und @setting-up-pf. Das Regelwerk aus Kapitel @setting-up-pf läuft auf `fw`.

> **Zum Stand:** Befehle und Syntax folgen dem PF User’s Guide und den Handbuchseiten für OpenBSD 8.0. Alle Beispiele gelten für pf auf **OpenBSD**. Protokoll, Tabellen, Verbindungsgrenze, Fehlersuche und das Firewall-Paar wurden auf OpenBSD 8.0 in virtuellen Maschinen durchgespielt, `authpf` und die Systemaktualisierung nicht. Die Kästen mit nftables liefen auf Debian 13 mit nftables 1.1.3 zwischen nachgebildeten Netzen. `keepalived` und `conntrackd` sind nicht ausprobiert.

## „Seit gestern geht nichts mehr“ {#nothing-has-worked-since-yesterday}

Freitag, 16 Uhr. Die Kollegin mit den Lageplänen erreicht den Kartendienst nicht mehr. „Seit gestern“, sagt sie. Gestern hat Jonas eine Regel geändert. Oder war das vorgestern? Und was genau stand vorher da?

Eine Firewall einzurichten, dauert einen Tag. Betrieben wird sie zehn Jahre. In dieser Zeit entscheidet sich, ob das Regelwerk ein Plan bleibt oder zu den 140 Regeln aus Kapitel @planning-firewalls verkommt. Dafür brauchst du drei Fähigkeiten: sehen, was geschieht, nachvollziehbar ändern und schnell zurückkönnen.

## Sehen: das Protokoll von pf {#seeing-the-log-of-pf}

Regeln mit dem Wort `log` zeichnen auf. In unserem Regelwerk ist das vor allem `block log all`. pf schickt eine Kopie der Kopfdaten an die Schnittstelle `pflog0`. Der Dienst `pflogd` schreibt sie nach `/var/log/pflog` [1, 2].

Die Datei ist nicht als Text lesbar. Du benutzt dafür ein Werkzeug, das du schon kennst:

```console {on="fw, OpenBSD 8.0, pf"}
# tcpdump -n -e -ttt -i pflog0
# tcpdump -n -e -ttt -r /var/log/pflog
```

Der erste Befehl zeigt live, was gerade geschieht, der zweite liest die gespeicherte Datei. Eine Zeile sieht sinngemäß so aus:

```text {on="fw, OpenBSD 8.0, pf"}
Dec 22 15:06:20.891268 rule 0/(match) block in on vio1: 10.10.20.10.42392 > 10.10.10.10.22: S ...
```

| Teil | Bedeutung |
|---|---|
| `rule 0/(match)` | Regel Nummer 0 hat entschieden |
| `block in on vio1` | Gesperrt, beim Eingang, an der Schnittstelle zum Gastnetz |
| `10.10.20.10.42392 > 10.10.10.10.22` | `guest` wollte zu `admin`, Port 22 |

Welche Regel die Nummer 0 trägt, verrät `pfctl -vvsr`. Die Zahl hinter dem `@` ist die Nummer. Sie gilt nur für das aktuell geladene Regelwerk und verschiebt sich, wenn du Zeilen einfügst.

### Das Protokoll filtern

Zu den Filtern aus Kapitel @traffic-analysis kommen einige besondere hinzu:

```console {on="fw, OpenBSD 8.0, pf"}
# tcpdump -n -e -ttt -i pflog0 action block and on vio1
# tcpdump -n -e -ttt -r /var/log/pflog host 10.10.20.10 and port 22
```

> **Dasselbe mit nftables: das Protokoll.** Die Zeilen mit `log prefix` landen im Protokoll des Kernels:
>
> ```console {on="Debian 13, nftables"}
> # journalctl -k -f -g 'blocked: '
> # journalctl -k --since today -g 'SRC=10.10.20.10.*DPT=22 '
> ```
>
> Auf Alpine steht dasselbe in `/var/log/messages`. Eine Regelnummer gibt es nicht. Willst du wissen, welche Regel sperrt, gib ihr einen eigenen Text hinter `prefix`. Und `limit rate 5/minute` heißt auch: Von hundert gesperrten Paketen siehst du nur ein paar. Nimm es während einer Fehlersuche heraus.

### Was soll man aufzeichnen?

Zu wenig hilft nicht, zu viel auch nicht. Ein brauchbarer Anfang:

| Verkehr | Aufzeichnen? | Warum? |
|---|---|---|
| Gesperrtes zwischen internen Zonen | ja | Selten und fast immer bedeutsam |
| Gesperrtes aus dem Internet | mit Bedacht | Dauerrauschen, füllt die Platte |
| Erlaubte Verwaltungszugriffe (SSH) | ja | Wer war wann auf der Firewall? |
| Erlaubter Alltagsverkehr | nein | Viel Menge, heikel beim Datenschutz |

Erwartetes Rauschen filterst du mit einer eigenen Regel ohne `log` heraus, zum Beispiel die ständigen Rundrufe von Windows-Rechnern. Bei Regeln, die einen Zustand anlegen, wird nur das erste Paket aufgezeichnet. Das reicht: Du siehst jede Verbindung einmal.

Das Protokoll enthält Adressen und damit personenbezogene Daten. Beschränke den Zugang und lege fest, wie lange du es behältst. OpenBSD räumt die Datei mit `newsyslog` regelmäßig um, die Zahl der aufgehobenen Fassungen steht in `/etc/newsyslog.conf`.

## Sehen: Zustände und Zähler {#seeing-states-and-counters}

| Frage | Befehl |
|---|---|
| Wer spricht gerade mit wem? | `pfctl -ss` |
| Hat `guest` offene Verbindungen? | `pfctl -ss` und mit `grep 10.10.20.10` filtern |
| Welche Regeln werden benutzt? | `pfctl -vsr` |
| Wie voll ist die Zustandstabelle? | `pfctl -si` |
| Eine Übersicht wie bei `top`? | `systat states` |

Willst du einem Rechner sofort alle Verbindungen nehmen, etwa weil er sich verdächtig verhält, brauchst du zwei Schritte in dieser Reihenfolge:

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -t blocked -T add 10.10.20.10
# pfctl -k 10.10.20.10
```

Der erste verhindert neue Verbindungen, der zweite beendet bestehende, die von dieser Adresse ausgehen. Verbindungen *zu* ihr beendest du mit `pfctl -k 0.0.0.0/0 -k 10.10.20.10`.

> **Dasselbe mit nftables: Zustände und Zähler.**
>
> | Frage | Befehl |
> |---|---|
> | Wer spricht gerade mit wem? | `conntrack -L` |
> | Nur `guest`? | `conntrack -L -s 10.10.20.10` |
> | Welche Regeln werden benutzt? | `nft list ruleset`, aber nur für Regeln mit dem Wort `counter` vor `accept` |
> | Wie voll ist die Tabelle? | `conntrack -C` |
>
> ```console {on="Debian 13, nftables"}
> # nft add element inet fw blocked { 10.10.20.10 }
> # conntrack -D -s 10.10.20.10
> # conntrack -D -d 10.10.20.10
> ```
>
> `conntrack` ist unter Debian ein eigenes Paket.

## Handeln: Tabellen und Grenzen {#acting-tables-and-limits}

### Adressen ohne Neuladen sperren

Die Tabelle `<blocked>` aus Kapitel @setting-up-pf ist dein Schnellschalter:

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -t blocked -T add 203.0.113.7
# pfctl -t blocked -T show
# pfctl -t blocked -T delete 203.0.113.7
```

Solche Einträge verschwinden beim Neustart. Was bleiben soll, gehört in eine Datei, die du beim Anlegen der Tabelle mit `file` angibst.

> **Dasselbe mit nftables: Adressen sperren.**
>
> ```console {on="Debian 13, nftables"}
> # nft add element inet fw blocked { 203.0.113.7 }
> # nft list set inet fw blocked
> # nft delete element inet fw blocked { 203.0.113.7 }
> ```
>
> Mit `flush ruleset` am Anfang der Datei ist die Liste nach jedem Laden leer. In unserem Versuch war eine gesperrte Adresse danach wieder frei. Was bleiben soll, schreibst du mit `elements = { ... }` in die Datei.

### Übermäßige Verbindungen automatisch sperren

Wer hundertmal pro Minute SSH-Anmeldungen versucht, hat sich nicht vertippt. pf kann neue Verbindungen je Absender zählen und Übertreiber in eine Tabelle stecken. Diese Technik nennt man **Verbindungsgrenze** (connection limit):

```text {on="fw, OpenBSD 8.0, pf"}
table <guessers> persist
block in log quick from <guessers>

pass in log on egress inet proto tcp to (egress) port 22 \
    keep state (max-src-conn 10, max-src-conn-rate 5/60, \
                overload <guessers> flush global)
```

Gelesen: höchstens 10 gleichzeitige Verbindungen je Absender, höchstens 5 neue in 60 Sekunden. Wer mehr versucht, landet in der Tabelle, und `flush global` beendet alle seine Verbindungen.

Lass Einträge wieder verfallen, denn Adressen wechseln den Besitzer. Diese Zeile in der `crontab` von `root` entfernt stündlich alles, was länger als einen Tag nicht aufgefallen ist:

```text {on="fw, OpenBSD 8.0, pf"}
0 * * * * /sbin/pfctl -t guessers -T expire 86400
```

> **Dasselbe mit nftables: Verbindungsgrenze.**
>
> ```text {on="Debian 13, nftables"}
>   set attempts { type ipv4_addr; flags dynamic; timeout 1m; }
>   set guessers { type ipv4_addr; flags dynamic,timeout; timeout 1d; }
> ```
>
> ```text {on="Debian 13, nftables"}
>     # arrival
>     ip saddr @guessers drop
> ```
>
> ```text {on="Debian 13, nftables"}
>     # input, before the rule that allows SSH
>     tcp dport 22 ct state new add @attempts { ip saddr limit rate over 5/minute } \
>         add @guessers { ip saddr } drop
> ```
>
> Der sechste Versuch innerhalb einer Minute sperrt die Adresse. `timeout 1d` lässt sie nach einem Tag von selbst verfallen, ein Eintrag in der `crontab` ist nicht nötig. Weil die Sperre in `arrival` steht, trifft sie auch offene Verbindungen.

> **Vorsicht:** Die Regel zählt Verbindungen, nicht Fehlversuche. Hinter einer Adresse kann ein ganzes Büro sitzen, und auch ein Sicherungsprogramm baut schnell viele Verbindungen auf. Beginne mit großzügigen Werten, beobachte und verschärfe dann. Und denke daran: Der beste Schutz gegen Passwortraten ist, keine Passwörter anzunehmen (Kapitel @keys-and-certificates).

## Ordnen: Anker {#tidying-anchors}

Ein **Anker** (anchor) ist ein Regelwerk im Regelwerk. An seiner Stelle liest pf eine eigene, getrennt verwaltete Regelsammlung [1]:

```text {on="fw, OpenBSD 8.0, pf"}
anchor "guestnet" on $guest
load anchor "guestnet" from "/etc/pf.guestnet"
```

Anker helfen dir auf mehrere Arten:

- **Teile getrennt ändern.** Der Inhalt lässt sich allein neu laden, ohne den Rest zu berühren:

  ```console {on="fw, OpenBSD 8.0, pf"}
  # pfctl -a guestnet -nf /etc/pf.guestnet
  # pfctl -a guestnet -f /etc/pf.guestnet
  # pfctl -a guestnet -sr
  ```

- **Befristete Regeln.** Für eine Veranstaltung lädst du Regeln in einen Anker und leerst ihn danach mit `pfctl -a event -Fr`.
- **Zuständigkeiten.** Verschiedene Personen pflegen verschiedene Anker. Das wird in Kapitel @university-network wichtig.

Makros aus der Hauptdatei gelten in einem Anker mit eigener Datei nicht, du musst sie dort erneut festlegen. Auch in Ankern gilt „die letzte passende Regel entscheidet“. Eine spätere Regel im Hauptregelwerk kann den Anker also überstimmen, wenn dort kein `quick` steht.

> **Dasselbe mit nftables: eigene Ketten statt Anker.** Eine Kette ohne Haken läuft nur, wenn eine andere sie aufruft:
>
> ```text {on="Debian 13, nftables"}
>   chain guestnet { }
> ```
>
> ```text {on="Debian 13, nftables"}
>     # forward
>     iifname $guest jump guestnet
> ```
>
> Den Inhalt lädst du allein, aus einer eigenen Datei:
>
> ```text {on="Debian 13, nftables" file="/etc/nftables.guestnet"}
> flush chain inet fw guestnet
> add rule inet fw guestnet ip daddr 10.10.30.10 tcp dport 443 accept
> ```
>
> Erst prüfen, dann laden:
>
> ```console {on="Debian 13, nftables"}
> # nft -c -f /etc/nftables.guestnet && nft -f /etc/nftables.guestnet
> ```
>
> Ein `accept` in dieser Kette ist endgültig, keine spätere Zeile in `forward` kann es überstimmen. Was nie erlaubt sein darf, muss also *vor* dem `jump` stehen. Für `authpf` haben wir kein direktes Gegenstück gefunden.

### authpf: Regeln für angemeldete Personen

Manchmal soll nicht eine Adresse, sondern ein *Mensch* etwas dürfen. `authpf` ist eine besondere Anmeldeumgebung für SSH. Solange die Sitzung offen ist, lädt sie für die Adresse dieser Person zusätzliche Regeln in den Anker `authpf/*`. Endet die Sitzung, verschwinden die Regeln und die Verbindungen. So lässt sich etwa ein Servicetechniker für zwei Stunden zulassen, ohne danach aufräumen zu müssen.

## Ändern ohne Angst {#changing-without-fear}

### Der Ablauf

Jede Änderung geht denselben Weg, auch die kleine am Freitagnachmittag:

1. **Anlass notieren.** Wer möchte was, wozu, bis wann?
2. **Plan ändern.** Matrix und Nachweistabelle zuerst.
3. **Datei ändern** und mit `pfctl -nf` prüfen.
4. **Laden mit Rettungsleine** aus Abschnitt @from-the-matrix-to-the-rule-set.
5. **Nachweisen.** Das Neue geht, *und* das bisher Gesperrte ist es noch.
6. **Festhalten.** Was wurde wann von wem geändert?

Kürze Schritt 5 nicht ab. Wer nur prüft, ob das Gewünschte jetzt funktioniert, übersieht, was er *zusätzlich* geöffnet hat.

### Alte Stände aufheben

OpenBSD hilft dir von Haus aus. Dateien, die in `/etc/changelist` stehen, werden täglich verglichen. Bei einer Änderung bekommt `root` die Unterschiede per Mail, und unter `/var/backups` liegt die vorige Fassung [2].

Für mehr als einen Schritt zurück brauchst du eine Versionsverwaltung (version control). Mit `git` genügt für den Anfang ein Verzeichnis:

```console {on="fw, OpenBSD 8.0"}
# pkg_add git
# mkdir -m 700 /root/firewall && cd /root/firewall && git init
# cp /etc/pf.conf . && git add pf.conf && git commit -m "State after chapter @setting-up-pf"
```

Im Labor hat `fw` kein Internet, `pkg_add` scheitert dort also. Führe das Verzeichnis dann auf `admin`, wo `git` aus der Vorlage schon vorhanden ist. Stelle die Datei auf `fw` für dein Konto bereit, hier `jonas`:

```console {on="fw, OpenBSD 8.0"}
# install -o jonas -m 600 /etc/pf.conf /home/jonas/
```

Auf `admin` holst du sie dann ab:

```console {on="admin, Debian 13"}
$ scp jonas@10.10.10.1:pf.conf .
```

Ab jetzt kopierst du nach jeder erfolgreichen Änderung die Datei und schreibst eine Zeile dazu, *warum*. Die Frage „Was hat sich seit Mittwoch geändert?“ beantwortet dann `git log -p`.

Nimm auch die anderen Dateien auf, die zur Firewall gehören: `/etc/sysctl.conf`, `/etc/hostname.*`, `/etc/dhcpd.conf` und den Plan. Und bewahre eine Kopie außerhalb der Firewall auf.

### Der Rückfallplan

Ein **Rückfallplan** (rollback plan) beantwortet *vor* der Änderung drei Fragen: Woran merke ich, dass es schiefgegangen ist? Bis wann entscheide ich das? Mit welchem Befehl komme ich zurück? Für pf lautet der Befehl:

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -f /etc/pf.conf.good
```

> **Dasselbe mit nftables: zurück.** `nft -f /etc/nftables.good`. nftables lädt eine Datei ganz oder gar nicht: Steckt in Zeile 40 ein Fehler, gilt weiter das alte Regelwerk.

### Aufräumen gehört dazu

Setze dir zweimal im Jahr einen Termin:

- Welche Regeln haben laut `pfctl -vsr` seit dem letzten Laden nie gegriffen?
- Welche Befristung ist abgelaufen?
- Welche Zuständigen gibt es nicht mehr?
- Stimmt die Nachweistabelle noch? Einmal komplett durchlaufen lassen.

Die Zähler beginnen bei jedem Laden von vorn. Notiere ihren Stand, bevor du etwas änderst. Und lösche eine unbenutzte Regel nicht sofort, sondern schalte sie mit einem `#` und dem Datum ab. Beschwert sich vier Wochen niemand, kommt sie weg.

## Fehlersuche mit System {#finding-faults-with-a-system}

Zurück zu der Kollegin mit den Lageplänen. Statt zu raten, gehst du den Weg des Pakets entlang:

![Entscheidungsbaum für die Fehlersuche an pf](../images/finding-faults.de.svg)

*Abbildung: Von der Beschwerde zur Ursache mit höchstens vier Fragen.*

1. **Genau beschreiben lassen.** Welcher Rechner, welches Ziel, welche Uhrzeit? „Geht nicht“ ist keine Beschreibung.
2. **Kommt das Paket an der Firewall an?** Mitschnitt an der Eingangsschnittstelle, während der Fehler ausgelöst wird.
3. **Sperrt pf es?** Gleichzeitig `pflog0` beobachten. Erscheint dort eine Zeile, nennt sie dir die schuldige Regel.
4. **Geht es wieder hinaus?** Mitschnitt an der Ausgangsschnittstelle.
5. **Kommt eine Antwort?** Wenn das Paket hinausgeht, aber nichts zurückkommt, liegt es hinter der Firewall: am Ziel oder an dessen Rückweg.

Ist im Protokoll nichts zu sehen, obwohl gesperrt wird, fehlt an der entscheidenden Regel das `log`. Deshalb steht es bei uns gleich an der Grundregel.

## Wenn die Firewall ausfällt {#when-the-firewall-fails}

Eine einzelne Firewall ist auch ein einzelner Punkt, an dem alles hängt. OpenBSD kann zwei Geräte zu einem Paar verbinden.

![Zwei Firewalls teilen sich eine Adresse, pfsync überträgt die Zustände](../images/carp.de.svg)

*Abbildung: Beide Firewalls teilen sich eine Adresse. Fällt die aktive aus, übernimmt die andere.*

- **CARP** (Common Address Redundancy Protocol) gibt beiden eine gemeinsame Adresse. Die aktive meldet sich regelmäßig. Bleibt die Meldung aus, übernimmt die andere. Für die übrigen Rechner ändert sich nichts.
- **pfsync** überträgt laufend die Zustandstabelle. Dadurch überleben bestehende Verbindungen den Wechsel.

Einen Ausschnitt der Einrichtung zeigt dieses Beispiel für die gemeinsame Adresse `10.10.10.1`:

```console {on="fw, OpenBSD 8.0"}
# ifconfig carp0 create
# ifconfig carp0 vhid 1 pass SECRET carpdev vio0 advskew 0 10.10.10.1 netmask 255.255.255.0
```

Auf dem zweiten Gerät steht derselbe Befehl mit `advskew 100`. Der höhere Wert macht es zur Reserve. Die Firewallregeln müssen beide Protokolle erlauben:

```text {on="fw, OpenBSD 8.0, pf"}
pass on $lan inet proto carp
pass on $sync proto pfsync
```

Beachte dazu den PF User’s Guide: Regeln beziehen sich auf die *echte* Schnittstelle (`vio0`), nicht auf `carp0`. Und pfsync ist von sich aus nicht geschützt: Verbinde die beiden Geräte dafür über ein eigenes Kabel oder sichere die Strecke mit IPsec.

> **Dasselbe mit nftables: zwei Firewalls.** Unter Linux teilen sich zwei Geräte eine Adresse mit `keepalived` (Protokoll VRRP), und `conntrackd` überträgt die Zustände. Beides sind eigene Programme mit eigener Konfiguration. Wir haben sie nicht ausprobiert. Wer ein Paar braucht und die Wahl hat, ist mit CARP und pfsync schneller am Ziel.

Für ein kleines Büro ist ein Paar oft übertrieben. Eine zweite, vorbereitete Maschine im Schrank und eine aktuelle Kopie der Konfiguration bringen dich in einer halben Stunde zurück. Wichtig ist, dass du diese halbe Stunde einmal geübt hast. In Kapitel @university-network baust du das Paar im Labor auf.

## Die Firewall selbst pflegen {#looking-after-the-firewall-itself}

Auch die Firewall ist ein Computer mit Software.

- **Updates:** `syspatch` spielt Fehlerbehebungen für die laufende Version ein, `sysupgrade` wechselt zur nächsten. OpenBSD erscheint etwa alle sechs Monate neu, und nur die beiden jüngsten Versionen werden versorgt. Plane den Wechsel also fest ein.
- **Zusatzprogramme** hältst du mit `pkg_add -u` aktuell. Je weniger installiert ist, desto weniger ist zu pflegen.
- **Zugang** nur aus der Verwaltungszone, nur mit Schlüssel, nur mit persönlichen Konten.
- **Uhrzeit** über `ntpd`. Ohne richtige Zeit sind Protokolle kaum etwas wert.
- **Keine weiteren Aufgaben.** Eine Firewall, die nebenbei Dateien verteilt, ist keine gute Firewall.

## pf ist nicht gleich pf {#pf-is-not-always-the-same-pf}

Du wirst pf-Beispiele aus dem Netz finden, die auf deinem System nicht funktionieren. Der Grund ist die gemeinsame Herkunft mit getrennter Entwicklung:

| | OpenBSD | FreeBSD, Grundlage von OPNsense | macOS |
|---|---|---|---|
| Stand | Original, wird laufend weiterentwickelt | Älterer Ableger mit eigenen Erweiterungen | Alter Ableger |
| Adressübersetzung | `match out ... nat-to` | klassisch `nat on ... -> ...`, seit FreeBSD 15.0 auch `nat-to` | `nat on ... -> ...` |
| Weiterleitung | `pass in ... rdr-to` | klassisch `rdr on ... -> ...`, seit FreeBSD 15.0 auch `rdr-to` | `rdr on ... -> ...` |
| Bedienung | Textdatei | Textdatei, bei OPNsense Weboberfläche | Textdatei, zusammen mit Systemregeln |

FreeBSD nähert sich also wieder an. Die alte Schreibweise gilt dort weiterhin [3]. Verlass dich trotzdem nicht darauf, dass ein Regelwerk unverändert auf beiden Systemen läuft.

Bei **OPNsense** kommt etwas Wichtiges hinzu: Regeln aus der Weboberfläche haben in der Voreinstellung `quick`. Dort gewinnt also die *erste* passende Regel. Wer dieses Buch gelesen hat und zum ersten Mal vor OPNsense sitzt, sollte sich das groß an den Bildschirm schreiben. Alles andere, Zonen, Matrix, Nachweis, bleibt gleich.

### pf auf macOS

macOS enthält neben der Application Firewall aus Kapitel @host-firewalls auch pf, allerdings in einer alten, von Apple veränderten Fassung. Apple bezeichnet pf ausdrücklich nicht als Schnittstelle für Entwickler [4], und das System selbst legt dort Regeln an, zum Beispiel für die Internetfreigabe.

Für einzelne Rechner lässt sich damit ausdrücken, was die Application Firewall nicht kann: SSH nur aus `10.10.10.0/24`. Schreibe die Regeln in eine **eigene** Datei und verändere `/etc/pf.conf` nicht:

```text {on="macOS 26, pf"}
block in all
pass in proto tcp from 10.10.10.0/24 to any port 22 flags S/SA keep state
pass in inet proto icmp all icmp-type echoreq keep state
pass out all keep state
```

Unter macOS 26 nimmt `pfctl -nf` diese Datei an. Geladen und gemessen wurde sie dort nicht.

Wer mehrere Macs verwaltet, nimmt besser eine Geräteverwaltung (mobile device management, MDM) und die Application Firewall. Berichte über Fehlverhalten von pf nach Systemaktualisierungen [5] sprechen dagegen, darauf dauerhaft zu bauen.

## Übung: Drei Fehler

Ein Praktikant hat das Regelwerk „verbessert“. Seitdem häufen sich die Klagen. Lade diese Fassung mit Rettungsleine auf `fw`. Die Adressen gehören zum Labor. Beide Stücke sind eine Datei:

```text {on="fw, OpenBSD 8.0, pf" file="/etc/pf.conf.three-mistakes"}
lan   = "vio0"
guest = "vio1"
dmz   = "vio2"
web   = "10.10.30.10"

table <blocked> persist { 10.10.20.0/24 }

set block-policy drop
set skip on lo
```

Nach diesen Einstellungen kommen die Regeln:

```text {on="fw, OpenBSD 8.0, pf" file="/etc/pf.conf.three-mistakes"}
block log all
antispoof log quick for { $lan $guest $dmz }
block in log quick from <blocked>

pass in on $lan inet proto tcp from $lan:network to ($lan) port 22
pass in inet proto icmp to self icmp-type echoreq
pass in on $guest inet proto tcp from $guest:network to $web port 3000
pass in on $lan inet proto tcp from $lan:network to $web port { 22 3000 }
block in on $lan proto tcp to port 3000
pass out inet proto tcp from any to any port 22
```

Es liegen drei Beschwerden vor:

1. „Als Gast erreiche ich die Anwendung nicht.“
2. „Aus dem LAN erreiche ich die Anwendung auch nicht, SSH zu `web` geht aber.“
3. „Seit der Praktikant Beschwerde 1 und 2 behoben hat, geht die Anwendung immer noch nicht.“

**Aufgabe (60 Minuten):** Finde die Ursachen *anhand von pflog und Mitschnitten*, nicht durch bloßes Lesen der Datei. Halte zu jeder fest: Beobachtung, schuldige Regel, Korrektur, Nachweis. Arbeite danach die vollständige Nachweistabelle ab.

<details>
<summary>Lösungshinweise</summary>

**Fehler 1:** Das ganze Gastnetz steht in der Tabelle `<blocked>`. pflog zeigt Sperren an `vio1` mit der Nummer der `quick`-Regel. Einen bestehenden Zustand, der die Pakete durchließe, gibt es nicht, weil keine Verbindung zustande kommt. Korrektur: den Eintrag in der Datei entfernen *und* mit `pfctl -t blocked -T delete 10.10.20.0/24` aus dem Speicher. Das Neuladen allein genügt nicht, denn eine Tabelle mit `persist` behält ihre Einträge.

**Fehler 2:** Die Zeile `block in on $lan proto tcp to port 3000` steht hinter der Erlaubnis und ist damit die letzte passende Regel. pflog zeigt *nichts*, denn dieser Zeile fehlt das `log`. Genau das ist der Hinweis: Im Mitschnitt kommt das Paket an `vio0` an, an `vio2` nicht hinaus, und im Protokoll steht nichts. `pfctl -vsr` verrät die Regel am steigenden Zähler. Korrektur: Zeile löschen.

**Fehler 3:** `pass out` erlaubt nur noch Port 22. Pakete an Port 3000 dürfen zwar hinein, aber an `vio2` nicht hinaus. pflog zeigt `block out on vio2`. Das Wort `out` ist der entscheidende Hinweis. Korrektur: `pass out inet`.

Fehler 3 war von Anfang an da, wurde aber von den anderen verdeckt. Das ist typisch: Nach jeder Korrektur neu messen, statt anzunehmen, dass es nur eine Ursache gab.

</details>

### So prüfst du deine Lösung

- Zu jedem Fehler gibt es eine Zeile aus einem Protokoll oder Mitschnitt als Beleg.
- Die vollständige Nachweistabelle stimmt wieder, auch die gesperrten Felder.
- Die korrigierte Fassung liegt mit einer Begründung in der Versionsverwaltung.

## Zusammenfassung

- `block log all` macht Sperren sichtbar, `tcpdump` an `pflog0` zeigt sie live mit Regelnummer.
- Aufgezeichnet wird, was selten und bedeutsam ist.
- Tabellen ändern das Verhalten sofort, ohne neues Regelwerk.
- Verbindungsgrenzen bremsen Rateversuche. Einträge sollen wieder verfallen.
- Anker teilen ein Regelwerk in getrennt gepflegte Teile.
- Jede Änderung hat Anlass, Plan, Prüfung, Rettungsleine und Nachweis.
- Zur Fehlersuche folgst du dem Paket: Eingang, Protokoll, Ausgang, Antwort.
- Auch ein Ausfall will geübt sein.
- pf auf FreeBSD und macOS weicht von OpenBSD ab, und OPNsense arbeitet mit `quick`.

### Kontrollfragen

1. Du sperrst einen Rechner über die Tabelle, aber sein Download läuft weiter. Was fehlt?
2. Im Mitschnitt kommt ein Paket an `vio0` an und an `vio2` nicht hinaus, pflog ist leer. Nenne zwei mögliche Ursachen.
3. Warum ist `max-src-conn-rate 5/60` für einen Webserver ungeeignet?
4. Eine Regel hat laut Zähler nie gegriffen. Darfst du sie sofort löschen?
5. Du überträgst dein Regelwerk in die Weboberfläche von OPNsense, in derselben Reihenfolge. Was geht schief?

<details>
<summary>Antworten</summary>

1. Das Beenden der bestehenden Zustände mit `pfctl -k`.
2. Eine `block`-Regel ohne `log`, oder die Weiterleitung ist ausgeschaltet. Auch eine fehlende Route kommt infrage.
3. Ein Browser öffnet für eine einzige Seite oft mehrere Verbindungen. Normale Besucher würden sofort gesperrt.
4. Nein. Der Zähler beginnt bei jedem Laden neu, und manche Regeln werden nur einmal im Jahr gebraucht, etwa für den Jahresabschluss. Abschalten, Datum notieren, warten.
5. Dort gewinnt die erste passende Regel. Steht die allgemeine Sperre wie bei OpenBSD ganz oben, ist alles gesperrt.

</details>

### Neue Begriffe

Anker, pflog, Verbindungsgrenze, Rückfallplan, CARP, pfsync. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Damit steht die Firewall: Du kannst ein Netz erfassen, planen, schützen und betreiben. In Kapitel @vpn öffnest du es kontrolliert wieder, und zwar für Menschen, die von unterwegs arbeiten.

## Quellen {-}

1. OpenBSD PF User’s Guide, <https://www.openbsd.org/faq/pf/>, Abschnitte „Logging“, „Anchors“, „Tables“, „authpf“ und „Firewall Redundancy with CARP and pfsync“
2. OpenBSD-Handbuchseiten pfctl(8), pflogd(8), changelist(5), <https://man.openbsd.org>
3. FreeBSD 15.0 Release Notes, <https://www.freebsd.org/releases/15.0R/relnotes/>
4. Apple: TN3165, Packet Filter is not API, <https://developer.apple.com/documentation/technotes/tn3165-packet-filter-is-not-api>
5. Apple Developer Forums: PF rules issue on macOS 15, <https://developer.apple.com/forums/thread/776914>

Zum Weiterlesen: Peter N. M. Hansteen, *The Book of PF*, 4. Auflage, No Starch Press 2026.

<!-- translated from 3c5ebd9d0dd17b5a12b0233731b87350460305ab -->
