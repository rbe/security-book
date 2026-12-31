# Datensicherung, die niemand löschen kann

**Lernziel:** Nach diesem Kapitel kannst du eine Datensicherung bauen, die ein Einbrecher auf dem Server nicht löschen kann, und beweisen, dass sich daraus alles wiederherstellen lässt.

**Voraussetzungen:** Kapitel @lab, @office-backup, @keys-and-certificates, @setting-up-pf und @hardening-servers. Aus Kapitel @office-backup brauchst du die 3-2-1-Regel und die beiden Zahlen für Verlust und Dauer.

> **Zum Stand:** Alle Befehle zwischen `web`, `vault` und `offsite` liefen im Dezember 2026 auf Debian 13 mit restic 0.18.0, rest-server 0.13.0 und rsync 3.5.0, allerdings in einem Nachbau des Labornetzes mit `fw` auf OpenBSD 8.0 und nicht auf Proxmox. Die Befehle für ganze Maschinen liefen mit Proxmox VE 9.3 in einem Container, mit einer Testplatte statt eines echten Servers. Nicht ausprobiert wurden die Kopie durch einen echten Tunnel, die Auszüge der Datenbanken und eine Rücksicherung auf echter Proxmox-Hardware.

## Drei Klicks {#three-clicks}

Jonas ist stolz auf seine Sicherung. Das NAS holt jede Nacht die Projekte, und freitags geht eine Platte mit der Chefin nach Hause. Er erzählt davon einer Freundin, die beruflich Netze prüft.

„Schön“, sagt sie. „Dann lösch sie mal.“

Sie bittet ihn, sich an seinen Rechner zu setzen und so zu tun, als säße dort jemand anderes. Der Server gehört diesem Jemand nach einer Minute, denn Jonas' Schlüssel liegt ja da. Und das NAS? Jonas öffnet den Browser, und der füllt das Passwort freundlicherweise selbst aus. Ein Klick auf den Ordner, ein Klick auf „Versionen“, ein Klick auf „Alle löschen“. Vor dem vierten nimmt er die Hand von der Maus.

Bleibt die Platte bei der Chefin. Sie ist vom Freitag, und heute ist Donnerstag. Zwölf Leute mal vier Tage.

## Was der neue Fall verlangt {#what-the-new-case-demands}

Für viele Büros ist eine verlorene Woche ein Ärgernis, das sie überstehen. Betreibst du mehrere Server oder wäre eine Woche zu viel, brauchst du eine Kopie, die *jeden Tag* entsteht und die trotzdem niemand löschen kann, auch du nicht. Sie muss vom laufenden System aus **nicht veränderbar** (immutable) sein.

| Was geschieht | Kopie auf demselben Server | Kopie auf eigenem Rechner im Haus | Kopie an anderem Ort, nur Hinzufügen |
|---|---|---|---|
| Jemand löscht einen Ordner | hilft | hilft | hilft |
| Die Platte des Servers stirbt | verloren | hilft | hilft |
| Erpresser übernehmen den Server | verloren | hilft, wenn der Server keinen Weg dorthin hat | hilft |
| Erpresser übernehmen auch den Sicherungsrechner | verloren | verloren | hilft |
| Das Haus brennt | verloren | verloren | hilft |

Die rechte Spalte ist das Neue in diesem Kapitel. Vorher machst du aus der mittleren mehr, als ein NAS von sich aus bietet: Der eigene Rechner im Haus prüft jede Nacht, was er geholt hat, und meldet auch, wenn nichts da war.

## Holen statt bringen {#fetch-instead-of-deliver}

Wie das NAS in Kapitel @office-backup *holt* auch hier der Sicherungsrechner die Daten ab (pull). Der Server besitzt keinen Schlüssel und keinen erlaubten Weg zurück. Neu ist der zweite Schritt: Von dort geht eine weitere Kopie an einen Rechner, der nur annimmt.

![Der Rechner vault holt Daten von web und schickt neue Versionen an offsite, das nur Hinzufügen erlaubt](../images/backup-path.de.svg)

*Abbildung: Jede Verbindung beginnt beim Sicherungsrechner. Die roten Wege gibt es nicht.*

Drei Rechner spielen mit:

| Rechner | Adresse im Labor | Aufgabe |
|---|---|---|
| `web` | 10.10.30.10 | hat die Daten |
| `vault` | 10.10.10.40 | holt sie jede Nacht und bewahrt alle Versionen 90 Tage auf |
| `offsite` | 10.10.10.41 | nimmt eine zweite Kopie an und gibt niemandem das Recht, sie über das Netz zu löschen |

Eine neue Firewallregel brauchst du im Labor nicht. Regel 3 erlaubt SSH vom LAN zu `web`, und die Gegenrichtung ist seit Kapitel @setting-up-pf gesperrt. Im echten Netz steht `vault` in der Technikverwaltung, und in die Regelmatrix kommt ein Eintrag von dort zu den Servern. `offsite` steht dort in der Zweigstelle oder bei der Chefin im Keller und ist nur durch den Tunnel aus Kapitel @vpn erreichbar, auf einem einzigen Port. Im Labor liegt er der Einfachheit halber im selben Netz.

### Die beiden Rechner anlegen

`vault` und `offsite` entstehen aus der Vorlage aus Abschnitt @building-the-lab. Sie hängen zunächst an `vmbr0`, weil sie noch Programme laden:

```console {on="Proxmox VE"}
# qm clone 900 213 --name vault --full
# qm clone 900 214 --name offsite --full
# qm start 213 && qm start 214
```

Installiere auf `vault` das Programm `restic`, auf `offsite` zusätzlich die Gegenstelle und ein Werkzeug für Passwortdateien, und schalte beide danach aus:

```console {on="vault/offsite, Debian 13"}
vault# apt update && apt install restic
offsite#   apt update && apt install restic restic-rest-server apache2-utils sudo
```

Dann ziehen sie ins Labor um. Adresse, Name und SSH-Schlüssel änderst du wie in Abschnitt @building-the-lab, Schritt 4:

```console {on="Proxmox VE"}
# qm set 213 --net0 virtio,bridge=vmbr10
# qm set 214 --net0 virtio,bridge=vmbr10
```

Gib `offsite` ein eigenes Administratorpasswort, das auf keinem anderen Rechner gilt. Käme man mit den Zugangsdaten von `vault` auch auf `offsite`, wäre die zweite Kopie wertlos.

## Die Sicherung einrichten {#setting-up-the-backup}

### Auf `web`: ein Konto, das nur lesen kann

Die Sicherung muss jede Datei lesen dürfen, auch fremde. Sie braucht also Administratorrechte, und ein solcher Zugang wäre ein Geschenk für jeden, der `vault` übernimmt. Deshalb bekommt das Konto genau einen Befehl: `rrsync` mit `-ro`. Das kleine Programm kommt mit `rsync` und lässt nur Lesen zu, nur unterhalb des genannten Ordners [1].

Erzeuge zuerst auf `vault` als `root` einen eigenen Schlüssel. Er bleibt ohne Passwort, denn nachts um zwei tippt niemand eines ein:

```console {on="vault, Debian 13"}
vault# ssh-keygen -t ed25519 -f /root/.ssh/id_backup -N "" -C vault
```

Lege dann auf `web` das Konto an. Die Zeile mit `usermod` brauchst du, wenn du in Abschnitt @the-seven-steps den Zugang auf die Gruppe `ssh-users` beschränkt hast. Fehlt `sudo` auf `web`, installiere es wie jedes andere Programm in der Vorlage aus Abschnitt @building-the-lab.

```console {on="web, Debian 13"}
web# useradd --create-home --shell /bin/sh backup-reader
web# usermod -aG ssh-users backup-reader
web# visudo -f /etc/sudoers.d/backup-reader
```

In die Datei kommen zwei Zeilen. Die erste reicht den Wunsch des Gegenübers an `rrsync` weiter, damit es ihn prüfen kann:

```text {on="web, Debian 13" file="/etc/sudoers.d/backup-reader"}
Defaults:backup-reader env_keep += "SSH_ORIGINAL_COMMAND"
backup-reader ALL=(root) NOPASSWD: /usr/bin/rrsync -ro /srv
```

Nun der öffentliche Schlüssel. Schreibe in `/home/backup-reader/.ssh/authorized_keys` alles in *eine* Zeile:

```text {on="web, Debian 13" file="/home/backup-reader/.ssh/authorized_keys"}
restrict,from="10.10.10.40",command="sudo /usr/bin/rrsync -ro /srv" ssh-ed25519 AAAA... vault
```

