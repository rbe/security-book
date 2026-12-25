# Das eigene Netz mit nmap prüfen

**Lernziel:** Nach diesem Kapitel kannst du ein Bestandsverzeichnis deines Netzes erstellen und jeden von nmap gemeldeten Portzustand deuten.

**Voraussetzungen:** Kapitel @erlaubnis, @netzwerk-und-kommandozeile und @netzverkehr-analysieren. Gescannt wird nur, was dir gehört oder wofür du eine schriftliche Erlaubnis hast. Geübt wird im Labor, das du in Kapitel @labor aufbaust, am Anfang von Teil III.

## Wie viele Geräte hast du?

Jonas soll für die Versicherung des Planungsbüros angeben, wie viele Geräte im Netz sind. Zwölf Rechner, ein Server, zwei Drucker, der Router: sechzehn, schreibt er. Zur Sicherheit scannt er das Büronetz, diesmal nur das eigene und mit Zustimmung der Chefin. Es antworten einunddreißig.

Dabei sind Telefone, ein Fernseher im Besprechungsraum, die Klimasteuerung, ein vergessener Funkverstärker und eine Kamera, die der Vormieter hängen ließ. Jedes davon ist ein kleiner Computer mit Software, die niemand aktualisiert.

Was man nicht kennt, kann man nicht schützen. Ein **Bestandsverzeichnis** (asset inventory) ist deshalb der Ausgangspunkt fast aller Sicherheitskonzepte. Das Werkzeug dafür heißt **nmap**. Es verschickt Pakete an viele Adressen und Ports und schließt aus den Antworten, wer da ist und was dort läuft.

## Was ein Portscan tut

Ein **Portscan** (port scan) fragt der Reihe nach viele Ports eines Rechners ab. Du kennst das Prinzip aus Kapitel @netzwerk-und-kommandozeile. Eine Verbindungsanfrage hat drei mögliche Verläufe. nmap macht daraus **Portzustände**:

![Anfrage und Antwort bei den Zuständen offen, geschlossen und gefiltert](../images/portzustaende.svg)

*Abbildung: nmap sieht nur die Antwort. Der Zustand ist eine Schlussfolgerung.*

| Zustand | Beobachtung | Bedeutung |
|---|---|---|
| **open** | SYN-ACK | Ein Programm nimmt Verbindungen an |
| **closed** | RST | Rechner erreichbar, aber kein Programm an diesem Port |
| **filtered** | Keine Antwort oder eine Fehlermeldung unterwegs | Etwas verhindert, dass nmap den Port erreicht |
| **open\|filtered** | Keine Antwort bei UDP | Nicht unterscheidbar |

Zwei weitere Zustände, `unfiltered` und `closed|filtered`, kommen nur bei besonderen Scanarten vor [1].

Zwei Punkte werden oft missverstanden:

**Die Zustände beschreiben die Sicht von hier und jetzt.** Derselbe Port kann von `admin` aus offen und von `gast` aus gefiltert sein. Schreibe zu jedem Scan dazu, *von wo* er kam.

**„Geschlossen“ ist kein Schutz, sondern Zufall.** Niemand lauscht *gerade*. Startet morgen jemand ein Programm an diesem Port, ist er offen. Bei „gefiltert“ (filtered) steht jemand davor. Diesen Unterschied brauchst du in den Kapiteln @firewalls-planen und @pf-einrichten, um die Wirkung deiner Firewall zu belegen.

## Erster Schritt: Wer ist da?

Die **Hosterkennung** (host discovery) sucht Rechner, ohne Ports zu prüfen:

```console
# nmap -sn 10.10.30.0/24
Nmap scan report for 10.10.30.1
Host is up (0.000034s latency).
Nmap scan report for 10.10.30.10
Host is up (0.000017s latency).
Nmap done: 256 IP addresses (2 hosts up) scanned in ...
```

Im eigenen Netz fragt nmap dafür nach den Hardwareadressen (ARP). Darauf antwortet praktisch jedes Gerät, auch wenn es `ping` ignoriert. Über Router hinweg geht das nicht. Dort verschickt nmap mehrere Arten von Anfragen und verlässt sich auf eine Antwort.

