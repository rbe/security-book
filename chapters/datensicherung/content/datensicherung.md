# Datensicherung und Rücksicherung

**Lernziel:** Nach diesem Kapitel kannst du eine Datensicherung bauen, die ein Einbrecher auf dem Server nicht löschen kann, und beweisen, dass sich daraus alles wiederherstellen lässt.

**Voraussetzungen:** Kapitel @recht-und-labor, @kryptografie, @pf-einrichten und @systeme-haerten.

> **Zum Stand:** Alle Befehle zwischen `web`, `tresor` und `fern` liefen im Dezember 2026 auf Debian 13 mit restic 0.18.0, rest-server 0.13.0 und rsync 3.5.0, allerdings in Containern und ohne die Firewall dazwischen. Die Befehle für ganze Maschinen liefen mit Proxmox VE 9.3 in einem Container, mit einer Testplatte statt eines echten Servers.

## Acht Monate Erfolg

Das Planungsbüro wechselte im Frühjahr seinen Dateiserver. Die Projektdaten zogen in einen neuen Ordner um, die Datensicherung zog nicht mit. Jede Nacht sicherte sie den alten Ordner, der jetzt leer war, und meldete am Morgen: „Erfolgreich, 0 Fehler.“ Das stimmte sogar.

Im November löschte Jonas versehentlich ein Projekt und erfuhr, was die Meldung wert war.

Niemand will eine Datensicherung haben. Man will die Daten *zurück*haben. Deshalb beginnt dieses Kapitel mit dem Bauen und endet mit dem Zurückholen, und erst danach gilt die Sicherung als eingerichtet.

## Was eine Sicherung aushalten muss

Die bekannte **3-2-1-Regel** (3-2-1 rule) hat inzwischen eine vierte Zahl bekommen:

- **Drei** Kopien der Daten, das Original mitgezählt,
- auf **zwei** verschiedenen Arten von Speicher,
- **eine** davon an einem anderen Ort,
- und **null** Fehler bei der letzten Rücksicherung.

Seit es Erpressungssoftware gibt, kommt eine Forderung hinzu: Mindestens eine Kopie darf vom laufenden System aus **nicht veränderbar** (immutable) sein. Ein Angreifer mit Administratorrechten löscht sonst zuerst die Sicherung.

Geh die Fälle einzeln durch, dann siehst du, wofür jede Kopie da ist:

| Was geschieht | Kopie auf demselben Server | Kopie auf eigenem Rechner im Haus | Kopie an anderem Ort, nur Hinzufügen |
|---|---|---|---|
| Jemand löscht einen Ordner | hilft | hilft | hilft |
| Die Platte des Servers stirbt | verloren | hilft | hilft |
| Erpresser übernehmen den Server | verloren | hilft, wenn der Server keinen Weg dorthin hat | hilft |
| Erpresser übernehmen auch den Sicherungsrechner | verloren | verloren | hilft |
| Das Haus brennt | verloren | verloren | hilft |

Zwei Zahlen legst du fest, bevor du etwas einrichtest. **Wie viel Arbeit darf verloren gehen?** Das ist der **RPO** (recovery point objective). Bei einer Sicherung pro Nacht ist es schlimmstenfalls ein ganzer Tag. **Wie lange darf das Zurückholen dauern?** Das ist der **RTO** (recovery time objective). Diese Zahl kennst du erst, wenn du es ausprobiert und die Zeit gestoppt hast. Beide sind Entscheidungen der Leitung, denn beide kosten Geld.

## Holen statt bringen

Üblich ist, dass der Server seine Daten zum Sicherungsspeicher *schickt*. Dafür braucht er dessen Zugangsdaten, und die hat dann auch der Einbrecher. Besser ist die umgekehrte Richtung: Der Sicherungsrechner meldet sich beim Server an und *holt* die Daten. Handbücher nennen das eine *push* und das andere *pull*. Der Server besitzt keinen Schlüssel und keinen erlaubten Weg zurück.

![Der Rechner tresor holt Daten von web und schickt neue Versionen an fern, das nur Hinzufügen erlaubt](../images/sicherungsweg.svg)

*Abbildung: Jede Verbindung beginnt beim Sicherungsrechner. Die roten Wege gibt es nicht.*

