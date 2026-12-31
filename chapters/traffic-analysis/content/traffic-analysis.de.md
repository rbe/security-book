# Netzverkehr analysieren

**Lernziel:** Nach diesem Kapitel kannst du eine Verbindung mitschneiden, erklären, warum sie gelingt oder scheitert, und einen Portscan im Mitschnitt erkennen.

**Voraussetzungen:** Kapitel @permission, @nmap, @lab und @keys-and-certificates. Du arbeitest nur im Labor. Außerhalb gelten die Regeln aus Abschnitt @data-you-see-along-the-way.

> **Zum Stand:** Die Mitschnitte in diesem Kapitel stammen aus einem Nachbau des Labornetzes und sind um technische Zusatzangaben gekürzt.

## Drei Meinungen und ein Mitschnitt {#three-opinions-and-one-capture}

Im Planungsbüro lädt die Projektsoftware seit Montag nicht mehr. Der Hersteller sagt, es liege an der Firewall. Der Dienstleister für die Firewall sagt, es liege am Server. Jonas vermutet das Kabel. So vergehen zwei Tage.

Am Mittwoch schneidet Jonas zehn Sekunden lang mit, was der Arbeitsplatzrechner sendet. Er sieht: Der Rechner fragt nach einem Verbindungsaufbau, und der Server lehnt sofort ab. Das Paket kommt also an, damit sind Kabel und Firewall aus dem Spiel. Auf dem Server wartet niemand mehr am richtigen Port. Ein Update hatte den Dienst abgeschaltet. Nach fünf Minuten läuft alles wieder.

Ein **Mitschnitt** (packet capture) beendet Diskussionen, weil er zeigt, was wirklich über die Leitung geht. In diesem Kapitel lernst du, ihn anzufertigen und zu lesen. In Kapitel @running-pf suchst du damit Fehler in Firewallregeln, in Kapitel @monitoring Spuren von Angriffen.

## Wo man messen muss {#where-to-measure}

Vor dem ersten Befehl steht eine Überlegung: *An welcher Stelle* kommt der Verkehr überhaupt vorbei, den ich sehen will? Ein falscher Messpunkt ist der häufigste Grund für falsche Schlüsse.

![Drei Messpunkte im Labornetz und was an ihnen sichtbar ist](../images/measuring-points.de.svg)

*Abbildung: Derselbe Verbindungsversuch, drei Messpunkte. Erst der Vergleich zeigt, wo ein Paket verloren geht.*

In einem modernen Netz schickt ein Switch jedes Paket nur an den Anschluss, für den es bestimmt ist. Auf deinem Rechner siehst du deshalb deinen eigenen Verkehr und Rundrufe an alle (broadcast), aber nicht die Gespräche der Nachbarn. Daran ändert auch der **Promiscuous Mode** nichts. In dieser Betriebsart nimmt die Netzwerkkarte alles an, was bei ihr ankommt, auch wenn es an andere gerichtet ist. Was der Switch nicht liefert, kann sie aber nicht annehmen. Fremden Verkehr bekommt nur, wer ihn wie beim ARP-Spoofing (Abschnitt @attacks-on-the-path) zu sich umleitet.

| Messpunkt | Du siehst | Gut geeignet für |
|---|---|---|
| Auf dem Client | Was er sendet und was ihn erreicht | „Kommt eine Antwort zurück?“ |
| Auf der Firewall, je Schnittstelle | Allen Verkehr zwischen den Netzen | „Kommt es an, geht es wieder hinaus?“ |
| Auf dem Server | Was ihn wirklich erreicht | „Liegt es am Netz oder am Dienst?“ |
| An einem Spiegelanschluss des Switches (mirror port, auch SPAN) | Kopie des Verkehrs anderer Anschlüsse | Dauerhafte Überwachung, Kapitel @monitoring |

Aus dem Vergleich ergibt sich die Diagnose. Verlässt die Anfrage den Client, erscheint auf der inneren Seite der Firewall, aber nicht auf der äußeren, dann hat die Firewall sie verworfen.