`restrict` schaltet Tunnel, Weiterleitungen und Terminal ab, `from` lässt nur `vault` zu, und `command` ersetzt jeden gewünschten Befehl durch den einen erlaubten. Der Ordner und die Datei gehören dem Konto, und niemand sonst darf hineinschreiben:

```console {on="web, Debian 13"}
web# chown -R backup-reader:backup-reader /home/backup-reader/.ssh
web# chmod 700 /home/backup-reader/.ssh
web# chmod 600 /home/backup-reader/.ssh/authorized_keys
```

### Auf `vault`: die Gegenprobe zuerst

Damit `ssh web` das richtige Konto und den richtigen Schlüssel nimmt, kommt in `/root/.ssh/config`:

```text {on="vault, Debian 13" file="/root/.ssh/config"}
Host web
    HostName 10.10.30.10
    User backup-reader
    IdentityFile /root/.ssh/id_backup
```

Lege auf `web` einen Ordner mit Übungsdaten an, damit es etwas zu holen gibt (siehe Teil A der Übung). Prüfe dann, was der Schlüssel kann und was er nicht kann:

```console {on="vault, Debian 13"}
vault# rsync web:/projects/north/
drwxrwsr-x          4,096 2026/12/24 09:04:04 .
-rw-r--r--        200,000 2026/12/24 09:04:04 plan1.txt
...
vault# rsync /etc/hostname web:/projects/
/usr/bin/rrsync error: sending to read-only server is not allowed
vault# ssh -T web
/usr/bin/rrsync error: Not invoked via sshd
```

Lesen geht, Schreiben nicht, und eine Befehlszeile gibt es auch nicht. Der Pfad beginnt bei `/projects`, weil `rrsync` den Ordner `/srv` für die ganze Welt ausgibt.

> **Praxistipp:** Meldet SSH nach einigen Fehlversuchen plötzlich `Connection reset by peer`, hat sich nichts verschlimmert. Der Server von Debian 13 sperrt eine Adresse nach mehreren gescheiterten Anmeldungen für kurze Zeit. Behebe die Ursache und warte eine Minute.

### Versionen aufbewahren mit restic

Eine Kopie allein genügt nicht. Verschlüsselt die Erpressungssoftware am Montag die Daten, holt die Sicherung in der Nacht zum Dienstag brav die verschlüsselten. Du brauchst also ältere Stände. `restic` kennst du von der USB-Platte aus Kapitel @office-backup: Es legt bei jedem Lauf eine neue Version an, verschlüsselt sie und speichert gleiche Teile nur einmal. Hier läuft es auf `vault`.

```console {on="vault, Debian 13, restic"}
vault# mkdir -m 700 /srv/image
vault# (umask 077; openssl rand -base64 24 > /root/restic-password)
vault# export RESTIC_REPOSITORY=/srv/restic RESTIC_PASSWORD_FILE=/root/restic-password
vault# restic init
created restic repository 4c93c2addd at /srv/restic
```

> **Vorsicht:** Ohne das Passwort ist die Sicherung verloren, und `restic` sagt das beim Anlegen auch selbst. Es kommt auf dasselbe Blatt im Umschlag wie das Passwort der USB-Platte.

Verschlüsselt sind nur die Versionen unter `/srv/restic`. Das Abbild daneben ist eine gewöhnliche Kopie aller Dateien. Verschlüssele deshalb die ganze Platte von `vault` (Abschnitt @the-seven-steps, Schritt 6).

### Das Skript

Speichere es auf `vault` als `/usr/local/bin/pull-backup` und mache es mit `chmod 755` ausführbar:

```sh {on="vault, Debian 13, restic" file="/usr/local/bin/pull-backup"}
#!/bin/sh
# Pulls the data of one host, stores a new version, deletes versions older than 90 days
set -eu
host=$1
export RESTIC_REPOSITORY=/srv/restic RESTIC_PASSWORD_FILE=/root/restic-password
trap 'rc=$?; [ $rc -eq 0 ] || logger -s -t backup "FAILED $host"' EXIT

rsync -a --delete --numeric-ids "$host:/" "/srv/image/$host/"
# An empty source is a mistake, not a backup
find "/srv/image/$host" -type f | grep -q .
report=$(restic backup --tag "$host" "/srv/image/$host")
restic forget --quiet --tag "$host" --keep-within 90d --prune
restic check --quiet --read-data-subset=5%
logger -s -t backup "OK $host $(echo "$report" | sed -n 's|  *| |g; s|^Files: ||p')"
```