Drei Rechner spielen mit:

| Rechner | Adresse im Labor | Aufgabe |
|---|---|---|
| `web` | 10.10.30.10 | hat die Daten |
| `tresor` | 10.10.10.40 | holt sie jede Nacht und bewahrt alle Versionen 90 Tage auf |
| `fern` | 10.10.10.41 | nimmt eine zweite Kopie an und gibt niemandem das Recht, sie über das Netz zu löschen |

Eine neue Firewallregel brauchst du im Labor nicht. Regel 3 erlaubt SSH vom LAN zu `web`, und die Gegenrichtung ist seit Kapitel @pf-einrichten gesperrt. Im echten Netz steht `tresor` in der Technikverwaltung, und in die Regelmatrix kommt ein Eintrag von dort zu den Servern. `fern` steht dort in der Zweigstelle oder bei der Chefin im Keller und ist nur durch den Tunnel aus Kapitel @vpn erreichbar, auf einem einzigen Port. Im Labor liegt er der Einfachheit halber im selben Netz.

### Die beiden Rechner anlegen

`tresor` und `fern` entstehen aus der Vorlage aus Abschnitt @das-labor-aufbau. Sie hängen zunächst an `vmbr0`, weil sie noch Programme laden:

```console
# qm clone 900 213 --name tresor --full
# qm clone 900 214 --name fern --full
# qm start 213 && qm start 214
```

Installiere auf `tresor` das Programm `restic`, auf `fern` zusätzlich die Gegenstelle und ein Werkzeug für Passwortdateien, und schalte beide danach aus:

```console
tresor# apt update && apt install restic
fern#   apt update && apt install restic restic-rest-server apache2-utils sudo
```

Dann ziehen sie ins Labor um. Adresse, Name und SSH-Schlüssel änderst du wie in Abschnitt @das-labor-aufbau, Schritt 4:

```console
# qm set 213 --net0 virtio,bridge=vmbr10
# qm set 214 --net0 virtio,bridge=vmbr10
```

Gib `fern` ein eigenes Administratorpasswort, das auf keinem anderen Rechner gilt. Käme man mit den Zugangsdaten von `tresor` auch auf `fern`, wäre die zweite Kopie wertlos.

## Die Sicherung einrichten

### Auf `web`: ein Konto, das nur lesen kann

Die Sicherung muss jede Datei lesen dürfen, auch fremde. Sie braucht also Administratorrechte, und ein solcher Zugang wäre ein Geschenk für jeden, der `tresor` übernimmt. Deshalb bekommt das Konto genau einen Befehl: `rrsync` mit `-ro`. Das kleine Programm kommt mit `rsync` und lässt nur Lesen zu, nur unterhalb des genannten Ordners [1].

Erzeuge zuerst auf `tresor` als `root` einen eigenen Schlüssel. Er bleibt ohne Passwort, denn nachts um zwei tippt niemand eines ein:

```console
tresor# ssh-keygen -t ed25519 -f /root/.ssh/id_sicherung -N "" -C tresor
```

Lege dann auf `web` das Konto an. Die Zeile mit `usermod` brauchst du, wenn du in Abschnitt @die-sieben-schritte den Zugang auf die Gruppe `ssh-nutzer` beschränkt hast. Fehlt `sudo` auf `web`, installiere es wie jedes andere Programm in der Vorlage aus Abschnitt @das-labor-aufbau.

```console
web# useradd --create-home --shell /bin/sh sicherung
web# usermod -aG ssh-nutzer sicherung
web# visudo -f /etc/sudoers.d/sicherung
```

In die Datei kommen zwei Zeilen. Die erste reicht den Wunsch des Gegenübers an `rrsync` weiter, damit es ihn prüfen kann:

```text
Defaults:sicherung env_keep += "SSH_ORIGINAL_COMMAND"
sicherung ALL=(root) NOPASSWD: /usr/bin/rrsync -ro /srv
```

Nun der öffentliche Schlüssel. Schreibe in `/home/sicherung/.ssh/authorized_keys` alles in *eine* Zeile:

```text
restrict,from="10.10.10.40",command="sudo /usr/bin/rrsync -ro /srv" ssh-ed25519 AAAA... tresor
```

