# pf auf OpenBSD einrichten

**Lernziel:** Nach diesem Kapitel kannst du eine Regelmatrix als `pf.conf` umsetzen, prüfen und laden, ohne dich auszusperren.

**Voraussetzungen:** Kapitel @lab, @nmap und @planning-firewalls. Du brauchst die Regelmatrix und die Nachweistabelle aus Abschnitt @from-the-need-to-the-rule-matrix.

> **Zum Stand:** Syntax und Befehle folgen dem PF User’s Guide und den Handbuchseiten für OpenBSD 8.0 [1, 2, 3]. Alle Beispiele in diesem Kapitel gelten für pf auf **OpenBSD**. FreeBSD und macOS verwenden eine ältere, abweichende Fassung, siehe Abschnitt @pf-is-not-always-the-same-pf. Das Regelwerk aus Abschnitt @from-the-matrix-to-the-rule-set und die Nachweistabelle wurden auf OpenBSD 8.0 in virtuellen Maschinen durchgespielt. Dasselbe gilt für die IPv6-Regeln in Abschnitt @from-the-lab-to-the-real-line. Die Regeln für den Weg ins Internet (20 bis 27) liefen auf OpenBSD 8.0 zwischen nachgebildeten Netzen in einer einzigen Maschine, mit einem Rechner als Internet. `ntpd` und `cron` waren nicht dabei. Die Prüfung und die Sperrliste in `unbound` liefen auf OpenBSD 8.0 mit einer eigenen, unterschriebenen Übungszone, die Meldung im Protokoll stammt daher. `dnssec.works` und die Weiterleitung an einen filternden Anbieter wurden dabei nicht abgefragt. Von den übrigen Beispielen dort wurde nur die Syntax geprüft, nicht der Betrieb am Internetanschluss. Die Kästen mit nftables liefen auf Debian 13 mit nftables 1.1.3 zwischen nachgebildeten Netzen. Das Regelwerk der Matrix wurde außerdem mit den Werkzeugen von Alpine 3.24 (nftables 1.1.6) geladen und ergab dieselbe Nachweistabelle. Ein ganzes Alpine haben wir nicht gestartet.

## Fünf Sekunden Stille {#five-seconds-of-silence}

Jonas sitzt zu Hause und ändert per SSH eine Regel auf der Firewall im Büro. Er lädt die Datei. Der Cursor bleibt stehen. Kein Fehler, keine Meldung, nichts. In der neuen Datei fehlt die Zeile, die den Fernzugang erlaubt. Die Fahrt ins Büro dauert vierzig Minuten.

Das passiert fast jedem einmal. Danach entwickelt man Gewohnheiten, die es verhindern. Du bekommst sie in diesem Kapitel gleich mitgeliefert, *bevor* du die erste Regel schreibst.

## Warum OpenBSD {#why-openbsd}

Firewalls gibt es auch für Linux, und viele Büros haben ein fertiges Gerät. Für die Maschine zwischen allen Netzen spricht bei OpenBSD einiges:

- **Alles aus einer Hand.** Kernel und Grundsystem gehören zusammen und werden gemeinsam aktualisiert [5]. pf ist ein Teil davon, ebenso der SSH-Dienst. Eine Linux-Distribution setzt dasselbe aus vielen Projekten zusammen.
- **Durchgesehener Code.** Seit 1996 lesen Entwickler den Quelltext Datei für Datei und suchen nach einfachen Fehlern, denn aus manchem wird später eine Lücke [6].
- **Sicher ab Werk** (secure by default). Dienste, die du nicht brauchst, sind aus [6]. Viele Programme schränken sich selbst ein, wie Kapitel @confining-services zeigt.

Es gibt auch Grenzen. Pakete, die du nachinstallierst, werden nicht so gründlich geprüft [7]. Und die Versorgung ist kurz: Etwa alle sechs Monate erscheint eine Ausgabe, und nur die zwei neuesten bekommen Korrekturen [7]. Nach spätestens einem Jahr musst du also umsteigen, sonst ist der Vorteil dahin. Trag dir den Termin gleich ein.

## Wie pf denkt {#how-pf-thinks}

**pf** steht für *packet filter* und ist seit vielen Jahren fester Bestandteil von OpenBSD. Es wird über eine einzige Textdatei gesteuert, `/etc/pf.conf`, und über einen einzigen Befehl, `pfctl`. pf ist nach der Installation eingeschaltet.

### Eine Regel lesen

pf-Regeln lesen sich fast wie englische Sätze:

```text {on="fw, OpenBSD 8.0, pf"}
pass in on vio0 inet proto tcp from 10.10.10.0/24 to 10.10.30.10 port 22
```

| Teil | Bedeutung |
|---|---|
| `pass` | Durchlassen, das Gegenteil ist `block` |
| `in` | Pakete, die bei der Firewall *ankommen*, das Gegenteil ist `out` |
| `on vio0` | An dieser Schnittstelle |
| `inet` | Nur IPv4, für IPv6 steht `inet6` |
| `proto tcp` | Nur TCP |
| `from ... to ...` | Absender und Ziel |
| `port 22` | Zielport |

Fast jeder Teil darf fehlen. Dann gilt die Regel für alles: `block all` sperrt jedes Paket in jeder Richtung an jeder Schnittstelle.

### Die letzte passende Regel gewinnt

Hier unterscheidet sich pf von den meisten anderen Firewalls, und hier entstehen die meisten Fehler. pf geht die Regeln von oben nach unten durch und merkt sich die jeweils letzte, die passt. *Diese* entscheidet am Ende. Passt keine, wird das Paket durchgelassen.

```text {on="fw, OpenBSD 8.0, pf"}
block all
pass in on vio0 proto tcp to port 22
```

Ein SSH-Paket passt auf beide Zeilen. Die zweite steht weiter unten, also wird es durchgelassen. Dreht man die Reihenfolge um, ist alles gesperrt. Als Faustregel schreibst du **vom Allgemeinen zum Besonderen**: erst alles sperren, dann Ausnahmen erlauben.

Das Wort `quick` bricht diese Suche ab. Passt eine Regel mit `quick`, gilt sie sofort, und der Rest wird nicht mehr gelesen:

```text {on="fw, OpenBSD 8.0, pf"}
block in quick from <blocked>
```

