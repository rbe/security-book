# Netzwerk und Kommandozeile

**Lernziel:** Nach diesem Kapitel kannst du auf Linux, Windows, macOS und OpenBSD Adressen, Routen, offene Ports und die zugehörigen Programme anzeigen und beurteilen.

**Voraussetzungen:** Kapitel @permission. Du brauchst deinen eigenen Rechner, für die Übung dazu ein Telefon oder einen zweiten Rechner im selben Netz.

> **Zum Stand:** Die Befehle aus der Übersicht in Abschnitt @four-questions-four-systems liefen (außer `ping` unter Windows und macOS) im Dezember 2026 auf Linux, Windows 11, Windows Server 2025, macOS 26 und OpenBSD 8.0. Die gezeigten Linux-Ausgaben stammen aus einem Nachbau des Büronetzes und können bei dir in Einzelheiten abweichen.

## Der Dienst, den niemand bestellt hat {#the-service-nobody-ordered}

Im Planungsbüro soll ein neuer Netzwerkdrucker eingerichtet werden. Jonas sieht bei der Gelegenheit nach, welche Programme auf dem kleinen Büroserver auf Verbindungen warten. Er rechnet mit zwei: der Dateifreigabe und dem Fernzugang. Er findet sieben. Eines davon ist eine Datenbank, die ein früherer Praktikant für ein Projekt installiert hat. Das Projekt ist seit drei Jahren beendet, die Datenbank läuft noch immer, und sie nimmt Verbindungen aus dem ganzen Netz an.

Niemand hat etwas falsch bedient. Es hat nur niemand nachgesehen. Genau dieses Nachsehen ist Thema dieses Kapitels. Du brauchst dafür keine Spezialwerkzeuge, denn jedes Betriebssystem bringt die nötigen Befehle mit. Was du brauchst, ist ein Bild davon, was die Ausgaben bedeuten.

## Wie Rechner miteinander sprechen {#how-computers-talk-to-each-other}

### Vier Schichten

Eine Nachricht im Netz ist verpackt wie ein Brief in mehreren Umschlägen. Jeder Umschlag beantwortet eine andere Frage, und auf jeder Station wird nur der äußere geöffnet, den diese Station lesen muss.

![Vier Schichten vom Kabel bis zur Anwendung mit Protokollen und Werkzeugen](../images/layers.de.svg)

*Abbildung: Vier Schichten, ihre Fragen und die Werkzeuge, mit denen man sie untersucht.*

| Schicht | Frage | Beispiel |
|---|---|---|
| **Anwendung** (application) | Was wird gesagt? | „Schick mir die Startseite“ (HTTP, Hypertext Transfer Protocol) |
| **Transport** (transport) | An welches Programm? | TCP, Port 443 |
| **Internet** (internet) | An welchen Rechner? | `192.168.10.10` |
| **Netzzugang** (link) | An welche Karte im selben Netz? | Die Hardwareadresse der Netzwerkkarte, kurz **MAC-Adresse** (media access control) |

Bei einer Störung fragst du dich von unten nach oben durch: Ist das Kabel dran? Hat der Rechner eine Adresse? Ist der andere Rechner erreichbar? Lauscht dort ein Programm? Antwortet es sinnvoll? Wer oben anfängt, sucht den Fehler im Webserver, obwohl der Stecker gezogen ist.

Auch Schutzmaßnahmen wirken auf bestimmten Schichten. Ein Paketfilter wie pf liest vor allem Internet- und Transportschicht. Er sieht, *dass* jemand mit Port 443 spricht, aber nicht, *worüber*.

### Das OSI-Modell mit sieben Schichten

In Handbüchern, Angeboten und Prüfungen begegnet dir eine feinere Einteilung. Das **OSI-Modell** (Open Systems Interconnection) der Normungsorganisation ISO teilt dieselbe Strecke in sieben Schichten, von 1 am Kabel bis 7 an der Anwendung [3].

![Links die sieben OSI-Schichten, rechts daneben die vier Schichten aus Abbildung @layers, dazu Dateneinheiten und Beispiele](../images/osi-model.de.svg)

*Abbildung: Die vier Schichten fassen die sieben zusammen: oben drei zu einer, unten zwei zu einer.*

