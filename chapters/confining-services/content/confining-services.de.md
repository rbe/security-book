# Dienste und Container einsperren

**Lernziel:** Nach diesem Kapitel kannst du einen Dienst und einen Container so einengen, dass ein Einbrecher darin wenig anfangen kann, und prüfen, ob beide danach noch arbeiten und von wo sie erreichbar sind.

**Voraussetzungen:** Kapitel @lab, @setting-up-pf und @hardening-servers.

> **Zum Stand:** Alle Beispiele für Linux liefen im Dezember 2026 auf Debian 13 mit systemd 257, Podman 5.4.2 und Docker 26.1.5, allerdings in einer Testmaschine und nicht im Labor auf Proxmox. Die Liste der Prozesse stammt von OpenBSD 8.0. Dass Podman Images von selbst erneuert, und die Firewall von Proxmox sind nur nachgelesen.

## Die Stunde vor dem Update {#the-hour-before-the-update}

Um neun Uhr steht in den Nachrichten eine Lücke in nginx. Um zehn hat Jonas das Update eingespielt. Die Chefin ist zufrieden, Mira fragt weiter: „Und wenn um halb zehn jemand drin war? Was hätte der gekonnt?“

Jonas weiß es nicht. Also probiert er es aus. Er öffnet auf dem Webserver eine Shell mit dem Benutzer, unter dem nginx arbeitet, und sieht sich um. Er kann die Namen aller Konten lesen. In zwei Heimatordner kommt er hinein, weil sie für alle lesbar sind. Er legt ein Programm nach `/tmp` und startet es. Er baut eine Verbindung zur Datenbank auf und eine zu einem beliebigen Rechner im Internet.

Der Webserver braucht nichts davon. Verboten hat es ihm niemand.

## Was ein übernommener Dienst noch kann {#what-a-hijacked-service-can-still-do}

Kapitel @hardening-servers nimmt einem System alles weg, was es nicht braucht. Hier geht es um das, was übrig bleibt: Programme, die laufen und aus dem Netz erreichbar sein müssen. Eines davon wird irgendwann eine Lücke haben. Dann zählt, was es darf.

![Ein Dienst mit vier Zäunen: Dateien, Netz, Rechte und Kernel](../images/four-fences.de.svg)

*Abbildung: Vier Zäune um einen Dienst. Wer den Dienst übernimmt, steht im selben Käfig.*

| Zaun | Frage | Webserver als Beispiel |
|---|---|---|
| **Dateien** | Was darf er lesen, was verändern? | Seiten lesen, nur Protokolle schreiben |
| **Netz** | Mit wem darf er sprechen? | auf Port 80 und 443 antworten |
| **Rechte** | Welche Sonderrechte (capabilities) hat er? | einen Port unter 1024 öffnen |
| **Kernel** | Welche Systemaufrufe (system calls) darf er benutzen? | keine zum Laden von Kernelmodulen |

Eine **Capability** ist ein Stück der Macht von `root`. Linux hat sie in rund vierzig Teile zerlegt, damit ein Dienst nur das bekommt, was er braucht. Ein **Systemaufruf** ist die Bitte eines Programms an den Kernel, etwas zu tun, zum Beispiel eine Datei zu öffnen.

## Programme, die sich selbst einsperren {#programs-that-confine-themselves}

Bei OpenBSD bauen die Entwickler den Käfig ins Programm ein. Dafür gibt es zwei Systemaufrufe:

- Mit **pledge** verspricht ein Programm, was es ab jetzt noch tun wird, etwa nur lesen und rechnen. Bricht es das Versprechen, beendet der Kernel es. Zurücknehmen lässt es sich nicht [1].
- Mit **unveil** nennt es die Pfade, die es braucht. Den Rest des Dateisystems gibt es für dieses Programm danach nicht mehr [2].

Du musst dafür nichts einstellen. Ansehen kannst du es auf `fw`:

```console {on="fw, OpenBSD 8.0"}
# ps -ax -o stat,command
```

