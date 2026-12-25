# Systeme härten

**Lernziel:** Nach diesem Kapitel kannst du ein System nach einer Checkliste härten, die Verbesserung messen, Schreibrechte auf gemeinsamen Laufwerken aufteilen, Windows-Arbeitsplätze absichern und dein Büro gegen betrügerische E-Mails wappnen.

**Voraussetzungen:** Kapitel @schluessel-und-zertifikate, @host-firewalls und @pf-einrichten.

## Dreimal dasselbe Passwort

In der Fallstudie aus Kapitel @hochschulnetz entschied ein kleines Detail über das Ausmaß des Schadens. Auf drei Servern gab es ein lokales Administratorkonto. Es stammte von jemandem, der längst nicht mehr dort arbeitete, das Passwort war schwach und auf allen dreien gleich. Wer es auf dem ersten fand, hatte die anderen zwei umsonst.

Keine Firewall hätte daran etwas geändert. **Härtung** (hardening) heißt, einem System alles zu nehmen, was es nicht braucht, und den Rest so einzustellen, dass ein Fehler möglichst wenig Folgen hat. Das lässt sich in eine Liste fassen, und eine Liste lässt sich abarbeiten, messen und wiederholen.

## Angriffsfläche und minimale Rechte

Zwei Begriffe tragen das ganze Kapitel.

Die **Angriffsfläche** (attack surface) ist die Summe aller Stellen, an denen jemand ansetzen könnte: offene Ports, installierte Programme, Benutzerkonten, Dateien mit zu weiten Rechten. Ein Programm, das nicht installiert ist, hat keine Schwachstelle und braucht kein Update.

![Vor und nach der Härtung: Aus vielen Zugängen werden wenige](../images/angriffsflaeche.svg)

*Abbildung: Dasselbe System vor und nach der Härtung. Kein einzelner Schritt ist groß, die Summe schon.*

**Minimale Rechte** (least privilege) heißt: Jeder Mensch und jedes Programm bekommt genau das, was für die Aufgabe nötig ist. Dann bleibt ein Einbruch klein. Um mehr zu bekommen, muss der Angreifer eine weitere Hürde nehmen, die **Rechteausweitung** (privilege escalation), und die kostet Zeit und hinterlässt Spuren.

## Die sieben Schritte

Die Reihenfolge ist nach Nutzen sortiert. Wer nach Schritt 3 aufhören muss, hat trotzdem viel erreicht.

### Schritt 1: Aktuell halten

Die meisten erfolgreichen Angriffe auf Server nutzen bekannte Lücken, für die es längst eine Korrektur gibt. Zwischen Bekanntwerden und Ausnutzung liegen nach den Zahlen aus Kapitel @risiken oft nur noch Tage. Deshalb müssen Sicherheitsupdates von selbst laufen.

| System | Automatische Sicherheitsupdates |
|---|---|
| Debian, Ubuntu | `apt install unattended-upgrades`, dann `dpkg-reconfigure -plow unattended-upgrades` |
| Fedora, Red Hat | `dnf install dnf-automatic`, dann den zugehörigen Timer einschalten |
| OpenBSD | `syspatch` per `cron` melden lassen, einspielen mit einem kurzen Blick |
| Windows | Windows Update, in Firmen zentral gesteuert |
| macOS | Automatische Updates, „Sicherheitsmaßnahmen installieren“ einschalten |

Zwei Dinge gehen dabei regelmäßig schief. Ein neuer Kernel wirkt erst nach einem **Neustart**. Auf Debian verrät die Datei `/var/run/reboot-required`, dass einer aussteht. Und Programme, die du *nicht* über die Paketverwaltung installiert hast, aktualisiert niemand für dich. Führe eine Liste davon, auch von Containern.

### Schritt 2: Weglassen

Du kennst das Vorgehen aus Kapitel @netzwerk-und-kommandozeile: lauschende Dienste auflisten, fünf Fragen stellen, abschalten. Dazu kommt hier das Entfernen:

```console
# ss -tulpn
# systemctl list-unit-files --type=service --state=enabled
# apt purge PAKET
# apt autoremove --purge
```

### Schritt 3: Zugänge

- **Persönliche Konten.** „admin“ und „technik“ sagen im Protokoll nichts. Konten von Ausgeschiedenen werden gesperrt, am besten am letzten Arbeitstag:

  ```console
  # usermod --lock --expiredate 1 NAME
  ```

  Denke auch an die SSH-Schlüssel. Ein gesperrtes Passwort allein verhindert die Anmeldung mit Schlüssel nicht. Deshalb steht hier zusätzlich das Ablaufdatum.
- **SSH nur mit Schlüssel,** wie in Kapitel @schluessel-und-zertifikate.
- **Kein Passwort zweimal.** Lokale Administratorkonten brauchen auf jedem Rechner ein eigenes, zufälliges Passwort. In Windows-Netzen erledigt das die kostenlose Funktion LAPS (Abschnitt @windows-arbeitsplätze), die auch die Hochschule aus der Fallstudie danach eingeführt hat. Sonst hilft ein Passwortmanager für das Team.
- **Zweiter Faktor** für alles, was aus dem Internet erreichbar ist, und für alle Administratoren. Am besten widersteht ein Sicherheitsschlüssel dem Phishing (Abschnitt @yubikey-schlüssel-zum-anfassen).

Nützlich ist eine eigene Datei für die SSH-Einstellungen. Auf Debian liest `sshd` alles aus `/etc/ssh/sshd_config.d/`:

```text
# /etc/ssh/sshd_config.d/10-haertung.conf
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
AllowGroups ssh-nutzer
MaxAuthTries 3
X11Forwarding no
```

`AllowGroups` ist dabei der stärkste Eintrag: Wer nicht in der Gruppe ist, kommt nicht hinein, auch nicht mit einem vergessenen Konto. Trage dich selbst ein, *bevor* du die Datei aktivierst:

```console
# groupadd ssh-nutzer
# usermod -aG ssh-nutzer jonas
# sshd -t && systemctl reload ssh
```

### Schritt 4: Rechte

Arbeite als normaler Benutzer und hole dir Administratorrechte nur für einzelne Befehle. Auf Linux und macOS geschieht das mit `sudo`, auf OpenBSD mit `doas`. Beide können Rechte eng begrenzen. Die Regel für `doas` in `/etc/doas.conf` liest sich fast wie pf:

```text
permit persist jonas as root
permit nopass sicherung as root cmd /usr/local/bin/sichern
```

Der Benutzer `sicherung` darf damit genau *einen* Befehl. Bearbeite die entsprechende Datei für `sudo` immer mit `visudo`. Das Programm prüft sie, bevor es speichert. Ein Tippfehler dort kann dir sonst alle Administratorrechte nehmen.

Suche anschließend nach Dateien, die jeder verändern darf:

```console
# find / -xdev -type f -perm -0002 2>/dev/null
```

Auch Dienste brauchen keine Administratorrechte. Unter Linux zeigt `systemd-analyze security`, wie eng jeder Dienst eingezäunt ist, und macht Vorschläge.

### Schritt 5: Host-Firewall

Eingehend alles sperren, Nötiges erlauben, wie in Kapitel @host-firewalls. Das fängt auf, was in Schritt 2 übersehen wurde. Für Server zeigt Abschnitt @die-host-firewall-auf-servern den genaueren Weg.

### Schritt 6: Daten auf dem Datenträger

Notebooks werden gestohlen, Festplatten ausgetauscht. Verschlüssele den ganzen Datenträger: BitLocker auf Windows, FileVault auf macOS, LUKS auf Linux, `softraid` auf OpenBSD. Bewahre den Wiederherstellungsschlüssel *außerhalb* des Geräts auf und probiere ihn einmal aus.