| Nr. | Schicht | Aufgabe | Dateneinheit | Beispiele |
|---|---|---|---|---|
| 7 | **Application** (Anwendung) | Programmen Zugang zu den Diensten im Netz geben | Daten | HTTP, DNS, SMTP, SSH, Webproxy |
| 6 | **Presentation** (Darstellung) | Daten übersetzen, komprimieren und verschlüsseln, damit beide Seiten dasselbe verstehen | Daten | Zeichensätze, MIME, JPEG, TLS (siehe unten) |
| 5 | **Session** (Sitzung) | Ein Gespräch zwischen Programmen beginnen, ordnen und beenden | Daten | NetBIOS, RPC |
| 4 | **Transport** (Transport) | Daten von Ende zu Ende an das richtige Programm bringen, bei TCP vollständig und in der richtigen Reihenfolge | Segment (TCP), Datagramm (UDP) | TCP, UDP, SCTP |
| 3 | **Network** (Vermittlung) | Mit logischen Adressen den Weg durch mehrere Netze finden | Paket (packet) | IP, ICMP, OSPF, Router |
| 2 | **Data Link** (Sicherung) | Daten im selben Netz von Karte zu Karte bringen und Übertragungsfehler erkennen | Frame (Rahmen) | Ethernet, WLAN, Switch |
| 1 | **Physical** (Bitübertragung) | Bits als Strom, Licht oder Funkwellen übertragen | Bit, Symbol | Kupfer, Glasfaser, Funk, Hub, Repeater |

Die englischen Namen stehen vorn, weil Fachleute auch auf Deutsch vom „Network Layer“ oder von „Layer 3“ sprechen. *Sicherung* führt außerdem in die Irre: Schicht 2 schützt die Daten vor Übertragungsfehlern. Gegen einen Angreifer hilft das nicht.

Auf dem Weg nach unten bekommt jede Nachricht einen Umschlag nach dem anderen. Das heißt **Kapselung** (encapsulation). Ein TCP-Segment steckt in einem IP-Paket und dieses in einem Ethernet-Frame. Der Oberbegriff für alle diese Einheiten ist **PDU** (protocol data unit). Segment, Paket und Frame benutzt auch der Internetstandard in diesem Sinn [4]. Im Alltag heißt oft alles „Paket“, auch in diesem Buch.

Einige Kürzel aus der Tabelle begegnen dir später wieder, andere nur in Handbüchern:

| Kürzel | Ausgeschrieben | Wozu es dient |
|---|---|---|
| SMTP | Simple Mail Transfer Protocol | E-Mails an den nächsten Mailserver geben |
| MIME | Multipurpose Internet Mail Extensions | Angeben, was eine Mail oder Webseite enthält: Text, Bild, Anhang |
| TLS | Transport Layer Security | Verbindungen verschlüsseln, siehe Kapitel @cryptography |
| NetBIOS | Network Basic Input/Output System | Ältere Schnittstelle für Namen und Sitzungen in Windows-Netzen |
| RPC | remote procedure call | Eine Funktion auf einem anderen Rechner aufrufen |
| SCTP | Stream Control Transmission Protocol | Seltener Verwandter von TCP, vor allem in Telefonnetzen |
| ICMP | Internet Control Message Protocol | Meldungen des Netzes, zum Beispiel für `ping` |
| OSPF | Open Shortest Path First | Damit teilen Router einander ihre Wege mit |

Ein Hub oder Repeater frischt nur das Signal auf und gibt es an alle weiter. Ein Switch dagegen liest die Zieladresse im Frame.

Das OSI-Modell beschreibt, welche Aufgaben es gibt. Es ist kein Bauplan für Programme. Das Internet folgt dem einfacheren Modell mit vier Schichten [4], und deshalb passen manche Protokolle nicht genau in ein OSI-Fach. TLS zum Beispiel sitzt zwischen Transport und Anwendung und wird je nach Lehrbuch der Schicht 5 oder 6 zugeordnet. Hier steht es bei 6, weil Verschlüsseln dort zu den Aufgaben zählt. Darüber zu streiten lohnt sich nur in der Prüfung.

Im Alltag brauchst du vor allem die Nummern:

- Ein **Layer-2-Switch** kennt nur Hardwareadressen. Ein **Layer-3-Switch** kann zusätzlich zwischen Netzen vermitteln wie ein Router.
- Eine **Layer-3/4-Firewall** entscheidet nach Adresse und Port, so wie pf.
- Eine **Layer-7-Firewall** liest mit, was in der Anfrage steht. Bei verschlüsselten Verbindungen kann sie das nur, wenn sie die Verschlüsselung selbst aufmacht.

Sagt jemand, der Fehler liege auf „Schicht 8“, ist der Mensch vor dem Bildschirm gemeint. In der Norm steht sie nicht.

Dieses Buch rechnet weiter mit vier Schichten und nennt die OSI-Nummer, wo sie üblich ist. In Kapitel @common-attacks siehst du, auf welcher Schicht welcher Angriff ansetzt.