> **Vorsicht:** Auch Kapitel @permission gehört zur Frage, wo man messen *darf*. Auf einer Firewall läuft der Verkehr aller vorbei. Grenze den Mitschnitt auf die Adressen und Ports ein, um die es geht.

## tcpdump: mitschneiden auf der Kommandozeile {#tcpdump-capturing-on-the-command-line}

`tcpdump` gibt es auf Linux, macOS und OpenBSD. Es braucht Administratorrechte. Die Grundform:

```console {on="Debian 13"}
# tcpdump -ni ens18 'tcp port 80'
```

- `-i ens18` wählt die Schnittstelle. Auf `fw` heißen sie `vio0`, `vio1` und `vio2`.
- `-n` verhindert, dass `tcpdump` Adressen in Namen übersetzt. Ohne diese Option erzeugt das Messen selbst DNS-Verkehr.
- Der Ausdruck in Anführungszeichen ist der **Mitschnittfilter** (capture filter).

Beendet wird mit Strg+C.

### Filter, die du ständig brauchst

| Filter | Bedeutung |
|---|---|
| `host 10.10.30.10` | Alles von und zu dieser Adresse |
| `src host 10.10.20.10` | Nur von dieser Adresse |
| `net 10.10.20.0/24` | Alles aus und zu diesem Netz |
| `tcp port 443` | TCP an diesem Port |
| `udp port 53` | DNS-Anfragen |
| `icmp` | Unter anderem `ping` |
| `not port 22` | Alles außer SSH |

Mit `and`, `or` und `not` lassen sie sich verbinden. Den letzten Filter brauchst du, wenn du dich selbst per SSH auf dem Messrechner befindest. Sonst zeichnest du deine eigene Anzeige auf, die neue Pakete erzeugt, die wieder angezeigt werden.

### Nützliche Optionen

| Option | Wirkung |
|---|---|
| `-c 20` | Nach 20 Paketen aufhören |
| `-w file.pcap` | In eine Datei schreiben statt anzeigen |
| `-r file.pcap` | Aus einer Datei lesen |
| `-s 96` | Nur die ersten 96 Bytes je Paket aufheben, also fast nur Kopfdaten (header) |
| `-A` | Den Inhalt als Text zeigen |
| `-e` | Auch die Hardwareadressen zeigen |

Die Option `-s` ist gelebter Datenschutz: Für die meisten Fehlersuchen genügen die Kopfdaten.

## Drei Verbindungen lesen {#reading-three-connections}

Damit zwischen den Labornetzen überhaupt etwas fließt, muss `fw` Pakete weiterleiten. Schalte das für dieses Kapitel vorübergehend ein. Auf `fw` als `root`:

```console {on="fw, OpenBSD 8.0"}
# sysctl net.inet.ip.forwarding=1
net.inet.ip.forwarding: 0 -> 1
```

Nach einem Neustart ist die Einstellung wieder weg. Geregelt wird der Verkehr noch nicht, das folgt in Kapitel @setting-up-pf.

Du brauchst auf `admin` zwei Fenster: eines für den Mitschnitt, eines für den Versuch.

### Fall 1: Die Verbindung gelingt

```console {on="admin, Debian 13"}
$ curl -s http://10.10.30.10:3000/ > /dev/null
```

So beginnt ein vollständiger Abruf an einem gewöhnlichen Webserver an Port 80 (gekürzt):

```text {on="web, Debian 13"}
15:06:08.572241 IP 10.10.10.10.38682 > 10.10.30.10.80: Flags [S], seq 254084145, win 64240, length 0
15:06:08.572271 IP 10.10.30.10.80 > 10.10.10.10.38682: Flags [S.], seq 2432224410, ack 254084146, length 0
15:06:08.572282 IP 10.10.10.10.38682 > 10.10.30.10.80: Flags [.], ack 1, length 0
15:06:08.572331 IP 10.10.10.10.38682 > 10.10.30.10.80: Flags [P.], seq 1:75, ack 1, length 74
15:06:08.572337 IP 10.10.30.10.80 > 10.10.10.10.38682: Flags [.], ack 75, length 0
15:06:08.572861 IP 10.10.30.10.80 > 10.10.10.10.38682: Flags [P.], seq 1:187, ack 75, length 186
...
15:06:08.573094 IP 10.10.10.10.38682 > 10.10.30.10.80: Flags [F.], seq 75, ack 217, length 0
15:06:08.573102 IP 10.10.30.10.80 > 10.10.10.10.38682: Flags [F.], seq 217, ack 75, length 0
```

