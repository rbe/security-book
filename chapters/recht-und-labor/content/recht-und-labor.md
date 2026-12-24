# Recht, Erlaubnis und Labor

**Lernziel:** Nach diesem Kapitel kannst du entscheiden, ob ein Test erlaubt ist, und besitzt ein abgeschottetes Labor, in dem du alles aus diesem Buch ausprobieren darfst.

**Voraussetzungen:** Kapitel @sicherheit-als-prozess. Für das Labor brauchst du einen Rechner, auf dem Proxmox VE bereits läuft, und Zugang zu dessen Kommandozeile. Netzwerkbegriffe erklärt Kapitel @netzwerk-und-kommandozeile genauer. Hier genügt es, den Schritten zu folgen.

> **Zum Stand:** Der rechtliche Teil beschreibt das deutsche Recht im Dezember 2026 und ersetzt keine Rechtsberatung. In Österreich und der Schweiz gelten andere Vorschriften. Die Befehle für das Labor wurden mit Proxmox VE 9.3, OpenBSD 8.0 und Debian 13 ausgeführt, allerdings in virtuellen Maschinen und nicht auf einem eigenen Server. Der Arbeitsplatz mit Browser wurde ohne Proxmox ausprobiert, mit Debian 13, 2 GB Arbeitsspeicher und der Firewall aus Kapitel @pf-einrichten davor. OpenBSD und Debian wurden dabei neben Proxmox installiert und dann übernommen, die Trennung mit Ersatzgeräten an den Brücken gemessen. Die Bedienung der Weboberfläche wurde nicht geprüft.

## Gut gemeint und trotzdem verboten

Das Planungsbüro aus Kapitel @sicherheit-als-prozess teilt sich den Internetanschluss mit zwei anderen Firmen im Haus. Jonas betreut dort nebenbei die Technik. Er hat gelesen, dass man das eigene Netz regelmäßig prüfen soll, lädt ein Prüfprogramm herunter und startet es am Freitagnachmittag für das ganze Hausnetz.

Das Programm arbeitet gründlich. Es findet bei der Steuerkanzlei im zweiten Stock einen Speicher mit dem Standardpasswort des Herstellers. Jonas meldet sich probeweise an, sieht Ordner mit Mandantennamen und erschrickt. Am Montag geht er nach oben und warnt die Kanzlei. Statt Dank bekommt er Post von einem Anwalt. Außerdem ist der Drucker im Erdgeschoss seit dem Scan nicht mehr erreichbar.

Jonas wollte niemandem schaden. Er hat aber drei Grenzen überschritten, ohne sie zu bemerken:

1. Er hat **fremde Systeme** geprüft, nicht nur die eigenen.
2. Er hat sich an einem **gesicherten Zugang** angemeldet, der nicht für ihn bestimmt war.
3. Er hat **Schäden in Kauf genommen**, weil er nicht wusste, wie ältere Geräte auf einen Scan reagieren.

Dieses Kapitel sorgt dafür, dass dir das nicht passiert. Es klärt zuerst, was erlaubt ist, und baut dann einen Ort, an dem sich die Frage nicht stellt.

## Die wichtigsten Vorschriften

Fünf Paragrafen des Strafgesetzbuchs solltest du kennen. Du musst sie nicht auswendig können, aber merken, wann du in ihre Nähe kommst.

| Vorschrift | Worum es geht | Beispiel |
|---|---|---|
| **§ 202a** Ausspähen von Daten [1] | Sich unbefugt Zugang zu besonders gesicherten Daten verschaffen und dabei die Sicherung überwinden | Anmelden mit einem erratenen Passwort |
| **§ 202b** Abfangen von Daten [2] | Fremde Daten mit technischen Mitteln aus einer nicht öffentlichen Übertragung abgreifen | Den Netzverkehr der Nachbarn mitschneiden |
| **§ 202c** Vorbereiten [3] | Passwörter oder Programme für solche Taten herstellen, beschaffen oder weitergeben | Eine Liste gestohlener Zugangsdaten verkaufen |
| **§ 303a** Datenveränderung [4] | Fremde Daten löschen, unterdrücken, unbrauchbar machen oder verändern | Bei einem Test Einträge in einer fremden Datenbank überschreiben |
| **§ 303b** Computersabotage [5] | Eine Datenverarbeitung, die für andere wesentlich ist, erheblich stören | Einen fremden Server durch einen Lasttest lahmlegen |

Für das Ausspähen drohen bis zu drei Jahre Freiheitsstrafe, für Computersabotage gegen ein Unternehmen oder eine Behörde bis zu fünf. Bei Datenveränderung und Computersabotage ist schon der Versuch strafbar.

### Das Wort, an dem alles hängt: „unbefugt“

Dieselbe Handlung kann Straftat oder Dienstleistung sein. Wer im Auftrag des Betreibers dessen Passwörter prüft, handelt nicht unbefugt. Wer es ohne Auftrag tut, schon.

> **Merksatz:** Nicht das Werkzeug entscheidet und nicht der gute Wille, sondern die Erlaubnis.

### Sind die Werkzeuge selbst verboten?

§ 202c wird oft „Hackerparagraf“ genannt und hat viele verunsichert. Das Bundesverfassungsgericht hat sich 2009 damit befasst [6]. Danach reicht es nicht, dass ein Programm für Angriffe *geeignet* ist. Es muss mit der *Absicht* entwickelt oder verändert worden sein, solche Taten zu begehen, und diese Absicht muss sich nach außen gezeigt haben. Programme, die sowohl der Prüfung als auch dem Angriff dienen können, fallen damit in der Regel nicht unter die Vorschrift. Dazu gehören die Werkzeuge in diesem Buch.

Das Gericht hat auch den Fall des beauftragten Prüfers betrachtet: Wer mit Einverständnis der Berechtigten testet, handelt nicht unbefugt.