Drei Entscheidungen stecken darin:

- **Jeder Fehler bricht ab und meldet sich.** `set -e` beendet das Skript beim ersten Fehler, und `trap` schreibt dann `FAILED` ins Protokoll. Die Zeile mit `find` hätte Jonas acht Monate früher Bescheid gegeben (Abschnitt @eight-months-of-success).
- **Nach 90 Tagen wird gelöscht.** Diese Frist steht im Löschkonzept aus Abschnitt @what-you-have-to-deliver. Eine Sicherung, die nie etwas vergisst, bricht jedes Löschversprechen. Spielst du einen alten Stand zurück, dann lösche anschließend noch einmal, was seitdem gelöscht werden musste.
- **Bei jedem Lauf wird geprüft.** `restic check` liest fünf Prozent der gespeicherten Daten und vergleicht ihre Prüfsummen. So fällt eine sterbende Platte auf, bevor du sie brauchst.

Probiere beide Ausgänge aus, den guten und den schlechten:

```console {on="vault, Debian 13"}
vault# pull-backup web
<13>Dec 24 09:04:08 backup: OK web 5 new, 0 changed, 0 unmodified
vault# pull-backup nohost
ssh: Could not resolve hostname nohost: Name or service not known
...
<13>Dec 24 09:02:00 backup: FAILED nohost
```

Erst danach übernimmt `cron` die Arbeit. Eine Zeile in `/etc/cron.d/backup` genügt:

```text {on="vault, Debian 13"}
0 2 * * * root /usr/local/bin/pull-backup web
```

Die Zahlen in der Erfolgsmeldung gehören zum Alarm. Ein Büro ändert am Tag vielleicht fünfzig Dateien. Lege eine Grenze fest, ab der du nachsiehst, zum Beispiel tausend. Billiger ist eine Angriffserkennung kaum zu haben.

## Die zweite Kopie: nur hinzufügen {#the-second-copy-append-only}

Wer `vault` übernimmt, kann dort alles löschen. Die zweite Kopie liegt deshalb bei einem Dienst, der über das Netz nur zwei Dinge erlaubt: lesen und **Nur-Hinzufügen** (append-only). `restic` bringt dafür eine passende Gegenstelle mit, den `rest-server` [2].

Auf `offsite` braucht er einen Ordner, ein Zertifikat und eine Passwortdatei:

```console {on="offsite, Debian 13, restic"}
offsite# install -d -m 700 -o restic-rest-server -g restic-rest-server /srv/offsite
offsite# cd /etc/restic-rest-server
offsite# openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes \
    -days 730 -subj "/CN=offsite" -addext "subjectAltName=IP:10.10.10.41" \
    -keyout offsite.key -out offsite.crt
offsite# chgrp restic-rest-server offsite.key && chmod 640 offsite.key
offsite# htpasswd -nB vault > users.htpasswd
```

`htpasswd` fragt nach einem neuen Passwort. Es ist ein anderes als das von `restic`: Dieses hier öffnet nur die Tür, jenes entschlüsselt die Daten. In `/etc/default/restic-rest-server` steht danach:

```text {on="offsite, Debian 13, restic" file="/etc/default/restic-rest-server"}
LISTEN=10.10.10.41:8000
BACKUP_DIR=/srv/offsite
ARGS="--append-only --private-repos --htpasswd-file /etc/restic-rest-server/users.htpasswd --tls --tls-cert /etc/restic-rest-server/offsite.crt --tls-key /etc/restic-rest-server/offsite.key"
```

Schalte den Dienst ein und prüfe, ob er lauscht:

```console {on="offsite, Debian 13, restic"}
offsite# systemctl enable restic-rest-server
offsite# systemctl restart restic-rest-server
offsite# ss -tln | grep 8000
LISTEN 0      4096     10.10.10.41:8000       0.0.0.0:*
```

Bringe `offsite.crt` (und *nur* diese Datei) nach `/root/offsite.crt` auf `vault`. Die Zugangsdaten kommen dort in `/root/offsite.env`, lesbar allein für `root`:

```sh {on="vault, Debian 13, restic" file="/root/offsite.env"}
export RESTIC_REPOSITORY=rest:https://10.10.10.41:8000/vault/
export RESTIC_REST_USERNAME=vault RESTIC_REST_PASSWORD=THE-NEW-PASSWORD
export RESTIC_CACERT=/root/offsite.crt RESTIC_PASSWORD_FILE=/root/restic-password
```

Beim Anlegen übernimmt der zweite Speicher die Einstellungen des ersten. Nur dann erkennt `restic`, welche Teile schon da sind:

```console {on="vault, Debian 13, restic"}
vault# . /root/offsite.env
vault# restic init --from-repo /srv/restic \
    --from-password-file /root/restic-password --copy-chunker-params
```

Das zweite Skript, `/usr/local/bin/copy-backup`, ist kurz:

```sh {on="vault, Debian 13, restic" file="/usr/local/bin/copy-backup"}
#!/bin/sh
# Copies new versions to the second backup host, which only accepts additions
set -eu
. /root/offsite.env
trap 'rc=$?; [ $rc -eq 0 ] || logger -s -t backup "FAILED copy to offsite"' EXIT

restic copy --quiet --from-repo /srv/restic --from-password-file /root/restic-password
logger -s -t backup "OK copy to offsite"
```

Die Zeile für `cron` lautet jetzt:

```text {on="vault, Debian 13" file="/etc/cron.d/backup"}
0 2 * * * root /usr/local/bin/pull-backup web && /usr/local/bin/copy-backup
```

### Der Beweis: als Einbrecher löschen

Stell dir vor, du hättest `vault` übernommen. Alle Zugangsdaten liegen vor dir. Versuche, die Versionen auf `offsite` bis auf die letzte zu löschen:

```console {on="vault, Debian 13, restic"}
vault# . /root/offsite.env
vault# restic forget --keep-last 1 --prune
...
Fatal: unexpected HTTP response (403): 403 Forbidden
vault# restic snapshots --compact
...
5 snapshots
```

Alle fünf sind noch da. Verlass dich auf die Liste und nicht auf den Rückgabewert: `restic forget` mit einer einzelnen Nummer meldete im Test dieselbe Absage, endete aber mit „erfolgreich“.

### Und wer räumt dort auf?

Auch auf `offsite` gilt die Frist von 90 Tagen, und `vault` darf dort ja nicht löschen. Das muss `offsite` selbst tun, einmal im Monat und mit einer eigenen Kopie des Passworts. Die Datei gehört dem Dienstkonto und ist nur für dieses lesbar:

```console {on="offsite, Debian 13, restic"}
offsite# sudo -u restic-rest-server restic -r /srv/offsite/vault --no-cache \
    --password-file /etc/restic-rest-server/password forget --keep-within 90d --prune
```

Damit kann `offsite` die Daten auch lesen. Steht er bei Fremden, ist das ein zu hoher Preis. Dann räumst du von Hand auf und tippst das Passwort jedes Mal ein.

> **Vorsicht:** Nimm hier `--keep-within` und keine Regel, die Stückzahlen behält. Ein Einbrecher auf `vault` darf ja hinzufügen. Er könnte hundert wertlose Versionen anlegen und warten, bis dein eigenes Aufräumen mit `--keep-last 90` die echten entfernt. Das Handbuch von `restic` warnt genau davor [3].

## Zurück auf den Server {#back-onto-the-server}

Mit denselben Befehlen wie im kleinen Büro suchst du die letzte gute Version. Neu ist der Weg der Daten zurück auf den Server. In diesem Beispiel sind seit gestern Dateien beschädigt, und eine fehlt:

```console {on="vault, Debian 13, restic"}
vault# export RESTIC_REPOSITORY=/srv/restic RESTIC_PASSWORD_FILE=/root/restic-password
vault# restic snapshots --compact
ID        Time                 Host    Tags    Size
----------------------------------------------------------
df6474d4  2026-12-24 09:04:05  vault  web     976.562 KiB
91a31b8c  2026-12-24 09:04:10  vault  web     976.562 KiB
45872658  2026-12-24 09:04:14  vault  web     781.250 KiB
```

