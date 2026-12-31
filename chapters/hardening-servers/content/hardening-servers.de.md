# Server härten

**Lernziel:** Nach diesem Kapitel kannst du einen Server nach einer Checkliste härten, die Verbesserung messen, eine Host-Firewall mit nftables schreiben und eine Freigabe bauen, in der jede Gruppe nur ihr eigenes Projekt ändern darf.

**Voraussetzungen:** Kapitel @keys-and-certificates, @host-firewalls und @setting-up-pf. Arbeitsplätze, Telefone und E-Mail behandelt Kapitel @workplaces.

> **Zum Stand:** Die gezeigte Ausgabe von Lynis stammt aus Version 3.0.9 auf einer Ubuntu-Testmaschine. Freigabe und Rechte aus Abschnitt @a-share-with-group-permissions wurden mit Samba 4.22 auf Debian 13 geprüft. Der Wecker aus Abschnitt @changing-with-a-way-back lief auf Debian 13.

## Dreimal dasselbe Passwort {#the-same-password-three-times}

In der Fallstudie aus Kapitel @university-network entschied ein kleines Detail über das Ausmaß des Schadens [1]. Auf drei Servern gab es ein lokales Administratorkonto. Es stammte von jemandem, der längst nicht mehr dort arbeitete, das Passwort war schwach und auf allen dreien gleich. Wer es auf dem ersten fand, hatte die anderen zwei umsonst.

Keine Firewall hätte daran etwas geändert. **Härtung** (hardening) heißt, einem System alles zu nehmen, was es nicht braucht, und den Rest so einzustellen, dass ein Fehler möglichst wenig Folgen hat. Das lässt sich in eine Liste fassen, und eine Liste lässt sich abarbeiten, messen und wiederholen.

## Angriffsfläche und minimale Rechte {#attack-surface-and-least-privilege}

Zwei Begriffe tragen das ganze Kapitel.

Die **Angriffsfläche** (attack surface) ist die Summe aller Stellen, an denen jemand ansetzen könnte: offene Ports, installierte Programme, Benutzerkonten, Dateien mit zu weiten Rechten. Ein Programm, das nicht installiert ist, hat keine Schwachstelle und braucht kein Update.

![Vor und nach der Härtung: Aus vielen Zugängen werden wenige](../images/attack-surface.de.svg)

*Abbildung: Dasselbe System vor und nach der Härtung. Kein einzelner Schritt ist groß, die Summe schon.*

**Minimale Rechte** (least privilege) heißt: Jeder Mensch und jedes Programm bekommt genau das, was für die Aufgabe nötig ist. Dann bleibt ein Einbruch klein. Um mehr zu bekommen, muss der Angreifer eine weitere Hürde nehmen, die **Rechteausweitung** (privilege escalation), und die kostet Zeit und hinterlässt Spuren.

## Die sieben Schritte {#the-seven-steps}

Die Reihenfolge ist nach Nutzen sortiert. Wer nach Schritt 3 aufhören muss, hat trotzdem viel erreicht.

### Schritt 1: Aktuell halten

Die meisten erfolgreichen Angriffe auf Server nutzen bekannte Lücken, für die es längst eine Korrektur gibt. Zwischen Bekanntwerden und Ausnutzung liegen nach den Zahlen aus Kapitel @risks oft nur noch Tage. Deshalb müssen Sicherheitsupdates von selbst laufen.

| System | Automatische Sicherheitsupdates |
|---|---|
| Debian, Ubuntu | `apt install unattended-upgrades`, dann `dpkg-reconfigure -plow unattended-upgrades` |
| Fedora, Red Hat | `dnf install dnf-automatic`, dann den zugehörigen Timer einschalten |
| OpenBSD | `syspatch` per `cron` melden lassen, einspielen mit einem kurzen Blick |
| Windows | Windows Update, in Firmen zentral gesteuert |
| macOS | Automatische Updates, „Sicherheitsmaßnahmen installieren“ einschalten |

Zwei Dinge gehen dabei regelmäßig schief. Ein neuer Kernel wirkt erst nach einem **Neustart**. Auf Debian verrät die Datei `/var/run/reboot-required`, dass einer aussteht. Und Programme, die du *nicht* über die Paketverwaltung installiert hast, aktualisiert niemand für dich. Führe eine Liste davon, auch von Containern.

### Schritt 2: Weglassen

