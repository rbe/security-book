# Das Labor

**Lernziel:** Nach diesem Kapitel besitzt du ein abgeschottetes Labor, in dem du alles aus diesem Buch ausprobieren darfst, und kannst beweisen, dass es dein echtes Netz nicht erreicht.

**Voraussetzungen:** Kapitel @permission. Du brauchst einen Rechner, auf dem Proxmox VE bereits läuft, und Zugang zu dessen Kommandozeile. Adressen, Netze und Ports erklärt Kapitel @network-and-command-line.

> **Zum Stand:** Die Befehle wurden mit Proxmox VE 9.3, OpenBSD 8.0 und Debian 13 ausgeführt, allerdings in virtuellen Maschinen und nicht auf einem eigenen Server. Der Arbeitsplatz mit Browser wurde ohne Proxmox ausprobiert, mit Debian 13, 2 GB Arbeitsspeicher und der Firewall aus Kapitel @setting-up-pf davor. OpenBSD und Debian wurden dabei neben Proxmox installiert und dann übernommen, die Trennung mit Ersatzgeräten an den Brücken gemessen. Die Bedienung der Weboberfläche wurde nicht geprüft.

## Nur schnell in der Mittagspause {#just-quickly-over-lunch}

Jonas hat gelesen, dass das Netzlaufwerk im Büro noch ein uraltes Protokoll anbietet, das man besser abschaltet. Um zehn nach zwölf sind alle beim Essen. Er schaltet es ab, spielt gleich noch die fälligen Updates ein und startet den Server neu, wenn er schon einmal dabei ist.

Um halb eins legt der Scanner keine Dateien mehr ab. Um eins kommen die ersten Kollegen zurück und finden ihre Projekte nicht. Jonas schaltet das alte Protokoll wieder ein. Der Scanner läuft, die Projekte bleiben verschwunden. War es also das Update? Oder der Neustart? Er hat drei Dinge auf einmal geändert, und einen Weg zurück hat er nicht. Um vier ruft er den Dienstleister an.

Die Idee war gut, und die Erlaubnis hatte er auch. Gefehlt haben zwei Dinge: ein Ort, an dem ein Fehler niemanden stört, und ein Knopf für „noch mal von vorn“. In diesem Kapitel baust du beides.

## Der Plan {#the-lab-plan}

Ein eigenes, vom übrigen Netz getrenntes Labor (isolated lab) erspart dir auch die vier Fragen aus Kapitel @permission. Die Systeme gehören dir, niemand sonst nutzt sie, und wenn etwas kaputtgeht, setzt du es in einer Minute zurück. Damit das stimmt, muss es zwei Bedingungen erfüllen: Es darf dein echtes Netz nicht erreichen, und es muss sich zurücksetzen lassen.

Unser Labor bildet das Planungsbüro im Kleinen nach. Es hat drei Netze und vier Maschinen:

![Labornetz mit der Firewall fw und drei Netzen, getrennt vom Produktivnetz](../images/lab-network.de.svg)

*Abbildung: Das Labor. Zwischen den Laborbrücken und dem Produktivnetz gibt es keine Verbindung.*

| Maschine | System | Netz | Adresse | Aufgabe |
|---|---|---|---|---|
| `fw` | OpenBSD 8.0 | alle drei | jeweils `.1` | Firewall, ab Kapitel @setting-up-pf im Einsatz |
| `admin` | Debian 13 | LAN (local area network), `10.10.10.0/24` | `10.10.10.10` | Dein Arbeitsplatz mit den Werkzeugen |
| `guest` | Debian 13 | Gastnetz, `10.10.20.0/24` | `10.10.20.10` | Spielt den Besucher |
| `web` | Debian 13 mit Podman | DMZ, `10.10.30.0/24` | `10.10.30.10` | Betreibt verwundbare Übungsanwendungen |

Die DMZ ist ein eigenes Netz für Dienste, die von außen erreichbar sein sollen. Warum man sie abtrennt, erklärt Kapitel @planning-firewalls.