Die neueste Version ist kleiner als die anderen. `restic diff` zeigt, was sich geändert hat (`M`) und was fehlt (`-`), und `restic find`, in welcher Version die fehlende Datei noch steckt:

```console {on="vault, Debian 13, restic"}
vault# restic diff 91a31b8c 45872658
M    /srv/image/web/projects/north/plan1.txt
M    /srv/image/web/projects/north/plan2.txt
M    /srv/image/web/projects/north/plan3.txt
-    /srv/image/web/projects/north/plan5.txt
...
vault# restic find plan5.txt
Found matching entries in snapshot 91a31b8c from 2026-12-24 09:04:10
/srv/image/web/projects/north/plan5.txt
...
```

Also `91a31b8c`. Packe den Ordner mit allen Besitzern und Rechten in ein Archiv:

```console {on="vault, Debian 13, restic"}
vault# restic dump 91a31b8c:/srv/image/web/projects / > /root/projects.tar
```

Der Schlüssel der Sicherung darf auf `web` nichts schreiben, und dabei bleibt es auch jetzt. Bringe das Archiv mit deinem persönlichen Konto hinüber und packe es dort als `root` aus:

```console {on="web, Debian 13"}
web# tar --numeric-owner -xpf projects.tar -C /srv/projects north
```

Gib beim Auspacken den Projektordner `north` an und sichere im Schritt davor den Ordner *darüber*. Sonst kommen zwar die Dateien zurück, aber der Ordner selbst verliert seine Gruppe und das Setgid aus Abschnitt @a-share-with-group-permissions.

Nach einem Einbruch spielst du nichts auf den alten Server zurück. Du setzt ihn neu auf und holst nur die Daten. Welche Schritte davor liegen, steht in Kapitel @responding.

### Üben mit Servern

Zu den drei Stufen aus Abschnitt @getting-it-back kommen zwei hinzu:

| Übung | Wie oft | Frage |
|---|---|---|
| Einen ganzen Server wiederherstellen | halbjährlich | Wie lange dauert es? |
| Mehrere Systeme in der richtigen Reihenfolge, einmal davon nur aus der Kopie auf `offsite` | jährlich | Was brauchen wir zuerst? |

Bei der zweiten zeigt sich, wer von wem abhängt. Der Dateiserver fragt vielleicht `accounts` nach den Benutzern (Kapitel @central-login), und `accounts` ist als Letzter auf der Liste.

## Datenbanken und ganze Maschinen {#databases-and-whole-machines}

**Datenbanken** kopierst du nicht im laufenden Betrieb, das gilt hier wie im Büro (Kapitel @office-backup). Lass die Datenbank vorher selbst einen Auszug (dump) schreiben, mit `pg_dump` bei PostgreSQL oder `mariadb-dump` bei MariaDB. Lege ihn unter `/srv` ab, eine halbe Stunde vor der Sicherung, und sie nimmt ihn mit. Auch hier zählt das Ausbleiben: Ist der Auszug von gestern, stimmt etwas nicht.

**Ganze Maschinen** sichert Proxmox selbst. Das ersetzt die Sicherung der Daten nicht, spart aber bei einem Plattenschaden das Neuaufsetzen. Lege die Kopien auf ein Laufwerk, das nicht im selben Server steckt, hier unter `/mnt/backup` eingebunden:

```console {on="Proxmox VE"}
# pvesm add dir backup-disk --path /mnt/backup --content backup \
    --prune-backups keep-daily=7,keep-weekly=4
# vzdump 231 --storage backup-disk --mode snapshot --compress zstd
# pvesm list backup-disk
```

`vzdump` arbeitet im laufenden Betrieb [4]. Zur Probe stellst du die Maschine unter einer freien Nummer wieder her. `--unique` gibt ihr eine neue Hardwareadresse, und `link_down=1` zieht ihr gleichsam das Netzkabel, damit nicht zwei Rechner mit derselben Adresse im Netz stehen. Den Dateinamen übernimmst du aus der Liste:

```console {on="Proxmox VE"}
# qmrestore backup-disk:backup/vzdump-qemu-231-2026_12_24-02_30_00.vma.zst 931 --unique 1
# qm set 931 --name trial --net0 virtio,bridge=vmbr30,link_down=1
# qm start 931
```