Manche Rechner beantworten keine davon und wirken abgeschaltet. Mit `-Pn` überspringst du die Erkennung und behandelst alle Adressen als vorhanden. Das dauert bei ganzen Netzen lange, hilft aber bei einem bestimmten Ziel hinter einer Firewall.

Willst du vorher nur sehen, *welche* Adressen betroffen wären, benutze `-sL`. Dieser Aufruf listet die Ziele auf, ohne ihnen etwas zu schicken. Er ist die beste Versicherung gegen Tippfehler:

```console
$ nmap -sL -n 10.10.30.0/28
```

## Zweiter Schritt: Welche Türen gibt es?

```console
# nmap -sS --reason -p 22,80,443,8080 10.10.30.10
PORT     STATE  SERVICE    REASON
22/tcp   open   ssh        syn-ack ttl 63
80/tcp   open   http       syn-ack ttl 63
443/tcp  open   https      syn-ack ttl 63
8080/tcp closed http-proxy reset ttl 63
```

Gewöhne dir `--reason` an. Die letzte Spalte nennt die Beobachtung, aus der nmap den Zustand ableitet: `syn-ack` für offen, `reset` für geschlossen. So kannst du das Ergebnis nachvollziehen.

Die Spalte *SERVICE* ist an dieser Stelle nur geraten. nmap schlägt die Portnummer in einer Liste nach.

### Scanarten

| Option | Name | Was geschieht | Rechte |
|---|---|---|---|
| `-sS` | **SYN-Scan** | Fragt an und bricht nach der Antwort ab, die Verbindung kommt nie zustande | Administrator |
| `-sT` | Connect-Scan | Baut die Verbindung vollständig auf | Normaler Benutzer |
| `-sU` | UDP-Scan | Schickt UDP-Pakete | Administrator |

Der SYN-Scan ist schnell und die Voreinstellung für Administratoren. Ohne Administratorrechte weicht nmap von selbst auf den Connect-Scan aus. Dieser hinterlässt auf dem Ziel eher Einträge in den Protokollen, weil eine echte Verbindung zustande kommt.

### Welche Ports?

Ohne Angabe prüft nmap die 1000 häufigsten TCP-Ports. Das genügt für einen Überblick, übersieht aber Dienste an ungewöhnlichen Nummern. Juice Shop an Port 3000 wird gefunden, ein Dienst an Port 48123 nicht.

| Option | Bedeutung |
|---|---|
| `-F` | Nur die 100 häufigsten Ports |
| `-p 22,443` | Nur diese |
| `-p 1-1024` | Ein Bereich |
| `-p-` | Alle 65535 |
| `--top-ports 200` | Die 200 häufigsten |

Prüfe wichtige Rechner wenigstens einmal mit `-p-`. Genau dort verstecken sich die vergessenen Dienste.

### Der schwierige Fall UDP

Bei UDP bedeutet Schweigen fast nichts. Offene Dienste antworten oft nur auf eine Frage, die sie verstehen, und eine Firewall schweigt auch:

```console
# nmap -sU --reason -p 53,161 10.10.30.10
PORT    STATE  SERVICE REASON
53/udp  closed domain  port-unreach ttl 63
161/udp closed snmp    port-unreach ttl 63
```

Hier war es eindeutig, denn der Rechner hat ausdrücklich gemeldet, dass die Ports nicht erreichbar sind. Bleibt die Meldung aus, steht dort `open|filtered`. UDP-Scans dauern außerdem lange, weil viele Systeme solche Meldungen nur in begrenzter Zahl verschicken. Beschränke dich auf wenige wichtige Ports, etwa 53 (DNS), 123 (Zeit, NTP), 161 (Verwaltung von Netzgeräten, SNMP) und 1194 oder 51820 (VPN).

## Dritter Schritt: Was steckt dahinter?

Die **Versionserkennung** (version detection) spricht mit dem Dienst und vergleicht seine Antworten mit einer Datenbank:

```console
# nmap -sV -p 22,80,443 10.10.30.10
PORT    STATE SERVICE  VERSION
22/tcp  open  ssh      OpenSSH 9.6p1 Ubuntu 3ubuntu13.20 (Ubuntu Linux; protocol 2.0)
80/tcp  open  http     SimpleHTTPServer 0.6 (Python 3.13.18)
443/tcp open  ssl/http SimpleHTTPServer 0.6 (Python 3.13.18)
```

