# Kapitel 15: Systeme härten

**Lernziel:** Nach diesem Kapitel kannst du ein System nach einer Checkliste härten, die Verbesserung messen und eine Datensicherung wirklich zurückspielen.

**Voraussetzungen:** Kapitel 4, 5 und 13.

## 15.1 Dreimal dasselbe Passwort

In der Fallstudie aus Kapitel 14 entschied ein kleines Detail über das Ausmaß des Schadens. Auf drei Servern gab es ein lokales Administratorkonto. Es stammte von jemandem, der längst nicht mehr dort arbeitete, das Passwort war schwach und auf allen dreien gleich. Wer es auf dem ersten fand, hatte die anderen zwei umsonst.

Keine Firewall hätte daran etwas geändert. **Härtung** (hardening) heißt, einem System alles zu nehmen, was es nicht braucht, und den Rest so einzustellen, dass ein Fehler möglichst wenig Folgen hat. Das ist keine Kunst, sondern Sorgfalt. Sie lässt sich in eine Liste fassen, und eine Liste lässt sich abarbeiten, messen und wiederholen.

## 15.2 Angriffsfläche und minimale Rechte

Zwei Begriffe tragen das ganze Kapitel.

Die **Angriffsfläche** (attack surface) ist die Summe aller Stellen, an denen jemand ansetzen könnte: offene Ports, installierte Programme, Benutzerkonten, Dateien mit zu weiten Rechten. Jede Stelle weniger ist eine Sorge weniger. Ein Programm, das nicht installiert ist, hat keine Schwachstelle und braucht kein Update.

![Vor und nach der Härtung: Aus vielen Zugängen werden wenige](../images/angriffsflaeche.svg)

*Abbildung 15.1: Dasselbe System vor und nach der Härtung. Kein einzelner Schritt ist groß, die Summe schon.*

**Minimale Rechte** (least privilege) heißt: Jeder Mensch und jedes Programm bekommt genau das, was für die Aufgabe nötig ist. Dann bleibt ein Einbruch klein. Um mehr zu bekommen, muss der Angreifer eine weitere Hürde nehmen, die **Rechteausweitung** (privilege escalation), und die kostet Zeit und hinterlässt Spuren.

## 15.3 Die sieben Schritte

Die Reihenfolge ist nach Nutzen sortiert. Wer nach Schritt 3 aufhören muss, hat trotzdem viel erreicht.

### Schritt 1: Aktuell halten

Die meisten erfolgreichen Angriffe auf Server nutzen bekannte Lücken, für die es längst eine Korrektur gibt. Zwischen Bekanntwerden und Ausnutzung liegen nach den Zahlen aus Kapitel 1 oft nur noch Tage. Deshalb müssen Sicherheitsupdates von selbst laufen.

| System | Automatische Sicherheitsupdates |
|---|---|
| Debian, Ubuntu | `apt install unattended-upgrades`, dann `dpkg-reconfigure -plow unattended-upgrades` |
| Fedora, Red Hat | `dnf install dnf-automatic`, dann den zugehörigen Timer einschalten |
| OpenBSD | `syspatch` per `cron` melden lassen, einspielen mit einem kurzen Blick |
| Windows | Windows Update, in Firmen zentral gesteuert |
| macOS | Automatische Updates, „Sicherheitsmaßnahmen installieren“ einschalten |

Zwei Dinge gehen dabei regelmäßig schief. Ein neuer Kernel wirkt erst nach einem **Neustart**. Auf Debian verrät die Datei `/var/run/reboot-required`, dass einer aussteht. Und Programme, die du *nicht* über die Paketverwaltung installiert hast, aktualisiert niemand für dich. Führe eine Liste davon, auch von Containern.

### Schritt 2: Weglassen

Du kennst das Vorgehen aus Kapitel 4: lauschende Dienste auflisten, fünf Fragen stellen, abschalten. Dazu kommt hier das Entfernen:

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
- **SSH nur mit Schlüssel,** wie in Kapitel 5.
- **Kein Passwort zweimal.** Lokale Administratorkonten brauchen auf jedem Rechner ein eigenes, zufälliges Passwort. In Windows-Netzen erledigt das die kostenlose Funktion LAPS, die auch die Hochschule aus der Fallstudie danach eingeführt hat. Sonst hilft ein Passwortmanager für das Team.
- **Zweiter Faktor** für alles, was aus dem Internet erreichbar ist, und für alle Administratoren. Am besten widersteht ein Sicherheitsschlüssel dem Phishing (Abschnitt 5.6).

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

Eingehend alles sperren, Nötiges erlauben, wie in Kapitel 13. Das fängt auf, was in Schritt 2 übersehen wurde.

### Schritt 6: Daten auf dem Datenträger

Notebooks werden gestohlen, Festplatten ausgetauscht. Verschlüssele den ganzen Datenträger: BitLocker auf Windows, FileVault auf macOS, LUKS auf Linux, `softraid` auf OpenBSD. Bewahre den Wiederherstellungsschlüssel *außerhalb* des Geräts auf und probiere ihn einmal aus.

