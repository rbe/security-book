# Überwachen und erkennen

**Lernziel:** Nach diesem Kapitel kannst du Protokolle zentral sammeln und eine Alarmregel anlegen, die nachweislich auslöst und im Alltag ruhig bleibt.

**Voraussetzungen:** Kapitel @traffic-analysis, @nmap, @running-pf und @hardening-servers. Kläre außerhalb des Labors vorab die Fragen aus Abschnitt @data-you-see-along-the-way, denn Überwachung betrifft immer auch Menschen.

> **Zum Stand:** Die Versuche mit Suricata wurden in einem Nachbau des Labornetzes mit den Versionen 7.0.3 und 7.0.10 durchgeführt. Der Alarmweg aus Abschnitt @from-the-alarm-to-the-human wurde mit OpenBSD 8.0 und Debian 13 in virtuellen Maschinen ausprobiert, einschließlich Neustart der Firewall. Die Protokollzone aus Abschnitt @collecting-centrally kam danach hinzu. Regeln, Nachweis und Alarmweg liefen mit ihr noch einmal, die Firewall auf OpenBSD 8.0, die übrigen Rechner als Netzwerk-Namensräume unter Debian 13. Die Befehle auf dem Proxmox-Host sind nicht ausgeführt. Der Köder aus Abschnitt @decoys-an-alarm-without-false-alarms lief auf einer einzelnen Maschine mit Debian 13, ohne den Weg über `loghost`.

## Die Warnung, die niemand sah {#the-warning-nobody-saw}

Am ersten Tag des Angriffs in Kapitel @university-network schlug auf einem Laborrechner der Virenschutz an. Die Meldung erschien auf dem Bildschirm *dieses* Rechners. Davor saß, aus der Ferne, der Angreifer. Er klickte sie weg. Bis das Rechenzentrum etwas bemerkte, vergingen sechs Tage.

Die Erkennung hatte funktioniert. Es fehlte der Weg von der Meldung zu einem Menschen, der etwas tun kann. Beim Überwachen geht es um diesen Weg:

> Etwas geschieht. Es wird aufgezeichnet. Die Aufzeichnung kommt an einen sicheren Ort. Jemand oder etwas erkennt das Auffällige. Ein Mensch erfährt es. Er weiß, was zu tun ist.

![Der Weg vom Ereignis über Protokoll, Sammelstelle und Regel zum Menschen](../images/log-paths.de.svg)

*Abbildung: Sechs Glieder einer Kette. Fehlt eines, sind die übrigen umsonst.*

## Was sich aufzuzeichnen lohnt {#what-is-worth-recording}

**Protokollierung** (logging) kostet Speicher, Zeit und Vertrauen. Beginne nicht mit der Frage „Was können wir alles aufzeichnen?“, sondern mit deiner Risikoliste aus Kapitel @risks: *Woran würde ich merken, dass Risiko 1 gerade eintritt?*

| Quelle | Aufzeichnen | Verrät |
|---|---|---|
| Anmeldungen (SSH, VPN, zentrale Anmeldung) | Erfolge **und** Fehlschläge | Rateversuche, ungewohnte Zeiten und Orte |
| Firewall | Gesperrtes zwischen internen Zonen | Jemand sucht Wege |
| Virenschutz | Jede Meldung | Der Fall von oben |
| Verwaltungsaktionen | Neue Konten, geänderte Rechte, angehaltene Dienste | Ein Angreifer richtet sich ein |
| DNS-Anfragen | Zusammengefasst | Verbindungen zu fremden Steuerrechnern (command and control, C2) |
| Datensicherung | Erfolg, Fehler, *Ausbleiben* | Die letzte Schicht bröckelt |

Die Fehlschläge zeichnen fast alle auf. Vergiss die Erfolge nicht: Interessant sind nicht die tausend falschen Passwörter, sondern das eine richtige danach.

### Wie lange aufheben?

Angreifer bleiben oft wochenlang unbemerkt. Wer nur sieben Tage aufhebt, findet den Anfang nicht mehr. Dem steht der Datenschutz entgegen. Ein verbreiteter Rahmen liegt bei etwa 90 Tagen. Diese Zahl nennt auch der Mindeststandard des BSI für die Bundesverwaltung, allerdings nur als Beispiel: Jede Einrichtung muss ihre Frist aus den Gesetzen und Verträgen ableiten, die für sie gelten, und danach löschen [1]. Halte es genauso. Lege Zweck, Dauer und Zugriffsrechte schriftlich fest, *bevor* du sammelst. Eine Vorlage dafür findest du in Kapitel @data-protection. Ob du eine Datenschutz-Folgenabschätzung brauchst, klärt Kapitel @requirements.

### Die Zeit

Ohne **Zeitabgleich** (time synchronization) lassen sich Ereignisse mehrerer Rechner nicht zu einer Geschichte zusammensetzen. Alle Systeme beziehen ihre Zeit aus derselben Quelle, und Protokolle tragen am besten die Weltzeit UTC (Coordinated Universal Time). Der Bericht aus der Fallstudie macht das vor.

