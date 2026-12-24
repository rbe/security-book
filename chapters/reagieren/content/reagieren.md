# Reagieren und verbessern

**Lernziel:** Nach diesem Kapitel kannst du bei einem Sicherheitsvorfall in der richtigen Reihenfolge handeln und besitzt eine Notfallkarte, einen Plan für den Notbetrieb und einen Jahresplan.

**Voraussetzungen:** Kapitel @sicherheit-als-prozess, @pf-betreiben, @systeme-haerten und @ueberwachen.

> **Zum Stand:** Die Angaben zu Meldepflichten gelten für Deutschland, Stand Dezember 2026. Sie sind keine Rechtsberatung. Die Befehle für pf wurden auf OpenBSD 8.0 ausgeführt, der Sicherungspunkt mit Arbeitsspeicher auf Proxmox VE 9.3, beides in virtuellen Maschinen.

## Freitag, 16:40 Uhr

Auf Jonas' Telefon erscheint der Alarm aus Kapitel @ueberwachen: *Verbindung aus der DMZ ins LAN gesperrt.* Es ist der zwölfte Versuch in fünf Minuten. Jonas war am Webserver heute nicht. Sonst auch niemand.

In den nächsten Minuten wird er versucht sein, das Falsche zu tun: den Server ausschalten, schnell alle Updates einspielen, ein paar verdächtige Dateien löschen und hoffen, dass es am Montag gut ist. Jede dieser Handlungen vernichtet Spuren, und keine beantwortet die wichtigste Frage: *Ist der Angreifer noch woanders?*

Unter Druck denkt niemand gut. Deshalb wird vorher gedacht. Dieses Kapitel besteht aus Entscheidungen, die du an einem ruhigen Dienstag triffst.

## Ereignis oder Vorfall?

Nicht jeder Alarm ist ein Notfall. Ein **Sicherheitsvorfall** (security incident) liegt vor, wenn ein Schutzziel tatsächlich oder sehr wahrscheinlich verletzt ist. Lege Stufen fest, damit niemand lange überlegen muss:

| Stufe | Beispiel | Wer entscheidet | Zeit |
|---|---|---|---|
| **Gering** | Ein Rateversuch am VPN, gesperrt | Technik allein | nächster Arbeitstag |
| **Ernst** | Ein Server verhält sich fremd, ein Konto wurde übernommen | Technik, Leitung wird informiert | sofort |
| **Notfall** | Daten werden verschlüsselt, mehrere Systeme betroffen, Daten sind abgeflossen | Leitung | sofort, alle Wege |

> **Merksatz:** Im Zweifel eine Stufe höher. Ein Fehlalarm kostet einen Abend, ein übersehener Vorfall vielleicht das Büro.

Dazu gehört eine Zusage, die von der Leitung kommen muss: Wer etwas meldet, bekommt keinen Ärger, auch nicht, wenn er selbst auf den falschen Link geklickt hat. Wer Strafe fürchtet, meldet spät.

## Der Ablauf {#ablauf-bei-vorfaellen}

![Fünf Schritte vom Erkennen bis zum Auswerten mit den Aufgaben von Technik und Leitung](../images/ablauf.svg)

*Abbildung: Technik und Leitung arbeiten gleichzeitig. Jeder Schritt hat auf beiden Seiten eine Aufgabe.*

In englischen Anleitungen heißen die Schritte *detection*, *containment*, *evidence preservation*, *recovery* und *lessons learned*, das Ganze *incident response*. Der Ablauf ist kein strenges Nacheinander. Oft findest du beim Aufräumen eine weitere Maschine und beginnst dort von vorn. Auch die amerikanische Behörde NIST beschreibt die Reaktion auf Vorfälle inzwischen als Teil des laufenden Risikomanagements und nicht mehr als einmaligen Ablauf [1].

### Schritt 1: Erkennen und bestätigen

Zwei Dinge zuerst, noch vor jedem Befehl:

1. **Beginne ein Protokoll.** Papier oder ein Rechner, der nicht betroffen ist. Uhrzeit, Beobachtung, Handlung, Name. Du brauchst es später für die Meldung, die Versicherung und die Auswertung.
2. **Wechsle den Kanal.** Ist das eigene Netz betroffen, liest der Angreifer womöglich E-Mail und Chat mit. Telefoniert.

Dann prüfst du, ob der Alarm stimmt. Der Zettel aus Abschnitt @vom-alarm-zum-menschen sagt dir, wie. Sieh auf der Sammelstelle nach, nicht auf dem verdächtigen Rechner, denn dessen Auskünften kannst du nicht mehr trauen.

