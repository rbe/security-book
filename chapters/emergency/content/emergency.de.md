# Wo anfangen, und was im Notfall

**Lernziel:** Nach diesem Kapitel weißt du, womit du in einem gewachsenen Büronetz anfängst, und du besitzt eine Notfallkarte, einen Plan für den Notbetrieb und einen Kalender mit den Prüfungen des Jahres.

**Voraussetzungen:** Kapitel @risks, @workplaces und @office-backup. Für die Übung brauchst du zwei bis fünf Menschen, darunter jemand von der Leitung.

> **Zum Stand:** Die Angaben zu Meldepflichten gelten für Deutschland, Stand Dezember 2026. Sie sind keine Rechtsberatung.

## Montag, 7:50 Uhr {#monday-750}

Mira ist an diesem Montag die Erste. Sie schaltet das Licht ein, die Kaffeemaschine und ihren Rechner. Auf dem Bildschirm steht ein Text, den sie nicht geschrieben hat, in ordentlichem Englisch. Er bedauert die Umstände. Die Projekte heißen alle noch wie am Freitag, nur steht hinter jedem Namen ein Punkt und ein Wort, das sie nicht kennt.

Jonas sitzt beim Zahnarzt. Sein Telefon liegt im Mantel, und der Mantel hängt im Flur.

Mira hat jetzt zwei Möglichkeiten. Sie kann den Rechner ausschalten, wieder einschalten und hoffen. Oder sie dreht sich um und liest das Blatt, das seit drei Wochen neben dem Netzschrank hängt und auf dem oben steht: RUHE.

In dieser Reihenfolge ist das Kapitel geschrieben: zuerst die Wochen *davor*, damit es ein solches Blatt überhaupt gibt, danach der Montag selbst.

## Wo anfangen? {#where-to-start}

Dein Netz läuft seit Jahren, niemand hat es geplant, und du sollst es nebenbei sicherer machen. Wer in dieser Lage alle Kapitel der Reihe nach abarbeitet, ist im März bei den Firewallregeln und hat noch keine Datensicherung. Diese Liste ist anders sortiert, nach Nutzen je Stunde.

**Vorher:** Hol dir den Auftrag schriftlich (Abschnitt @the-written-permission), auch im eigenen Haus. Wer eine Regel einführt, die andere stört, braucht jemanden im Rücken.

### Die erste Woche

| Tag | Was | Fertig, wenn | Kapitel |
|---|---|---|---|
| 1 | Eine Datei aus der Datensicherung zurückholen | die Datei sich öffnen lässt, oder du weißt, dass es keine Sicherung gibt | @office-backup |
| 2 | Eine Kopie der Daten vom Netz trennen, notfalls auf eine USB-Platte | die Platte im Schrank eines anderen Hauses liegt | @office-backup |
| 3 | Zweiter Faktor für Postfächer, Domain und alle Administratoren | du dich ohne ihn nicht mehr anmelden kannst | @cryptography, @workplaces, @office-cloud |
| 4 | Automatische Updates überall einschalten | die Liste der Geräte ohne Automatik geschrieben ist | @your-computer, @workplaces |
| 5 | Rückrufregel unterschreiben lassen, Notfallkarte aufhängen | jede Nummer auf der Karte einmal angerufen wurde | @workplaces, @emergency |

Eine Firewallregel steht nicht darauf. Nach dieser Woche überlebt das Büro einen schlechten Tag, und das ist mehr wert als jede Regel im Router.

### Der erste Monat

| Woche | Was | Fertig, wenn | Kapitel |
|---|---|---|---|
| 2 | Bestandsaufnahme: alle Geräte, alle offenen Ports, alle Konten | zu jeder Zeile ein Name gehört | @nmap, @workplaces |
| 3 | Aufräumen: Konten Ausgeschiedener, unbekannte Portweiterleitungen, Administratorrechte im Alltag | jede übrig gebliebene Ausnahme begründet ist | @wifi, @workplaces |
| 4 | Gäste und Geräte ohne Updates in ein eigenes Netz | ein Test aus dem Gastnetz das Büro nicht mehr findet | @wifi |
| 5 | Risikoliste schreiben und mit der Leitung bewerten | drei Maßnahmen beschlossen sind, mit Datum | @risks |