### Adressen und Netze

Eine **IPv4-Adresse** besteht aus vier Zahlen zwischen 0 und 255. Der Zusatz hinter dem Schrägstrich sagt, wie viele Bits davon das Netz bezeichnen. Bei `192.168.10.20/24` gehören die ersten 24 Bits, also die ersten drei Zahlen, zum Netz. Alle Adressen von `192.168.10.0` bis `192.168.10.255` liegen im selben Netz und erreichen einander direkt.

Drei Bereiche sind für private Netze reserviert und werden im Internet nicht weitergeleitet:

| Bereich | Schreibweise | Typische Verwendung |
|---|---|---|
| `10.0.0.0` bis `10.255.255.255` | `10.0.0.0/8` | Firmen, Hochschulen, das Labor in Teil @part-3 |
| `172.16.0.0` bis `172.31.255.255` | `172.16.0.0/12` | Firmen, Container |
| `192.168.0.0` bis `192.168.255.255` | `192.168.0.0/16` | Router für zu Hause und kleine Büros |

Das Planungsbüro benutzt `192.168.10.0/24`. Diese Adressen begegnen dir in den Beispielen von Teil @part-2 immer wieder. In deinem Netz lauten sie anders:

| Adresse | Gerät |
|---|---|
| `192.168.10.1` | Router |
| `192.168.10.10` | Büroserver mit der Dateifreigabe |
| `192.168.10.20` | Rechner von Jonas |
| `192.168.10.21` | Rechner von Mira |
| `192.168.10.50` | Drucker |

Der Nachfolger von IPv4 heißt **IPv6** (Internet Protocol version 6). Seine Adressen sind viel länger, zum Beispiel `2001:db8::10`. Für dieses Kapitel musst du dir zwei Dinge merken. Erstens sind die meisten Geräte heute über IPv4 *und* IPv6 erreichbar. Wer nur das eine absichert, lässt eine Tür offen. Zweitens vergibt sich jedes Gerät von selbst eine Adresse, die mit `fe80::` beginnt und nur im eigenen Netz gilt.

Die Adresse `127.0.0.1` (bei IPv6 `::1`) heißt **Loopback**. Sie bezeichnet immer den eigenen Rechner. Ein Programm, das nur dort lauscht, ist von außen nicht erreichbar.

### Routen

Will ein Rechner jemanden außerhalb des eigenen Netzes erreichen, schickt er das Paket an einen Vermittler, das **Gateway**. Welches das ist, steht in der **Routingtabelle** (routing table). Meist gibt es darin eine Standardroute (default route), die für alles gilt, was nicht genauer geregelt ist. Zu Hause und im kleinen Büro zeigt sie auf den Router. Handbücher nennen dieses Gateway *default gateway*.

### Ports

Auf einem Rechner laufen viele Programme gleichzeitig. Damit eine Nachricht beim richtigen ankommt, trägt sie eine **Portnummer** zwischen 0 und 65535. Ein Webserver wartet üblicherweise an Port 443, ein SSH-Server (Secure Shell, Fernzugang zur Kommandozeile) an Port 22. Man sagt, das Programm **lauscht** (listening) an diesem Port.

Die Zuordnung ist eine Verabredung, kein Zwang. Ein Webserver kann auch an Port 2222 lauschen. Verlass dich deshalb nie allein auf die Nummer.

### TCP und UDP

Die beiden wichtigsten Transportprotokolle unterscheiden sich wie ein Telefonat und eine Postkarte.

**TCP** (Transmission Control Protocol) baut zuerst eine Verbindung auf. Das geschieht in drei Schritten, dem **TCP-Handshake**: Der eine fragt an (SYN, synchronize), der andere bestätigt und fragt zurück (SYN-ACK), der erste bestätigt (ACK, acknowledge). Danach sorgt TCP dafür, dass alles vollständig und in der richtigen Reihenfolge ankommt.

![Der TCP-Handshake in drei Schritten sowie die Antworten bei geschlossenem und gefiltertem Port](../images/tcp-handshake.de.svg)

*Abbildung: Drei mögliche Verläufe eines Verbindungsaufbaus. An ihnen erkennt nmap später den Zustand eines Ports.*

Präge dir die drei Verläufe ein. Alles, was in diesem Buch mit Scans und Firewalls zu tun hat, baut darauf auf:

- **Jemand lauscht:** Es kommt ein SYN-ACK zurück.
- **Niemand lauscht:** Es kommt sofort eine Ablehnung zurück (RST, reset). Der Rechner ist also da.
- **Eine Firewall verwirft das Paket:** Es kommt nichts zurück. Der Absender wartet und versucht es mehrmals.