Melde dich an der Konsole an und sieh nach den Daten. Danach verschwindet die Probe wieder mit `qm stop 931` und `qm destroy 931 --purge`. Sieh bei `destroy` zweimal auf die Nummer.

Läuft alles, kommt der nächtliche Auftrag dazu, entweder in der Weboberfläche unter *Datacenter, Backup* oder so:

```console {on="Proxmox VE"}
# pvesh create /cluster/backup --id nightly --schedule '02:30' --storage backup-disk \
    --mode snapshot --compress zstd --vmid 201,231
```

> **Vorsicht:** Diese Kopien kann jeder löschen, der den Proxmox-Host übernimmt. Sie sind für den Plattenschaden da. Gegen Erpresser hilft die Kopie auf `offsite`. Größere Umgebungen nehmen den Proxmox Backup Server, der eigene Rechte für das Löschen kennt. Er wurde für dieses Buch nicht ausprobiert.

## Übung: Der Schaden und der Weg zurück

**Teil A: Bauen (90 Minuten).** Richte `vault` und den Zugang auf `web` ein. Lege vorher auf `web` Übungsdaten mit Prüfsummen an:

```console {on="web, Debian 13"}
web# groupadd -f p-north
web# install -d -m 2775 -g p-north /srv/projects/north
web# cd /srv/projects/north
web# for i in 1 2 3 4 5; do head -c 200000 /dev/urandom > plan$i.txt; done
web# sha256sum * > /root/sums.txt
```

Führe die drei Gegenproben aus Abschnitt @setting-up-the-backup aus und danach zweimal `pull-backup web`.

**Teil B: Der Schaden (10 Minuten).** Spiele Erpressungssoftware. Überschreibe drei Dateien mit Zufallsdaten, lösche die fünfte und lass die Sicherung noch einmal laufen, als wäre eine Nacht vergangen:

```console {on="web, Debian 13"}
web# for i in 1 2 3; do head -c 200000 /dev/urandom > plan$i.txt; done; rm plan5.txt
```

**Teil C: Zurück (30 Minuten).** Finde die letzte gute Version, stelle den Ordner wieder her und beweise es mit den Prüfsummen. Stoppe die Zeit vom ersten Befehl bis zum letzten `OK`.

**Teil D: Der Einbrecher auf `vault` (45 Minuten).** Richte `offsite` ein, kopiere alle Versionen dorthin und versuche dann von `vault` aus, sie zu löschen. Halte fest, wie viele Versionen vorher und nachher da sind.

**Teil E: Der leere Ordner (15 Minuten).** Benenne auf `web` den Ordner `/srv/projects` um in `/root/projects-old` und lass die Sicherung laufen. Was steht im Protokoll? Mache es danach rückgängig.

**Teil F: Papier (15 Minuten).** Ergänze die Seite im Umschlag: wo `offsite` steht, wer das Administratorpasswort dafür hat, beide Passwörter und die Befehle, mit denen ein ganzer Server zurückkommt. Lies sie laut vor. Kommt ein Schritt vor, den nur du verstehst, schreib ihn aus.

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Der zweite Lauf ohne Änderungen meldet `0 new, 0 changed, 5 unmodified`. Kommt `Permission denied`, prüfe zuerst die Rechte von `authorized_keys` und ob `backup-reader` in der Gruppe `ssh-users` ist.

**Teil B:** Die Meldung lautet jetzt `0 new, 3 changed, 1 unmodified`. Die gelöschte Datei erwähnt sie nicht, erst `restic diff` zeigt sie.

**Teil C:** `sha256sum -c /root/sums.txt` im Ordner `north` muss fünfmal `OK` zeigen, und `ls -ld .` weiterhin `drwxrwsr-x` mit der Gruppe `p-north`.

**Teil D:** Vorher und nachher stehen gleich viele Versionen in der Liste. Sind es weniger, fehlt `--append-only` in `ARGS`, oder der Dienst wurde nach der Änderung nicht neu gestartet.

**Teil E:** `FAILED web`. Die älteren Versionen sind unberührt, das Abbild ist leer. Beim nächsten guten Lauf füllt es sich wieder. Liegen bei dir noch andere Dateien unter `/srv`, schlägt die Prüfung nicht an. Dann verraten dir nur die Zahlen in der Meldung, dass etwas fehlt.

</details>

