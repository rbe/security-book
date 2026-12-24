# WLAN absichern

**Lernziel:** Nach diesem Kapitel kannst du ein WLAN mit getrenntem Gastnetz einrichten, veraltete Verfahren abschalten und die Trennung nachweisen.

**Voraussetzungen:** Kapitel @recht-und-labor, @kryptografie, @nmap und @pf-einrichten. Für die Übung brauchst du einen **eigenen** WLAN-Zugangspunkt (access point, AP). Funk lässt sich im virtuellen Labor nicht nachbilden.

## Das Passwort an der Pinnwand

Im Besprechungsraum des Planungsbüros hängt ein Zettel: WLAN-Name, darunter das Passwort, dasselbe seit sechs Jahren. Kunden kennen es, Handwerker kennen es, der frühere Praktikant kennt es, und seit Weihnachten kennt es auch das neue Tablet des Nachbarn.

Alle diese Menschen und Geräte landen im selben Netz wie die Dateifreigabe. Die sorgfältig geplante Firewall sieht davon nichts, denn dieser Verkehr läuft nie durch sie hindurch.

Ein WLAN ist wie ein Netzwerkkabel, das durch die Wand auf die Straße reicht. Daraus folgen zwei Aufgaben: die Funkstrecke schützen und *dahinter* trennen. Die zweite Aufgabe ist die wichtigere.

## Die Funkstrecke schützen

### Welches Verfahren?

| Verfahren | Einschätzung |
|---|---|
| Offen, ohne Passwort | Jeder kann mitlesen, was nicht anderweitig verschlüsselt ist |
| WEP (Wired Equivalent Privacy) | Seit vielen Jahren gebrochen, wie offen behandeln |
| WPA (Wi-Fi Protected Access) mit TKIP | Veraltet, abschalten |
| **WPA2** mit AES (CCMP) | Ausreichend, wenn das Passwort lang ist |
| **WPA3** | Vorziehen, wo alle Geräte es beherrschen |

TKIP und CCMP heißen die Verschlüsselungsverfahren in diesen Standards. Du begegnest den Namen in den Einstellungen des Zugangspunkts.

Der Unterschied zwischen WPA2 und WPA3 liegt vor allem im Umgang mit Passwörtern. Bei WPA2 kann ein Angreifer eine einzige Anmeldung aufzeichnen und danach zu Hause beliebig viele Passwörter durchprobieren, ohne dass du etwas merkst. Dagegen hilft nur ein Passwort, das sich nicht erraten lässt. Das BSI empfiehlt mindestens 20 Zeichen [1].

WPA3 benutzt stattdessen **SAE** (Simultaneous Authentication of Equals). Jeder Versuch muss dabei mit dem Zugangspunkt selbst ausgehandelt werden. Durchprobieren im Stillen geht nicht mehr. Außerdem lässt sich aufgezeichneter Verkehr nachträglich nicht entschlüsseln, selbst wenn das Passwort später bekannt wird (forward secrecy).

Viele Geräte bieten einen Mischbetrieb aus WPA2 und WPA3 an (transition mode). Er ist ein vernünftiger Übergang, bietet für das Netz insgesamt aber nur den Schutz von WPA2. Behalte also das lange Passwort.

### Geschützte Verwaltungsrahmen

WLAN-Geräte tauschen neben den Daten auch Verwaltungsnachrichten aus, etwa „Ich melde dich ab“. Früher waren diese Nachrichten nicht gesichert, jeder konnte sie fälschen. **Geschützte Verwaltungsrahmen** (protected management frames, PMF) versehen sie mit einem Echtheitsnachweis. Bei WPA3 sind sie Pflicht, bei WPA2 lassen sie sich oft zuschalten. Tu das, sofern alle Geräte damit zurechtkommen.

### Was du abschalten solltest

- **WPS** (Wi-Fi Protected Setup), die Anmeldung per Tastendruck oder PIN. Besonders die PIN ist angreifbar.
- **Verwaltung über WLAN,** soweit möglich. Die Oberfläche des Zugangspunkts gehört in die Verwaltungszone.
- **Fernzugriff aus dem Internet** auf den Zugangspunkt.
- **Veraltete Betriebsarten,** die nur für Geräte da sind, die niemand mehr hat.

### Was nichts bringt

- **Den Namen des Netzes verstecken.** Deine Geräte rufen dann unterwegs ständig nach ihm und verraten ihn erst recht.
- **MAC-Filter.** Die Hardwareadressen erlaubter Geräte lassen sich mitlesen und nachahmen.
- **Sendeleistung verringern** als Schutz. Mit einer besseren Antenne reicht der Empfang weiter, als du denkst.

## Ein Passwort für alle oder eine Anmeldung je Person?

