# Überwachen und erkennen

**Lernziel:** Nach diesem Kapitel kannst du Protokolle zentral sammeln und eine Alarmregel anlegen, die nachweislich auslöst und im Alltag ruhig bleibt.

**Voraussetzungen:** Kapitel @netzverkehr-analysieren, @nmap, @pf-betreiben und @systeme-haerten. Kläre außerhalb des Labors vorab die Fragen aus Abschnitt @daten-die-du-nebenbei-siehst, denn Überwachung betrifft immer auch Menschen.

> **Zum Stand:** Die Versuche mit Suricata wurden in einem Nachbau des Labornetzes mit Version 7.0.3 durchgeführt. Der Alarmweg aus Abschnitt @vom-alarm-zum-menschen wurde mit OpenBSD 8.0 und Debian 13 in virtuellen Maschinen ausprobiert, einschließlich Neustart der Firewall.

## Die Warnung, die niemand sah

Am ersten Tag des Angriffs in Kapitel @hochschulnetz schlug auf einem Laborrechner der Virenschutz an. Die Meldung erschien auf dem Bildschirm *dieses* Rechners. Davor saß, aus der Ferne, der Angreifer. Er klickte sie weg. Bis das Rechenzentrum etwas bemerkte, vergingen sechs Tage.

Die Erkennung hatte funktioniert. Es fehlte der Weg von der Meldung zu einem Menschen, der etwas tun kann. Beim Überwachen geht es um diesen Weg:

> Etwas geschieht. Es wird aufgezeichnet. Die Aufzeichnung kommt an einen sicheren Ort. Jemand oder etwas erkennt das Auffällige. Ein Mensch erfährt es. Er weiß, was zu tun ist.

![Der Weg vom Ereignis über Protokoll, Sammelstelle und Regel zum Menschen](../images/protokollwege.svg)

*Abbildung: Sechs Glieder einer Kette. Fehlt eines, sind die übrigen umsonst.*

## Was sich aufzuzeichnen lohnt

**Protokollierung** (logging) kostet Speicher, Zeit und Vertrauen. Beginne nicht mit der Frage „Was können wir alles aufzeichnen?“, sondern mit deiner Risikoliste aus Kapitel @risiken: *Woran würde ich merken, dass Risiko 1 gerade eintritt?*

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

Angreifer bleiben oft wochenlang unbemerkt. Wer nur sieben Tage aufhebt, findet den Anfang nicht mehr. Dem steht der Datenschutz entgegen. Ein verbreiteter Rahmen liegt bei etwa 90 Tagen. Diese Zahl nennt auch der Mindeststandard des BSI für die Bundesverwaltung, allerdings nur als Beispiel: Jede Einrichtung muss ihre Frist aus den Gesetzen und Verträgen ableiten, die für sie gelten, und danach löschen [1]. Halte es genauso. Lege Zweck, Dauer und Zugriffsrechte schriftlich fest, *bevor* du sammelst. Eine Vorlage dafür findest du in Kapitel @datenschutz. Ob du eine Datenschutz-Folgenabschätzung brauchst, klärt Kapitel @vorgaben.

### Die Zeit

Ohne **Zeitabgleich** (time synchronization) lassen sich Ereignisse mehrerer Rechner nicht zu einer Geschichte zusammensetzen. Alle Systeme beziehen ihre Zeit aus derselben Quelle, und Protokolle tragen am besten die Weltzeit UTC (Coordinated Universal Time). Der Bericht aus der Fallstudie macht das vor.

## Wo die Protokolle liegen

| System | Ort | Lesen mit |
|---|---|---|
| OpenBSD | `/var/log/authlog`, `daemon`, `messages`, dazu `pflog` | `tail -f`, `grep`, `tcpdump` |
| Linux mit systemd | Journal | `journalctl` |
| Windows | Ereignisanzeige | `Get-WinEvent` |
| macOS | Einheitliches Protokoll | `log show`, Konsole |

Einige nützliche Abfragen:

```console
# journalctl -u ssh --since "1 hour ago"
# journalctl -p err -b
# grep 'Failed password' /var/log/authlog
```

```console
PS> Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4625; StartTime=(Get-Date).AddHours(-1)}
```

Die Nummer 4625 steht für eine fehlgeschlagene Anmeldung, 4624 für eine erfolgreiche. Auf macOS fragst du das einheitliche Protokoll ab:

```console
$ log show --last 1h --info --predicate 'process == "sshd-session"'
```

Fehlgeschlagene Anmeldungen erkennst du an `Invalid user` und `authentication error`. Ohne `--info` fehlt ein Teil der Meldungen. In älteren Anleitungen steht als Name des Prozesses `sshd`. Unter macOS 26 führt das in die Irre, denn die Anmeldung übernimmt dort `sshd-session`.

## Zentral sammeln

Protokolle auf dem Rechner, den sie betreffen, gehören im Ernstfall dem Angreifer. In der Fallstudie wurden die Aufzeichnungen des VPN mitverschlüsselt. Schicke sie deshalb laufend an eine **Sammelstelle** (log server), die

- in der Technikverwaltung steht,
- Protokolle annimmt, aber von den Absendern aus nicht verwaltet werden kann,
- eigene Zugangsdaten hat, die nirgends sonst gelten.

### Eine einfache Sammelstelle im Labor

Eine neue Maschine `wacht` mit der Adresse `10.10.10.20` im LAN genügt. Erzeuge sie aus der Vorlage und installiere `opensmtpd`, *solange sie noch an `vmbr0` hängt*. Dieses Mailprogramm brauchst du in Abschnitt @vom-alarm-zum-menschen. `rsyslog` ist seit Kapitel @labor in der Vorlage installiert, also auch auf den anderen Debian-Maschinen. Lege auf `wacht` die Datei `/etc/rsyslog.d/10-empfang.conf` an:

```text
module(load="imtcp")
input(type="imtcp" port="514")
template(name="je_rechner" type="string" string="/var/log/entfernt/%FROMHOST-IP%/%$YEAR%-%$MONTH%-%$DAY%.log")
if ($fromhost-ip != "127.0.0.1") then {
    action(type="omfile" dynaFile="je_rechner")
    stop
}
```

Jeder Absender bekommt ein eigenes Verzeichnis, benannt nach seiner Adresse. Den Rechnernamen aus der Meldung nimmst du besser nicht. Den kann der Absender frei wählen, und OpenBSD schickt ihn in der Voreinstellung gar nicht mit.

Auf den Absendern:

| System | Einstellung |
|---|---|
| Debian, `/etc/rsyslog.d/90-weiter.conf` | `*.* @@10.10.10.20:514` |
| OpenBSD, `/etc/syslog.conf` | `*.*` und, durch Tabulator getrennt, `@tcp://10.10.10.20:514` |

Zwei Klammeraffen bedeuten bei `rsyslog` TCP, einer UDP. Auf OpenBSD übernimmt `rcctl restart syslogd` die Änderung [3]. Und auf `fw` brauchst du eine Regel, damit `gast` und `web` ihre Protokolle abliefern dürfen. Denke an die Matrix: Das ist die erste Verbindung, die aus der DMZ *heraus* erlaubt wird. Beschränke sie auf genau diese Adresse und diesen Port.

Im Labor läuft das unverschlüsselt. In einem echten Netz benutzt du TLS, bei OpenBSD mit `@tls://`.

> **Prüfe das Ausbleiben.** Ein Rechner, der plötzlich schweigt, ist verdächtiger als einer, der viel meldet. Diese Zeile auf `wacht` listet Verzeichnisse, in denen heute noch nichts angekommen ist:
>
> ```console
> # find /var/log/entfernt -mindepth 1 -maxdepth 1 -type d ! -newermt "$(date +%F)"
> ```

## Angriffe im Netz erkennen

Eine **Angriffserkennung** (intrusion detection, kurz IDS) betrachtet den Verkehr und meldet Auffälliges. Eine **Angriffsverhinderung** (intrusion prevention, IPS) sitzt *im* Weg und kann ihn unterbrechen. Beginne immer mit der Erkennung. Eine falsche Regel erzeugt dann nur eine überflüssige Meldung und keinen Ausfall.

Zwei Programme ergänzen sich:

- **Suricata** vergleicht Verkehr mit **Signaturen** (detection signatures), also Beschreibungen bekannter Muster. Es sagt: „Das sieht aus wie Angriff X.“ [4]
- **Zeek** bewertet nicht, sondern schreibt mit, *was* geschah: jede Verbindung, jede DNS-Anfrage, jedes Zertifikat. Es beantwortet hinterher die Frage: „Mit wem hat dieser Rechner letzte Woche gesprochen?“ [5]