`restrict` schaltet Tunnel, Weiterleitungen und Terminal ab, `from` lässt nur `tresor` zu, und `command` ersetzt jeden gewünschten Befehl durch den einen erlaubten. Der Ordner und die Datei gehören dem Konto, und niemand sonst darf hineinschreiben:

```console
web# chown -R sicherung:sicherung /home/sicherung/.ssh
web# chmod 700 /home/sicherung/.ssh
web# chmod 600 /home/sicherung/.ssh/authorized_keys
```

### Auf `tresor`: die Gegenprobe zuerst

Damit `ssh web` das richtige Konto und den richtigen Schlüssel nimmt, kommt in `/root/.ssh/config`:

```text
Host web
    HostName 10.10.30.10
    User sicherung
    IdentityFile /root/.ssh/id_sicherung
```

Lege auf `web` einen Ordner mit Übungsdaten an, damit es etwas zu holen gibt (siehe Teil A der Übung). Prüfe dann, was der Schlüssel kann und was er nicht kann:

```console
tresor# rsync web:/projekte/nord/
drwxrwsr-x          4,096 2026/12/24 09:04:04 .
-rw-r--r--        200,000 2026/12/24 09:04:04 plan1.txt
...
tresor# rsync /etc/hostname web:/projekte/
/usr/bin/rrsync error: sending to read-only server is not allowed
tresor# ssh -T web
/usr/bin/rrsync error: Not invoked via sshd
```

Lesen geht, Schreiben nicht, und eine Befehlszeile gibt es auch nicht. Der Pfad beginnt bei `/projekte`, weil `rrsync` den Ordner `/srv` für die ganze Welt ausgibt.

> **Praxistipp:** Meldet SSH nach einigen Fehlversuchen plötzlich `Connection reset by peer`, hat sich nichts verschlimmert. Der Server von Debian 13 sperrt eine Adresse nach mehreren gescheiterten Anmeldungen für kurze Zeit. Behebe die Ursache und warte eine Minute.

### Versionen aufbewahren mit restic

Eine Kopie allein genügt nicht. Verschlüsselt die Erpressungssoftware am Montag die Daten, holt die Sicherung in der Nacht zum Dienstag brav die verschlüsselten. Du brauchst also ältere Stände. `restic` legt bei jedem Lauf eine neue Version an, verschlüsselt sie und speichert gleiche Teile nur einmal. Diese **Deduplizierung** (deduplication) macht neunzig Versionen bezahlbar.

```console
tresor# mkdir -m 700 /srv/abbild
tresor# (umask 077; openssl rand -base64 24 > /root/restic-passwort)
tresor# export RESTIC_REPOSITORY=/srv/restic RESTIC_PASSWORD_FILE=/root/restic-passwort
tresor# restic init
created restic repository 4c93c2addd at /srv/restic
```

> **Vorsicht:** Ohne das Passwort ist die Sicherung verloren, und `restic` sagt das beim Anlegen auch selbst. Schreibe es *jetzt* auf Papier und lege es in den Umschlag mit den Notfallunterlagen. Im Passwortmanager allein nützt es nichts, wenn der auf dem Server lief, den du gerade wiederherstellen willst.

Verschlüsselt sind nur die Versionen unter `/srv/restic`. Das Abbild daneben ist eine gewöhnliche Kopie aller Dateien. Verschlüssele deshalb die ganze Platte von `tresor` (Abschnitt @die-sieben-schritte, Schritt 6).

### Das Skript

Speichere es auf `tresor` als `/usr/local/bin/pull-backup` und mache es mit `chmod 755` ausführbar:

```sh
#!/bin/sh
# Pulls the data of one host, stores a new version, deletes versions older than 90 days
set -eu
host=$1
export RESTIC_REPOSITORY=/srv/restic RESTIC_PASSWORD_FILE=/root/restic-passwort
trap 'rc=$?; [ $rc -eq 0 ] || logger -s -t backup "FAILED $host"' EXIT

rsync -a --delete --numeric-ids "$host:/" "/srv/abbild/$host/"
# An empty source is a mistake, not a backup
find "/srv/abbild/$host" -type f | grep -q .
report=$(restic backup --tag "$host" "/srv/abbild/$host")
restic forget --quiet --tag "$host" --keep-within 90d --prune
restic check --quiet --read-data-subset=5%
logger -s -t backup "OK $host $(echo "$report" | sed -n 's|  *| |g; s|^Files: ||p')"
```