Du kennst das Vorgehen aus Kapitel @network-and-command-line: lauschende Dienste auflisten, fünf Fragen stellen, abschalten. Dazu kommt hier das Entfernen:

```console {on="Debian 13"}
# ss -tulpn
# systemctl list-unit-files --type=service --state=enabled
# apt purge PACKAGE
# apt autoremove --purge
```

### Schritt 3: Zugänge

- **Persönliche Konten.** „admin“ und „technik“ sagen im Protokoll nichts. Konten von Ausgeschiedenen werden gesperrt, am besten am letzten Arbeitstag:

  ```console {on="Debian 13"}
  # usermod --lock --expiredate 1 NAME
  ```

  Denke auch an die SSH-Schlüssel. Ein gesperrtes Passwort allein verhindert die Anmeldung mit Schlüssel nicht. Deshalb steht hier zusätzlich das Ablaufdatum.
- **SSH nur mit Schlüssel,** wie in Kapitel @keys-and-certificates.
- **Kein Passwort zweimal.** Lokale Administratorkonten brauchen auf jedem Rechner ein eigenes, zufälliges Passwort. In Windows-Netzen erledigt das die kostenlose Funktion LAPS (Abschnitt @laps-no-administrator-password-twice), die auch die Hochschule aus der Fallstudie danach eingeführt hat. Sonst hilft ein Passwortmanager für das Team.
- **Zweiter Faktor** für alles, was aus dem Internet erreichbar ist, und für alle Administratoren. Am besten widersteht ein Sicherheitsschlüssel dem Phishing (Abschnitt @yubikey-keys-you-can-touch).

Nützlich ist eine eigene Datei für die SSH-Einstellungen. Auf Debian liest `sshd` alles aus `/etc/ssh/sshd_config.d/`:

```text {on="Debian 13, SSH" file="/etc/ssh/sshd_config.d/10-hardening.conf"}
# /etc/ssh/sshd_config.d/10-hardening.conf
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
AllowGroups ssh-users
MaxAuthTries 3
X11Forwarding no
```

`AllowGroups` ist dabei der stärkste Eintrag: Wer nicht in der Gruppe ist, kommt nicht hinein, auch nicht mit einem vergessenen Konto. Trage dich selbst ein, *bevor* du die Datei aktivierst:

```console {on="Debian 13"}
# groupadd ssh-users
# usermod -aG ssh-users jonas
# sshd -t && systemctl reload ssh
```

### Schritt 4: Rechte

Arbeite als normaler Benutzer und hole dir Administratorrechte nur für einzelne Befehle. Auf Linux und macOS geschieht das mit `sudo`, auf OpenBSD mit `doas`. Beide können Rechte eng begrenzen. Die Regel für `doas` in `/etc/doas.conf` liest sich fast wie pf [2]:

```text {on="OpenBSD 8.0" file="/etc/doas.conf"}
permit persist jonas as root
permit nopass backup-reader as root cmd /usr/local/bin/send-backup
```

Der Benutzer `backup-reader` darf damit genau *einen* Befehl. Bearbeite die entsprechende Datei für `sudo` immer mit `visudo`. Das Programm prüft sie, bevor es speichert. Ein Tippfehler dort kann dir sonst alle Administratorrechte nehmen.

Suche anschließend nach Dateien, die jeder verändern darf:

```console {on="Debian 13"}
# find / -xdev -type f -perm -0002 2>/dev/null
```

Auch Dienste brauchen keine Administratorrechte. Unter Linux zeigt `systemd-analyze security`, wie eng jeder Dienst eingezäunt ist, und macht Vorschläge.

### Schritt 5: Host-Firewall

Eingehend alles sperren, Nötiges erlauben, wie in Kapitel @host-firewalls. Das fängt auf, was in Schritt 2 übersehen wurde. Für Server zeigt Abschnitt @the-host-firewall-on-servers den genaueren Weg.

### Schritt 6: Daten auf dem Datenträger

Notebooks werden gestohlen, Festplatten ausgetauscht. Verschlüssele den ganzen Datenträger: BitLocker auf Windows, FileVault auf macOS, LUKS auf Linux, `softraid` auf OpenBSD. Bewahre den Wiederherstellungsschlüssel *außerhalb* des Geräts auf und probiere ihn einmal aus.