Die Verschlüsselung schützt ein ausgeschaltetes Gerät. Läuft es und ist jemand angemeldet, liegen die Daten offen. Für einen Server, der nie ausgeht, reicht sie deshalb nicht: Dort schützen enge Rechte, und besonders heikle Dateien verschlüsselst du einzeln, etwa mit GPG aus Kapitel @kryptografie. Welche Verschlüsselung gegen wen hilft, zeigt die Tabelle in Abschnitt @was-du-liefern-musst.

### Schritt 7: Aufzeichnen und Zeit

Sorge dafür, dass die Uhr stimmt (`timedatectl` auf Linux, `ntpctl -s status` auf OpenBSD) und dass die Protokolle den Rechner *verlassen*. Wer einen Server übernimmt, löscht als Erstes dort die Spuren. Wie das geht, zeigt Kapitel @ueberwachen.

## Messen mit Lynis

Woran erkennst du, dass die Mühe etwas gebracht hat? **Lynis** prüft ein System auf mehrere Hundert Punkte und läuft auf Linux, macOS und OpenBSD:

```console
# apt install lynis
# lynis audit system --quick
```

Am Ende steht eine Zusammenfassung. Auf einer frisch installierten Testmaschine sah sie so aus:

```text
  Warnings (3):
  Suggestions (54):
  Hardening index : 58 [###########         ]
  Tests performed : 245
```

Jeder Vorschlag trägt ein Kürzel, etwa `DEB-0280`. Mit `lynis show details DEB-0280` erfährst du mehr.

> **Vorsicht vor der Zahl.** Der Index ist kein Schulzeugnis. Manche Vorschläge passen nicht zu deinem System, andere bringen viele Punkte und wenig Schutz. Ein Server mit Index 85 und vergessenem Administratorkonto ist schlechter dran als einer mit 65 ohne. Benutze die Zahl nur zum Vergleich *desselben* Systems zu zwei Zeitpunkten.

Geh die Vorschläge durch und entscheide bei jedem: umsetzen, begründet ablehnen oder später. Die abgelehnten schreibst du in die Datei `/etc/lynis/custom.prf`, dann verschwinden sie aus dem Bericht:

```text
skip-test=DEB-0280
```

Ausführlichere Vorgaben findest du in den CIS Benchmarks (Center for Internet Security) für viele Systeme und in den Bausteinen des BSI. Sie sind umfangreich. Übernimm sie nicht blind, sondern lies sie als Ideensammlung.

## Besonderheiten der Systeme

| System | Lohnt sich besonders |
|---|---|
| **OpenBSD** | Schon sparsam eingerichtet. Wenig hinzuinstallieren, `rcctl ls on` durchsehen |
| **Linux** | Vorhandene Schutzsysteme (AppArmor, SELinux) eingeschaltet *lassen*. Sie begrenzen, was ein Programm darf, selbst wenn es als root läuft. „SELinux ausschalten“ ist der schlechteste Rat vieler Anleitungen |
| **Windows** | Benutzer ohne Administratorrechte, Makros aus dem Internet sperren, die veraltete Fassung 1 der Dateifreigabe entfernen (SMBv1, Server Message Block), Virenschutz mit zentraler Meldung (Abschnitt @windows-arbeitsplätze) |
| **macOS** | FileVault, automatische Updates, Freigaben aus, Programme nur aus geprüften Quellen |
| **Netzgeräte** | Standardpasswort ändern, Verwaltung nur aus der Technikverwaltung, Ende der Herstellerunterstützung notieren |

Der letzte Punkt gilt für alles: Notiere bei der Anschaffung, *bis wann* es Updates gibt. Danach ist ein Gerät kein Schnäppchen mehr, sondern ein Fall für eine eigene Zone wie die der Haustechnik in Abschnitt @die-zonen oder für den Wertstoffhof.

## Die Host-Firewall auf Servern

Für Arbeitsplätze genügen `ufw`, die Windows-Firewall und die von macOS aus Kapitel @host-firewalls. Auf einem Linux-Server willst du genauer steuern und die Regeln in einer Datei haben, die sich aufheben und vergleichen lässt.

Der Paketfilter im Linux-Kernel heißt **nftables**. Der ältere Befehl `iptables` arbeitet auf heutigen Systemen meist als Übersetzer davor, und auch `ufw` und `firewalld` bedienen am Ende denselben Filter. Entscheide dich je Rechner für **einen** Weg. Die Aufgabe lautet auf beiden: Eingehend ist alles gesperrt, erlaubt ist nur SSH aus dem Netz `10.10.10.0/24`, und `ping` wird beantwortet.

### Der Weg mit Zonen: firewalld

Fedora und Red Hat setzen auf `firewalld`. Es ordnet Netzwerkkarten Zonen zu:

```console
# firewall-cmd --permanent --new-zone=verwaltung
# firewall-cmd --permanent --zone=verwaltung --add-source=10.10.10.0/24
# firewall-cmd --permanent --zone=verwaltung --add-service=ssh
# firewall-cmd --permanent --zone=public --remove-service=ssh
# firewall-cmd --reload
# firewall-cmd --list-all-zones
```

Achte auf `--permanent`. Ohne diesen Zusatz gilt eine Änderung sofort, ist aber nach einem Neustart verschwunden. Mit ihm gilt sie erst nach `--reload`.

### Der direkte Weg: nft

Meist lohnt es sich, nftables unmittelbar zu benutzen. Die ganze Konfiguration steht in einer lesbaren Datei, `/etc/nftables.conf`:

```text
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
    limit rate 5/minute log prefix "gesperrt: "
  }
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

```console
# nft -c -f /etc/nftables.conf
# (sleep 120; nft flush ruleset) &
# nft -f /etc/nftables.conf
# systemctl enable nftables
```

Die Rettungsleine leert hier nach zwei Minuten das gesamte Regelwerk. Im Labor ist das in Ordnung. Auf einem echten Server lädst du stattdessen die vorige Datei. Brich sie mit `kill %1` ab, sobald die neue Anmeldung gelingt.

In unserem Nachbau ergab dieses Regelwerk auf `gast` genau das geplante Ergebnis:

| Von | Port 22 | Port 3000 |
|---|---|---|
| `admin` (10.10.10.10) | open | filtered |
| `web` (10.10.30.10) | filtered | filtered |

> **Container umgehen die Host-Firewall.** Docker und in manchen Betriebsarten auch Podman legen eigene Regeln an, die *vor* deinen greifen. Ein Container mit veröffentlichtem Port kann erreichbar sein, obwohl `ufw` ihn angeblich sperrt. Verlass dich nicht auf `ufw status`, sondern miss mit nmap von außen. Binde Ports gezielt an eine Adresse, so wie in Kapitel @labor mit `-p 10.10.30.10:3000:3000`.

### pf und nft nebeneinander

| Aufgabe | OpenBSD (pf) | Linux (nft) |
|---|---|---|
| Regeln anzeigen | `pfctl -sr` | `nft list ruleset` |
| Datei prüfen | `pfctl -nf DATEI` | `nft -c -f DATEI` |
| Laden | `pfctl -f DATEI` | `nft -f DATEI` |
| Verbindungen anzeigen | `pfctl -ss` | `conntrack -L` |
| Protokoll lesen | `tcpdump -i pflog0` | `journalctl -k` |
| Regeln sichern | Datei kopieren | Datei kopieren |

## Gemeinsame Laufwerke: ein Projekt, nicht alle

Das Netzlaufwerk des Planungsbüros war für alle beschreibbar. Deshalb brauchte die Erpressungssoftware keine einzige Sicherheitslücke. Sie lief mit den Rechten der Mitarbeiterin, die den Anhang geöffnet hatte, und diese Rechte reichten für jede Datei der Firma. Ein Schadprogramm kann genau so viel zerstören, wie der angemeldete Mensch ändern darf.

Daraus folgt eine einfache Frage für jeden Ordner: *Wer muss hier schreiben?* Lesen ist eine zweite, getrennte Frage.

| Ordner | Schreiben | Lesen |
|---|---|---|
| Laufendes Projekt | Projektgruppe | Alle im Büro |
| Abgeschlossenes Projekt | Niemand | Alle im Büro |
| Personal | Personalgruppe | Nur die Personalgruppe |

Vergib Rechte immer an **Gruppen** und nie an einzelne Personen. Wechselt jemand das Projekt, änderst du eine Mitgliedschaft und nicht die Rechte von tausend Dateien. Und nimm die Chefin nicht aus: Auch ihr Konto braucht keine Schreibrechte auf alles. Ihr Postfach ist das begehrteste.

### Ordner und Gruppen anlegen

Das Beispiel zeigt einen Linux-Server mit Samba, dem Programm, das Dateien für Windows, macOS und Linux freigibt. Jonas arbeitet am Projekt Nord, Mira am Projekt Süd:

```console
# apt install samba smbclient
# groupadd buero
# groupadd p-nord
# groupadd p-sued
# usermod -aG buero,p-nord jonas
# useradd --create-home --shell /usr/sbin/nologin --groups buero,p-sued mira
# install -d -m 0750 -o root -g buero /srv/projekte
# install -d -m 2775 -o root -g p-nord /srv/projekte/nord
# install -d -m 2775 -o root -g p-sued /srv/projekte/sued
```

Mira darf Dateien ablegen, sich aber nicht auf dem Server anmelden. Dafür sorgt `nologin`. Die Zahl `2775` liest sich so: Besitzer und Gruppe dürfen schreiben, alle anderen nur lesen. Die `2` vorn heißt **Setgid**. Sie sorgt dafür, dass neue Dateien der *Projektgruppe* gehören und nicht der privaten Gruppe dessen, der sie angelegt hat. Ohne sie könnten die Kollegen sie nicht bearbeiten. Ein Ordner wie „Personal“ bekommt `2770`. Dann sehen alle anderen nicht einmal den Inhalt.

### Die Freigabe

Ersetze den Inhalt von `/etc/samba/smb.conf`:

```text
[global]
    server role = standalone server
    server min protocol = SMB3
    server smb encrypt = required
    disable netbios = yes
    smb ports = 445
    load printers = no

[projekte]
    path = /srv/projekte
    valid users = @buero
    read only = no
    inherit permissions = yes
    map archive = no
```

`read only = no` sieht gefährlich aus, ist es hier aber nicht. Samba öffnet nur die Tür, entscheiden tun weiterhin die Rechte im Dateisystem. Es gewinnt immer die strengere von beiden Angaben. Dank `inherit permissions` übernehmen neue Dateien die Rechte ihres Ordners. Ältere Protokolle, unverschlüsselte Verbindungen und Anmeldungen ohne Passwort sind ausgeschlossen.

Samba führt eigene Passwörter. Danach prüfst du die Datei und startest den Dienst neu:

```console
# smbpasswd -a jonas
# smbpasswd -a mira
# testparm -s
# systemctl restart smbd
```

Port 445 gehört in die Regelmatrix, von den Arbeitsplätzen zum Dateiserver. Aus dem Gastnetz und aus dem Internet bleibt er zu.

### Der Beweis

Probiere die Rechte aus. Melde dich als Mira an und tu, was Erpressungssoftware tun würde: überschreiben, umbenennen, löschen. Jonas hat vorher `plan.txt` in seinen Ordner gelegt.

```console
$ smbclient //127.0.0.1/projekte -U mira
smb: \> cd nord
smb: \nord\> get plan.txt
getting file \nord\plan.txt of size 5 as plan.txt
smb: \nord\> put plan.txt
NT_STATUS_ACCESS_DENIED opening remote file \nord\plan.txt
smb: \nord\> rename plan.txt plan.txt.locked
NT_STATUS_ACCESS_DENIED renaming files \nord\plan.txt -> \nord\plan.txt.locked
smb: \nord\> del plan.txt
NT_STATUS_ACCESS_DENIED deleting remote file \nord\plan.txt
```

Lesen geht, ändern nicht. Hätte Mira den Anhang geöffnet, wäre das Projekt Süd verschlüsselt und das Projekt Nord unversehrt.

### Projekte schließen

Ein fertiges Projekt ändert niemand mehr. Nimm die Schreibrechte weg, und es scheidet als Beute aus:

```console
# chown -R root:p-nord /srv/projekte/nord
# chmod -R g-w /srv/projekte/nord
```

Beide Zeilen sind nötig. Mit `chmod` allein dürfte jeder die Dateien weiter ändern, die er selbst angelegt hat, denn sie gehören ihm noch. Nach einigen Jahren ist auf diese Weise der größte Teil des Laufwerks geschützt, ohne dass es jemanden stört.

Was bleibt, sind zwei Lücken. Eine Erpressungssoftware, die Projektdaten nicht zerstört, sondern *kopiert* und mit Veröffentlichung droht, braucht nur Leserechte. Beschränke deshalb bei vertraulichen Projekten auch das Lesen. Und wer Administrator des Servers wird, für den gelten all diese Rechte nicht. Dagegen hilft nur eine Datensicherung, an die auch dieser Administrator nicht herankommt. Die baust du in Kapitel @datensicherung.

> **Unter Windows** heißt das Prinzip genauso: Gruppen anlegen, die Freigabe öffnen, im Dateisystem (NTFS) genau festlegen, wer schreiben darf. Auch dort gilt die strengere von beiden Angaben. Auf einem fertigen Speichergerät (network attached storage, NAS) findest du Gruppen und Ordnerrechte in der Weboberfläche.

## E-Mail: Technik und eine Regel für Menschen

Die Geschichte in Kapitel @risiken begann mit einem Mailanhang, und die beiden Risiken an der Spitze der Beispielliste kamen ebenfalls per Mail. Keine Firewall hält sie auf, denn E-Mail *soll* ja hereinkommen. Drei Maschen solltest du auseinanderhalten:

| Masche | Was der Absender will | Was am besten hilft |
|---|---|---|
| Verseuchter Anhang | Ein Programm auf deinem Rechner starten | Filter, gesperrte Makros, Benutzer ohne Administratorrechte |
| Phishing (Abschnitt @angriffe-auf-menschen) | Zugangsdaten auf einer gefälschten Seite abgreifen | Sicherheitsschlüssel oder Passkey (Abschnitt @yubikey-schlüssel-zum-anfassen), Passwortmanager |
| **Chef-Betrug** (CEO fraud) | Eine Überweisung oder geänderte Kontodaten | Rückruf über eine bekannte Nummer |

Die letzte Zeile ist die unbequemste. Eine solche Mail enthält weder Schadsoftware noch einen Link. Es gibt nichts zu filtern, nur einen Menschen, der freundlich und dringend um etwas bittet.

### Anhänge entschärfen

Betreibt ein Hoster dein Postfach, sind das Fragen an ihn. Betreibst du den Mailserver selbst, sind es Einstellungen:

- **Gefährliche Dateiarten abweisen.** Programme und Skripte (`.exe`, `.js`, `.vbs`, `.lnk`), Datenträgerabbilder (`.iso`) und Office-Dateien mit Makros (`.docm`, `.xlsm`) schickt fast niemand aus gutem Grund. Gibt es doch einen, nutzt ihr einen anderen Weg, zum Beispiel eine Dateiablage.
- **Verschlüsselte Archive anhalten.** Der Filter kann nicht hineinsehen. Genau deshalb sind sie beliebt. Ein Mensch gibt sie nach Rückfrage frei.
- **Makros aus dem Internet sperren.** Office unter Windows tut das von sich aus bei Dateien, die Windows als „aus dem Internet“ kennzeichnet [5]. Mach daraus mit der Gruppenrichtlinie *Block macros from running in Office files from the Internet* eine feste Vorgabe, sonst hebt jemand die Sperre mit zwei Klicks auf. Beachten müssen solche Vorgaben nur die Enterprise-Ausgaben von Microsoft 365. Wer eine Business-Ausgabe hat, nimmt die Regel aus Abschnitt @windows-arbeitsplätze. Verlass dich nicht allein darauf: Die Kennzeichnung geht zum Beispiel auf Datenträgern verloren, die nicht mit NTFS formatiert sind.

Kommt trotzdem etwas durch, entscheidet der Rest dieses Kapitels über die Größe des Schadens: wenige Rechte, eine unabhängige Datensicherung.

### Den Absender prüfen: SPF, DKIM und DMARC

Eine Absenderadresse in einer E-Mail ist so verlässlich wie ein Absender auf einem Briefumschlag: Jeder kann hinschreiben, was er will. Drei Einträge im DNS deiner Domain machen Fälschungen erkennbar. Jeder für sich hat eine Lücke, zusammen wirken sie:

| Verfahren | Was es sagt |
|---|---|
| **SPF** (Sender Policy Framework) | Diese Server dürfen für meine Domain Mails verschicken |
| **DKIM** (DomainKeys Identified Mail) | Diese Mail trägt eine digitale Signatur meiner Domain und ist unverändert |
| **DMARC** (Domain-based Message Authentication, Reporting and Conformance) | Mindestens eines von beiden muss zur sichtbaren Absenderadresse passen. Sonst verfahre so, und schicke mir Berichte |

Für das Planungsbüro sehen die Einträge so aus. Die Werte für SPF und DKIM nennt dir dein Hoster:

```text
buero.example.                     TXT "v=spf1 include:_spf.hoster.example -all"
s2026._domainkey.buero.example.    TXT "v=DKIM1; k=rsa; p=MIIBIjANBgkq..."
_dmarc.buero.example.              TXT "v=DMARC1; p=none; rua=mailto:dmarc@buero.example"
```

Das `p=` ist die Bitte an die Empfänger: `none` heißt nur berichten, `quarantine` in den Spamordner legen, `reject` ablehnen. Beginne mit `none`. Lies einige Wochen lang die Berichte. Meist taucht dabei ein Absender auf, den alle vergessen hatten, etwa das Programm für Rechnungen oder der Newsletter. Trage ihn nach und gehe dann über `quarantine` zu `reject`. Das BSI lässt in seiner Technischen Richtlinie nur die beiden strengeren Stufen gelten und nennt `reject` als Ziel [6].

Vergiss Domains nicht, über die ihr *keine* Post verschickt. Auch sie lassen sich als Absender missbrauchen. Dort trägst du `v=spf1 -all`, `v=DMARC1; p=reject` samt Berichtsadresse und einen leeren Mailserver (`MX 0 .`) ein, so verlangt es auch das BSI [6].

Was für eine Domain eingetragen ist, kann jeder abfragen, auch du bei deinen Geschäftspartnern:

```console
$ dig +short TXT buero.example
$ dig +short TXT _dmarc.buero.example
```

```console
PS> Resolve-DnsName -Type TXT _dmarc.buero.example
```

DMARC wurde im Mai 2026 neu gefasst [7]. Ältere Anleitungen empfehlen, die Strenge mit `pct=` schrittweise zu erhöhen. Diese Angabe ist überholt.

> **Was das nicht verhindert.** Die Einträge schützen *deinen* Namen. Sie helfen nicht gegen eine ähnlich geschriebene Domain, gegen einen falschen Anzeigenamen vor einer fremden Adresse und nicht gegen eine Mail aus dem *echten*, aber übernommenen Postfach eines Lieferanten. Deshalb braucht es zusätzlich den nächsten Schritt.

### Die Rückrufregel

Diese Maßnahme kostet nichts, passt auf eine halbe Seite und braucht nur eine Unterschrift:

```text
Rückrufregel des Planungsbüros