Zwei Dinge folgen daraus für die Praxis. Besorge dir Werkzeuge aus den offiziellen Quellen und nicht aus zweifelhaften Foren. Und gib Schadsoftware, die du vielleicht einmal untersuchst, nicht an Personen weiter, für deren Vertrauenswürdigkeit du nicht einstehen kannst.

### Schützt es, wenn man nur helfen will?

Bisher nicht zuverlässig. § 202a fragt nicht nach dem Motiv. Das Bundesjustizministerium hat im November 2024 einen Entwurf vorgelegt, der redliche Sicherheitsforschung ausdrücklich straffrei stellen sollte [7]. Gesetz geworden ist er nicht: Am 22. Dezember 2026 enthielt § 202a keine Ausnahme für Sicherheitsforschung [1]. Im Oktober 2026 hat die Gesellschaft für Informatik erneut eine Reform gefordert [8].

Für dich heißt das: Verlass dich nicht darauf, dass deine gute Absicht schon erkannt wird. Hole die Erlaubnis vorher ein.

### Und ein einfacher Portscan?

Ein Portscan fragt nur, welche Dienste auf einem Rechner antworten. Er überwindet für sich genommen keine Zugangssicherung. Ob und wann er trotzdem rechtliche Folgen hat, hängt vom Einzelfall ab, etwa davon, ob dabei etwas ausfällt. Dazu kommen Verträge: Internetanbieter, Hoster und Hochschulen untersagen Scans oft in ihren Nutzungsbedingungen. Auch das nmap-Projekt widmet dem Thema einen eigenen Abschnitt und warnt vor sorglosem Einsatz [9].

Dieses Buch hält es einfach: **Gescannt wird nur, was dir gehört oder wofür du eine schriftliche Erlaubnis hast.** Damit musst du über Grenzfälle nicht nachdenken.

## Wer darf überhaupt erlauben?

„Der Chef hat gesagt, das passt schon“ ist ein guter Anfang, aber manchmal hat der Chef gar nicht zu entscheiden. Frage bei jedem System, wem es gehört, wer es betreibt und wessen Daten darauf liegen. Das können drei verschiedene Stellen sein.

| Situation | Wer muss zustimmen? |
|---|---|
| Eigener Rechner im eigenen Netz | Du selbst |
| WLAN in der Wohngemeinschaft | Alle, deren Geräte mitgeprüft werden |
| Firmennetz | Geschäftsleitung oder die von ihr beauftragte Person |
| Gemieteter Server | Du als Mieter **und** der Anbieter nach seinen Bedingungen |
| Dienst in der Cloud | Meist nur nach den Regeln des Anbieters, oft mit Ausnahmen und Verboten |
| Institut an der Hochschule | Institut **und** Rechenzentrum, weil das Netz gemeinsam genutzt wird |
| System eines Kunden | Der Kunde, dazu eventuell dessen Dienstleister |

An Hochschulen wird die Zuständigkeit besonders häufig unterschätzt. Eine Professorin kann den Test ihrer Laborrechner erlauben. Über die Netzkomponenten dazwischen und über die Rechner des Nachbarinstituts entscheidet sie nicht. Das Hochschulnetz ist außerdem an das Wissenschaftsnetz angeschlossen und unterliegt dessen Bedingungen. Die Benutzungsordnung des DFN-Vereins (Deutsches Forschungsnetz) zählt „ungesichertes Experimentieren im Netz“ ausdrücklich zum Missbrauch, etwa Versuche zum Knacken von Passwörtern, ebenso eine nicht angekündigte massive Belastung des Netzes [12]. Einen größeren Scan meldest du deshalb vorher beim Rechenzentrum an.

### Vier Fragen vor jedem Test

Beantworte diese Fragen der Reihe nach. Ein einziges „Nein“ oder „Weiß ich nicht“ bedeutet: noch nicht anfangen.

1. **Gehört es mir, oder habe ich die Erlaubnis der richtigen Stelle schriftlich?**
2. **Steht fest, welche Adressen und Systeme dazugehören?** Eine falsche Ziffer in einer IP-Adresse trifft einen Unbeteiligten.
3. **Weiß ich, was schlimmstenfalls ausfallen kann, und ist jemand erreichbar, der es behebt?**
4. **Ist geklärt, was mit Daten geschieht, die ich dabei sehe?**

Hätte Jonas die erste Frage gestellt, wäre die Geschichte am Freitagnachmittag zu Ende gewesen.

## Die schriftliche Erlaubnis

Eine Testerlaubnis (permission to test) muss kein Vertragswerk sein. Eine Seite reicht, wenn sie die richtigen Punkte enthält. Sie schützt beide Seiten: Du weißt, was du darfst, und der Auftraggeber weiß, worauf er sich einlässt.

```text
Testerlaubnis

Auftraggeber:      [Organisation, Name, Funktion]
Durchführung:      [Name, Kontakt]

1. Umfang
   Geprüft werden:         [Adressen, Systeme, Anwendungen]
   Ausdrücklich nicht:     [Adressen, Systeme, Anwendungen]

2. Zeitraum
   Von [Datum, Uhrzeit] bis [Datum, Uhrzeit]

3. Erlaubte Methoden
   [ ] Portscan und Diensterkennung
   [ ] Suche nach bekannten Schwachstellen
   [ ] Anmeldeversuche mit folgenden Testkonten: [...]
   [ ] Ausnutzen gefundener Schwachstellen bis: [Grenze]
   Nicht erlaubt: Überlastung, Verändern oder Löschen von Daten,
   Täuschen von Beschäftigten, [...]

4. Notfall
   Ansprechperson während des Tests: [Name, Telefon]
   Der Test wird sofort beendet, wenn: [Bedingung]

5. Daten
   Gesehene personenbezogene Daten werden nicht kopiert.
   Ergebnisse werden verschlüsselt aufbewahrt bis: [Datum]

6. Ergebnis
   Bericht an: [Name] bis: [Datum]

Der Auftraggeber versichert, über die genannten Systeme verfügen
zu dürfen oder die Zustimmung der Berechtigten eingeholt zu haben.

Ort, Datum, Unterschrift Auftraggeber
Ort, Datum, Unterschrift Durchführung
```