![Ein Paket durchläuft die Regeln, einmal ohne und einmal mit quick](../images/rule-evaluation.de.svg)

*Abbildung: Ohne `quick` entscheidet die letzte passende Regel, mit `quick` die erste.*

Verwende `quick` sparsam und nur für Regeln, die in jedem Fall gelten sollen, etwa Sperrlisten. Ein **Regelwerk** (ruleset), in dem beide Arten bunt gemischt sind, versteht nach einem halben Jahr niemand mehr.

### Zustände gibt es geschenkt

Jede `pass`-Regel merkt sich automatisch die Verbindung, die sie erlaubt hat. Pakete, die dazugehören, werden durchgelassen, ohne dass die Regeln noch einmal gelesen werden. Für Antworten brauchst du also keine Regel.

Das hat eine Folge, die viele überrascht: **Lädst du strengere Regeln, laufen bestehende Verbindungen weiter.** Die neue Regel wirkt erst auf neue Verbindungen. Deshalb kann deine SSH-Sitzung noch funktionieren, obwohl du dich gerade ausgesperrt hast. Teste immer mit einer *neuen* Verbindung.

### Ein Paket kommt zweimal vorbei

Will `admin` zu `web`, läuft das Paket an `vio0` *hinein* und an `vio2` wieder *hinaus*. pf prüft es beide Male. Man kann an beiden Stellen filtern, übersichtlicher ist aber eine klare Arbeitsteilung: **Entschieden wird beim Eingang.** Was hineindarf, darf auch hinaus. Dafür genügt eine allgemeine Regel `pass out`.

### Und unter Linux?

Alle Beispiele in diesem Teil gibt es auch für **nftables**, den Paketfilter von Linux. Sie stehen in Kästen mit der Überschrift „Dasselbe mit nftables“. Betreibst du nur OpenBSD, überspringe sie. Kapitel @hardening-servers benutzt nftables später für einzelne Server.

nftables sortiert Regeln in **Ketten** (chains). Jede Kette hängt an einem **Haken** (hook), einer Stelle auf dem Weg des Pakets:

| Haken | Welche Pakete kommen vorbei? |
|---|---|
| `prerouting` | alle, die ankommen |
| `input` | die an die Firewall selbst gerichtet sind |
| `forward` | die durch sie hindurch in ein anderes Netz wollen |
| `postrouting` | alle, die hinausgehen |

Vier Unterschiede zu pf solltest du kennen, bevor du etwas überträgst:

- **Die erste passende Regel entscheidet,** ein `quick` gibt es nicht. Wer Regeln eins zu eins überträgt, dreht ihre Bedeutung um.
- **Antworten brauchen eine eigene Zeile,** `ct state established,related accept`.
- **`accept` gilt nur für die eigene Kette.** Eine zweite Kette am selben Haken darf das Paket noch verwerfen. `drop` ist sofort endgültig [8].
- **Neu laden leert alles,** auch Sperrlisten, die du von Hand gefüllt hast.

Eines ist gleich: Auch hier laufen bestehende Verbindungen nach strengeren Regeln weiter.

Als Linux für eine Firewall passt **Alpine** am besten neben OpenBSD: klein, mit wenigen Diensten. **Debian** kennst du aus dem Labor. Es hat die längere Versorgung und lässt sich mit systemd enger einzäunen (Kapitel @confining-services). Das Regelwerk ist auf beiden dasselbe:

| | Alpine | Debian |
|---|---|---|
| Installieren | `apk add nftables` | `apt install nftables` |
| Datei | `/etc/nftables.nft` | `/etc/nftables.conf` |
| Beim Start laden | `rc-update add nftables boot` [9] | `systemctl enable nftables` |

## Bausteine für lesbare Regeln {#building-blocks-for-readable-rules}

**Makros** (macros) geben Dingen einen Namen. Steht eine Adresse an zehn Stellen und ändert sich, änderst du sie einmal:

```text {on="fw, OpenBSD 8.0, pf"}
lan = "vio0"
web = "10.10.30.10"
```

Verwendet werden sie mit einem Dollarzeichen: `on $lan`.

**Listen** fassen in geschweiften Klammern mehrere Werte zusammen. pf macht daraus intern mehrere Regeln:

```text {on="fw, OpenBSD 8.0, pf"}
pass in on $lan inet proto tcp to $web port { 22 3000 }
```

Setze in Listen keine verneinten Werte wie `!10.10.10.5`. Weil daraus einzelne Regeln werden, hebt sich die Verneinung meist selbst auf. Dafür sind Tabellen da.

**Tabellen** (tables) enthalten viele Adressen und lassen sich im laufenden Betrieb ändern, ohne die Regeln neu zu laden:

```text {on="fw, OpenBSD 8.0, pf"}
table <blocked> persist file "/etc/pf.blocked"
```

`persist` behält die Tabelle, auch wenn gerade keine Regel sie benutzt. Mit `const` ist sie unveränderlich. In Tabellen dürfen Adressen verneint werden, dort gilt der genaueste Eintrag.

**Kurzformen für Adressen** ersparen Tipparbeit und Fehler:

| Schreibweise | Bedeutung |
|---|---|
| `$lan:network` | Das Netz, das an dieser Schnittstelle hängt |
| `($lan)` | Die aktuelle Adresse der Schnittstelle, auch wenn sie sich ändert |
| `self` | Alle Adressen der Firewall |
| `egress` | Die Schnittstellen mit der Standardroute, also der Weg ins Internet |

> **Dasselbe mit nftables: Bausteine.**
>
> | pf | nftables |
> |---|---|
> | `lan = "vio0"` | `define lan = "ens18"` |
> | `$lan` | `$lan` |
> | Liste `{ 22 3000 }` | `{ 22, 3000 }`, mit Komma. Es bleibt *eine* Regel, und Verneinen mit `!=` ist erlaubt |
> | `table <blocked> persist` | `set blocked { type ipv4_addr; }`, innerhalb der Tabelle |
> | `from <blocked>` | `ip saddr @blocked` |
> | `$lan:network` | kein Gegenstück, das Netz schreibst du aus |
>
> Das Wort *table* bedeutet etwas anderes: In nftables ist eine Tabelle ein Behälter für Ketten. Was pf eine Tabelle nennt, heißt hier **Set**.