### Schritt 2: Eindämmen

**Eindämmung** (containment) heißt: Es wird nicht schlimmer. Trenne den Rechner vom Netz, aber **schalte ihn nicht aus**. Im Arbeitsspeicher liegen Spuren, die mit dem Strom verschwinden: laufende Programme, offene Verbindungen, manchmal sogar Schlüssel.

Auf `fw` (OpenBSD) mit der Tabelle aus Kapitel @pf-einrichten:

```console
# pfctl -t gesperrt -T add 10.10.30.10
# pfctl -k 10.10.30.10
# pfctl -k 0.0.0.0/0 -k 10.10.30.10
```

Die beiden letzten Zeilen beenden bestehende Verbindungen von diesem Rechner und zu ihm. Ohne sie laufen sie weiter, wie du aus Kapitel @pf-einrichten weißt.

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

   ```console
   # qm snapshot 231 vorfall --vmstate 1
   ```

2. **Netzzustand der Firewall und Protokolle.**

   ```console
   # pfctl -ss > zustaende.txt
   # cp /var/log/pflog* /var/vorfall/
   ```

3. **Datenträger.** Eine Kopie des ganzen Datenträgers, bevor jemand etwas aufräumt.
4. **Prüfsummen** über alles, notiert im Protokoll:

   ```console
   $ sha256sum * > pruefsummen.txt
   ```

Arbeite danach nur noch mit Kopien. Denke an die Aufbewahrung: Protokolle, die nach 90 Tagen automatisch gelöscht werden, müssen jetzt davon ausgenommen werden.

Bei einem Notfall hole für diesen Schritt Fachleute. Unsachgemäßes Suchen auf dem laufenden System richtet oft mehr Schaden an als Abwarten.

### Schritt 4: Wiederherstellen

Drei Fragen musst du beantworten können, *bevor* du etwas wieder ans Netz lässt:

- **Wie** ist jemand hereingekommen? Sonst ist er am Montag wieder da.
- **Seit wann?** Davon hängt ab, welche Datensicherung noch sauber ist.
- **Wo noch?** Suche nach denselben Auffälligkeiten auf allen Systemen.

Ein übernommenes System wird **neu aufgebaut, nicht gereinigt**. Du kannst nie sicher sein, alles gefunden zu haben. Mit der Vorlage und den Skripten aus Kapitel @systeme-haerten ist ein Neuaufbau ohnehin schneller. Aus der Sicherung kommen nur die Daten, nicht die Programme.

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

Gesucht werden Ursachen, keine Schuldigen. „Der Mitarbeiter hat geklickt“ ist keine Ursache. „Ein Klick genügte, um an alle Projektdaten zu kommen“ ist eine. Die Hochschule aus Kapitel @hochschulnetz hat ihren Bericht sogar veröffentlicht. Davon haben alle etwas, auch dieses Buch.

## Melden

Manche Meldungen sind Pflicht und haben kurze Fristen. Die Uhr läuft ab dem Moment, in dem du davon *weißt*, nicht erst, wenn alles aufgeklärt ist.

| Wem | Wann | Frist |
|---|---|---|
| **Datenschutzaufsicht** des Bundeslandes | Personenbezogene Daten sind betroffen, und ein Risiko für die Menschen ist nicht unwahrscheinlich (Art. 33 DSGVO) | unverzüglich, möglichst binnen 72 Stunden |
| **Betroffene Personen** | Das Risiko für sie ist voraussichtlich hoch (Art. 34 DSGVO) | unverzüglich |
| **BSI** | Nur wichtige und besonders wichtige Einrichtungen nach dem BSI-Gesetz, bei erheblichen Vorfällen (§ 32 BSIG) | Erstmeldung binnen 24 Stunden, Meldung binnen 72 Stunden, Abschluss spätestens einen Monat danach |
| **Versicherung** | Wenn eine Cyberversicherung besteht | laut Vertrag, oft sofort |
| **Vertragspartner** | Wenn deren Daten betroffen sind | laut Vertrag |

Auch eine Verschlüsselung durch Erpresser ist eine Datenschutzverletzung, selbst wenn nichts abgeflossen ist, denn die Daten sind nicht mehr verfügbar. Fehlen dir innerhalb der 72 Stunden noch Einzelheiten, melde, was du weißt, und reiche den Rest nach [2]. Begründe schriftlich, wenn du *nicht* meldest. Die EU verhandelt über eine längere Frist und eine höhere Schwelle für die Meldung. Beschlossen ist das nicht, es gelten die 72 Stunden (Kapitel @datenschutz).

