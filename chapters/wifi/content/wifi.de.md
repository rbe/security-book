# WLAN und Router im Büro

**Lernziel:** Nach diesem Kapitel kannst du ein WLAN mit getrenntem Gastnetz einrichten, veraltete Verfahren abschalten, den Router nach außen schließen und beides nachweisen.

**Voraussetzungen:** Kapitel @network-and-command-line und @nmap. Du brauchst einen Router oder Zugangspunkt (access point, AP), den du **selbst** verwalten darfst, ein Notebook mit nmap und ein Telefon.

> **Zum Stand:** Die Empfehlungen folgen den genannten Quellen vom Dezember 2026. Menüs heißen je nach Hersteller anders. An einem echten Router wurden Einrichtung, Messung und DNS-Filter für dieses Kapitel nicht ausprobiert. Auch die Hinweise zum Telefonieren sind nicht an einer Anlage ausprobiert.

## Eine Freigabe für den Notfall {#a-port-forwarding-for-emergencies}

Den Zettel mit dem WLAN-Passwort im Besprechungsraum kennst du vielleicht aus Kapitel @pinboard. Seit das Gastnetz läuft, hängt dort ein anderer. Jonas ist zufrieden und will nur noch schnell den Router aktualisieren. In der Oberfläche fällt ihm eine Zeile auf, die er nicht kennt: *Freigabe „Notfall“, Port 22, an 192.168.10.10, aktiv.*

Er fragt den früheren Dienstleister. Der erinnert sich sofort. Vor vier Jahren war in der Nacht vor einer Abgabe der Server hängen geblieben, und so konnte er von zu Hause aus helfen. „Hat super funktioniert.“ Seitdem steht der Fernzugang des Büroservers im Internet, Tag und Nacht, geschützt durch ein einziges Passwort. Im Protokoll des Servers findet Jonas mehrere Tausend Anmeldeversuche. Allein aus der letzten Woche.

Ein kleines Büro hat meist genau ein Gerät, an dem alles zusammenläuft. Der Router spannt das Funknetz auf, das bis auf den Parkplatz reicht, und er steht zwischen dem Büro und dem Rest der Welt. Daraus folgen drei Aufgaben: den Funk schützen, *dahinter* trennen und nach draußen schließen.

## Die Funkstrecke schützen {#protecting-the-radio-link}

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
- **Verwaltung über WLAN,** soweit möglich. Viele Router können ihre Oberfläche auf Geräte am Kabel beschränken.
- **Fernzugriff aus dem Internet** auf Router und Zugangspunkt [1].
- **Veraltete Betriebsarten,** die nur für Geräte da sind, die niemand mehr hat.

### Was nichts bringt

- **Den Namen des Netzes verstecken.** Deine Geräte rufen dann unterwegs ständig nach ihm und verraten ihn erst recht.
- **MAC-Filter.** Die Hardwareadressen erlaubter Geräte lassen sich mitlesen und nachahmen.
- **Sendeleistung verringern** als Schutz. Mit einer besseren Antenne reicht der Empfang weiter, als du denkst.

## Ein Passwort für alle oder eine Anmeldung je Person? {#one-password-for-all-or-a-login-per-person}

Ein gemeinsames Passwort (pre-shared key, PSK) hat einen Konstruktionsfehler: Man kann es niemandem wieder wegnehmen. Geht eine Person, müsste es auf allen Geräten geändert werden. Deshalb passiert es nie.

| | Ein Passwort für alle | Ein Passwort je Person oder Gerät | Anmeldung mit eigenem Konto (802.1X) |
|---|---|---|---|
| Einrichtung | Minuten | eine Stunde | Server, Zertifikate, Anleitung für alle |
| Einzelne Person sperren | nicht möglich | sofort | sofort |
| Wer war es? | unbekannt | nachvollziehbar | nachvollziehbar |
| Geeignet für | Haushalt, Gäste | kleines Büro | ab etwa zwanzig Personen |