Aus „irgendetwas an Port 80“ ist ein bestimmtes Programm in einer bestimmten Version geworden. Mit dieser Angabe kannst du nach bekannten Schwachstellen suchen. Wie das geht, zeigt Kapitel @schwachstellen.

Vertraue der Version nicht blind. Linux-Distributionen übernehmen Fehlerbehebungen oft in ältere Versionen, ohne die Hauptnummer zu ändern. Ein OpenSSH 9.6 mit dem Zusatz `3ubuntu13.20` kann also Korrekturen enthalten, die nach der Nummer 9.6 fehlen müssten.

Mit `-O` versucht nmap zusätzlich, das **Betriebssystem** zu erkennen (OS detection). Das Ergebnis ist eine Schätzung und bei Geräten hinter einer Firewall oft falsch.

## Vierter Schritt: genauer nachfragen mit Skripten

nmap bringt rund 600 kleine Programme mit, die gezielte Fragen stellen. Sie heißen zusammen **Nmap Scripting Engine** (NSE). `-sC` führt eine Standardauswahl aus, mit `--script` wählst du selbst:

```console
# nmap --script ssl-cert,http-title -p 443 10.10.30.10
443/tcp open  https
| ssl-cert: Subject: commonName=web.labor.example
| Subject Alternative Name: DNS:web.labor.example, IP Address:10.10.30.10
| Issuer: commonName=web.labor.example
| Public Key type: ec
| Public Key bits: 256
| Not valid after:  2027-01-21T15:03:18
```

Im eigenen Netz sind zum Beispiel diese Skripte nützlich:

| Skript | Frage |
|---|---|
| `ssl-cert` | Welche Zertifikate laufen bald ab? |
| `ssl-enum-ciphers` | Welche TLS-Versionen und Verfahren sind noch erlaubt? |
| `ssh2-enum-algos` | Welche Verfahren bietet der SSH-Server an? |
| `http-title` | Welche Weboberflächen gibt es? |
| `smb-protocols` | Spricht die Dateifreigabe noch veraltete Versionen? |

Die Skripte sind in Kategorien eingeteilt. Harmlos sind `default` und `safe`. Vorsicht gilt bei `intrusive`, `brute`, `dos` und `exploit`: Sie können Dienste stören, Konten sperren oder Schwachstellen ausnutzen. Sieh dir ein unbekanntes Skript vorher an:

```console
$ nmap --script-help ssl-enum-ciphers
```

## Rücksicht nehmen

Ein Scan ist für ein modernes System harmlos. Es gibt aber Geräte, die auf ungewohnte Anfragen mit einem Absturz reagieren: alte Drucker, Steuerungen von Maschinen, Medizintechnik, Laborgeräte. So verlor das Haus in Kapitel @erlaubnis seinen Drucker.

- **Taste dich heran.** Erst `-sn`, dann wenige Ports, dann mehr, zuletzt Skripte.
- **Nimm empfindliche Geräte aus.** `--exclude 10.10.10.50` lässt eine Adresse aus.
- **Drossle.** `-T2` ist langsamer als die Voreinstellung `-T3`. Von `-T5` solltest du die Finger lassen, denn das Ergebnis wird dabei auch ungenauer.
- **Kündige an.** Wer die Überwachung betreut, sollte Zeitpunkt und Herkunft kennen.
- **Sei erreichbar,** solange der Scan läuft.

## So sieht ein Scan von der anderen Seite aus

Jetzt wechselst du die Rolle. Schneide auf `web` nur die eingehenden Verbindungsanfragen mit:

```console
# tcpdump -ni ens18 'tcp[tcpflags] & (tcp-syn|tcp-ack) == tcp-syn'
```

Scanne dann von `admin` aus mit `nmap -F 10.10.30.10`. Auf `web` erscheinen:

```text
15:06:25.596167 IP 10.10.10.10.40896 > 10.10.30.10.554: Flags [S], win 1024, length 0
15:06:25.596180 IP 10.10.10.10.40896 > 10.10.30.10.445: Flags [S], win 1024, length 0
15:06:25.596182 IP 10.10.10.10.40896 > 10.10.30.10.110: Flags [S], win 1024, length 0
15:06:25.596184 IP 10.10.10.10.40896 > 10.10.30.10.53: Flags [S], win 1024, length 0
```