Achte besonders auf diese Punkte:

- **Was nicht dazugehört.** Die Ausschlüsse sind genauso wichtig wie der Umfang (scope). Ein System, das niemand erwähnt, wird sonst zur Auslegungssache.
- **Die Abbruchbedingung.** „Sobald ein Dienst für mehr als eine Minute nicht antwortet“ ist prüfbar. „Bei Problemen“ ist es nicht.
- **Die Versicherung am Ende.** Sie zwingt den Auftraggeber zu überlegen, ob er wirklich zuständig ist.

Für das eigene Heimnetz brauchst du das Formular nicht. Für den ersten Test in einer Firma, in einem Verein oder an einer Hochschule solltest du es ausfüllen, auch wenn sich alle kennen. Für größere Aufträge gehört es in die Hände einer Juristin oder eines Juristen.

### Fachleute beauftragen: der IS-Penetrationstest

Manchmal prüfst du nicht selbst, sondern lässt prüfen. Das BSI hat dafür einen Praxis-Leitfaden für den **IS-Penetrationstest** (penetration test) veröffentlicht [11]. IS steht für Informationssicherheit. Er richtet sich ausdrücklich auch an Auftraggeber. Diese Punkte daraus helfen dir beim Einkauf:

| Frage | Empfehlung des BSI |
|---|---|
| Wie viel verrate ich den Prüfern? | Viel. Beim *Whitebox*-Test kennen sie Aufbau und Konfiguration. Ohne dieses Wissen übersehen sie leichter etwas, und das Risiko für Schäden steigt |
| Was steht im Vertrag? | Zeitraum, Prüfobjekt, Tiefe, Kosten, Ergebnis, eigene Pflichten, Haftung, Vertraulichkeit |
| Wen muss ich einbeziehen? | Sicherheitsbeauftragte, Betreiber wie den Hoster, bei personenbezogenen Daten den Datenschutz und gegebenenfalls den Betriebsrat |
| Was passiert mit den Daten? | Löschfrist und Nachweis der Löschung vorher festlegen |
| Was tun wir während des Tests? | Eine Ansprechperson ist erreichbar. Niemand ändert oder wartet die geprüften Systeme |
| Was bekomme ich? | Eine Zusammenfassung für die Leitung und einen technischen Teil mit Funden, Einstufung und Empfehlungen |
| Wie oft? | Alle zwei bis drei Jahre, möglichst mit wechselnden Prüfern |

Ein Penetrationstest lohnt sich erst, wenn die Grundlagen stehen. Sonst bezahlst du Fachleute dafür, dir fehlende Updates vorzulesen. Arbeite zuerst die Kapitel @nmap bis @schwachstellen ab. Der Leitfaden stammt von 2016 und verweist auf ältere Bewertungsverfahren; am Vorgehen für Auftraggeber ändert das wenig.

## Daten, die du nebenbei siehst

Wer Netzverkehr mitschneidet, sieht mehr als Technik: wer wann welche Seite aufruft, wer mit wem spricht, manchmal auch Inhalte. Zwei Regelwerke setzen hier Grenzen.

**Das Fernmeldegeheimnis** steht in § 3 des Gesetzes mit dem sperrigen Kürzel TDDDG (Telekommunikation-Digitale-Dienste-Datenschutz-Gesetz) [10]. Es verpflichtet Anbieter von Telekommunikationsdiensten. Sie dürfen sich vom Inhalt und von den Umständen der Kommunikation nur so viel Kenntnis verschaffen, wie für den Betrieb und den Schutz ihrer Technik nötig ist. Geschützt ist schon die Tatsache, dass jemand kommuniziert hat. Ob auch ein Arbeitgeber oder eine Hochschule als Anbieter gilt, ist eine Rechtsfrage, die du vorab klären lassen solltest.

**Der Datenschutz** gilt, sobald sich Daten einer Person zuordnen lassen. Bei IP-Adressen im Firmennetz ist das meist der Fall. Du brauchst dann einen Zweck, eine Rechtsgrundlage und eine Löschfrist. In Betrieben und Behörden redet häufig auch die Personalvertretung mit. Wie du damit arbeitest, zeigt Kapitel @datenschutz.

Für die Praxis helfen vier Gewohnheiten:

- Schneide nur mit, was du zur Klärung einer bestimmten Frage brauchst.
- Speichere lieber Kopfdaten als Inhalte.
- Lösche den Mitschnitt, wenn die Frage geklärt ist.
- Schreibe auf, wann du warum mitgeschnitten hast.

Im Labor hast du dieses Problem nicht. Dort gibt es nur erfundene Personen und Testdaten. Halte es so: Echte Daten haben im Labor nichts verloren, auch nicht „nur kurz zum Testen“.

### Wenn du zufällig eine Lücke findest

Früher oder später fällt dir auch ohne Test etwas auf: ein offener Ordner, eine Fehlermeldung mit fremden Daten. Dann gilt:

1. **Aufhören.** Klicke nicht weiter, um zu sehen, wie schlimm es ist.
2. **Nichts mitnehmen.** Speichere keine fremden Daten, auch nicht als Beweis.
3. **Notieren,** was du wann gesehen hast und wie es dazu kam.
4. **Melden,** und zwar an den Betreiber. Reagiert er nicht oder bist du unsicher, wie das aufgenommen wird, wende dich an das BSI. Es nimmt Schwachstellen über ein Online-Formular entgegen, auf Wunsch anonym, und gibt sie an die Verantwortlichen weiter [13]. Ohne Kontaktdaten kann es allerdings nicht nachfragen.

Jonas wäre nach Schritt 1 fein heraus gewesen. Kritisch wurde es erst mit der Anmeldung.

## Das Labor: Plan