**Was du an Hardware brauchst:** Für diese vier Maschinen sind etwa 8 GB freier Arbeitsspeicher und 80 GB Plattenplatz ein brauchbarer Richtwert. Ab Kapitel @monitoring kommen eine Sammelstelle für Protokolle und ein Arbeitsplatz mit Browser hinzu. Plane dafür weitere 4 GB Arbeitsspeicher ein. Ein ausgemusterter Bürorechner mit 16 GB reicht für den Anfang.

**Was nicht ins virtuelle Labor passt:** macOS läuft auf einem echten Mac, und das WLAN aus Kapitel @wifi braucht echte Funkhardware. Eine Windows-Maschine kannst du für Kapitel @host-firewalls ergänzen, notwendig ist sie nicht.

### Virtuelle Maschine oder Container?

Wir verwenden beides, aber für verschiedene Aufgaben. Der Unterschied ist für die Sicherheit wichtig.

![Vergleich: Virtuelle Maschinen haben je einen eigenen Kernel, Container teilen sich einen](../images/vm-and-container.de.svg)

*Abbildung: Eine virtuelle Maschine bringt ihren eigenen Kernel mit, Container teilen sich den Kernel ihres Hosts.*

- Eine **virtuelle Maschine** (virtual machine) verhält sich wie ein eigener Computer mit eigenem Betriebssystemkern. Ein **Hypervisor** teilt ihr Rechenzeit und Speicher zu. Bricht jemand in die Maschine ein, muss er noch den Hypervisor überwinden, um weiterzukommen.
- Ein **Container** (container) ist ein abgegrenzter Bereich innerhalb eines laufenden Systems. Er startet in Sekunden und braucht wenig Platz. Dafür teilen sich alle Container den Kernel ihres Hosts. Eine Lücke in diesem Kernel betrifft alle.

Daraus folgen zwei Regeln für unser Labor:

1. **OpenBSD läuft immer als virtuelle Maschine.** Ein Linux-Container kann keinen OpenBSD-Kernel enthalten, und genau um den geht es bei pf.
2. **Verwundbare Anwendungen laufen als Container, aber in der Maschine `web`,** niemals direkt auf dem Proxmox-Host. So steht zwischen einer absichtlich unsicheren Anwendung und deinem Server immer noch eine virtuelle Maschine.

## Der Aufbau {#building-the-lab}

Alle Befehle in den Schritten 1 und 2 führst du auf dem Proxmox-Host als `root` aus. Fast alles geht auch über die Weboberfläche. Die Kommandozeile hat aber einen Vorteil: Du kannst die Befehle aufheben und das Labor jederzeit neu bauen.

### Schritt 1: Drei Netze ohne Ausgang

Proxmox verbindet virtuelle Maschinen über **Brücken** (bridges). Eine Brücke arbeitet wie ein Netzwerk-Switch. Bei der Installation legt Proxmox die Brücke `vmbr0` an, die mit deiner echten Netzwerkkarte verbunden ist. Wir fügen drei Brücken hinzu, die mit *keiner* Karte verbunden sind. Diese fehlende Verbindung ist die Grenze unseres Labors.

Sichere zuerst die bestehende Konfiguration:

```console {on="Proxmox VE"}
# cp /etc/network/interfaces /root/interfaces.before-lab
```

Hänge dann diese Zeilen an `/etc/network/interfaces` an. Ändere nichts am Abschnitt für `vmbr0`, sonst sperrst du dich womöglich aus.

```text {on="Proxmox VE"}
auto vmbr10
iface vmbr10 inet manual
        bridge-ports none
        bridge-stp off
        bridge-fd 0
        post-up sysctl -w net.ipv6.conf.vmbr10.disable_ipv6=1
# Lab: LAN
```

Die beiden anderen Netze unterscheiden sich nur in der Nummer:

```text {on="Proxmox VE"}
auto vmbr20
iface vmbr20 inet manual
        bridge-ports none
        bridge-stp off
        bridge-fd 0
        post-up sysctl -w net.ipv6.conf.vmbr20.disable_ipv6=1
# Lab: guest network

auto vmbr30
iface vmbr30 inet manual
        bridge-ports none
        bridge-stp off
        bridge-fd 0
        post-up sysctl -w net.ipv6.conf.vmbr30.disable_ipv6=1
# Lab: DMZ
```