Ein gemeinsames Passwort (pre-shared key, PSK) hat einen Konstruktionsfehler: Man kann es niemandem wieder wegnehmen. Geht eine Person, müsste es auf allen Geräten geändert werden. Deshalb passiert es nie.

Die Alternative heißt **802.1X**, nach der Nummer des Standards von IEEE. In den Einstellungen steht dafür *WPA2-Enterprise* oder *WPA3-Enterprise*, für das gemeinsame Passwort *Personal*. Jede Person meldet sich mit eigenen Zugangsdaten oder einem Zertifikat an. Der Zugangspunkt fragt einen zentralen Server, meist über das Protokoll **RADIUS** (Remote Authentication Dial-In User Service), ob die Anmeldung stimmt, und kann das Gerät je nach Person sogar in verschiedene Netze stecken. An Hochschulen kennst du das vielleicht als **eduroam**: Mit den Zugangsdaten der eigenen Einrichtung kommt man weltweit in das WLAN der teilnehmenden Hochschulen.

Am stärksten ist die Anmeldung mit einem Client-Zertifikat, wie du es aus Abschnitt @tls-woher-weiß-der-browser-mit-wem-er-spricht kennst. Das Verfahren heißt EAP-TLS (Extensible Authentication Protocol). Es gibt dann kein Passwort mehr, das ein falscher Zugangspunkt einsammeln könnte. Dafür muss auf jedes Gerät ein eigenes Zertifikat.

| | Gemeinsames Passwort | 802.1X |
|---|---|---|
| Einrichtung | Minuten | Server, Zertifikate, Anleitung für alle |
| Einzelne Person sperren | nicht möglich | sofort |
| Wer war es? | unbekannt | nachvollziehbar |
| Geeignet für | Haushalt, kleines Büro, Gäste | ab etwa zwanzig Personen |

Einige Zugangspunkte bieten einen Mittelweg an: mehrere Passwörter für dasselbe WLAN, eines je Person oder Gerät. Für ein kleines Büro ist das oft der beste Kompromiss.

### Der wunde Punkt von 802.1X

Bei 802.1X weist sich auch die *Gegenseite* aus, und zwar mit einem Zertifikat, wie du es aus Kapitel @kryptografie kennst. Prüft das Gerät dieses Zertifikat nicht, kann jeder ein WLAN mit dem Namen „eduroam“ aufspannen und Zugangsdaten einsammeln. Deshalb raten Hochschulen dringend, eduroam mit dem Einrichtungsprogramm CAT einzurichten und nicht von Hand [2, 3]. Das Programm trägt ein, welches Zertifikat das richtige ist.

## Angriffe verstehen, erkennen, abwehren

Drei Angriffe solltest du kennen. Es geht hier darum, wie du sie bemerkst und verhinderst. Anleitungen zur Durchführung findest du in diesem Buch nicht, und an fremden Netzen wären sie strafbar.

### Der falsche Zugangspunkt

Ein **falscher Zugangspunkt** (evil twin) sendet unter demselben Namen wie dein WLAN. Geräte verbinden sich mit dem stärkeren Signal, und das kann das des Angreifers sein.

- **Erkennen:** Dein Netzname (**SSID**, service set identifier) taucht mit einer Hardwareadresse auf, die nicht zu deinen Zugangspunkten gehört. Bessere Geräte melden das als „Rogue AP“. Auch unerwartete Zertifikatswarnungen sind ein Zeichen.
- **Abwehren:** WPA3, bei 802.1X eine erzwungene Zertifikatsprüfung und durchgehend HTTPS oder VPN. Dann nützt dem Angreifer die Verbindung wenig.

### Die erzwungene Abmeldung

Gefälschte Abmeldenachrichten (deauthentication) werfen Geräte aus dem WLAN, entweder als Störung oder um sie zu einem falschen Zugangspunkt zu treiben.

- **Erkennen:** Viele Geräte verlieren gleichzeitig und wiederholt die Verbindung. Die Protokolle des Zugangspunkts zeigen auffällig viele Abmeldungen.
- **Abwehren:** Geschützte Verwaltungsrahmen.

### Das erratene Passwort

- **Erkennen:** kaum möglich, wenn es bei WPA2 außerhalb deines Netzes geschieht. Bemerkbar macht sich erst das unbekannte Gerät im Netz.
- **Abwehren:** langes, zufälliges Passwort oder WPA3. Dazu ein regelmäßiger Abgleich mit dem Bestandsverzeichnis aus Kapitel @nmap.

## Dahinter trennen

Ein Zugangspunkt kann mehrere Netznamen gleichzeitig ausstrahlen. Entscheidend ist, dass sie *hinter* dem Zugangspunkt in verschiedene Zonen führen.

![Zwei Funknetze eines Zugangspunkts laufen getrennt durch die Firewall](../images/wlan-zonen.svg)