## Wo die Protokolle liegen {#where-the-logs-are}

| System | Ort | Lesen mit |
|---|---|---|
| OpenBSD | `/var/log/authlog`, `daemon`, `messages`, dazu `pflog` | `tail -f`, `grep`, `tcpdump` |
| Linux mit systemd | Journal | `journalctl` |
| Windows | Ereignisanzeige | `Get-WinEvent` |
| macOS | Einheitliches Protokoll | `log show`, Konsole |

Einige nützliche Abfragen:

```console {on="Debian 13, OpenBSD 8.0"}
# journalctl -u ssh --since "1 hour ago"
# journalctl -p err -b
# grep 'Failed password' /var/log/authlog
```

Auf Windows fragst du nach der Nummer eines Ereignisses:

```console {on="Windows 11"}
PS> Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4625; StartTime=(Get-Date).AddHours(-1)}
```

Die Nummer 4625 steht für eine fehlgeschlagene Anmeldung, 4624 für eine erfolgreiche. Auf macOS fragst du das einheitliche Protokoll ab:

```console {on="macOS 26"}
$ log show --last 1h --info --predicate 'process == "sshd-session"'
```

Fehlgeschlagene Anmeldungen erkennst du an `Invalid user` und `authentication error`. Ohne `--info` fehlt ein Teil der Meldungen. In älteren Anleitungen steht als Name des Prozesses `sshd`. Unter macOS 26 führt das in die Irre, denn die Anmeldung übernimmt dort `sshd-session`.

## Zentral sammeln {#collecting-centrally}

Protokolle auf dem Rechner, den sie betreffen, gehören im Ernstfall dem Angreifer. In der Fallstudie wurden die Aufzeichnungen des VPN mitverschlüsselt. Schicke sie deshalb laufend an eine **Sammelstelle** (log server), die

- in einer eigenen Zone steht, aus der keine Verbindung hinausführt,
- Protokolle annimmt, aber von den Absendern aus nicht verwaltet werden kann,
- eigene Zugangsdaten hat, die nirgends sonst gelten.

### Eine einfache Sammelstelle im Labor

Eine neue Maschine `loghost` genügt. Im LAN hat sie nichts verloren: `web` steht in der DMZ, und von dort führt nach Kapitel @planning-firewalls keine Regel ins LAN. Stünde `loghost` dort, wäre sie für einen Angreifer auf `web` die Brücke zu den Arbeitsplätzen. Sie bekommt deshalb ein viertes Netz für sich allein, die **Protokollzone** `10.10.50.0/24`. Dorthin dürfen alle etwas abliefern. Hinaus darf niemand. Das ist der zweite Ausweg aus Abschnitt @who-may-start-the-connection: eine Vermittlung zwischen einer schwachen und einer starken Zone.

**Das Netz.** Lege auf dem Proxmox-Host die Brücke `vmbr50` an, mit denselben Zeilen wie für `vmbr30` in Abschnitt @building-the-lab. Danach bekommt `fw` eine vierte Karte:

```console {on="Proxmox VE"}
# ifreload -a
# qm shutdown 201
# qm set 201 --net3 virtio,bridge=vmbr50
# qm start 201
```

Auf `fw` heißt die neue Karte `vio3`. Hängt dort noch die Karte aus der Übung in Kapitel @university-network, nimm auf dem Host die nächste freie Nummer hinter `--net` und auf `fw` den Namen, den `ifconfig vio` neu anzeigt.

```console {on="fw, OpenBSD 8.0"}
# echo 'inet 10.10.50.1 255.255.255.0' > /etc/hostname.vio3
# sh /etc/netstart vio3
```

**Die Maschine.** Erzeuge `loghost` aus der Vorlage und installiere `opensmtpd`, *solange sie noch an `vmbr0` hängt*. Dieses Mailprogramm brauchst du in Abschnitt @from-the-alarm-to-the-human. Dann zieht sie mit `qm set 216 --net0 virtio,bridge=vmbr50` um, falls du ihr die Nummer 216 gegeben hast. Sie bekommt die Adresse `10.10.50.20/24` mit dem Gateway `10.10.50.1`.

**Die Regeln.** Beginne in der Matrix. Zwei Einträge kommen hinzu:

| Nr. | Von | Nach | Erlaubt | Wozu? |
|---|---|---|---|---|
| 9 | LAN, Gastnetz, DMZ | `loghost` | TCP 514 | Protokolle abliefern |
| 14 | `admin` | `loghost` | SSH | Verwaltung |

In der Zeile für die Protokollzone stehen nur Striche, bis auf den Ping aus Regel 2. In `/etc/pf.conf` ergänzt du die Makros, nimmst `$logzone` in die Zeile mit `antispoof` auf und fügst die beiden Regeln vor `pass out inet` ein:

```text {on="fw, OpenBSD 8.0, pf"}
logzone = "vio3"
admin   = "10.10.10.10"
loghost = "10.10.50.20"

antispoof log quick for { $lan $guest $dmz $logzone }

# --- To the log zone ---
pass in on { $lan $guest $dmz } inet proto tcp to $loghost port 514 # (9)
pass in on $lan inet proto tcp from $admin to $loghost port 22      # (14)
```

Lade das Regelwerk wie immer mit der Rettungsleine aus Abschnitt @from-the-matrix-to-the-rule-set.

**Der Empfang.** `rsyslog` ist seit Kapitel @lab in der Vorlage installiert, also auch auf den anderen Debian-Maschinen. Lege auf `loghost` die Datei `/etc/rsyslog.d/10-receive.conf` an:

```text {on="loghost, Debian 13, rsyslog" file="/etc/rsyslog.d/10-receive.conf"}
module(load="imtcp")
input(type="imtcp" port="514")
template(name="per_host" type="string" string="/var/log/remote/%FROMHOST-IP%/%$YEAR%-%$MONTH%-%$DAY%.log")
if ($fromhost-ip != "127.0.0.1") then {
    action(type="omfile" dynaFile="per_host")
    stop
}
```

Jeder Absender bekommt ein eigenes Verzeichnis, benannt nach seiner Adresse. Den Rechnernamen aus der Meldung nimmst du besser nicht. Den kann der Absender frei wählen, und OpenBSD schickt ihn in der Voreinstellung gar nicht mit.

Auf den Absendern:

| System | Einstellung |
|---|---|
| Debian, `/etc/rsyslog.d/90-forward.conf` | `*.* @@10.10.50.20:514` |
| OpenBSD, `/etc/syslog.conf` | `*.*` und, durch Tabulator getrennt, `@tcp://10.10.50.20:514` |

Zwei Klammeraffen bedeuten bei `rsyslog` TCP, einer UDP. Auf OpenBSD übernimmt `rcctl restart syslogd` die Änderung [3].

**Der Nachweis.** Regel 9 ist die erste, die aus der DMZ *heraus* etwas erlaubt. Prüfe deshalb beide Richtungen:

| Von | Nach | Port | Erwarteter Zustand |
|---|---|---|---|
| `web`, `guest` | `loghost` | 514 | open |
| `web`, `guest` | `loghost` | 22 | filtered |
| `admin` | `loghost` | 22, 514 | open |
| `loghost` | `admin`, `web`, `guest` | 22 | filtered |
| `loghost` | `fw` `10.10.50.1` | 22 | filtered |

Die vierte Zeile ist der Grund für den ganzen Aufwand: Wer `loghost` übernimmt, kommt von dort nicht weiter.

Im Labor läuft das unverschlüsselt. In einem echten Netz benutzt du TLS, bei OpenBSD mit `@tls://`.

> **Prüfe das Ausbleiben.** Ein Rechner, der plötzlich schweigt, ist verdächtiger als einer, der viel meldet. Diese Zeile auf `loghost` listet Verzeichnisse, in denen heute noch nichts angekommen ist:
>
> ```console {on="loghost, Debian 13"}
> # find /var/log/remote -mindepth 1 -maxdepth 1 -type d ! -newermt "$(date +%F)"
> ```

## Angriffe im Netz erkennen {#detecting-attacks-in-the-network}

Eine **Angriffserkennung** (intrusion detection, kurz IDS) betrachtet den Verkehr und meldet Auffälliges. Eine **Angriffsverhinderung** (intrusion prevention, IPS) sitzt *im* Weg und kann ihn unterbrechen. Beginne immer mit der Erkennung. Eine falsche Regel erzeugt dann nur eine überflüssige Meldung und keinen Ausfall.

Zwei Programme ergänzen sich:

- **Suricata** vergleicht Verkehr mit **Signaturen** (detection signatures), also Beschreibungen bekannter Muster. Es sagt: „Das sieht aus wie Angriff X.“ [4]
- **Zeek** bewertet nicht, sondern schreibt mit, *was* geschah: jede Verbindung, jede DNS-Anfrage, jedes Zertifikat. Es beantwortet hinterher die Frage: „Mit wem hat dieser Rechner letzte Woche gesprochen?“ [5]

### Wohin mit dem Sensor?

![Sensor vor und hinter der Firewall im Vergleich](../images/sensor-position.de.svg)

*Abbildung: Vor der Firewall sieht der Sensor alles und meldet ständig. Dahinter sieht er, was durchkam.*

Vor der Firewall siehst du jeden Versuch aus dem Internet. Das ist beeindruckend und nutzlos, denn du kannst nichts daraus ableiten. Der beste erste Platz ist an der Grenze *zwischen* den internen Zonen. Dort ist Ruhe der Normalfall und jede Meldung bedeutsam.

In echten Netzen bekommt der Sensor über einen Spiegelanschluss des Switches eine Kopie des Verkehrs. Im Labor machen wir es uns einfach und lassen Suricata auf `web` laufen, wo es den eigenen Verkehr dieser Maschine sieht.

### Eine eigene Regel