**UDP** (User Datagram Protocol) verschickt einzelne Nachrichten ohne Verbindungsaufbau und ohne Bestätigung. Das ist schnell und genügt für DNS-Anfragen, Sprache oder Video. Es macht UDP aber schwieriger zu prüfen: Bleibt eine Antwort aus, kann das vieles bedeuten.

### DNS

Menschen merken sich Namen, Rechner brauchen Adressen. **DNS** (Domain Name System) übersetzt zwischen beiden. Fällt DNS aus, scheint oft „das Internet kaputt“ zu sein, obwohl nur die Übersetzung fehlt. Für die Sicherheit ist DNS aus zwei Gründen interessant: Wer die Antworten fälscht, lenkt Menschen auf falsche Server. Und wer die Anfragen mitliest, weiß, wohin jemand will, selbst wenn die eigentliche Verbindung verschlüsselt ist.

## Keine Angst vor der Kommandozeile {#do-not-fear-the-command-line}

Die Kommandozeile hat drei Vorteile, die für dieses Buch zählen. Befehle lassen sich aufschreiben und wiederholen. Sie funktionieren über eine Fernverbindung. Und ihre Ausgabe lässt sich filtern und vergleichen.

### So liest du Befehle in diesem Buch

| Zeichen am Zeilenanfang | Bedeutung |
|---|---|
| `$` | Normaler Benutzer auf Linux, macOS oder OpenBSD |
| `#` | Administrator (`root`) auf diesen Systemen |
| `PS>` | PowerShell auf Windows |

Das Zeichen selbst tippst du nicht mit. Zeilen ohne Zeichen sind Ausgaben. Für Befehle mit `#` stellst du auf Linux und macOS `sudo` voran, auf OpenBSD `doas`. `doas` braucht dafür einmalig die Datei `/etc/doas.conf`, zum Beispiel mit der Zeile `permit persist :wheel`. Mehr dazu steht in Abschnitt @the-seven-steps. Bis dahin, und auf einem Debian ohne `sudo`, wirst du mit `su -` und dem Passwort von `root` zum Administrator. Auf Windows öffnest du die PowerShell „als Administrator“.

Neben jedem Befehl und jeder Datei steht, wohin sie gehören: zuerst der Rechner, zum Beispiel `web` aus dem Labor in Teil @part-3, dann das Betriebssystem, dann das Programm. Fehlt der Rechner, passt der Befehl auf jeden mit diesem System. `admin/web` heißt: ein Teil auf dem einen, ein Teil auf dem anderen.

### Vier Werkzeuge für jede Gelegenheit

**Hilfe.** `man ss` öffnet das Handbuch zu `ss`. In der PowerShell heißt es `Get-Help Get-NetTCPConnection`. Zeigt sie nur eine Kurzfassung, lädt `Update-Help` als Administrator die ausführlichen Texte nach. Gewöhne dir an, unbekannte Optionen nachzuschlagen, bevor du einen Befehl aus dem Netz ausführst.

**Weiterreichen.** Der senkrechte Strich `|` gibt die Ausgabe eines Befehls an den nächsten weiter: `ss -tln | grep 443` zeigt nur Zeilen mit „443“.

**Speichern.** `>` schreibt die Ausgabe in eine Datei: `ss -tuln > ports.txt`. Vorsicht, eine vorhandene Datei wird dabei ersetzt. `>>` hängt an.

**Vergleichen.** `diff old.txt new.txt` zeigt, was sich geändert hat. Zusammen mit dem Speichern wird daraus eine einfache, aber wirksame Überwachung.

> **Praxistipp:** Kopiere keinen Befehl, den du nicht verstehst, in ein Fenster mit Administratorrechten. Das gilt auch für Befehle aus diesem Buch.

## Vier Fragen, vier Systeme {#four-questions-four-systems}

Bei jedem unbekannten Rechner stellen sich dieselben Fragen. Nur die Befehle heißen anders.

### Frage 1: Welche Adressen habe ich?

| System | Befehl |
|---|---|
| Linux | `ip -br addr` |
| Windows | `Get-NetIPAddress` |
| macOS | `ifconfig` |
| OpenBSD | `ifconfig` |

Auf dem Büroserver, einem Linux-Rechner, sieht das so aus:

```console {on="Debian 13"}
$ ip -br addr
lo               UNKNOWN        127.0.0.1/8
ens18            UP             192.168.10.10/24
```

