# Angriffe im Labor simulieren

**Lernziel:** Nach diesem Kapitel kannst du einen Test planen, seine Grenzen festlegen und belegen, ob Schutz und Erkennung wirken.

**Voraussetzungen:** Kapitel @lab, @nmap, @running-pf, @hardening-servers, @monitoring und @vulnerabilities. Alle Prüfungen finden im Labor aus Kapitel @lab statt. Für jedes andere Netz brauchst du zuerst die schriftliche Erlaubnis aus Abschnitt @the-written-permission.

> **Zum Stand:** Dieses Kapitel zeigt Planung, Nachweis und Bericht. Schritt-für-Schritt-Anleitungen zum Eindringen enthält es bewusst nicht: weder zum automatisierten Passwortraten noch zum Ausnutzen von Schwachstellen. Die Prüfungen in der Übung stammen aus früheren Kapiteln und wurden für dieses Kapitel nicht erneut ausgeführt. Der Testbericht in Abschnitt @the-test-report ist ein erfundenes Beispiel.

## „Haben wir das je ausprobiert?“ {#have-we-ever-tried-that}

Das Planungsbüro hat ein gutes Jahr hinter sich. Die Firewall steht, die Protokolle laufen auf `loghost` zusammen, sechs Alarme sind eingerichtet. Jonas stellt der Chefin den Stand vor. Sie hört zu und fragt: „Und wenn morgen jemand über den Webserver hereinkommt, was passiert dann?“

„Die Firewall sperrt den Weg ins LAN, und ich bekomme einen Alarm.“

„Haben wir das je ausprobiert?“

Jonas hat jede Maßnahme einzeln geprüft, als er sie einrichtete. Ob sie *zusammen* funktionieren, weiß er nicht. Vielleicht sperrt die Firewall, aber der Alarm kommt nicht an. Vielleicht kommt er an, aber bei einem Kollegen, der seit März nicht mehr da ist.

Eine Angriffssimulation beantwortet solche Fragen. Ihr Ergebnis ist nicht „Wir sind hineingekommen“, sondern eine Liste von Behauptungen mit dem Vermerk *belegt* oder *widerlegt*.

## Drei Arten zu prüfen {#three-ways-to-test}

Die Begriffe gehen im Alltag durcheinander. Unterscheide sie, denn sie beantworten verschiedene Fragen:

| Verfahren | Frage | Kapitel |
|---|---|---|
| Schwachstellenscan | Welche bekannten Lücken sind vermutlich vorhanden? | @vulnerabilities |
| **Penetrationstest** (penetration test) | Wie weit kommt ein Mensch, der diese Lücken zu nutzen versucht? | @the-written-permission |
| **Angriffssimulation** (attack simulation) | Bemerken und stoppen wir ein bestimmtes, vorher festgelegtes Verhalten? | dieses |

Ein Penetrationstest setzt häufig einen **Exploit** ein, also ein Programm oder eine Eingabe, die eine Schwachstelle tatsächlich ausnutzt. Das verlangt Erfahrung, weil dabei Dienste abstürzen und Daten beschädigt werden können. In einem echten Netz gehört es in die Hände von Fachleuten mit Auftrag.

Für die Frage der Chefin brauchst du keinen Exploit. Du musst nur annehmen, dass jemand schon auf dem Webserver sitzt, und prüfen, was von dort aus geht. Diese Annahme heißt im Englischen *assumed breach*. Sie spart den gefährlichsten Teil des Tests und liefert trotzdem die wichtigste Antwort, denn irgendwann wird eine Lücke dabei sein, die noch niemand kennt.

## Der Plan passt auf eine Seite {#the-plan-fits-on-one-page}

### Mit einer Behauptung beginnen

„Wir testen mal die Firewall“ hat kein Ende und kein Ergebnis. Schreibe stattdessen einen Satz, der falsch sein kann:

> Versucht `web`, eine Verbindung zu `admin` aufzubauen, wird sie gesperrt, und innerhalb von fünf Minuten weiß Jonas davon.

Der Satz enthält alles, was du brauchst: Ausgangspunkt, Verhalten, erwarteten Schutz, erwartete Erkennung und eine Frist. Hol dir die Behauptungen aus der Risikoliste (Kapitel @risks) und beginne mit dem größten Risiko.

