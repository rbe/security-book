# Was ist in meinem Netz? Bestandsaufnahme mit nmap

**Lernziel:** Nach diesem Kapitel kannst du dein eigenes Netz absuchen, daraus ein Bestandsverzeichnis erstellen und jeden von nmap gemeldeten Portzustand deuten.

**Voraussetzungen:** Kapitel @permission und @network-and-command-line. Gescannt wird nur, was dir gehört oder wofür du eine schriftliche Erlaubnis hast. Halte deshalb die Geräteliste und die Testerlaubnis aus Kapitel @permission bereit.

> **Zum Stand:** Die gezeigten Ausgaben stammen aus einem Nachbau des Büronetzes mit nmap 7.95 auf Debian 13 vom Dezember 2026. Sie sind gekürzt.

## Wie viele Geräte hast du? {#how-many-devices-do-you-have}

Jonas soll für die Versicherung des Planungsbüros angeben, wie viele Geräte im Netz sind. Zwölf Rechner, ein Server, zwei Drucker, der Router: sechzehn, schreibt er. Zur Sicherheit scannt er das Büronetz, diesmal nur das eigene und mit Zustimmung der Chefin. Es antworten einunddreißig.

Dabei sind Telefone, ein Fernseher im Besprechungsraum, die Klimasteuerung, ein vergessener Funkverstärker und eine Kamera, die der Vormieter hängen ließ. Jedes davon ist ein kleiner Computer mit Software, die niemand aktualisiert.

Was man nicht kennt, kann man nicht schützen. Ein **Bestandsverzeichnis** (asset inventory) ist deshalb der Ausgangspunkt fast aller Sicherheitskonzepte. Das Werkzeug dafür heißt **nmap**. Es verschickt Pakete an viele Adressen und Ports und schließt aus den Antworten, wer da ist und was dort läuft.

nmap gehört nicht zur Grundausstattung. Du installierst es auf dem Rechner, *von dem aus* du suchst:

| System | Installation |
|---|---|
| Debian, Ubuntu | `sudo apt install nmap` |
| macOS mit Homebrew | `brew install nmap` |
| Windows | das Programm von <https://nmap.org>. `winget` kannte im Dezember 2026 nur die alte Version 7.80 |
| OpenBSD | `pkg_add nmap` |

Steht vor einem Befehl in diesem Kapitel ein `#`, braucht er Administratorrechte. Unter Windows öffnest du dafür PowerShell als Administrator.

## Was ein Portscan tut {#what-a-port-scan-does}

Ein **Portscan** (port scan) fragt der Reihe nach viele Ports eines Rechners ab. Du kennst das Prinzip aus Kapitel @network-and-command-line. Eine Verbindungsanfrage hat drei mögliche Verläufe. nmap macht daraus **Portzustände**:

![Anfrage und Antwort bei den Zuständen offen, geschlossen und gefiltert](../images/port-states.de.svg)

*Abbildung: nmap sieht nur die Antwort. Der Zustand ist eine Schlussfolgerung.*

| Zustand | Beobachtung | Bedeutung |
|---|---|---|
| **open** | SYN-ACK | Ein Programm nimmt Verbindungen an |
| **closed** | RST | Rechner erreichbar, aber kein Programm an diesem Port |
| **filtered** | Keine Antwort oder eine Fehlermeldung unterwegs | Etwas verhindert, dass nmap den Port erreicht |
| **open\|filtered** | Keine Antwort bei UDP | Nicht unterscheidbar |

Zwei weitere Zustände, `unfiltered` und `closed|filtered`, kommen nur bei besonderen Scanarten vor [1].

Zwei Punkte werden oft missverstanden:

**Die Zustände beschreiben die Sicht von hier und jetzt.** Derselbe Port kann vom Schreibtisch aus offen und vom Gast-WLAN aus gefiltert sein. Schreibe zu jedem Scan dazu, *von wo* er kam.

**„Geschlossen“ ist kein Schutz, sondern Zufall.** Niemand lauscht *gerade*. Startet morgen jemand ein Programm an diesem Port, ist er offen. Bei „gefiltert“ (filtered) steht jemand davor. Diesen Unterschied brauchst du in Kapitel @host-firewalls, um die Wirkung deiner Firewall zu belegen.

## Erster Schritt: Wer ist da? {#step-one-who-is-there}

Die **Hosterkennung** (host discovery) sucht Rechner, ohne Ports zu prüfen:

```console {on="Debian 13, nmap"}
# nmap -sn 192.168.10.0/24
Nmap scan report for 192.168.10.1
Host is up (0.000066s latency).
MAC Address: 3C:37:12:5A:0E:91 (AVM Audiovisuelles Marketing und Computersysteme GmbH)
Nmap scan report for 192.168.10.10
Host is up (0.0000080s latency).
MAC Address: 18:66:DA:7C:19:D4 (Dell)
Nmap scan report for 192.168.10.50
Host is up (0.000029s latency).
MAC Address: 00:1B:A9:C4:02:6F (Brother industries)
...
Nmap done: 256 IP addresses (5 hosts up) scanned in 28.01 seconds
```

Welches Netz du angeben musst, weißt du aus Frage 1 in Kapitel @network-and-command-line: die eigene Adresse, am Ende eine Null und dahinter `/24`, wenn dein Netz so groß ist wie dieses.

In der Zeile `MAC Address` steht in Klammern, welchem Hersteller diese Hardwareadresse zugeteilt ist. Das ist oft der beste Hinweis, worum es sich handelt: Ein Druckerhersteller verkauft selten Kameras. Telefone und Tablets melden sich dagegen häufig mit einer zufälligen Adresse, die zu keinem Hersteller passt. Sie tun das, damit man sie nicht wiedererkennt.

Im eigenen Netz fragt nmap dafür nach den Hardwareadressen (ARP). Darauf antwortet praktisch jedes Gerät, auch wenn es `ping` ignoriert. Über Router hinweg geht das nicht. Dort verschickt nmap mehrere Arten von Anfragen und verlässt sich auf eine Antwort.

Manche Rechner beantworten keine davon und wirken abgeschaltet. Mit `-Pn` überspringst du die Erkennung und behandelst alle Adressen als vorhanden. Das dauert bei ganzen Netzen lange, hilft aber bei einem bestimmten Ziel hinter einer Firewall.

Willst du vorher nur sehen, *welche* Adressen betroffen wären, benutze `-sL`. Dieser Aufruf listet die Ziele auf, ohne ihnen etwas zu schicken. Er ist die beste Versicherung gegen Tippfehler:

```console {on="Debian 13, nmap"}
$ nmap -sL -n 192.168.10.0/28
```

## Zweiter Schritt: Welche Türen gibt es? {#step-two-which-doors-are-there}

```console {on="Debian 13, nmap"}
# nmap -sS --reason -p 22,80,443,445 192.168.10.10
PORT    STATE  SERVICE      REASON
22/tcp  open   ssh          syn-ack ttl 64
80/tcp  closed http         reset ttl 64
443/tcp closed https        reset ttl 64
445/tcp open   microsoft-ds syn-ack ttl 64
```

Gewöhne dir `--reason` an. Die letzte Spalte nennt die Beobachtung, aus der nmap den Zustand ableitet: `syn-ack` für offen, `reset` für geschlossen. So kannst du das Ergebnis nachvollziehen.

Die Spalte *SERVICE* ist an dieser Stelle nur geraten. nmap schlägt die Portnummer in einer Liste nach.

### Scanarten

| Option | Name | Was geschieht | Rechte |
|---|---|---|---|
| `-sS` | **SYN-Scan** | Fragt an und bricht nach der Antwort ab, die Verbindung kommt nie zustande | Administrator |
| `-sT` | Connect-Scan | Baut die Verbindung vollständig auf | Normaler Benutzer |
| `-sU` | UDP-Scan | Schickt UDP-Pakete | Administrator |

Der SYN-Scan ist schnell und die Voreinstellung für Administratoren [2]. Ohne Administratorrechte weicht nmap von selbst auf den Connect-Scan aus. Dieser hinterlässt auf dem Ziel eher Einträge in den Protokollen, weil eine echte Verbindung zustande kommt.

### Welche Ports?

Ohne Angabe prüft nmap die 1000 häufigsten TCP-Ports. Das genügt für einen Überblick, übersieht aber Dienste an ungewöhnlichen Nummern. Die Datenbank an Port 5432 wird gefunden, ein Dienst an Port 48123 nicht.

| Option | Bedeutung |
|---|---|
| `-F` | Nur die 100 häufigsten Ports |
| `-p 22,443` | Nur diese |
| `-p 1-1024` | Ein Bereich |
| `-p-` | Alle 65535 |
| `--top-ports 200` | Die 200 häufigsten |