Zwei Einzelheiten machen den Unterschied zwischen „sieht getrennt aus“ und „ist getrennt“:

- `bridge-ports none` lässt die Brücke ohne Netzwerkkarte.
- Die Zeile mit `post-up` schaltet IPv6 für den Host auf dieser Brücke ab. Linux vergibt sonst von selbst eine lokale IPv6-Adresse, und über sie könnten die Labormaschinen den Proxmox-Host erreichen, obwohl nirgends eine Adresse eingetragen ist.

Übernimm die Änderung und prüfe das Ergebnis:

```console {on="Proxmox VE"}
# ifreload -a
# ip -br addr show dev vmbr10
```

Die Ausgabe darf hinter dem Zustand der Brücke **keine** Adresse zeigen. Wiederhole den zweiten Befehl für `vmbr20` und `vmbr30`.

### Schritt 2: Die Firewall mit OpenBSD

Lade das Installationsabbild und die Prüfsummen in das Verzeichnis, in dem Proxmox Abbilder erwartet, und prüfe die Datei:

```console {on="Proxmox VE"}
# cd /var/lib/vz/template/iso
# wget https://cdn.openbsd.org/pub/OpenBSD/8.0/amd64/install80.iso
# wget https://cdn.openbsd.org/pub/OpenBSD/8.0/amd64/SHA256
# sha256sum -c --ignore-missing SHA256
install80.iso: OK
```

Steht dort nicht `OK`, lösche die Datei und lade sie neu. Die Prüfsumme erkennt Übertragungsfehler. Gegen eine Manipulation auf dem Server hilft sie nicht, denn ein Angreifer könnte beide Dateien austauschen. Dafür gibt es bei OpenBSD digitale Signaturen, die mit dem Programm `signify` geprüft werden. Wie das funktioniert, steht in Kapitel @cryptography, und in Kapitel @keys-and-certificates holst du die Prüfung nach.

Lege die Maschine an. Der Name des Speichers, hier `local-lvm`, kann bei dir anders lauten.

```console {on="Proxmox VE"}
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

Dass keine Internetverbindung besteht, stört nicht. Starte nach der Installation neu und melde dich an. Die Adressen stehen in drei kleinen Dateien, die du dir ansehen solltest, weil du ihnen in Kapitel @setting-up-pf wieder begegnest:

```console {on="fw, OpenBSD 8.0"}
# cat /etc/hostname.vio0
inet 10.10.10.1 0xffffff00
```

Das Installationsprogramm schreibt die Netzmaske in hexadezimaler Form. `0xffffff00` bedeutet dasselbe wie `255.255.255.0`, und beide Schreibweisen gelten.

`fw` leitet noch nichts weiter. Das ist die Voreinstellung von OpenBSD und für dieses Kapitel genau richtig.

### Schritt 3: Eine Vorlage für die Debian-Maschinen

Die drei Debian-Maschinen unterscheiden sich kaum. Installiere deshalb eine Vorlage und kopiere sie. Für die Installation braucht die Vorlage Internet, sie hängt also vorübergehend an `vmbr0`. Das ist unbedenklich, denn noch ist nichts Verwundbares darauf.

Lade das Abbild von der Debian-Website, prüfe es wie oben und passe den Dateinamen an:

```console {on="Proxmox VE"}
# qm create 900 --name debian-template --ostype l26 --memory 2048 --cores 2 \
    --scsihw virtio-scsi-pci --scsi0 local-lvm:20 \
    --ide2 local:iso/debian-13-amd64-netinst.iso,media=cdrom \
    --net0 virtio,bridge=vmbr0 \
    --boot 'order=scsi0;ide2'
# qm start 900
```

Wähle bei der Installation nur „SSH-Server“ und „Standard-Systemwerkzeuge“, keine grafische Oberfläche. Installiere danach in der Vorlage die Programme für die nächsten Kapitel:

```console {on="Debian 13"}
# apt update && apt full-upgrade
# apt install nmap ndiff tcpdump tshark podman curl netcat-openbsd openssl \
    gnupg signify-openbsd git wireguard-tools rsync rsyslog \
    sudo lynis nginx