Installiere `suricata` in der Vorlage und erzeuge `web` neu, damit die Maschine nicht ans Produktivnetz muss. Schreibe dann `/etc/suricata/rules/lab.rules`:

```text {on="web, Debian 13, Suricata" file="/etc/suricata/rules/lab.rules"}
alert tcp any any -> 10.10.30.0/24 any (msg:"LAB port scan suspected"; flags:S,12; threshold: type both, track by_src, count 20, seconds 10; classtype:attempted-recon; sid:1000001; rev:1;)
alert tcp any any -> 10.10.30.0/24 22 (msg:"LAB many SSH connections"; flags:S,12; threshold: type both, track by_src, count 5, seconds 60; classtype:attempted-admin; sid:1000002; rev:1;)
```

Gelesen: Melde, wenn eine Quelle innerhalb von 10 Sekunden mindestens 20 Verbindungsanfragen in die DMZ schickt, aber höchstens einmal je Zeitraum. Eigene Regeln bekommen Nummern ab 1000000, damit sie sich nicht mit mitgelieferten überschneiden.

Prüfen und starten:

```console {on="web, Debian 13, Suricata"}
# suricata -T -c /etc/suricata/suricata.yaml -S /etc/suricata/rules/lab.rules
# suricata -c /etc/suricata/suricata.yaml -S /etc/suricata/rules/lab.rules -i ens18
```

### Auslösen

Das Regelwerk auf `fw` lässt von `admin` nur die Ports 22 und 3000 zu `web` durch. Einen Portscan hält es auf, bevor Suricata ihn sieht, und seine Spuren stehen im pflog. Für diesen Versuch erlaubst du deshalb vorübergehend alles von `admin` zu `web`. Die zusätzliche Regel steht nur im Speicher und nicht in der Datei:

```console {on="fw, OpenBSD 8.0, pf"}
fw# (cat /etc/pf.conf; echo 'pass in on vio0 inet from 10.10.10.10 to 10.10.30.10') | pfctl -f -
```

Scanne von `admin` aus mit `nmap -F 10.10.30.10`. In `/var/log/suricata/fast.log` erscheint:

```text {on="web, Debian 13, Suricata"}
12/22/2026-15:25:03.356368  [**] [1:1000001:1] LAB port scan suspected [**] [Classification: Attempted Information Leak] [Priority: 2] {TCP} 10.10.10.10:64978 -> 10.10.30.10:113
```

Eine Zeile für hundert Anfragen, genau so war es gedacht. Und jetzt derselbe Scan, aber langsam, mit einer Anfrage pro Sekunde:

```console {on="admin, Debian 13"}
# nmap -sS -p 1-30 --max-rate 1 10.10.30.10
```

In unserem Versuch blieb das Protokoll **leer**. Der Scan hat dasselbe herausgefunden, nur unbemerkt. Lade auf `fw` danach wieder das richtige Regelwerk mit `pfctl -f /etc/pf.conf`.

Das ist kein Fehler der Regel, sondern eine Grenze jeder Schwelle (threshold). Senkst du sie auf fünf Anfragen in zehn Minuten, erwischst du den langsamen Scan, aber auch jeden Browser. Du kannst sie nicht abschaffen, nur bewusst wählen. Und du kannst eine zweite Regel danebenstellen, die anders hinsieht: In der DMZ hat ein *Arbeitsplatz* an Port 113 nie etwas zu suchen, auch nicht einmal pro Woche. Solche Regeln auf Unmögliches brauchen keine Schwelle.

## Fehlalarme und Normalzustand {#false-alarms-and-the-normal-state}

Jede Erkennung macht zwei Arten von Fehlern:

| | Angriff | Kein Angriff |
|---|---|---|
| **Alarm** | richtig erkannt | **Fehlalarm** (false positive) |
| **Kein Alarm** | **übersehener Angriff** (false negative) | alles gut |

Weniger von dem einen heißt fast immer mehr von dem anderen. Verführerisch ist, im Zweifel alles zu melden. Rechne nach: Fünfzig Meldungen am Tag, davon eine echte im Monat. Nach zwei Wochen liest sie niemand mehr. Dann hast du keine empfindliche Überwachung, sondern gar keine.

Der Ausweg heißt **Normalzustand** (baseline). Beobachte zwei bis vier Wochen, was üblich ist. Wann melden sich Leute an? Welche Server sprechen miteinander? Wie viele Fehlversuche gibt es am Montagmorgen? Alarmiere dann auf die Abweichung.

Jede Regel, die ein Mensch zu sehen bekommt, muss drei Fragen bestehen:

1. **Was soll ich tun, wenn sie auslöst?** Gibt es keine Antwort, gehört sie ins Protokoll und nicht in die Benachrichtigung.
2. **Wie oft löst sie falsch aus?** Mehr als ein-, zweimal pro Woche hält niemand durch.
3. **Wann hat sie zuletzt richtig ausgelöst, notfalls im Test?** Eine Regel, die nie ausgelöst hat, ist vielleicht kaputt.