*Abbildung: Zwei Funknetze, ein Gerät, zwei Zonen. Die Trennung geschieht an der Firewall, nicht im Funk.*

Übertragen wird das meist mit **VLANs**, also mehreren getrennten Netzen auf einem Kabel. Jedes trägt eine Nummer. Der Zugangspunkt versieht die Pakete des Gast-WLANs zum Beispiel mit der 20, die des Büro-WLANs mit der 10. Auf OpenBSD entsteht daraus je eine eigene Schnittstelle. Eine Datei `/etc/hostname.vlan20` sieht so aus:

```text
parent vio1 vnetid 20
inet 10.10.20.1 255.255.255.0
```

In `pf.conf` behandelst du `vlan20` wie jede andere Schnittstelle. Mehr über VLANs steht in Kapitel @hochschulnetz.

Für das Gastnetz (guest network) genügen wenige Regeln:

```text
gast  = "vlan20"
table <intern> const { 10/8, 172.16/12, 192.168/16 }

pass in on $gast inet proto { tcp udp } to ($gast) port 53
pass in on $gast inet proto udp from any port 68 to any port 67
block in log quick on $gast inet from any to <intern>
pass in on $gast inet proto tcp to any port { 80 443 }
pass in on $gast inet proto udp to any port 443
```

Vorsicht, hier versteckt sich eine Falle, die du nach Kapitel @pf-einrichten erkennen kannst. Die Sperre mit `quick` soll verhindern, dass Gäste interne Adressen erreichen. Sie trifft aber auch die Firewall selbst, denn `10.10.20.1` liegt in der Tabelle `<intern>`. Die DNS-Regel darüber hat kein `quick`, wird also überstimmt. Richtig lautet sie:

```text
pass in quick on $gast inet proto { tcp udp } to ($gast) port 53
```

### Gäste voneinander trennen

Zwei Geräte im selben WLAN sprechen direkt miteinander, ohne die Firewall zu berühren. Für Gäste ist das unerwünscht. Die Einstellung heißt je nach Hersteller „Client Isolation“, „AP-Isolation“ oder „Geräte dürfen nicht untereinander kommunizieren“. Schalte sie für das Gastnetz ein.

### Wohin mit Fernseher, Drucker und Thermostat?

Geräte, die selten Updates bekommen, gehören in ein eigenes Netz. Es darf hinaus, soweit nötig, aber nicht zu den Arbeitsplätzen. Umgekehrt dürfen die Arbeitsplätze zum Drucker. Dank Zustandsverfolgung kommt die Antwort zurück.

## OpenBSD und WLAN

### Als Client

Eine Datei wie `/etc/hostname.iwx0` genügt:

```text
join "Buero" wpakey "ein-langes-und-zufaelliges-passwort"
join "eduroam-gast"
inet autoconf
```

Unterstützt der Treiber geschützte Verwaltungsrahmen, verwendet OpenBSD 8.0 von sich aus WPA2 und WPA3, sonst nur WPA2 [4].

### Als Zugangspunkt

OpenBSD kann mit bestimmten Karten selbst ein WLAN aufspannen. Welche Treiber das beherrschen, steht in der FAQ [5]. Es sind wenige und eher ältere. Praktischer ist fast immer die andere Lösung, die auch die FAQ nennt: eine Firewall mit gewöhnlichen Netzwerkkarten und ein **eigener Zugangspunkt**, der nur Funk in Kabel übersetzt. Adressvergabe, Regeln und Protokolle bleiben auf der Firewall. Achte beim Kauf auf WPA3, mehrere Netze mit VLAN und vor allem darauf, wie lange der Hersteller Updates zusagt.

## Übung: Das Gastnetz auf dem Prüfstand

**Schritt 1: Bestandsaufnahme (15 Minuten).** Notiere für deinen Zugangspunkt: Verfahren, Länge des Passworts, WPS an oder aus, Alter der Firmware, wer das Passwort kennt.

**Schritt 2: Einrichten (45 Minuten).** Richte ein Gastnetz mit eigenem Namen und eigenem Passwort ein. Hast du eine OpenBSD-Firewall und einen Zugangspunkt mit VLAN, benutze die Regeln aus Abschnitt @dahinter-trennen. Hast du nur einen handelsüblichen Router, nimm dessen Gastfunktion. Prüfen musst du sie trotzdem.

**Schritt 3: Vorhersage.** Schreibe vor dem Test auf, was aus dem Gastnetz erreichbar sein soll.

**Schritt 4: Nachweis (30 Minuten).** Verbinde einen Laptop mit dem Gastnetz und prüfe:

| Nr. | Versuch aus dem Gastnetz | Erwartung |
|---|---|---|
| 1 | Eine Website aufrufen | gelingt, Gegenprobe |
| 2 | `nmap -Pn -p 22,80,443 GATEWAY` | keine Verwaltungsoberfläche offen |
| 3 | `nmap -sn` auf das interne Netz | keine Antwort |
| 4 | `nmap -Pn -p 22,80,443,445 DRUCKER_ODER_SERVER` | alles filtered oder closed |
| 5 | `ping` zu einem zweiten Gerät im Gastnetz | keine Antwort |

**Schritt 5: Aufräumen.** Ändere das Passwort des internen WLANs, wenn mehr Menschen es kennen als dort arbeiten. Häng den Zettel mit den *Gastdaten* an die Pinnwand. Dort darf er hängen.

<details>
<summary>Lösungshinweise</summary>

**Zu 2:** Bei vielen einfachen Routern ist die Verwaltungsoberfläche auch aus dem Gastnetz erreichbar. Dann schützt nur noch das Gerätepasswort. Suche eine Einstellung dagegen, und wenn es keine gibt, ist das ein Grund für ein anderes Gerät.

**Zu 3 und 4:** Prüfe auch die IPv6-Adressen. Manche Router trennen Gäste nur bei IPv4.

**Zu 5:** Viele Geräte beantworten `ping` grundsätzlich nicht. Mach zuerst die Gegenprobe, dass das zweite Gerät im *internen* Netz antwortet.

</details>

### So prüfst du deine Lösung

- Alle fünf Versuche sind mit Datum festgehalten, auch die Gegenprobe.
- Das interne Passwort ist mindestens 20 Zeichen lang und hängt nirgends.
- WPS ist aus, WPA und WEP sind aus.
- Drucker und Haustechnik stehen in der Matrix.

## Zusammenfassung

- WLAN ist ein Kabel, das bis auf die Straße reicht.
- WPA3 oder WPA2 mit langem Passwort, geschützte Verwaltungsrahmen ein, WPS aus.
- Ein gemeinsames Passwort kann man niemandem entziehen. Ab einer gewissen Größe braucht jede Person eine eigene Anmeldung.
- Bei 802.1X muss das Gerät das Zertifikat der Gegenseite prüfen.
- Die eigentliche Sicherheit entsteht hinter dem Funk: getrennte Zonen an der Firewall.
- Gäste sollen auch einander nicht erreichen.

### Kontrollfragen

1. Warum hilft ein langes Passwort bei WPA2 mehr als eine häufige Änderung?
2. Ein Café bietet offenes WLAN. Ist es sicherer, wenn das Passwort auf der Speisekarte steht?
3. Dein Gastnetz ist eingerichtet. Warum genügt es nicht, dass eine Website darüber lädt?
4. Beim Verbinden mit eduroam erscheint ein unbekanntes Zertifikat. Was tust du?

<details>
<summary>Antworten</summary>

1. Der Angriff findet nach dem Aufzeichnen ohne weitere Verbindung statt und kann Monate dauern. Entscheidend ist, dass das Passwort nicht erraten werden kann, nicht wie alt es ist.
2. Bei WPA2 kaum. Wer das Passwort kennt und den Verbindungsaufbau mitschneidet, kann den Verkehr anderer entschlüsseln. WPA3 verhindert das. Vertraue in jedem Fall auf HTTPS oder dein VPN.
3. Das zeigt nur, dass der Weg nach draußen geht. Ob die Wege nach innen gesperrt sind, musst du eigens prüfen.
4. Abbrechen und nicht bestätigen. Die Einrichtung mit CAT wiederholen und beim Rechenzentrum nachfragen, ob das Zertifikat gewechselt wurde.

</details>

### Neue Begriffe

Zugangspunkt, WPA2, WPA3, SAE, Geschützte Verwaltungsrahmen, 802.1X, RADIUS, SSID, Falscher Zugangspunkt, Gastnetz. Kurze Erklärungen stehen im Glossar (Kapitel @glossar).

### Ausblick

Bisher stand der Schutz *zwischen* den Netzen. Innerhalb einer Zone kann noch immer jeder mit jedem sprechen. Das ändert Kapitel @host-firewalls mit einer Firewall auf jedem einzelnen Rechner.

## Quellen {-}

1. BSI: Wegweiser kompakt, 8 Tipps für ein sicheres Heimnetzwerk, 18. September 2023, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Publikationen/Broschueren/Wegweiser_Checklisten_Flyer/Wegweiser_kompakt_Router_einrichten.pdf?__blob=publicationFile>
2. RWTH Aachen, IT Center: Warum das Zertifikat bei eduroam geprüft werden muss, <https://blog.rwth-aachen.de/itc/?p=16057>
3. eduroam Configuration Assistant Tool, <https://cat.eduroam.org>
4. OpenBSD-Handbuchseite ifconfig(8), <https://man.openbsd.org/ifconfig.8>
5. OpenBSD FAQ, Teil 6: Networking, <https://www.openbsd.org/faq/faq6.html>