Entwickler machen es mit ihren Programmen genauso. Davon handelt das Kapitel ["Testing: tests that prove something"](https://github.com/rbe/software-development-book/blob/main/chapters/first-tests/content/first-tests.md) in *Art of Coding*, unserem Buch über Softwareentwicklung (auf Englisch).

### Umfang und Abbruchkriterien

Der Testumfang nennt Adressen, Zeitraum und Methoden, und ebenso, was *nicht* dazugehört. Dazu kommen **Abbruchkriterien** (stop criteria): Ereignisse, bei denen der Test sofort endet, ohne Diskussion. Gute Kriterien kann auch jemand feststellen, der den Test nicht kennt:

- Ein System außerhalb des Umfangs taucht in einem Mitschnitt oder Protokoll auf.
- Ein Dienst antwortet länger als eine Minute nicht.
- Echte Daten werden sichtbar.
- Es gibt Anzeichen für einen *echten* Angriff. Dann gilt Kapitel @responding.
- Die Ansprechperson ist nicht mehr erreichbar.

### Die Vorlage

```text
Testplan Nr. ___                         Datum: __________

Behauptung:      [ein Satz, der falsch sein kann]
Risiko:          [Nummer aus der Risikoliste]
Ausgangspunkt:   [Maschine, Konto]
Verhalten:       [was genau geschieht, wie oft, wie lange]
Umfang:          [Adressen]     Nicht dabei: [Adressen]

Erwarteter Schutz:     [welche Regel greift?]
Erwartete Erkennung:   [welcher Alarm, auf welchem System, bis wann?]
Gegenprobe:            [was muss weiterhin funktionieren?]

Abbruch, wenn:   [Kriterien]
Rückweg:         [Sicherungspunkt, Befehl]
Durchführung:    [Name]         Ansprechperson: [Name, Telefon]
```

Fülle die erwarteten Ergebnisse *vor* dem Test aus. Hinterher erscheint jedes Ergebnis selbstverständlich.

### Ankündigen oder nicht?

Weiß das Team Bescheid, prüfst du die Technik. Weiß es nichts, prüfst du auch die Menschen. Beginne immer angekündigt. Ein überraschender Test ist nur sinnvoll, wenn die Technik nachweislich funktioniert und die Leitung zugestimmt hat. Mindestens eine Person muss immer eingeweiht sein, damit aus der Übung kein teurer Notfall wird. Und nach dem Test geht es um den Ablauf, nicht um Schuldige.

## MITRE ATT&CK als Landkarte {#mitre-attck-as-a-map}

Angreifer erreichen ihr Ziel selten in einem Schritt. Die Abfolge heißt **Angriffskette** (kill chain). Für die Verteidigung ist das eine gute Nachricht: Es genügt, *ein* Glied rechtzeitig zu unterbrechen, und jedes Glied ist eine Gelegenheit, etwas zu bemerken.

Eine gemeinsame Sprache dafür liefert **MITRE ATT&CK**, eine frei zugängliche Sammlung beobachteten Angreiferverhaltens [1]. Sie unterscheidet:

- **Taktiken** (tactics): *warum* tut jemand etwas? Zum Beispiel, um sich im Netz auszubreiten.
- **Techniken** (techniques): *wie* tut er es? Jede hat eine Nummer, etwa T1021 für die Nutzung von Fernzugängen.

Zu den Techniken nennt ATT&CK auch Gegenmaßnahmen und Hinweise zur Erkennung. Für dich ist das der wertvollere Teil. Die Version 20.1 gilt seit Oktober 2026 [2] und führt für Unternehmensnetze 15 Taktiken. Ältere Darstellungen nennen 14, und auch Namen haben sich geändert. Notiere deshalb im Bericht, welche Version du benutzt.

### Der Angriff aus Kapitel @university-network auf der Karte

| Beobachtung in der Fallstudie | Taktik | Technik |
|---|---|---|
| Anmeldung am VPN mit erbeutetem Konto | Initial Access | T1078 Valid Accounts |
| Suche nach Freigaben im Netz | Discovery | T1135 Network Share Discovery |
| Probieren von Standardpasswörtern | Credential Access | T1110 Brute Force |
| Fernsteuerung weiterer Rechner | Lateral Movement | T1021 Remote Services |
| Verschlüsselung der Server | Impact | T1486 Data Encrypted for Impact |

Die Zuordnung stammt von uns, nicht aus dem Bericht der Hochschule [3].

Verwechsle die Karte nicht mit einer Aufgabenliste. Niemand deckt alle Techniken ab, und „80 Prozent von ATT&CK“ sagt nichts darüber, ob die *für dich* wichtigen dabei sind. Wähle fünf, die zu deinen größten Risiken passen.

## Vier Szenarien aus Sicht der Verteidigung {#four-scenarios-from-the-defenders-view}

![Vier Angriffsschritte, darunter jeweils Erkennung und Abwehr mit Kapitelverweis](../images/attack-chain.de.svg)

*Abbildung: Zu jedem Schritt gehören eine Erkennung und eine Abwehr. Ein leeres Feld ist eine Lücke.*

### Szenario 1: Jemand rät Passwörter

**Worum es geht:** Beim **Passwortraten** (password guessing, T1110) probiert ein Programm viele Passwörter für ein Konto. Eine leisere Form probiert *ein* verbreitetes Passwort bei vielen Konten, damit keines gesperrt wird. Abbildung @password-attacks zeigt die Muster.

**Woran du es merkst:** an gehäuften Fehlversuchen von einer Adresse, bei der leisen Form an Fehlversuchen über viele Konten hinweg. Der wichtigste Alarm ist der vierte aus der Tabelle in Abschnitt @false-alarms-and-the-normal-state: eine *erfolgreiche* Anmeldung nach vielen Fehlversuchen.

**Was schützt:** Am besten gibt es nichts zu raten. Mit `PasswordAuthentication no` (Kapitel @keys-and-certificates und @hardening-servers) nimmt SSH keine Passwörter an. Wo sie nötig sind, helfen ein zweiter Faktor und die Verbindungsgrenze mit `overload` (Abschnitt @acting-tables-and-limits).

**Was du belegen solltest:** Der Server bietet keine Anmeldung mit Passwort an. Ein einzelner Fehlversuch erscheint auf `loghost`. Die Tabelle `<guessers>` wirkt, und Einträge verfallen wieder.

### Szenario 2: Eine bekannte Schwachstelle wird ausgenutzt

**Worum es geht:** Ein von außen erreichbarer Dienst hat eine veröffentlichte Lücke, für die es fertige Exploits gibt (T1190).

**Woran du es merkst:** selten am Exploit selbst, öfter an den Folgen. Ein Webdienst startet plötzlich eine Kommandozeile, schreibt Dateien an ungewohnte Orte oder baut Verbindungen nach außen auf. Suricata erkennt manche bekannten Muster, bei verschlüsseltem Verkehr aber nur wenig.

**Was schützt:** Updates nach Plan (Kapitel @vulnerabilities), wenige Dienste und minimale Rechte (Kapitel @hardening-servers). Dazu die Zone, in der der Dienst steht, denn sie begrenzt den Schaden.

**Was du belegen solltest:** Auch ohne Exploit lässt sich viel zeigen. Findet dein Scan die veraltete Version? Läuft der Dienst ohne Administratorrechte? Wie viele Tage lagen zwischen der letzten schwerwiegenden Warnmeldung und dem Update?

### Szenario 3: Bewegung zwischen den Zonen

**Worum es geht:** Vom ersten Rechner aus sucht der Angreifer den nächsten (T1046, T1021). Ohne diese laterale Bewegung (lateral movement) aus Kapitel @host-firewalls bleibt ein Einbruch ein kleiner Vorfall.

**Woran du es merkst:** an Verbindungen, die laut Regelmatrix nicht vorkommen können. Das ist der dankbarste Alarm überhaupt, weil er fast nie falsch ist.

**Was schützt:** Zonen mit Default Deny (Kapitel @planning-firewalls und @setting-up-pf), Host-Firewalls gegen Nachbarn im selben Netz (Kapitel @host-firewalls), eigene Passwörter je Rechner (Abschnitt @laps-no-administrator-password-twice).

**Was du belegen solltest:** jedes Feld der Matrix, das „gesperrt“ sagt. In Kapitel @university-network schrumpfte die Sicht des gestohlenen Kontos so von sechs offenen Zonen auf einen Port. Dass die Firewall sperrt, ist aber nur die halbe Behauptung. Die andere Hälfte lautet: Jemand hat es erfahren.

### Szenario 4: Daten verlassen das Netz

**Worum es geht:** Beim **Datenabfluss** (exfiltration) schafft jemand Daten hinaus, oft über erlaubte Wege wie HTTPS oder DNS (T1048). Erpressergruppen tun das häufig, *bevor* sie verschlüsseln.

**Woran du es merkst:** an Menge, Ziel und Uhrzeit. Ein Webserver, der nachts mehr sendet als sonst in einer Woche, ist auffällig. Dafür musst du den Normalzustand kennen (Abschnitt @false-alarms-and-the-normal-state). Die Verbindungsprotokolle von Zeek enthalten die übertragenen Bytes je Verbindung.

**Was schützt:** Ausgehender Verkehr ist für Server ebenso gesperrt wie eingehender. Die meisten brauchen nur Namensauflösung, Zeit, Updates und die Sammelstelle. Was nicht gespeichert ist, kann nicht abfließen, auch das ist ein Grund für Löschfristen (Kapitel @data-protection).

**Was du belegen solltest:** `web` erreicht von sich aus kein Ziel außerhalb der erlaubten Liste, und der Versuch steht im pflog. Das Labor hat ohnehin keinen Ausgang. Prüfe deshalb die *Regel* und das Protokoll auf `fw`, nicht nur die ausbleibende Antwort.

## Durchführen und auswerten {#carrying-out-and-evaluating}

Jede Prüfung läuft gleich ab:

1. **Sicherungspunkt** anlegen (Abschnitt @building-the-lab).
2. **Uhren vergleichen.** Weichen sie ab, passt später nichts zusammen.
3. **Gegenprobe vorher:** Das Erlaubte funktioniert.
4. **Verhalten auslösen,** einmal, mit notierter Uhrzeit.
5. **Schutz ablesen:** Was meldet der Absender, was die Firewall?
6. **Erkennung ablesen:** Steht es auf `loghost`? Kam der Alarm an, wann und bei wem?
7. **Gegenprobe nachher:** Das Erlaubte funktioniert noch.
8. **Aufräumen:** Tabellen leeren, Testkonten entfernen, Sicherungspunkt zurückspielen. Kopiere vorher die Protokolle, sonst verschwinden sie mit.

### Vier mögliche Ergebnisse

| | Erkannt | Nicht erkannt |
|---|---|---|
| **Gestoppt** | Ziel erreicht | Gefährlich bequem: Du erfährst nicht, dass es jemand versucht |
| **Nicht gestoppt** | Du hast Zeit zu handeln, wenn der Alarm schnell ist | Dringendste Lücke |

Das Feld oben rechts wird oft übersehen, weil der Test „bestanden“ aussieht. Wer heute an der Firewall scheitert, versucht morgen einen anderen Weg.

### Wenn der Alarm ausbleibt

Geh die Kette aus Abbildung @log-paths vom Ereignis zum Menschen ab und suche das *erste* fehlende Glied:

| Frage | Häufige Ursache |
|---|---|
| Wurde es aufgezeichnet? | Der Regel fehlt das Wort `log` |
| Kam es auf `loghost` an? | Weiterleitung gesperrt oder nicht gestartet |
| Hat die Regel angeschlagen? | Schwelle zu hoch, Sensor am falschen Platz |
| Ging eine Nachricht hinaus? | Regel schreibt nur in eine Datei |
| Hat sie jemand gelesen? | Sammelpostfach, Urlaub ohne Vertretung |

Behebe dieses eine Glied und wiederhole den Test. Ändere nie zwei Dinge zugleich, sonst weißt du nicht, welches geholfen hat.

## Der Testbericht {#the-test-report}

Ein Test ohne Bericht hat nicht stattgefunden. Er hat zwei Leser: Die Leitung will wissen, ob und was zu tun ist. Die Technik will es nachstellen können. Schreibe deshalb eine halbe Seite Zusammenfassung ohne Fachwörter und danach je Behauptung einen Eintrag:

```text
Fund 2: Sperre wirkt, Alarm bleibt aus

Behauptung:   Verbindungen von web nach admin werden blocked,
              und Jonas erfährt es innerhalb von fünf Minuten.
Technik:      T1021 Remote Services (ATT&CK v20.1)
Durchgeführt: 12.01.2027, 14:05 UTC, von web (10.10.30.10)
Ergebnis:     Schutz belegt. Erkennung widerlegt.
Beleg:        pflog auf fw zeigt die Sperre um 14:05.
              Auf loghost kein Eintrag bis 14:30.
Ursache:      Die Weiterleitung des pflog (Abschnitt @from-the-alarm-to-the-human) fehlt
              seit der Neuinstallation von fw im Dezember.
Bedeutung:    Ein übernommener Webserver bliebe unbemerkt.
Maßnahme:     Weiterleitung einrichten. Jonas, bis 19.01.2027
Nachprüfung:  offen
```

So wird der Bericht brauchbar:

- **Trenne Beobachtung und Deutung.** „Kein Eintrag bis 14:30“ ist beobachtet. „Ein Einbruch bliebe unbemerkt“ ist gefolgert.
- **Berichte auch, was funktioniert hat,** und was du *nicht* geprüft hast. Sonst hält jemand die Lücke im Bericht für Sicherheit.
- **Schütze den Bericht.** Er ist eine Wegbeschreibung zu deinen Schwachstellen. Verschlüssele ihn und begrenze den Kreis der Empfänger.

Der Fund ist erst erledigt, wenn die Nachprüfung bestanden ist. Bestandene Prüfungen gehören in den Jahresplan aus Kapitel @responding. Regeln ändern sich, und was im Januar belegt war, kann im Juni falsch sein.

## Übung: Die Frage der Chefin

Du belegst oder widerlegst die Behauptung aus Abschnitt @the-plan-fits-on-one-page. Alles läuft im Labor, alle Befehle kennst du schon.

**Teil A: Planen (30 Minuten).** Fülle die Vorlage aus Abschnitt @the-plan-fits-on-one-page aus, mit mindestens drei Abbruchkriterien und einer Gegenprobe.

**Teil B: Prüfen (45 Minuten).** Lege Sicherungspunkte an. Beobachte auf `fw` das Protokoll mit `tcpdump -n -e -ttt -i pflog0`. Löse dann auf `web` *einen* Verbindungsversuch aus, wie in der Lösung zu Übung @exercise-an-alarm-that-hits:

```console {on="web, Debian 13"}
$ date -u; nc -z -w 1 10.10.10.10 22; echo "Result: $?"
```

Halte fest: Was meldet `web`? Was steht im pflog? Was kommt auf `loghost` an, und wann erfährt es ein Mensch?

**Teil C: Lücken finden (30 Minuten).** Zeichne Abbildung @attack-chain für dein eigenes Netz. Trage in jedes Feld ein, was du hast, und das Datum des letzten Nachweises. Markiere leere Felder und solche ohne Datum.

**Teil D: Berichten (30 Minuten).** Schreibe zu Teil B einen Fund nach der Vorlage und eine Zusammenfassung in fünf Sätzen. Gib sie jemandem ohne Technikwissen. Kann die Person sagen, was als Nächstes zu tun ist?

**Teil E: Nachprüfen (30 Minuten).** Behebe das erste fehlende Glied und wiederhole Teil B unverändert. Fehlt keines, starte `fw` neu und prüfe, ob der Alarm auch danach noch kommt.

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Eine brauchbare Gegenprobe ist, dass `admin` weiterhin Juice Shop auf `web` erreicht. Ein vergessenes Kriterium ist oft: „Ein Alarm trifft ein, der nicht zum Test passt.“

**Teil B:** Das Ergebnis von `nc` ist ungleich 0. Das allein beweist noch nicht, dass die *Firewall* gesperrt hat, denn auch ein abgeschalteter Dienst liefert keine Verbindung. Den Beleg gibt erst die Zeile mit `block` im pflog. Bleibt sie aus, prüfe, ob die sperrende Regel `log` enthält.

Hast du den Weg aus Abschnitt @from-the-alarm-to-the-human eingerichtet, liegt nach wenigen Sekunden eine Nachricht im Postfach. Bleibt sie aus, geh die Kette aus Abschnitt @carrying-out-and-evaluating ab. Am häufigsten fehlt die Weiterleitung: Das pflog ist eine eigene Datei im Format von `tcpdump` und wird von `syslogd` nicht mitgeschickt. Hast du *nur* die Suricata-Regel aus Übung @exercise-an-alarm-that-hits, Teil D, steht die Meldung auf `web` in `fast.log`, also auf dem Rechner, der im Szenario dem Angreifer gehört.

**Teil E:** Ändere nur dieses eine Glied. Liegt danach das nächste offen, ist das ein Fortschritt und ein neuer Eintrag im Bericht.

</details>

### So prüfst du deine Lösung

- Die erwarteten Ergebnisse standen vor dem Test fest.
- Zu jeder Aussage im Bericht gibt es einen Beleg mit Uhrzeit.
- Schutz und Erkennung sind getrennt bewertet.
- Jeder Fund hat eine Maßnahme, einen Namen und einen Termin.
- Die Labormaschinen sind wieder auf dem Sicherungspunkt, die Protokolle vorher gesichert.

## Zusammenfassung

- Eine Angriffssimulation prüft Behauptungen, sie sammelt keine Trophäen.
- Nimm an, dass jemand schon drin ist. Das ist sicherer als ein Exploit und beantwortet die wichtigste Frage.
- Umfang, Abbruchkriterien und erwartetes Ergebnis stehen vor dem Test fest.
- ATT&CK ist eine Landkarte und gemeinsame Sprache, keine Aufgabenliste.
- Gestoppt, aber nicht bemerkt, ist auch eine Lücke.
- Ein Fund ist erst mit bestandener Nachprüfung erledigt.

### Kontrollfragen

1. Warum ist „Wir testen die Firewall“ kein guter Testauftrag?
2. Ein Verbindungsversuch scheitert. Warum genügt das nicht als Beleg für die Firewall?
3. Während des Tests kommt ein Alarm aus einem Netz, das nicht zum Umfang gehört. Was tust du?
4. Ein Dienstleister meldet: „Wir sind nicht hineingekommen, alles sicher.“ Was fragst du?

<details>
<summary>Antworten</summary>

1. Er enthält nichts, was falsch sein könnte. Ohne Behauptung gibt es kein Ergebnis und kein Ende.
2. Auch ein abgeschalteter Dienst, eine falsche Adresse oder ein ausgefallenes Netz verhindert die Verbindung. Erst der Eintrag im pflog zusammen mit einer gelungenen Gegenprobe zeigt, dass die Regel gegriffen hat.
3. Sofort abbrechen und klären, ob der Test seine Grenzen verlassen hat oder ein echter Angriff läuft. Im zweiten Fall geht es mit Kapitel @responding weiter.
4. Was wurde geprüft, was nicht und wie lange? Und: Haben *wir* die Versuche bemerkt?

</details>

### Neue Begriffe

Penetrationstest, Angriffssimulation, Exploit, Abbruchkriterium, Angriffskette, MITRE ATT&CK, Passwortraten, Datenabfluss. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Irgendwann ist der Alarm keine Übung mehr. Kapitel @responding zeigt, was dann in welcher Reihenfolge geschieht.

## Quellen {-}

1. MITRE ATT&CK, Enterprise Matrix, <https://attack.mitre.org/>
2. MITRE ATT&CK: Version History, <https://attack.mitre.org/resources/versions/>
3. Zur Fallstudie: Berliner Hochschule für Technik, Post-Mortem-Bericht zum Akira-Cyberangriff, 29. April 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf>

Zum Weiterlesen: BSI: Ein Praxis-Leitfaden für IS-Penetrationstests, Version 1.2, November 2016, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Sicherheitsberatung/Pentest_Webcheck/Leitfaden_Penetrationstest.pdf>.

<!-- translated from f7c605c2a5723c30d0b53b593cd51e0b8b063e6f -->