### Sechs Alarme für den Anfang

| Alarm | Warum er selten falsch ist |
|---|---|
| Meldung des Virenschutzes auf einem Server | Dort surft niemand |
| Verbindungsversuch aus der DMZ ins LAN | Laut Matrix unmöglich |
| Neues Administratorkonto | Kommt vielleicht zweimal im Jahr vor |
| Erfolgreiche Anmeldung nach vielen Fehlversuchen | Beides zusammen ist auffällig |
| Protokolle eines Rechners bleiben aus | Schweigen ist keine Normalität |
| Datensicherung fehlgeschlagen oder ausgeblieben | Betrifft die letzte Schicht |

Schon einer davon hätte in der Fallstudie jemanden früher als am sechsten Tag wecken können.

## Köder: ein Alarm ohne Fehlalarme {#decoys-an-alarm-without-false-alarms}

Regeln auf Unmögliches sind die besten. Mit einem **Köder** (honeypot, bei einzelnen Daten honeytoken) stellst du das Unmögliche selbst her: etwas, das niemand braucht und das nur findet, wer herumsucht. Jede Berührung ist ein Alarm.

Der kleinste Köder ist ein Name. Lege in die Freigabe des Büros eine Datei `old-access.txt`:

```text
Archive server web, user svc-archive, password Summer-Archive-2019
```

Das Konto `svc-archive` gibt es nirgends. Wer es benutzt, hat die Datei gelesen und wollte hinein. Auf `loghost` kommt in `/etc/rsyslog.d/05-alarm.conf` eine zweite Regel dazu, mit derselben Aktion `ommail` wie in Abschnitt @from-the-alarm-to-the-human:

```text {on="loghost, Debian 13, rsyslog"}
if ($msg contains "svc-archive") then {
    action(type="omfile" file="/var/log/alarm.log")
}
```

Ein Versuch mit `ssh svc-archive@10.10.30.10` hinterlässt auf `web` eine Zeile, die sofort weitergereicht wird:

```text {on="web, Debian 13"}
sshd-session[2044]: Invalid user svc-archive from 10.10.10.30 port 35266
```

Damit weißt du zweierlei: Jemand liest Dateien, die ihn nichts angehen, und von welcher Adresse aus.

| Köder | Schlägt an, wenn | Achte darauf |
|---|---|---|
| Name eines Kontos, das es nicht gibt | jemand sich damit anmeldet | Der Name muss in jeder Anmeldung auftauchen, die du sammelst |
| Unbenutzte Adresse im LAN | jemand das Netz absucht | Virenschutz und Inventar suchen auch, nimm sie aus |
| Datei, die beim Öffnen eine Adresse aufruft | jemand sie öffnet, auch außerhalb des Hauses | Viele Programme fragen vorher, dann bleibt es still |
| Ein ganzer Scheinserver | jemand ihn angreift | Er ist ein echter Server mehr, der gepflegt und eingesperrt werden muss |

Fang mit dem ersten an und lass den letzten weg. Ein Köder ersetzt nichts: Wer ihn nicht findet, löst nichts aus [8]. Weihe eine zweite Person ein, damit niemand die Datei gutmütig aufräumt oder das Konto anlegt. Echte Passwörter gehören nie hinein, auch keine ähnlichen.

## Rechner überwachen mit Wazuh {#monitoring-computers-with-wazuh}

Mit einigen Dutzend Rechnern wird das Durchsuchen von Textdateien mühsam. Ein **SIEM** (Security Information and Event Management) sammelt Meldungen vieler Quellen, verknüpft sie und zeigt sie an einer Stelle. **Wazuh** ist ein verbreitetes freies System dieser Art. Auf den überwachten Rechnern läuft ein Agent, in der Mitte stehen Server, Speicher und Oberfläche. Der Agent erkennt unter anderem veränderte Systemdateien, auffällige Anmeldungen und bekannte Schwachstellen.

Bevor du loslegst:

- **Plane Platz ein.** Die zentralen Teile brauchen auch für ein kleines Labor eine eigene Maschine mit mindestens 4, besser 8 GB Arbeitsspeicher.
- **Achte auf die Version.** Wazuh 5.0 ist am 15. Dezember 2026 erschienen und hat den Aufbau grundlegend verändert [2]. Viele Anleitungen beschreiben noch die Version 4. Halte dich an die offizielle Dokumentation *deiner* Version und gib einer neuen Hauptversion ein paar Monate, bevor du sie im Betrieb einsetzt.
- **Ein SIEM ersetzt keine Fragen.** Es liefert vom ersten Tag an Hunderte Meldungen. Beginne mit den sechs Alarmen von oben und schalte den Rest stumm, bis du ihn verstehst.

Für ein Netz von der Größe des Planungsbüros reicht oft die einfache Sammelstelle aus Abschnitt @collecting-centrally und eine tägliche E-Mail.

## Vom Alarm zum Menschen {#from-the-alarm-to-the-human}

Die besten Regeln nützen nichts ohne die letzten beiden Glieder der Kette.