Die mittlere Spalte bieten nicht alle Zugangspunkte an. Sieh vor dem nächsten Kauf danach, für ein kleines Büro ist sie oft der beste Kompromiss. Die rechte Spalte steht in den Einstellungen als *WPA2-Enterprise* oder *WPA3-Enterprise*, das gemeinsame Passwort als *Personal*. Wie sie funktioniert, zeigt Abschnitt @wi-fi-with-a-personal-login in Teil @part-3.

Bleibst du beim gemeinsamen Passwort, brauchst du einen festen Anlass zum Wechseln: immer dann, wenn jemand geht, der es kannte. Mit zwölf Personen und einer Liste der Geräte dauert das einen Nachmittag. Ohne die Liste dauert es zwei Wochen, weil sich der Scanner im Keller erst dann meldet, wenn ihn jemand braucht.

## Angriffe verstehen, erkennen, abwehren {#attacks-understand-notice-prevent}

Drei Angriffe solltest du kennen. Es geht hier darum, wie du sie bemerkst und verhinderst. Anleitungen zur Durchführung findest du in diesem Buch nicht, und an fremden Netzen wären sie strafbar.

### Der falsche Zugangspunkt

Ein **falscher Zugangspunkt** (evil twin) sendet unter demselben Namen wie dein WLAN. Geräte verbinden sich mit dem stärkeren Signal, und das kann das des Angreifers sein.

- **Erkennen:** Dein Netzname (**SSID**, service set identifier) taucht mit einer Hardwareadresse auf, die nicht zu deinen Zugangspunkten gehört. Bessere Geräte melden das als „Rogue AP“. Auch unerwartete Zertifikatswarnungen sind ein Zeichen.
- **Abwehren:** WPA3 und durchgehend HTTPS oder VPN. Meldet sich jede Person mit eigenem Konto an, muss das Gerät außerdem das Zertifikat der Gegenseite prüfen. Dann nützt dem Angreifer die Verbindung wenig.

### Die erzwungene Abmeldung

Gefälschte Abmeldenachrichten (deauthentication) werfen Geräte aus dem WLAN, entweder als Störung oder um sie zu einem falschen Zugangspunkt zu treiben.

- **Erkennen:** Viele Geräte verlieren gleichzeitig und wiederholt die Verbindung. Die Protokolle des Zugangspunkts zeigen auffällig viele Abmeldungen.
- **Abwehren:** Geschützte Verwaltungsrahmen.

### Das erratene Passwort

- **Erkennen:** kaum möglich, wenn es bei WPA2 außerhalb deines Netzes geschieht. Bemerkbar macht sich erst das unbekannte Gerät im Netz.
- **Abwehren:** langes, zufälliges Passwort oder WPA3. Dazu ein regelmäßiger Abgleich mit dem Bestandsverzeichnis aus Kapitel @nmap.

## Dahinter trennen {#separating-what-comes-behind-it}

Ein Zugangspunkt kann mehrere Netznamen gleichzeitig ausstrahlen. Entscheidend ist, dass sie *hinter* dem Zugangspunkt in getrennte Netze führen, sogenannte Zonen.

![Zwei Funknetze eines Zugangspunkts laufen getrennt durch die Firewall](../images/wifi-zones.de.svg)

*Abbildung: Zwei Funknetze, ein Gerät, zwei Zonen. Getrennt wird dort, wo beide Wege zusammenlaufen, und nicht im Funk.*

In einem Router mit Gastfunktion stecken Zugangspunkt und Firewall im selben Gehäuse. Du schaltest das Gastnetz (guest network) ein, und der Router sperrt den Weg ins Büronetz. Das genügt für viele Büros, solange du es nachmisst.

Hat das Büro mehrere Zugangspunkte, müssen beide Netze über dasselbe Kabel zum Router. Dafür gibt es **VLANs** (virtual LANs), getrennte Netze auf einem gemeinsamen Kabel, die jedes Paket mit einer Nummer markieren. Zugangspunkt, Switch und Router müssen dieselben Nummern kennen. Bei Geräten eines Herstellers erledigt das oft eine gemeinsame Oberfläche. Brauchst du mehr als Büro, Gäste und Geräte, bist du bei einer eigenen Firewall und damit in Teil @part-3: Kapitel @planning-firewalls beginnt mit dem Plan, die Regeln für ein Gastnetz an einer OpenBSD-Firewall stehen in Abschnitt @wi-fi-with-a-personal-login.