Ein eigenes, vom übrigen Netz getrenntes Labor (isolated lab) löst alle bisherigen Fragen auf einmal. Die Systeme gehören dir, niemand sonst nutzt sie, und wenn etwas kaputtgeht, setzt du es in einer Minute zurück. Damit das stimmt, muss es zwei Bedingungen erfüllen: Es darf dein echtes Netz nicht erreichen, und es muss sich zurücksetzen lassen.

Unser Labor bildet das Planungsbüro im Kleinen nach. Es hat drei Netze und vier Maschinen:

![Labornetz mit der Firewall fw und drei Netzen, getrennt vom Produktivnetz](../images/labornetz.svg)

*Abbildung: Das Labor. Zwischen den Laborbrücken und dem Produktivnetz gibt es keine Verbindung.*

| Maschine | System | Netz | Adresse | Aufgabe |
|---|---|---|---|---|
| `fw` | OpenBSD 8.0 | alle drei | jeweils `.1` | Firewall, ab Kapitel @pf-einrichten im Einsatz |
| `admin` | Debian 13 | LAN (local area network), `10.10.10.0/24` | `10.10.10.10` | Dein Arbeitsplatz mit den Werkzeugen |
| `gast` | Debian 13 | Gastnetz, `10.10.20.0/24` | `10.10.20.10` | Spielt den Besucher |
| `web` | Debian 13 mit Podman | DMZ, `10.10.30.0/24` | `10.10.30.10` | Betreibt verwundbare Übungsanwendungen |

Die DMZ ist ein eigenes Netz für Dienste, die von außen erreichbar sein sollen. Warum man sie abtrennt, erklärt Kapitel @firewalls-planen.

**Was du an Hardware brauchst:** Für diese vier Maschinen sind etwa 8 GB freier Arbeitsspeicher und 80 GB Plattenplatz ein brauchbarer Richtwert. Ab Kapitel @ueberwachen kommen eine Sammelstelle für Protokolle und ein Arbeitsplatz mit Browser hinzu. Plane dafür weitere 4 GB Arbeitsspeicher ein. Ein ausgemusterter Bürorechner mit 16 GB reicht für den Anfang.

**Was nicht ins virtuelle Labor passt:** macOS läuft auf einem echten Mac, und das WLAN aus Kapitel @wlan braucht echte Funkhardware. Eine Windows-Maschine kannst du für Kapitel @host-firewalls ergänzen, notwendig ist sie nicht.

### Virtuelle Maschine oder Container?

Wir verwenden beides, aber für verschiedene Aufgaben. Der Unterschied ist für die Sicherheit wichtig.

![Vergleich: Virtuelle Maschinen haben je einen eigenen Kernel, Container teilen sich einen](../images/vm-und-container.svg)

*Abbildung: Eine virtuelle Maschine bringt ihren eigenen Kernel mit, Container teilen sich den Kernel ihres Hosts.*

- Eine **virtuelle Maschine** (virtual machine) verhält sich wie ein eigener Computer mit eigenem Betriebssystemkern. Ein **Hypervisor** teilt ihr Rechenzeit und Speicher zu. Bricht jemand in die Maschine ein, muss er noch den Hypervisor überwinden, um weiterzukommen.
- Ein **Container** (container) ist ein abgegrenzter Bereich innerhalb eines laufenden Systems. Er startet in Sekunden und braucht wenig Platz. Dafür teilen sich alle Container den Kernel ihres Hosts. Eine Lücke in diesem Kernel betrifft alle.

Daraus folgen zwei Regeln für unser Labor:

1. **OpenBSD läuft immer als virtuelle Maschine.** Ein Linux-Container kann keinen OpenBSD-Kernel enthalten, und genau um den geht es bei pf.
2. **Verwundbare Anwendungen laufen als Container, aber in der Maschine `web`,** niemals direkt auf dem Proxmox-Host. So steht zwischen einer absichtlich unsicheren Anwendung und deinem Server immer noch eine virtuelle Maschine.

## Das Labor: Aufbau

Alle Befehle in den Schritten 1 und 2 führst du auf dem Proxmox-Host als `root` aus. Fast alles geht auch über die Weboberfläche. Die Kommandozeile hat aber einen Vorteil: Du kannst die Befehle aufheben und das Labor jederzeit neu bauen.

### Schritt 1: Drei Netze ohne Ausgang

Proxmox verbindet virtuelle Maschinen über **Brücken** (bridges). Eine Brücke arbeitet wie ein Netzwerk-Switch. Bei der Installation legt Proxmox die Brücke `vmbr0` an, die mit deiner echten Netzwerkkarte verbunden ist. Wir fügen drei Brücken hinzu, die mit *keiner* Karte verbunden sind. Diese fehlende Verbindung ist die Grenze unseres Labors.

Sichere zuerst die bestehende Konfiguration:

```console
# cp /etc/network/interfaces /root/interfaces.vor-labor
```

Hänge dann diese Zeilen an `/etc/network/interfaces` an. Ändere nichts am Abschnitt für `vmbr0`, sonst sperrst du dich womöglich aus.

```text
auto vmbr10
iface vmbr10 inet manual
        bridge-ports none
        bridge-stp off
        bridge-fd 0
        post-up sysctl -w net.ipv6.conf.vmbr10.disable_ipv6=1
# Labor: LAN

auto vmbr20
iface vmbr20 inet manual
        bridge-ports none
        bridge-stp off
        bridge-fd 0
        post-up sysctl -w net.ipv6.conf.vmbr20.disable_ipv6=1
# Labor: Gastnetz

auto vmbr30
iface vmbr30 inet manual
        bridge-ports none
        bridge-stp off
        bridge-fd 0
        post-up sysctl -w net.ipv6.conf.vmbr30.disable_ipv6=1
# Labor: DMZ
```

Zwei Einzelheiten machen den Unterschied zwischen „sieht getrennt aus“ und „ist getrennt“:

- `bridge-ports none` lässt die Brücke ohne Netzwerkkarte.
- Die Zeile mit `post-up` schaltet IPv6 für den Host auf dieser Brücke ab. Linux vergibt sonst von selbst eine lokale IPv6-Adresse, und über sie könnten die Labormaschinen den Proxmox-Host erreichen, obwohl nirgends eine Adresse eingetragen ist.

Übernimm die Änderung und prüfe das Ergebnis:

```console
# ifreload -a
# ip -br addr show dev vmbr10
```

Die Ausgabe darf hinter dem Zustand der Brücke **keine** Adresse zeigen. Wiederhole den zweiten Befehl für `vmbr20` und `vmbr30`.

### Schritt 2: Die Firewall mit OpenBSD

Lade das Installationsabbild und die Prüfsummen in das Verzeichnis, in dem Proxmox Abbilder erwartet, und prüfe die Datei:

```console
# cd /var/lib/vz/template/iso
# wget https://cdn.openbsd.org/pub/OpenBSD/8.0/amd64/install80.iso
# wget https://cdn.openbsd.org/pub/OpenBSD/8.0/amd64/SHA256
# sha256sum -c --ignore-missing SHA256
install80.iso: OK
```

Steht dort nicht `OK`, lösche die Datei und lade sie neu. Die Prüfsumme erkennt Übertragungsfehler. Gegen eine Manipulation auf dem Server hilft sie nicht, denn ein Angreifer könnte beide Dateien austauschen. Dafür gibt es bei OpenBSD digitale Signaturen, die mit dem Programm `signify` geprüft werden. Wie das funktioniert, zeigt Kapitel @kryptografie.

Lege die Maschine an. Der Name des Speichers, hier `local-lvm`, kann bei dir anders lauten.

```console
# qm create 201 --name fw --ostype other --memory 1024 --cores 1 \
    --scsihw virtio-scsi-pci --scsi0 local-lvm:32 \
    --ide2 local:iso/install80.iso,media=cdrom \
    --net0 virtio,bridge=vmbr10 \
    --net1 virtio,bridge=vmbr20 \
    --net2 virtio,bridge=vmbr30 \
    --boot 'order=scsi0;ide2'
# qm start 201
```

Nimm die Platte nicht kleiner. OpenBSD teilt sie selbst in viele Bereiche auf, und bei 16 GB wird der Bereich `/usr` schon während der Installation voll. Auf Speicher vom Typ LVM-thin belegt die Maschine trotzdem nur den Platz, den sie wirklich beschreibt.

Öffne in der Weboberfläche die Konsole der Maschine und wähle `I` für die Installation. Das Installationsprogramm stellt Fragen und schlägt sinnvolle Antworten vor. Von den Vorschlägen weichst du nur hier ab:

| Frage | Antwort |
|---|---|
| Hostname | `fw` |
| Netzwerkkarte `vio0` | `10.10.10.1`, Netzmaske `255.255.255.0` |
| Netzwerkkarte `vio1` | `10.10.20.1`, Netzmaske `255.255.255.0` |
| Netzwerkkarte `vio2` | `10.10.30.1`, Netzmaske `255.255.255.0` |
| IPv6-Adresse, bei jeder der drei Karten | `none` statt `autoconf` |
| Standardroute | `none` |
| Benutzer anlegen | ja, einen eigenen Benutzer |
| Quelle der Dateien | `cd0` statt `http`, das Abbild enthält alles Nötige |
| Ohne Prüfung fortfahren (`SHA256.sig` fehlt) | `yes`, du hast das Abbild vorher selbst geprüft |
| Zeitzone | `Europe/Berlin` oder deine eigene |

Dass keine Internetverbindung besteht, stört nicht. Starte nach der Installation neu und melde dich an. Die Adressen stehen in drei kleinen Dateien, die du dir ansehen solltest, weil du ihnen in Kapitel @pf-einrichten wieder begegnest:

```console
# cat /etc/hostname.vio0
inet 10.10.10.1 0xffffff00
```

Das Installationsprogramm schreibt die Netzmaske in hexadezimaler Form. `0xffffff00` bedeutet dasselbe wie `255.255.255.0`, und beide Schreibweisen gelten.

`fw` leitet noch nichts weiter. Das ist die Voreinstellung von OpenBSD und für dieses Kapitel genau richtig.

### Schritt 3: Eine Vorlage für die Debian-Maschinen

Die drei Debian-Maschinen unterscheiden sich kaum. Installiere deshalb eine Vorlage und kopiere sie. Für die Installation braucht die Vorlage Internet, sie hängt also vorübergehend an `vmbr0`. Das ist unbedenklich, denn noch ist nichts Verwundbares darauf.

Lade das Abbild von der Debian-Website, prüfe es wie oben und passe den Dateinamen an:

```console
# qm create 900 --name debian-vorlage --ostype l26 --memory 2048 --cores 2 \
    --scsihw virtio-scsi-pci --scsi0 local-lvm:20 \
    --ide2 local:iso/debian-13-amd64-netinst.iso,media=cdrom \
    --net0 virtio,bridge=vmbr0 \
    --boot 'order=scsi0;ide2'
# qm start 900
```

Wähle bei der Installation nur „SSH-Server“ und „Standard-Systemwerkzeuge“, keine grafische Oberfläche. Installiere danach in der Vorlage die Programme für die nächsten Kapitel:

```console
# apt update && apt full-upgrade
# apt install nmap ndiff tcpdump tshark podman curl netcat-openbsd openssl \
    gnupg signify-openbsd git wireguard-tools rsync rsyslog \
    sudo lynis
```

Das sind mehr Programme, als du in diesem Kapitel brauchst. Die Labormaschinen haben später kein Internet, deshalb kommt alles in die Vorlage, was spätere Kapitel auf ihnen benutzen.

Die Frage, ob auch normale Benutzer Pakete mitschneiden dürfen, beantwortest du mit „Nein“.

Lade die Übungsanwendung OWASP Juice Shop schon jetzt herunter, solange die Vorlage Internet hat. Dieser Befehl läuft als **normaler Benutzer**, nicht als `root`:

```console
$ podman pull docker.io/bkimminich/juice-shop
```

Podman kann Container ohne Administratorrechte betreiben. Bricht jemand aus dem Container aus, besitzt er dann nur die Rechte dieses Benutzers. Nutze diese Möglichkeit immer, wenn nichts dagegenspricht.

Fahre die Vorlage herunter und erzeuge drei vollständige Kopien, die direkt ins Labor kommen:

```console
# qm shutdown 900
# qm clone 900 211 --name admin --full
# qm clone 900 221 --name gast  --full
# qm clone 900 231 --name web   --full
# qm set 211 --net0 virtio,bridge=vmbr10
# qm set 221 --net0 virtio,bridge=vmbr20
# qm set 231 --net0 virtio,bridge=vmbr30
```

### Schritt 4: Adressen vergeben

Starte die drei Maschinen und trage in jeder die feste Adresse ein. Auf `admin` sieht der Abschnitt in `/etc/network/interfaces` so aus:

```text
auto ens18
iface ens18 inet static
        address 10.10.10.10/24
        gateway 10.10.10.1
```

Heißt die Netzwerkkarte bei dir anders, zeigt `ip -br link` den richtigen Namen. Für `gast` verwendest du `10.10.20.10/24` mit dem Gateway `10.10.20.1`, also `fw` als Weg in andere Netze, für `web` `10.10.30.10/24` mit `10.10.30.1`.

Kopien haben einen Haken: Alle drei besitzen denselben Namen und dieselben SSH-Schlüssel. Ein Angreifer mit dem Schlüssel einer Maschine könnte sich so als jede andere ausgeben. Behebe das auf jeder Kopie, hier am Beispiel `admin`:

```console
# hostnamectl set-hostname admin
# rm /etc/ssh/ssh_host_*
# dpkg-reconfigure openssh-server
# reboot
```

Ändere den alten Namen auch in `/etc/hosts`.

### Schritt 5: Die verwundbare Anwendung starten

Melde dich auf `web` als normaler Benutzer an und starte den Container:

```console
$ podman run -d --name juice -p 10.10.30.10:3000:3000 docker.io/bkimminich/juice-shop
$ podman ps
```

Prüfe auf derselben Maschine, ob die Anwendung antwortet:

```console
$ curl -sI http://10.10.30.10:3000 | head -1
HTTP/1.1 200 OK
```

Nach einem Neustart von `web` startest du sie mit `podman start juice` wieder. Mehr machen wir damit vorerst nicht. In Kapitel @owasp wird sie zur Hauptperson.

### Schritt 6: Der Weg zurück

Bevor du etwas ausprobierst, legst du einen **Sicherungspunkt** (snapshot) an. Er hält den Zustand einer Maschine fest. Fahre dafür alle vier Maschinen herunter und führe auf dem Proxmox-Host aus:

```console
# for vm in 201 211 221 231; do qm snapshot $vm sauber --description "Grundzustand Kapitel @recht-und-labor"; done
# qm listsnapshot 231
```

Zurück geht es so:

```console
# qm rollback 231 sauber
```

Alles, was seit dem Sicherungspunkt geschah, ist danach verschwunden. Zwei Hinweise dazu: Nicht jeder Speichertyp von Proxmox beherrscht Sicherungspunkte. Meldet der Befehl einen Fehler, liegt es vermutlich daran. Geeignet sind LVM-thin, ZFS, BTRFS und Ceph RBD. Auf Verzeichnissen, NFS und CIFS geht es nur, wenn die Festplatte der Maschine im Format `qcow2` vorliegt. Gewöhnliches LVM kann es erst seit Proxmox VE 9 und nur mit der Einstellung für verkettete Sicherungspunkte (volume chain) [14]. Und ein Sicherungspunkt ist **keine Datensicherung**. Er liegt auf derselben Platte und geht mit ihr verloren.

### Ab Kapitel @zentrale-anmeldung: ein Arbeitsplatz mit Browser

Alle Maschinen haben bisher nur eine Textkonsole. Für die Übungen in den Kapiteln @ueberwachen und @owasp brauchst du einen Browser *im* Labor, denn dein eigener Rechner hat dorthin absichtlich keinen Weg. In Kapitel @zentrale-anmeldung spielt dieselbe Maschine einen Arbeitsplatz. Richte dafür eine fünfte Maschine ein, `buero` mit der Adresse `10.10.10.30` im LAN. Du kannst diesen Schritt überspringen, bis es so weit ist.

Die Kopie bleibt zunächst an `vmbr0`, weil sie Programme laden muss. Starte auf ihr nie die Übungsanwendung:

```console
# qm clone 900 212 --name buero --full
# qm start 212
```

Melde dich in der Konsole an und installiere eine schlanke Oberfläche mit Firefox. Das belegt etwa 1,6 GB:

```console
# apt update && apt install xfce4 lightdm firefox-esr
# poweroff
```

Danach zieht die Maschine ins Labor um:

```console
# qm set 212 --net0 virtio,bridge=vmbr10
# qm start 212
```

Adresse, Name und SSH-Schlüssel änderst du wie in Schritt 4. Bediene die Maschine über die Konsole der Proxmox-Weboberfläche. Dort erscheint nach dem nächsten Start eine grafische Anmeldung. Firefox beschwert sich beim ersten Öffnen, dass er seine Startseite nicht erreicht. Das ist richtig so: Das Labor hat kein Internet.

Nimm `212` ab jetzt in die Schleifen für Sicherungspunkte und für die Prüfung in Abschnitt @die-trennung-nachweisen auf.

## Die Trennung nachweisen

In Kapitel @sicherheit-als-prozess hieß es: Eine Maßnahme ohne Nachweis ist eine Hoffnung. Jetzt ist Gelegenheit, das ernst zu nehmen. Die Behauptung lautet: „Das Labor erreicht mein echtes Netz nicht.“