## Die Matrix wird zum Regelwerk {#from-the-matrix-to-the-rule-set}

Jetzt übersetzen wir die Matrix aus Kapitel @planning-firewalls. Melde dich auf `fw` an und werde `root`.

### Schritt 1: Weiterleitung dauerhaft einschalten

Die **Paketweiterleitung** (IP forwarding) macht aus dem Rechner einen Router. In Kapitel @traffic-analysis hast du sie von Hand geschaltet. Jetzt soll sie einen Neustart überleben:

```console {on="fw, OpenBSD 8.0"}
# echo 'net.inet.ip.forwarding=1' >> /etc/sysctl.conf
# sysctl net.inet.ip.forwarding=1
```

### Schritt 2: Die alte Datei aufheben

```console {on="fw, OpenBSD 8.0"}
# cp -p /etc/pf.conf /etc/pf.conf.good
```

Diese Kopie ist dein Rückweg. Sie enthält immer das letzte Regelwerk, von dem du *weißt*, dass es funktioniert.

### Schritt 3: Das Regelwerk schreiben

Ersetze den Inhalt von `/etc/pf.conf` durch die folgenden drei Stücke. Das erste enthält Namen, Tabellen und Optionen:

```text {on="fw, OpenBSD 8.0, pf" file="/etc/pf.conf"}
# /etc/pf.conf on fw
# Plan: rule matrix from chapter @planning-firewalls, numbers in brackets

# --- Macros ---
lan   = "vio0"
guest = "vio1"
dmz   = "vio2"
web   = "10.10.30.10"

# --- Tables ---
table <blocked> persist

# --- Options ---
set block-policy drop
set skip on lo
```

**`set skip on lo`** nimmt die Loopback-Schnittstelle aus. Dort spricht die Firewall nur mit sich selbst. Es folgen die Grundregel, die beiden Sperren und die Wege zur Firewall selbst:

```text {on="fw, OpenBSD 8.0, pf" file="/etc/pf.conf"}
# --- Basic rule: block and log everything ---
block log all

# --- Forged senders and blocklist ---
antispoof log quick for { $lan $guest $dmz }
block in log quick from <blocked>

# --- To the firewall ---
pass in on $lan inet proto tcp from $lan:network to ($lan) port 22        # (1)
pass in inet proto icmp to self icmp-type echoreq                         # (2)
```

- **`block log all`** ist Default Deny. Das `log` schreibt mit, was gesperrt wurde. Damit arbeitest du in Kapitel @running-pf.
- **`antispoof`** sperrt Pakete mit gefälschtem Absender. Eine **Adressfälschung** (spoofing) liegt zum Beispiel vor, wenn an der Schnittstelle zum Gastnetz ein Paket mit einer LAN-Adresse ankommt. Dieses Paket kann nicht echt sein.

Zuletzt die Wege zwischen den Netzen:

```text {on="fw, OpenBSD 8.0, pf" file="/etc/pf.conf"}
# --- LAN to DMZ ---
pass in on $lan inet proto tcp from $lan:network to $web port { 22 3000 } # (3, 4)

# --- Guest network to DMZ ---
pass in on $guest inet proto tcp from $guest:network to $web port 3000    # (5)

# --- What was let in may go out ---
pass out inet
```

Fünfzehn Zeilen ohne die Kommentare, und jede lässt sich auf den Plan zurückführen. Noch zwei Erläuterungen:

- **IPv6** ist vollständig gesperrt, weil alle `pass`-Regeln `inet` enthalten. Das ist die ausdrückliche Entscheidung aus dem Plan.
- **`pass out inet`** erlaubt auch der Firewall selbst alle ausgehenden Verbindungen. Im Labor ist das in Ordnung. In einem echten Netz solltest du auch das eingrenzen.

> **Dasselbe mit nftables: das ganze Regelwerk.** Die Datei beginnt mit den Namen und der Tabelle:
>
> ```text {on="Debian 13, nftables" file="/etc/nftables.conf"}
> #!/usr/sbin/nft -f
> flush ruleset
>
> define lan   = "ens18"
> define guest = "ens19"
> define dmz   = "ens20"
> define web   = 10.10.30.10
>
> table inet fw {
>   set blocked { type ipv4_addr; flags interval; }
> ```
>
> Die Klammer der Tabelle bleibt bis zum Ende der Datei offen. Die erste Kette sieht sich alles an, was ankommt:
>
> ```text {on="Debian 13, nftables" file="/etc/nftables.conf"}
>   # --- Forged senders and blocklist ---
>   chain arrival {
>     type filter hook prerouting priority raw; policy accept;
>     iif "lo" accept
>     fib saddr . iif oif missing drop
>     ip saddr @blocked drop
>   }
> ```
>
> `fib saddr . iif oif missing` ist das Gegenstück zu `antispoof`: Führt der Rückweg zum Absender nicht über dieselbe Schnittstelle, ist das Paket gefälscht. Die zweite Kette gilt für Verkehr *an* die Firewall:
>
> ```text {on="Debian 13, nftables" file="/etc/nftables.conf"}
>   # --- To the firewall ---
>   chain input {
>     type filter hook input priority filter; policy drop;
>     ct state established,related accept
>     iif "lo" accept
> # (1)
>     iifname $lan ip saddr 10.10.10.0/24 ip daddr 10.10.10.1 tcp dport 22 accept
> # (2)
>     icmp type echo-request accept
>     limit rate 5/minute log prefix "blocked: "
>   }
> ```
>
> Die dritte gilt für Verkehr *durch* sie:
>
> ```text {on="Debian 13, nftables" file="/etc/nftables.conf"}
>   # --- Between the networks ---
>   chain forward {
>     type filter hook forward priority filter; policy drop;
>     ct state established,related accept
> # (3, 4)
>     iifname $lan  ip saddr 10.10.10.0/24 ip daddr $web tcp dport { 22, 3000 } accept
> # (5)
>     iifname $guest ip saddr 10.10.20.0/24 ip daddr $web tcp dport 3000 accept
>     limit rate 5/minute log prefix "blocked: "
>   }
> }
> ```
>
> Bei pf gibt es *eine* Liste für alles. Hier sind Verkehr *an* die Firewall und Verkehr *durch* sie zwei Ketten, und ein Paket kommt nur an einer von beiden vorbei. Die Weiterleitung schaltest du mit `net.ipv4.ip_forward=1` in `/etc/sysctl.d/fw.conf` ein.