Die Verschlüsselung schützt ein ausgeschaltetes Gerät. Läuft es und ist jemand angemeldet, liegen die Daten offen.

### Schritt 7: Aufzeichnen und Zeit

Sorge dafür, dass die Uhr stimmt (`timedatectl` auf Linux, `ntpctl -s status` auf OpenBSD) und dass die Protokolle den Rechner *verlassen*. Wer einen Server übernimmt, löscht als Erstes dort die Spuren. Wie das geht, zeigt Kapitel 16.

## 15.4 Messen mit Lynis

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

Ausführlichere Vorgaben findest du in den CIS Benchmarks für viele Systeme und in den Bausteinen des BSI. Sie sind umfangreich. Übernimm sie nicht blind, sondern lies sie als Ideensammlung.

## 15.5 Besonderheiten der Systeme

| System | Lohnt sich besonders |
|---|---|
| **OpenBSD** | Schon sparsam eingerichtet. Wenig hinzuinstallieren, `rcctl ls on` durchsehen |
| **Linux** | Vorhandene Schutzsysteme (AppArmor, SELinux) eingeschaltet *lassen*. „SELinux ausschalten“ ist der schlechteste Rat vieler Anleitungen |
| **Windows** | Benutzer ohne Administratorrechte, Makros aus dem Internet sperren, SMBv1 entfernen, Virenschutz mit zentraler Meldung |
| **macOS** | FileVault, automatische Updates, Freigaben aus, Programme nur aus geprüften Quellen |
| **Netzgeräte** | Standardpasswort ändern, Verwaltung nur aus der Technikverwaltung, Ende der Herstellerunterstützung notieren |

Der letzte Punkt gilt für alles: Notiere bei der Anschaffung, *bis wann* es Updates gibt. Danach ist ein Gerät kein Schnäppchen mehr, sondern ein Fall für eine eigene Zone wie die der Haustechnik in Abschnitt 14.4 oder für den Wertstoffhof.

## 15.6 Datensicherung: die letzte Schicht

Wenn alles andere versagt, entscheidet die Datensicherung, ob aus dem Vorfall eine Anekdote wird oder das Ende. In der Fallstudie hat sie die Hochschule gerettet. Das erfundene Planungsbüro aus Kapitel 1 hatte sie auf demselben Laufwerk.

### Drei, zwei, eins, null

- **Drei** Kopien der Daten,
- auf **zwei** verschiedenen Arten von Speicher,
- **eine** davon an einem anderen Ort,
- und **null** Fehler bei der letzten Rücksicherung.

Seit es Erpressungssoftware gibt, kommt eine Forderung hinzu: Mindestens eine Kopie darf vom laufenden System aus **nicht veränderbar** sein. Ein Angreifer mit Administratorrechten löscht sonst zuerst die Sicherung.

### Holen statt bringen

Üblich ist, dass der Server seine Daten zum Sicherungsspeicher *schickt*. Dafür braucht er dessen Zugangsdaten, und die hat dann auch der Einbrecher. Besser ist die umgekehrte Richtung: Der Sicherungsrechner steht in der Technikverwaltung, meldet sich beim Server an und *holt* die Daten. Der Server weiß nicht einmal, wohin. In der Regelmatrix ist das ein einziger Eintrag, von der Technikverwaltung zu den Servern.

Geht nur das Bringen, dann benutze einen Speicher, der ausschließlich das *Hinzufügen* erlaubt. Programme wie `restic` und `borg` unterstützen eine solche Betriebsart und verschlüsseln nebenbei.

### Rücksicherung üben

Eine **Rücksicherung** (restore), die nie geprobt wurde, ist eine Vermutung. Übe drei Stufen in steigenden Abständen:

| Übung | Wie oft | Frage |
|---|---|---|
| Eine Datei zurückholen | monatlich | Geht es überhaupt? |
| Einen ganzen Server wiederherstellen | halbjährlich | Wie lange dauert es? |
| Mehrere Systeme in der richtigen Reihenfolge | jährlich | Was brauchen wir zuerst? |

Die dritte Übung fördert oft Überraschendes zutage: Die Zugangsdaten zur Datensicherung liegen im Passwortmanager, und der läuft auf dem Server, der gerade wiederhergestellt werden soll.

## 15.7 Einmal richtig, dann immer gleich

Einen Server von Hand zu härten, ist eine gute Übung. Beim zehnten schleichen sich Unterschiede ein. Halte die Schritte deshalb in einem Skript oder in einem Werkzeug wie **Ansible** fest. Das hat drei Vorteile: Alle Systeme sind gleich, die Änderungen liegen in der Versionsverwaltung, und nach einem Vorfall baust du neu auf, statt zu reparieren. Die Hochschule in der Fallstudie nennt genau das als einen Grund, warum manches schnell wieder lief.

Ein kleiner Anfang ist die Vorlage aus Kapitel 2. Härtest du die *Vorlage*, sind alle künftigen Kopien gehärtet.

## 15.8 Übung: Vorher und nachher

**Teil A: Messen (20 Minuten).** Lass Lynis auf der Debian-Vorlage laufen. Sichere Index und Vorschläge in eine Datei mit Datum. Halte auch fest: Zahl der lauschenden Dienste, der eingeschalteten Dienste und der anmeldefähigen Konten.