In unserem Nachbau kamen so rund 100 Anfragen in Sekundenbruchteilen an. Drei Merkmale verraten den Scan:

1. **Eine Quelle, viele Ports, sehr kurze Zeit.** Kein Mensch und kein gewöhnliches Programm verhält sich so.
2. **Immer derselbe Quellport,** hier `40896`. Normale Verbindungen benutzen jedes Mal einen neuen.
3. **Eine ungewöhnliche Fenstergröße.** `win 1024` ist typisch für den SYN-Scan von nmap, normale Verbindungen beginnen meist mit deutlich größeren Werten.

Merkmal 1 ist das verlässlichste, weil sich die anderen leicht ändern lassen. Es hat aber eine Schwäche: Wer langsam scannt, etwa einen Port pro Minute, fällt darunter nicht auf. In Kapitel @ueberwachen baust du daraus eine Alarmregel und triffst diese Abwägung selbst.

Und was tut man gegen Scans aus dem Internet? Wenig, denn sie gehören zum Grundrauschen. Sorge dafür, dass sie nichts finden, und verwende die Energie auf das, was tatsächlich offen ist.

## Vom Scan zum Bestandsverzeichnis

Ein einzelner Scan ist ein Schnappschuss. Wertvoll wird er durch Wiederholung. Speichere die Ergebnisse deshalb immer:

```console
# nmap -sS -sV -oA bestand-2026-12-22 10.10.10.0/24 10.10.20.0/24 10.10.30.0/24
```

`-oA` schreibt drei Dateien: eine zum Lesen (`.nmap`), eine zum Durchsuchen (`.gnmap`) und eine für Programme (`.xml`). Zwei Zeitpunkte vergleichst du mit `ndiff`. Auf Debian steckt es in einem eigenen Paket:

```console
$ ndiff bestand-2026-11-22.xml bestand-2026-12-22.xml
```

Zeilen mit einem Minus sind verschwunden, Zeilen mit einem Plus neu. Jedes Plus braucht eine Erklärung.

Das Verzeichnis selbst braucht nur wenige Spalten:

| Adresse | Gerät | Zuständig | Dienste | Nötig? | Zuletzt geprüft |
|---|---|---|---|---|---|
| `10.10.30.10` | `web`, Debian 13 | Jonas | SSH, Übungsanwendung | ja, Labor | 22.12.2026 |

Trage unter *Zuständig* immer einen Namen ein. Ein Gerät, für das niemand zuständig ist, bekommt keine Updates. Die Kamera des Vormieters wurde noch am selben Tag abgehängt.

> **Vorsicht:** Ein solches Verzeichnis ist für Angreifer Gold wert. Lege es nicht auf ein Netzlaufwerk, das alle lesen können.

## Übung: Bestand und Gegenprobe

Schalte auf `fw` die Weiterleitung wieder ein, wie in Kapitel @netzverkehr-analysieren.

**Teil A: Das Labor erfassen (30 Minuten).** Erstelle von `admin` aus ein Bestandsverzeichnis aller drei Labornetze. Gehe in den vier Schritten vor und notiere zu jedem Schritt, was du neu erfahren hast.

**Teil B: Beide Seiten (20 Minuten).** Führe auf `web` den Mitschnitt aus Abschnitt @so-sieht-ein-scan-von-der-anderen-seite-aus durch, während du von `admin` aus scannst. Markiere im Mitschnitt je eine Anfrage an einen offenen und an einen geschlossenen Port und dazu die Antworten. Wiederhole den Scan mit `-sT`. Was ist jetzt anders?

**Teil C: Innen und außen vergleichen (15 Minuten).** Vergleiche das Ergebnis für `web` mit der Liste aus Kapitel @netzwerk-und-kommandozeile, die du dort *auf* der Maschine mit `ss` erstellt hast. Stimmen sie überein? Wenn nicht, warum?

**Teil D: Dein eigenes Netz (30 Minuten, freiwillig).** Wiederhole Teil A in deinem Heimnetz, wenn alle Betroffenen einverstanden sind. Beginne mit `-sL` und `-sn`. Finde zu jedem Gerät heraus, was es ist.

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Zu erwarten sind sechs Adressen: dreimal `fw` (je `.1`) sowie `admin`, `gast` und `web`. Auf allen Debian-Maschinen ist SSH offen, auf `web` zusätzlich Port 3000. Auch auf `fw` ist SSH offen, und zwar von *jedem* Netz aus, also auch aus dem Gastnetz. Das ist ein Befund, den du in Kapitel @pf-einrichten behebst.