Ob deine Organisation unter das BSI-Gesetz fällt, klärst du am besten heute und nicht am Tag des Vorfalls. Als Faustregel nach § 28 BSIG: Erfasst sind Unternehmen aus den im Gesetz genannten Branchen ab 50 Beschäftigten oder ab mehr als 10 Millionen Euro Umsatz und Bilanzsumme, einzelne Arten von Diensten auch darunter [7]. Bildungseinrichtungen gelten im Sinne des Gesetzes nicht als Forschungseinrichtungen (§ 2 BSIG). Eine Hochschule ist damit nicht automatisch außen vor: Sie kann mit einzelnen Tätigkeiten unter das Gesetz fallen, und das Landesrecht kann eigene Meldepflichten enthalten. Lass das juristisch klären.

### NIS-2: mehr als melden

Das BSI-Gesetz setzt die europäische Richtlinie **NIS-2** um. Unter diesem Namen steht sie in den Angeboten, die du bekommst. Fällst du darunter, ist die Meldung nur ein Teil. § 30 BSIG verlangt Maßnahmen, die geeignet, verhältnismäßig und wirksam sind, und dass du sie dokumentierst [8]. Die Mindestliste hat zehn Punkte. Das meiste davon kennst du:

| § 30 Abs. 2 verlangt, gekürzt | In diesem Buch |
|---|---|
| 1. Risikoanalyse und Sicherheitskonzept | @sicherheit-als-prozess, @eine-risikoanalyse-zwei-fragen |
| 2. Bewältigung von Vorfällen | @reagieren |
| 3. Aufrechterhaltung des Betriebs, Sicherung, Wiederherstellung, Krisenmanagement | @datensicherung, @arbeiten-während-die-it-steht |
| 4. Sicherheit der Lieferkette, also deiner Dienstleister | nur teilweise: @was-du-liefern-musst, @konten-außerhalb-des-hauses |
| 5. Sicherheit bei Kauf, Entwicklung und Wartung, Umgang mit Schwachstellen | @schwachstellen, @owasp |
| 6. Prüfen, ob die Maßnahmen wirken | @nmap, @angriffe-simulieren, jede Gegenprobe |
| 7. Grundlegende Schulungen und Sensibilisierung | @e-mail-technik-und-eine-regel-für-menschen |
| 8. Kryptografie | @kryptografie |
| 9. Personal, Zugriffskontrolle, Verwaltung der Systeme | @systeme-haerten, @zentrale-anmeldung |
| 10. Mehrfaktor-Anmeldung, gesicherte Kommunikation, auch im Notfall | @yubikey-schlüssel-zum-anfassen, @zentrale-anmeldung, @ablauf-bei-vorfaellen |

Die Leitung kann das nicht an die Technik abgeben. Nach § 38 BSIG muss die Geschäftsleitung die Maßnahmen umsetzen und überwachen und selbst regelmäßig an Schulungen teilnehmen. Verletzt sie das schuldhaft, haftet sie ihrer Einrichtung für den Schaden [9].

**Und wenn du nicht darunterfällst?** Dann trifft es dich womöglich über Punkt 4. Größere Auftraggeber müssen auf ihre Lieferanten achten und schicken Fragebögen. Antworte ehrlich und mit Nachweisen: Das Datum der letzten Rücksicherung überzeugt mehr als ein Kreuz bei „ja“. Die Tabelle taugt auch ohne Pflicht als Prüfliste, ob in deinem Netz ein ganzes Thema fehlt.

### Anzeige

Die Polizeien der Länder und des Bundes haben **Zentrale Ansprechstellen Cybercrime** (ZAC) für Unternehmen und Einrichtungen [3]. Ruf früh an. Die Fachleute dort beraten auch dabei, welche Spuren zu sichern sind.

### Lösegeld

Die Polizei rät ausdrücklich davon ab, zu zahlen [4]. Eine Zahlung garantiert weder den Schlüssel noch das Schweigen der Täter, und sie bezahlt den nächsten Angriff. Die Entscheidung trifft die Leitung, nicht die Technik, und zwar nach Rücksprache mit Polizei und Rechtsberatung. Wer eine geprobte Rücksicherung hat, muss sie gar nicht erst treffen.

## Reden

Während die Technik arbeitet, fragt der Rest der Welt. Bestimme *eine* Person, die spricht. Für sie gilt:

- **Sage, was du weißt, was du nicht weißt und wann du dich wieder meldest.** Und melde dich dann.
- **Keine Vermutungen** über Täter oder Ausmaß.
- **Zuerst die eigenen Leute.** Sie bekommen die Anrufe.

Ein Entwurf für den ersten Tag, den du an deine Organisation anpasst:

```text
Seit heute Nachmittag sind Teile unserer IT aus Sicherheitsgründen
abgeschaltet. Wir untersuchen einen möglichen Angriff.
Bitte schaltet eure Rechner nicht aus und nicht neu ein und
schließt keine USB-Speicher an.
Telefonisch sind wir erreichbar. Projektfristen klären wir einzeln.
Nächste Nachricht: morgen, 10 Uhr, auch wenn es nichts Neues gibt.
```

## Die Notfallkarte

Ein Handbuch von 60 Seiten liest am Freitagabend niemand. Eine Seite schon. Sie hängt **ausgedruckt** neben dem Netzschrank und liegt bei den Verantwortlichen zu Hause, denn eine Datei auf dem verschlüsselten Server hilft nicht. Für alle Mitarbeitenden bietet das BSI eine fertige IT-Notfallkarte an, in die du nur noch eine Telefonnummer einträgst [5].

Die Karte für die Technik sieht so aus:

```text
NOTFALLKARTE IT                              Stand: ____________

1. RUHE. Protokoll beginnen: Uhrzeit, Beobachtung, Name.
2. ANRUFEN (nicht mailen):
   Technik:     ______________   Vertretung: ______________
   Leitung:     ______________   Vertretung: ______________
3. TRENNEN, NICHT AUSSCHALTEN.
   Server:      Tabelle <gesperrt> + Netzkarte trennen
   Internet:    Stecker mit ROTEM Aufkleber
   Sicherung:   Stecker mit BLAUEM Aufkleber
   Läuft eine Verschlüsselung: alles sofort trennen.
4. NICHTS löschen, nichts neu installieren, nichts bezahlen.
5. HILFE:
   Dienstleister für Vorfälle: ______________ Vertrag: ______
   ZAC der Landespolizei:      ______________
   Versicherung:               ______________ Nr.: __________
6. FRISTEN ab jetzt:
   24 Std. BSI (falls betroffen)   72 Std. Datenschutzaufsicht
7. ZUGANGSDATEN für den Notfall: versiegelter Umschlag, Ort: ____
```

Denke rechtzeitig an die Zugangsdaten. Liegen alle Passwörter im Passwortmanager und der Passwortmanager auf einem betroffenen Server, steht ihr vor der Tür. Ein versiegelter Umschlag im Tresor löst das Problem.

## Arbeiten, während die IT steht

Die Technik braucht für den Neuaufbau Tage. In der Zwischenzeit klingelt das Telefon, der Bauantrag muss am Mittwoch beim Amt sein, und am Monatsende wollen alle ihr Gehalt. **Notbetrieb** (fallback operation) heißt: Die wichtigste Arbeit geht ohne den Server weiter, langsamer und mit Papier.

Das kann die Technik nicht allein planen, denn sie weiß nicht, welche Arbeit warten kann. Setz dich mit der Leitung und je einer Person aus jedem Bereich zusammen und fülle diese Tabelle aus. Beim Planungsbüro sieht sie so aus:

| Dienst | Längster erträglicher Ausfall | Bis dahin so | Wiederherstellen als |
|---|---|---|---|
| Telefon | 1 Stunde | Rufumleitung auf zwei Mobiltelefone, beim Anbieter einschaltbar | 1. |
| E-Mail | 1 Tag | Notfallpostfach bei einem anderen Anbieter, Adresse steht auf der Karte | 2. |
| Projektdaten | 2 Tage | Pläne der laufenden Wettbewerbe liegen als PDF auf einem verschlüsselten Datenträger im Tresor, jeden Freitag erneuert | 3. |
| Zeichenprogramm | 3 Tage | Zwei Notebooks mit eigener Lizenz, die nicht im Netz hängen | 4. |
| Gehälter | bis zum 27. des Monats | Mit Bank und Steuerbüro vorab vereinbart: Zahlung wie im Vormonat, abgerechnet wird später | 5. |
| Website | 2 Wochen | Eine Seite beim Hoster mit Telefonnummer | 6. |

Drei Dinge fallen beim Ausfüllen fast immer auf:

- **Die zweite Spalte** (maximum tolerable downtime, MTD) **ist kürzer als die Zeit für die Rücksicherung.** Aus der Übung in Kapitel @datensicherung weißt du, wie lange sie dauert. Passt das nicht zusammen, brauchst du einen besseren Ersatz oder eine schnellere Sicherung. Die Leitung entscheidet, wofür sie bezahlt.
- **Dienste hängen aneinander.** Das Zeichenprogramm fragt beim Start einen Lizenzserver, der Lizenzserver braucht die zentrale Anmeldung und die den DNS. Schreibe hinter jeden Dienst, was er zum Leben braucht. Daraus ergibt sich die Reihenfolge in Schritt 4 aus Abschnitt @ablauf-bei-vorfaellen.
- **Der Ersatz ist selbst nicht vorbereitet.** Eine Rufumleitung, für die man sich am abgeschalteten Server anmelden muss, ist keine.

Für den ersten Tag kommt eine Mappe aus Papier dazu: Telefonnummern der Kundschaft und der laufenden Baustellen, Fristen der nächsten vier Wochen, Vordrucke für Bestellungen und Stunden, Ansprechpartner bei Bank und Steuerbüro. In der Mappe stehen personenbezogene Daten, also gehört sie in den Schrank mit Schloss. Jemand erneuert sie einmal im Quartal, und der Name steht im Jahresplan.

Was im Notbetrieb entsteht, muss später zurück in die Systeme. Sammelt deshalb alles an *einem* Ort und schreibt Datum und Namen darauf.

### Wenn nur der Strom weg ist

Der häufigste Ausfall hat mit Angreifern nichts zu tun. Eine unterbrechungsfreie Stromversorgung (USV, englisch UPS) überbrückt Minuten. Sie reicht, um Server geordnet herunterzufahren, wenn ihnen jemand Bescheid gibt. Richte das ein und zieh einmal im Jahr zur Probe den Stecker *der USV*, nach Feierabend und mit frischer Datensicherung. Eine alte Batterie fällt sonst erst auf, wenn sie gebraucht wird. An die USV gehören auch die Firewall und die Box des Anbieters, sonst laufen die Server für niemanden.

## Der Jahresplan

Damit schließt sich der Kreislauf aus Kapitel @sicherheit-als-prozess. Sicherheit entsteht durch Wiederholung, und Wiederholung braucht Termine. Dieser Plan fasst die Prüfungen aus allen Kapiteln zusammen:

| Wann | Was | Kapitel |
|---|---|---|
| **täglich** | Bericht der Datensicherung und der Alarme, gefilterte Warnmeldungen | @datensicherung, @ueberwachen, @schwachstellen |
| **monatlich** | Neustarts und Geräte ohne Automatik aktualisieren | @schwachstellen |
| | Eine Datei zurücksichern, alte Versionen auf der zweiten Kopie entfernen | @datensicherung |
| | Mitglieder der Administratorgruppen mit der Liste vergleichen | @zentrale-anmeldung |
| | Abgelaufene Ausnahmen und Konten Ausgeschiedener entfernen | @hochschulnetz, @systeme-haerten |
| **vierteljährlich** | Bestandsaufnahme mit nmap, Vergleich mit dem letzten Mal | @nmap |
| | Schwachstellenscan | @schwachstellen |
| | Testdatei auf einem Arbeitsplatz: Schlägt der Virenschutz an? | @systeme-haerten |
| | Mappe für den Notbetrieb erneuern | @reagieren |
| | Löschfristen prüfen: Wie alt ist der älteste Eintrag? | @datenschutz |
| | Jeden Alarm einmal absichtlich auslösen | @ueberwachen |
| **halbjährlich** | OpenBSD auf die neue Version heben | @pf-betreiben |
| | Regelmatrix von allen Zonen aus prüfen, unbenutzte Regeln abschalten | @firewalls-planen, @pf-betreiben |
| | Unbenutzte VPN-Schlüssel entfernen | @vpn |
| | Notfallkonto ausprobieren | @zentrale-anmeldung |
| | Rückrufregel proben, SPF und DMARC nachsehen | @systeme-haerten |
| | Konten außerhalb des Hauses durchgehen: Vertrag, zweiter Faktor, Weg zurück | @systeme-haerten |
| | Bestandene Angriffssimulationen wiederholen | @angriffe-simulieren |
| | Einen ganzen Server zurücksichern, Zeit messen | @datensicherung |
| **jährlich** | Risikoliste neu bewerten, mit der Leitung | @sicherheit-als-prozess |
| | Verzeichnis der Verarbeitungen und Folgenabschätzungen durchsehen | @datenschutz |
| | Vorfall am Tisch durchspielen, Notfallkarte erneuern | @reagieren |
| | Schulung der Leitung, Liste der Teilnahmen prüfen | @systeme-haerten |
| | Mehrere Systeme in der richtigen Reihenfolge wiederherstellen | @datensicherung |
| | Geräte ohne künftige Updates ersetzen | @systeme-haerten |
| | Stecker der USV ziehen, Batterie prüfen | @reagieren |