Die Verschlüsselung schützt ein ausgeschaltetes Gerät. Läuft es und ist jemand angemeldet, liegen die Daten offen. Für einen Server, der nie ausgeht, reicht sie deshalb nicht: Dort schützen enge Rechte, und besonders heikle Dateien verschlüsselst du einzeln, etwa mit GPG aus Kapitel @cryptography. Welche Verschlüsselung gegen wen hilft, zeigt die Tabelle in Abschnitt @what-you-have-to-deliver.

### Schritt 7: Aufzeichnen und Zeit

Sorge dafür, dass die Uhr stimmt (`timedatectl` auf Linux, `ntpctl -s status` auf OpenBSD) und dass die Protokolle den Rechner *verlassen*. Wer einen Server übernimmt, löscht als Erstes dort die Spuren. Wie das geht, zeigt Kapitel @monitoring.

## Messen mit Lynis {#measuring-with-lynis}

Woran erkennst du, dass die Mühe etwas gebracht hat? **Lynis** prüft ein System auf mehrere Hundert Punkte und läuft auf Linux, macOS und OpenBSD [3]:

```console {on="Debian 13"}
# apt install lynis
# lynis audit system --quick
```

Am Ende steht eine Zusammenfassung. Auf einer frisch installierten Testmaschine sah sie so aus:

```text {on="Debian 13"}
  Warnings (3):
  Suggestions (54):
  Hardening index : 58 [###########         ]
  Tests performed : 245
```

Jeder Vorschlag trägt ein Kürzel, etwa `DEB-0280`. Mit `lynis show details DEB-0280` erfährst du mehr.

> **Vorsicht vor der Zahl.** Der Index ist kein Schulzeugnis. Manche Vorschläge passen nicht zu deinem System, andere bringen viele Punkte und wenig Schutz. Ein Server mit Index 85 und vergessenem Administratorkonto ist schlechter dran als einer mit 65 ohne. Benutze die Zahl nur zum Vergleich *desselben* Systems zu zwei Zeitpunkten.

Geh die Vorschläge durch und entscheide bei jedem: umsetzen, begründet ablehnen oder später. Die abgelehnten schreibst du in die Datei `/etc/lynis/custom.prf`, dann verschwinden sie aus dem Bericht:

```text {on="Debian 13" file="/etc/lynis/custom.prf"}
skip-test=DEB-0280
```

Ausführlichere Vorgaben findest du in den CIS Benchmarks (Center for Internet Security) für viele Systeme [4] und in den Bausteinen des BSI. Sie sind umfangreich. Übernimm sie nicht blind, sondern lies sie als Ideensammlung.

## Besonderheiten der Systeme {#what-is-special-about-each-system}

| System | Lohnt sich besonders |
|---|---|
| **OpenBSD** | Schon sparsam eingerichtet. Wenig hinzuinstallieren, `rcctl ls on` durchsehen |
| **Linux** | Vorhandene Schutzsysteme (AppArmor, SELinux) eingeschaltet *lassen*. Sie begrenzen, was ein Programm darf, selbst wenn es als root läuft. „SELinux ausschalten“ ist der schlechteste Rat vieler Anleitungen |
| **Windows** | Benutzer ohne Administratorrechte, Makros aus dem Internet sperren, die veraltete Fassung 1 der Dateifreigabe entfernen (SMBv1, Server Message Block), Virenschutz mit zentraler Meldung (Abschnitt @windows-workplaces) |
| **macOS** | FileVault, automatische Updates, Freigaben aus, Programme nur aus geprüften Quellen |
| **Netzgeräte** | Standardpasswort ändern, Verwaltung nur aus der Technikverwaltung, Ende der Herstellerunterstützung notieren |

Der letzte Punkt gilt für alles: Notiere bei der Anschaffung, *bis wann* es Updates gibt. Danach ist ein Gerät kein Schnäppchen mehr, sondern ein Fall für eine eigene Zone wie die der Haustechnik in Abschnitt @the-zones-of-a-university oder für den Wertstoffhof.

## Die Host-Firewall auf Servern {#the-host-firewall-on-servers}

Für Arbeitsplätze genügen `ufw`, die Windows-Firewall und die von macOS aus Kapitel @host-firewalls. Auf einem Linux-Server willst du genauer steuern und die Regeln in einer Datei haben, die sich aufheben und vergleichen lässt.