Drei Entscheidungen stecken darin:

- **Jeder Fehler bricht ab und meldet sich.** `set -e` beendet das Skript beim ersten Fehler, und `trap` schreibt dann `FAILED` ins Protokoll. Die Zeile mit `find` hätte Jonas acht Monate früher Bescheid gegeben.
- **Nach 90 Tagen wird gelöscht.** Diese Frist steht im Löschkonzept aus Abschnitt @was-du-liefern-musst. Eine Sicherung, die nie etwas vergisst, bricht jedes Löschversprechen. Spielst du einen alten Stand zurück, dann lösche anschließend noch einmal, was seitdem gelöscht werden musste.
- **Bei jedem Lauf wird geprüft.** `restic check` liest fünf Prozent der gespeicherten Daten und vergleicht ihre Prüfsummen. So fällt eine sterbende Platte auf, bevor du sie brauchst.

Probiere beide Ausgänge aus, den guten und den schlechten:

```console
tresor# pull-backup web
<13>Dec 24 09:04:08 backup: OK web 5 new, 0 changed, 0 unmodified
tresor# pull-backup nohost
ssh: Could not resolve hostname nohost: Name or service not known
...
<13>Dec 24 09:02:00 backup: FAILED nohost
```

Erst danach übernimmt `cron` die Arbeit. Eine Zeile in `/etc/cron.d/backup` genügt:

```text
0 2 * * * root /usr/local/bin/pull-backup web
```

Lies die Zahlen in der Erfolgsmeldung mit. Ein Büro ändert am Tag vielleicht fünfzig Dateien. Stehen da eines Morgens `48000 changed`, hat jemand oder etwas in der Nacht alle Dateien angefasst. Das ist eine der billigsten Angriffserkennungen, die es gibt.

## Die zweite Kopie: nur hinzufügen

Wer `tresor` übernimmt, kann dort alles löschen. Die zweite Kopie liegt deshalb bei einem Dienst, der über das Netz nur zwei Dinge erlaubt: lesen und **Nur-Hinzufügen** (append-only). `restic` bringt dafür eine passende Gegenstelle mit, den `rest-server` [2].

Auf `fern` braucht er einen Ordner, ein Zertifikat und eine Passwortdatei:

```console
fern# install -d -m 700 -o restic-rest-server -g restic-rest-server /srv/fern
fern# cd /etc/restic-rest-server
fern# openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes \
    -days 730 -subj "/CN=fern" -addext "subjectAltName=IP:10.10.10.41" \
    -keyout fern.key -out fern.crt
fern# chgrp restic-rest-server fern.key && chmod 640 fern.key
fern# htpasswd -nB tresor > users.htpasswd
```

`htpasswd` fragt nach einem neuen Passwort. Es ist ein anderes als das von `restic`: Dieses hier öffnet nur die Tür, jenes entschlüsselt die Daten. In `/etc/default/restic-rest-server` steht danach:

```text
LISTEN=10.10.10.41:8000
BACKUP_DIR=/srv/fern
ARGS="--append-only --private-repos --htpasswd-file /etc/restic-rest-server/users.htpasswd --tls --tls-cert /etc/restic-rest-server/fern.crt --tls-key /etc/restic-rest-server/fern.key"
```

```console
fern# systemctl enable restic-rest-server
fern# systemctl restart restic-rest-server
fern# ss -tln | grep 8000
LISTEN 0      4096     10.10.10.41:8000       0.0.0.0:*
```

Bringe `fern.crt` (und *nur* diese Datei) nach `/root/fern.crt` auf `tresor`. Die Zugangsdaten kommen dort in `/root/fern.env`, lesbar allein für `root`:

```sh
export RESTIC_REPOSITORY=rest:https://10.10.10.41:8000/tresor/
export RESTIC_REST_USERNAME=tresor RESTIC_REST_PASSWORD=DAS-NEUE-PASSWORT
export RESTIC_CACERT=/root/fern.crt RESTIC_PASSWORD_FILE=/root/restic-passwort
```