Vergleiche Regel 1 mit dieser bequemeren Fassung:

```text {on="fw, OpenBSD 8.0, pf"}
pass in proto tcp to port 22
```

Auch sie macht SSH möglich, aber aus jedem Netz, zu jedem Ziel, über IPv4 und IPv6. Je weniger in einer Regel steht, desto mehr erlaubt sie.

### Schritt 4: Prüfen, ohne zu laden

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -nf /etc/pf.conf
```

Keine Ausgabe bedeutet: Die Datei ist fehlerfrei *geschrieben*. Ob sie das Richtige *tut*, weiß `pfctl` nicht. Mit `-v` zeigt der Befehl zusätzlich, was pf aus Makros und Listen gemacht hat:

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -vnf /etc/pf.conf
```

### Schritt 5: Laden mit Rettungsleine

```console {on="fw, OpenBSD 8.0, pf"}
# (sleep 120; pfctl -f /etc/pf.conf.good) &
# pfctl -f /etc/pf.conf
```

Die erste Zeile wartet zwei Minuten und lädt dann das alte Regelwerk zurück. Hast du dich ausgesperrt, musst du nur warten. Öffne jetzt ein **zweites** Fenster und melde dich neu an. Klappt das, brich die Rettungsleine ab:

```console {on="fw, OpenBSD 8.0, pf"}
# kill %1
```

Erst wenn auch die Nachweise aus Abschnitt @the-proof stimmen, wird die neue Datei zur guten:

```console {on="fw, OpenBSD 8.0, pf"}
# cp -p /etc/pf.conf /etc/pf.conf.good
```

Beim Neustart lädt OpenBSD `/etc/pf.conf` von selbst.

> **Dasselbe mit nftables: prüfen und laden.**
>
> ```console {on="Debian 13, nftables"}
> # nft -c -f /etc/nftables.conf
> # cp -p /etc/nftables.conf /etc/nftables.good
> # (sleep 120; nft -f /etc/nftables.good) &
> # nft -f /etc/nftables.conf
> ```
>
> Kopiere den funktionierenden Stand, *bevor* du die Datei änderst. Die Rettungsleine `nft flush ruleset`, die Kapitel @hardening-servers für einzelne Server zeigt, ist hier falsch: Auf einer Firewall öffnet sie alle Wege zwischen den Netzen.

### Schritt 6: Ansehen, was gilt

| Befehl | Zeigt |
|---|---|
| `pfctl -sr` | Die geladenen Regeln |
| `pfctl -vsr` | Dazu Zähler, wie oft jede Regel gegriffen hat |
| `pfctl -ss` | Die **Zustandstabelle** (state table), also bestehende Verbindungen |
| `pfctl -si` | Allgemeine Zahlen und ob pf eingeschaltet ist |
| `pfctl -t blocked -T show` | Den Inhalt einer Tabelle |

Die Zähler sind nützlicher, als sie aussehen. Eine Regel, deren Zähler nach drei Monaten bei null steht, braucht vermutlich niemand.

## Der Nachweis {#the-proof}

Hole die Nachweistabelle aus Kapitel @planning-firewalls hervor und arbeite sie ab. Von `admin`:

```console {on="admin, Debian 13, nmap"}
# nmap -n -Pn -sS --reason -p 22,3000 10.10.30.10
# nmap -n -Pn -sS --reason -p 22 10.10.10.1
# nmap -n -Pn -sS --reason -p 22 10.10.20.10
```

Von `guest` und `web` entsprechend. So sieht das vollständige Ergebnis aus:

| Von | Nach | 22 | 3000 | Stimmt mit dem Plan überein? |
|---|---|---|---|---|
| `admin` | `fw` | open | filtered | ja, Regel 1 |
| `admin` | `guest` | filtered | filtered | ja |
| `admin` | `web` | open | open | ja, Regeln 3 und 4 |
| `guest` | `fw` | filtered | filtered | ja |
| `guest` | `admin` | filtered | filtered | ja |
| `guest` | `web` | filtered | open | ja, Regel 5 |
| `web` | `fw` | filtered | filtered | ja |
| `web` | `admin` | filtered | filtered | ja |
| `web` | `guest` | filtered | filtered | ja |

Zum Vergleich: In Kapitel @traffic-analysis war SSH noch von jedem Netz aus auf jeder Maschine offen, auch auf der Firewall. Diesen Unterschied hast du jetzt schriftlich.

Vergiss die Gegenprobe nicht. Stünde überall `filtered`, hättest du vielleicht nur die Weiterleitung vergessen. Die offenen Felder beweisen, dass der Weg grundsätzlich funktioniert.

Auch das Regelwerk für nftables haben wir so geprüft, auf Debian 13 zwischen vier nachgebildeten Netzen. Es ergab Feld für Feld dieselbe Tabelle.

## Vom Labor zum echten Anschluss {#from-the-lab-to-the-real-line}

Dem Labor fehlt das Internet. Ein Router für ein kleines Büro braucht zusätzlich die Adressübersetzung, eventuell eine Portweiterleitung und zwei Dienste. Die folgenden Ausschnitte orientieren sich am Beispiel im PF User’s Guide.

![Router mit Internetanschluss, LAN und DMZ sowie den Diensten dhcpd und unbound](../images/router.de.svg)

*Abbildung: OpenBSD als Router für ein kleines Büro.*

### Adressen übersetzen

```text {on="fw, OpenBSD 8.0, pf"}
match out on egress inet from !(egress:network) to any nat-to (egress:0)
```

`match` lässt nichts durch und sperrt nichts. Es *merkt* sich etwas für Pakete, die später von einer `pass`-Regel erlaubt werden, hier die Übersetzung. Die Klammern um `egress:0` sorgen dafür, dass pf eine wechselnde Adresse des Anbieters selbst bemerkt.

### Einen Dienst veröffentlichen

```text {on="fw, OpenBSD 8.0, pf"}
pass in on egress inet proto tcp to (egress) port { 80 443 } rdr-to $web
```

Anfragen an die eigene öffentliche Adresse werden an `web` weitergereicht. Sei dir bewusst, was du damit tust: Ab jetzt kann das ganze Internet mit diesem Programm sprechen. Deshalb steht es in der DMZ.