Der Paketfilter im Linux-Kernel heißt **nftables**. Der ältere Befehl `iptables` arbeitet auf heutigen Systemen meist als Übersetzer davor, und auch `ufw` und `firewalld` bedienen am Ende denselben Filter. Entscheide dich je Rechner für **einen** Weg. Die Aufgabe lautet auf beiden: Eingehend ist alles gesperrt, erlaubt ist nur SSH aus dem Netz `10.10.10.0/24`, und `ping` wird beantwortet.

### Der Weg mit Zonen: firewalld

Fedora und Red Hat setzen auf `firewalld`. Es ordnet Netzwerkkarten Zonen zu:

```console {on="Fedora, Red Hat, firewalld"}
# firewall-cmd --permanent --new-zone=management
# firewall-cmd --permanent --zone=management --add-source=10.10.10.0/24
# firewall-cmd --permanent --zone=management --add-service=ssh
# firewall-cmd --permanent --zone=public --remove-service=ssh
# firewall-cmd --reload
# firewall-cmd --list-all-zones
```

Achte auf `--permanent`. Ohne diesen Zusatz gilt eine Änderung sofort, ist aber nach einem Neustart verschwunden. Mit ihm gilt sie erst nach `--reload`.

### Der direkte Weg: nft

Meist lohnt es sich, nftables unmittelbar zu benutzen. Die ganze Konfiguration steht in einer lesbaren Datei, `/etc/nftables.conf`. Auf die erste Kette kommt es an:

```text {on="Debian 13, nftables" file="/etc/nftables.conf"}
#!/usr/sbin/nft -f
flush ruleset

table inet filter {
  chain input {
    type filter hook input priority 0; policy drop;
    ct state established,related accept
    iif "lo" accept
    ct state invalid drop
    ip protocol icmp accept
    meta l4proto ipv6-icmp accept
    ip saddr 10.10.10.0/24 tcp dport 22 accept
    limit rate 5/minute log prefix "blocked: "
  }
```

Der Server leitet nichts für andere weiter, deshalb hat die zweite Kette gar keine Regel. Was der Server selbst sendet, ist erlaubt:

```text {on="Debian 13, nftables" file="/etc/nftables.conf"}
  chain forward {
    type filter hook forward priority 0; policy drop;
  }
  chain output {
    type filter hook output priority 0; policy accept;
  }
}
```

Vieles kennst du von pf, nur in anderer Schreibweise:

- Es entscheidet die *erste* passende Regel und nicht die letzte wie bei pf.
- `policy drop` ist das Gegenstück zu `block all`. Es gilt, wenn *keine* Regel gepasst hat.
- `ct state established,related accept` musst du selbst schreiben. nftables merkt sich Verbindungen, lässt Antworten aber nicht von allein durch. Fehlt diese Zeile, geht gar nichts mehr.
- `table inet` gilt für IPv4 *und* IPv6. Eine `table ip` wäre für IPv6 blind.
- Die letzte Zeile der Kette `input` protokolliert Gesperrtes, höchstens fünfmal pro Minute.

Prüfen, laden, dauerhaft einschalten:

```console {on="Debian 13, nftables"}
# nft -c -f /etc/nftables.conf
# (sleep 120; nft flush ruleset) &
# nft -f /etc/nftables.conf
# systemctl enable nftables
```

Die Rettungsleine leert hier nach zwei Minuten das gesamte Regelwerk. Im Labor ist das in Ordnung. Auf einem echten Server lädst du stattdessen die vorige Datei. Brich sie mit `kill %1` ab, sobald die neue Anmeldung gelingt.

In unserem Nachbau ergab dieses Regelwerk auf `guest` genau das geplante Ergebnis:

| Von | Port 22 | Port 3000 |
|---|---|---|
| `admin` (10.10.10.10) | open | filtered |
| `web` (10.10.30.10) | filtered | filtered |

> **Container können die Host-Firewall umgehen.** Docker leitet Pakete für einen veröffentlichten Port um, bevor `ufw` sie prüft. Der Container ist dann erreichbar, obwohl `ufw` ihn angeblich sperrt. Die Kette `forward` im Regelwerk oben hält ihn auf, wie Abschnitt @containers-and-the-host-firewall zeigt. Verlass dich nicht auf `ufw status`, sondern miss von außen. Binde Ports gezielt an eine Adresse, so wie in Kapitel @lab mit `-p 10.10.30.10:3000:3000`.

### pf und nft nebeneinander