Beim Anlegen übernimmt der zweite Speicher die Einstellungen des ersten. Nur dann erkennt `restic`, welche Teile schon da sind:

```console
tresor# . /root/fern.env
tresor# restic init --from-repo /srv/restic \
    --from-password-file /root/restic-passwort --copy-chunker-params
```

Das zweite Skript, `/usr/local/bin/copy-backup`, ist kurz:

```sh
#!/bin/sh
# Copies new versions to the second backup host, which only accepts additions
set -eu
. /root/fern.env
trap 'rc=$?; [ $rc -eq 0 ] || logger -s -t backup "FAILED copy to fern"' EXIT

restic copy --quiet --from-repo /srv/restic --from-password-file /root/restic-passwort
logger -s -t backup "OK copy to fern"
```

Die Zeile für `cron` lautet jetzt:

```text
0 2 * * * root /usr/local/bin/pull-backup web && /usr/local/bin/copy-backup
```

### Der Beweis: als Einbrecher löschen

Stell dir vor, du hättest `tresor` übernommen. Alle Zugangsdaten liegen vor dir. Versuche, die Versionen auf `fern` bis auf die letzte zu löschen:

```console
tresor# . /root/fern.env
tresor# restic forget --keep-last 1 --prune
...
Fatal: unexpected HTTP response (403): 403 Forbidden
tresor# restic snapshots --compact
...
5 snapshots
```

Alle fünf sind noch da. Verlass dich auf die Liste und nicht auf den Rückgabewert: `restic forget` mit einer einzelnen Nummer meldete im Test dieselbe Absage, endete aber mit „erfolgreich“.

### Und wer räumt dort auf?

Auch auf `fern` gilt die Frist von 90 Tagen, und `tresor` darf dort ja nicht löschen. Das muss `fern` selbst tun, einmal im Monat und mit einer eigenen Kopie des Passworts. Die Datei gehört dem Dienstkonto und ist nur für dieses lesbar:

```console
fern# sudo -u restic-rest-server restic -r /srv/fern/tresor --no-cache \
    --password-file /etc/restic-rest-server/passwort forget --keep-within 90d --prune
```

Damit kann `fern` die Daten auch lesen. Steht er bei Fremden, ist das ein zu hoher Preis. Dann räumst du von Hand auf und tippst das Passwort jedes Mal ein.

> **Vorsicht:** Nimm hier `--keep-within` und keine Regel, die Stückzahlen behält. Ein Einbrecher auf `tresor` darf ja hinzufügen. Er könnte hundert wertlose Versionen anlegen und warten, bis dein eigenes Aufräumen mit `--keep-last 90` die echten entfernt. Das Handbuch von `restic` warnt genau davor [3].

## Zurückholen

Die **Rücksicherung** (restore) entscheidet, was die Arbeit bis hierher wert ist. Verschaffe dir zuerst einen Überblick. In diesem Beispiel sind seit gestern Dateien beschädigt und eine fehlt:

```console
tresor# export RESTIC_REPOSITORY=/srv/restic RESTIC_PASSWORD_FILE=/root/restic-passwort
tresor# restic snapshots --compact
ID        Time                 Host    Tags    Size
----------------------------------------------------------
df6474d4  2026-12-24 09:04:05  tresor  web     976.562 KiB
91a31b8c  2026-12-24 09:04:10  tresor  web     976.562 KiB
45872658  2026-12-24 09:04:14  tresor  web     781.250 KiB
```

Welche Version ist die letzte gute? `restic diff` vergleicht zwei Stände, `restic find` sucht eine Datei in allen:

```console
tresor# restic diff 91a31b8c 45872658
M    /srv/abbild/web/projekte/nord/plan1.txt
M    /srv/abbild/web/projekte/nord/plan2.txt
M    /srv/abbild/web/projekte/nord/plan3.txt
-    /srv/abbild/web/projekte/nord/plan5.txt
...
tresor# restic find plan5.txt
Found matching entries in snapshot 91a31b8c from 2026-12-24 09:04:10
/srv/abbild/web/projekte/nord/plan5.txt
...
```

Also `91a31b8c`. Packe den Ordner mit allen Besitzern und Rechten in ein Archiv:

```console
tresor# restic dump 91a31b8c:/srv/abbild/web/projekte / > /root/projekte.tar
```

Der Schlüssel der Sicherung darf auf `web` nichts schreiben, und dabei bleibt es auch jetzt. Bringe das Archiv mit deinem persönlichen Konto hinüber und packe es dort als `root` aus:

```console
web# tar --numeric-owner -xpf projekte.tar -C /srv/projekte nord
```

Gib beim Auspacken den Projektordner `nord` an und sichere im Schritt davor den Ordner *darüber*. Sonst kommen zwar die Dateien zurück, aber der Ordner selbst verliert seine Gruppe und das Setgid aus Abschnitt @gemeinsame-laufwerke-ein-projekt-nicht-alle.

Nach einem Einbruch spielst du nichts auf den alten Server zurück. Du setzt ihn neu auf und holst nur die Daten. Welche Schritte davor liegen, steht in Kapitel @reagieren.

### Übung in drei Stufen

| Übung | Wie oft | Frage |
|---|---|---|
| Eine Datei zurückholen | monatlich | Geht es überhaupt? |
| Einen ganzen Server wiederherstellen | halbjährlich | Wie lange dauert es? |
| Mehrere Systeme in der richtigen Reihenfolge, einmal davon nur aus der Kopie auf `fern` | jährlich | Was brauchen wir zuerst? |

Die dritte Übung fördert oft Überraschendes zutage: Die Zugangsdaten zur Datensicherung liegen im Passwortmanager, und der läuft auf dem Server, der gerade wiederhergestellt werden soll.

## Datenbanken und ganze Maschinen

**Datenbanken** ändern ihre Dateien ständig. Wer sie im laufenden Betrieb kopiert, bekommt den Anfang von vorhin und das Ende von jetzt. Lass die Datenbank deshalb vorher selbst einen Auszug (dump) schreiben, mit `pg_dump` bei PostgreSQL oder `mariadb-dump` bei MariaDB. Lege ihn unter `/srv` ab, eine halbe Stunde vor der Sicherung, und sie nimmt ihn mit. Auch hier zählt das Ausbleiben: Ist der Auszug von gestern, stimmt etwas nicht.

**Ganze Maschinen** sichert Proxmox selbst. Das ersetzt die Sicherung der Daten nicht, spart aber bei einem Plattenschaden das Neuaufsetzen. Lege die Kopien auf ein Laufwerk, das nicht im selben Server steckt, hier unter `/mnt/sicherung` eingebunden:

```console
# pvesm add dir sicherung --path /mnt/sicherung --content backup \
    --prune-backups keep-daily=7,keep-weekly=4
# vzdump 231 --storage sicherung --mode snapshot --compress zstd
# pvesm list sicherung
```

`vzdump` arbeitet im laufenden Betrieb [4]. Zur Probe stellst du die Maschine unter einer freien Nummer wieder her. `--unique` gibt ihr eine neue Hardwareadresse, und `link_down=1` zieht ihr gleichsam das Netzkabel, damit nicht zwei Rechner mit derselben Adresse im Netz stehen. Den Dateinamen übernimmst du aus der Liste:

```console
# qmrestore sicherung:backup/vzdump-qemu-231-2026_12_24-02_30_00.vma.zst 931 --unique 1
# qm set 931 --name probe --net0 virtio,bridge=vmbr30,link_down=1
# qm start 931
```

Melde dich an der Konsole an und sieh nach den Daten. Danach verschwindet die Probe wieder mit `qm stop 931` und `qm destroy 931 --purge`. Sieh bei `destroy` zweimal auf die Nummer.

Läuft alles, kommt der nächtliche Auftrag dazu, entweder in der Weboberfläche unter *Datacenter, Backup* oder so:

```console
# pvesh create /cluster/backup --id nacht --schedule '02:30' --storage sicherung \
    --mode snapshot --compress zstd --vmid 201,231
```

> **Vorsicht:** Diese Kopien kann jeder löschen, der den Proxmox-Host übernimmt. Sie sind für den Plattenschaden da. Gegen Erpresser hilft die Kopie auf `fern`. Größere Umgebungen nehmen den Proxmox Backup Server, der eigene Rechte für das Löschen kennt. Er wurde für dieses Buch nicht ausprobiert.