Für ein Büro mit zwölf Leuten sind das nach der Einrichtung einige Stunden im Monat. Trage sie als feste Termine ein, mit Namen. Was nur in einem Dokument steht, findet nicht statt.

## Wo anfangen?

Das Labor hat bei null begonnen. Dein echtes Netz läuft seit Jahren, niemand hat es geplant, und du sollst es nebenbei sicherer machen. Der Jahresplan setzt voraus, dass alles eingerichtet ist. Diese Liste bringt dich dorthin. Sie ist für ein kleines Büro gedacht und nach Nutzen je Stunde sortiert.

**Vorher:** Hol dir den Auftrag schriftlich (Abschnitt @die-schriftliche-erlaubnis), auch im eigenen Haus. Wer eine Regel einführt, die andere stört, braucht jemanden im Rücken.

### Die erste Woche

| Tag | Was | Fertig, wenn | Kapitel |
|---|---|---|---|
| 1 | Eine Datei aus der Datensicherung zurückholen | die Datei sich öffnen lässt, oder du weißt, dass es keine Sicherung gibt | @datensicherung |
| 2 | Eine Kopie der Daten vom Netz trennen, notfalls auf eine USB-Platte | die Platte im Schrank eines anderen Hauses liegt | @datensicherung |
| 3 | Zweiter Faktor für Postfächer, Domain und alle Administratoren | du dich ohne ihn nicht mehr anmelden kannst | @kryptografie, @systeme-haerten |
| 4 | Automatische Updates überall einschalten | die Liste der Geräte ohne Automatik geschrieben ist | @systeme-haerten, @schwachstellen |
| 5 | Rückrufregel unterschreiben lassen, Notfallkarte aufhängen | jede Nummer auf der Karte einmal angerufen wurde | @systeme-haerten, @reagieren |

Eine Firewallregel steht nicht darauf. Nach dieser Woche überlebt das Büro einen schlechten Tag, und das ist mehr wert als jede Zone.

### Der erste Monat

| Woche | Was | Fertig, wenn | Kapitel |
|---|---|---|---|
| 2 | Bestandsaufnahme: alle Geräte, alle offenen Ports, alle Konten | zu jeder Zeile ein Name gehört | @nmap, @systeme-haerten |
| 3 | Aufräumen: Konten Ausgeschiedener, unbekannte Portweiterleitungen, Administratorrechte im Alltag | jede übrig gebliebene Ausnahme begründet ist | @pf-einrichten, @systeme-haerten, @zentrale-anmeldung |
| 4 | Gäste und Geräte ohne Updates in ein eigenes Netz | ein Test aus dem Gastnetz das Büro nicht mehr findet | @wlan |
| 5 | Risikoliste schreiben und mit der Leitung bewerten | drei Maßnahmen beschlossen sind, mit Datum | @sicherheit-als-prozess |

### Das erste Vierteljahr

Jetzt lohnt sich das Größere, in dieser Reihenfolge: die Sicherung, die der Server nicht löschen kann (Kapitel @datensicherung), Rechte auf dem gemeinsamen Laufwerk (Abschnitt @gemeinsame-laufwerke-ein-projekt-nicht-alle), Matrix und Zonen (Kapitel @firewalls-planen und @pf-einrichten), Alarme zu einem Menschen (Kapitel @ueberwachen). Danach beginnt der Jahresplan aus dem vorigen Abschnitt.

### Damit niemand flucht

- **Eine Änderung auf einmal,** angekündigt, mit einem Weg zurück. Nie am Freitag.
- **Erst aufzeichnen, dann sperren.** Lass eine neue Regel zwei Wochen lang nur mitschreiben, was sie verbieten würde. So findest du die Buchhaltungssoftware, die niemand erwähnt hat.
- **Erledigt ist, was geprüft ist.** Die dritte Spalte in den Tabellen ist die eigentliche Liste.
- **Schreib auf, was du *nicht* tust,** und lass die Leitung es abnicken. Ein bewusst getragenes Risiko ist in Ordnung (Abschnitt @vier-arten-mit-einem-risiko-umzugehen). Eines, das nur du kennst, wird im Ernstfall deines.