Der Befehl `ping` schickt einem Rechner eine Anfrage und wartet auf Antwort. Ein ausbleibendes Echo allein beweist aber wenig. Vielleicht ist die Netzwerkkarte falsch eingerichtet, und `ping` würde *überhaupt nichts* erreichen. Zu jedem Test, der scheitern soll, gehört deshalb eine **Gegenprobe**, die gelingen muss.

Führe auf `admin` diese drei Tests aus. Ersetze `192.168.1.1` durch die Adresse deines echten Routers.

| Nr. | Befehl auf `admin` | Erwartung | Bedeutung |
|---|---|---|---|
| 1 | `ping -c 3 10.10.10.1` | Antwort | Gegenprobe: Die Netzwerkkarte funktioniert |
| 2 | `ping -c 3 192.168.1.1` | keine Antwort | Das Produktivnetz ist nicht erreichbar |
| 3 | `ping -c 3 10.10.20.10` | keine Antwort | `fw` leitet noch nicht zwischen den Netzen weiter |

Wiederhole die Tests 1 und 2 auf `gast` und `web` mit deren jeweiligem Gateway.

Prüfe die Grenze zusätzlich von der anderen Seite. Auf dem Proxmox-Host darf keine Labormaschine mehr an `vmbr0` hängen:

```console
# for vm in 201 211 221 231; do qm config $vm | grep '^net'; done
```

In der Ausgabe dürfen nur `vmbr10`, `vmbr20` und `vmbr30` vorkommen.

### Wenn etwas nicht stimmt

| Beobachtung | Wahrscheinliche Ursache |
|---|---|
| Schon Test 1 scheitert | Falsche Adresse, falscher Kartenname oder Brücken vertauscht |
| Test 2 gelingt | Die Maschine hängt noch an `vmbr0`. Sofort herunterfahren und Netz umstellen |
| Test 3 gelingt | Auf `fw` ist die Weiterleitung schon eingeschaltet |
| `ip` zeigt eine Adresse auf `vmbr10` | Die Zeile `post-up` fehlt oder wurde nicht übernommen |

### Laborregeln

Die Trennung hält nur, solange du sie nicht selbst aufhebst. Diese fünf Regeln gelten für den Rest des Buchs:

1. Keine Maschine mit einer verwundbaren Anwendung kommt je an `vmbr0`. Brauchst du Updates, setze sie auf „sauber“ zurück und spiele die Updates in der Vorlage ein.
2. Keine echten Daten und keine echten Passwörter im Labor.
3. Keine gemeinsamen Ordner und keine Zwischenablage zwischen Labor und Arbeitsplatz.
4. Vor jeder Übung ein Sicherungspunkt. Ist etwas schiefgegangen oder hast du etwas absichtlich beschädigt, gehst du dorthin zurück. Was spätere Kapitel brauchen, etwa das Regelwerk aus Kapitel @pf-einrichten, behältst du und hältst es mit einem neuen Sicherungspunkt fest.
5. Angriffsübungen nur gegen die Adressen `10.10.10.0/24`, `10.10.20.0/24` und `10.10.30.0/24`. Später kommen zwei Laborbereiche hinzu: `10.10.40.0/24` für das VPN (Kapitel @vpn) und `10.20.0.0/16` für das Hochschulnetz (Kapitel @hochschulnetz). Sieh dir die Adresse vor dem Drücken der Eingabetaste ein zweites Mal an.

## Übung: Labor und Erlaubnis

**Ziel:** ein nachweislich getrenntes Labor und eine ausgefüllte Testerlaubnis.

**Teil A: Labor (etwa 2 bis 3 Stunden).** Baue das Labor nach Abschnitt @das-labor-aufbau auf. Führe die Tests aus Abschnitt @die-trennung-nachweisen durch und halte Befehl, Erwartung und Ergebnis in einer Tabelle fest. Diese Tabelle ist dein Nachweis.

**Teil B: Der Rückweg (10 Minuten).** Lösche auf `web` absichtlich etwas Wichtiges, zum Beispiel mit `rm -r /etc/ssh`. Überzeuge dich vorher, dass du wirklich auf `web` bist. Setze die Maschine auf „sauber“ zurück und prüfe, dass alles wieder da ist. Wer das einmal geübt hat, experimentiert danach mutiger.

**Teil C: Erlaubnis (20 Minuten).** Fülle die Vorlage aus Abschnitt @die-schriftliche-erlaubnis für einen gedachten Auftrag aus: Du sollst den Webserver des Planungsbüros prüfen, der bei einem Hoster steht. Wer muss alles zustimmen?

**Teil D: Entscheiden (10 Minuten).** Darfst du das? Begründe mit den vier Fragen aus Abschnitt @wer-darf-überhaupt-erlauben.

1. Du scannst den Router, den dein Internetanbieter dir gestellt hat, von deinem Heimnetz aus.
2. Dein Sportverein bittet dich mündlich, „mal zu schauen, ob die Website sicher ist“.
3. Im Hotel-WLAN willst du nmap ausprobieren, nur zum Üben.
4. Ein Kommilitone gibt dir sein Passwort, damit du sein Hochschulkonto testen kannst.

<details>
<summary>Lösungshinweise</summary>

**Teil C:** Das Büro als Auftraggeber und der Hoster nach seinen Nutzungsbedingungen. Wird die Website von einer Agentur gepflegt, sollte auch sie Bescheid wissen, damit sie den Test nicht für einen Angriff hält.

**Teil D:**

1. Das Gerät steht in deinem Netz, gehört aber vielleicht dem Anbieter. Ein Blick in den Vertrag klärt es. Die übrigen Geräte im Heimnetz darfst du prüfen, wenn sie dir gehören oder die Mitbewohner zustimmen.
2. Noch nicht. Die Erlaubnis ist mündlich, der Umfang unklar, und der Hoster wurde nicht gefragt. Außerdem ist offen, ob die bittende Person für den Verein entscheiden darf.
3. Nein. Weder das Netz noch die Geräte darin gehören dir. Zum Üben ist das Labor da.
4. Nein. Das Konto gehört zwar ihm, das System aber der Hochschule. Die Weitergabe von Passwörtern untersagen Hochschulen in der Regel ohnehin.