Gilt für:  Überweisungen ab 1.000 Euro, jede neue oder geänderte
           Bankverbindung, Herausgabe von Passwörtern und Personaldaten.
Regel:     Vor der Ausführung rufen wir zurück. Die Nummer kommt aus
           unserem Adressbuch, NIE aus der Nachricht selbst.
Ausnahmen: Keine. Auch nicht, wenn es eilt, geheim ist oder
           von der Chefin kommt.
Zusage:    Niemand bekommt Ärger, weil er zurückgerufen hat.

Unterschrift der Chefin
```

Die Zusage ist der wichtigste Satz. Betrüger spielen mit der Angst, die Chefin zu stören. Hat die Chefin selbst unterschrieben, dass sie gestört werden *will*, ist der Hebel weg. Auch die Polizei rät, ungewöhnliche Zahlungen per Rückruf zu prüfen [8]. Ruf dabei immer selbst an. Ein eingehender Anruf beweist nichts, denn Rufnummern lassen sich fälschen und Stimmen auch.

Was man früher als Erkennungszeichen lernte, gilt nicht mehr. Schlechtes Deutsch und seltsame Anreden verschwinden, seit Betrüger ihre Texte von einer KI schreiben lassen. Aus Aufnahmen einer Stimme lässt sich eine Fälschung herstellen, die laut BSI für Menschen und für automatische Erkennung wie die echte Person klingt, und auch Gesichter in Videos lassen sich austauschen [10]. Eine Chefin mit Vorträgen im Netz liefert das Material frei Haus. Bringe deshalb niemandem bei, Fälschungen zu *hören*. Die Regel fragt nicht, ob der Anruf echt klingt. Sie verlangt, aufzulegen und die bekannte Nummer zu wählen, auch nach einer Videokonferenz.

Einmal im halben Jahr probt ihr die Regel. Bitte die Chefin, eine passende Mail zu schreiben, und schau, ob das Telefon klingelt. Kündige *an, dass* es solche Proben gibt, aber nicht wann. Werte aus, ob die Regel funktioniert, und nicht, wer hereingefallen ist. Gibt es einen Betriebsrat oder einen Datenschutzbeauftragten, sprich vorher mit ihnen.

### Üben statt belehren

Einmal im Jahr müssen alle eine Stunde lang Folien ansehen und unterschreiben. Danach ist die Unterschrift da. Damit sich im Alltag etwas ändert, braucht eine Schulung etwas zum Tun:

| Wann | Wer | Was | Dauer |
|---|---|---|---|
| Am ersten Arbeitstag | neue Leute | Passwortmanager und zweiter Faktor *gemeinsam einrichten*, Rückrufregel lesen, Notfallnummer ins Telefon speichern | 45 Minuten |
| Alle drei Monate | alle | Ein echter Fall aus dem Büro oder aus den Nachrichten: Woran hätten wir es gemerkt? Was hätten wir getan? | 15 Minuten in der Teamrunde |
| Halbjährlich | alle, die überweisen | Probe der Rückrufregel | nebenbei |
| Jährlich | Leitung | Risikoliste, Vorfall am Tisch (Kapitel @reagieren) | ein halber Tag |

Drei Sätze sollen am Ende sitzen: *Ich rufe zurück. Ich melde sofort. Ich bekomme dafür keinen Ärger.* Mehr behält ohnehin niemand.

Führe eine Liste mit Datum, Thema und Namen. Wer unter das BSI-Gesetz fällt, braucht sie als Nachweis (Abschnitt @nis-2). Miss den Erfolg an der Zahl der Meldungen und nicht daran, wie wenige bei einer Probe klicken. Steigt sie nach einer Schulung, hat sie gewirkt.

### Wenn doch jemand geklickt hat

Es wird passieren. Entscheidend ist, ob du es nach fünf Minuten erfährst oder nach sechs Tagen. Nenne allen eine Telefonnummer für diesen Fall und bedanke dich bei jedem Anruf. Danach: Rechner vom Netz trennen, aber *nicht* ausschalten, Passwort von einem sauberen Gerät aus ändern, laufende Sitzungen beenden. Wie es weitergeht, steht in Kapitel @reagieren.

## Konten außerhalb des Hauses

Manche der wichtigsten Schlüssel liegen bei Firmen, deren Namen im Büro kaum jemand kennt. Wer das Konto beim Verwalter deiner Domain (registrar) übernimmt, ändert einen einzigen DNS-Eintrag und bekommt ab dann eure Post. Damit lässt er sich bei fast jedem anderen Dienst ein neues Passwort schicken. Deine Firewall sieht davon nichts.

Lege eine Liste an. Beim Planungsbüro hat sie sechs Zeilen:

| Dienst | Wer ihn hat, kann | Vertragspartner | Verwalten dürfen | Zweiter Faktor | Weg zurück |
|---|---|---|---|---|---|
| Domain und DNS | Post und Website umleiten | das Büro | Chefin, Jonas | Sicherheitsschlüssel | Kundennummer und PIN im Umschlag |
| Postfächer | alles lesen, überall Passwörter zurücksetzen | das Büro | Jonas | Sicherheitsschlüssel | zweiter Schlüssel im Tresor |
| Internetanschluss, Telefon | Rufnummern umleiten | das Büro | Chefin | Kundenkennwort | Vertrag im Ordner |
| Website beim Hoster | Besucher angreifen | das Büro, früher die Agentur | Jonas, Agentur | App | Wiederherstellungscodes im Umschlag |
| Bank | Geld bewegen | das Büro | Chefin, Buchhaltung | Gerät der Bank | Filiale |
| Passwortmanager | alles darüber | das Büro | alle, je eigenes Konto | Sicherheitsschlüssel | Notfallblatt im Umschlag |

Geh jede Zeile mit fünf Fragen durch:

1. **Wem gehört der Vertrag?** Auffallend oft steht dort eine Agentur oder jemand, der „das damals schnell eingerichtet hat“. Trennt ihr euch im Streit, gehört ihm eure Domain. Lass den Vertrag umschreiben.
2. **An welche E-Mail-Adresse gehen die Meldungen?** Hängt das Konto der Domain an einer Adresse *unter* dieser Domain, sperrst du dich im Ernstfall doppelt aus. Nimm eine Adresse bei einem anderen Anbieter.
3. **Wie kommt man ohne Passwort hinein?** Der Weg für „Passwort vergessen“ ist auch ein Weg für Angreifer. Eine SMS an eine Nummer, die sich beim Anbieter umleiten lässt, ist schwächer als ein Sicherheitsschlüssel. Frage auch, was die Hotline am Telefon verlangt.
4. **Gibt es eine zweite Person?** Liegt Jonas im Krankenhaus, muss jemand anderes handeln können, mit einem *eigenen* Konto.
5. **Lässt sich die Domain sperren?** Viele Verwalter bieten eine Sperre gegen Umzug und Änderung an (transfer lock). Schalte sie ein.

**Beim Ausscheiden** arbeitest du dieselbe Liste ab. Konten außerhalb des Hauses kennt keine zentrale Anmeldung, und niemand sperrt sie automatisch. Entziehe den Zugang, beende laufende Sitzungen, ändere gemeinsam benutzte Passwörter und prüfe, ob Weiterleitungen im Postfach eingerichtet sind. Eine vergessene Weiterleitung schickt noch jahrelang Kopien nach draußen.

> **Praxistipp:** Trage das Ablaufdatum deiner Domains in den Kalender ein und bezahle für mehrere Jahre im Voraus. Eine Domain, die wegen einer geplatzten Lastschrift frei wird, kann jeder kaufen, samt aller Post, die noch an sie geschickt wird.

## Windows-Arbeitsplätze

Die meisten Schritte bisher galten Servern. Gearbeitet wird im Planungsbüro an zwölf Windows-Rechnern, und dort kommt auch die Post an. Vier Dinge zählen auf jedem davon: Wer hat Administratorrechte? Arbeitet der Virenschutz? Ist die Platte verschlüsselt? Und gilt das lokale Administratorpasswort nur hier?

### Vorher messen

Öffne die PowerShell als Administrator und halte den Stand fest. Die Gruppe der Administratoren heißt je nach Sprache anders, ihre Nummer `S-1-5-32-544` ist überall gleich:

```console
PS> Get-LocalGroupMember -SID S-1-5-32-544
PS> Get-MpComputerStatus | Format-List AMRunningMode,RealTimeProtectionEnabled,
      IsTamperProtected,AntivirusSignatureAge