`lo` ist die Loopback-Schnittstelle, `ens18` die Netzwerkkarte. `UP` bedeutet eingeschaltet. Das `UNKNOWN` bei `lo` ist normal, denn Loopback hat kein Kabel, dessen Zustand man angeben könnte.

Findest du mehr Adressen als erwartet, geh der Sache nach. Häufige harmlose Gründe sind VPN-Programme und Container. Ein weiterer Grund kann ein zweites Netz sein, von dem niemand wusste.

### Frage 2: Wohin gehen meine Pakete?

| System | Befehl |
|---|---|
| Linux | `ip route` |
| Windows | `Get-NetRoute -AddressFamily IPv4` |
| macOS | `netstat -rn -f inet` |
| OpenBSD | `route -n show -inet` |

```console {on="Debian 13"}
$ ip route
default via 192.168.10.1 dev ens18
192.168.10.0/24 dev ens18 proto kernel scope link src 192.168.10.10
```

Die erste Zeile ist die Standardroute: Alles Unbekannte geht an `192.168.10.1`, also an den Router. Die zweite sagt, dass das eigene Netz direkt erreichbar ist.

Auf Linux kannst du auch nach einem bestimmten Ziel fragen. Auf dem Rechner von Jonas ergibt das für ein Nachbargerät und für eine Adresse im Internet:

```console {on="Debian 13"}
$ ip route get 192.168.10.10
192.168.10.10 dev ens18 src 192.168.10.20 uid 1000
$ ip route get 192.0.2.10
192.0.2.10 via 192.168.10.1 dev ens18 src 192.168.10.20 uid 1000
```

Zum Büroserver geht es direkt, ins Internet über (`via`) den Router. Merk dir den Unterschied: Was direkt geht, kommt an keiner Firewall im Router vorbei. Auf macOS und OpenBSD leistet `route -n get 192.0.2.10` dasselbe.

### Frage 3: Wer lauscht auf meinem Rechner?

Das ist die wichtigste der vier Fragen. Jeder lauschende Dienst ist eine Tür.

| System | Befehl |
|---|---|
| Linux | `ss -tulpn` als `root` |
| Windows | `Get-NetTCPConnection -State Listen` |
| macOS | `lsof -nP -iTCP -sTCP:LISTEN` als `root` |
| OpenBSD | `netstat -ln -f inet` und `fstat` |

Bei `ss` stehen die Buchstaben für: `t` TCP, `u` UDP, `l` nur lauschende, `p` Programm anzeigen, `n` Zahlen statt Namen. Der Büroserver liefert, um einige Zeilen gekürzt:

```console {on="Debian 13"}
# ss -tulpn
Netid State  Recv-Q Send-Q Local Address:Port Peer Address:PortProcess
tcp   LISTEN 0      200          0.0.0.0:5432      0.0.0.0:*    users:(("postgres",pid=7313,fd=6))
tcp   LISTEN 0      50           0.0.0.0:445       0.0.0.0:*    users:(("smbd",pid=7304,fd=27))
tcp   LISTEN 0      128          0.0.0.0:22        0.0.0.0:*    users:(("sshd",pid=7301,fd=6))
```

`smbd` ist die Dateifreigabe, `sshd` der Fernzugang und `postgres` die Datenbank des Praktikanten. Entscheidend ist die Spalte *Local Address*. Sie sagt, für wen die Tür offen ist:

| Angabe | Bedeutung |
|---|---|
| `127.0.0.1:5432` | Nur vom eigenen Rechner erreichbar |
| `192.168.10.10:445` | Nur über diese eine Adresse erreichbar |
| `0.0.0.0:22` | Über alle IPv4-Adressen des Rechners erreichbar |
| `[::]:22` oder `*:22` | Über alle Adressen erreichbar, auf den meisten Systemen einschließlich IPv4 |

Eine Datenbank, die nur ein Programm auf demselben Rechner benutzt, gehört auf `127.0.0.1`. Steht dort `0.0.0.0`, ist sie für das ganze Netz offen. Genau das war das Problem im Planungsbüro.

Auf Windows zeigt die Ausgabe nur die Nummer des Prozesses. Mit einer kleinen Erweiterung bekommst du auch den Namen:

```console {on="Windows 11"}
PS> Get-NetTCPConnection -State Listen |
      Select-Object LocalAddress, LocalPort,
        @{n='Program'; e={(Get-Process -Id $_.OwningProcess).ProcessName}} |
      Sort-Object LocalPort
```

Der Befehl kennt nur TCP [1]. Für UDP gibt es `Get-NetUDPEndpoint`.