Jede Zeile nennt Zeit, Absender mit Port, Empfänger mit Port und dann die **Flags**. Die Buchstaben darin erzählen die Geschichte:

| Zeichen | Name | Bedeutung |
|---|---|---|
| `S` | SYN | Ich möchte eine Verbindung |
| `.` | ACK | Ich bestätige |
| `P` | PSH | Hier kommen Daten |
| `F` | FIN | Ich bin fertig |
| `R` | RST | Abbruch oder Ablehnung |

Die ersten drei Zeilen sind der TCP-Handshake aus Kapitel @network-and-command-line: `[S]`, `[S.]`, `[.]`. Zeile vier trägt mit 74 Bytes die Anfrage, Zeile sechs die Antwort. Am Ende verabschieden sich beide Seiten.

Der Port `38682` auf der Seite des Clients ist zufällig gewählt und bei jeder Verbindung anders. Für Regeln und Filter taugt er deshalb nicht. Orientiere dich am Port des Servers.

### Fall 2: Der Dienst fehlt

```console {on="admin, Debian 13"}
$ curl http://10.10.30.10:8080/
```

Der Mitschnitt auf `web` zeigt zwei Pakete:

```text {on="web, Debian 13"}
15:03:23.070440 IP 10.10.10.10.54210 > 10.10.30.10.8080: Flags [S], seq 1628658832, length 0
15:03:23.070504 IP 10.10.30.10.8080 > 10.10.10.10.54210: Flags [R.], seq 0, ack 1628658833, length 0
```

Eine Frage, eine Ablehnung, nach weniger als einer Zehntausendstelsekunde. Das ist der Fall aus Abschnitt @three-opinions-and-one-capture. Der Rechner lebt, der Dienst nicht.

### Fall 3: Jemand verwirft das Paket

Diesen Verlauf erzeugt eine Firewall, die Pakete stillschweigend fallen lässt:

```text {on="web, Debian 13"}
15:06:20.891268 IP 10.10.20.10.42392 > 10.10.30.10.443: Flags [S], seq 4149668323, length 0
15:06:21.911855 IP 10.10.20.10.42392 > 10.10.30.10.443: Flags [S], seq 4149668323, length 0
15:06:22.935843 IP 10.10.20.10.42392 > 10.10.30.10.443: Flags [S], seq 4149668323, length 0
```

Dreimal dieselbe Frage im Abstand von etwa einer Sekunde, keine Antwort. Dass es dieselbe Frage ist, erkennst du an der gleichen Nummer hinter `seq`. Entweder verwirft jemand die Anfrage, oder die *Antwort* findet den Weg zurück nicht. Welcher Fall vorliegt, zeigt ein zweiter Mitschnitt auf dem Server. Kommt die Anfrage dort an, suche den Fehler auf dem Rückweg.

### Merkhilfe

| Du siehst | Wahrscheinliche Ursache | Nächster Schritt |
|---|---|---|
| Nur `[S]`, mehrmals | Firewall oder fehlende Route | An der nächsten Station messen |
| `[S]`, dann `[R.]` | Kein Dienst am Port | Auf dem Server `ss -tulpn` |
| Handshake, dann Stille | Dienst hängt, oder große Pakete gehen verloren | Protokoll des Dienstes ansehen |
| Handshake, Daten, dann `[R]` | Eine Seite bricht ab | Prüfen, welche Seite das `R` sendet |
| Gar nichts | Falsche Schnittstelle, falscher Filter, oder es wird nichts gesendet | Filter weglassen, Gegenprobe mit `ping` |

