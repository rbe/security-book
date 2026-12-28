# Reagieren und verbessern

**Lernziel:** Nach diesem Kapitel kannst du bei einem Sicherheitsvorfall in der richtigen Reihenfolge handeln und hast einen Jahresplan, der alle Prüfungen eines größeren Netzes zusammenfasst.

**Voraussetzungen:** Kapitel @emergency, @running-pf, @hardening-servers und @monitoring. Die Notfallkarte, die Meldepflichten und der Notbetrieb aus Kapitel @emergency gelten auch hier. Dieses Kapitel ergänzt, was die Technik in einem Netz mit Servern und Zonen tut.

> **Zum Stand:** Die Angaben zu Meldepflichten gelten für Deutschland, Stand Dezember 2026. Sie sind keine Rechtsberatung. Die Befehle für pf wurden auf OpenBSD 8.0 ausgeführt, auch das Regelwerk für den Notfall mit Messungen aus allen vier Zonen, der Sicherungspunkt mit Arbeitsspeicher auf Proxmox VE 9.3, beides in virtuellen Maschinen. Die Kästen mit nftables liefen auf Debian 13 mit nftables 1.1.3 zwischen nachgebildeten Netzen.

## Freitag, 16:40 Uhr {#friday-1640}

Auf Jonas' Telefon erscheint der Alarm aus Kapitel @monitoring: *Verbindung aus der DMZ ins LAN gesperrt.* Es ist der zwölfte Versuch in fünf Minuten. Jonas war am Webserver heute nicht. Sonst auch niemand.

In den nächsten Minuten wird er versucht sein, das Falsche zu tun: den Server ausschalten, schnell alle Updates einspielen, ein paar verdächtige Dateien löschen und hoffen, dass es am Montag gut ist. Jede dieser Handlungen vernichtet Spuren, und keine beantwortet die wichtigste Frage: *Ist der Angreifer noch woanders?*

Die Karte aus Kapitel @emergency sagt ihm, wen er anruft. Für einen Server im Internet reicht sie nicht. Dieses Kapitel besteht aus Entscheidungen, die du an einem ruhigen Dienstag triffst.

## Ereignis oder Vorfall? {#event-or-incident}

Nicht jeder Alarm ist ein Notfall. Ein **Sicherheitsvorfall** (security incident) liegt vor, wenn ein Schutzziel tatsächlich oder sehr wahrscheinlich verletzt ist. Lege Stufen fest, damit niemand lange überlegen muss:

| Stufe | Beispiel | Wer entscheidet | Zeit |
|---|---|---|---|
| **Gering** | Ein Rateversuch am VPN, gesperrt | Technik allein | nächster Arbeitstag |
| **Ernst** | Ein Server verhält sich fremd, ein Konto wurde übernommen | Technik, Leitung wird informiert | sofort |
| **Notfall** | Daten werden verschlüsselt, mehrere Systeme betroffen, Daten sind abgeflossen | Leitung | sofort, alle Wege |

> **Merksatz:** Im Zweifel eine Stufe höher. Ein Fehlalarm kostet einen Abend, ein übersehener Vorfall vielleicht das Büro.

Dazu gehört eine Zusage, die von der Leitung kommen muss: Wer etwas meldet, bekommt keinen Ärger, auch nicht, wenn er selbst auf den falschen Link geklickt hat. Wer Strafe fürchtet, meldet spät.

**Und manchmal ist es gar kein Angriff.** Am Abend des 5. Mai 2026 waren plötzlich viele Websites und Postfächer unter .de verschwunden, bei manchen Leuten jedenfalls. Beim Nachbarn ging alles. Es sah aus wie ein Angriff auf das halbe Land. DENIC hatte planmäßig einen Schlüssel für die Unterschriften der Zone .de gewechselt. Ein Programmfehler erzeugte für jedes der Sicherheitsmodule einen eigenen, und nur etwa ein Drittel der Unterschriften ließ sich noch prüfen. Namensserver, die DNSSEC prüfen, taten genau das, wofür sie da sind, und lieferten nichts mehr aus, auch für Domains ohne DNSSEC. Nach rund drei Stunden war es vorbei. Im Testsystem war der Fehler nie aufgefallen, denn dort stand nur ein einziges Modul [3].