### Das erste Vierteljahr

Jetzt lohnt sich das Größere, in dieser Reihenfolge: ein NAS, das die Daten selbst abholt (Kapitel @office-backup), Rechte auf dem gemeinsamen Laufwerk (Abschnitt @shared-drives-one-project-not-all), eine eigene Kopie der Daten in der Cloud und geordnete Freigaben (Kapitel @office-cloud), ein getrennter Bereich auf den Telefonen (Abschnitt @phones-used-for-work), die Firewall auf jedem Rechner (Kapitel @host-firewalls). Danach beginnt der Kalender aus Abschnitt @the-office-calendar.

Wächst das Büro, kommen eigene Server dazu oder verlangt ein Kunde Nachweise, geht es in Teil @part-3 weiter: mit einer eigenen Firewall und Zonen (Kapitel @planning-firewalls) und mit Alarmen, die einen Menschen erreichen (Kapitel @monitoring).

### Damit niemand flucht

- **Eine Änderung auf einmal,** angekündigt, mit einem Weg zurück. Nie am Freitag.
- **Erst beobachten, dann sperren.** Die Office-Regel aus Abschnitt @windows-workplaces schreibt zwei Wochen lang nur mit, was sie verbieten würde. So findest du die Buchhaltungssoftware, die niemand erwähnt hat. Kann eine Einstellung das nicht, probiere sie zuerst an einem einzigen Rechner aus.
- **Erledigt ist, was geprüft ist.** Die dritte Spalte in den Tabellen ist die eigentliche Liste.
- **Schreib auf, was du *nicht* tust,** und lass die Leitung es abnicken. Ein bewusst getragenes Risiko ist in Ordnung (Abschnitt @four-ways-to-treat-a-risk). Eines, das nur du kennst, wird im Ernstfall deines.

## Eine Seite, die die Chefin unterschreibt {#one-page-for-the-boss-to-sign}

Jonas hat einen Plan, aber keinen Auftrag. Beim ersten Streit um ein gesperrtes Programm fragt jemand: „Wer sagt das?“ Die Antwort muss vorher feststehen. Für das BSI liegt die Verantwortung bei der Leitung. Sie beschließt eine **Leitlinie** (security policy) und benennt jemanden, der sich kümmert und direkt an sie berichten darf [6].

Im kleinen Büro passt das auf eine Seite:

```text
Informationssicherheit im Planungsbüro

Wozu:       Wir wollen Termine halten, auch wenn die IT ausfällt, und die Daten
            von Bauherren und Beschäftigten schützen.
Gilt für:   alle, die hier arbeiten, und alle Geräte, auf denen Arbeit liegt.

Leitung:    trägt die Verantwortung, gibt Zeit und Geld, entscheidet über Risiken.
Jonas:      kümmert sich, prüft, berichtet jedes Vierteljahr der Leitung.
            Darf im Notfall Geräte und Zugänge sofort sperren, auch nachts.
Mira:       vertritt Jonas. Kennt die Notfallkarte und den Umschlag im Tresor.
Alle:       melden sofort, was ihnen seltsam vorkommt. Niemand bekommt dafür Ärger.

Drei Regeln ohne Ausnahme:
            1. Zweiter Faktor für jedes Konto, das von außen erreichbar ist.
            2. Neue Kontonummern gelten erst nach einem Rückruf.
            3. Kein Projekt nur auf einem einzelnen Gerät.
Ausnahmen:  schriftlich, mit Ablaufdatum, von der Leitung.

Nächste Durchsicht: Januar 2028          Unterschrift: ____________
```

Zwei Zeilen sind die wichtigsten. „Darf sofort sperren“ erspart im Ernstfall die Suche nach jemandem, der es erlaubt. „Niemand bekommt dafür Ärger“ entscheidet, ob du nach fünf Minuten davon erfährst.