Ein leerer Mitschnitt ist kein Beweis für fehlenden Verkehr. Führe die Gegenprobe: Schicke etwas, das du sehen *müsstest*.

## Was ein Lauscher sieht {#what-an-eavesdropper-sees}

Jetzt wird anschaulich, wovon Kapitel @cryptography gesprochen hat. Schneide einen unverschlüsselten Abruf mit Inhalt mit:

```console {on="web, Debian 13"}
# tcpdump -A -ni ens18 'tcp port 80'
```

In der Ausgabe stehen Anfrage und Antwort zum Mitlesen:

```text {on="web, Debian 13"}
GET / HTTP/1.1
Host: 10.10.30.10
...
<h1>Secret project list</h1>
```

Dieselbe Seite über HTTPS abgerufen, ergibt nur unlesbare Zeichen. Eine Suche nach dem Wort „Secret“ im Mitschnitt findet nichts. Ganz unsichtbar bist du trotzdem nicht. Das Programm `tshark` zerlegt den Mitschnitt:

```console {on="web, Debian 13"}
$ tshark -r tls.pcap -Y tls
    4   0.006523  10.10.10.10 → 10.10.30.10  TLSv1 1649 Client Hello (SNI=web.lab.example)
    6   0.007631  10.10.30.10 → 10.10.10.10  TLSv1.3 1962 Server Hello, Change Cipher Spec, Application Data, ...
    9   0.010405  10.10.10.10 → 10.10.30.10  TLSv1.3 168 Application Data
   11   0.011194  10.10.30.10 → 10.10.10.10  TLSv1.3 581 Application Data, Application Data, Application Data
```

Zeile 4 nennt hinter `SNI` (Abschnitt @tls-how-does-the-browser-know-who-it-is-talking-to) den Namen der Website im Klartext. Auch die Größe und der Zeitpunkt der Pakete bleiben sichtbar.

| | HTTP | HTTPS |
|---|---|---|
| Beteiligte Adressen und Zeitpunkt | sichtbar | sichtbar |
| Name der Website | sichtbar | meist sichtbar |
| Genaue Seite, Formulare, Passwörter | sichtbar | verborgen |
| Datenmenge | sichtbar | ungefähr sichtbar |

Diese Angaben *über* eine Verbindung heißen **Metadaten** (metadata). Für den Datenschutz sind sie heikel, für die Abwehr wertvoll: Überwachungswerkzeuge erkennen vieles allein daran, ohne den Inhalt zu kennen.

## Wireshark: dieselben Daten, besser sortiert {#wireshark-the-same-data-better-sorted}

Bei längeren Mitschnitten verliert man in der Textausgabe den Überblick. **Wireshark** zeigt dieselben Daten in einer grafischen Oberfläche und läuft auf Linux, Windows und macOS. Bewährt hat sich die Arbeitsteilung:

1. Auf dem Server oder der Firewall mit `tcpdump -w` aufzeichnen.
2. Die Datei auf den eigenen Rechner kopieren, zum Beispiel mit `scp`.
3. Dort in Wireshark auswerten und danach löschen.

So braucht der Server keine grafische Oberfläche. Das ist auch sicherer: Wireshark zerlegt Hunderte Protokolle, und in so viel Programmcode finden sich immer wieder Fehler. Öffne fremde Mitschnitte deshalb mit einer aktuellen Version und niemals als Administrator.

### Zwei Arten von Filtern

Hier stolpern fast alle einmal. Der **Mitschnittfilter** entscheidet *vor* der Aufnahme, was gespeichert wird. Der **Anzeigefilter** (display filter) blendet *nach* der Aufnahme aus, was dich gerade nicht interessiert. Beide haben eine eigene Schreibweise [1, 2]:

| Absicht | Mitschnittfilter (`tcpdump`) | Anzeigefilter (Wireshark, `tshark -Y`) |
|---|---|---|
| Ein Rechner | `host 10.10.30.10` | `ip.addr == 10.10.30.10` |
| Ein TCP-Port | `tcp port 443` | `tcp.port == 443` |
| Nur Verbindungsanfragen | `tcp[tcpflags] == tcp-syn` | `tcp.flags.syn == 1 && tcp.flags.ack == 0` |
| Abgelehnte Verbindungen | `tcp[tcpflags] & tcp-rst != 0` | `tcp.flags.reset == 1` |
| Wiederholte Pakete | nicht möglich | `tcp.analysis.retransmission` |
| DNS | `port 53` | `dns` |

Was der Mitschnittfilter weggelassen hat, holt kein Anzeigefilter zurück. Nimm im Zweifel etwas mehr auf und blende danach aus, soweit Datenmenge und Datenschutz es erlauben.

### Drei Funktionen für den Anfang

- **Einem Gespräch folgen:** Rechtsklick auf ein Paket, dann „Folgen“ und „TCP Stream“. Du siehst die ganze Unterhaltung am Stück.
- **Endpunkte und Verbindungen:** Im Menü „Statistiken“ steht unter „Endpunkte“ und „Verbindungen“, wer mit wem wie viel gesprochen hat. Das ist der schnellste Weg, Auffälliges in einem großen Mitschnitt zu finden.
- **Experteninformationen:** Im Menü „Analyse“ sammelt Wireshark, was ihm selbst merkwürdig vorkommt.

Die Menünamen stammen aus der deutschen Fassung von Wireshark 4.6.

## Eine Störung Schritt für Schritt eingrenzen {#narrowing-down-a-fault-step-by-step}

Aus den Einzelteilen wird ein Verfahren:

1. **Behauptung aufschreiben.** „`admin` erreicht die Anwendung auf `web` an Port 3000 nicht.“
2. **Client messen.** Verlässt ein `[S]` den Rechner? Wenn nicht, liegt es an Name, Route oder Programm.
3. **Antwort ansehen.** `[R.]` heißt Dienst prüfen. Stille heißt weitermessen.
4. **Firewall messen,** erst an der Schnittstelle zum Client, dann an der zum Server.
5. **Server messen.** Kommt die Anfrage an? Antwortet er? Wohin?
6. **Ändern und wiederholen,** immer nur eine Sache auf einmal.

Notiere bei jedem Schritt Uhrzeit, Ort und Ergebnis. Dafür müssen die Uhren der beteiligten Rechner übereinstimmen, sonst passt der Mitschnitt des einen nicht zum Protokoll des anderen.

## So sieht ein Scan von der anderen Seite aus {#what-a-scan-looks-like-from-the-other-side}

In Kapitel @nmap hast du selbst gescannt. Jetzt wechselst du die Rolle. Schalte dafür auf `fw` die Weiterleitung ein und schneide auf `web` nur die eingehenden Verbindungsanfragen mit:

```console {on="web, Debian 13"}
# tcpdump -ni ens18 'tcp[tcpflags] & (tcp-syn|tcp-ack) == tcp-syn'
```

Scanne dann von `admin` aus mit `nmap -F 10.10.30.10`. Auf `web` erscheinen:

```text {on="web, Debian 13"}
15:06:25.596167 IP 10.10.10.10.40896 > 10.10.30.10.554: Flags [S], win 1024, length 0
15:06:25.596180 IP 10.10.10.10.40896 > 10.10.30.10.445: Flags [S], win 1024, length 0
15:06:25.596182 IP 10.10.10.10.40896 > 10.10.30.10.110: Flags [S], win 1024, length 0
15:06:25.596184 IP 10.10.10.10.40896 > 10.10.30.10.53: Flags [S], win 1024, length 0
```

In unserem Nachbau mit nmap 7.94 kamen so rund 100 Anfragen in Sekundenbruchteilen an. Drei Merkmale verraten den Scan:

1. **Eine Quelle, viele Ports, sehr kurze Zeit.** Kein Mensch und kein gewöhnliches Programm verhält sich so.
2. **Immer derselbe Quellport,** hier `40896`. Normale Verbindungen benutzen jedes Mal einen neuen.
3. **Eine ungewöhnliche Fenstergröße.** `win 1024` ist typisch für den SYN-Scan von nmap, normale Verbindungen beginnen meist mit deutlich größeren Werten.