Weitere Optionen stehen in der Übersicht des Handbuchs [3]. Prüfe wichtige Rechner wenigstens einmal mit `-p-`. Genau dort verstecken sich die vergessenen Dienste.

### Der schwierige Fall UDP

Bei UDP bedeutet Schweigen fast nichts. Offene Dienste antworten oft nur auf eine Frage, die sie verstehen, und eine Firewall schweigt auch:

```console {on="Debian 13, nmap"}
# nmap -sU --reason -p 53,161 192.168.10.10
PORT    STATE  SERVICE REASON
53/udp  closed domain  port-unreach ttl 64
161/udp closed snmp    port-unreach ttl 64
```

Hier war es eindeutig, denn der Rechner hat ausdrücklich gemeldet, dass die Ports nicht erreichbar sind. Bleibt die Meldung aus, steht dort `open|filtered`. UDP-Scans dauern außerdem lange, weil viele Systeme solche Meldungen nur in begrenzter Zahl verschicken. Beschränke dich auf wenige wichtige Ports, etwa 53 (DNS), 123 (Zeit, NTP), 161 (Verwaltung von Netzgeräten, SNMP) und 1194 oder 51820 (VPN).

## Dritter Schritt: Was steckt dahinter? {#step-three-what-is-behind-them}

Die **Versionserkennung** (version detection) spricht mit dem Dienst und vergleicht seine Antworten mit einer Datenbank:

```console {on="Debian 13, nmap"}
# nmap -sV -p 22,445,5432 192.168.10.10
PORT     STATE SERVICE     VERSION
22/tcp   open  ssh         OpenSSH 10.0p2 Debian 7+deb13u4 (protocol 2.0)
445/tcp  open  netbios-ssn Samba smbd 4
5432/tcp open  postgresql  PostgreSQL DB 9.6.0 or later
```

Aus „irgendetwas an Port 22“ ist ein bestimmtes Programm in einer bestimmten Version geworden. Bei den beiden anderen weiß nmap das Programm, aber die Version nur ungefähr. Und an Port 5432 steht sie wieder, die Datenbank des Praktikanten. Mit solchen Angaben sucht man nach bekannten Schwachstellen. Wie das geht, zeigt Kapitel @vulnerabilities.

Vertraue der Version nicht blind. Linux-Distributionen übernehmen Fehlerbehebungen oft in ältere Versionen, ohne die Hauptnummer zu ändern. Ein OpenSSH 10.0 mit dem Zusatz `7+deb13u4` kann also Korrekturen enthalten, die nach der Nummer 10.0 fehlen müssten.

Mit `-O` versucht nmap zusätzlich, das **Betriebssystem** zu erkennen (OS detection). Das Ergebnis ist eine Schätzung und bei Geräten hinter einer Firewall oft falsch.

## Vierter Schritt: genauer nachfragen mit Skripten {#step-four-a-closer-look-with-scripts}

nmap bringt rund 600 kleine Programme mit, die gezielte Fragen stellen. Sie heißen zusammen **Nmap Scripting Engine** (NSE). `-sC` führt eine Standardauswahl aus, mit `--script` wählst du selbst:

```console {on="Debian 13, nmap"}
# nmap --script smb-protocols -p 445 192.168.10.10
445/tcp open  microsoft-ds

Host script results:
| smb-protocols:
|   dialects:
|     2:0:2
|     2:1:0
|     3:0:0
|     3:0:2
|_    3:1:1
```

Gefragt wurde, welche Fassungen des Protokolls die Dateifreigabe noch spricht. Stünde in der Liste `NT LM 0.12`, wäre die veraltete Fassung 1 noch eingeschaltet und gehörte abgeschaltet.

Im eigenen Netz sind zum Beispiel diese Skripte nützlich:

| Skript | Frage |
|---|---|
| `ssl-cert` | Welche Zertifikate laufen bald ab? |
| `ssl-enum-ciphers` | Welche TLS-Versionen und Verfahren sind noch erlaubt? |
| `ssh2-enum-algos` | Welche Verfahren bietet der SSH-Server an? |
| `http-title` | Welche Weboberflächen gibt es? |
| `smb-protocols` | Spricht die Dateifreigabe noch veraltete Versionen? |