Auf OpenBSD zeigt `netstat -ln -f inet` die lauschenden Ports, aber nicht das Programm. Das verrät `fstat`, das alle offenen Dateien und Verbindungen mit Benutzer und Programm auflistet [2]:

```console {on="OpenBSD 8.0"}
# fstat | grep internet
```

Suche in der Ausgabe nach der Portnummer hinter dem Doppelpunkt.

### Frage 4: Mit wem spricht mein Rechner gerade?

| System | Befehl |
|---|---|
| Linux | `ss -tpn state established` als `root` |
| Windows | `Get-NetTCPConnection -State Established` |
| macOS | `lsof -nP -iTCP -sTCP:ESTABLISHED` als `root` |
| OpenBSD | `netstat -n -f inet` |

Auf einem Arbeitsplatzrechner ist diese Liste lang, weil Browser und Programme ständig Verbindungen offen halten. Interessant wird sie auf Servern. Ein Druckserver, der eine dauerhafte Verbindung zu einer unbekannten Adresse im Ausland hält, verdient eine Erklärung.

### Alles auf einen Blick

| Aufgabe | Linux | Windows | macOS | OpenBSD |
|---|---|---|---|---|
| Adressen | `ip -br addr` | `Get-NetIPAddress` | `ifconfig` | `ifconfig` |
| Routen | `ip route` | `Get-NetRoute` | `netstat -rn` | `route -n show` |
| Lauschende Dienste | `ss -tulpn` | `Get-NetTCPConnection` | `lsof -i` | `netstat -ln` |
| Erreichbarkeit | `ping` | `ping` | `ping` | `ping` |
| Einen Port prüfen | `nc -vz` | `Test-NetConnection` | `nc -vz` | `nc -vz` |
| Namen auflösen | `dig` oder `host` | `Resolve-DnsName` | `dig` | `dig` oder `host` |
| Weg verfolgen | `tracepath` | `tracert` | `traceroute` | `traceroute` |

## Einen einzelnen Port von außen prüfen {#checking-a-single-port-from-outside}

Bisher hast du *auf* dem Rechner nachgesehen. Ob ein Dienst wirklich erreichbar ist, erfährst du nur von außen, denn dazwischen kann eine Firewall stehen.

Das Programm `nc` (Netcat) baut eine Verbindung zu einem Port auf. Mit `-z` schließt es sie sofort wieder, `-v` erklärt das Ergebnis, `-w` begrenzt die Wartezeit in Sekunden. Versucht man es an einem Port, an dem niemand lauscht, kommt die Antwort augenblicklich:

```console {on="Debian 13"}
$ nc -vz -w 3 192.168.10.10 8080
nc: connect to 192.168.10.10 port 8080 (tcp) failed: Connection refused
```

Verwirft unterwegs eine Firewall die Pakete, dauert es bis zum Ablauf der Wartezeit:

```console {on="Debian 13"}
$ nc -vz -w 3 192.168.10.10 443
nc: connect to 192.168.10.10 port 443 (tcp) timed out: Operation now in progress
```

*Connection refused* heißt: Der Rechner ist erreichbar, aber hinter dieser Tür wohnt niemand. *Timed out* heißt: Jemand hat die Anfrage verschluckt. Schon mit diesen beiden Meldungen kannst du viele Störungen eingrenzen.

Auf Windows heißt der Befehl:

```console {on="Windows 11"}
PS> Test-NetConnection 192.168.10.10 -Port 443
```

Achte in der Ausgabe auf die Zeile `TcpTestSucceeded`.

## Nötig oder unnötig? {#needed-or-not}

Eine Liste lauschender Dienste ist erst der Anfang. Zu jedem Eintrag gehören fünf Fragen:

1. **Welches Programm ist das?** Kennst du den Namen nicht, sieh im Handbuch oder in der Paketverwaltung nach. Auf Debian verrät `dpkg -S $(which sshd)`, zu welchem Paket ein Programm gehört.
2. **Wozu wird es gebraucht, und von wem?** „War schon immer da“ ist keine Antwort.
3. **Muss es im Netz lauschen?** Oft genügt `127.0.0.1`.
4. **Muss jeder im Netz es erreichen?** Wenn nicht, ist das ein Fall für die Firewall.
5. **Wer hält es aktuell?** Ein Dienst ohne Zuständigen ist ein Risiko.

Bleibt nach Frage 2 keine Antwort, schalte den Dienst ab. Warte eine Woche, ob sich jemand meldet. Entferne ihn erst danach.