- **Wer bekommt es?** Eine benannte Person mit Vertretung, kein Sammelpostfach.
- **Auf welchem Weg?** Dringendes aufs Telefon, alles Übrige in einen täglichen Bericht.
- **Funktioniert der Weg noch, wenn das Netz steht?** Ein Alarm per E-Mail über den angegriffenen Mailserver kommt nicht an.
- **Was tut die Person?** Zu jedem Alarm gehört ein Zettel mit drei Zeilen: Was bedeutet das? Wie prüfe ich es? Was mache ich, wenn es stimmt?

Ein solcher Zettel für den zweiten Alarm:

```text
Alarm:   Verbindung aus der DMZ ins LAN blocked
Heißt:   Ein Server in der DMZ versucht, was er nie darf.
Prüfen:  pflog: welche Quelle, welches Ziel, seit wann?
         Hat heute jemand am Server gearbeitet?
Handeln: Kein geplanter Grund? Server in die Tabelle <blocked>,
         Zustände beenden, NICHT ausschalten. Weiter mit Kapitel @responding.
```

### Der ganze Weg an einem Beispiel

Bisher fehlen für diesen Alarm zwei Glieder. Das pflog liegt nur auf `fw`, denn `syslogd` verschickt es nicht von selbst. Und `loghost` sammelt, sagt aber niemandem Bescheid. Beides ergänzt du jetzt.

**1. Das pflog weiterleiten.** `tcpdump` liest es mit, `logger` macht aus jeder Zeile eine gewöhnliche Meldung. Trage auf `fw` mit `crontab -e` als `root` eine Zeile ein:

```text {on="fw, OpenBSD 8.0, pf"}
* * * * * -s /usr/sbin/tcpdump -n -e -l -i pflog0 2>/dev/null | /usr/bin/logger -t pf -p local0.info
```

Der Befehl läuft dauerhaft. `cron` versucht trotzdem jede Minute, ihn zu starten, und `-s` verhindert, dass er ein zweites Mal läuft [6]. So kommt die Weiterleitung nach einem Neustart oder Absturz von allein zurück. In unserem Test überlebte eine Startzeile in `/etc/rc.local` den Neustart *nicht*, und niemand hätte es gemerkt.

**2. Die Regel und die Nachricht.** Auf `loghost` entsteht `/etc/rsyslog.d/05-alarm.conf`. Die Nummer 05 sorgt dafür, dass die Datei vor `10-receive.conf` gelesen wird, denn dort endet die Verarbeitung mit `stop`:

```text {on="loghost, Debian 13, rsyslog" file="/etc/rsyslog.d/05-alarm.conf"}
module(load="ommail")
template(name="subject" type="string" string="ALARM: DMZ wants into the LAN")

if ($programname == "pf" and $msg contains "block in on vio2"
    and $msg contains " > 10.10.10.") then {
    action(type="omfile" file="/var/log/alarm.log")
    action(type="ommail" server="127.0.0.1" port="25"
           mailfrom="loghost@localhost" mailto="jonas@localhost"
           subject.template="subject"
           action.execOnlyOnceEveryInterval="300")
}
```

Die letzte Zeile begrenzt die Nachrichten auf eine in fünf Minuten [7]. Ein Scan mit tausend Versuchen soll dich einmal wecken, nicht tausendmal. In `alarm.log` steht trotzdem jeder einzelne.

**3. Auslösen.** Prüfe die Datei mit `rsyslogd -N1`, starte mit `systemctl restart rsyslog` neu und spiele auf `web` den Eindringling:

```console {on="web, Debian 13"}
$ nc -z -w 1 10.10.10.10 22
```

Wenige Sekunden später liegt auf `loghost` eine Nachricht im Postfach:

```console {on="loghost, Debian 13"}
# cat /home/jonas/Maildir/new/*
...
Subject: ALARM: DMZ wants into the LAN
...
2026-12-27T14:24:04+00:00 10.10.50.1 pf: 14:24:03.822235 rule 0/(match) block in
on vio2: 10.10.30.10.52566 > 10.10.10.10.22: S 3309840430:3309840430(0) win 64240 ...
```

**4. Aufs Telefon.** Im Labor endet der Weg in diesem Postfach. In einem echten Netz reicht `loghost` die Nachricht an ein Mailkonto weiter. Nimm dafür einen Anbieter, der vom eigenen Netz unabhängig ist, und lass dir dieses Konto auf dem Telefon mit Ton melden. In `/etc/smtpd.conf` ersetzt du die Zeile `action "relay" relay`:

```text {on="loghost, Debian 13, OpenSMTPD"}
table access file:/etc/smtpd-access
action "relay" relay host smtp+tls://office@mail.provider.example:587 auth <access>
```