Eine typische Verwirrung: Aus dem *eigenen* Netz funktioniert die öffentliche Adresse nicht. Die Regel gilt nur an der äußeren Schnittstelle, und dort kommen interne Pakete nie vorbei. Die einfachste Lösung ist ein interner DNS-Eintrag, der direkt auf die Adresse in der DMZ zeigt.

> **Dasselbe mit nftables: übersetzen und veröffentlichen.** In dieselbe Tabelle kommen zwei Ketten, und in `forward` eine Zeile vor die mit `limit`:
>
> ```text {on="Debian 13, nftables"}
>   chain outgoing {
>     type nat hook postrouting priority srcnat; policy accept;
>     oifname $outside masquerade
>   }
>   chain incoming {
>     type nat hook prerouting priority dstnat; policy accept;
>     iifname $outside tcp dport { 80, 443 } dnat ip to $web
>   }
> ```
>
> ```text {on="Debian 13, nftables"}
>     iifname $outside ct status dnat accept
> ```
>
> `$outside` ist die Schnittstelle zum Internet. `masquerade` nimmt deren aktuelle Adresse. Übersetzen heißt noch nicht erlauben: Ohne die Zeile in `forward` wird das umgeleitete Paket verworfen.

### Unmögliche Adressen sperren

Private Adressen haben im Internet nichts zu suchen. Kommen sie von außen, sind sie gefälscht oder falsch konfiguriert:

```text {on="fw, OpenBSD 8.0, pf"}
table <private> const { 10/8, 172.16/12, 192.168/16, 127/8, 169.254/16 }
block in quick on egress from <private>
block return out quick on egress to <private>
```

Vorsicht: Hängt deine Firewall hinter einem anderen Router, etwa der Box des Internetanbieters, ist ihre äußere Adresse selbst privat. Dann musst du die Tabelle anpassen.

Eine allgemeinere Prüfung bietet `block in quick from urpf-failed`. pf sieht dabei in der Routingtabelle nach, ob ein Paket überhaupt an dieser Schnittstelle ankommen *dürfte*. Das Verfahren heißt **uRPF** (unicast reverse path forwarding) und setzt voraus, dass Hin- und Rückweg gleich sind.

> **Dasselbe mit nftables: unmögliche Adressen.**
>
> ```text {on="Debian 13, nftables"}
>   set private {
>     type ipv4_addr; flags interval;
>     elements = { 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16, 127.0.0.0/8, 169.254.0.0/16 }
>   }
> ```
>
> In `arrival` genügt dann `iifname $outside ip saddr @private drop`. Die Zeile mit `fib` aus dem Regelwerk oben prüft bereits, was `urpf-failed` prüft.

### Adressen vergeben und Namen auflösen

Beide Dienste gehören zu OpenBSD. `dhcpd` verteilt Adressen, `unbound` beantwortet DNS-Anfragen:

```console {on="fw, OpenBSD 8.0"}
# rcctl enable dhcpd unbound
# rcctl set dhcpd flags vio0
```

Ein Eintrag in `/etc/dhcpd.conf`:

```text {on="fw, OpenBSD 8.0" file="/etc/dhcpd.conf"}
subnet 10.10.10.0 netmask 255.255.255.0 {
        option routers 10.10.10.1;
        option domain-name-servers 10.10.10.1;
        range 10.10.10.100 10.10.10.200;
}
```

`unbound` hört ab Werk nur auf der Firewall selbst und weist alle anderen ab. In `/var/unbound/etc/unbound.conf` ergänzt du deshalb im Abschnitt `server:` die Adresse im LAN und das Netz, das fragen darf:

```text {on="fw, OpenBSD 8.0, unbound"}
        interface: 10.10.10.1
        access-control: 10.10.10.0/24 allow
```

Damit DNS nur noch über den eigenen Server läuft (Grundsatz 3 aus Kapitel @planning-firewalls), erlaubst du Port 53 aus dem LAN nur zur Firewall und nicht ins Internet.

### Der Namensserver prüft und filtert

**Prüfen.** Eine gefälschte DNS-Antwort schickt den Browser zum falschen Server, noch bevor TLS etwas merken kann. DNSSEC hängt an jede Antwort eine Unterschrift (Abschnitt @email-technology-and-one-rule-for-people). Prüfen muss sie jemand, und auf OpenBSD tut `unbound` das ab Werk. Verantwortlich ist die Zeile mit `auto-trust-anchor-file`. Lass sie stehen, wenn du die Datei änderst. Die Übungsdomain `dnssec.works` enthält für den Nachweis einen Namen mit absichtlich kaputter Unterschrift:

| Befehl auf `fw` | Erwartet | Bedeutung |
|---|---|---|
| `dig @127.0.0.1 dnssec.works` | `NOERROR`, bei `flags` steht `ad` | Unterschrift geprüft und gültig |
| `dig @127.0.0.1 fail01.dnssec.works` | `SERVFAIL` | Unterschrift falsch, keine Antwort |
| `dig @127.0.0.1 fail01.dnssec.works +cd` | `NOERROR` mit einer Adresse | Gegenprobe ohne Prüfung |

Die dritte Zeile gehört dazu: `SERVFAIL` meldet `unbound` auch, wenn die Leitung gestört ist. Den Grund für eine Ablehnung schreibt es nach `/var/log/daemon`:

```console {on="fw, OpenBSD 8.0, unbound"}
# grep 'validation failure' /var/log/daemon
Dec 28 14:19:54 fw unbound: [20228:0] info: validation failure <broken.lab.example. A IN>: signature crypto failed from 10.0.2.2
```

Eine solche Meldung ist selten ein Angriff und meistens ein Fehler des Betreibers. Im Mai 2026 war so die ganze Endung `.de` gestört (Kapitel @responding). Schalte die Prüfung dann nicht für alles ab. Mit `domain-insecure: "name.example"` nimmst du eine einzelne Domain aus, mit Datum und Erinnerung im Kalender.

**Filtern.** Derselbe Server kann Namen von Werbenetzen und bekannten Betrugsseiten für unbekannt erklären:

```text {on="fw, OpenBSD 8.0, unbound"}
        local-zone: "ads.example." always_nxdomain
```

Das gilt auch für alles unterhalb des Namens. Prüfe nach jeder Änderung die Datei, bevor du neu lädst:

```console {on="fw, OpenBSD 8.0, unbound"}
# unbound-checkconf
# rcctl reload unbound
```

Für einzelne Namen genügt das. Eine Liste mit Zehntausenden Einträgen musst du regelmäßig holen, ins richtige Format bringen und auf Fehlgriffe prüfen. Einfacher fragst du dann einen Anbieter, der schon filtert, wie in Kapitel @wifi. Trage ihn in `unbound` als `forward-zone` ein, am besten mit Verschlüsselung über Port 853. Ein Muster dafür steht auskommentiert in der mitgelieferten Datei [4].

> **Vorsicht:** Filter und Prüfung können sich beißen. Sperrt der *Anbieter* einen Namen, dessen Domain unterschrieben ist, passt seine erfundene Antwort nicht zur Unterschrift, und dein `unbound` meldet `SERVFAIL` statt „gibt es nicht“. Der Name bleibt gesperrt, nur die Fehlermeldung führt in die Irre. Filterst du mit `local-zone` selbst, tritt das nicht auf.

**Wer daran vorbeikommt.** Port 853 ist mit den Regeln im nächsten Abschnitt zu. Ein Telefon, in dem unter „Privates DNS“ fest ein Anbieter eingetragen ist, hat in diesem Netz dann gar kein Internet. Das ist besser, als wenn es deinen Filter still umgeht, aber jemand muss es wissen. DoH läuft über Port 443 wie jede Webseite und kommt durch.

### Der Weg vom Büro ins Internet

Im Labor hat das LAN kein Ziel außerhalb. Im Büro steht an dieser Stelle fast überall eine Zeile, die alles hinauslässt. Auch der Anhang aus Kapitel @risks nahm diesen Weg. Grundsatz 3 aus Kapitel @planning-firewalls verlangt mehr, und es sind überraschend wenige Regeln:

```text {on="fw, OpenBSD 8.0, pf"}
mail = "198.51.100.1"        # mail server of your provider
table <internal> const { 10/8, 172.16/12, 192.168/16 }

# --- LAN ins Internet ---
pass in on $lan inet proto { tcp udp } from $lan:network to ($lan) port 53       # (21)
pass in on $lan inet proto udp from $lan:network to ($lan) port 123              # (22)
pass in on $lan inet proto tcp from $lan:network to ! <internal> port { 80 443 } # (23)
pass in on $lan inet proto udp from $lan:network to ! <internal> port 443        # (24)
pass in on $lan inet proto tcp from $lan:network to $mail port { 465 993 }       # (25)
```

Namen und Uhrzeit liefert die Firewall selbst (21, 22). Für die Uhrzeit braucht `ntpd` eine Zeile `listen on 10.10.10.1` in `/etc/ntpd.conf`. Das Web ist offen (23, 24), Post geht nur zum eigenen Anbieter (25). Das Ausrufezeichen heißt „alles außer“. Ohne `! <internal>` hättest du nebenbei das Gastnetz und jeden Webdienst in der DMZ für das LAN geöffnet, denn auch die sind „irgendwohin, Port 80“.

Alles andere fällt auf `block log all`. Das trifft den Drucker, der beim Hersteller anruft, und das Schadprogramm, das auf Port 25 Werbung verschickt.

**Und wenn dabei etwas kaputtgeht?** Das wird es. Irgendwo läuft ein Programm für Zeiterfassung, das Port 8443 braucht. Finde es, *bevor* du sperrst. Setze dafür zwei Wochen lang eine Zeile vor die anderen:

```text {on="fw, OpenBSD 8.0, pf"}
pass in log on $lan inet from $lan:network to ! <internal>                     # (20)
```

Sie erlaubt alles und schreibt mit. Weil in pf die letzte passende Regel gewinnt, greift sie nur dort, wo keine der Regeln 21 bis 25 passt. Im Protokoll steht deshalb genau das, was du später sperren würdest:

```console {on="fw, OpenBSD 8.0, pf"}
# tcpdump -n -e -ttt -r /var/log/pflog
Dec 24 09:35:12.609919 rule 10/(match) pass in on vio0: 10.10.10.10.40076 > 198.51.100.1.25: S ...
Dec 24 09:35:12.844835 rule 10/(match) pass in on vio0: 10.10.10.10.16483 > 198.51.100.1.8443: S ...
```

Zu jeder Zeile gibt es drei mögliche Antworten: eine neue Regel mit genau diesem Ziel, ein Programm, das niemand mehr braucht, oder ein Rechner, den du dir ansehen solltest. Danach löschst du Zeile 20, trägst die übrigen Nummern in die Matrix ein und prüfst:

| Von | Nach | Port | Erwartet |
|---|---|---|---|
| `admin` | ein Server im Internet | 443 | open |
| `admin` | der Mailserver des Anbieters | 993 | open |
| `admin` | derselbe Mailserver | 25 | filtered |
| `admin` | ein fremder DNS-Server | 53 | filtered |
| `admin` | `web` | 80 | filtered |

Verbindungen, die beim Laden schon bestanden, laufen weiter. In unserem Test blieb eine auf Port 8443 offen, obwohl die Regel dafür weg war. Beende sie mit `pfctl -F states`, wenn niemand gerade eine große Datei überträgt.

> **Dasselbe mit nftables: der Weg hinaus.** Diese Zeilen gehören in `forward`, die beiden für Namen und Uhrzeit nach `input`:
>
> ```text {on="Debian 13, nftables"}
>     # input
>     # (21)
>     iifname $lan ip daddr 10.10.10.1 meta l4proto { tcp, udp } th dport 53 accept
>     # (22)
>     iifname $lan ip daddr 10.10.10.1 udp dport 123 accept
> ```
>
> ```text {on="Debian 13, nftables"}
>     # forward
> # (23)
>     iifname $lan oifname $outside tcp dport { 80, 443 } accept
> # (24)
>     iifname $lan oifname $outside udp dport 443 accept
> # (25)
>     iifname $lan oifname $outside ip daddr 198.51.100.1 tcp dport { 465, 993 } accept
> # (20)
>     iifname $lan oifname $outside log prefix "outgoing: " accept
> ```
>
> Regel 20 steht bei nftables am *Ende*, weil die erste passende entscheidet. Nach den zwei Wochen löschst du sie. Alte Verbindungen beendet `conntrack -F`.