Zwei Lehren daraus: Frag bei einer Störung zuerst, ob es anderen genauso geht, auf einem anderen Weg ins Netz, etwa über das Telefon. Und eine Notlösung, zum Beispiel die Prüfung für .de abzuschalten, bekommt ein Ablaufdatum, bevor sie eingerichtet wird.

## Der Ablauf {#the-steps-of-incident-response}

![Fünf Schritte vom Erkennen bis zum Auswerten mit den Aufgaben von Technik und Leitung](../images/steps.de.svg)

*Abbildung: Technik und Leitung arbeiten gleichzeitig. Jeder Schritt hat auf beiden Seiten eine Aufgabe.*

In englischen Anleitungen heißen die Schritte *detection*, *containment*, *evidence preservation*, *recovery* und *lessons learned*, das Ganze *incident response*. Der Ablauf ist kein strenges Nacheinander. Oft findest du beim Aufräumen eine weitere Maschine und beginnst dort von vorn. Auch die amerikanische Behörde NIST beschreibt die Reaktion auf Vorfälle inzwischen als Teil des laufenden Risikomanagements und nicht mehr als einmaligen Ablauf [1].

### Schritt 1: Erkennen und bestätigen

Zwei Dinge zuerst, noch vor jedem Befehl:

1. **Beginne ein Protokoll.** Papier oder ein Rechner, der nicht betroffen ist. Uhrzeit, Beobachtung, Handlung, Name. Du brauchst es später für die Meldung, die Versicherung und die Auswertung.
2. **Wechsle den Kanal.** Ist das eigene Netz betroffen, liest der Angreifer womöglich E-Mail und Chat mit. Telefoniert.

Dann prüfst du, ob der Alarm stimmt. Der Zettel aus Abschnitt @from-the-alarm-to-the-human sagt dir, wie. Sieh auf der Sammelstelle nach, nicht auf dem verdächtigen Rechner, denn dessen Auskünften kannst du nicht mehr trauen.

### Schritt 2: Eindämmen

**Eindämmung** (containment) heißt: Es wird nicht schlimmer. Trenne den Rechner vom Netz, aber **schalte ihn nicht aus**. Im Arbeitsspeicher liegen Spuren, die mit dem Strom verschwinden: laufende Programme, offene Verbindungen, manchmal sogar Schlüssel.