### So prüfst du deine Lösung

- Der Schlüssel von `vault` kann auf `web` lesen, aber weder schreiben noch eine Befehlszeile öffnen.
- Von `web` aus erreichst du `vault` nicht.
- Alle fünf Prüfsummen stimmen nach der Rücksicherung, und du kennst die Dauer.
- Der Löschversuch auf `offsite` ist gescheitert, die Zahl der Versionen ist gleich geblieben.
- Eine misslungene Sicherung hinterlässt eine Zeile mit `FAILED`.
- Das Passwort liegt auf Papier außerhalb des Servers.

## Zusammenfassung

- Eine Sicherung, die du mit deinen eigenen Passwörtern löschen kannst, kann auch ein Einbrecher löschen.
- Der Sicherungsrechner holt die Daten. Der Server hat keinen Weg zu ihm.
- Eine Kopie erlaubt über das Netz nur das Hinzufügen und wird von anderen Zugangsdaten geschützt.
- Ältere Versionen retten dich, wenn der Schaden schon mitgesichert wurde.
- Die Sicherung meldet Erfolg, Fehler und die Zahl der geänderten Dateien.
- Das Passwort der Sicherung liegt auf Papier.
- Auch der Weg zurück auf den Server wird geübt, mit Prüfsummen und Stoppuhr.

### Kontrollfragen

1. Das NAS im Büro holt die Daten schon selbst ab. Wogegen hilft `offsite`, wogegen das NAS nicht hilft?
2. Warum darf der Schlüssel der Sicherung auf dem Server nicht schreiben, obwohl das die Rücksicherung bequemer machte?
3. Am Morgen meldet die Sicherung `OK web 12 new, 48000 changed`. Was tust du?
4. Warum räumt `offsite` selbst auf und nicht `vault`?
5. `vault` ist abgebrannt, `offsite` steht noch. Was brauchst du, um an die Daten zu kommen, und wo liegt es?

<details>
<summary>Antworten</summary>

1. Gegen jemanden, der auch das NAS oder den Sicherungsrechner verwaltet. Dort kann er alles löschen, auf `offsite` über das Netz nur hinzufügen. Steht `offsite` in einem anderen Haus, hilft er außerdem gegen das Feuer.
2. Wer `vault` übernimmt, könnte sonst mit diesem Schlüssel auch alle Server verändern. Die Rücksicherung ist selten, der Schlüssel liegt jeden Tag dort.
3. Nachsehen, bevor die nächste Sicherung läuft. Vielleicht hat jemand einen großen Ordner umgezogen. Vielleicht wird gerade verschlüsselt. `restic diff` zeigt, welche Dateien es sind.
4. Dürfte `vault` dort löschen, könnte es auch jemand, der `vault` übernommen hat.
5. Die Adresse von `offsite`, das Passwort der Sicherung und die Zugangsdaten des `rest-server`. Alles drei lag auch auf `vault`. Deshalb stehen sie auf dem Blatt im Umschlag, und der liegt nicht im selben Haus wie `vault`.

</details>

### Neue Begriffe

Nur-Hinzufügen. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Die Sicherung schreibt jetzt jede Nacht auf, ob sie gelungen ist. Noch liest das niemand. Das ändert Kapitel @monitoring, auch für Meldungen, die *ausbleiben*. Vorher geht es um das Konto, mit dem ein Einbrecher am meisten anrichten könnte: deines. Kapitel @central-login teilt Administratorkonten so auf, dass ein übernommener Arbeitsplatz nicht das ganze Netz öffnet.

## Quellen {-}

1. Handbuchseite rrsync(1), rsync 3.5.0, <https://download.samba.org/pub/rsync/rrsync.1>
2. restic: rest-server, Version 0.13.0, Beschreibung der Optionen, <https://github.com/restic/rest-server/blob/v0.13.0/README.md>
3. restic: Handbuch, Version 0.18.0, Removing backup snapshots, Abschnitt „Security considerations in append-only mode“, <https://github.com/restic/restic/blob/v0.18.0/doc/060_forget.rst>
4. Proxmox VE: Handbuchseite vzdump(1), Version 9.3, <https://pve.proxmox.com/pve-docs/vzdump.1.html>

<!-- translated from 0e5972a72c23bcecaa9e61f224be7ff48b8b27c2 -->