## Übung: Der Vorfall am Tisch

Diese Übung braucht keinen Rechner, aber zwei bis fünf Menschen, darunter jemand von der Leitung. Eine Person leitet und liest vor.

**Teil A: Durchspielen (60 Minuten).** Nach jeder Lage beantwortet die Runde drei Fragen: Was wissen wir? Was tun wir jetzt? Wer tut es?

1. *Freitag, 16:40.* Der Alarm aus Abschnitt @freitag-1640-uhr.
2. *17:05.* Auf der Sammelstelle findet ihr die erste Auffälligkeit am Webserver: Dienstag, 3:12 Uhr.
3. *17:30.* Ein Konto mit Administratorrechten hat sich am Mittwoch nachts an einem zweiten Server angemeldet. Die Person war im Urlaub.
4. *18:10.* Eine E-Mail trifft ein: Man habe eure Projektdaten und wolle Geld.
5. *18:30.* Eine Journalistin ruft an.
6. *Samstag, 9:00.* Die Datensicherung von Montag ist vorhanden, die von Dienstag bis Donnerstag auch.

**Teil B: Lücken notieren (15 Minuten).** Schreibt auf, an welchen Stellen niemand zuständig war oder eine Telefonnummer fehlte.

**Teil C: Notfallkarte (30 Minuten).** Füllt die Karte aus Abschnitt @die-notfallkarte für eure Organisation aus. Ruft jede Nummer einmal an.

**Teil D: Ein Tag ohne Server (45 Minuten).** Füllt die Tabelle aus Abschnitt @arbeiten-während-die-it-steht für die fünf wichtigsten Dienste eurer Organisation aus. Probiert dann einen Ersatz wirklich aus, am besten die Rufumleitung.

**Teil E: Jahresplan (30 Minuten).** Steht bei dir noch wenig, trage zuerst die Woche aus Abschnitt @wo-anfangen ein. Übertrage dann den Plan aus Abschnitt @der-jahresplan in deinen Kalender. Streiche, was nicht passt, und begründe es.

<details>
<summary>Lösungshinweise</summary>

- **Lage 1:** Protokoll beginnen, bestätigen, Server trennen und eingeschaltet lassen, Leitung informieren. Stufe „ernst“.
- **Lage 2:** Der Vorfall ist mindestens drei Tage alt. Sicherungen ab Dienstag sind verdächtig. Löschfristen für Protokolle anhalten.
- **Lage 3:** Jetzt ist es ein Notfall. Konto sperren, zweiten Server trennen, nach weiteren Anmeldungen dieses Kontos suchen, Datensicherung vom Netz nehmen, Fachleute und ZAC anrufen.
- **Lage 4:** Nicht antworten, nicht zahlen, E-Mail sichern. Personenbezogene Daten sind vermutlich betroffen. Die Frist von 72 Stunden läuft, auch am Wochenende.
- **Lage 5:** Nur die benannte Person spricht. Bekanntes, Unbekanntes, nächster Zeitpunkt.
- **Lage 6:** Die Sicherung von Montag liegt vor der ersten *bekannten* Auffälligkeit. Prüft trotzdem, ob es frühere gibt. Spätere Daten einzeln prüfen und nachtragen. Programme neu installieren, nicht zurücksichern.
- **Teil D:** Steht in der zweiten Spalte überall „sofort“, hat die Runde noch nicht über Geld gesprochen. Fragt bei jedem Dienst, was am zweiten Tag tatsächlich geschähe.

Es gibt keine perfekte Lösung. Gut war die Übung, wenn Teil B nicht leer geblieben ist.

</details>

### So prüfst du deine Lösung

- Die Notfallkarte ist ausgedruckt, und jede Nummer darauf wurde getestet.
- Eine Person, die nicht dabei war, kann mit der Karte die ersten drei Schritte ausführen.
- Jede Lücke aus Teil B hat eine zuständige Person und ein Datum.
- Für fünf Dienste gibt es einen Ersatz, und einer davon wurde ausprobiert.
- Der nächste Termin für diese Übung steht im Kalender.

## Zusammenfassung