Auf `fw` (OpenBSD) mit der Tabelle aus Kapitel @setting-up-pf:

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -t blocked -T add 10.10.30.10
# pfctl -k 10.10.30.10
# pfctl -k 0.0.0.0/0 -k 10.10.30.10
```

Die beiden letzten Zeilen beenden bestehende Verbindungen von diesem Rechner und zu ihm. Ohne sie laufen sie weiter, wie du aus Kapitel @setting-up-pf weißt.

> **Dasselbe mit nftables: eindämmen.**
>
> ```console {on="Debian 13, nftables"}
> # nft add element inet fw blocked { 10.10.30.10 }
> # nft insert rule inet fw forward ip daddr 10.10.30.10 drop
> # conntrack -D -s 10.10.30.10
> # conntrack -D -d 10.10.30.10
> ```
>
> Die zweite Zeile sperrt auch den Weg *zu* diesem Rechner, die Liste allein tut das nicht.

Denke an die Grenze dieser Maßnahme: Andere Rechner *in derselben Zone* erreicht der Angreifer weiterhin, denn dieser Verkehr kommt an `fw` nicht vorbei. Bei einer virtuellen Maschine trennst du deshalb zusätzlich die Netzkarte, bei einem echten Rechner ziehst du das Kabel.

Zur Eindämmung gehören auch Konten. Sperre das betroffene Konto und beende seine laufenden Sitzungen. Ändere Passwörter von einem sauberen Rechner aus.

| Lage | Eindämmung |
|---|---|
| Ein Server ist auffällig | Vom Netz trennen, eingeschaltet lassen |
| Ein Konto wurde übernommen | Sperren, Sitzungen beenden, zweiten Faktor neu einrichten |
| Verschlüsselung läuft gerade | Sofort alle erreichbaren Systeme trennen, auch hart. Hier zählt Schnelligkeit mehr als Spuren |
| Ausmaß unklar | Verbindung zum Internet und zwischen den Zonen kappen, Datensicherung vom Netz nehmen |

Die letzte Zeile tut weh. Kläre deshalb *vorher* mit der Leitung, wer sie anordnen darf und dass diese Person am Freitagabend erreichbar ist oder eine Vertretung hat.

### Schritt 3: Spuren sichern

**Beweissicherung** (evidence preservation) dient zwei Zwecken: Du willst verstehen, was geschah, und eine Anzeige soll nicht an fehlenden Spuren scheitern. Es gilt: Flüchtiges zuerst.

1. **Arbeitsspeicher und laufender Zustand.** Bei virtuellen Maschinen ist das einfach. Ein Sicherungspunkt mit Arbeitsspeicher hält alles fest. Auf dem Proxmox-Server:

   ```console {on="Proxmox VE"}
   # qm snapshot 231 incident --vmstate 1
   ```

2. **Netzzustand der Firewall und Protokolle.**

   ```console {on="fw, OpenBSD 8.0, pf"}
   # pfctl -ss > states.txt
   # cp /var/log/pflog* /var/incident/
   ```

3. **Datenträger.** Eine Kopie des ganzen Datenträgers, bevor jemand etwas aufräumt.
4. **Prüfsummen** über alles, notiert im Protokoll:

   ```console {on="admin, Debian 13"}
   $ sha256sum * > checksums.txt
   ```

Arbeite danach nur noch mit Kopien. Denke an die Aufbewahrung: Protokolle, die nach 90 Tagen automatisch gelöscht werden, müssen jetzt davon ausgenommen werden.

Bei einem Notfall hole für diesen Schritt Fachleute. Unsachgemäßes Suchen auf dem laufenden System richtet oft mehr Schaden an als Abwarten.

### Schritt 4: Wiederherstellen

Drei Fragen musst du beantworten können, *bevor* du etwas wieder ans Netz lässt:

- **Wie** ist jemand hereingekommen? Sonst ist er am Montag wieder da.
- **Seit wann?** Davon hängt ab, welche Datensicherung noch sauber ist.
- **Wo noch?** Suche nach denselben Auffälligkeiten auf allen Systemen.

Ein übernommenes System wird **neu aufgebaut, nicht gereinigt**. Du kannst nie sicher sein, alles gefunden zu haben. Mit der Vorlage und den Skripten aus Kapitel @hardening-servers ist ein Neuaufbau ohnehin schneller. Aus der Sicherung kommen nur die Daten, nicht die Programme.

Eine sinnvolle Reihenfolge:

1. Firewall und Technikverwaltung
2. Namensauflösung, Zeit und zentrale Anmeldung
3. Datensicherung und Sammelstelle für Protokolle
4. Die Anwendung, ohne die das Büro nicht arbeiten kann
5. Alles Übrige

Alle Passwörter und Schlüssel, die auf betroffenen Systemen lagen, gelten als bekannt und werden ersetzt. Überwache die wiederhergestellten Systeme einige Wochen lang besonders eng.

### Schritt 5: Auswerten

Die **Nachbereitung** (lessons learned) findet innerhalb von zwei Wochen statt, solange die Erinnerung frisch ist. Fünf Fragen genügen:

1. Was ist geschehen, mit Uhrzeiten?
2. Was hat gut funktioniert?
3. Was hat Zeit gekostet?
4. Welche Maßnahme hätte den Weg unterbrochen?
5. Was ändern wir, wer tut es, bis wann?

Gesucht werden Ursachen, keine Schuldigen. „Der Mitarbeiter hat geklickt“ ist keine Ursache. „Ein Klick genügte, um an alle Projektdaten zu kommen“ ist eine. Die Hochschule aus Kapitel @university-network hat ihren Bericht sogar veröffentlicht. Davon haben alle etwas, auch dieses Buch.

## Melden, wenn das BSI-Gesetz gilt {#reporting-when-the-bsi-act-applies}

Wen jede Organisation benachrichtigt, steht in Abschnitt @whom-you-call-and-what-you-report: Datenschutzaufsicht, Betroffene, Versicherung, Vertragspartner. Für wichtige und besonders wichtige Einrichtungen nach dem BSI-Gesetz kommt bei erheblichen Vorfällen eine zweite Uhr hinzu (§ 32 BSIG) [2]:

| Meldung an das BSI | Frist ab Kenntnis |
|---|---|
| Erstmeldung | 24 Stunden |
| Meldung mit einer ersten Bewertung | 72 Stunden |
| Abschlussmeldung | spätestens einen Monat nach der Meldung |

Wer erfasst ist und was außer der Meldung noch verlangt wird, steht in Abschnitt @nis-2-ten-points-and-a-signature. Kläre das heute und trage das Ergebnis in die Notfallkarte ein.

Beide Meldungen fragen nach Dingen, die nur die Technik weiß: seit wann, welche Systeme, welche Daten, was wurde getan. Schreib deshalb das Protokoll aus Schritt 1 so, dass die Leitung daraus abschreiben kann.

### Was auf der Karte dazukommt

In einem Netz mit eigener Firewall bekommt die Karte aus Abschnitt @the-emergency-card drei Zeilen mehr:

```text
   Server:      Tabelle <blocked> auf fw + Netzkarte trennen
   Zonen:       Regelwerk "Notfall" laden: ______________
   Sammelstelle: NICHT abschalten, Löschfrist anhalten