Wer für den Datenschutz zuständig ist, steht nur dabei, wenn ihr jemanden benennen müsst (Kapitel @data-protection). Kümmern und Kontrollieren sollten nicht in derselben Hand liegen: Einmal im Jahr sieht jemand anderes nach, ob stimmt, was im Bericht steht.

## Die erste Viertelstunde {#the-first-quarter-of-an-hour}

Unter Druck denkt niemand gut. Deshalb entscheidest du heute, was am Montag gilt, und es passt in eine Tabelle:

| Was | Warum |
|---|---|
| **Aufschreiben:** Uhrzeit, was zu sehen ist, wer es gesehen hat | Du brauchst es für die Meldung, die Versicherung und für dich. Ein Foto vom Bildschirm hilft |
| **Kabel ziehen, WLAN aus,** am betroffenen Rechner | Dann verschlüsselt er nichts mehr auf dem Server |
| **Nicht ausschalten** | Im Arbeitsspeicher liegen Spuren, manchmal sogar der Schlüssel |
| **Anrufen, nicht mailen** | Wer im Netz sitzt, liest die Mails womöglich mit |
| **NAS und Server vom Netz,** wenn mehr als ein Rechner betroffen ist | Die Kopien sollen den Tag überleben |
| **Nichts löschen, nichts anstecken** | Vor allem nicht die USB-Platte mit der letzten guten Kopie |

Eine Ausnahme gibt es: Läuft die Verschlüsselung gerade und du bekommst einen Rechner nicht schnell genug vom Netz, dann zieh den Netzstecker. Hier zählt die Zeit mehr als die Spuren.

Danach meldest du dich auf dem betroffenen Rechner *nicht* mit dem Konto `localadmin` an. Auch das BSI rät davon ab [1], denn dieses Passwort wäre dann ebenfalls verloren.

### Und dann?

Für das Aufräumen holst du Hilfe. Suche den Dienstleister dafür an einem ruhigen Tag aus und frage ihn drei Dinge: Übernehmen Sie auch Kunden ohne Vertrag? Wie schnell ist jemand da? Was kostet der erste Tag? Die Antworten kommen auf die Karte.

Vier Sätze gelten für jedes Aufräumen, egal, wer es macht:

1. **Neu aufsetzen, nicht reinigen.** Niemand kann sicher sein, alles gefunden zu haben. Das BSI rät im Regelfall zur vollständigen Neuinstallation [1].
2. **Erst wissen, wie jemand hereinkam und seit wann.** Sonst ist er am Montag darauf wieder da, oder die zurückgeholten Daten bringen ihn mit.
3. **Alle Passwörter gelten als bekannt,** die auf betroffenen Rechnern benutzt wurden. Geändert werden sie von einem sauberen Gerät aus.
4. **Aus der Sicherung kommen nur Daten,** keine Programme.

Wie Fachleute dabei vorgehen und welche Spuren sie sichern, steht in Kapitel @responding.

## Wen du anrufst und was du meldest {#whom-you-call-and-what-you-report}

Manche Meldungen sind Pflicht und haben kurze Fristen. Die Uhr läuft ab dem Moment, in dem du davon *weißt*, nicht erst, wenn alles aufgeklärt ist.

| Wem | Wann | Frist |
|---|---|---|
| **Datenschutzaufsicht** des Bundeslandes | Personenbezogene Daten sind betroffen, und ein Risiko für die Menschen ist nicht unwahrscheinlich (Art. 33 DSGVO) | unverzüglich, möglichst binnen 72 Stunden |
| **Betroffene Personen** | Das Risiko für sie ist voraussichtlich hoch (Art. 34 DSGVO) | unverzüglich |
| **Versicherung** | Wenn eine Cyberversicherung besteht | laut Vertrag, oft sofort |
| **Vertragspartner** | Wenn deren Daten betroffen sind | laut Vertrag |