Merkmal 1 ist das verlässlichste, weil sich die anderen leicht ändern lassen. Es hat aber eine Schwäche: Wer langsam scannt, etwa einen Port pro Minute, fällt darunter nicht auf. In Kapitel @monitoring baust du daraus eine Alarmregel und triffst diese Abwägung selbst.

Und was tut man gegen Scans aus dem Internet? Wenig, denn sie gehören zum Grundrauschen. Sorge dafür, dass sie nichts finden, und verwende die Energie auf das, was tatsächlich offen ist.

## Übung: Der Vergleich

**Teil A: Klartext und verschlüsselt (30 Minuten).** Rufe von `admin` aus Juice Shop über HTTP an Port 3000 ab und den Testserver aus Kapitel @keys-and-certificates über HTTPS an Port 8443. Schneide beides in getrennte Dateien mit:

```console {on="web, Debian 13"}
# tcpdump -ni ens18 -w http.pcap 'host 10.10.30.10 and tcp port 3000'
# tcpdump -ni ens18 -w https.pcap 'host 10.10.30.10 and tcp port 8443'
```

Beantworte für jede Datei: Welche Adressen sprechen miteinander? Welche Seite wurde abgerufen? Welche Software nennt der Server? Bei welcher der drei Fragen macht die Verschlüsselung den Unterschied?

**Teil B: Drei Verläufe (20 Minuten).** Erzeuge die drei Fälle aus Abschnitt @reading-three-connections und speichere je einen Mitschnitt. Für Fall 3 schaltest du die Weiterleitung auf `fw` wieder aus:

```console {on="fw, OpenBSD 8.0"}
# sysctl net.inet.ip.forwarding=0
```

**Teil C: Der richtige Messpunkt (20 Minuten).** Miss den dritten Fall gleichzeitig auf `admin`, auf `fw` an `vio0` und an `vio2`. An welchen Stellen taucht das Paket auf? Was folgt daraus?

**Teil D: Das Labor erfassen (30 Minuten).** Schalte die Weiterleitung auf `fw` wieder ein. Erstelle von `admin` aus ein Bestandsverzeichnis aller drei Labornetze, so wie du es in Kapitel @nmap mit deinem eigenen Netz getan hast. Vergleiche das Ergebnis für `web` mit der Liste aus Kapitel @lab, die du dort *auf* der Maschine mit `ss` erstellt hast.

**Teil E: Beide Seiten eines Scans (20 Minuten).** Führe auf `web` den Mitschnitt aus Abschnitt @what-a-scan-looks-like-from-the-other-side durch, während du von `admin` aus scannst. Lass dafür den Filter auf `host 10.10.10.10` laufen, damit du auch die Antworten siehst. Markiere je eine Anfrage an einen offenen und an einen geschlossenen Port und dazu die Antworten. Wiederhole den Scan mit `-sT`. Was ist jetzt anders?

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Die Adressen siehst du in beiden Fällen. Seite und Software stehen nur im HTTP-Mitschnitt lesbar. Im HTTPS-Mitschnitt findest du mit `tshark -r https.pcap -Y tls.handshake.extensions_server_name` höchstens den Namen, und auch das nur, wenn du die Seite über ihren Namen und nicht über die IP-Adresse aufgerufen hast.

**Teil C:** Das Paket erscheint auf `admin` und auf `fw` an `vio0`, aber nicht an `vio2`. Es ist bei der Firewall angekommen und dort geblieben. Damit sind Client, Kabel und Server entlastet.