### Gäste voneinander trennen

Zwei Geräte im selben WLAN sprechen direkt miteinander, ohne die Firewall zu berühren. Für Gäste ist das unerwünscht. Die Einstellung heißt je nach Hersteller „Client Isolation“, „AP-Isolation“ oder „Geräte dürfen nicht untereinander kommunizieren“. Schalte sie für das Gastnetz ein.

### Wohin mit Fernseher, Drucker und Thermostat?

Geräte, die selten Updates bekommen, gehören in ein eigenes Netz. Es darf hinaus, soweit nötig, aber nicht zu den Arbeitsplätzen. Umgekehrt dürfen die Arbeitsplätze zum Drucker. Antworten auf erlaubte Verbindungen lässt der Router von selbst zurück. Kann dein Router kein drittes Netz, bleibt der Drucker im Büronetz, und alles andere wandert ins Gastnetz.

> **Praxistipp:** Welche Geräte gehören auseinander? Sechs Fragen helfen: Ist es aus dem Internet erreichbar? Wäre ein Einbruch dort besonders schlimm? Verwaltet es jemand anderes? Bekommt es keine Updates mehr? Steuert es andere Geräte? Brauchst du es *nach* einem Einbruch noch, wie das NAS mit der Datensicherung? Ein Ja heißt: möglichst nicht zu den Arbeitsplätzen. Kapitel @planning-firewalls macht daraus einen Plan mit acht Zonen.

### Das Telefon ist auch ein Computer

Telefoniert wird heute über das Internet (**VoIP**, voice over IP). Die Telefonanlage ist ein Programm, oft im Router, und wer ihr Passwort hat, telefoniert auf eure Rechnung. Das heißt Router- oder Anlagen-Hacking: Nachts und am Wochenende laufen Anrufe zu teuren Nummern im Ausland, an denen die Täter mitverdienen. Die Bundesnetzagentur rät zu Folgendem [8]:

- **Teure Ziele sperren.** Wer nie nach Übersee telefoniert, sperrt Ausland und Sonderrufnummern in Router oder Anlage. Nummernbereiche wie (0)900 sperrt der Netzbetreiber kostenlos.
- **Eigene, lange Passwörter** für Anlage, jede Nebenstelle und den Anrufbeantworter.
- **Updates** auch für Tischtelefone und Türsprechanlage.
- **Rechnung lesen.** Bei einem Verdacht sofort beim Anbieter reklamieren und Anzeige erstatten.

Dazu kommen zwei Punkte aus diesem Kapitel. Die Anlage ist von außen nicht erreichbar, auch nicht für das Telefon im Homeoffice, das kommt über das VPN. Und Tischtelefone gehören in das Netz für Geräte, wenn dein Router eines hat.

> **Merke für den Notfall:** Fällt das Internet aus, ist auch das Telefon weg. Auf der Notfallkarte steht deshalb eine Handynummer (Abschnitt @the-emergency-card).

## Der Router: die Tür zur Straße {#the-router-the-door-to-the-street}

Das WLAN ist die eine Seite des Routers, der Internetanschluss die andere. Von dort lässt er in der Grundeinstellung niemanden herein, der nicht gerufen wurde. Alles, was offen steht, hat jemand geöffnet. Es gibt drei Arten:

- **Fernzugriff** auf den Router selbst. Das BSI rät, ihn abzuschalten [1].
- Eine **Portweiterleitung** (port forwarding), im Menü meist *Portfreigabe*. Der Router reicht Anfragen an einen Port an ein Gerät im Büro weiter. Das Gerät steht damit mit diesem Dienst im Internet, mit allen Fehlern, die es hat.
- **UPnP** (Universal Plug and Play). Darüber darf sich ein Programm oder Gerät *selbst* eine Weiterleitung einrichten, ohne dass dich jemand fragt. Das ist bequem für Spielkonsolen und für Schadsoftware auch. Im Büro gehört es abgeschaltet, im Menü oft unter *selbstständige Portfreigaben*.