PS> Get-BitLockerVolume | Format-Table MountPoint,VolumeStatus,ProtectionStatus
PS> Get-NetFirewallProfile | Format-Table Name,Enabled
PS> net accounts
```

| Prüfpunkt | Gut ist |
|---|---|
| Mitglieder der Administratoren | Nur Verwaltungskonten. Niemand, der dort täglich arbeitet |
| `RealTimeProtectionEnabled`, `IsTamperProtected` | beide `True` |
| `AntivirusSignatureAge` | 0 oder 1, das sind Tage |
| `ProtectionStatus` bei `C:` | `On`. Das Wort `FullyEncrypted` allein genügt nicht |
| Firewall | alle drei Profile `True` |
| Mindestlänge des Passworts | 12 oder mehr. Ab Werk steht dort 0 |

Die Mindestlänge setzt `net accounts /minpwlen:12`. Mit `/maxpwage:unlimited` schaffst du gleich den Zwang ab, das Passwort alle 42 Tage zu ändern. Er bringt nur `Sommer2026!` und danach `Herbst2026!` hervor. In einer Domäne gibt der Domänencontroller diese Werte vor (Kapitel @zentrale-anmeldung).

### Ohne Administratorrechte arbeiten

Ein Schadprogramm darf, was der angemeldete Mensch darf. Das erste Konto, das Windows bei der Einrichtung anlegt, ist ein Administrator, und meist bleibt es dabei. Lege zuerst ein zweites Konto für die Verwaltung an und probiere es aus. Nimm erst dann dem Alltagskonto die Rechte:

```console
PS> $pw = Read-Host -AsSecureString
PS> New-LocalUser verwaltung -Password $pw
PS> Add-LocalGroupMember -SID S-1-5-32-544 -Member verwaltung
PS> Remove-LocalGroupMember -SID S-1-5-32-544 -Member mira
```

Mira meldet sich ab und wieder an. Will ein Programm danach etwas am System ändern, fragt Windows nach Namen und Passwort von `verwaltung`. Kommt diese Frage, ohne dass Mira gerade etwas installiert, ruft sie an.

Rechne mit einem Programm, das angeblich Administratorrechte braucht. Oft will es nur in seinen eigenen Ordner schreiben. Gib dem Benutzer Rechte auf diesen einen Ordner, statt ihm den ganzen Rechner zu überlassen.

> **Neu seit August 2026:** Muss jemand Administrator bleiben, hilft der *Administratorschutz* (administrator protection) in Windows 11. Er gibt die hohen Rechte nur für die einzelne Aufgabe und verlangt dafür jedes Mal eine Bestätigung [11]. Schalte ihn zuerst auf einem einzelnen Rechner ein, denn manche ältere Software verträgt ihn nicht.

### Den Virenschutz prüfen, statt ihm zu glauben

Windows bringt mit Defender einen brauchbaren Virenschutz mit. Ob er wirklich eingreift, zeigt eine harmlose Testdatei, die EICAR-Datei. Ihr Inhalt ist zwischen den Herstellern vereinbart, und fast alle Programme schlagen darauf an [12]. Hier steht er in zwei Teilen, sonst würde womöglich dieses Buch gemeldet:

```console
PS> $e = 'X5O!P%@AP[4\PZX54(P^)7CC)7}$EICAR' +
         '-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*'