Auch eine Verschlüsselung durch Erpresser ist eine Datenschutzverletzung, selbst wenn nichts abgeflossen ist, denn die Daten sind nicht mehr verfügbar. Fehlen dir innerhalb der 72 Stunden noch Einzelheiten, melde, was du weißt, und reiche den Rest nach [2]. Begründe schriftlich, wenn du *nicht* meldest. Die EU verhandelt über eine längere Frist und eine höhere Schwelle für die Meldung. Beschlossen ist das nicht, es gelten die 72 Stunden (Kapitel @data-protection).

Größere Unternehmen bestimmter Branchen müssen erhebliche Vorfälle außerdem dem BSI melden, und zwar schon binnen 24 Stunden. Ob das Büro dazugehört, klärst du am besten heute und nicht am Tag des Vorfalls (Abschnitt @nis-2-ten-points-and-a-signature).

### Anzeige

Die Polizeien der Länder und des Bundes haben **Zentrale Ansprechstellen Cybercrime** (ZAC) für Unternehmen und Einrichtungen [3]. Ruf früh an. Die Fachleute dort beraten auch dabei, welche Spuren zu sichern sind.

### Lösegeld

Die Polizei rät ausdrücklich davon ab, zu zahlen [4]. Eine Zahlung garantiert weder den Schlüssel noch das Schweigen der Täter, und sie bezahlt den nächsten Angriff. Die Entscheidung trifft die Leitung, nicht die Technik, und zwar nach Rücksprache mit Polizei und Rechtsberatung. Wer eine geprobte Rücksicherung hat, muss sie gar nicht erst treffen.

### Reden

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

## Die Notfallkarte {#the-emergency-card}

Ein Handbuch von 60 Seiten liest am Freitagabend niemand. Eine Seite schon. Sie hängt **ausgedruckt** neben dem Netzschrank und liegt bei den Verantwortlichen zu Hause, denn eine Datei auf dem verschlüsselten Server hilft nicht. Für alle Mitarbeitenden bietet das BSI eine fertige IT-Notfallkarte an, in die du nur noch eine Telefonnummer einträgst [5].

Die Karte für Jonas und alle, die ihn vertreten, sieht so aus:

```text
NOTFALLKARTE IT                              Stand: ____________

1. RUHE. Protokoll beginnen: Uhrzeit, Beobachtung, Name.
2. ANRUFEN (nicht mailen):
   Technik:     ______________   Vertretung: ______________
   Leitung:     ______________   Vertretung: ______________
3. TRENNEN, NICHT AUSSCHALTEN.
   Rechner:     Netzwerkkabel ziehen, WLAN aus
   Internet:    Stecker mit ROTEM Aufkleber
   NAS:         Stecker mit BLAUEM Aufkleber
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

Die Aufkleber klebst du heute auf. Wer am Freitagabend vor zwölf grauen Kabeln steht, zieht sonst das falsche.

Denke rechtzeitig an die Zugangsdaten. Liegen alle Passwörter im Passwortmanager und der Passwortmanager auf einem betroffenen Server, steht ihr vor der Tür. Ein versiegelter Umschlag im Tresor löst das Problem.

## Arbeiten, während die IT steht {#working-while-the-it-is-down}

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

- **Die zweite Spalte** (maximum tolerable downtime, MTD) **ist kürzer als die Zeit für die Rücksicherung.** Aus der Übung in Kapitel @office-backup weißt du, wie lange sie dauert. Passt das nicht zusammen, brauchst du einen besseren Ersatz oder eine schnellere Sicherung. Die Leitung entscheidet, wofür sie bezahlt.
- **Dienste hängen aneinander.** Das Zeichenprogramm fragt beim Start einen Lizenzserver, und der läuft auf dem Büroserver. Schreibe hinter jeden Dienst, was er zum Leben braucht. Daraus ergibt sich, was zuerst zurückkommen muss.
- **Der Ersatz ist selbst nicht vorbereitet.** Eine Rufumleitung, für die man sich am abgeschalteten Server anmelden muss, ist keine.

Für den ersten Tag kommt eine Mappe aus Papier dazu: Telefonnummern der Kundschaft und der laufenden Baustellen, Fristen der nächsten vier Wochen, Vordrucke für Bestellungen und Stunden, Ansprechpartner bei Bank und Steuerbüro. In der Mappe stehen personenbezogene Daten, also gehört sie in den Schrank mit Schloss. Jemand erneuert sie einmal im Quartal, und der Name steht im Kalender.

Was im Notbetrieb entsteht, muss später zurück in die Systeme. Sammelt deshalb alles an *einem* Ort und schreibt Datum und Namen darauf.

### Wenn nur der Strom weg ist

Der häufigste Ausfall hat mit Angreifern nichts zu tun. Eine unterbrechungsfreie Stromversorgung (**USV**, englisch uninterruptible power supply, UPS) überbrückt Minuten. Sie reicht, um Server geordnet herunterzufahren, wenn ihnen jemand Bescheid gibt. Richte das ein und zieh einmal im Jahr zur Probe den Stecker *der USV*, nach Feierabend und mit frischer Datensicherung. Eine alte Batterie fällt sonst erst auf, wenn sie gebraucht wird. An die USV gehören auch der Router und die Box des Anbieters, sonst laufen die Server für niemanden.

## Der Kalender des Büros {#the-office-calendar}

Sicherheit entsteht durch Wiederholung, und Wiederholung braucht Termine. Damit schließt sich der Kreislauf aus Kapitel @risks. Diese Tabelle fasst die Prüfungen aus Teil @part-2 zusammen:

| Wann | Was | Kapitel |
|---|---|---|
| **täglich** | Meldung des NAS lesen. Kommt keine, nachsehen | @office-backup |
| **wöchentlich** | USB-Platte sichern, Zahlen lesen, Platte tauschen | @office-backup |
| **monatlich** | Eine Datei zurückholen, abwechselnd vom Server und aus der Cloud | @office-backup, @office-cloud |
| | Geräte ohne Automatik aktualisieren, `winget upgrade` ansehen | @workplaces |
| **vierteljährlich** | Bestandsaufnahme mit nmap, Vergleich mit dem letzten Mal | @nmap |
| | Testdatei auf einem Arbeitsplatz: Schlägt der Virenschutz an? | @workplaces |
| | Konten Ausgeschiedener und alte Geräte am Postfach entfernen | @workplaces |
| | Mit dem Notfallkonto der Cloud anmelden, Liste der Verwalter ansehen | @office-cloud |
| | Liste der Dienstleister mit den fremden Konten vergleichen | @visitors-and-providers |
| | Freigaben nach außen, Gäste und App-Berechtigungen durchsehen | @office-cloud |
| | Mappe für den Notbetrieb erneuern | @emergency |
| | Löschfristen prüfen: Wie alt ist der älteste Eintrag? | @data-protection |
| **halbjährlich** | Rückrufregel proben, SPF und DMARC nachsehen | @workplaces |
| | Konten außerhalb des Hauses durchgehen: Vertrag, zweiter Faktor, Weg zurück | @workplaces |
| | Gastnetz und Router von innen und von außen messen | @wifi |
| | Einen ganzen Projektordner zurückholen, Zeit messen | @office-backup |
| **jährlich** | Risikoliste neu bewerten, mit der Leitung | @risks |
| | Die unterschriebene Seite durchsehen, Rechte nach Aufgabenwechseln prüfen | @emergency, @workplaces |
| | Verzeichnis der Verarbeitungen durchsehen | @data-protection |
| | Vorfall am Tisch durchspielen, Notfallkarte erneuern | @emergency |
| | Geräte ohne künftige Updates ersetzen | @workplaces |
| | Schlüssel zählen, Alarm im Netzschrank und Rauchmelder prüfen | @visitors-and-providers |
| | Stecker der USV ziehen, Batterie prüfen | @emergency |

Für ein Büro mit zwölf Leuten sind das nach der Einrichtung einige Stunden im Monat. Trage sie als feste Termine ein, mit Namen. Was nur in einem Dokument steht, findet nicht statt.

## Übung: Montag am Tisch

Diese Übung braucht keinen Rechner. Eine Person leitet und liest vor.

**Teil A: Durchspielen (45 Minuten).** Nach jeder Lage beantwortet die Runde drei Fragen: Was wissen wir? Was tun wir jetzt? Wer tut es?

1. *7:50.* Die Lage aus Abschnitt @monday-750. Jonas ist nicht erreichbar.
2. *8:05.* Die Buchhaltung ruft herüber: „Bei mir gehen die Dateien auch nicht auf.“ Ihr Rechner sieht ganz normal aus.
3. *8:30.* Beim Dienstleister läuft ein Band: Betriebsferien.
4. *9:00.* Eine Kundin ruft an. Sie hat am Sonntag eine seltsame Mail von Mira bekommen und die Rechnung darin geöffnet.
5. *9:30.* Die letzte Meldung des NAS ist von heute, 2 Uhr nachts: `48000 changed`. Platte A liegt seit Freitag bei der Chefin zu Hause.
6. *11:00.* Der Bauantrag muss bis 16 Uhr beim Amt sein.

**Teil B: Lücken notieren (15 Minuten).** Schreibt auf, an welchen Stellen niemand zuständig war oder eine Telefonnummer fehlte.

**Teil C: Notfallkarte (30 Minuten).** Füllt die Karte aus Abschnitt @the-emergency-card für eure Organisation aus. Ruft jede Nummer einmal an.

**Teil D: Ein Tag ohne Server (45 Minuten).** Füllt die Tabelle aus Abschnitt @working-while-the-it-is-down für die fünf wichtigsten Dienste eurer Organisation aus. Probiert dann einen Ersatz wirklich aus, am besten die Rufumleitung.

**Teil E: Der Kalender (20 Minuten).** Steht bei dir noch wenig, trage die Woche aus Abschnitt @where-to-start ein. Übertrage dann die Tabelle aus Abschnitt @the-office-calendar. Streiche, was nicht passt, und begründe es.

<details>
<summary>Lösungshinweise</summary>

- **Lage 1:** Aufschreiben, fotografieren, Kabel ziehen, eingeschaltet lassen. Dann die Vertretung von Jonas anrufen. Gibt es keine, habt ihr den ersten Eintrag für Teil B.
- **Lage 2:** Der Rechner der Buchhaltung ist womöglich gesund, die Dateien liegen ja auf dem Server. Sicher ist das nicht. Server und NAS vom Netz, alle anderen Rechner auch, bis jemand mehr weiß.
- **Lage 3:** Die Zentrale Ansprechstelle Cybercrime der Polizei anrufen, sie berät auch. Und einen zweiten Dienstleister auf die Karte schreiben.
- **Lage 4:** Miras Postfach ist übernommen, und zwar mindestens seit Sonntag. Konto sperren, Sitzungen beenden, Passwort von einem sauberen Gerät aus ändern, dann nach Weiterleitungen und Apps suchen (Abschnitt @when-a-mailbox-has-been-taken-over). Vermutlich sind personenbezogene Daten betroffen, die 72 Stunden laufen. Alle Kunden warnen, die eine solche Mail bekommen haben können.
- **Lage 5:** Das NAS hat in der Nacht die verschlüsselten Dateien abgeholt. Seine älteren Stände sind vermutlich gut, die Platte bei der Chefin auch. Beide bleiben, wo sie sind, bis ein sauberer Rechner bereitsteht.
- **Lage 6:** Ein Fall für die Mappe und den Datenträger im Tresor. Sonst hilft ein Anruf beim Amt: Eine Fristverlängerung bekommt eher, wer *vor* 16 Uhr fragt.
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

- In einem gewachsenen Netz beginnst du mit Rücksicherung, zweitem Faktor und Updates.
- Im Notfall zuerst aufschreiben, dann trennen, dann anrufen. Ausgeschaltet wird nur, was sich nicht trennen lässt.
- Betroffene Rechner werden neu aufgesetzt, und die letzte gute Kopie bleibt so lange im Schrank.
- Meldefristen laufen ab Kenntnis, auch am Wochenende.
- Für jeden wichtigen Dienst steht fest, wie lange er fehlen darf und was ihn so lange ersetzt.
- Ein Kalender mit Terminen und Namen hält am Leben, was du eingerichtet hast.
- Eine unterschriebene Seite legt fest, wer sich kümmert und wer im Notfall sperren darf.

### Kontrollfragen

1. Warum steht in der ersten Woche keine einzige Firewallregel?
2. Mira sieht den Erpresserbrief. Warum soll sie den Rechner nicht ausschalten?
3. Am Montag um 9 Uhr entdeckst du, dass am Freitag Kundendaten abgeflossen sind. Ab wann laufen die 72 Stunden?
4. Warum genügt es nicht, einen befallenen Rechner mit dem Virenschutz zu reinigen?
5. Warum kann Jonas nicht allein festlegen, in welcher Reihenfolge die Dienste zurückkommen?

<details>
<summary>Antworten</summary>

1. Eine Regel verhindert vielleicht einen Vorfall. Eine geprüfte Sicherung und ein zweiter Faktor sorgen dafür, dass das Büro ihn übersteht, und sie kosten weniger Zeit.
2. Der Inhalt des Arbeitsspeichers geht verloren und damit wichtige Spuren. Vom Netz getrennt richtet der Rechner keinen weiteren Schaden im Büro an.
3. Ab Montag, 9 Uhr, denn da wurde die Verletzung bekannt. Sie enden am Donnerstag um 9 Uhr.
4. Er findet nur Bekanntes. Zusätzliche Konten, geänderte Einstellungen oder unbekannte Hintertüren bleiben womöglich zurück.
5. Er kennt die Abhängigkeiten, aber nicht die Fristen. Ob das Gehalt oder der Bauantrag zuerst dran ist, weiß die Leitung.

</details>

### Neue Begriffe

Notbetrieb, USV. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Mira hat das Blatt gelesen, das Kabel gezogen und die Chefin angerufen. Um halb zwölf war Jonas da, mit tauber Backe. Der Bauantrag ging um 15:20 Uhr hinaus, auf Papier.

Damit ist der zweite Teil dieses Buchs zu Ende, und für viele Büros ist das der richtige Ort, um aufzuhören und das Gelernte zu pflegen. Betreibst du eigene Server, mehrere Netze oder eine ganze Hochschule, fängt es jetzt erst an. Teil @part-3 beginnt mit den Vorgaben, die dann gelten (Kapitel @requirements), und mit einem Labor, in dem du alles kaputt machen darfst (Kapitel @lab).

## Quellen {-}

1. BSI: Ich habe einen Vorfall, Checkliste Technik, abgerufen am 25. Dezember 2026, <https://www.bsi.bund.de/DE/IT-Sicherheitsvorfall/Unternehmen/Ich-habe-einen-IT-Sicherheitsvorfall-Checkliste-Technik/ich-habe-einen-it-sicherheitsvorfall-checkliste-technik_node.html>
2. Europäischer Datenschutzausschuss: Leitfaden für kleine Unternehmen, Datenschutzverletzungen, <https://edpb.europa.eu/sme-data-protection-guide/data-breaches_de>
3. Zentrale Ansprechstellen Cybercrime der Polizeien, <https://www.allianz-fuer-cybersicherheit.de/ACS/ZACs>
4. Polizei Nordrhein-Westfalen: Informationsblatt Ransomware, 2022, <https://polizei.nrw>
5. BSI: IT-Notfallkarte „Verhalten bei IT-Notfällen“, <https://www.bsi.bund.de/dok/13035678>
6. BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein ISMS.1 Sicherheitsmanagement, Anforderungen A1, A3 und A4, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>

<!-- translated from b7e4e3d127d35113a706a6cdaf98c81f8567f6c9 -->