Bei IPv6 heißt die Weiterleitung ebenfalls Freigabe. Dort hat jedes Gerät eine eigene, von überall gültige Adresse, und der Router entscheidet nur, ob er Anfragen an sie durchlässt.

Geh die Liste der Freigaben einmal im Jahr durch und stelle zu jeder die Fragen aus Abschnitt @needed-or-not. Am gefährlichsten ist eine Freigabe für die Fernsteuerung von Windows (Remote Desktop, RDP, Port 3389). In einer Auswertung von Sophos aus dem Jahr 2021 begann knapp ein Drittel der untersuchten Angriffe damit. Den Dienst auf einen anderen Port zu legen, hilft nicht [2].

### Ein Namensserver, der filtert

Jedes Gerät fragt den Router nach Adressen, und der Router reicht die Fragen an einen Namensserver weiter. Welchen, bestimmst du in der Oberfläche, meist unter *Internet* und *DNS-Server*. Ein filternder Namensserver, ein **DNS-Filter** (DNS filter), kennt Listen mit Adressen für Schadsoftware, Phishing und auf Wunsch auch für Werbung und verweigert dort die Auskunft. Eine Einstellung schützt so alle Geräte, auch den Fernseher, auf dem sich nichts installieren lässt.

Fang im Gastnetz an, falls dein Router dort einen eigenen Namensserver zulässt. Sonst nimm eine ruhige Woche. Vier Dinge klärst du vorher:

- **Darf das Büro ihn benutzen?** DNS4EU zum Beispiel ist nur für Privatleute kostenlos und schließt Organisationen aus [5]. Du brauchst einen bezahlten Dienst oder einen eigenen Server.
- **Wer liest mit?** Das Protokoll zeigt, welcher Rechner wann welche Seite aufgerufen hat. Damit lassen sich Beschäftigte überwachen. Zweck, kurze Löschfrist und Information der Leute gehören vorher aufgeschrieben, ein fremder Dienst braucht außerdem einen Vertrag, und einen Betriebsrat fragst du vor dem Einschalten (Kapitel @data-protection).
- **Was passiert, wenn er ausfällt?** Viele Router können die Fragen verschlüsselt stellen, mit **DNS over TLS** (DoT). Die FRITZ!Box weicht ab Werk auf unverschlüsselte Fragen aus, wenn kein verschlüsselter Server antwortet, und lässt sich davon abbringen [6]. Mit Ausweichen arbeitet das Büro weiter, aber lesbar und womöglich ohne Filter. Ohne steht bei einer Störung das Internet still.
- **Wer gibt etwas wieder frei?** Eine Liste sperrt irgendwann eine Seite, die ihr braucht. Dann muss jemand sie in fünf Minuten freigeben können.

Der Filter sieht nur Namen und keine Inhalte. Geräte mit eigenem verschlüsselten Namensserver fragen an ihm vorbei: Browser mit DNS over HTTPS (DoH), Telefone mit *Privatem DNS*, iPhones mit iCloud Privat-Relay. Apple beschreibt, wie ein Netz Privat-Relay abschalten kann, und das Telefon sagt es dann seinem Besitzer [7]. Im Gastnetz lässt du das bleiben.

**Der Nachweis:** Such dir aus der Liste des Dienstes eine gesperrte Adresse, die harmlos ist. Viele Anbieter haben dafür eine Testseite. Frag sie im Büronetz und zur Gegenprobe über das Mobilfunknetz ab, dazu jedes Mal eine gewöhnliche Adresse:

```console {on="Linux, macOS"}
$ dig +short testpage.filter.example
$ dig +short www.example.org
```

Gesperrt heißt: keine Antwort oder `0.0.0.0`. Bleibt auch die zweite Zeile leer, filtert nichts, dann ist der Namensserver nicht erreichbar.

## Von draußen ins Büro {#into-the-office-from-outside}

Jemand muss trotzdem von zu Hause an die Projekte. Dafür gibt es bessere Wege als eine offene Tür:

| Weg | Was im Internet sichtbar ist | Einschätzung |
|---|---|---|
| Portweiterleitung zum Rechner oder Server | Der Dienst selbst | Nein |
| Fernwartungsprogramm über den Server eines Anbieters | Nichts am Router | Für einzelne Hilfe in Ordnung, wenn vor dem Rechner jemand zustimmt. Dauerhafter Zugang nur mit zweitem Faktor |
| Dateien in einem Cloud-Dienst | Das Konto beim Anbieter | Möglich, das Konto braucht einen zweiten Faktor (Kapitel @office-cloud) |
| **VPN** im Router | Nur der VPN-Dienst | Für ein kleines Büro meist die beste Wahl |

Ein **VPN** (virtual private network) baut einen verschlüsselten Tunnel vom Notebook zum Router. Auch das BSI nennt für den Weg über fremde Netze ein VPN als Beispiel für einen sicheren Kanal [3]. Viele Router bringen eines mit, oft auf Grundlage von WireGuard. Beim Einrichten zählen fünf Dinge:

1. **Ein Zugang je Gerät,** mit einem Namen, den man wiedererkennt. Geht das Notebook verloren, löschst du genau diesen.
2. **Die Einrichtungsdatei ist der Schlüssel.** Der Router zeigt sie als Datei oder QR-Code an. Wer sie hat, ist drin. Schick sie nicht per E-Mail und lösche sie nach dem Einrichten.
3. **Wer durch den Tunnel kommt, steht mitten im Büronetz.** Einfache Router können den Zugang nicht auf einzelne Geräte begrenzen. Deshalb kommen nur Geräte hinein, die das Büro pflegt, und kein privater Familienrechner.
4. **Ein zweiter Faktor fehlt meist.** WireGuard kennt nur den Schlüssel. Umso wichtiger sind ein gesperrter Bildschirm und eine verschlüsselte Festplatte.
5. **Nach dem Einrichten verschwinden die alten Wege,** also jede Freigabe, die der Tunnel ersetzt.

Wie ein VPN innen funktioniert und wie man den Zugang auf einzelne Dienste begrenzt, zeigt Kapitel @vpn.

### Nachsehen, was von außen offen ist

Die Oberfläche des Routers zeigt, was eingestellt ist. Ob das stimmt, siehst du nur von der Straße aus. Dafür genügt ein Notebook, das über dein Telefon im Mobilfunknetz hängt:

1. Lies in der Oberfläche des Routers die öffentliche IPv4-Adresse ab.
2. Verbinde das Notebook mit dem Hotspot deines Telefons. Schalte am Telefon das WLAN aus, sonst misst du doch wieder von innen.
3. Prüfe die eigene Adresse: `nmap -Pn -F ADDRESS`.

Erwartet ist, dass alle Ports `filtered` sind. Jeder offene gehört zu einer Freigabe, die du begründen kannst. Dein VPN siehst du dabei nicht: WireGuard benutzt UDP und antwortet Unbekannten gar nicht.

> **Vorsicht:** Prüfe vorher, ob die Adresse wirklich dir gehört. Bei manchen Anschlüssen (DS-Lite) hat dein Router keine eigene öffentliche IPv4-Adresse, und Geräte im Büro sind über IPv4 von außen gar nicht erreichbar [4]. Zeigt der Router keine Adresse oder eine andere als eine Website, die dir deine Adresse nennt, gehört diese dem Anbieter und wird womöglich von vielen geteilt. Dann scanne sie nicht. Von Bedeutung sind dann die Freigaben für IPv6.

## Übung: Gastnetz und Router auf dem Prüfstand

**Schritt 1: Bestandsaufnahme (15 Minuten).** Notiere für deinen Router und jeden Zugangspunkt: Verfahren, Länge des Passworts, WPS an oder aus, Alter der Firmware, wer das Passwort kennt. Dazu kommen Fernzugriff, UPnP und jede einzelne Freigabe.

**Schritt 2: Einrichten (45 Minuten).** Richte ein Gastnetz mit eigenem Namen und eigenem Passwort ein. Bei einem handelsüblichen Router ist das die Gastfunktion. Geräte aus deinem Bestandsverzeichnis, die im Büronetz nichts zu suchen haben, ziehen um.

**Schritt 3: Vorhersage.** Schreibe vor dem Test auf, was aus dem Gastnetz erreichbar sein soll.

**Schritt 4: Nachweis (30 Minuten).** Verbinde einen Laptop mit dem Gastnetz und prüfe:

| Nr. | Versuch aus dem Gastnetz | Erwartung |
|---|---|---|
| 1 | Eine Website aufrufen | gelingt, Gegenprobe |
| 2 | `nmap -Pn -p 22,80,443 GATEWAY` | keine Verwaltungsoberfläche offen |
| 3 | `nmap -sn` auf das interne Netz | keine Antwort |
| 4 | `nmap -Pn -p 22,80,443,445 PRINTER_OR_SERVER` | alles filtered oder closed |
| 5 | `ping` zu einem zweiten Gerät im Gastnetz | keine Antwort |

**Schritt 5: Von der Straße aus (20 Minuten).** Streiche zuerst jede Freigabe, die du nicht begründen kannst. Miss dann über den Hotspot deines Telefons, wie in Abschnitt @into-the-office-from-outside beschrieben, und zwar nur deine eigene Adresse. Zur Gegenprobe prüfst du von dort eine Website, zum Beispiel mit `nc -vz -w 3 www.openbsd.org 443`. Gelingt das, funktioniert dein Messplatz.

**Schritt 6: Der Filter (20 Minuten, nur wenn du einen einsetzen darfst).** Richte den DNS-Filter für das Gastnetz oder für ein einzelnes Gerät ein. Prüfe eine gesperrte und eine gewöhnliche Adresse, vorher und nachher. Übe auch das Freigeben.

**Schritt 7: Aufräumen.** Ändere das Passwort des internen WLANs, wenn mehr Menschen es kennen als dort arbeiten. Häng den Zettel mit den *Gastdaten* an die Pinnwand. Dort darf er hängen.

<details>
<summary>Lösungshinweise</summary>

**Zu 2:** Bei vielen einfachen Routern ist die Verwaltungsoberfläche auch aus dem Gastnetz erreichbar. Dann schützt nur noch das Gerätepasswort. Suche eine Einstellung dagegen, und wenn es keine gibt, ist das ein Grund für ein anderes Gerät.

**Zu 3 und 4:** Prüfe auch die IPv6-Adressen. Manche Router trennen Gäste nur bei IPv4.

**Zu 5:** Viele Geräte beantworten `ping` grundsätzlich nicht. Mach zuerst die Gegenprobe, dass das zweite Gerät im *internen* Netz antwortet.

**Zu Schritt 5:** Findest du einen offenen Port, zu dem es keine Freigabe gibt, sieh bei UPnP nach. Dort steht oft auch, welches Gerät ihn geöffnet hat. Antwortet Port 443 oder 8443, ist es meist die Oberfläche des Routers selbst, also der Fernzugriff.

</details>

### So prüfst du deine Lösung

- Alle fünf Versuche sind mit Datum festgehalten, auch die Gegenprobe.
- Das interne Passwort ist mindestens 20 Zeichen lang und hängt nirgends.
- WPS, UPnP und der Fernzugriff auf den Router sind aus, WPA und WEP auch.
- Zu jeder verbliebenen Freigabe stehen ein Zweck und ein Name im Bestandsverzeichnis.

## Zusammenfassung

- WLAN ist ein Kabel, das bis auf die Straße reicht.
- WPA3 oder WPA2 mit langem Passwort, geschützte Verwaltungsrahmen ein, WPS aus.
- Ein gemeinsames Passwort kann man niemandem entziehen. Wechsle es, wenn jemand geht, oder gib jedem ein eigenes.
- Die eigentliche Sicherheit entsteht hinter dem Funk: getrennte Netze für Büro, Gäste und Geräte.
- Gäste sollen auch einander nicht erreichen.
- Am Router steht nur offen, was jemand geöffnet hat. Freigaben brauchen einen Grund und einen Namen.
- Ein filternder Namensserver schützt alle Geräte auf einmal. Sein Protokoll enthält Daten über Menschen, das klärst du vorher.
- Von draußen geht es durch einen Tunnel ins Büro, mit einem Zugang je Gerät.

### Kontrollfragen