PS> New-Item -ItemType Directory C:\pruefung
PS> Set-Content C:\pruefung\test.txt $e
PS> Get-Content C:\pruefung\test.txt
Get-Content : Operation did not complete successfully because the file
contains a virus or potentially unwanted software.
PS> Get-MpThreat | Format-List ThreatName
ThreatName : Virus:DOS/EICAR_Test_File
```

So soll es aussehen. Beim ersten Versuch für dieses Kapitel sah es anders aus: Der Testrechner meldete Virenschutz und Echtzeitschutz als eingeschaltet, und die Datei ließ sich trotzdem in Ruhe lesen. Die Erklärung stand in einer anderen Liste:

```console
PS> (Get-MpPreference).ExclusionPath
C:\
D:\
```

Jemand hatte beide Laufwerke von der Prüfung *ausgenommen*. Beim Betreiber dieser Testrechner war das Absicht. In einem Büro stammt so ein Eintrag von einer Software, die „mit Virenschutz nicht läuft“, oder von einem Angreifer, der sich Ruhe verschafft. Entferne ihn mit `Remove-MpPreference -ExclusionPath 'C:\'` und wiederhole den Test. Danach kam die Meldung von oben.

Jeder Fund steht im Ereignisprotokoll `Microsoft-Windows-Windows Defender/Operational` unter der Nummer 1116. Ein Fund, den nur Mira sieht, hilft dir wenig. Diese Zeilen gehören in die Sammlung aus Kapitel @ueberwachen.

### Was Office nicht darf

Ein Makro ist erst gefährlich, wenn es etwas *startet*. Genau das verbietet eine Regel in Defender aus der Gruppe *Attack Surface Reduction* (ASR), unabhängig von der Ausgabe von Windows und Office [13]. Setze sie zuerst auf Beobachten:

```console
PS> $regel = 'd4f940ab-401b-4efc-aadc-ad5f3c50688a'
PS> Add-MpPreference -AttackSurfaceReductionRules_Ids $regel `
      -AttackSurfaceReductionRules_Actions AuditMode
PS> Get-MpPreference | Format-List AttackSurfaceReductionRules_*
```

Beim Beobachten schreibt Defender nur ins Protokoll, was er verhindert *hätte*. Findest du dort nach zwei Wochen kein Programm, das ihr braucht, ersetze `AuditMode` durch `Enabled`. Die Regel greift nur, wenn Office im üblichen Programmordner liegt und Defender der aktive Virenschutz ist.

### BitLocker und der Schlüssel, der woanders liegt

Einschalten lässt sich BitLocker ab der Ausgabe *Pro*. *Home* kennt die einfachere Geräteverschlüsselung. Sie springt von selbst an, wenn sich jemand mit einem Microsoft-Konto anmeldet, und legt den Schlüssel in *dieses* Konto [14]. Prüfe beides:

- Wer nur ein lokales Konto benutzt, kann eine verschlüsselte Platte ohne Schutz haben: Der Schlüssel liegt dann offen daneben [15]. Daran erkennst du es: `VolumeStatus` meldet `FullyEncrypted`, `ProtectionStatus` aber `Off`.
- Hat der frühere Praktikant den Rechner eingerichtet, liegt der Schlüssel womöglich in *seinem* privaten Konto. Microsoft kann einen verlorenen Schlüssel nicht wiederherstellen [16].

Den Wiederherstellungsschlüssel zeigt `manage-bde`:

```console
PS> manage-bde -protectors -get C:
    Numerical Password:
      ID: {9FE963EA-620B-41E7-9558-62A604CF570D}
      Password:
        257807-098197-641036-702944-538175-181500-379698-128854
```

Speichere ihn im Passwortmanager des Büros, zusammen mit dem Namen des Rechners und den ersten acht Zeichen der ID. Nach denen fragt der blaue Bildschirm, wenn es so weit ist. Meist ist es nach einem Update des BIOS so weit, am Montagmorgen.

Ob du mit so einem Schlüssel umgehen kannst, probierst du an einem leeren USB-Stick aus, hier `T:`. Verschlüssele ihn, sperre ihn und öffne ihn *nur* mit dem Wiederherstellungsschlüssel:

```console
PS> Enable-BitLocker T: -UsedSpaceOnly -PasswordProtector -Password $pw
PS> Set-Content T:\plan.txt hallo
PS> Add-BitLockerKeyProtector T: -RecoveryPasswordProtector
PS> Lock-BitLocker T: -ForceDismount
PS> Test-Path T:\plan.txt
False
PS> Unlock-BitLocker T: -RecoveryPassword 257807-098197-...
PS> Get-Content T:\plan.txt
hallo
```

### LAPS: Kein Administratorpasswort zweimal

Bei zwölf Rechnern ohne Domäne genügt der Passwortmanager: zwölf Einträge, zwölf Zufallspasswörter. In einer Domäne übernimmt das **LAPS** (Local Administrator Password Solution). Jeder Rechner denkt sich sein Passwort selbst aus, hinterlegt es im Verzeichnis und wechselt es regelmäßig. LAPS steckt in allen gepflegten Fassungen von Windows 11 und braucht Active Directory oder Entra ID als Ablage [17]. Mit Active Directory sind es vier Schritte [18]:

```console
PS> Update-LapsADSchema
PS> Set-LapsADComputerSelfPermission -Identity Arbeitsplaetze
PS> Set-LapsADReadPasswordPermission -Identity Arbeitsplaetze `
      -AllowedPrincipals 'BUERO\Arbeitsplatz-Admins'
```

Der vierte ist eine Gruppenrichtlinie für die Arbeitsplätze mit dem Ablageort *Active Directory*. Danach liest ein Berechtigter das Passwort mit `Get-LapsADPassword -Identity PC7 -AsPlainText`. Auch hier folgt die Gegenprobe: Mit Miras Konto darf derselbe Befehl kein Passwort liefern. Verschlüsselt liegt es im Verzeichnis erst, wenn die Domäne auf der Funktionsebene 2016 oder höher läuft. Darunter schützen es nur die Leserechte.

### Nachher messen

Wiederhole die Befehle vom Anfang und lege die zweite Liste neben die erste. Trage je Rechner fünf Werte ein: Administratoren, Virenschutz, Ausnahmen, `ProtectionStatus`, Ablageort des Schlüssels. Bei zwölf Rechnern ist das eine halbe Seite, und mindestens ein Feld wird dich überraschen.