**Und wenn das alles zu groß ist?** Ein Verein mit einem einzigen Rechner kommt mit zwei USB-Platten aus. Eine hängt nur während der Sicherung am Rechner, die andere liegt bei jemandem zu Hause, und am ersten jedes Monats wird getauscht. Eine Platte im Schrank kann niemand über das Netz löschen. Verschlüsselt sein muss sie trotzdem, denn Taschen gehen verloren.

## Übung: Der Schaden und der Weg zurück

**Teil A: Bauen (90 Minuten).** Richte `tresor` und den Zugang auf `web` ein. Lege vorher auf `web` Übungsdaten mit Prüfsummen an:

```console
web# groupadd -f p-nord
web# install -d -m 2775 -g p-nord /srv/projekte/nord
web# cd /srv/projekte/nord
web# for i in 1 2 3 4 5; do head -c 200000 /dev/urandom > plan$i.txt; done
web# sha256sum * > /root/summen.txt
```

Führe die drei Gegenproben aus Abschnitt @die-sicherung-einrichten aus und danach zweimal `pull-backup web`.

**Teil B: Der Schaden (10 Minuten).** Spiele Erpressungssoftware. Überschreibe drei Dateien mit Zufallsdaten, lösche die fünfte und lass die Sicherung noch einmal laufen, als wäre eine Nacht vergangen:

```console
web# for i in 1 2 3; do head -c 200000 /dev/urandom > plan$i.txt; done; rm plan5.txt
```

**Teil C: Zurück (30 Minuten).** Finde die letzte gute Version, stelle den Ordner wieder her und beweise es mit den Prüfsummen. Stoppe die Zeit vom ersten Befehl bis zum letzten `OK`.

**Teil D: Der Einbrecher auf `tresor` (45 Minuten).** Richte `fern` ein, kopiere alle Versionen dorthin und versuche dann von `tresor` aus, sie zu löschen. Halte fest, wie viele Versionen vorher und nachher da sind.

**Teil E: Der leere Ordner (15 Minuten).** Benenne auf `web` den Ordner `/srv/projekte` um in `/root/projekte-alt` und lass die Sicherung laufen. Was steht im Protokoll? Mache es danach rückgängig.

**Teil F: Papier (15 Minuten).** Schreibe eine Seite für den Umschlag: wo die Kopien liegen, beide Passwörter, die drei Befehle zum Zurückholen. Gib sie jemandem, der das Kapitel nicht kennt, und lass dir erklären, was die Person damit tun würde.

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Der zweite Lauf ohne Änderungen meldet `0 new, 0 changed, 5 unmodified`. Kommt `Permission denied`, prüfe zuerst die Rechte von `authorized_keys` und ob `sicherung` in der Gruppe `ssh-nutzer` ist.

**Teil B:** Die Meldung lautet jetzt `0 new, 3 changed, 1 unmodified`. Die gelöschte Datei erwähnt sie nicht, erst `restic diff` zeigt sie.

**Teil C:** `sha256sum -c /root/summen.txt` im Ordner `nord` muss fünfmal `OK` zeigen, und `ls -ld .` weiterhin `drwxrwsr-x` mit der Gruppe `p-nord`.

**Teil D:** Vorher und nachher stehen gleich viele Versionen in der Liste. Sind es weniger, fehlt `--append-only` in `ARGS`, oder der Dienst wurde nach der Änderung nicht neu gestartet.

**Teil E:** `FAILED web`. Die älteren Versionen sind unberührt, das Abbild ist leer. Beim nächsten guten Lauf füllt es sich wieder. Liegen bei dir noch andere Dateien unter `/srv`, schlägt die Prüfung nicht an. Dann verraten dir nur die Zahlen in der Meldung, dass etwas fehlt.

</details>

### So prüfst du deine Lösung

- Der Schlüssel von `tresor` kann auf `web` lesen, aber weder schreiben noch eine Befehlszeile öffnen.
- Von `web` aus erreichst du `tresor` nicht.
- Alle fünf Prüfsummen stimmen nach der Rücksicherung, und du kennst die Dauer.
- Der Löschversuch auf `fern` ist gescheitert, die Zahl der Versionen ist gleich geblieben.
- Eine misslungene Sicherung hinterlässt eine Zeile mit `FAILED`.
- Das Passwort liegt auf Papier außerhalb des Servers.