### Wohin mit dem Sensor?

![Sensor vor und hinter der Firewall im Vergleich](../images/sensorplatz.svg)

*Abbildung: Vor der Firewall sieht der Sensor alles und meldet ständig. Dahinter sieht er, was durchkam.*

Vor der Firewall siehst du jeden Versuch aus dem Internet. Das ist beeindruckend und nutzlos, denn du kannst nichts daraus ableiten. Der beste erste Platz ist an der Grenze *zwischen* den internen Zonen. Dort ist Ruhe der Normalfall und jede Meldung bedeutsam.

In echten Netzen bekommt der Sensor über einen Spiegelanschluss des Switches eine Kopie des Verkehrs. Im Labor machen wir es uns einfach und lassen Suricata auf `web` laufen, wo es den eigenen Verkehr dieser Maschine sieht.

### Eine eigene Regel

Installiere `suricata` in der Vorlage und erzeuge `web` neu, damit die Maschine nicht ans Produktivnetz muss. Schreibe dann `/etc/suricata/rules/labor.rules`:

```text
alert tcp any any -> 10.10.30.0/24 any (msg:"LABOR Portscan vermutet"; flags:S,12; threshold: type both, track by_src, count 20, seconds 10; classtype:attempted-recon; sid:1000001; rev:1;)
alert tcp any any -> 10.10.30.0/24 22 (msg:"LABOR viele SSH-Verbindungen"; flags:S,12; threshold: type both, track by_src, count 5, seconds 60; classtype:attempted-admin; sid:1000002; rev:1;)
```

Gelesen: Melde, wenn eine Quelle innerhalb von 10 Sekunden mindestens 20 Verbindungsanfragen in die DMZ schickt, aber höchstens einmal je Zeitraum. Eigene Regeln bekommen Nummern ab 1000000, damit sie sich nicht mit mitgelieferten überschneiden.

Prüfen und starten:

```console
# suricata -T -c /etc/suricata/suricata.yaml -S /etc/suricata/rules/labor.rules
# suricata -c /etc/suricata/suricata.yaml -S /etc/suricata/rules/labor.rules -i ens18
```

### Auslösen

Scanne von `admin` aus mit `nmap -F 10.10.30.10`. In `/var/log/suricata/fast.log` erscheint:

```text
12/22/2026-15:25:03.356368  [**] [1:1000001:1] LABOR Portscan vermutet [**] [Classification: Attempted Information Leak] [Priority: 2] {TCP} 10.10.10.10:64978 -> 10.10.30.10:113
```

Eine Zeile für hundert Anfragen, genau so war es gedacht. Und jetzt derselbe Scan, aber langsam, mit einer Anfrage pro Sekunde:

```console
# nmap -sS -p 1-30 --max-rate 1 10.10.30.10
```

In unserem Versuch blieb das Protokoll **leer**. Der Scan hat dasselbe herausgefunden, nur unbemerkt.

Das ist kein Fehler der Regel, sondern eine Grenze jeder Schwelle (threshold). Senkst du sie auf fünf Anfragen in zehn Minuten, erwischst du den langsamen Scan, aber auch jeden Browser. Du kannst sie nicht abschaffen, nur bewusst wählen. Und du kannst eine zweite Regel danebenstellen, die anders hinsieht: In der DMZ hat ein *Arbeitsplatz* an Port 113 nie etwas zu suchen, auch nicht einmal pro Woche. Solche Regeln auf Unmögliches brauchen keine Schwelle.

## Fehlalarme und Normalzustand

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

## Rechner überwachen mit Wazuh

Mit einigen Dutzend Rechnern wird das Durchsuchen von Textdateien mühsam. Ein **SIEM** (Security Information and Event Management) sammelt Meldungen vieler Quellen, verknüpft sie und zeigt sie an einer Stelle. **Wazuh** ist ein verbreitetes freies System dieser Art. Auf den überwachten Rechnern läuft ein Agent, in der Mitte stehen Server, Speicher und Oberfläche. Der Agent erkennt unter anderem veränderte Systemdateien, auffällige Anmeldungen und bekannte Schwachstellen.

Bevor du loslegst:

- **Plane Platz ein.** Die zentralen Teile brauchen auch für ein kleines Labor eine eigene Maschine mit mindestens 4, besser 8 GB Arbeitsspeicher.
- **Achte auf die Version.** Wazuh 5.0 ist am 15. Dezember 2026 erschienen und hat den Aufbau grundlegend verändert [2]. Viele Anleitungen beschreiben noch die Version 4. Halte dich an die offizielle Dokumentation *deiner* Version und gib einer neuen Hauptversion ein paar Monate, bevor du sie im Betrieb einsetzt.
- **Ein SIEM ersetzt keine Fragen.** Es liefert vom ersten Tag an Hunderte Meldungen. Beginne mit den sechs Alarmen von oben und schalte den Rest stumm, bis du ihn verstehst.

Für ein Netz von der Größe des Planungsbüros reicht oft die einfache Sammelstelle aus Abschnitt @zentral-sammeln und eine tägliche E-Mail.

## Vom Alarm zum Menschen

Die besten Regeln nützen nichts ohne die letzten beiden Glieder der Kette.

- **Wer bekommt es?** Eine benannte Person mit Vertretung, kein Sammelpostfach.
- **Auf welchem Weg?** Dringendes aufs Telefon, alles Übrige in einen täglichen Bericht.
- **Funktioniert der Weg noch, wenn das Netz steht?** Ein Alarm per E-Mail über den angegriffenen Mailserver kommt nicht an.
- **Was tut die Person?** Zu jedem Alarm gehört ein Zettel mit drei Zeilen: Was bedeutet das? Wie prüfe ich es? Was mache ich, wenn es stimmt?

Ein solcher Zettel für den zweiten Alarm:

```text
Alarm:   Verbindung aus der DMZ ins LAN gesperrt
Heißt:   Ein Server in der DMZ versucht, was er nie darf.
Prüfen:  pflog: welche Quelle, welches Ziel, seit wann?
         Hat heute jemand am Server gearbeitet?
Handeln: Kein geplanter Grund? Server in die Tabelle <gesperrt>,
         Zustände beenden, NICHT ausschalten. Weiter mit Kapitel @reagieren.
```

### Der ganze Weg an einem Beispiel

Bisher fehlen für diesen Alarm zwei Glieder. Das pflog liegt nur auf `fw`, denn `syslogd` verschickt es nicht von selbst. Und `wacht` sammelt, sagt aber niemandem Bescheid. Beides ergänzt du jetzt.

**1. Das pflog weiterleiten.** `tcpdump` liest es mit, `logger` macht aus jeder Zeile eine gewöhnliche Meldung. Trage auf `fw` mit `crontab -e` als `root` eine Zeile ein:

```text
* * * * * -s /usr/sbin/tcpdump -n -e -l -i pflog0 2>/dev/null | /usr/bin/logger -t pf -p local0.info
```

Der Befehl läuft dauerhaft. `cron` versucht trotzdem jede Minute, ihn zu starten, und `-s` verhindert, dass er ein zweites Mal läuft [6]. So kommt die Weiterleitung nach einem Neustart oder Absturz von allein zurück. In unserem Test überlebte eine Startzeile in `/etc/rc.local` den Neustart *nicht*, und niemand hätte es gemerkt.

**2. Die Regel und die Nachricht.** Auf `wacht` entsteht `/etc/rsyslog.d/05-alarm.conf`. Die Nummer 05 sorgt dafür, dass die Datei vor `10-empfang.conf` gelesen wird, denn dort endet die Verarbeitung mit `stop`:

```text
module(load="ommail")
template(name="betreff" type="string" string="ALARM: DMZ will ins LAN")

if ($programname == "pf" and $msg contains "block in on vio2"
    and $msg contains " > 10.10.10.") then {
    action(type="omfile" file="/var/log/alarm.log")
    action(type="ommail" server="127.0.0.1" port="25"
           mailfrom="wacht@localhost" mailto="jonas@localhost"
           subject.template="betreff"
           action.execOnlyOnceEveryInterval="300")
}
```

Die letzte Zeile begrenzt die Nachrichten auf eine in fünf Minuten [7]. Ein Scan mit tausend Versuchen soll dich einmal wecken, nicht tausendmal. In `alarm.log` steht trotzdem jeder einzelne.

**3. Auslösen.** Prüfe die Datei mit `rsyslogd -N1`, starte mit `systemctl restart rsyslog` neu und spiele auf `web` den Eindringling:

```console
$ nc -z -w 1 10.10.10.10 22
```