## Einmal richtig, dann immer gleich

Einen Server von Hand zu härten, ist eine gute Übung. Beim zehnten schleichen sich Unterschiede ein. Halte die Schritte deshalb in einem Skript oder in einem Werkzeug wie **Ansible** fest. Das hat drei Vorteile: Alle Systeme sind gleich, die Änderungen liegen in der Versionsverwaltung, und nach einem Vorfall baust du neu auf, statt zu reparieren. Die Hochschule in der Fallstudie nennt genau das als einen Grund, warum manches schnell wieder lief.

Ein kleiner Anfang ist die Vorlage aus Kapitel @labor. Härtest du die *Vorlage*, sind alle künftigen Kopien gehärtet.

## Übung: Vorher und nachher

**Teil A: Messen (20 Minuten).** Lass Lynis auf der Debian-Vorlage laufen. Sichere Index und Vorschläge in eine Datei mit Datum. Halte auch fest: Zahl der lauschenden Dienste, der eingeschalteten Dienste und der anmeldefähigen Konten.

```console
# lynis audit system --quick --no-colors > lynis-vorher.txt
# ss -tuln | tail -n +2 | wc -l
# systemctl list-unit-files --type=service --state=enabled | grep -c enabled
# grep -vE '(nologin|false)$' /etc/passwd
```

**Teil B: Härten (60 Minuten).** Arbeite die Schritte 1 bis 5 ab. Lege vorher einen Sicherungspunkt an.

**Teil C: Noch einmal messen (15 Minuten).** Vergleiche die Zahlen. Schreibe zu drei Vorschlägen von Lynis, die du *nicht* umsetzt, eine Begründung in einem Satz.

**Teil D: Die eigene Post (30 Minuten).** Frage von deinem eigenen Rechner aus SPF und DMARC für deine Domain und für zwei Geschäftspartner ab. Schreibe dann die Rückrufregel für dein Büro oder deinen Verein und lass sie unterschreiben.

**Teil E: Die Konten draußen (30 Minuten).** Fülle die Tabelle aus Abschnitt @konten-außerhalb-des-hauses für deine eigene Domain und dein wichtigstes Postfach aus. Probiere bei einem der beiden den Weg zurück wirklich aus.

**Teil F: Das gemeinsame Laufwerk (45 Minuten).** Richte auf `web` die Freigabe aus Abschnitt @gemeinsame-laufwerke-ein-projekt-nicht-alle ein. Damit sie nur auf der Maschine selbst erreichbar ist, ergänze im Abschnitt `[global]` die Zeilen `interfaces = lo` und `bind interfaces only = yes`. Führe den Beweis als Mira. Schließe dann das Projekt Nord und zeige, dass auch Jonas dort nichts mehr ändern kann. Entferne Samba am Ende wieder.

**Teil G: Ein Windows-Arbeitsplatz (30 Minuten).** Miss einen Rechner mit den Befehlen aus Abschnitt @windows-arbeitsplätze. Lege die Testdatei an und lies die Liste der Ausnahmen. Finde dann den Wiederherstellungsschlüssel dieses Rechners, *ohne* den Rechner zu benutzen. Lösche am Ende den Ordner `C:\pruefung`.

**Teil H: Die Host-Firewall (60 Minuten).** Setze die Aufgabe aus Abschnitt @die-host-firewall-auf-servern auf `gast` mit nftables um. Damit du die Wirkung der Host-Firewall siehst, musst du auf `fw` vorübergehend den Weg freigeben: von LAN und DMZ zum Gastnetz, Port 22. Führe die Nachweise von `admin` und von `web`. Setze danach in der nft-Datei die Zeile `tcp dport 22 drop` einmal vor und einmal hinter die Erlaubnis. Sage das Ergebnis vorher voraus und vergleiche es mit Übung @übung-von-der-matrix-zum-bestandenen-test, Teil D. Ergänze zum Schluss deine Regelmatrix aus Kapitel @firewalls-planen um eine Spalte „innerhalb der Zone“. Was müssen Geräte derselben Zone voneinander wirklich?

<details>
<summary>Lösungshinweise</summary>

**Teil D:** Antwortet `dig` bei `_dmarc` gar nicht, gibt es keinen Eintrag, und jeder kann den Namen missbrauchen. Steht dort `p=none`, wird bisher nur beobachtet. Das ist ein guter Anfang, aber noch kein Schutz. Ein `~all` im SPF-Eintrag stuft fremde Server als verdächtig ein, ein `-all` als unzulässig.

**Teil E:** Ein häufiger Fund: Das Konto der Domain gehört einer Person, die ihr nicht mehr erreicht. Dann beginnt der Umzug des Vertrags heute, denn er kann Wochen dauern.

**Teil F:** `ss -tlnp` zeigt für `smbd` nur `127.0.0.1:445`. Kann Jonas nach dem Schließen noch eine Datei überschreiben, fehlt das `chown`. Bekommt Mira schon beim Verbinden eine Absage, fehlt sie in der Gruppe `buero` oder hat noch kein Samba-Passwort. Aufräumen: `apt purge samba smbclient`, dann `rm -r /srv/projekte` und `userdel -r mira`.

**Teil G:** Bleibt die Testdatei lesbar, sieh zuerst nach den Ausnahmen und dann nach `AMRunningMode`. Steht dort nicht `Normal`, ist ein anderer Virenschutz zuständig, und du prüfst dessen Meldung. Findest du den Schlüssel nicht, zeigt ihn `manage-bde`, solange der Rechner noch läuft. Das ist der richtige Tag, ihn aufzuschreiben.

**Teil H:** Vergiss nicht, die vorübergehende Regel auf `fw` wieder zu entfernen und die Nachweistabelle aus Kapitel @pf-einrichten noch einmal zu prüfen. Steht die Sperre vor der Erlaubnis, ist SSH gesperrt, denn die erste passende Regel entscheidet. Dahinter hat sie für die Verwaltung keine Wirkung. Bei pf war es genau umgekehrt. Was Geräte derselben Zone voneinander müssen, lautet bei Arbeitsplätzen meist „nichts“. Bei Servern können es Datenbankverbindungen oder Datensicherungen sein, und zwar benannte zwischen bestimmten Rechnern.

</details>

### So prüfst du deine Lösung

- Vorher und Nachher stehen in Zahlen nebeneinander.
- Du kannst dich nach der Härtung noch anmelden, ein Konto außerhalb der Gruppe `ssh-nutzer` nicht.
- Ein Neustart ändert nichts am Ergebnis.
- `admin` erreicht auf `gast` Port 22, `web` nicht. Auch nach einem Neustart.
- Du weißt, wem deine Domain gehört und wie du ohne Passwort an ihr Konto kommst.
- Du kennst die DMARC-Stufe deiner Domain, und die Rückrufregel hängt unterschrieben dort, wo überwiesen wird.
- Der Virenschutz hat die Testdatei gemeldet, und der Wiederherstellungsschlüssel liegt an einem zweiten Ort.
- Mira kann in einem fremden Projekt lesen, aber nichts ändern, umbenennen oder löschen.

## Zusammenfassung