**Server bekommen noch weniger.** `web` braucht Namen und seine Updates, sonst nichts. Wer dort einbricht, kann dann weder Werkzeuge nachladen noch Daten abliefern:

```text {on="fw, OpenBSD 8.0, pf"}
table <updates> persist

pass in on $dmz inet proto { tcp udp } from $web to ($dmz) port 53             # (26)
pass in on $dmz inet proto tcp from $web to <updates> port { 80 443 }          # (27)
```

Die Tabelle füllst du nach dem Laden, und `cron` wiederholt es stündlich, weil sich Adressen ändern:

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -t updates -T replace deb.debian.org security.debian.org
```

> **Vorsicht:** Port 443 bleibt offen, und dort versteckt sich moderne Schadsoftware am liebsten. Auch Browser können Namen verschlüsselt über Port 443 auflösen (DNS over HTTPS, DoH) und umgehen so deinen DNS-Server. Diese Regeln machen es einem Angreifer schwerer und machen ihn sichtbarer. Aufhalten werden sie nicht jeden.

### Was bei IPv6 anders ist

Willst du IPv6 benutzen, darfst du ICMP nicht pauschal sperren. Rechner finden einander dort mithilfe bestimmter ICMPv6-Nachrichten. Ohne sie funktioniert gar nichts. Die Filterregeln selbst lauten wie bei IPv4, nur mit `inet6`. Übersetzt wird in der Regel nicht, jedes Gerät hat eine eigene öffentliche Adresse, und umso mehr kommt es auf `block all` an.

Für das Labor ergänzt du das Regelwerk aus Abschnitt @from-the-matrix-to-the-rule-set um diese Zeilen. Die Netze heißen hier `fd10:10:10::/64` (LAN), `fd10:10:20::/64` (Gäste) und `fd10:10:30::/64` (Webserver):

```text {on="fw, OpenBSD 8.0, pf"}
web6 = "fd10:10:30::10"

# Find neighbors: nothing works without this line
pass inet6 proto icmp6 icmp6-type { neighbrsol neighbradv }
pass in inet6 proto icmp6 to self icmp6-type echoreq