**Teil D:** Zu erwarten sind sechs Adressen: dreimal `fw` (je `.1`) sowie `admin`, `guest` und `web`. Meldet `nmap -sn` im Gastnetz und in der DMZ *jede* Adresse als vorhanden, hat `fw` geantwortet: Das Regelwerk, mit dem OpenBSD ausgeliefert wird, weist unpassende Pakete im Namen des Ziels ab, und nmap hält die Absage für ein Lebenszeichen. Mit `nmap -sn -PE` fragt es nur per Ping, und die Liste stimmt. Auf allen Debian-Maschinen ist SSH offen, auf `web` zusätzlich Port 3000. Auch auf `fw` ist SSH offen, und zwar von *jedem* Netz aus, also auch aus dem Gastnetz. Das ist ein Befund, den du in Kapitel @setting-up-pf behebst. Dienste, die auf `web` nur an `127.0.0.1` lauschen, zeigt `ss`, aber nicht nmap.

**Teil E:** Beim SYN-Scan folgt auf das `[S.]` von `web` ein `[R]` von `admin`, die Verbindung wird abgebrochen. Mit `-sT` kommt der Handshake zustande, erst danach wird getrennt. Außerdem wechseln nun die Quellports.

</details>

### So prüfst du deine Lösung

- Zu jedem Fall gibt es eine Datei, in der man den Verlauf an den Flags erkennt.
- Du kannst begründen, warum in Teil C zwei Messpunkte nicht gereicht hätten.
- Für einen offenen und einen geschlossenen Port kannst du Anfrage und Antwort eines Scans im Mitschnitt zeigen.
- Die Mitschnitte sind nach der Übung gelöscht. Im Labor wäre das nicht nötig, aber es ist eine gute Gewohnheit.

## Zusammenfassung

- Überlege zuerst, wo der Verkehr vorbeikommt, und miss dann.
- `tcpdump` zeichnet auf, Wireshark und `tshark` werten aus.
- Die Flags erzählen den Verlauf: `[S]`, `[S.]`, `[.]` heißt gelungen, `[S]`, `[R.]` heißt abgelehnt, wiederholtes `[S]` heißt keine Antwort.
- Ein leerer Mitschnitt beweist nichts ohne Gegenprobe.
- HTTPS verbirgt Inhalte, aber nicht, wer mit wem spricht.
- Ein Scan hinterlässt deutliche Spuren: eine Quelle, viele Ports, kurze Zeit.
- Zeichne so wenig auf wie möglich und lösche es nach der Klärung.

### Kontrollfragen

1. Warum siehst du auf deinem Rechner nicht den Verkehr zwischen zwei Kollegen, obwohl alle am selben Switch hängen?
2. Du filterst mit `tcp port 80` und siehst nichts. Nenne drei mögliche Gründe.
3. Warum steht bei einem HTTPS-Abruf der Name der Website trotzdem im Mitschnitt?
4. Auf dem Server kommt das `[S]` an, und er antwortet mit `[S.]`. Der Client wiederholt trotzdem sein `[S]`. Wo suchst du?

<details>
<summary>Antworten</summary>

1. Der Switch leitet Pakete nur an den Anschluss des Empfängers weiter.
2. Falsche Schnittstelle, der Dienst benutzt einen anderen Port, die Seite wird über HTTPS geladen, oder es wird gerade gar nichts gesendet.
3. Der Client nennt den Namen, bevor die Verschlüsselung beginnt, damit der Server das passende Zertifikat auswählen kann.
4. Auf dem Rückweg vom Server zum Client: Route des Servers, Firewall in dieser Richtung oder ein zweiter Router, der die Antwort bekommt.

</details>

### Neue Begriffe

Paket, Mitschnitt, Mitschnittfilter, Anzeigefilter, Promiscuous Mode, Metadaten. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Du kannst jetzt messen, was in einem Netz erreichbar ist und was wirklich darüber läuft. In Kapitel @planning-firewalls legst du fest, was erreichbar sein *soll*. Der Unterschied zwischen beidem ist die Arbeit einer Firewall.

## Quellen {-}

1. tcpdump: Handbuch und Filtersprache, <https://www.tcpdump.org/manpages/>
2. Wireshark User’s Guide, <https://www.wireshark.org/docs/wsug_html_chunked/>

<!-- translated from 22a8d358d90c487d344f9537c4163ad2ddc48132 -->