Wenige Sekunden später liegt auf `wacht` eine Nachricht im Postfach:

```console
# cat /home/jonas/Maildir/new/*
...
Subject: ALARM: DMZ will ins LAN
...
2026-12-23T08:32:08+00:00 10.10.10.1 pf: 08:32:08.089326 rule 0/(match) block in
on vio2: 10.10.30.10.40292 > 10.10.10.10.22: S 2022041865:2022041865(0) win 64240 ...
```

**4. Aufs Telefon.** Im Labor endet der Weg in diesem Postfach. In einem echten Netz reicht `wacht` die Nachricht an ein Mailkonto weiter. Nimm dafür einen Anbieter, der vom eigenen Netz unabhängig ist, und lass dir dieses Konto auf dem Telefon mit Ton melden. In `/etc/smtpd.conf` ersetzt du die Zeile `action "relay" relay`:

```text
table zugang file:/etc/smtpd-zugang
action "relay" relay host smtp+tls://buero@mail.anbieter.example:587 auth <zugang>
```

In `/etc/smtpd-zugang` steht eine Zeile mit `buero`, einem Leerzeichen und den Zugangsdaten in der Form `konto:passwort`. Lesen dürfen sie nur `root` und die Gruppe `opensmtpd`. In der Alarmregel trägst du bei `mailfrom` und `mailto` die echten Adressen ein. Diesen Umbau haben wir nur auf gültige Schreibweise geprüft, nicht mit einem Anbieter.

### Der tägliche Beweis, dass der Weg noch steht

Ein kaputter Alarmweg sieht genauso aus wie ein ruhiger Tag. Lass `wacht` deshalb jeden Morgen schreiben, auch wenn nichts war. Diese Datei liegt ausführbar unter `/etc/cron.daily/report`:

```sh
#!/bin/sh
# Daily report by mail: proves that the mail path works and names silent hosts
silent=$(for dir in /var/log/entfernt/*/; do
    [ -n "$(find "$dir" -type f -mmin -1440)" ] || basename "$dir"
done)
alarms=$(grep -c "^$(date -d yesterday +%F)" /var/log/alarm.log 2>/dev/null)
/usr/sbin/sendmail jonas <<END
Subject: Daily report from $(hostname)

Alarms yesterday: ${alarms:-0}
Hosts silent for 24 hours: ${silent:-none}
END
```

Damit ist auch der fünfte Alarm aus Abschnitt @fehlalarme-und-normalzustand erledigt: Der Bericht nennt Rechner, die seit einem Tag schweigen. Kommt der Bericht *selbst* nicht, ist das ebenfalls ein Alarm. Trage dir die Uhrzeit ein, zu der du ihn erwartest.

## Übung: Ein Alarm, der trifft

**Teil A: Sammeln (60 Minuten).** Richte `wacht` ein und lass `fw`, `gast` und `web` dorthin protokollieren. Ergänze Matrix und Regeln. Nachweis: Eine fehlgeschlagene SSH-Anmeldung auf `web` erscheint auf `wacht`.

**Teil B: Erkennen (45 Minuten).** Setze die Regel für Portscans um und löse sie aus. Finde dann durch Versuche heraus, ab welcher Geschwindigkeit ein Scan unentdeckt bleibt.

**Teil C: Abwägen (30 Minuten).** Erzeuge Alltagsverkehr: Rufe Juice Shop auf `buero` im Browser auf (Einrichtung in Abschnitt @das-labor-aufbau), klicke zehn Seiten an, kopiere Dateien per SSH. Senke die Schwelle, bis der erste Fehlalarm kommt. Entscheide dich für einen Wert und begründe ihn in zwei Sätzen.

**Teil D: Das Unmögliche melden (30 Minuten).** Schreibe eine Regel ohne Schwelle, die nur bei etwas anschlägt, das laut deiner Matrix nie vorkommen darf. Löse sie aus.

**Teil E: Bis zum Menschen (45 Minuten).** Richte den Weg aus Abschnitt @vom-alarm-zum-menschen ein und löse den Alarm aus. Unterbrich dann *ein* Glied deiner Wahl, zum Beispiel mit `systemctl stop rsyslog`, und lass jemanden anderen herausfinden, welches fehlt.

**Teil F: Der Zettel (15 Minuten).** Schreibe zu deinem besten Alarm den Zettel aus Abschnitt @vom-alarm-zum-menschen. Gib ihn jemandem, der nicht dabei war. Versteht die Person, was zu tun ist?