| Aufgabe | OpenBSD (pf) | Linux (nft) |
|---|---|---|
| Regeln anzeigen | `pfctl -sr` | `nft list ruleset` |
| Datei prüfen | `pfctl -nf FILE` | `nft -c -f FILE` |
| Laden | `pfctl -f FILE` | `nft -f FILE` |
| Verbindungen anzeigen | `pfctl -ss` | `conntrack -L` |
| Protokoll lesen | `tcpdump -i pflog0` | `journalctl -k` |
| Regeln sichern | Datei kopieren | Datei kopieren |

## Eine Freigabe mit Gruppenrechten {#a-share-with-group-permissions}

Wer welchen Ordner beschreiben darf, hast du in Abschnitt @shared-drives-one-project-not-all entschieden: Gruppen statt Personen, schreiben nur im eigenen Projekt, nichts mehr ändern, wenn es abgeschlossen ist. Hier setzt du das auf einem Linux-Server um, Zeile für Zeile.

### Ordner und Gruppen anlegen

Das Beispiel zeigt einen Linux-Server mit Samba, dem Programm, das Dateien für Windows, macOS und Linux freigibt. Jonas arbeitet am Projekt Nord, Mira am Projekt Süd:

```console {on="Debian 13, Samba"}
# apt install samba smbclient
# groupadd office
# groupadd p-north
# groupadd p-south
# usermod -aG office,p-north jonas
# useradd --create-home --shell /usr/sbin/nologin --groups office,p-south mira
# install -d -m 0750 -o root -g office /srv/projects
# install -d -m 2775 -o root -g p-north /srv/projects/north
# install -d -m 2775 -o root -g p-south /srv/projects/south
```

Mira darf Dateien ablegen, sich aber nicht auf dem Server anmelden. Dafür sorgt `nologin`. Die Zahl `2775` liest sich so: Besitzer und Gruppe dürfen schreiben, alle anderen nur lesen. Die `2` vorn heißt **Setgid**. Sie sorgt dafür, dass neue Dateien der *Projektgruppe* gehören und nicht der privaten Gruppe dessen, der sie angelegt hat. Ohne sie könnten die Kollegen sie nicht bearbeiten. Ein Ordner wie „Personal“ bekommt `2770`. Dann sehen alle anderen nicht einmal den Inhalt.

### Die Freigabe

Ersetze den Inhalt von `/etc/samba/smb.conf`:

```text {on="Debian 13, Samba" file="/etc/samba/smb.conf"}
[global]
    server role = standalone server
    server min protocol = SMB3
    server smb encrypt = required
    disable netbios = yes
    smb ports = 445
    load printers = no

[projects]
    path = /srv/projects
    valid users = @office
    read only = no
    inherit permissions = yes
    map archive = no
```

`read only = no` sieht gefährlich aus, ist es hier aber nicht. Samba öffnet nur die Tür, entscheiden tun weiterhin die Rechte im Dateisystem. Es gewinnt immer die strengere von beiden Angaben [5]. Dank `inherit permissions` übernehmen neue Dateien die Rechte ihres Ordners. Ältere Protokolle, unverschlüsselte Verbindungen und Anmeldungen ohne Passwort sind ausgeschlossen.

Samba führt eigene Passwörter. Danach prüfst du die Datei und startest den Dienst neu:

```console {on="Debian 13, Samba"}
# smbpasswd -a jonas
# smbpasswd -a mira
# testparm -s
# systemctl restart smbd
```

Port 445 gehört in die Regelmatrix, von den Arbeitsplätzen zum Dateiserver. Aus dem Gastnetz und aus dem Internet bleibt er zu.

### Der Beweis

Dieselbe Prüfung wie am Arbeitsplatz geht auch ohne zweiten Rechner, mit `smbclient`. Melde dich als Mira an und versuche zu überschreiben, umzubenennen und zu löschen. Jonas hat vorher `plan.txt` in seinen Ordner gelegt.

```console {on="Debian 13, Samba"}
$ smbclient //127.0.0.1/projects -U mira
smb: \> cd north
smb: \north\> get plan.txt
getting file \north\plan.txt of size 5 as plan.txt
smb: \north\> put plan.txt
NT_STATUS_ACCESS_DENIED opening remote file \north\plan.txt
smb: \north\> rename plan.txt plan.txt.locked
NT_STATUS_ACCESS_DENIED renaming files \north\plan.txt -> \north\plan.txt.locked
smb: \north\> del plan.txt
NT_STATUS_ACCESS_DENIED deleting remote file \north\plan.txt
```