In der ersten Spalte steht `p` für pledge und `U` für unveil. Auf unserer frisch installierten Maschine trugen 26 Prozesse ein `p`. Kein `p` hatten unter anderem `init` und der `sshd`, der auf neue Verbindungen wartet. Er muss für jede Anmeldung einen Prozess mit neuen Rechten starten und kann sich deshalb schlecht festlegen.

Unter Linux gibt es ähnliche Mittel. Nur kümmert sich oft niemand darum, wenn du es nicht tust:

| OpenBSD | Linux | Wer kümmert sich? |
|---|---|---|
| `pledge` | **seccomp**: Der Kernel lässt nur bestimmte Systemaufrufe zu | das Programm, sonst du mit `SystemCallFilter=` |
| `unveil` | **Landlock**, seit Linux 5.13 [3] | das Programm, sonst du mit `ProtectSystem=` und `ProtectHome=` |
| getrennte Rechte in Diensten | eigener Benutzer, wenige Capabilities | du, je Dienst |
| kein Gegenstück | AppArmor oder SELinux: Regeln je Programm von außen | die Distribution, soweit es Profile gibt |
| `syspatch` | automatische Updates | du schaltest sie ein und siehst nach, ob sie laufen |

Der Unterschied liegt beim Wissen. Der Entwickler weiß, was sein Programm braucht, und liefert den Käfig mit jedem Update mit. Du baust ihn von außen, probierst und pflegst ihn selbst.

## Einen Dienst unter Linux einzäunen {#putting-a-fence-around-a-linux-service}

Fang mit den Diensten an, die aus dem Netz erreichbar sind. Vorher sollte erledigt sein, was mehr bringt und weniger Arbeit macht: nicht benötigte Pakete entfernen, Sicherheitsupdates automatisch einspielen und einen Termin für Neustarts festlegen, AppArmor oder SELinux eingeschaltet lassen. Ob Debian von selbst aktualisiert, sagt dir `apt-config dump APT::Periodic::Unattended-Upgrade`. Kommt keine Zeile oder eine `0`, tut es das nicht.

### Der Zaun

systemd startet unter Debian die Dienste und kann jeden dabei einengen. Den Zaun schreibst du in eine eigene Datei neben die des Pakets, dann überlebt er Updates. Für nginx heißt sie `/etc/systemd/system/nginx.service.d/fence.conf`:

```text {on="web, Debian 13, nginx" file="/etc/systemd/system/nginx.service.d/fence.conf"}
[Service]
NoNewPrivileges=yes
ProtectSystem=strict
ReadWritePaths=/run /var/log/nginx /var/lib/nginx
ProtectHome=yes
PrivateTmp=yes
PrivateDevices=yes
ProtectKernelTunables=yes
ProtectKernelModules=yes
ProtectControlGroups=yes
CapabilityBoundingSet=CAP_NET_BIND_SERVICE CAP_SETUID CAP_SETGID CAP_DAC_OVERRIDE
RestrictAddressFamilies=AF_INET AF_INET6 AF_UNIX
MemoryDenyWriteExecute=yes
SystemCallArchitectures=native
SystemCallFilter=@system-service
```

| Zeile | Wirkung [4] |
|---|---|
| `ProtectSystem=strict` | Das ganze Dateisystem ist für den Dienst schreibgeschützt |
| `ReadWritePaths=` | die Ausnahmen davon |
| `ProtectHome=`, `PrivateTmp=` | Heimatordner sind leer, `/tmp` gehört ihm allein |
| `NoNewPrivileges=` | Kein Programm, das er startet, bekommt mehr Rechte als er |
| `CapabilityBoundingSet=` | Mehr Sonderrechte als diese gibt es für ihn nicht, auch nicht als `root` |
| `RestrictAddressFamilies=` | Nur IPv4, IPv6 und Verbindungen innerhalb des Rechners |
| `SystemCallFilter=` | Nur die Systemaufrufe, die ein gewöhnlicher Dienst braucht |

Neu einlesen, neu starten, benutzen:

```console {on="web, Debian 13, nginx"}
# systemctl daemon-reload
# systemctl restart nginx
$ curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1/
```

### Zu eng, und was dann

Der erste Versuch sah bei uns anders aus. `CapabilityBoundingSet=` war leer, so wie es viele Anleitungen vorschlagen. nginx startete nicht mehr:

```text {on="web, Debian 13, nginx"}
open() "/var/log/nginx/error.log" failed (13: Permission denied)
```

nginx startet als `root` und wechselt danach zum Benutzer `www-data`. Ohne Capabilities darf aber auch `root` keine fremden Dateien öffnen, und das Protokoll gehört `www-data`. Die vier Rechte in der Datei oben sind das, was nginx beim Start wirklich braucht.

Diese Meldungen sind ein guter Wegweiser. Du findest sie mit `journalctl -u nginx`:

| Meldung | Was fehlt |
|---|---|
| `(13: Permission denied)` | eine Capability oder ein Dateirecht |
| `(30: Read-only file system)` | ein Pfad in `ReadWritePaths=` |
| `(97: Address family not supported by protocol)` | ein Eintrag in `RestrictAddressFamilies=` |

Nimm immer nur *eine* Zeile zurück und schreib mit `#` dahinter eine Zeile, warum. Wer beim ersten Fehler die ganze Datei löscht, hat danach wieder keinen Zaun.

### Was die Note sagt

```console {on="web, Debian 13, nginx"}
$ systemd-analyze security nginx
```

Vorher gab es bei uns 9.6 mit dem Wort `UNSAFE`, nachher 3.8 mit `OK`. Kleiner ist besser. Das Programm zählt nur, welche Schalter gesetzt sind. Ob der Dienst noch läuft und ob der Zaun hält, musst du selbst ausprobieren. Das tust du in der Übung.

Ein Zaun ersetzt auch keine Netzregel. Mit wem der Webserver im eigenen Netz sprechen darf, entscheidet weiterhin `fw`.

> **Alpine Linux** benutzt kein systemd. Dort startet OpenRC die Dienste. Es kann Benutzer und Capabilities festlegen, kennt laut Handbuch aber keinen Filter für Systemaufrufe und kein schreibgeschütztes Dateisystem [5].

## Container enger stellen {#tightening-containers}