```

Das Regelwerk für die mittlere Zeile bereitest du an einem ruhigen Tag vor. Es lässt nichts mehr zwischen den Zonen durch. Übrig bleiben dein Zugang zur Firewall und zur Sammelstelle sowie die eigenen Protokolle der Firewall:

```text {on="fw, OpenBSD 8.0, pf" file="/etc/pf.emergency"}
# /etc/pf.emergency on fw: nothing between the zones, only admin may reach loghost
lan     = "vio0"
logzone = "vio3"
admin   = "10.10.10.10"
loghost = "10.10.50.20"

set block-policy drop
set skip on lo

block log all
pass in  on $lan inet proto tcp from $admin to ($lan) port 22
pass in  on $lan inet proto tcp from $admin to $loghost port 22
pass out on $logzone inet proto tcp to $loghost port { 22 514 }
```

Laden allein genügt nicht, denn bestehende Verbindungen laufen weiter. Beende sie für das Gastnetz und die DMZ, in beide Richtungen:

```console {on="fw, OpenBSD 8.0, pf"}
# pfctl -nf /etc/pf.emergency && pfctl -f /etc/pf.emergency
# pfctl -k 10.10.20.0/24
# pfctl -k 0.0.0.0/0 -k 10.10.20.0/24
# pfctl -k 10.10.30.0/24
# pfctl -k 0.0.0.0/0 -k 10.10.30.0/24
```

> **Dasselbe mit nftables: das Regelwerk „Notfall“.** Es ist eine zweite Datei, zum Beispiel `/etc/nftables.emergency`:
>
> ```text {on="Debian 13, nftables" file="/etc/nftables.emergency"}
> flush ruleset
> table inet fw {
>   chain input {
>     type filter hook input priority filter; policy drop;
>     iif "lo" accept
>     ip saddr 10.10.10.10 ip daddr 10.10.10.1 tcp dport 22 accept
>     ip saddr 10.10.50.20 ct state established accept
>   }
>   chain forward {
>     type filter hook forward priority filter; policy drop;
>     ip saddr 10.10.10.10 ip daddr 10.10.50.20 tcp dport 22 accept
>     ip saddr 10.10.50.20 ip daddr 10.10.10.10 tcp sport 22 ct state established accept
>   }
> }
> ```
>
> Hier fehlt die übliche Zeile `ct state established,related accept` mit Absicht. Dadurch enden alle anderen Verbindungen sofort, ganz ohne `conntrack`.

Deine eigene Sitzung von `admin` aus bleibt dabei stehen. Schreib dazu, was du damit verlierst: Auch `web` und `guest` liefern der Sammelstelle nichts mehr. Hast du die normalen Regeln wieder nötig, lädst du `/etc/pf.conf`.

## Der Jahresplan {#the-yearly-plan}

Der Kalender aus Abschnitt @the-office-calendar gilt weiter. In einem Netz mit eigenen Servern kommen diese Termine hinzu:

| Wann | Was | Kapitel |
|---|---|---|
| **täglich** | Bericht der Datensicherung und der Alarme, gefilterte Warnmeldungen | @server-backup, @monitoring, @vulnerabilities |
| **monatlich** | Neustarts und Geräte ohne Automatik aktualisieren | @vulnerabilities |
| | Alte Versionen auf der zweiten Kopie entfernen | @server-backup |
| | Mitglieder der Administratorgruppen mit der Liste vergleichen | @central-login |
| | Abgelaufene Ausnahmen entfernen | @university-network |
| **vierteljährlich** | Schwachstellenscan | @vulnerabilities |
| | Verzeichnis der Schlüssel und Zertifikate: Was läuft bald ab? | @keys-and-certificates |
| | Jeden Alarm einmal absichtlich auslösen | @monitoring |
| **halbjährlich** | OpenBSD auf die neue Version heben | @running-pf |
| | Regelmatrix von allen Zonen aus prüfen, unbenutzte Regeln abschalten | @planning-firewalls, @running-pf |
| | Unbenutzte VPN-Schlüssel entfernen | @vpn |
| | Notfallkonto ausprobieren | @central-login |
| | Bestandene Angriffssimulationen wiederholen | @simulating-attacks |
| | Einen ganzen Server zurücksichern, Zeit messen | @server-backup |
| **jährlich** | Folgenabschätzungen durchsehen | @requirements |
| | Vorfall am Tisch durchspielen, Regelwerk „Notfall“ zur Probe laden | @responding |
| | Schulung der Leitung, Liste der Teilnahmen prüfen | @requirements, @workplaces |
| | Mehrere Systeme in der richtigen Reihenfolge wiederherstellen | @server-backup |

## Übung: Der Vorfall am Tisch

Diese Übung braucht keinen Rechner, aber zwei bis fünf Menschen, darunter jemand von der Leitung. Eine Person leitet und liest vor.

**Teil A: Durchspielen (60 Minuten).** Nach jeder Lage beantwortet die Runde drei Fragen: Was wissen wir? Was tun wir jetzt? Wer tut es?

1. *Freitag, 16:40.* Der Alarm aus Abschnitt @friday-1640.
2. *17:05.* Auf der Sammelstelle findet ihr die erste Auffälligkeit am Webserver: Dienstag, 3:12 Uhr.
3. *17:30.* Ein Konto mit Administratorrechten hat sich am Mittwoch nachts an einem zweiten Server angemeldet. Die Person war im Urlaub.
4. *18:10.* Eine E-Mail trifft ein: Man habe eure Projektdaten und wolle Geld.
5. *18:30.* Eine Journalistin ruft an.
6. *Samstag, 9:00.* Die Datensicherung von Montag ist vorhanden, die von Dienstag bis Donnerstag auch.

**Teil B: Lücken notieren (15 Minuten).** Schreibt auf, an welchen Stellen niemand zuständig war oder eine Telefonnummer fehlte.

**Teil C: Das Regelwerk „Notfall“ (45 Minuten).** Lege auf `fw` die Datei aus Abschnitt @reporting-when-the-bsi-act-applies an. Öffne von `admin` und von `guest` aus je eine Verbindung zu `web`, die offen bleibt. Lade das Regelwerk mit der Rettungsleine aus Kapitel @setting-up-pf. Was machen die beiden Verbindungen? Beende dann die Zustände und miss von allen drei Zonen aus. Lade zum Schluss `/etc/pf.conf` und prüfe die Nachweistabelle.

**Teil D: Jahresplan (20 Minuten).** Übertrage die Tabelle aus Abschnitt @the-yearly-plan in den Kalender, in dem schon die Termine aus Kapitel @emergency stehen. Streiche, was nicht passt, und begründe es.

<details>
<summary>Lösungshinweise</summary>

- **Lage 1:** Protokoll beginnen, bestätigen, Server trennen und eingeschaltet lassen, Leitung informieren. Stufe „ernst“.
- **Lage 2:** Der Vorfall ist mindestens drei Tage alt. Sicherungen ab Dienstag sind verdächtig. Löschfristen für Protokolle anhalten.
- **Lage 3:** Jetzt ist es ein Notfall. Konto sperren, zweiten Server trennen, nach weiteren Anmeldungen dieses Kontos suchen, Datensicherung vom Netz nehmen, Fachleute und ZAC anrufen.
- **Lage 4:** Nicht antworten, nicht zahlen, E-Mail sichern. Personenbezogene Daten sind vermutlich betroffen. Die Frist von 72 Stunden läuft, auch am Wochenende.
- **Lage 5:** Nur die benannte Person spricht. Bekanntes, Unbekanntes, nächster Zeitpunkt.
- **Lage 6:** Die Sicherung von Montag liegt vor der ersten *bekannten* Auffälligkeit. Prüft trotzdem, ob es frühere gibt. Spätere Daten einzeln prüfen und nachtragen. Programme neu installieren, nicht zurücksichern.
- **Teil C:** Nach dem Laden laufen beide Verbindungen unverändert weiter, erst `pfctl -k` beendet sie. Danach bleiben zwei Zellen deiner Tabelle offen: SSH von `admin` zu `fw` und zu `loghost`. Ein anderer Rechner im LAN bekommt keine Antwort mehr. Bist du selbst ausgesperrt, hat `admin` eine andere Adresse als in der Datei.

Es gibt keine perfekte Lösung. Gut war die Übung, wenn Teil B nicht leer geblieben ist.

</details>

### So prüfst du deine Lösung

- Das Regelwerk „Notfall“ trennt alle Zonen, und die Technikverwaltung kommt noch auf `fw`.
- Jede Lücke aus Teil B hat eine zuständige Person und ein Datum.
- Im Jahresplan steht, wann das Regelwerk das nächste Mal geladen wird.

## Zusammenfassung

- Entscheidungen für den Ernstfall triffst du vorher, auch das Regelwerk dafür.
- Zuerst Protokoll beginnen und den Kanal wechseln, dann handeln.
- Trennen, nicht ausschalten. Nur bei laufender Verschlüsselung zählt allein die Schnelligkeit.
- Flüchtige Spuren zuerst sichern, danach nur mit Kopien arbeiten.
- Neu aufbauen statt reinigen, und erst, wenn der Weg hinein bekannt ist.
- Wer unter das BSI-Gesetz fällt, hat für die Erstmeldung 24 Stunden.
- Ein Jahresplan mit Terminen und Namen hält alles am Leben, was du in diesem Buch gebaut hast.

### Kontrollfragen

1. Warum ist es ein Fehler, einen verdächtigen Server sofort auszuschalten? Wann ist es trotzdem richtig?
2. Jonas sperrt den Webserver mit der Tabelle `<blocked>`. Welche Rechner erreicht der Angreifer von dort aus noch?
3. Die erste Auffälligkeit in den Protokollen ist von Dienstag. Warum ist die Sicherung von Montag trotzdem nicht automatisch sauber?
4. Du hast den Webserver neu aufgesetzt. Warum gehst du trotzdem erst ans Netz, wenn der Weg hinein bekannt ist?
5. Warum werden die Spuren aus dem Arbeitsspeicher vor denen auf der Platte gesichert?

<details>
<summary>Antworten</summary>

1. Der Inhalt des Arbeitsspeichers geht verloren und damit wichtige Spuren. Richtig ist es, wenn gerade Daten verschlüsselt werden und sich das System nicht schnell genug trennen lässt.
2. Alle in derselben Zone, denn dieser Verkehr läuft nicht über die Firewall. Deshalb wird zusätzlich die Netzkarte getrennt.
3. Dienstag ist nur der Tag, an dem zum ersten Mal etwas *bemerkt* wurde. Der Angreifer kann schon vorher da gewesen sein.
4. Die Lücke ist auf dem neuen System sonst wieder da, und der Angreifer kennt sie schon. Das Aufsetzen entfernt nur, was er hinterlassen hat.
5. Der Arbeitsspeicher ändert sich mit jeder Sekunde und verschwindet mit dem Strom. Die Platte wartet.

</details>

### Neue Begriffe

Sicherheitsvorfall, Eindämmung, Beweissicherung, Nachbereitung. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Du bist am Ende des Weges und zugleich wieder am Anfang: Nimm die Risikoliste aus Kapitel @risks zur Hand und bewerte sie neu. Einige Zeilen sind kleiner geworden, vielleicht ist eine neue dazugekommen. Das Glossar (Kapitel @glossary) begleitet dich dabei als Nachschlagewerk.

## Quellen {-}

1. NIST SP 800-61 Revision 3: Incident Response Recommendations and Considerations for Cybersecurity Risk Management, April 2025, <https://csrc.nist.gov/pubs/sp/800/61/r3/final>
2. BSI-Gesetz, § 32 Meldepflichten, <https://www.gesetze-im-internet.de/bsig_2025/__32.html>
3. DENIC: Final Report: DNS Outage of 5 May 2026, 11. Juni 2026, <https://blog.denic.de/en/final-report-dns-outage-of-5-may-2026/>

<!-- translated from 1bbec39427bab945f9c82df2d30b67b99259f270 -->