| System | Dienst anhalten und nicht mehr starten |
|---|---|
| Linux mit systemd | `systemctl disable --now NAME` |
| Windows | `Stop-Service NAME; Set-Service NAME -StartupType Disabled` |
| macOS | Für mitgelieferte Dienste die Systemeinstellungen, Bereich „Freigaben“ |
| OpenBSD | `rcctl stop NAME; rcctl disable NAME` |

Mach das niemals auf einem Server, über dessen Fernzugang du gerade arbeitest, ohne einen zweiten Weg hinein. Wer `sshd` anhält, während er per SSH angemeldet ist, merkt es spätestens beim nächsten Verbindungsversuch.

## Übung: Bestandsaufnahme

**Ziel:** eine bewertete Liste aller lauschenden Dienste auf deinem eigenen Rechner und eine Tür, die du selbst geöffnet und wieder geschlossen hast.

**Schritt 1: Vorhersage (5 Minuten).** Schreibe *vor* dem Nachsehen auf, welche Dienste du auf deinem Rechner erwartest. Vergleiche danach mit der Wirklichkeit.

**Schritt 2: Eigener Rechner (15 Minuten).** Führe den Befehl aus Frage 3 aus und trage jeden Dienst ein:

```text
| Port | Protokoll | Adresse | Programm | Wozu? | Nötig? | Von wo erreichbar? |
|------|-----------|---------|----------|-------|--------|--------------------|
|      |           |         |          |       |        |                    |
```

Betreust du einen Server, auf dem du dich anmelden darfst, wiederhole das dort.

**Schritt 3: Eine eigene Tür öffnen (15 Minuten).** Finde mit Frage 1 die Adresse deines Rechners heraus. Lass dann `nc` an Port 8000 lauschen, auf Linux und macOS so:

```console {on="Linux, macOS"}
$ nc -l 8000
```

Auf Windows übernimmt das PowerShell. Fragt die Firewall dabei nach, erlaube den Zugriff für *private* Netze:

```console {on="Windows 11"}
PS> $door = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Any, 8000)
PS> $door.Start()
PS> $door.Pending()
```

`Pending()` antwortet mit `True`, sobald jemand vor der Tür steht. Suche die neue Tür in einem zweiten Fenster mit dem Befehl aus Frage 3. Tippe danach auf einem Telefon im selben WLAN `http://ADDRESS:8000` in den Browser, mit der Adresse deines Rechners. Eine Seite erscheint nicht, denn niemand antwortet. Was siehst du im Fenster von `nc`?

**Schritt 4: Dieselbe Tür, nur für dich (10 Minuten).** Beende `nc` mit Strg+C und lass es nur auf Loopback lauschen:

```console {on="Linux, macOS"}
$ nc -l 127.0.0.1 8000
```

Auf Windows schließt du zuerst mit `$door.Stop()` und ersetzt dann `Any` durch `Loopback`. Schreibe auf, was du erwartest. Versuche es dann erneut mit dem Telefon und danach im Browser des Rechners selbst mit `http://127.0.0.1:8000`. Schließe die Tür am Ende.

**Schritt 5: Entscheiden (10 Minuten).** Beantworte die fünf Fragen aus Abschnitt @needed-or-not für die drei Dienste, die dich am meisten überrascht haben.

**Schritt 6: Aufheben.** Speichere die Ausgabe mit Datum im Dateinamen, zum Beispiel `ports-2026-12-22.txt`. In einem Monat vergleichst du mit `diff`, auf Windows mit `Compare-Object`.

<details>
<summary>Lösungshinweise</summary>

**Zu Schritt 3:** Das Telefon stellt sich vor. Im Fenster von `nc` erscheint seine Anfrage, darunter die Zeile `GET / HTTP/1.1` und der Name des Browsers. So wenig braucht es, um einen Dienst im Netz anzubieten. Bleibt das Fenster leer, sind beide Geräte vielleicht nicht im selben Netz, etwa weil das Telefon im Gast-WLAN steckt. Oder die Firewall deines Rechners lässt niemanden herein. Um sie geht es in Kapitel @host-firewalls.

**Zu Schritt 4:** Das Telefon scheitert, der Rechner selbst kommt durch. In der Liste steht jetzt `127.0.0.1:8000` statt `0.0.0.0:8000` oder `*:8000`. Mit `nc -vz` von einem zweiten Rechner aus lautet die Meldung *Connection refused*, als liefe dort gar nichts. Wer nur von außen misst, sieht einen solchen Dienst nicht.