- Härten heißt weglassen, was nicht gebraucht wird, und begrenzen, was bleibt.
- Sicherheitsupdates laufen automatisch, auch der Neustart gehört dazu.
- Persönliche Konten, kein Passwort zweimal, Ausgeschiedene sofort sperren.
- Rechte nur so weit, wie die Aufgabe reicht.
- Auf Linux-Servern steht die Host-Firewall in einer nftables-Datei: `inet` für beide IP-Versionen, bestehende Verbindungen ausdrücklich erlaubt. Container können sie umgehen, also wird von außen gemessen.
- Auf gemeinsamen Laufwerken schreibt nur die Projektgruppe, in abgeschlossenen Projekten niemand.
- Lynis zeigt Veränderungen, keine absolute Sicherheit.
- An Windows-Arbeitsplätzen zählen vier Dinge: keine Administratorrechte im Alltag, ein *geprüfter* Virenschutz, eine verschlüsselte Platte mit Schlüssel an anderem Ort, kein lokales Passwort zweimal.
- Die Konten für Domain, Post und Anschluss gehören dem Büro, haben einen zweiten Faktor und einen geprüften Weg zurück.
- Geübt wird kurz und oft, mit echten Fällen. Mehr Meldungen sind ein gutes Zeichen.
- SPF, DKIM und DMARC schützen den eigenen Namen, die Rückrufregel schützt das Geld.

### Kontrollfragen

1. Warum ist ein nicht installiertes Programm besser als ein aktualisiertes?
2. Ein Kollege geht. Du sperrst sein Passwort mit `passwd -l`. Reicht das?
3. Was ist gefährlicher: ein Server mit Lynis-Index 60 oder einer, der noch nie gemessen wurde?
4. Ein Lieferant teilt per Mail eine neue Bankverbindung mit. Absender und DMARC stimmen. Was tust du?
5. Warum ist das Konto beim Verwalter der Domain wertvoller als das Passwort des Webservers?
6. Warum bekommt auch die Chefin nicht überall Schreibrechte?
7. Ein Rechner meldet den Echtzeitschutz als eingeschaltet. Was fehlt noch zum Beweis?
8. Warum steht in der nft-Datei `table inet` und nicht `table ip`?
9. `ufw status` zeigt Port 3000 als gesperrt, nmap meldet ihn als offen. Wie kann das sein?

<details>
<summary>Antworten</summary>

1. Es kann keine unbekannte Schwachstelle enthalten, braucht keine Pflege und taucht in keiner Meldung mehr auf.
2. Nein. Mit einem SSH-Schlüssel kann er sich womöglich weiterhin anmelden. Zusätzlich braucht es ein Ablaufdatum für das Konto oder das Entfernen des Schlüssels, dazu das Ende laufender Sitzungen und Zugänge bei anderen Diensten.
3. Das lässt sich nicht sagen, denn vom zweiten weißt du nichts. Der Wert der Messung liegt im Wissen, nicht in der Zahl.
4. Zurückrufen, unter der Nummer aus dem eigenen Adressbuch. DMARC belegt nur, dass die Mail aus dem Postfach des Lieferanten kommt. Ob dort noch der Lieferant sitzt, belegt es nicht.
5. Wer die Domain umleitet, bekommt die Post und kann damit Passwörter bei anderen Diensten zurücksetzen. Vom Webserver aus kommt man nicht so weit.
6. Ein Schadprogramm in ihrem Konto dürfte sonst alles ändern. Rechte richten sich nach der Aufgabe, nicht nach dem Rang.
7. Eine Testdatei, die er auch meldet. Ausnahmen für ganze Laufwerke ändern an der Statusanzeige nichts.
8. Damit dieselben Regeln auch für IPv6 gelten.
9. Wahrscheinlich veröffentlicht ein Container den Port, und dessen Regeln greifen vor denen von `ufw`.

</details>

### Neue Begriffe

Härtung, Angriffsfläche, Minimale Rechte, Rechteausweitung, nftables, Setgid, Chef-Betrug, SPF, DKIM, DMARC, LAPS. Kurze Erklärungen stehen im Glossar (Kapitel @glossar).

### Ausblick

Du hast geschützt, was sich schützen lässt. Der Rest heißt Restrisiko. Wenn alles andere versagt, entscheidet die Datensicherung, ob aus dem Vorfall eine Anekdote wird oder das Ende. In der Fallstudie hat sie die Hochschule gerettet. Kapitel @datensicherung baut eine, die auch ein Administrator auf dem Server nicht löschen kann.

## Quellen {-}

1. Lynis, <https://cisofy.com/lynis/>
2. CIS Benchmarks, <https://www.cisecurity.org/cis-benchmarks>
3. Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, 29. April 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf>
4. OpenBSD-Handbuchseiten doas.conf(5) und syspatch(8), <https://man.openbsd.org>
5. Microsoft: Macros from the internet are blocked by default in Office, <https://learn.microsoft.com/en-us/microsoft-365-apps/security/internet-macros-blocked>
6. BSI: Technische Richtlinie TR-03182, Email Authentication, Version 1.0, 24. Januar 2024, Abschnitte 4.1.1 bis 4.1.11, <https://www.bsi.bund.de/dok/TR-03182>
7. IETF: RFC 9989, Domain-Based Message Authentication, Reporting, and Conformance (DMARC), Mai 2026, <https://datatracker.ietf.org/doc/rfc9989/>
8. Polizei Berlin: Geschäftsführer-Schwindel (CEO-Fraud), <https://www.berlin.de/polizei/aufgaben/praevention/betrug/artikel.693958.php>
9. Samba: Handbuchseite smb.conf(5), <https://www.samba.org/samba/docs/current/man-html/smb.conf.5.html>
10. BSI: Deepfakes, Gefahren und Gegenmaßnahmen, abgerufen am 24. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Informationen-und-Empfehlungen/Kuenstliche-Intelligenz/Deepfakes/deepfakes.html>
11. Microsoft: Administrator protection, <https://learn.microsoft.com/en-us/windows/security/application-security/application-control/administrator-protection>
12. EICAR: Anti-Malware Testfile, <https://www.eicar.org/download-anti-malware-testfile/>
13. Microsoft: Attack surface reduction rules reference, <https://learn.microsoft.com/en-us/defender-endpoint/attack-surface-reduction-rules-reference>
14. Microsoft: Device Encryption in Windows, <https://support.microsoft.com/help/4502379/windows-10-device-encryption>
15. Microsoft: BitLocker overview, <https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker/>
16. Microsoft: Find your BitLocker recovery key, <https://support.microsoft.com/help/4530477/windows-10-finding-your-bitlocker-recovery-key>
17. Microsoft: What is Windows LAPS?, <https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-overview>
18. Microsoft: Get started with Windows LAPS and Windows Server Active Directory, <https://learn.microsoft.com/en-us/windows-server/identity/laps/laps-scenarios-windows-server-active-directory>

Die gezeigte Ausgabe von Lynis stammt aus Version 3.0.9 auf einer Ubuntu-Testmaschine. Die DNS-Einträge in Abschnitt @e-mail-technik-und-eine-regel-für-menschen sind Beispiele und wurden nicht mit einem Mailserver ausprobiert. Freigabe und Rechte aus Abschnitt @gemeinsame-laufwerke-ein-projekt-nicht-alle wurden mit Samba 4.22 auf Debian 13 geprüft, die Angaben zu Windows und NAS nicht. Die Befehle aus Abschnitt @windows-arbeitsplätze für Konten, Virenschutz und Messung liefen auf Windows 11 Enterprise (Build 26200), die für BitLocker dort auf einer virtuellen Platte anstelle des USB-Sticks. Nicht ausprobiert sind die Geräteverschlüsselung in Windows Home, der Administratorschutz, LAPS mit einem Verzeichnis (auch nicht mit der Samba-Domäne aus Kapitel @zentrale-anmeldung) und die Office-Regel mit einem echten Makro. Diese Teile folgen der Dokumentation von Microsoft.