Lesen geht, ändern nicht. Hätte Mira den Anhang geöffnet, wäre das Projekt Süd verschlüsselt und das Projekt Nord unversehrt.

### Projekte schließen

So nimmst du allen die Schreibrechte an einem fertigen Projekt:

```console {on="Debian 13"}
# chown -R root:p-north /srv/projects/north
# chmod -R g-w /srv/projects/north
```

Beide Zeilen sind nötig. Mit `chmod` allein dürfte jeder die Dateien weiter ändern, die er selbst angelegt hat, denn sie gehören ihm noch.

Vor dem `root` dieses Servers schützt nichts davon. Dagegen hilft nur eine Datensicherung, an die auch er nicht herankommt. Die baust du in Kapitel @server-backup.

## Einmal richtig, dann immer gleich {#right-once-then-always-the-same}

Einen Server von Hand zu härten, ist eine gute Übung. Beim zehnten schleichen sich Unterschiede ein. Halte die Schritte deshalb in einem Skript oder in einem Werkzeug wie **Ansible** fest. Das hat drei Vorteile: Alle Systeme sind gleich, die Änderungen liegen in der Versionsverwaltung, und nach einem Vorfall baust du neu auf, statt zu reparieren. Die Hochschule in der Fallstudie nennt genau das als einen Grund, warum manches schnell wieder lief.

Ein kleiner Anfang ist die Vorlage aus Kapitel @lab. Härtest du die *Vorlage*, sind alle künftigen Kopien gehärtet.

## Ändern mit Rückweg {#changing-with-a-way-back}

Ein gehärteter Server bleibt es nicht, wenn jeder nebenbei etwas umstellt. Für die Firewall gibt es dafür einen festen Ablauf (Kapitel @running-pf). Auf allen anderen Servern genügt derselbe Gedanke, abgestuft nach Größe:

| Änderung | Wer stimmt zu? | Wo zuerst? | Weg zurück |
|---|---|---|---|
| **Klein:** ein neues Konto, ein Sicherheitsupdate | niemand, es ist einmal vorab erlaubt | direkt | bekannt und schon benutzt |
| **Normal:** neuer Dienst, neue Hauptversion, neue Rechte | eine zweite Person | auf einer Kopie | Sicherungspunkt oder alte Datei, ausprobiert |
| **Dringend:** Lücke wird gerade ausgenutzt | wer Bereitschaft hat | direkt | wie „normal“, die Zustimmung kommt am nächsten Tag |

Eine normale Änderung hat sechs Schritte:

1. **Warum?** Ein Satz, dazu der Tag und wer etwas davon merkt.
2. **Auf der Kopie probieren.** In Proxmox ist sie mit `qm clone` in Minuten da. Trenne sie vom echten Netz, sonst verschickt sie echte Mails. Das BSI verlangt für Tests eine eigene, abgetrennte Umgebung [6]. Echte Kundendaten gehören nicht hinein.
3. **Prüfen lassen.** Fast jeder Dienst kann seine Konfiguration lesen, ohne sie zu benutzen.
4. **Rückweg vorbereiten,** bevor du anfängst.
5. **Ändern und nachweisen.** Geht das Neue, und geht das Alte noch?
6. **Aufschreiben:** was, wann, wer, Ergebnis. Ein Eintrag in Git ist genug.

| Dienst | Prüft, ohne zu ändern |
|---|---|
| SSH | `sshd -t` |
| nginx | `nginx -t` |
| nftables | `nft -c -f /etc/nftables.conf` |
| Samba | `testparm -s` |
| sudo | `visudo -c` |
| systemd | `systemd-analyze verify /etc/systemd/system/NAME.service` |

Eine richtige Schreibweise heißt noch nicht, dass du danach hineinkommst. Für Änderungen am eigenen Zugang stellst du deshalb einen Wecker, der alles zurücksetzt, wenn du ihn nicht abstellst:

```console {on="Debian 13"}
# cp -p /etc/ssh/sshd_config /root/sshd_config.old
# systemd-run --on-active=10min --unit=way-back \
    sh -c 'cp -p /root/sshd_config.old /etc/ssh/sshd_config; systemctl restart ssh'
```

Jetzt änderst du die Datei, prüfst mit `sshd -t`, startest `ssh` neu und meldest dich in einem *zweiten* Fenster an. Klappt das, stellst du den Wecker ab:

```console {on="Debian 13"}
# systemctl stop way-back.timer
```

Klappt es nicht, wartest du zehn Minuten.

## Übung: Vorher und nachher

**Teil A: Messen (20 Minuten).** Lass Lynis auf der Debian-Vorlage laufen. Sichere Index und Vorschläge in eine Datei mit Datum. Halte auch fest: Zahl der lauschenden Dienste, der eingeschalteten Dienste und der anmeldefähigen Konten.

```console {on="Debian 13"}
# lynis audit system --quick --no-colors > lynis-before.txt
# ss -tuln | tail -n +2 | wc -l
# systemctl list-unit-files --type=service --state=enabled | grep -c enabled
# grep -vE '(nologin|false)$' /etc/passwd
```

**Teil B: Härten (60 Minuten).** Arbeite die Schritte 1 bis 5 ab. Lege vorher einen Sicherungspunkt an.

**Teil C: Noch einmal messen (15 Minuten).** Vergleiche die Zahlen. Schreibe zu drei Vorschlägen von Lynis, die du *nicht* umsetzt, eine Begründung in einem Satz.

**Teil D: Das gemeinsame Laufwerk (45 Minuten).** Richte auf `web` die Freigabe aus Abschnitt @a-share-with-group-permissions ein. Damit sie nur auf der Maschine selbst erreichbar ist, ergänze im Abschnitt `[global]` die Zeilen `interfaces = lo` und `bind interfaces only = yes`. Führe den Beweis als Mira. Schließe dann das Projekt Nord und zeige, dass auch Jonas dort nichts mehr ändern kann. Entferne Samba am Ende wieder.

**Teil E: Die Host-Firewall (60 Minuten).** Setze die Aufgabe aus Abschnitt @the-host-firewall-on-servers auf `guest` mit nftables um. Damit du die Wirkung der Host-Firewall siehst, musst du auf `fw` vorübergehend den Weg freigeben: von LAN und DMZ zum Gastnetz, Port 22. Führe die Nachweise von `admin` und von `web`. Setze danach in der nft-Datei die Zeile `tcp dport 22 drop` einmal vor und einmal hinter die Erlaubnis. Sage das Ergebnis vorher voraus und vergleiche es mit Übung @exercise-from-the-matrix-to-the-passed-test, Teil D. Ergänze zum Schluss deine Regelmatrix aus Kapitel @planning-firewalls um eine Spalte „innerhalb der Zone“. Was müssen Geräte derselben Zone voneinander wirklich?

**Teil F: Der Wecker (20 Minuten).** Stelle auf `web` den Rückweg aus Abschnitt @changing-with-a-way-back auf zwei Minuten und lege den SSH-Dienst absichtlich auf Port 2222. Stelle den Wecker *nicht* ab. Weise mit `ss -tln` nach, dass Port 22 von allein wiederkommt.

<details>
<summary>Lösungshinweise</summary>

**Teil D:** `ss -tlnp` zeigt für `smbd` nur `127.0.0.1:445`. Kann Jonas nach dem Schließen noch eine Datei überschreiben, fehlt das `chown`. Bekommt Mira schon beim Verbinden eine Absage, fehlt sie in der Gruppe `office` oder hat noch kein Samba-Passwort. Aufräumen: `apt purge samba smbclient`, dann `rm -r /srv/projects` und `userdel -r mira`.

**Teil E:** Vergiss nicht, die vorübergehende Regel auf `fw` wieder zu entfernen und die Nachweistabelle aus Kapitel @setting-up-pf noch einmal zu prüfen. Steht die Sperre vor der Erlaubnis, ist SSH gesperrt, denn die erste passende Regel entscheidet. Dahinter hat sie für die Verwaltung keine Wirkung. Bei pf war es genau umgekehrt. Was Geräte derselben Zone voneinander müssen, lautet bei Arbeitsplätzen meist „nichts“. Bei Servern können es Datenbankverbindungen oder Datensicherungen sein, und zwar benannte zwischen bestimmten Rechnern.

**Teil F:** `sshd -t` meldet keinen Fehler, denn Port 2222 ist eine gültige Einstellung. Von `admin` aus kämst du trotzdem nicht mehr hinein, weil Regelwerk und Host-Firewall nur Port 22 erlauben. Genau solche Fehler findet eine Prüfung der Schreibweise nicht.

</details>

### So prüfst du deine Lösung