# systemctl disable --now nginx
```

Das sind mehr Programme, als du in diesem Kapitel brauchst. Die Labormaschinen haben später kein Internet, deshalb kommt alles in die Vorlage, was spätere Kapitel auf ihnen benutzen. Debian startet den Webserver nginx gleich nach der Installation. Die letzte Zeile schaltet ihn ab, bis du ihn brauchst.

Die Frage, ob auch normale Benutzer Pakete mitschneiden dürfen, beantwortest du mit „Nein“.

Lade die Übungsanwendung OWASP Juice Shop schon jetzt herunter, solange die Vorlage Internet hat. Dieser Befehl läuft als **normaler Benutzer**, nicht als `root`:

```console {on="Debian 13, Podman"}
$ podman pull docker.io/bkimminich/juice-shop
```

Podman kann Container ohne Administratorrechte betreiben. Bricht jemand aus dem Container aus, besitzt er dann nur die Rechte dieses Benutzers. Nutze diese Möglichkeit immer, wenn nichts dagegenspricht.

Fahre die Vorlage herunter und erzeuge drei vollständige Kopien, die direkt ins Labor kommen:

```console {on="Proxmox VE"}
# qm shutdown 900
# qm clone 900 211 --name admin --full
# qm clone 900 221 --name guest  --full
# qm clone 900 231 --name web   --full
# qm set 211 --net0 virtio,bridge=vmbr10
# qm set 221 --net0 virtio,bridge=vmbr20
# qm set 231 --net0 virtio,bridge=vmbr30
```

### Schritt 4: Adressen vergeben

Starte die drei Maschinen und trage in jeder die feste Adresse ein. Auf `admin` sieht der Abschnitt in `/etc/network/interfaces` so aus:

```text {on="admin, Debian 13"}
auto ens18
iface ens18 inet static
        address 10.10.10.10/24
        gateway 10.10.10.1