</details>

### So prüfst du deine Lösung

- Jeder Test in der Tabelle hat eine Gegenprobe.
- `qm config` zeigt für keine Labormaschine `vmbr0`.
- Der Sicherungspunkt „sauber“ existiert für alle vier Maschinen, und du hast mindestens einen davon erfolgreich benutzt.
- In der Testerlaubnis steht auch, was *nicht* geprüft wird und wann der Test abgebrochen wird.

## Zusammenfassung

- Dieselbe Handlung ist mit Erlaubnis eine Prüfung und ohne Erlaubnis womöglich eine Straftat.
- Prüfwerkzeuge sind nicht deshalb verboten, weil man sie missbrauchen kann.
- Gute Absichten schützen bisher nicht zuverlässig vor Strafe.
- Erlauben kann nur, wer über das System verfügen darf. Das ist nicht immer die Person, die fragt.
- Virtuelle Maschinen trennen stärker als Container. Verwundbare Container gehören deshalb in eine eigene virtuelle Maschine.
- Ein Labor braucht eine nachgewiesene Grenze und einen Weg zurück.
- Zu jedem Test, der scheitern soll, gehört eine Gegenprobe, die gelingen muss.

### Kontrollfragen

1. Warum genügt es nicht, dass `ping` ins Produktivnetz keine Antwort bekommt?
2. Weshalb läuft die Übungsanwendung nicht direkt auf dem Proxmox-Host, obwohl das einfacher wäre?
3. Ein Prüfprogramm ist auch bei Kriminellen beliebt. Ist sein Besitz deshalb strafbar?
4. Warum ist ein Sicherungspunkt keine Datensicherung?

<details>
<summary>Antworten</summary>

1. Auch eine falsch eingerichtete Netzwerkkarte würde keine Antwort erhalten. Erst die Gegenprobe zeigt, dass die Maschine grundsätzlich senden und empfangen kann.
2. Container teilen sich den Kernel ihres Hosts. Ein Ausbruch aus dem Container träfe dann direkt den Server mit allen anderen Maschinen.
3. Nein. Nach der Entscheidung des Bundesverfassungsgerichts von 2009 reicht die Eignung nicht aus. Entscheidend ist, ob das Programm mit der Absicht entwickelt oder verändert wurde, solche Taten zu begehen, und ob sich diese Absicht nach außen gezeigt hat.
4. Er liegt auf demselben Speicher wie die Maschine. Fällt dieser aus, ist beides verloren.

</details>

### Neue Begriffe

Testerlaubnis, Testumfang, Isoliertes Labor, Virtuelle Maschine, Sicherungspunkt, Hypervisor, Container, IS-Penetrationstest. Kurze Erklärungen stehen im Glossar (Kapitel @glossar).

### Ausblick

Dein Labor steht, und Fehler kosten dort nichts. Bevor die Technik beginnt, fehlt noch ein Blick auf die Menschen, deren Daten durch dein Netz laufen. Kapitel @datenschutz zeigt, was der Datenschutz von dir verlangt und warum er oft dasselbe will wie die IT-Sicherheit, aber nicht immer.

## Quellen {-}

1. § 202a StGB, <https://www.gesetze-im-internet.de/stgb/__202a.html>
2. § 202b StGB, <https://www.gesetze-im-internet.de/stgb/__202b.html>
3. § 202c StGB, <https://www.gesetze-im-internet.de/stgb/__202c.html>
4. § 303a StGB, <https://www.gesetze-im-internet.de/stgb/__303a.html>
5. § 303b StGB, <https://www.gesetze-im-internet.de/stgb/__303b.html>
6. Bundesverfassungsgericht, Beschluss vom 18. Mai 2009, 2 BvR 2233/07 u. a., Pressemitteilung Nr. 67/2009, <https://www.bundesverfassungsgericht.de/SharedDocs/Pressemitteilungen/DE/2009/bvg09-067.html>
7. Bundesministerium der Justiz: Referentenentwurf zur Modernisierung des Computerstrafrechts, November 2024, Informationspapier auf <https://www.bmjv.de>
8. Gesellschaft für Informatik: Policy Brief zur Reform des Computerstrafrechts, 14. Oktober 2026, <https://gi.de/meldung/policy-brief-reform-des-computerstrafrechts>
9. Nmap Network Scanning, Abschnitt „Legal Issues“, <https://nmap.org/book/legal-issues.html>
10. § 3 TDDDG, <https://www.gesetze-im-internet.de/ttdsg/__3.html>
11. BSI: Ein Praxis-Leitfaden für IS-Penetrationstests, Version 1.2, November 2016, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Sicherheitsberatung/Pentest_Webcheck/Leitfaden_Penetrationstest.pdf>
12. DFN-Verein: Benutzungsordnung DFNInternet, Abschnitt 3.1, <https://www.dfn.de/dienste/network-and-communication-services/dfninternet/benutzungsordnung-dfninternet>
13. BSI: Schwachstelle melden, <https://www.bsi.bund.de/Schwachstellenmeldung>; Rechtsgrundlage ist § 5 BSIG, <https://www.gesetze-im-internet.de/bsig_2025/__5.html>
14. Proxmox VE Storage, Tabelle „Available storage types“, <https://pve.proxmox.com/pve-docs/chapter-pvesm.html>

Technische Grundlagen: Proxmox VE Administration Guide, <https://pve.proxmox.com/pve-docs/>; OpenBSD FAQ, Teil 4 (Installation) und Teil 6 (Netzwerk), <https://www.openbsd.org/faq/>; Podman-Dokumentation, <https://docs.podman.io>; OWASP Juice Shop, <https://hub.docker.com/r/bkimminich/juice-shop>.