**Teil B:** Beim SYN-Scan folgt auf das `[S.]` von `web` ein `[R]` von `admin`, die Verbindung wird abgebrochen. Mit `-sT` kommt der Handshake zustande, erst danach wird getrennt. Außerdem wechseln nun die Quellports.

**Teil C:** Dienste, die auf `web` nur an `127.0.0.1` lauschen, zeigt `ss`, aber nicht nmap. Umgekehrt sollte nmap nichts zeigen, was `ss` nicht kennt. Taucht so etwas auf, antwortet jemand anderes für diese Adresse, und du solltest dringend herausfinden, wer.

</details>

### So prüfst du deine Lösung

- Jede Zeile im Verzeichnis hat einen Zuständigen.
- Du hast notiert, von welchem Netz aus gescannt wurde.
- Für einen offenen und einen geschlossenen Port kannst du Anfrage und Antwort im Mitschnitt zeigen.

## Zusammenfassung

- Man kann nur schützen, was man kennt. Ein Bestandsverzeichnis mit Zuständigen ist der Anfang.
- nmap leitet Zustände aus Antworten ab. `--reason` zeigt, aus welcher.
- Offen heißt: jemand lauscht. Geschlossen heißt: gerade niemand. Gefiltert heißt: etwas steht davor.
- Vorgehen in vier Schritten: Hosts, Ports, Versionen, Skripte.
- Ein Ergebnis gilt nur für den Ort, von dem aus gescannt wurde.
- Ein Scan hinterlässt deutliche Spuren: eine Quelle, viele Ports, kurze Zeit.
- Der Vergleich zweier Scans sagt mehr als jeder einzelne.

### Kontrollfragen

1. Ein Port ist von innen `open`, von außen `filtered`. Ist das ein Widerspruch?
2. Warum ist `closed` aus Sicht der Verteidigung weniger beruhigend als `filtered`?
3. nmap meldet an Port 8080 den Dienst `http-proxy`. Wie sicher ist das?
4. Dein Scan aller Ports findet auf einem Server einen unbekannten Dienst an Port 48123. Was tust du als Nächstes?

<details>
<summary>Antworten</summary>

1. Nein. So soll es sein, wenn eine Firewall den Dienst nach außen abschirmt.
2. Geschlossen ist der Port nur, solange dort kein Programm läuft. Ein gefilterter Port bleibt auch dann unerreichbar, wenn jemand versehentlich einen Dienst startet.
3. Ohne `-sV` gar nicht. nmap hat nur die übliche Bedeutung der Portnummer nachgeschlagen.
4. Auf dem Server mit `ss -tulpn` das zugehörige Programm bestimmen und die fünf Fragen aus Abschnitt @nötig-oder-unnötig stellen. Findet sich das Programm dort nicht, ist das ein ernster Hinweis auf einen Einbruch.

</details>

### Neue Begriffe

Hosterkennung, Portscan, SYN-Scan, Versionserkennung, Betriebssystemerkennung, Nmap Scripting Engine, Gefilterter Port, Bestandsverzeichnis. Kurze Erklärungen stehen im Glossar (Kapitel @glossar).

### Ausblick

Du kannst jetzt messen, was in einem Netz erreichbar ist. In Kapitel @firewalls-planen legst du fest, was erreichbar sein *soll*. Der Unterschied zwischen beidem ist die Arbeit einer Firewall.

## Quellen {-}

1. Nmap Reference Guide, Port Scanning Basics, <https://nmap.org/book/man-port-scanning-basics.html>
2. Nmap Reference Guide, Port Scanning Techniques, <https://nmap.org/book/man-port-scanning-techniques.html>
3. Nmap Reference Guide, Options Summary, <https://nmap.org/book/man-briefoptions.html>
4. Nmap Network Scanning, Legal Issues, <https://nmap.org/book/legal-issues.html>

Die gezeigten Ausgaben stammen aus einem Nachbau des Labornetzes mit nmap 7.94 und sind gekürzt.