- Entscheidungen für den Ernstfall triffst du vorher.
- Zuerst Protokoll beginnen und den Kanal wechseln, dann handeln.
- Trennen, nicht ausschalten. Nur bei laufender Verschlüsselung zählt allein die Schnelligkeit.
- Flüchtige Spuren zuerst sichern, danach nur mit Kopien arbeiten.
- Neu aufbauen statt reinigen, und erst, wenn der Weg hinein bekannt ist.
- Für jeden wichtigen Dienst steht fest, wie lange er fehlen darf und was ihn so lange ersetzt.
- Fällt deine Organisation unter NIS-2, gehören zehn Bereiche von Maßnahmen dazu, und die Leitung steht dafür ein.
- Meldefristen laufen ab Kenntnis, auch am Wochenende.
- In einem gewachsenen Netz beginnst du mit Rücksicherung, zweitem Faktor und Updates, nicht mit Zonen.
- Ein Jahresplan mit Terminen und Namen hält alles am Leben, was du in diesem Buch gebaut hast.

### Kontrollfragen

1. Warum ist es ein Fehler, einen verdächtigen Server sofort auszuschalten? Wann ist es trotzdem richtig?
2. Jonas sperrt den Webserver mit der Tabelle `<gesperrt>`. Welche Rechner erreicht der Angreifer von dort aus noch?
3. Am Montag um 9 Uhr entdeckst du, dass am Freitag Kundendaten abgeflossen sind. Ab wann laufen die 72 Stunden?
4. Warum genügt es nicht, ein übernommenes System mit einem Virenscanner zu reinigen?
5. Warum kann die Technik nicht allein festlegen, in welcher Reihenfolge die Dienste zurückkommen?

<details>
<summary>Antworten</summary>

1. Der Inhalt des Arbeitsspeichers geht verloren und damit wichtige Spuren. Richtig ist es, wenn gerade Daten verschlüsselt werden und sich das System nicht schnell genug trennen lässt.
2. Alle in derselben Zone, denn dieser Verkehr läuft nicht über die Firewall. Deshalb wird zusätzlich die Netzkarte getrennt.
3. Ab Montag, 9 Uhr, denn da wurde die Verletzung bekannt. Sie enden am Donnerstag um 9 Uhr.
4. Der Scanner findet nur Bekanntes. Zusätzliche Konten, geänderte Einstellungen oder unbekannte Hintertüren bleiben womöglich zurück.
5. Sie kennt die Abhängigkeiten, aber nicht die Fristen. Ob das Gehalt oder der Bauantrag zuerst dran ist, weiß die Leitung.

</details>

### Neue Begriffe

Sicherheitsvorfall, Eindämmung, Beweissicherung, NIS-2, Nachbereitung, Notbetrieb. Kurze Erklärungen stehen im Glossar (Kapitel @glossar).

### Ausblick

Du bist am Ende des Weges und zugleich wieder am Anfang: Nimm die Risikoliste aus Kapitel @sicherheit-als-prozess zur Hand und bewerte sie neu. Einige Zeilen sind kleiner geworden, vielleicht ist eine neue dazugekommen. Das Glossar (Kapitel @glossar) begleitet dich dabei als Nachschlagewerk.

## Quellen {-}

1. NIST SP 800-61 Revision 3: Incident Response Recommendations and Considerations for Cybersecurity Risk Management, April 2025, <https://csrc.nist.gov/pubs/sp/800/61/r3/final>
2. Europäischer Datenschutzausschuss: Leitfaden für kleine Unternehmen, Datenschutzverletzungen, <https://edpb.europa.eu/sme-data-protection-guide/data-breaches_de>
3. Zentrale Ansprechstellen Cybercrime der Polizeien, <https://www.allianz-fuer-cybersicherheit.de/ACS/ZACs>
4. Polizei Nordrhein-Westfalen: Informationsblatt Ransomware, 2022, <https://polizei.nrw>
5. BSI: IT-Notfallkarte „Verhalten bei IT-Notfällen“, <https://www.bsi.bund.de>
6. BSI-Gesetz, § 32 Meldepflichten, <https://www.gesetze-im-internet.de/bsig_2025/__32.html>
7. BSI-Gesetz, § 28 Besonders wichtige Einrichtungen und wichtige Einrichtungen, <https://www.gesetze-im-internet.de/bsig_2025/__28.html>
8. BSI-Gesetz, § 30 Risikomanagementmaßnahmen, <https://www.gesetze-im-internet.de/bsig_2025/__30.html>
9. BSI-Gesetz, § 38 Pflichten der Geschäftsleitung, <https://www.gesetze-im-internet.de/bsig_2025/__38.html>