**Zu Schritt 5:** Auf Arbeitsplatzrechnern überraschen oft Dienste zum Auffinden von Geräten im Netz (mDNS an UDP-Port 5353), Druckdienste (Port 631) und Freigaben von Spiel- oder Musikprogrammen. Unter Windows gehören die Ports 135 und 445 zum System. Abschalten solltest du sie nicht unüberlegt, begrenzen kannst du sie mit der Firewall in Kapitel @host-firewalls.

</details>

### So prüfst du deine Lösung

- Jeder Eintrag hat ein benanntes Programm. „Unbekannt“ ist erlaubt, aber nur mit einem Datum, bis wann du es klärst.
- Du kannst für jeden Dienst sagen, ob er auf allen Adressen oder nur auf Loopback lauscht.
- Deine Vorhersage aus Schritt 1 steht daneben.
- An Port 8000 lauscht nichts mehr.

## Zusammenfassung

- Das Netz arbeitet in Schichten. Suche Fehler von unten nach oben.
- Das OSI-Modell zählt sieben Schichten, das Internet kommt mit vier aus. Die Nummern 2, 3, 4 und 7 begegnen dir ständig.
- Eine Adresse führt zum Rechner, ein Port zum Programm.
- Ein Verbindungsversuch kennt drei Verläufe: angenommen, abgelehnt oder keine Antwort.
- Auf jedem System stellst du dieselben vier Fragen: Adressen, Routen, lauschende Dienste, bestehende Verbindungen.
- `0.0.0.0` heißt: für alle offen. `127.0.0.1` heißt: nur für mich.
- Lauschen und erreichbar sein sind zwei verschiedene Dinge. Prüfe innen *und* außen.
- Ein Dienst, dessen Zweck niemand kennt, wird abgeschaltet.

### Kontrollfragen

1. `nc` meldet *Connection refused*. Ist der Zielrechner eingeschaltet?
2. Eine Datenbank lauscht auf `127.0.0.1:5432`. Kann ein Kollege vom Nachbarrechner aus zugreifen?
3. Warum genügt es nicht, einen Rechner nur für IPv4 abzusichern?
4. Du findest einen Dienst an Port 443. Ist es sicher ein Webserver?
5. Ein Händler bietet dir eine „Layer-7-Firewall“ an. Was sieht sie, das ein Paketfilter nicht sieht?

<details>
<summary>Antworten</summary>

1. Ja, in aller Regel. Die Ablehnung hat jemand gesendet, meist der Rechner selbst. Manche Firewalls lehnen allerdings stellvertretend ab.
2. Nein. Diese Adresse ist nur vom selben Rechner aus erreichbar.
3. Viele Geräte sind zusätzlich über IPv6 erreichbar. Eine Regel, die nur IPv4 kennt, wirkt dort nicht.
4. Nein. Die Zuordnung von Port und Dienst ist nur eine Verabredung. Wie man den tatsächlichen Dienst bestimmt, zeigt Kapitel @nmap.
5. Den Inhalt der Anfrage, zum Beispiel die aufgerufene Seite. Der Paketfilter sieht nur Adressen und Ports. Bei HTTPS sieht aber auch die Layer-7-Firewall nur dann hinein, wenn sie die Verschlüsselung selbst aufmacht.

</details>

### Neue Begriffe

OSI-Modell, Kapselung, PDU, MAC-Adresse, Gateway, Port, Protokoll, TCP-Handshake, UDP, Lauschender Dienst, Route, DNS, IPv6, Loopback. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Du weißt jetzt, welche Türen es gibt. Kapitel @cryptography beschäftigt sich mit den Schlössern: wie Verschlüsselung funktioniert, woran man einen echten Server erkennt und warum ein Passwort allein selten genügt.

## Quellen {-}

1. Microsoft: Get-NetTCPConnection, <https://learn.microsoft.com/en-us/powershell/module/nettcpip/get-nettcpconnection>
2. OpenBSD-Handbuchseiten netstat(1) und fstat(1), <https://man.openbsd.org/netstat.1>, <https://man.openbsd.org/fstat.1>
3. ITU-T: Empfehlung X.200, Information technology, Open Systems Interconnection, Basic Reference Model: The basic model, Juli 1994, wortgleich mit ISO/IEC 7498-1:1994, <https://www.itu.int/ITU-T/recommendations/rec.aspx?rec=2820>
4. IETF: RFC 1122, Requirements for Internet Hosts, Communication Layers, Abschnitte 1.1.3 und 1.3.3, Oktober 1989, <https://datatracker.ietf.org/doc/html/rfc1122>

Zum Weiterlesen: OpenBSD FAQ, Teil 6: Networking, <https://www.openbsd.org/faq/faq6.html>.

<!-- translated from 1d8300693e108419dce0d0a76415db99abefe89c -->