1. Warum hilft ein langes Passwort bei WPA2 mehr als eine häufige Änderung?
2. Ein Café bietet offenes WLAN. Ist es sicherer, wenn das Passwort auf der Speisekarte steht?
3. Dein Gastnetz ist eingerichtet. Warum genügt es nicht, dass eine Website darüber lädt?
4. Ein Dienstleister hat die Fernsteuerung eines Windows-Rechners auf Port 33890 statt 3389 gelegt, „damit sie keiner findet“. Was antwortest du?
5. Ein Notebook mit VPN-Zugang wird im Zug gestohlen. Was tust du am Router, und was muss vorher schon gestimmt haben?

<details>
<summary>Antworten</summary>

1. Der Angriff findet nach dem Aufzeichnen ohne weitere Verbindung statt und kann Monate dauern. Entscheidend ist, dass das Passwort nicht erraten werden kann, nicht wie alt es ist.
2. Bei WPA2 kaum. Wer das Passwort kennt und den Verbindungsaufbau mitschneidet, kann den Verkehr anderer entschlüsseln. WPA3 verhindert das. Vertraue in jedem Fall auf HTTPS oder dein VPN.
3. Das zeigt nur, dass der Weg nach draußen geht. Ob die Wege nach innen gesperrt sind, musst du eigens prüfen.
4. Ein Scan aller Ports findet sie, und `nmap -sV` erkennt, was dahintersteckt. Der Zugang gehört hinter ein VPN, und die Freigabe verschwindet.
5. Den Zugang genau dieses Geräts löschen. Vorher muss es einen eigenen Zugang gehabt haben, und die Festplatte muss verschlüsselt gewesen sein. Sonst liegt der Schlüssel offen auf der Platte, bis du ihn gesperrt hast.

</details>

### Neue Begriffe

Zugangspunkt, WPA2, WPA3, SAE, Geschützte Verwaltungsrahmen, SSID, Falscher Zugangspunkt, Portweiterleitung, UPnP, DNS-Filter, DNS over TLS. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Bisher stand der Schutz *zwischen* den Netzen. Innerhalb des Büronetzes kann noch immer jeder mit jedem sprechen. Das ändert Kapitel @host-firewalls mit einer Firewall auf jedem einzelnen Rechner.

## Quellen {-}

1. BSI: Wegweiser kompakt, 8 Tipps für ein sicheres Heimnetzwerk, 18. September 2023, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Publikationen/Broschueren/Wegweiser_Checklisten_Flyer/Wegweiser_kompakt_Router_einrichten.pdf?__blob=publicationFile>
2. Sophos: Hindsight #2, Block public-facing Remote Desktop Protocol (RDP), mit Zahlen aus dem Active Adversary Playbook 2021, <https://www.sophos.com/de-de/blog/hindsight-2-block-public-facing-remote-desktop-protocol-rdp>
3. BSI: Tipps für sicheres mobiles Arbeiten, 14. April 2021, Abschnitt 7, <https://www.allianz-fuer-cybersicherheit.de/SharedDocs/Downloads/DE/BSI/Cyber-Sicherheit/Themen/empfehlung_home_office.pdf?__blob=publicationFile&v=9>
4. FRITZ!: Was ist DS-Lite und wie funktioniert es?, Wissensdokument 1611, <https://fritz.com/apps/knowledge-base/FRITZ-Box-7590/1611_Was-ist-DS-Lite-und-wie-funktioniert-es?market=de-de>
5. DNS4EU: For Public, abgerufen am 28. Dezember 2026, <https://joindns4.eu/for-public>
6. FRITZ!Box 6690 Cable, Hilfe: DNS-Server, abgerufen am 28. Dezember 2026, <https://service.avm.de/help/en/FRITZ-Box-6690-Cable/019p2/hilfe_internet_dnsserver>
7. Apple: iCloud Private Relay Overview, Dezember 2021, <https://www.apple.com/icloud/docs/iCloud_Private_Relay_Overview_Dec2021.pdf>
8. Bundesnetzagentur: Router-Hacking, abgerufen am 28. Dezember 2026, <https://bundesnetzagentur.de/DE/Vportal/TK/Aerger/Faelle/RouterHacking/start.html>

<!-- translated from 7699b42155b15e4150d86dac5f92f5f01bf322b7 -->