## Zusammenfassung

- Drei Kopien, zwei Speicherarten, ein anderer Ort, null Fehler bei der letzten Rücksicherung.
- Der Sicherungsrechner holt die Daten. Der Server hat keinen Weg zu ihm.
- Eine Kopie erlaubt über das Netz nur das Hinzufügen und wird von anderen Zugangsdaten geschützt.
- Ältere Versionen retten dich, wenn der Schaden schon mitgesichert wurde.
- Die Sicherung meldet Erfolg, Fehler und die Zahl der geänderten Dateien.
- Das Passwort der Sicherung liegt auf Papier.
- Nur eine geübte Rücksicherung ist eine Datensicherung.

### Kontrollfragen

1. Die Datensicherung liegt auf einem Netzlaufwerk, das am Server dauerhaft eingebunden ist. Was fehlt?
2. Warum darf der Schlüssel der Sicherung auf dem Server nicht schreiben, obwohl das die Rücksicherung bequemer machte?
3. Am Morgen meldet die Sicherung `OK web 12 new, 48000 changed`. Was tust du?
4. Warum räumt `fern` selbst auf und nicht `tresor`?
5. Eine Kundin verlangt die Löschung ihrer Daten. Müssen sie sofort aus allen Sicherungen verschwinden?

<details>
<summary>Antworten</summary>

1. Die Unabhängigkeit. Wer den Server beherrscht, erreicht auch die Sicherung. Es fehlt mindestens eine Kopie, die von dort nicht veränderbar ist, und eine an einem anderen Ort.
2. Wer `tresor` übernimmt, könnte sonst mit diesem Schlüssel auch alle Server verändern. Die Rücksicherung ist selten, der Schlüssel liegt jeden Tag dort.
3. Nachsehen, bevor die nächste Sicherung läuft. Vielleicht hat jemand einen großen Ordner umgezogen. Vielleicht wird gerade verschlüsselt. `restic diff` zeigt, welche Dateien es sind.
4. Dürfte `tresor` dort löschen, könnte es auch jemand, der `tresor` übernommen hat.
5. Im laufenden System löschst du sie. Aus den Sicherungen verschwinden sie nach der festgelegten Frist von selbst, hier nach 90 Tagen. Steht die Kennung auf der Löschliste, kehren sie auch bei einer Rücksicherung nicht zurück. Ob deine Frist kurz genug ist, musst du begründen können (Abschnitt @was-du-liefern-musst).

</details>

### Neue Begriffe

3-2-1-Regel, RPO, RTO, Deduplizierung, Nur-Hinzufügen, Rücksicherung. Kurze Erklärungen stehen im Glossar (Kapitel @glossar).

### Ausblick

Die Sicherung schreibt jetzt jede Nacht auf, ob sie gelungen ist. Noch liest das niemand. Das ändert Kapitel @ueberwachen, auch für Meldungen, die *ausbleiben*. Vorher geht es um das Konto, mit dem ein Einbrecher am meisten anrichten könnte: deines. Kapitel @zentrale-anmeldung teilt Administratorkonten so auf, dass ein übernommener Arbeitsplatz nicht das ganze Netz öffnet.

## Quellen {-}

1. Handbuchseite rrsync(1), rsync 3.5.0, <https://download.samba.org/pub/rsync/rrsync.1>
2. restic: rest-server, Version 0.13.0, Beschreibung der Optionen, <https://github.com/restic/rest-server/blob/v0.13.0/README.md>
3. restic: Handbuch, Version 0.18.0, Removing backup snapshots, Abschnitt „Security considerations in append-only mode“, <https://github.com/restic/restic/blob/v0.18.0/doc/060_forget.rst>
4. Proxmox VE: Handbuchseite vzdump(1), Version 9.3, <https://pve.proxmox.com/pve-docs/vzdump.1.html>

Nicht ausprobiert wurden die Kopie durch einen echten Tunnel, die Auszüge der Datenbanken, das Tauschen von USB-Platten und eine Rücksicherung auf echter Proxmox-Hardware.