In `/etc/smtpd-access` steht eine Zeile mit `office`, einem Leerzeichen und den Zugangsdaten in der Form `account:password`. Lesen dürfen sie nur `root` und die Gruppe `opensmtpd`. In der Alarmregel trägst du bei `mailfrom` und `mailto` die echten Adressen ein. Außerdem braucht die Protokollzone dann doch einen Weg nach draußen: eine Regel auf `fw`, die `loghost` genau zwei Dinge erlaubt, TCP 587 zum Mailserver des Anbieters und die Namensauflösung. Diesen Umbau haben wir nur auf gültige Schreibweise geprüft, nicht mit einem Anbieter.

### Der tägliche Beweis, dass der Weg noch steht

Ein kaputter Alarmweg sieht genauso aus wie ein ruhiger Tag. Lass `loghost` deshalb jeden Morgen schreiben, auch wenn nichts war. Diese Datei liegt ausführbar unter `/etc/cron.daily/report`:

```sh {on="loghost, Debian 13" file="/etc/cron.daily/report"}
#!/bin/sh
# Daily report by mail: proves that the mail path works and names silent hosts
silent=$(for dir in /var/log/remote/*/; do
    [ -n "$(find "$dir" -type f -mmin -1440)" ] || basename "$dir"
done)
alarms=$(grep -c "^$(date -d yesterday +%F)" /var/log/alarm.log 2>/dev/null)
/usr/sbin/sendmail jonas <<END
Subject: Daily report from $(hostname)

Alarms yesterday: ${alarms:-0}
Hosts silent for 24 hours: ${silent:-none}
END
```

Damit ist auch der fünfte Alarm aus Abschnitt @false-alarms-and-the-normal-state erledigt: Der Bericht nennt Rechner, die seit einem Tag schweigen. Kommt der Bericht *selbst* nicht, ist das ebenfalls ein Alarm. Trage dir die Uhrzeit ein, zu der du ihn erwartest.

## Übung: Ein Alarm, der trifft {#exercise-an-alarm-that-hits}

**Teil A: Sammeln (60 Minuten).** Richte `loghost` in der Protokollzone ein und lass `fw`, `guest` und `web` dorthin protokollieren. Ergänze Matrix und Regeln. Nachweis: Eine fehlgeschlagene SSH-Anmeldung auf `web` erscheint auf `loghost`, und die Tabelle aus Abschnitt @collecting-centrally stimmt mit deinen Messungen überein.

**Teil B: Erkennen (45 Minuten).** Setze die Regel für Portscans um und löse sie aus. Finde dann durch Versuche heraus, ab welcher Geschwindigkeit ein Scan unentdeckt bleibt.

**Teil C: Abwägen (30 Minuten).** Erzeuge Alltagsverkehr: Rufe Juice Shop auf `office` im Browser auf (Einrichtung in Abschnitt @building-the-lab), klicke zehn Seiten an, kopiere Dateien per SSH. Senke die Schwelle, bis der erste Fehlalarm kommt. Entscheide dich für einen Wert und begründe ihn in zwei Sätzen.

**Teil D: Das Unmögliche melden (30 Minuten).** Schreibe eine Regel ohne Schwelle, die nur bei etwas anschlägt, das laut deiner Matrix nie vorkommen darf. Löse sie aus.

**Teil E: Bis zum Menschen (45 Minuten).** Richte den Weg aus Abschnitt @from-the-alarm-to-the-human ein und löse den Alarm aus. Unterbrich dann *ein* Glied deiner Wahl, zum Beispiel mit `systemctl stop rsyslog`, und lass jemanden anderen herausfinden, welches fehlt.

**Teil F: Der Zettel (15 Minuten).** Schreibe zu deinem besten Alarm den Zettel aus Abschnitt @from-the-alarm-to-the-human. Gib ihn jemandem, der nicht dabei war. Versteht die Person, was zu tun ist?

**Teil G: Der Köder (20 Minuten).** Lege den Namen aus Abschnitt @decoys-an-alarm-without-false-alarms aus, ergänze die Regel und melde dich von `office` mit `ssh svc-archive@10.10.30.10` an. Wie lange dauert es bis zur Zeile in `alarm.log`? Durchsuche danach eine Woche lang nichts mehr und sieh nach, ob der Köder allein geblieben ist.

<details>
<summary>Lösungshinweise</summary>

**Teil B:** Mit der Schwelle „20 in 10 Sekunden“ bleiben alle Scans mit weniger als zwei Anfragen pro Sekunde unentdeckt.

**Teil D:** Ein Beispiel für `web`, das jeden ausgehenden Verbindungsversuch ins LAN meldet:

```text {on="web, Debian 13, Suricata"}
alert tcp 10.10.30.10 any -> 10.10.10.0/24 any (msg:"LAB DMZ wants into the LAN"; flags:S,12; classtype:policy-violation; sid:1000003; rev:1;)
```

Auslösen lässt sie sich auf `web` mit `nc -z -w 1 10.10.10.10 22`. Die Firewall sperrt den Versuch, Suricata meldet ihn trotzdem, weil es auf dem Absender läuft. Auf einem übernommenen Rechner könnte der Angreifer es abschalten. Denselben Alarm liefert unabhängig davon das pflog auf `fw`, wenn du es wie in Abschnitt @from-the-alarm-to-the-human weiterleitest.