Die Skripte sind in Kategorien eingeteilt. Harmlos sind `default` und `safe`. Vorsicht gilt bei `intrusive`, `brute`, `dos` und `exploit`: Sie können Dienste stören, Konten sperren oder Schwachstellen ausnutzen. Sieh dir ein unbekanntes Skript vorher an:

```console {on="Debian 13, nmap"}
$ nmap --script-help ssl-enum-ciphers
```

## Rücksicht nehmen {#being-considerate}

Ein Scan ist für ein modernes System harmlos. Es gibt aber Geräte, die auf ungewohnte Anfragen mit einem Absturz reagieren: alte Drucker, Steuerungen von Maschinen, Medizintechnik, Laborgeräte. So verlor das Haus in Kapitel @permission seinen Drucker. Das Handbuch von nmap nennt solche Abstürze selten, aber möglich, und rät, sich vorher eine Erlaubnis zu holen [4].

- **Taste dich heran.** Erst `-sn`, dann wenige Ports, dann mehr, zuletzt Skripte.
- **Nimm empfindliche Geräte aus.** `--exclude 192.168.10.50` lässt eine Adresse aus.
- **Drossle.** `-T2` ist langsamer als die Voreinstellung `-T3`. Von `-T5` solltest du die Finger lassen, denn das Ergebnis wird dabei auch ungenauer.
- **Kündige an.** Wer die Überwachung betreut, sollte Zeitpunkt und Herkunft kennen.
- **Sei erreichbar,** solange der Scan läuft.

## Vom Scan zum Bestandsverzeichnis {#from-the-scan-to-the-inventory}

Ein einzelner Scan ist ein Schnappschuss. Wertvoll wird er durch Wiederholung. Speichere die Ergebnisse deshalb immer:

```console {on="Debian 13, nmap"}
# nmap -sS -sV -oA inventory-2026-12-25 192.168.10.0/24
```

`-oA` schreibt drei Dateien: eine zum Lesen (`.nmap`), eine zum Durchsuchen (`.gnmap`) und eine für Programme (`.xml`). Zwei Zeitpunkte vergleichst du mit `ndiff`. Auf Debian steckt es in einem eigenen Paket:

```console {on="Debian 13, nmap"}
$ ndiff inventory-2026-11-25.xml inventory-2026-12-25.xml
 192.168.10.10, 18:66:DA:7C:19:D4:
-Not shown: 996 closed ports
+Not shown: 997 closed ports
 PORT     STATE SERVICE    VERSION
-5432/tcp open  postgresql PostgreSQL DB 9.6.0 or later
```

Zeilen mit einem Minus sind verschwunden, Zeilen mit einem Plus neu. Hier hat Jonas die alte Datenbank abgeschaltet, und der Vergleich belegt es. Jedes neue Gerät und jeder neue Port brauchen eine Erklärung.

Das Verzeichnis selbst braucht nur wenige Spalten:

| Adresse | Gerät | Zuständig | Dienste | Nötig? | Zuletzt geprüft |
|---|---|---|---|---|---|
| `192.168.10.10` | Büroserver, Debian 13 | Jonas | SSH, Dateifreigabe | ja | 25.12.2026 |
| `192.168.10.50` | Drucker im Flur | Mira | Drucken, Weboberfläche | ja | 25.12.2026 |

Trage unter *Zuständig* immer einen Namen ein. Ein Gerät, für das niemand zuständig ist, bekommt keine Updates. Die Kamera des Vormieters wurde noch am selben Tag abgehängt.

> **Vorsicht:** Ein solches Verzeichnis ist für Angreifer Gold wert. Lege es nicht auf ein Netzlaufwerk, das alle lesen können.

## Übung: Dein Netz auf einem Blatt

Ziel ist ein Bestandsverzeichnis deines eigenen Netzes, zu Hause oder im Büro. Alle Betroffenen wissen Bescheid, und im Büro liegt die Testerlaubnis unterschrieben vor.

**Teil A: Schätzen und zählen (20 Minuten).** Schreibe auf, wie viele Geräte du erwartest. Prüfe mit `-sL`, dass du die richtigen Adressen triffst, und suche dann mit `-sn`. Wie weit lagst du daneben? Wiederhole die Suche abends, wenn alle zu Hause sind, oder im Büro zur Mittagszeit.

**Teil B: Namen finden (30 Minuten).** Finde zu jeder Adresse heraus, welches Gerät es ist und wer sich darum kümmert. Hilfen sind der Hersteller hinter der Hardwareadresse, die Geräteliste in der Oberfläche deines Routers und der Stecker: Zieh ihn, und sieh nach, wer fehlt. Tu das nicht bei fremden oder gerade benutzten Geräten.