```

Heißt die Netzwerkkarte bei dir anders, zeigt `ip -br link` den richtigen Namen. Für `guest` verwendest du `10.10.20.10/24` mit dem Gateway `10.10.20.1`, also `fw` als Weg in andere Netze, für `web` `10.10.30.10/24` mit `10.10.30.1`.

Kopien haben einen Haken: Alle drei besitzen denselben Namen und dieselben SSH-Schlüssel. Ein Angreifer mit dem Schlüssel einer Maschine könnte sich so als jede andere ausgeben. Behebe das auf jeder Kopie, hier am Beispiel `admin`:

```console {on="admin, Debian 13"}
# hostnamectl set-hostname admin
# rm /etc/ssh/ssh_host_*
# dpkg-reconfigure openssh-server
# reboot
```

Ändere den alten Namen auch in `/etc/hosts`.

### Schritt 5: Die verwundbare Anwendung starten

Melde dich auf `web` als normaler Benutzer an und starte den Container:

```console {on="web, Debian 13, Podman"}
$ podman run -d --name juice -p 10.10.30.10:3000:3000 docker.io/bkimminich/juice-shop
$ podman ps
```

Prüfe auf derselben Maschine, ob die Anwendung antwortet:

```console {on="admin, Debian 13"}
$ curl -sI http://10.10.30.10:3000 | head -1
HTTP/1.1 200 OK
```

Nach einem Neustart von `web` startest du sie mit `podman start juice` wieder. Mehr machen wir damit vorerst nicht. In Kapitel @owasp wird sie zur Hauptperson.

### Schritt 6: Der Weg zurück

Bevor du etwas ausprobierst, legst du einen **Sicherungspunkt** (snapshot) an. Er hält den Zustand einer Maschine fest. Fahre dafür alle vier Maschinen herunter und führe auf dem Proxmox-Host aus:

```console {on="Proxmox VE"}
# for vm in 201 211 221 231; do qm snapshot $vm clean --description "Clean state of the lab"; done
# qm listsnapshot 231
```

Zurück geht es so:

```console {on="Proxmox VE"}
# qm rollback 231 clean
```

Alles, was seit dem Sicherungspunkt geschah, ist danach verschwunden. Zwei Hinweise dazu: Nicht jeder Speichertyp von Proxmox beherrscht Sicherungspunkte. Meldet der Befehl einen Fehler, liegt es vermutlich daran. Geeignet sind LVM-thin, ZFS, BTRFS und Ceph RBD. Auf Verzeichnissen, NFS und CIFS geht es nur, wenn die Festplatte der Maschine im Format `qcow2` vorliegt. Gewöhnliches LVM kann es erst seit Proxmox VE 9 und nur mit der Einstellung für verkettete Sicherungspunkte (volume chain) [1]. Und ein Sicherungspunkt ist **keine Datensicherung**. Er liegt auf derselben Platte und geht mit ihr verloren.

### Ab Kapitel @central-login: ein Arbeitsplatz mit Browser

Alle Maschinen haben bisher nur eine Textkonsole. Für die Übungen in den Kapiteln @monitoring, @owasp und @untrusted-input brauchst du einen Browser *im* Labor, denn dein eigener Rechner hat dorthin absichtlich keinen Weg. In Kapitel @central-login spielt dieselbe Maschine einen Arbeitsplatz. Richte dafür eine fünfte Maschine ein, `office` mit der Adresse `10.10.10.30` im LAN. Du kannst diesen Schritt überspringen, bis es so weit ist.

Die Kopie bleibt zunächst an `vmbr0`, weil sie Programme laden muss. Starte auf ihr nie die Übungsanwendung:

```console {on="Proxmox VE"}
# qm clone 900 212 --name office --full
# qm start 212
```

Melde dich in der Konsole an und installiere eine schlanke Oberfläche mit Firefox. Das belegt etwa 1,6 GB:

```console {on="office, Debian 13"}
# apt update && apt install xfce4 lightdm firefox-esr
# poweroff
```

Danach zieht die Maschine ins Labor um:

```console {on="Proxmox VE"}
# qm set 212 --net0 virtio,bridge=vmbr10
# qm start 212
```

Adresse, Name und SSH-Schlüssel änderst du wie in Schritt 4. Bediene die Maschine über die Konsole der Proxmox-Weboberfläche. Dort erscheint nach dem nächsten Start eine grafische Anmeldung. Firefox beschwert sich beim ersten Öffnen, dass er seine Startseite nicht erreicht. Das ist richtig so: Das Labor hat kein Internet.

Nimm `212` ab jetzt in die Schleifen für Sicherungspunkte und für die Prüfung in Abschnitt @proving-the-separation auf.

## Die Trennung nachweisen {#proving-the-separation}

In Kapitel @risks hieß es: Eine Maßnahme ohne Nachweis ist eine Hoffnung. Jetzt ist Gelegenheit, das ernst zu nehmen. Die Behauptung lautet: „Das Labor erreicht mein echtes Netz nicht.“

Der Befehl `ping` schickt einem Rechner eine Anfrage und wartet auf Antwort. Ein ausbleibendes Echo allein beweist aber wenig. Vielleicht ist die Netzwerkkarte falsch eingerichtet, und `ping` würde *überhaupt nichts* erreichen. Zu jedem Test, der scheitern soll, gehört deshalb eine **Gegenprobe**, die gelingen muss.

Führe auf `admin` diese drei Tests aus. Ersetze `192.168.1.1` durch die Adresse deines echten Routers.

| Nr. | Befehl auf `admin` | Erwartung | Bedeutung |
|---|---|---|---|
| 1 | `ping -c 3 10.10.10.1` | Antwort | Gegenprobe: Die Netzwerkkarte funktioniert |
| 2 | `ping -c 3 192.168.1.1` | keine Antwort | Das Produktivnetz ist nicht erreichbar |
| 3 | `ping -c 3 10.10.20.10` | keine Antwort | `fw` leitet noch nicht zwischen den Netzen weiter |

Wiederhole die Tests 1 und 2 auf `guest` und `web` mit deren jeweiligem Gateway.

Prüfe die Grenze zusätzlich von der anderen Seite. Auf dem Proxmox-Host darf keine Labormaschine mehr an `vmbr0` hängen:

```console {on="Proxmox VE"}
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

Die Trennung hält nur, solange du sie nicht selbst aufhebst. Diese fünf Regeln gelten für alle Laborübungen in diesem Buch:

1. Keine Maschine mit einer verwundbaren Anwendung kommt je an `vmbr0`. Brauchst du Updates, setze sie auf „clean“ zurück und spiele die Updates in der Vorlage ein.
2. Keine echten Daten und keine echten Passwörter im Labor, auch nicht „nur kurz zum Testen“.
3. Keine gemeinsamen Ordner und keine Zwischenablage zwischen Labor und Arbeitsplatz.
4. Vor jeder Übung ein Sicherungspunkt. Ist etwas schiefgegangen oder hast du etwas absichtlich beschädigt, gehst du dorthin zurück. Was spätere Kapitel brauchen, etwa das Regelwerk aus Kapitel @setting-up-pf, behältst du und hältst es mit einem neuen Sicherungspunkt fest.
5. Angriffsübungen nur gegen die Adressen `10.10.10.0/24`, `10.10.20.0/24` und `10.10.30.0/24`. Später kommen vier Laborbereiche hinzu: `10.10.40.0/24` und `10.10.41.0/24` für das VPN (Kapitel @vpn), `10.10.50.0/24` für die Protokolle (Kapitel @monitoring), `10.10.60.0/24` für den Cluster (Kapitel @kubernetes) und `10.20.0.0/16` für das Hochschulnetz (Kapitel @university-network). Sieh dir die Adresse vor dem Drücken der Eingabetaste ein zweites Mal an.

## Übung: Dein Labor

**Ziel:** ein nachweislich getrenntes Labor mit einem erprobten Weg zurück.

**Teil A: Aufbauen (etwa 2 bis 3 Stunden).** Baue das Labor nach Abschnitt @building-the-lab auf. Führe die Tests aus Abschnitt @proving-the-separation durch und halte Befehl, Erwartung und Ergebnis in einer Tabelle fest. Diese Tabelle ist dein Nachweis.

**Teil B: Der Rückweg (10 Minuten).** Lösche auf `web` absichtlich etwas Wichtiges, zum Beispiel mit `rm -r /etc/ssh`. Überzeuge dich vorher, dass du wirklich auf `web` bist. Setze die Maschine auf „clean“ zurück und prüfe, dass alles wieder da ist. Wer das einmal geübt hat, experimentiert danach mutiger.

**Teil C: Entscheiden (10 Minuten).** Welche dieser Ideen gehören ins Labor, welche nicht?

1. Du willst die Kundendatenbank des Büros einspielen, damit die Übung echter wirkt.
2. Der verwundbaren Anwendung auf `web` fehlt ein Paket. Du hängst die Maschine für fünf Minuten an `vmbr0`.
3. Du willst wissen, ob ein Update den Scanner im Büro stört.

**Teil D: Der Normalzustand (30 Minuten).** Halte fest, wie das Labor aussieht, solange noch nichts geschehen ist. Spätere Kapitel vergleichen damit.

1. Liste auf `web` mit `ss -tulpn` alle lauschenden Dienste auf. Der Container mit Juice Shop muss laufen. Wie erscheint er in der Liste?
2. Prüfe von `web` selbst und danach von `admin` aus mit `nc -vz -w 3 10.10.30.10 22`. Warum gelingt nur das eine? Denke an die Aufgabe von `fw` und an Test 3.
3. Frage auf `admin` mit `ping -c 1 10.10.10.1` und `ip neigh show 10.10.10.1` die gemerkte Hardwareadresse von `fw` ab. Vergleiche sie an der *Konsole* von `fw` mit der Adresse, die `ifconfig vio0` hinter `lladdr` nennt.

Speichere alle Ausgaben mit Datum im Dateinamen.

<details>
<summary>Lösungshinweise</summary>

**Teil C:**

1. Nein. Echte Daten verlieren im Labor ihren Schutz: Dort gibt es absichtlich Lücken, und niemand hat dem neuen Zweck zugestimmt. Erfinde Kunden, das macht ohnehin mehr Spaß.
2. Nein. In diesen fünf Minuten steht eine absichtlich verwundbare Anwendung in deinem echten Netz, und oft werden aus fünf Minuten drei Wochen. Setze `web` zurück, installiere das Paket in der Vorlage und klone neu.
3. Teilweise. Ob der Server nach dem Update startet, zeigt das Labor. Den Scanner hast du dort nicht. Plane für den Rest einen ruhigen Termin, einen Weg zurück und *eine* Änderung auf einmal.