**Teil E:** Fange vorn an: Steht die Sperre im pflog? Läuft auf `fw` das `tcpdump` der Weiterleitung? Steht die Zeile auf `loghost` unter `/var/log/remote/10.10.50.1`? Steht sie in `alarm.log`? Erst danach suchst du beim Mailprogramm mit `journalctl -u opensmtpd`. Bleibt nur die zweite Nachricht aus, ist nichts kaputt: Innerhalb von fünf Minuten kommt absichtlich keine.

**Teil G:** Es sind Sekunden. Kommt nichts an, prüfe zuerst auf `web`, ob die Zeile mit `Invalid user` im Protokoll steht, und dann den Weg wie in Teil E. Schlägt der Köder ohne dich an, ist das ein Vorfall, bis das Gegenteil feststeht.

</details>

### So prüfst du deine Lösung

- Die Meldungen von drei Rechnern liegen auf `loghost` und tragen dieselbe Zeit.
- Für jede Regel gibt es einen Test, der sie auslöst, mit Datum.
- Eine Woche Alltagsbetrieb erzeugt höchstens zwei Fehlalarme.
- Der Alarm aus Teil E liegt in einem Postfach, und nach einem Neustart von `fw` funktioniert er noch immer.
- Zu jedem Alarm gibt es einen Zettel und eine zuständige Person.

## Zusammenfassung

- Überwachung ist eine Kette vom Ereignis bis zum handelnden Menschen.
- Zeichne auf, was deine Risiken sichtbar macht, und regle Zweck und Dauer vorher.
- Protokolle verlassen den Rechner sofort, die Sammelstelle steht in einer eigenen Zone.
- Suricata meldet Muster, Zeek schreibt mit, was geschah.
- Jede Schwelle lässt langsame Angriffe durch. Regeln auf Unmögliches brauchen keine Schwelle.
- Zu viele Alarme sind so gut wie keine.
- Auch das Ausbleiben von Meldungen ist eine Meldung. Ein täglicher Bericht beweist, dass der Weg zum Menschen noch steht.
- Ein Köder ist ein Name oder eine Datei, die niemand braucht. Jede Berührung ist ein Alarm.

### Kontrollfragen

1. Warum genügt es nicht, fehlgeschlagene Anmeldungen zu überwachen?
2. Deine Regel hat seit einem Jahr nicht ausgelöst. Ist das gut?
3. Weshalb darf die Sammelstelle nicht dieselben Zugangsdaten verwenden wie die überwachten Server?
4. Ein Anbieter verspricht „null Fehlalarme“. Welche Frage stellst du ihm?

<details>
<summary>Antworten</summary>

1. Der gelungene Einbruch ist eine *erfolgreiche* Anmeldung. Mit gestohlenen Zugangsdaten gibt es vielleicht gar keinen Fehlversuch.
2. Das weißt du erst, wenn du sie absichtlich ausgelöst hast. Vielleicht ist sie kaputt, vielleicht kommt der Verkehr gar nicht am Sensor vorbei.
3. Wer einen Server übernommen hat, käme sonst auch auf die Sammelstelle und könnte dort die Spuren löschen.
4. „Und wie viele Angriffe übersehen Sie dafür?“

</details>

### Neue Begriffe

Protokollierung, Angriffserkennung, Angriffsverhinderung, SIEM, Signatur, Normalzustand, Fehlalarm, Übersehener Angriff, Zeitabgleich. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Du merkst jetzt, wenn etwas geschieht. Noch besser ist es, die Lücke vorher zu schließen. Kapitel @vulnerabilities zeigt, wie du aus der täglichen Flut von Warnmeldungen die herausfindest, die dich betreffen.

## Quellen {-}

1. BSI: Mindeststandard zur Protokollierung und Detektion von Cyberangriffen, Version 2.1, 11. November 2024, Anforderung PD.2.1.04, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Mindeststandards/MST_BSI_PD_Version_2_1.pdf?__blob=publicationFile>
2. Wazuh: 5.0.0 Release notes, 15. Dezember 2026, <https://documentation.wazuh.com/current/release-notes/release-5-0-0.html>
3. OpenBSD-Handbuchseite syslog.conf(5), <https://man.openbsd.org/syslog.conf.5>
4. Suricata User Guide, <https://docs.suricata.io>
5. Zeek Documentation, <https://docs.zeek.org>
6. OpenBSD-Handbuchseite crontab(5), <https://man.openbsd.org/crontab.5>
7. rsyslog: ommail, Mail Output Module, <https://docs.rsyslog.com/doc/configuration/modules/ommail.html>
8. Oneconsult: Deception-basierte Verteidigung mit Canarytokens, iX 2/2024, <https://www.oneconsult.com/wp-content/uploads/2024/02/Deception-basierte-Verteidigung-mit-Canarytokens_ix.2024.02.106_110.pdf>

<!-- translated from f22e59c6fac905a1e20273252be78ca83c79d92c -->