```console
# lynis audit system --quick --no-colors > lynis-vorher.txt
# ss -tuln | tail -n +2 | wc -l
# systemctl list-unit-files --type=service --state=enabled | grep -c enabled
# grep -vE '(nologin|false)$' /etc/passwd
```

**Teil B: Härten (60 Minuten).** Arbeite die Schritte 1 bis 5 ab. Lege vorher einen Sicherungspunkt an.

**Teil C: Noch einmal messen (15 Minuten).** Vergleiche die Zahlen. Schreibe zu drei Vorschlägen von Lynis, die du *nicht* umsetzt, eine Begründung in einem Satz.

**Teil D: Rücksichern (45 Minuten).** Lege auf `web` ein Verzeichnis mit fünf Dateien an. Lass `admin` es mit `rsync` über SSH abholen (das Programm muss auf beiden Maschinen installiert sein). Lösche dann das Verzeichnis auf `web` und stelle es wieder her. Stoppe die Zeit. Beweise mit Prüfsummen, dass alles unverändert ist.

<details>
<summary>Lösungshinweise</summary>

**Teil D:** Auf `web`:

```console
$ cd daten && find . -type f -exec sha256sum {} + > ../summen.txt
```

Auf `admin` abholen und nach dem Löschen zurückspielen:

```console
$ rsync -a jonas@10.10.30.10:daten/ sicherung/
$ rsync -a sicherung/ jonas@10.10.30.10:daten/
```

Dann auf `web` prüfen mit `cd daten && sha256sum -c ../summen.txt`. Steht überall `OK`, ist der Beweis erbracht. Beachte die Richtung: `admin` meldet sich bei `web` an, nicht umgekehrt. Nach der Regelmatrix wäre es andersherum gar nicht möglich.

</details>

### So prüfst du deine Lösung

- Vorher und Nachher stehen in Zahlen nebeneinander.
- Du kannst dich nach der Härtung noch anmelden, ein Konto außerhalb der Gruppe `ssh-nutzer` nicht.
- Die Rücksicherung ist mit Prüfsummen belegt, und du kennst die Dauer.
- Ein Neustart ändert nichts am Ergebnis.

## 15.9 Zusammenfassung

- Härten heißt weglassen, was nicht gebraucht wird, und begrenzen, was bleibt.
- Sicherheitsupdates laufen automatisch, auch der Neustart gehört dazu.
- Persönliche Konten, kein Passwort zweimal, Ausgeschiedene sofort sperren.
- Rechte nur so weit, wie die Aufgabe reicht.
- Lynis zeigt Veränderungen, keine absolute Sicherheit.
- Die Sicherung wird geholt, nicht gebracht, und mindestens eine Kopie ist unveränderbar.
- Nur eine geübte Rücksicherung ist eine Datensicherung.

### Kontrollfragen

1. Warum ist ein nicht installiertes Programm besser als ein aktualisiertes?
2. Ein Kollege geht. Du sperrst sein Passwort mit `passwd -l`. Reicht das?
3. Was ist gefährlicher: ein Server mit Lynis-Index 60 oder einer, der noch nie gemessen wurde?
4. Die Datensicherung liegt auf einem Netzlaufwerk, das am Server dauerhaft eingebunden ist. Was fehlt?

<details>
<summary>Antworten</summary>

1. Es kann keine unbekannte Schwachstelle enthalten, braucht keine Pflege und taucht in keiner Meldung mehr auf.
2. Nein. Mit einem SSH-Schlüssel kann er sich womöglich weiterhin anmelden. Zusätzlich braucht es ein Ablaufdatum für das Konto oder das Entfernen des Schlüssels, dazu das Ende laufender Sitzungen und Zugänge bei anderen Diensten.
3. Das lässt sich nicht sagen, und das ist die Antwort: Vom zweiten weißt du nichts. Der Wert der Messung liegt im Wissen, nicht in der Zahl.
4. Die Unabhängigkeit. Wer den Server beherrscht, erreicht auch die Sicherung. Es fehlt mindestens eine Kopie, die von dort nicht veränderbar ist, und eine an einem anderen Ort.

</details>

### Neue Begriffe

Härtung, Angriffsfläche, Minimale Rechte, Rechteausweitung, Rücksicherung. Kurze Erklärungen stehen im Glossar (Kapitel 21).

### Ausblick

Du hast geschützt, was sich schützen lässt. Der Rest heißt Restrisiko. In Kapitel 16 sorgst du dafür, dass du es bemerkst, wenn es eintritt, und zwar nach Minuten statt nach sechs Tagen.

## Quellen

1. Lynis, <https://cisofy.com/lynis/>
2. CIS Benchmarks, <https://www.cisecurity.org/cis-benchmarks>
3. Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, 29. April 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf>
4. OpenBSD-Handbuchseiten doas.conf(5) und syspatch(8), <https://man.openbsd.org>

Die gezeigte Ausgabe von Lynis stammt aus Version 3.0.9 auf einer Ubuntu-Testmaschine.