**Teil D:**

1. Der Container erscheint als Eintrag für `10.10.30.10:3000`. Als Programm siehst du nicht „Juice Shop“, sondern das Hilfsprogramm von Podman, das den Port in den Container weiterreicht. Bei Containern verrät dir erst `podman ps`, was wirklich dahintersteckt.
2. Von `web` selbst gelingt die Verbindung. Von `admin` aus läuft sie in die Wartezeit, weil `fw` noch keine Pakete zwischen den Netzen weiterleitet. Der Dienst lauscht also, ist aber von dort nicht erreichbar.
3. Beide Werte müssen gleich sein. Zeigt `ip neigh` nichts oder `FAILED`, hat `fw` nicht geantwortet: Läuft die Maschine, und hängt `admin` an der richtigen Brücke? Die Konsole ist wichtig. Meldest du dich über das Netz an, fragst du womöglich genau den, dem du misstraust.

</details>

### So prüfst du deine Lösung

- Jeder Test in der Tabelle hat eine Gegenprobe.
- `qm config` zeigt für keine Labormaschine `vmbr0`.
- Die Listen aus Teil D sind mit Datum gespeichert.
- Der Sicherungspunkt „clean“ existiert für alle vier Maschinen, und du hast mindestens einen davon erfolgreich benutzt.

## Zusammenfassung

- Ein Labor braucht eine nachgewiesene Grenze und einen Weg zurück.
- Die Grenze sind Brücken ohne Netzwerkkarte. Keine Labormaschine hängt an `vmbr0`.
- Virtuelle Maschinen trennen stärker als Container. Verwundbare Container gehören deshalb in eine eigene virtuelle Maschine.
- Zu jedem Test, der scheitern soll, gehört eine Gegenprobe, die gelingen muss.
- Echte Daten und echte Passwörter bleiben draußen.

### Kontrollfragen

1. Warum genügt es nicht, dass `ping` ins Produktivnetz keine Antwort bekommt?
2. Weshalb läuft die Übungsanwendung nicht direkt auf dem Proxmox-Host, obwohl das einfacher wäre?
3. Warum ist ein Sicherungspunkt keine Datensicherung?
4. Brauchst du für einen Portscan im Labor eine Testerlaubnis?

<details>
<summary>Antworten</summary>

1. Auch eine falsch eingerichtete Netzwerkkarte würde keine Antwort erhalten. Erst die Gegenprobe zeigt, dass die Maschine grundsätzlich senden und empfangen kann.
2. Container teilen sich den Kernel ihres Hosts. Ein Ausbruch aus dem Container träfe dann direkt den Server mit allen anderen Maschinen.
3. Er liegt auf demselben Speicher wie die Maschine. Fällt dieser aus, ist beides verloren.
4. Nein, wenn der Server dir gehört und die Trennung nachgewiesen ist. Steht er im Betrieb oder bei einem Hoster, entscheidet dessen Eigentümer mit.

</details>

### Neue Begriffe

Isoliertes Labor, Virtuelle Maschine, Sicherungspunkt, Hypervisor, Container. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Dein Labor steht, und Fehler kosten dort nichts. `fw` leitet noch nichts weiter und sperrt noch nichts. Bevor du daran arbeitest, sicherst du den Weg hinein: Kapitel @keys-and-certificates ersetzt die Passwörter für den Fernzugang durch Schlüssel.

## Quellen {-}

1. Proxmox VE Storage, Tabelle „Available storage types“, <https://pve.proxmox.com/pve-docs/chapter-pvesm.html>

Technische Grundlagen: Proxmox VE Administration Guide, <https://pve.proxmox.com/pve-docs/>; OpenBSD FAQ, Teil 4 (Installation) und Teil 6 (Netzwerk), <https://www.openbsd.org/faq/>; Podman-Dokumentation, <https://docs.podman.io>; OWASP Juice Shop, <https://hub.docker.com/r/bkimminich/juice-shop>.

<!-- translated from 55759933f2de4770d6e3d47c3b608e7f730ce7ed -->