Ein Container ist schon ein Käfig, nur mit weit offener Tür. Alle Container teilen sich den Kernel des Hosts, und in der Voreinstellung ist der Benutzer darin meistens `root`. Wie du selbst ein Image baust, beschreibt das Kapitel ["Containers: it runs the same everywhere"](https://github.com/rbe/software-development-book/blob/main/chapters/containers/content/containers.md) in *Art of Coding*, unserem Buch über Softwareentwicklung (auf Englisch). Hier geht es um den Betrieb, und da ändern ein paar Schalter viel. So haben wir es mit Podman und dem kleinen Image `alpine:3.23` gemessen:

| Im Container | Voreinstellung | Eng gestellt |
|---|---|---|
| Benutzer | `root` (0) | 1000 |
| Datei in `/bin` anlegen | geht | `Read-only file system` |
| Besitzer einer Datei ändern | geht | `Operation not permitted` |
| Capabilities | elf | keine |
| nach `/tmp` schreiben | geht | geht |

Eng gestellt heißt:

```console {on="web, Debian 13, Podman"}
$ podman run --rm --read-only --tmpfs /tmp --cap-drop=all \
    --security-opt no-new-privileges --user 1000:1000 \
    --memory 128m --pids-limit 50 docker.io/library/alpine:3.23 id -u
```

Nicht jede Anwendung hält das aus. Der Juice Shop aus Kapitel @lab lief mit `--cap-drop=all` und `no-new-privileges` ohne Murren. Mit `--read-only` beendete er sich nach wenigen Sekunden, weil er sein Protokoll neben das Programm schreibt. Dann nimmst du diesen einen Schalter zurück und notierst den Grund. `--privileged` ist keine Lösung für solche Fälle. Es hebt den Schutz fast ganz auf.

### Ohne Administratorrechte

Der wichtigste Schalter steht gar nicht im Befehl: *wer* ihn eingibt. Startest du Podman als Jonas, gehört der Prozess auf dem Host auch Jonas, selbst wenn er sich im Container für `root` hält. Startest du es als `root`, ist er auch draußen `root`. Bricht jemand aus, macht das den ganzen Unterschied. Deshalb startet das Labor seine Container als normaler Benutzer.

Im November 2025 kam es darauf an. `runc`, das die Container für Docker, für die meisten Kubernetes-Cluster und auf manchen Systemen für Podman startet, hatte zwei Wettläufe (Abschnitt @attacks-on-programs): Wer den Start eines Containers beeinflussen konnte, tauschte im richtigen Augenblick eine Datei gegen einen Verweis aus und kam so auf den Host (`CVE-2025-31133` und `CVE-2025-52565`). Laut den Entwicklern hilft gegen beide, wenn `root` im Container auf dem Host ein anderer Benutzer ist [10]. Mit Podman als Jonas ist das immer so.

### Sechs Regeln für den Betrieb

1. **Bekannte Quelle, feste Version.** Ein Image kommt aus einer Quelle, die du kennst, und trägt eine Versionsnummer statt `latest`. Das verlangt auch der IT-Grundschutz (SYS.1.6.A6) [6].
2. **Updates einplanen.** Ein Image aktualisiert sich nicht. Du holst es neu und startest den Container neu. Das gehört in den Plan aus Kapitel @vulnerabilities. Podman nimmt dir die Arbeit mit `AutoUpdate=registry` ab, wenn du dem Ausgeber traust [7].
3. **Keine Passwörter im Image** (SYS.1.6.A8) [6]. `podman secret create db file` legt eines ab, `--secret db` reicht es dem Container als `/run/secrets/db` hinein.
4. **Nur nötige Ordner einbinden,** wenn möglich lesend (`:ro`). Niemals den Ordner, in dem der Host seine Konfiguration hat, und niemals den Socket von Docker. Wer ihn bedient, ist `root` auf dem Host.
5. **Grenzen setzen** für Speicher und Prozesse. Ein Container, der durchdreht, soll die anderen nicht mitnehmen.
6. **Ports an eine Adresse binden,** wie in Kapitel @lab mit `-p 10.10.30.10:3000:3000`. Ohne Adresse lauscht der Port auf allen.

### Als Dienst, mit allen Schaltern in einer Datei

Eine lange Befehlszeile tippt niemand zweimal gleich. Podman kann einen Container als Dienst von systemd starten. Die Datei `~/.config/containers/systemd/juice.container` hält alles fest:

```text {on="web, Debian 13, Podman" file="~/.config/containers/systemd/juice.container"}
[Unit]
Description=Juice Shop

[Container]
Image=docker.io/bkimminich/juice-shop
PublishPort=10.10.30.10:3000:3000
DropCapability=all
NoNewPrivileges=true
PidsLimit=100
PodmanArgs=--memory=512m
# ReadOnly=true is missing: the application writes logs next to the program.
```

Das sind dieselben Schalter wie auf der Kommandozeile. Der Rest der Datei gilt systemd: Neustart nach einem Absturz und Start zusammen mit den übrigen Diensten des Benutzers:

```text {on="web, Debian 13, Podman" file="~/.config/containers/systemd/juice.container"}
[Service]
Restart=on-failure

[Install]
WantedBy=default.target
```

Lade dann die Datei und starte den Dienst:

```console {on="web, Debian 13, Podman"}
$ systemctl --user daemon-reload
$ systemctl --user start juice
# loginctl enable-linger jonas
```

Die letzte Zeile gibst du als `root` ein. Ohne sie beendet systemd die Dienste von Jonas, sobald Jonas sich abmeldet. Mit ihr startet der Container auch nach einem Neustart des Rechners.

## Container und die Host-Firewall {#containers-and-the-host-firewall}

Eine Warnung aus Kapitel @hardening-servers lautete, dass Container die Host-Firewall umgehen können. Wann passiert das? Wir haben einen Webserver im Container dreimal veröffentlicht und jedes Mal von einem anderen Rechner aus abgerufen. Freigegeben war der Port in keiner der beiden Firewalls.

| Gestartet mit | ohne Firewall | `ufw` an | Regelwerk aus Kapitel @hardening-servers |
|---|---|---|---|
| Docker | erreichbar | **erreichbar** | gesperrt |
| Podman als `root` | erreichbar | gesperrt | gesperrt |
| Podman als Jonas | erreichbar | gesperrt | gesperrt |

![Der Weg eines Pakets zum Container: an ufw vorbei, aber durch die Kette forward](../images/path-to-the-container.de.svg)

*Abbildung: Docker leitet das Paket um, bevor `ufw` seine Regeln für eingehende Verbindungen anwendet. Eine eigene Kette `forward` mit `policy drop` hält es trotzdem auf.*

Ein veröffentlichter Port ist bei Docker eine Umleitung. Das Paket geht nicht mehr *an* den Host, es geht *durch* ihn hindurch, und die Freigaben von `ufw` gelten nur für den ersten Fall. Docker schreibt das selbst in seine Anleitung [8]. Das Regelwerk aus Kapitel @hardening-servers hat eine eigene Kette `forward`, die alles verwirft. In nftables ist das endgültig, auch wenn Docker das Paket in seiner eigenen Tabelle erlaubt.

Daraus folgt der umgekehrte Fehler: Mit diesem Regelwerk ist auch der Container zu, den du veröffentlichen *willst*. Freigeben musst du ihn an der Stelle, durch die sein Verkehr läuft.

| Gestartet mit | Kette | Port in der Regel |
|---|---|---|
| Podman als normaler Benutzer | `input` | der veröffentlichte, hier 3000 |
| Podman als `root`, Docker | `forward` | der *im* Container, denn die Umleitung ist schon geschehen |

In `forward` brauchst du dazu wieder die Zeile `ct state established,related accept`, sonst bleiben die Antworten hängen.

> **Vorsicht:** `flush ruleset` am Anfang der Datei leert *alle* Tabellen, auch die von Podman und Docker. Danach war in unserem Versuch der Container von Podman als `root` nicht mehr zu erreichen, obwohl keine Regel ihn sperrte. `podman network reload --all` legt seine Regeln neu an, Docker startest du neu. Container ohne Administratorrechte trifft das nicht.

`nmap` hätte dich hier übrigens getäuscht. Der Port stand weiter auf `open`, denn Podman hält ihn auf dem Host besetzt. Eine Antwort kam trotzdem nicht. Prüfe also beides, den Port und den Dienst dahinter.

## Der Host unter allem {#the-host-below-it-all}

Wer den Proxmox-Host übernimmt, hat jede Maschine darauf, auch die Firewall und den Tresor. Kapitel @central-login hat ihn deshalb der Ebene 0 zugeordnet. Für den Betrieb heißt das:

- **Verwaltung nur aus der Technikverwaltung** (SYS.1.5.A5) [6]. Bei Proxmox sind das Port 8006 und SSH.
- **Keine Anwendungen auf dem Host.** Auch kein „kleiner Container nebenbei“.
- **Keine Maschine mit Karten in zwei Zonen,** außer der Firewall. Jede andere ist eine Brücke an ihr vorbei (SYS.1.5.A4) [6].
- **Zonen mit sehr verschiedenem Schutzbedarf auf einem Host** sind eine Entscheidung (SYS.1.5.A15) [6]. Trenne sie auf zwei Geräte oder schreib auf, warum nicht und wer das so will.

Proxmox bringt eine eigene Firewall mit. Nach der Installation ist sie aus. Schaltest du sie in `/etc/pve/firewall/cluster.fw` ein, sperrt sie Verbindungen von außen, lässt aber das *ganze* Netz, in dem der Host steht, weiter an die Verwaltung [9]. Im Büro mit eigener Zone für die Verwaltung passt das. Hängt der Host zwischen allen Arbeitsplätzen, hilft es wenig. Weitere erlaubte Rechner stehen in der Gruppe `management`:

```text {on="Proxmox VE, firewall" file="/etc/pve/firewall/cluster.fw"}
[OPTIONS]
enable: 1

[IPSET management]
192.168.1.20 # computer of Jonas
```

Halte vor dem Einschalten eine SSH-Verbindung zum Host offen, das rät auch Proxmox [9]. Sonst wiederholt sich die Szene aus Kapitel @setting-up-pf, nur mit allen Maschinen auf einmal.

## Übung: Einen Webserver und einen Container einsperren

Alles geschieht auf `web`. Lege vorher einen Sicherungspunkt der Maschine an.

**Teil A: Was OpenBSD schon tut (10 Minuten).** Lass dir auf `fw` die Prozesse anzeigen. Wie viele tragen ein `p`, wie viele ein `U`? Suche zwei ohne `p` und überlege, warum.

**Teil B: nginx einzäunen (45 Minuten).** Starte nginx mit `systemctl start nginx` und notiere die Note von `systemd-analyze security nginx`. Lege `fence.conf` an, starte neu und prüfe die Seite. Dann die Gegenprobe. Dieser Befehl startet eine Shell hinter zwei Zeilen desselben Zauns:

```console {on="web, Debian 13"}
# systemd-run --quiet --pipe --wait -p ProtectSystem=strict \
    -p ReadWritePaths=/var/log/nginx \
    sh -c 'touch /etc/probe; touch /var/log/nginx/probe && echo works'
```

Geh danach absichtlich zu weit: Streiche `AF_INET` und `AF_INET6`, starte neu und finde den Fehler nur mit `journalctl`. Nimm die Änderung zurück.

**Teil C: Den Juice Shop enger stellen (45 Minuten).** Halte den Container `juice` an und starte die Anwendung mit der Datei `juice.container` als Dienst. Miss mit nmap und mit `curl` von `admin` aus. Probiere dann `ReadOnly=true`. Woran erkennst du, was schiefgeht?

**Teil D: Der falsche Port (20 Minuten).** Starte einen zweiten Container ohne Adresse, also mit `PublishPort=3001:3000`. Sage voraus, was `ss -tlnp` auf `web` und was nmap von `guest` aus zeigt, bevor du misst. Räum danach auf: Dienste beenden, nginx mit `systemctl stop nginx` anhalten, `podman start juice`.

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Die Zahlen hängen davon ab, welche Dienste laufen. Ohne `p` arbeitet zum Beispiel `init`, das alle anderen startet, und der wartende `sshd`.

**Teil B:** Der erste Befehl im Zaun endet mit `Read-only file system`, der zweite meldet `works`. Ohne die beiden Adressfamilien steht im Protokoll `socket() 0.0.0.0:80 failed (97: Address family not supported by protocol)`.

**Teil C:** Mit `ReadOnly=true` antwortet niemand, und der Dienst startet immer wieder neu. `journalctl --user -u juice` nennt die Protokolldatei, die er nicht anlegen konnte.

**Teil D:** `ss` zeigt für Port 3001 keine einzelne Adresse, der Port lauscht auf allen. Von `guest` aus steht er trotzdem auf `filtered`, weil `fw` nur 3000 durchlässt. Auf einem Rechner ohne `fw` davor wäre er offen.

</details>

### So prüfst du deine Lösung

| Prüfung | Erwartet |
|---|---|
| nginx im Zaun, Seite abrufen | 200 |
| Note vorher und nachher | sinkt deutlich |
| hinter dem Zaun nach `/etc` schreiben | `Read-only file system` |
| Juice Shop als Dienst, von `admin` | 200 |
| `podman inspect systemd-juice --format '{{.EffectiveCaps}}'` | `[]` |

## Zusammenfassung

- Frage bei jedem Dienst aus dem Netz, was jemand darin noch könnte: Dateien, Netz, Rechte, Kernel.
- Bei OpenBSD sperren sich viele Programme mit `pledge` und `unveil` selbst ein. Unter Linux setzt du die Schalter von außen.
- Ein Zaun ist zu eng, bis er passt. Nimm einzelne Zeilen zurück und notiere den Grund.
- Container laufen ohne Administratorrechte, ohne Capabilities, mit fester Version und mit einem Port an einer Adresse.
- Docker veröffentlicht Ports an `ufw` vorbei. Eine eigene Kette `forward` mit `policy drop` hält sie auf.
- Der Host ist nur aus der Technikverwaltung erreichbar und betreibt selbst nichts.

### Kontrollfragen

1. Ein Dienst startet nach dem Einzäunen nicht mehr und meldet `(30: Read-only file system)`. Was tust du?
2. `systemd-analyze security` gibt eine 2.1. Ist der Dienst damit sicher?
3. Im Container meldet `id` den Benutzer `root`. Wovon hängt ab, wie schlimm das ist?
4. `ufw status` zeigt Port 8080 nicht als erlaubt. Von außen ist er trotzdem offen. Was läuft vermutlich auf dem Server?
5. Nach dem Laden neuer nftables-Regeln antwortet ein Container nicht mehr, nmap zeigt den Port aber als `open`. Woran kann es liegen?

<details>
<summary>Antworten</summary>

1. Den Pfad aus der Meldung in `ReadWritePaths=` eintragen, wenn der Dienst dort zu Recht schreibt.
2. Das weiß man damit nicht. Die Zahl zählt gesetzte Schalter. Ob der Zaun zum Dienst passt, zeigt nur die Gegenprobe.
3. Davon, wer den Container gestartet hat. Bei einem normalen Benutzer ist der Prozess auf dem Host dessen Prozess, bei `root` ist er auch dort `root`. Dazu kommen die Capabilities.
4. Docker mit einem veröffentlichten Port.
5. `flush ruleset` hat auch die Umleitung von Podman gelöscht. Den Port hält Podman auf dem Host weiter besetzt.

</details>

### Neue Begriffe

pledge, unveil, seccomp, Landlock, Capability, Systemaufruf. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Fertige Dienste und Container hast du jetzt im Griff. Die gefährlichsten Zeilen auf einem Server sind oft die selbst geschriebenen, und um die geht es in Kapitel @own-scripts. Kapitel @ai-agents zieht denselben Zaun um KI-Agenten. Danach behandelt Kapitel @kubernetes viele Container auf mehreren Rechnern. Dort tauchen dieselben Schalter unter anderen Namen wieder auf. Wer keinen Cluster hat, liest bei Kapitel @server-backup weiter.

## Quellen {-}

1. OpenBSD-Handbuchseite pledge(2), <https://man.openbsd.org/pledge.2>
2. OpenBSD-Handbuchseite unveil(2), <https://man.openbsd.org/unveil.2>
3. Linux-Kernel: Landlock, <https://docs.kernel.org/userspace-api/landlock.html>
4. Debian-Handbuchseite systemd.exec(5), <https://manpages.debian.org/trixie/systemd/systemd.exec.5.en.html>
5. OpenRC: supervise-daemon(8), <https://manpages.debian.org/trixie/openrc/supervise-daemon.8.en.html>
6. BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine SYS.1.5 und SYS.1.6, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
7. Podman: podman-container.unit(5), <https://docs.podman.io/en/latest/markdown/podman-container.unit.5.html>
8. Docker: Packet filtering and firewalls, <https://docs.docker.com/engine/network/packet-filtering-firewalls/>
9. Proxmox VE: pve-firewall(8), <https://pve.proxmox.com/pve-docs/pve-firewall.8.html>
10. runc: container breakout vulnerabilities, oss-security, 5. November 2025, <https://www.openwall.com/lists/oss-security/2025/11/05/3>

<!-- translated from 8dc72a23b2ad233090dc0ea9c3acf31085ac6218 -->