pass in on $lan  inet6 proto tcp from $lan:network  to ($lan) port 22         # (1)
pass in on $lan  inet6 proto tcp from $lan:network  to $web6 port { 22 3000 } # (3, 4)
pass in on $guest inet6 proto tcp from $guest:network to $web6 port 3000      # (5)
pass out inet6
```

Die Weiterleitung schaltest du für IPv6 eigens ein: `sysctl net.inet6.ip6.forwarding=1`, dauerhaft in `/etc/sysctl.conf`. Danach gehst du die Nachweistabelle noch einmal mit `nmap -6` durch. Das Beispiel setzt feste Adressen voraus. Sollen die Rechner ihre Adressen selbst bilden, brauchst du zusätzlich Router-Ankündigungen (router advertisements), siehe rad(8).

> **Dasselbe mit nftables: IPv6.** Die Tabelle heißt `inet` und gilt schon für beide Fassungen. Nötig sind diese Zeilen, die erste in `arrival` *vor* `fib`:
>
> ```text {on="Debian 13, nftables"}
>     # arrival
>     icmpv6 type { nd-neighbor-solicit, nd-neighbor-advert } accept
> ```
>
> ```text {on="Debian 13, nftables"}
>     # input
>     icmpv6 type { nd-neighbor-solicit, nd-neighbor-advert, echo-request } accept
>     # (1)
>     iifname $lan ip6 saddr fd10:10:10::/64 ip6 daddr fd10:10:10::1 tcp dport 22 accept
> ```
>
> ```text {on="Debian 13, nftables"}
>     # forward
>     iifname $lan  ip6 saddr fd10:10:10::/64 ip6 daddr fd10:10:30::10 tcp dport { 22, 3000 } accept
>     iifname $guest ip6 saddr fd10:10:20::/64 ip6 daddr fd10:10:30::10 tcp dport 3000 accept
> ```
>
> Eingeschaltet wird die Weiterleitung mit `net.ipv6.conf.all.forwarding=1`.

## Häufige Fehler {#common-mistakes}

| Beobachtung | Ursache | Abhilfe |
|---|---|---|
| Regel wirkt nicht | Eine spätere Regel passt auch und überstimmt sie | Reihenfolge prüfen, `pfctl -vsr` ansehen |
| Gesperrt, aber die Verbindung läuft weiter | Der Zustand besteht noch | Mit neuer Verbindung testen oder mit `pfctl -k ADDRESS` beenden |
| Nichts geht zwischen den Netzen | Weiterleitung ausgeschaltet | `sysctl net.inet.ip.forwarding` |
| Hinein geht es, hinaus nicht | `pass out` fehlt | Regel ergänzen |
| `syntax error` in Zeile 12 | Tippfehler oft in der Zeile davor | `pfctl -nf`, Zeilen auskommentieren |
| Nach dem Neustart gilt das alte Regelwerk | Aus einer anderen Datei geladen | Immer `/etc/pf.conf` ändern |
| Der gesperrte Rechner kommt trotzdem durch | Er benutzt IPv6 | `inet` und `inet6` prüfen |

## Übung: Von der Matrix zum bestandenen Test {#exercise-from-the-matrix-to-the-passed-test}

**Teil A: Umsetzen (45 Minuten).** Lege Sicherungspunkte an. Führe die sechs Schritte aus Abschnitt @from-the-matrix-to-the-rule-set durch und arbeite danach die Nachweistabelle ab.

**Teil B: Erweitern (20 Minuten).** Setze die zusätzliche Anforderung aus Übung @exercise-your-rule-matrix, Teil A, um: SSH vom LAN zu `guest`. Halte die Reihenfolge ein: Matrix, Nachweistabelle, Regel, Laden mit Rettungsleine, Test.

**Teil C: Aussperren üben (15 Minuten).** Entferne absichtlich Regel 1 und lade mit Rettungsleine. Beobachte: Funktioniert deine offene Sitzung noch? Gelingt eine neue Anmeldung? Was geschieht nach zwei Minuten?

**Teil D: Reihenfolge (15 Minuten).** Setze `block in on $guest from $guest:network` ganz ans Ende der Datei. Sage *vorher* schriftlich voraus, was sich ändert. Prüfe dann mit nmap. Wiederhole das mit der Zeile an zweiter Stelle, einmal ohne und einmal mit `quick`.

**Teil E: Dieselbe Matrix mit Linux (60 Minuten, freiwillig).** Fahre `fw` herunter und baue aus der Vorlage eine Maschine `fw2` mit drei Karten an `vmbr10`, `vmbr20` und `vmbr30`, mit denselben Adressen. Lade das Regelwerk aus dem Kasten und arbeite die Nachweistabelle noch einmal ab. Lösche danach in `forward` die Zeile mit `ct state`. Was geht noch? Setze sie wieder ein und lade zusätzlich eine zweite Tabelle mit einer leeren Kette am Haken `forward` und `policy drop`. Finde den Fehler nur mit `nft list ruleset`.

<details>
<summary>Lösungshinweise</summary>

**Teil B:**

```text {on="fw, OpenBSD 8.0, pf"}
pass in on $lan inet proto tcp from $lan:network to 10.10.20.10 port 22  # (6)
```

**Teil C:** Die bestehende Sitzung läuft weiter, weil ihr Zustand noch in der Tabelle steht. Die neue Anmeldung hängt. Nach zwei Minuten lädt die Rettungsleine das alte Regelwerk, und die Anmeldung gelingt wieder. Ohne diese Vorkehrung wärst du mit dem Schließen des Fensters ausgesperrt gewesen.

**Teil D:** Am Ende der Datei sperrt die Zeile das Gastnetz vollständig, denn sie ist nun die letzte passende Regel. An zweiter Stelle ohne `quick` hat sie keine Wirkung: Spätere `pass`-Regeln überstimmen sie. Mit `quick` an zweiter Stelle sperrt sie wieder alles, weil danach nicht weitergelesen wird.

**Teil E:** Die Nachweistabelle ist dieselbe. Ohne `ct state` kommt das erste Paket an, die Antwort aber nicht zurück, also hängt jede Verbindung. Die zweite Tabelle sperrt alles, was die erste erlaubt: Ein Paket muss an *jeder* Kette desselben Hakens vorbei. Umgekehrt könnte eine zweite Tabelle mit `accept` nichts öffnen.

</details>

### So prüfst du deine Lösung

- Jede `pass`-Regel trägt die Nummer aus der Matrix.
- Alle Felder der Nachweistabelle stimmen, auch die offenen.
- Nach einem Neustart von `fw` gilt das Regelwerk weiterhin, und die Weiterleitung ist aktiv.
- Du kannst für jede der drei Fassungen in Teil D erklären, welche Regel entschieden hat.

## Zusammenfassung

- pf wird über `/etc/pf.conf` und `pfctl` gesteuert.
- Die letzte passende Regel entscheidet, `quick` macht eine Ausnahme davon.
- Schreibe vom Allgemeinen zum Besonderen: `block all`, dann Ausnahmen.
- Zustände entstehen von selbst. Bestehende Verbindungen überleben ein neues Regelwerk.
- Entscheide beim Eingang und erlaube den Ausgang allgemein.
- Prüfen mit `pfctl -nf`, laden mit Rettungsleine, testen mit einer neuen Verbindung.
- Der Nachweis gegen den Plan gehört zur Einrichtung dazu.

### Kontrollfragen

1. In einer Datei steht nur `pass in on vio0`. Was geschieht mit einem Paket an `vio1`?
2. Du nimmst einem Rechner die Erlaubnis, lädst neu, und er arbeitet ungestört weiter. Warum?
3. Warum ist `pfctl -nf` ohne Fehlermeldung noch kein Beweis?
4. Weshalb steht in Regel 5 `from $guest:network`, obwohl schon `on $guest` dort steht?

<details>
<summary>Antworten</summary>

1. Es wird durchgelassen. Keine Regel passt, und dann gilt bei pf die eingebaute Voreinstellung „erlauben“. Deshalb beginnt jedes Regelwerk mit `block all`.
2. Seine Verbindung hat einen Zustand aus der Zeit davor. Der Eintrag bleibt, bis die Verbindung endet oder du ihn löschst.
3. Der Befehl prüft nur die Schreibweise. Ob die Regeln deiner Absicht entsprechen, zeigt erst der Vergleich mit der Nachweistabelle.
4. Die Angabe begrenzt die Regel auf Absender, die in dieses Netz gehören. Pakete mit einer fremden Absenderadresse passen nicht. Zusammen mit `antispoof` ist das doppelt gesichert.

</details>

### Neue Begriffe

Regelwerk, Makro, Tabelle, Zustandstabelle, Antispoofing, Adressfälschung, uRPF, Paketweiterleitung, Kette, Haken. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Das Regelwerk läuft. Jetzt beginnt der Alltag: Änderungswünsche, Störungen, neugierige Besucher. Kapitel @running-pf zeigt, wie du pf im Betrieb beobachtest und pflegst.

## Quellen {-}

1. OpenBSD PF User’s Guide, <https://www.openbsd.org/faq/pf/>, besonders „Packet Filtering“, „Tables“, „Network Address Translation“, „Traffic Redirection“ und „Building a Router“
2. OpenBSD-Handbuchseite pf.conf(5), <https://man.openbsd.org/pf.conf.5>
3. OpenBSD-Handbuchseite pfctl(8), <https://man.openbsd.org/pfctl.8>
4. OpenBSD-Handbuchseite unbound.conf(5), <https://man.openbsd.org/unbound.conf.5>
5. OpenBSD FAQ: Introduction, <https://www.openbsd.org/faq/faq1.html>
6. OpenBSD: Security, <https://www.openbsd.org/security.html>
7. OpenBSD FAQ: System Management, <https://www.openbsd.org/faq/faq10.html>, und Package Management, <https://www.openbsd.org/faq/faq15.html>
8. nftables: Dokumentation der Anweisungen, Abschnitt „Verdict statement“, <https://git.netfilter.org/nftables/tree/doc/statements.txt>
9. Alpine Linux: Nftables, <https://wiki.alpinelinux.org/wiki/Nftables>

Zum Weiterlesen: Peter N. M. Hansteen, *The Book of PF*, 4. Auflage, No Starch Press 2026.

<!-- translated from 4c635bb7296e5fb6c7d2187f25566e8f00081bbb -->