- Vorher und Nachher stehen in Zahlen nebeneinander.
- Du kannst dich nach der Härtung noch anmelden, ein Konto außerhalb der Gruppe `ssh-users` nicht.
- Ein Neustart ändert nichts am Ergebnis.
- `admin` erreicht auf `guest` Port 22, `web` nicht. Auch nach einem Neustart.
- Mira kann in einem fremden Projekt lesen, aber nichts ändern, umbenennen oder löschen.

## Zusammenfassung

- Härten heißt weglassen, was nicht gebraucht wird, und begrenzen, was bleibt.
- Sicherheitsupdates laufen automatisch, auch der Neustart gehört dazu.
- Persönliche Konten, kein Passwort zweimal, Ausgeschiedene sofort sperren.
- Rechte nur so weit, wie die Aufgabe reicht.
- Auf Linux-Servern steht die Host-Firewall in einer nftables-Datei: `inet` für beide IP-Versionen, bestehende Verbindungen ausdrücklich erlaubt. Docker umgeht `ufw`, also wird von außen gemessen.
- Auf gemeinsamen Laufwerken schreibt nur die Projektgruppe, in abgeschlossenen Projekten niemand.
- Lynis zeigt Veränderungen, keine absolute Sicherheit.
- Eine Änderung beginnt mit dem Rückweg. Für den eigenen Zugang stellt ihn ein Wecker sicher.

### Kontrollfragen

1. Warum ist ein nicht installiertes Programm besser als ein aktualisiertes?
2. Ein Kollege geht. Du sperrst sein Passwort mit `passwd -l`. Reicht das?
3. Was ist gefährlicher: ein Server mit Lynis-Index 60 oder einer, der noch nie gemessen wurde?
4. Warum steht in der nft-Datei `table inet` und nicht `table ip`?
5. `ufw status` zeigt Port 3000 als gesperrt, nmap meldet ihn als offen. Wie kann das sein?
6. Du schließt ein Projekt mit `chmod -R g-w`. Warum kann Jonas seine alten Dateien trotzdem noch ändern?

<details>
<summary>Antworten</summary>

1. Es kann keine unbekannte Schwachstelle enthalten, braucht keine Pflege und taucht in keiner Meldung mehr auf.
2. Nein. Mit einem SSH-Schlüssel kann er sich womöglich weiterhin anmelden. Zusätzlich braucht es ein Ablaufdatum für das Konto oder das Entfernen des Schlüssels, dazu das Ende laufender Sitzungen und Zugänge bei anderen Diensten.
3. Das lässt sich nicht sagen, denn vom zweiten weißt du nichts. Der Wert der Messung liegt im Wissen, nicht in der Zahl.
4. Damit dieselben Regeln auch für IPv6 gelten.
5. Wahrscheinlich veröffentlicht ein Container den Port, und dessen Regeln greifen vor denen von `ufw`.
6. Sie gehören ihm noch, und die Gruppe spielt für den Besitzer keine Rolle. Erst `chown` nimmt sie ihm.

</details>

### Neue Begriffe

Härtung, Angriffsfläche, Minimale Rechte, Rechteausweitung, nftables, Setgid. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Du hast geschützt, was sich schützen lässt. Der Rest heißt Restrisiko. Wenn alles andere versagt, entscheidet die Datensicherung, ob aus dem Vorfall eine Anekdote wird oder das Ende. In der Fallstudie hat sie die Hochschule gerettet. Kapitel @server-backup baut eine, die auch ein Administrator auf dem Server nicht löschen kann. Vorher geht es um die Programme, die auf dem gehärteten Server laufen müssen: Kapitel @confining-services legt einen Zaun um jeden Dienst und jeden Container.

## Quellen {-}

1. Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, 29. April 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf>
2. OpenBSD-Handbuchseiten doas.conf(5) und syspatch(8), <https://man.openbsd.org>
3. Lynis, <https://cisofy.com/lynis/>
4. CIS Benchmarks, <https://www.cisecurity.org/cis-benchmarks>
5. Samba: Handbuchseite smb.conf(5), <https://www.samba.org/samba/docs/current/man-html/smb.conf.5.html>
6. BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine OPS.1.1.3 Patch- und Änderungsmanagement und OPS.1.1.6 Software-Tests und -Freigaben, Anforderung A13, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>

<!-- translated from ef535618322f9e88d442116db78d8b39c53d67ee -->