<details>
<summary>Lösungshinweise</summary>

**Teil B:** Mit der Schwelle „20 in 10 Sekunden“ bleiben alle Scans mit weniger als zwei Anfragen pro Sekunde unentdeckt.

**Teil D:** Ein Beispiel für `web`, das ausgehende Verbindungsversuche ins LAN meldet, abgesehen von der Sammelstelle:

```text
alert tcp 10.10.30.10 any -> [10.10.10.0/24,!10.10.10.20] any (msg:"LABOR DMZ will ins LAN"; flags:S,12; classtype:policy-violation; sid:1000003; rev:1;)
```

Auslösen lässt sie sich auf `web` mit `nc -z -w 1 10.10.10.10 22`. Die Firewall sperrt den Versuch, Suricata meldet ihn trotzdem, weil es auf dem Absender läuft. Auf einem übernommenen Rechner könnte der Angreifer es abschalten. Denselben Alarm liefert unabhängig davon das pflog auf `fw`, wenn du es wie in Abschnitt @vom-alarm-zum-menschen weiterleitest.

**Teil E:** Fange vorn an: Steht die Sperre im pflog? Läuft auf `fw` das `tcpdump` der Weiterleitung? Steht die Zeile auf `wacht` unter `/var/log/entfernt/10.10.10.1`? Steht sie in `alarm.log`? Erst danach suchst du beim Mailprogramm mit `journalctl -u opensmtpd`. Bleibt nur die zweite Nachricht aus, ist nichts kaputt: Innerhalb von fünf Minuten kommt absichtlich keine.

</details>

### So prüfst du deine Lösung

- Die Meldungen von drei Rechnern liegen auf `wacht` und tragen dieselbe Zeit.
- Für jede Regel gibt es einen Test, der sie auslöst, mit Datum.
- Eine Woche Alltagsbetrieb erzeugt höchstens zwei Fehlalarme.
- Der Alarm aus Teil E liegt in einem Postfach, und nach einem Neustart von `fw` funktioniert er noch immer.
- Zu jedem Alarm gibt es einen Zettel und eine zuständige Person.

## Zusammenfassung

- Überwachung ist eine Kette vom Ereignis bis zum handelnden Menschen.
- Zeichne auf, was deine Risiken sichtbar macht, und regle Zweck und Dauer vorher.
- Protokolle verlassen den Rechner sofort, die Sammelstelle steht geschützt.
- Suricata meldet Muster, Zeek schreibt mit, was geschah.
- Jede Schwelle lässt langsame Angriffe durch. Regeln auf Unmögliches brauchen keine Schwelle.
- Zu viele Alarme sind so gut wie keine.
- Auch das Ausbleiben von Meldungen ist eine Meldung. Ein täglicher Bericht beweist, dass der Weg zum Menschen noch steht.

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

Protokollierung, Angriffserkennung, Angriffsverhinderung, SIEM, Signatur, Normalzustand, Fehlalarm, Übersehener Angriff, Zeitabgleich. Kurze Erklärungen stehen im Glossar (Kapitel @glossar).

### Ausblick

Du merkst jetzt, wenn etwas geschieht. Noch besser ist es, die Lücke vorher zu schließen. Kapitel @schwachstellen zeigt, wie du aus der täglichen Flut von Warnmeldungen die herausfindest, die dich betreffen.

## Quellen {-}

1. BSI: Mindeststandard zur Protokollierung und Detektion von Cyberangriffen, Version 2.1, 11. November 2024, Anforderung PD.2.1.04, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Mindeststandards/MST_BSI_PD_Version_2_1.pdf?__blob=publicationFile>
2. Wazuh: 5.0.0 Release notes, 15. Dezember 2026, <https://documentation.wazuh.com/current/release-notes/release-5-0-0.html>
3. OpenBSD-Handbuchseite syslog.conf(5), <https://man.openbsd.org/syslog.conf.5>
4. Suricata User Guide, <https://docs.suricata.io>
5. Zeek Documentation, <https://docs.zeek.org>
6. OpenBSD-Handbuchseite crontab(5), <https://man.openbsd.org/crontab.5>
7. rsyslog: ommail, Mail Output Module, <https://docs.rsyslog.com/doc/configuration/modules/ommail.html>