**Teil C: Türen zählen (30 Minuten).** Prüfe die Geräte aus Teil B, die deine Erlaubnis abdeckt, mit `nmap -F`, eines nach dem anderen. Empfindliche nimmst du aus. Wiederhole den Scan mit `-sV` bei den zwei Geräten mit den meisten offenen Ports. Trage alles in das Verzeichnis ein und beantworte die Spalte *Nötig?*.

**Teil D: Innen und außen vergleichen (15 Minuten).** Scanne deinen eigenen Rechner von einem *zweiten* aus. Vergleiche das Ergebnis mit der Liste aus Kapitel @network-and-command-line, die du dort *auf* dem Rechner erstellt hast. Stimmen sie überein? Wenn nicht, warum?

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Die meisten verschätzen sich nach unten. Vergessen werden Fernseher, Steckdosen, Lautsprecher, der Funkverstärker und die Telefone des Besuchs. Schlafende Geräte antworten nicht, deshalb lohnt sich der zweite Durchgang. Findet nmap nur dich selbst und den Router, sitzt du vielleicht im Gast-WLAN, und die Trennung wirkt.

**Teil B:** Bleibt ein Gerät übrig, das niemand kennt, sperre es im Router und warte, wer sich beschwert. Meldet sich niemand, ändere das WLAN-Passwort.

**Teil C:** Typisch für einen Drucker sind 80, 443, 515, 631 und 9100. Beim Router sind 53 und die Weboberfläche normal. Findest du an einem Gerät Port 23, das unverschlüsselte Telnet, gehört es abgeschaltet oder ausgetauscht.

**Teil D:** Dienste, die nur an `127.0.0.1` lauschen, zeigt `ss`, aber nicht nmap. Was `ss` zeigt und nmap als `filtered` meldet, hält die Firewall des Rechners zurück. Umgekehrt sollte nmap nichts zeigen, was `ss` nicht kennt. Taucht so etwas auf, antwortet jemand anderes für diese Adresse, und du solltest dringend herausfinden, wer.

</details>

### So prüfst du deine Lösung

- Jede Zeile im Verzeichnis hat einen Zuständigen.
- Du hast notiert, von welchem Netz aus gescannt wurde.
- Zu jedem offenen Port steht ein Zweck oder ein Datum, bis wann du ihn klärst.
- Die Ergebnisdatei hat ein Datum im Namen, und der nächste Durchgang steht im Kalender.

## Zusammenfassung

- Man kann nur schützen, was man kennt. Ein Bestandsverzeichnis mit Zuständigen ist der Anfang.
- nmap leitet Zustände aus Antworten ab. `--reason` zeigt, aus welcher.
- Offen heißt: jemand lauscht. Geschlossen heißt: gerade niemand. Gefiltert heißt: etwas steht davor.
- Vorgehen in vier Schritten: Hosts, Ports, Versionen, Skripte.
- Ein Ergebnis gilt nur für den Ort, von dem aus gescannt wurde.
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
4. Auf dem Server mit `ss -tulpn` das zugehörige Programm bestimmen und die fünf Fragen aus Abschnitt @needed-or-not stellen. Findet sich das Programm dort nicht, ist das ein ernster Hinweis auf einen Einbruch.

</details>

### Neue Begriffe

Hosterkennung, Portscan, SYN-Scan, Versionserkennung, Betriebssystemerkennung, Nmap Scripting Engine, Gefilterter Port, Bestandsverzeichnis. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Du weißt jetzt, was in deinem Netz steht. Einige der Geräte hängen dort nur, weil es für alles dasselbe WLAN gibt. In Kapitel @wifi bekommen sie eigene Netze, und du siehst nach, welche Türen der Router nach draußen offen lässt.

## Quellen {-}

1. Nmap Reference Guide, Port Scanning Basics, <https://nmap.org/book/man-port-scanning-basics.html>
2. Nmap Reference Guide, Port Scanning Techniques, <https://nmap.org/book/man-port-scanning-techniques.html>
3. Nmap Reference Guide, Options Summary, <https://nmap.org/book/man-briefoptions.html>
4. Nmap Network Scanning, Legal Issues, <https://nmap.org/book/legal-issues.html>

<!-- translated from 03f3f505dc572e4130a64d6201399396890f908d -->
