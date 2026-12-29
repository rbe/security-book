# Datensicherung im kleinen Büro

**Lernziel:** Nach diesem Kapitel hat dein Büro drei Kopien seiner Daten, eine davon in einem anderen Haus, und du hast eine Datei und einen ganzen Ordner daraus zurückgeholt.

**Voraussetzungen:** Kapitel @network-and-command-line und @workplaces. Für die Übung brauchst du deinen eigenen Rechner und einen USB-Stick oder eine USB-Platte, die leer sein darf.

> **Zum Stand:** Die Befehle für `restic` liefen im Dezember 2026 auf Debian 13 (Version 0.18.0), Windows Server 2025 und macOS 26 (beide Version 0.20.0), mit einem Ordner anstelle der USB-Platte. Die Freigabe für das NAS wurde in einem Nachbau des Büronetzes geprüft, ein echtes NAS wurde nicht eingerichtet. Nicht ausprobiert wurden auch das Sicherungsprogramm eines NAS, das Tauschen der Platten, ein Onlinespeicher und eine Freigabe auf einem Windows-Server. Die drei Stände in der Liste entstanden am selben Tag, `restic` bekam die Wochentage mit `--time` vorgegeben.

## Acht Monate Erfolg {#eight-months-of-success}

Das Planungsbüro wechselte im Frühjahr seinen Dateiserver. Die Projektdaten zogen in einen neuen Ordner um, die Datensicherung zog nicht mit. Jede Nacht sicherte sie den alten Ordner, der jetzt leer war, und meldete am Morgen: „Erfolgreich, 0 Fehler.“ Das stimmte sogar.

Im November löschte Jonas versehentlich ein Projekt und erfuhr, was die Meldung wert war.

Niemand will eine Datensicherung haben. Man will die Daten *zurück*haben. Deshalb beginnt dieses Kapitel mit dem Bauen und endet mit dem Zurückholen, und erst danach gilt die Sicherung als eingerichtet.

## Was eine Sicherung aushalten muss {#what-a-backup-must-survive}

Die bekannte **3-2-1-Regel** (3-2-1 rule) hat inzwischen eine vierte Zahl bekommen:

- **Drei** Kopien der Daten, das Original mitgezählt,
- auf **zwei** verschiedenen Arten von Speicher,
- **eine** davon an einem anderen Ort,
- und **null** Fehler bei der letzten Rücksicherung.

Seit es Erpressungssoftware gibt, kommt eine Forderung hinzu: Mindestens eine Kopie muss *offline* liegen. Das BSI nennt eine Datensicherung die wichtigste vorbeugende Maßnahme gegen Erpresser und verlangt, sie nach dem Sichern vom übrigen Netz zu trennen [1]. Wer im Netz ist und Administratorrechte hat, löscht nämlich zuerst die Sicherung.

Geh die Fälle einzeln durch, dann siehst du, wofür jede Kopie da ist:

| Was geschieht | Zweite Platte im selben Gerät | NAS im Büro | USB-Platte bei der Chefin zu Hause |
|---|---|---|---|
| Jemand löscht einen Ordner | verloren | hilft | hilft, Stand der letzten Woche |
| Eine Platte stirbt | hilft | hilft | hilft |
| Der ganze Server stirbt | verloren | hilft | hilft |
| Erpresser übernehmen den Server | verloren | hilft, wenn der Server dort nichts löschen darf | hilft |
| Erpresser übernehmen auch das NAS | verloren | verloren | hilft |
| Das Haus brennt | verloren | verloren | hilft |

Die erste Spalte ist das, was in Prospekten **RAID** heißt: Zwei oder mehr Platten arbeiten zusammen, und eine darf ausfallen. Das ist nützlich, damit am Dienstag weitergearbeitet wird. Eine Sicherung ist es nicht, denn gelöscht wird auf beiden Platten zugleich.

Zwei Zahlen legst du fest, bevor du etwas einrichtest. **Wie viel Arbeit darf verloren gehen?** Das ist der **RPO** (recovery point objective). Bei einer Sicherung pro Nacht ist es schlimmstenfalls ein ganzer Tag. **Wie lange darf das Zurückholen dauern?** Das ist der **RTO** (recovery time objective). Diese Zahl kennst du erst, wenn du es ausprobiert und die Zeit gestoppt hast. Beide sind Entscheidungen der Leitung, denn beide kosten Geld.

## Was hineingehört {#what-belongs-in-it}

Eine Sicherung kann nur zurückgeben, was sie mitgenommen hat. Jonas schreibt deshalb zuerst eine Liste, und zwar mit den Leuten, die mit den Daten arbeiten:

| Was | Wo es liegt | Wie es in die Sicherung kommt |
|---|---|---|
| Projekte, Verwaltung, Personal | Büroserver | jede Nacht |
| Buchhaltung | Programm auf dem Rechner der Buchhaltung | Das Programm schreibt abends selbst einen Export auf den Server |
| Dateien auf dem Desktop | überall | gar nicht. Wer etwas behalten will, legt es auf den Server |
| Postfächer und Dateien in der Cloud | beim Anbieter | eigene Sicherung, denn der Papierkorb des Anbieters hat ein Ablaufdatum (Abschnitt @the-recycle-bin-is-not-a-backup) |
| Einstellungen von Router und NAS | im Gerät | Export nach jeder Änderung, in den Ordner Verwaltung |
| Lizenzen und Installationsdateien | in alten Mails | in den Ordner Verwaltung |

Die zweite Zeile verdient einen Blick. Buchhaltung, Warenwirtschaft und Zeiterfassung benutzen fast immer eine Datenbank, und deren Dateien ändern sich ständig. Kopierst du sie im laufenden Betrieb, bekommst du den Anfang von vorhin und das Ende von jetzt. Solche Programme haben eine eigene Sicherungsfunktion. Die benutzt du, und deine Datensicherung nimmt deren Ergebnis mit.

Die dritte Zeile ist eine Regel für Menschen. Sag sie laut, denn auf jedem Desktop liegt mindestens eine Datei namens `Angebot_final_neu2`.

## Die tägliche Kopie: das NAS holt ab {#the-daily-copy-the-nas-fetches-it}

Ein **NAS** (network attached storage) ist ein kleiner Rechner mit Platten, der nichts anderes tut als aufbewahren. Fast alle bringen ein Sicherungsprogramm mit Weboberfläche mit. Entscheidend ist, in welche Richtung es arbeitet.

Üblich ist, dass der Server seine Daten zum NAS *schickt*. Dafür braucht er dessen Zugangsdaten, und die hat dann auch der Einbrecher. Besser ist die umgekehrte Richtung: Das NAS meldet sich beim Server an und *holt* die Daten. Dafür genügt ihm ein Konto, das nur lesen darf. Handbücher nennen das eine *push* und das andere *pull*.

![Das NAS holt die Daten vom Büroserver, eine von zwei USB-Platten liegt immer in einem anderen Haus](../images/three-places.de.svg)

*Abbildung: Drei Kopien an zwei Orten. Der Server hat keinen Weg zum NAS, und die Platte zu Hause hat zu niemandem einen.*

### Ein Konto, das nur lesen kann

Richte auf dem Server ein eigenes Konto für die Sicherung ein. Auf dem Büroserver, einem Linux-Rechner mit Samba, ist das ein Eintrag in `/etc/samba/smb.conf`:

```text {on="NAS, Debian 13, Samba"}
[backup]
    path = /srv
    valid users = backup-reader
    hosts allow = 192.168.10.11
    read only = yes
    force user = root
    browseable = no
```

`force user = root` lässt das Konto jede Datei *lesen*, auch die im Ordner Personal. Deshalb stehen drei Einschränkungen daneben: nur lesen, nur dieses Konto, nur von der Adresse des NAS aus. Auf einem Windows-Server legst du dafür ein Konto an, das im ganzen Datenordner nur das Recht *Lesen* hat.

```console {on="NAS, Debian 13, Samba"}
# useradd --system --shell /usr/sbin/nologin backup-reader
# smbpasswd -a backup-reader
# testparm -s
# systemctl restart smbd
```

Prüfe die Grenzen, bevor du das Konto im NAS einträgst. Mit diesen Zugangsdaten muss es vom NAS aus so aussehen, und wir haben es im Nachbau genau so gemessen:

| Versuch | Ergebnis |
|---|---|
| Vom NAS: Datei im Ordner Personal lesen | geht |
| Vom NAS: Datei überschreiben oder löschen | `NT_STATUS_ACCESS_DENIED` |
| Von Miras Rechner, mit demselben Passwort | `NT_STATUS_ACCESS_DENIED` schon beim Verbinden |

### Das NAS selbst

Ein NAS, auf dem alle Kopien liegen, ist das zweitbeste Ziel im Haus. Diese Regeln machen es zu einem schlechten:

- **Ein eigenes Administratorpasswort,** das nirgends sonst gilt und nicht im Browser gespeichert ist. Der voreingestellte Benutzer `admin` ist abgeschaltet.
- **Zweiter Faktor** für die Weboberfläche. Fast alle Hersteller bieten ihn an.
- **Kein Weg aus dem Internet.** Keine Portweiterleitung, kein UPnP, keine „bequeme Fernverbindung“ des Herstellers (Kapitel @wifi).
- **Kein Laufwerksbuchstabe.** Der Sicherungsordner ist auf keinem Arbeitsplatz eingebunden. Was Mira als `S:` sieht, sieht auch ein Schadprogramm auf Miras Rechner.
- **Updates automatisch,** und das Ende der Unterstützung steht im Bestandsverzeichnis.
- **Ältere Stände behalten.** Schalte *Versionen* oder *Snapshots* ein und bewahre sie so lange auf, wie es dein Löschkonzept erlaubt (Abschnitt @what-you-have-to-deliver), hier 90 Tage. Ohne ältere Stände holt das NAS in der Nacht nach dem Angriff brav die verschlüsselten Dateien ab.

Manche Geräte können Stände für eine Frist sperren, sodass auch ein Administrator sie nicht löscht. Bei Synology heißt das *immutable snapshots*, die Frist beträgt höchstens 30 Tage [2]. Kann dein Gerät es, schalte es ein.

> **Und wenn das NAS selbst der Dateiserver ist?** Dann ist es das Original und keine Kopie. Die Snapshots darauf helfen gegen das versehentliche Löschen. Als zweite Kopie brauchst du ein weiteres Gerät oder die USB-Platten aus dem nächsten Abschnitt, und zwar täglich.

## Die wöchentliche Kopie: zwei USB-Platten {#the-weekly-copy-two-usb-disks}

Die Platte, die in einem anderen Haus in der Schublade liegt, ist die einzige Kopie, an die niemand über das Netz herankommt. Du brauchst zwei davon. Dann ist auch beim Wechsel nie die einzige unterwegs:

1. Am Freitag schließt Jonas Platte A an und startet die Sicherung.
2. Er wartet auf die Meldung, prüft und zieht die Platte ab.
3. Die Chefin nimmt Platte A mit nach Hause und bringt Platte B zurück.
4. Am nächsten Freitag ist B an der Reihe.

Platte B liegt unter der Woche im Büro im Schrank, *nicht* am Rechner. Eine Platte, die immer steckt, wird mitverschlüsselt.

Viele NAS-Geräte haben dafür einen USB-Anschluss und eine Funktion, die beim Einstecken loslegt. Benutzt du sie, dann achte auf zwei Dinge: Die Kopie muss *verschlüsselt* sein, und du musst sie auch ohne dieses NAS lesen können. Beides leistet das freie Programm `restic`. Es arbeitet auf Linux, Windows und macOS mit denselben Befehlen, verschlüsselt immer und legt bei jedem Lauf einen neuen Stand an. Gleiche Teile speichert es nur einmal. Diese **Deduplizierung** (deduplication) sorgt dafür, dass viele Stände auf eine Platte passen.

| System | Installieren |
|---|---|
| Debian, Ubuntu | `sudo apt install restic` |
| Windows | `winget install restic.restic`, danach ein neues Fenster öffnen |
| macOS mit Homebrew | `brew install restic` |

### Einmal einrichten

Sag `restic` zuerst, wo die Sicherung liegt. Auf dem Linux-Server ist die Platte hier unter `/media/disk-a` eingebunden:

```console {on="Debian 13, restic"}
# export RESTIC_REPOSITORY=/media/disk-a/backup
# restic init
enter password for new repository:
enter password again:
created restic repository 6abb2a5f39 at /media/disk-a/backup

Please note that knowledge of your password is required to access
the repository. Losing your password means that your data is
irrecoverably lost.
```

Unter Windows heißt nur die erste Zeile anders, alles Weitere ist gleich:

```console {on="Windows 11, restic"}
PS> $env:RESTIC_REPOSITORY = 'E:\backup'
```

> **Vorsicht:** Nimm die Warnung wörtlich. Schreibe das Passwort *jetzt* auf Papier und lege es in den Umschlag mit den Notfallunterlagen, nicht zur Platte in die Tasche. Im Passwortmanager allein nützt es nichts, wenn der auf dem Server lief, den du gerade wiederherstellen willst.

### Jeden Freitag

```console {on="Debian 13, restic"}
# restic backup /srv
using parent snapshot 120bce4d

Files:           0 new,     0 changed,     6 unmodified
...
snapshot a902e6f7 saved
# restic check --read-data-subset=5%
...
no errors were found
# restic forget --keep-within 90d --prune
```

Der erste Befehl sichert, der zweite liest fünf Prozent der gespeicherten Daten zurück und vergleicht Prüfsummen. So fällt eine sterbende Platte auf, bevor du sie brauchst. Der dritte entfernt Stände, die älter als 90 Tage sind. Die Frist steht im Löschkonzept, denn eine Sicherung, die nie etwas vergisst, bricht jedes Löschversprechen.

Unter Windows sichert `restic backup --use-fs-snapshot C:\Projects` auch Dateien, die gerade geöffnet sind [3]. Dafür muss die PowerShell als Administrator laufen.

**Lies die Zahlen mit.** Ein Büro ändert in der Woche vielleicht zweihundert Dateien. Stehen da eines Freitags `48000 changed`, hat jemand oder etwas alle Dateien angefasst. Dann ziehst du die Platte ab, *bevor* du weiterdenkst, und nimmst dir Kapitel @emergency vor. Steht dort `0 new, 0 changed`, obwohl alle gearbeitet haben, sicherst du den falschen Ordner. Jonas erkennt den Fall inzwischen sofort.

### Oder über das Internet?

Statt der Platte bei der Chefin kann auch ein Onlinespeicher der andere Ort sein. `restic` verschlüsselt, bevor etwas das Haus verlässt, der Anbieter sieht also nur Datensalat. Drei Fragen klärst du vorher:

- **Wie lange dauert es?** 500 Gigabyte brauchen bei 40 Megabit pro Sekunde im Upload rund 28 Stunden, und zurück müssen sie auch. Danach sind es nur noch die Änderungen.
- **Wer darf dort löschen?** Kann dein Server im Onlinespeicher löschen, kann es auch der Einbrecher auf dem Server. Wie man das verhindert, zeigt Kapitel @server-backup.
- **Gibt es einen Vertrag zur Auftragsverarbeitung?** Auch verschlüsselte Personendaten bleiben Personendaten (Abschnitt @what-you-have-to-deliver).

## Zurückholen {#getting-it-back}

Die **Rücksicherung** (restore) entscheidet, was die Arbeit bis hierher wert ist. In diesem Beispiel hat ein Schadprogramm in der letzten Woche drei Dateien überschrieben und eine gelöscht, und die Sicherung vom Freitag hat das treu mitgenommen. Verschaffe dir einen Überblick:

```console {on="Debian 13, restic"}
# restic snapshots --compact
ID        Time                 Host    Tags    Size
----------------------------------------------------------
120bce4d  2026-12-11 15:02:33  server          976.569 KiB
a902e6f7  2026-12-18 15:04:34  server          976.569 KiB
2249a03e  2026-12-25 15:01:35  server          781.257 KiB
----------------------------------------------------------
```

Welcher Stand ist der letzte gute? `restic diff` vergleicht zwei, `restic find` sucht eine Datei in allen:

```console {on="Debian 13, restic"}
# restic diff a902e6f7 2249a03e
M    /srv/projects/north/plan1.txt
M    /srv/projects/north/plan2.txt
M    /srv/projects/north/plan3.txt
-    /srv/projects/north/plan5.txt
...
# restic find plan5.txt
Found matching entries in snapshot a902e6f7 from 2026-12-18 15:04:34
/srv/projects/north/plan5.txt
```

Also `a902e6f7`. Hole den Ordner an einen *neuen* Platz und nie über das Original. Vielleicht ist dort etwas, das du noch brauchst:

```console {on="Debian 13, restic"}
# restic restore a902e6f7 --target /srv/restored --include /srv/projects/north
Summary: Restored 8 / 6 files/dirs (976.562 KiB / 976.562 KiB) in 0:00
```

Unter `/srv/restored` liegt der ganze Pfad noch einmal, also `/srv/restored/srv/projects/north`. Windows schreibt das Laufwerk als Ordner davor: Aus `C:\Projects\North` wird `C:\restored\C\Projects\North`. Sieh nach, öffne einige Dateien, und erst dann tauschst du die Ordner aus. Besitzer, Gruppen und Rechte kommen auf Linux mit zurück.

Aus dem NAS holst du eine Datei über dessen Weboberfläche. Probiere auch das aus, denn der Weg führt bei jedem Hersteller durch andere Menüs, und am Montagmorgen liest niemand gern Handbücher.

> **Vorsicht nach einem Angriff:** Stecke die einzige saubere Platte nicht in einen Rechner, dem du nicht traust. Erst ist das Gerät neu aufgesetzt, dann kommen die Daten. Die Reihenfolge steht in Kapitel @emergency.

### Üben in drei Stufen

| Übung | Wie oft | Frage |
|---|---|---|
| Eine Datei zurückholen | monatlich | Geht es überhaupt? |
| Einen ganzen Projektordner zurückholen, einmal davon von der USB-Platte | halbjährlich | Wie lange dauert es? |
| So tun, als wäre der Server weg: Auf einem anderen Rechner an die drei wichtigsten Ordner kommen | jährlich | Was brauchen wir zuerst? |

Die dritte Übung fördert oft Überraschendes zutage: Die Zugangsdaten zur Datensicherung liegen im Passwortmanager, und der läuft auf dem Server, der gerade wiederhergestellt werden soll.

### Wer merkt, wenn nichts passiert?

Eine Sicherung, die ausfällt, schweigt meistens. Lass dir vom NAS deshalb *jede* Nacht eine Mail schicken, auch bei Erfolg. Bleibt sie aus, stimmt etwas nicht. Eine Mail nur bei Fehlern verlangt vom kaputten Gerät, dass es noch Mails verschickt.

Damit das Lesen keine Gewohnheit ohne Hinsehen wird, hängt neben dem Schrank mit der Platte eine Liste: Datum, Platte A oder B, geänderte Dateien, Kürzel. Fehlen zwei Freitage hintereinander, fragt die Chefin nach. Das hat sie unterschrieben.

## Übung: Der kaputte Freitag

Die Übung läuft auf deinem eigenen Rechner mit Übungsdaten. Nimm dafür einen USB-Stick, der leer sein darf.

**Teil A: Die Liste (30 Minuten).** Fülle die Tabelle aus Abschnitt @what-belongs-in-it für dein Büro, deinen Verein oder deinen Haushalt aus. Frage mindestens eine andere Person, was fehlt. Trage daneben ein, wie viel Arbeit verloren gehen darf.

**Teil B: Sichern (30 Minuten).** Installiere `restic`. Lege einen Ordner `exercise` mit fünf Textdateien an, notiere ihre Prüfsummen (Abschnitt @the-building-blocks), richte die Sicherung auf dem Stick ein und sichere den Ordner zweimal.

**Teil C: Der Schaden (10 Minuten).** Überschreibe drei Dateien mit anderem Text, lösche die fünfte und sichere noch einmal, als wäre eine Woche vergangen.

**Teil D: Zurück (20 Minuten).** Finde den letzten guten Stand, hole den Ordner an einen neuen Platz und beweise mit den Prüfsummen, dass alles stimmt. Stoppe die Zeit.

**Teil E: Der Dieb (10 Minuten).** Zieh den Stick ab und stecke ihn in einen anderen Rechner. Was siehst du ohne das Passwort? Installiere dort `restic` und hole eine Datei zurück, nur mit dem, was auf deinem Zettel steht.

**Teil F: Papier (15 Minuten).** Schreibe eine Seite für den Umschlag: wo die Kopien liegen, das Passwort, die drei Befehle zum Zurückholen. Gib sie jemandem, der das Kapitel nicht kennt, und lass dir erklären, was die Person damit tun würde.

<details>
<summary>Lösungshinweise</summary>

**Teil B:** Der zweite Lauf meldet `0 new, 0 changed, 5 unmodified`. Meldet `restic` ein falsches Passwort, obwohl du dir sicher bist, prüfe die Tastatur. Vielleicht ist eine andere Sprache eingestellt.

**Teil C:** Die Meldung lautet jetzt `0 new, 3 changed, 1 unmodified`. Die gelöschte Datei erwähnt sie nicht, erst `restic diff` zeigt sie.

**Teil D:** Stimmen nur zwei Prüfsummen, hast du den letzten Stand genommen und nicht den letzten *guten*.

**Teil E:** Auf dem Stick liegen Ordner wie `data`, `index` und `keys` mit Dateien, deren Namen aus Ziffern und Buchstaben bestehen. Dateinamen von dir sind nicht darunter. Kommst du auf dem fremden Rechner nicht weiter, fehlt auf deinem Zettel etwas, und das ist der Fund dieser Übung.

</details>

### So prüfst du deine Lösung

- Alle fünf Prüfsummen stimmen nach der Rücksicherung, und du kennst die Dauer.
- Auf dem Stick ist ohne Passwort kein Dateiname zu lesen.
- Das Passwort liegt auf Papier, und zwar nicht beim Stick.
- Für dein Büro steht fest, welche Kopie in einem anderen Haus liegt und wer sie dorthin bringt.
- Eine zweite Person konnte dir den Weg zurück erklären.

## Zusammenfassung

- Drei Kopien, zwei Speicherarten, ein anderer Ort, null Fehler bei der letzten Rücksicherung.
- Zwei gespiegelte Platten im selben Gerät sind keine Sicherung.
- Das NAS holt die Daten mit einem Konto, das nur lesen darf. Der Server hat keinen Zugang zum NAS.
- Eine von zwei USB-Platten liegt immer in einem anderen Haus, verschlüsselt und abgezogen.
- Ältere Stände retten dich, wenn der Schaden schon mitgesichert wurde.
- Die Zahl der geänderten Dateien wird gelesen, und jemand merkt, wenn die Meldung ausbleibt.
- Nur eine geübte Rücksicherung ist eine Datensicherung.

### Kontrollfragen

1. Der Server hat zwei gespiegelte Platten. Jemand löscht einen Ordner. Hilft die zweite Platte?
2. Die Sicherung liegt auf einem Netzlaufwerk, das am Server dauerhaft eingebunden ist. Was fehlt?
3. Warum darf das Konto des NAS auf dem Server nur lesen?
4. Am Freitag meldet `restic` `12 new, 48000 changed`. Was tust du zuerst?
5. Eine Kundin verlangt die Löschung ihrer Daten. Müssen sie sofort aus allen Sicherungen verschwinden?

<details>
<summary>Antworten</summary>

1. Nein. Beide Platten löschen gleichzeitig. Sie helfen nur, wenn eine von ihnen ausfällt.
2. Die Unabhängigkeit. Wer den Server beherrscht, erreicht auch die Sicherung. Es fehlt eine Kopie, die von dort nicht veränderbar ist, und eine an einem anderen Ort.
3. Wer das NAS übernimmt, könnte sonst mit diesem Konto auch die Originale zerstören. Zum Sichern genügt Lesen, und die Rücksicherung ist so selten, dass sie einen eigenen Weg haben darf.
4. Die Platte abziehen. Vielleicht hat nur jemand einen großen Ordner umgezogen, vielleicht wird gerade verschlüsselt. Danach zeigt `restic diff`, welche Dateien es sind.
5. Im laufenden System löschst du sie. Aus den Sicherungen verschwinden sie nach der festgelegten Frist von selbst, hier nach 90 Tagen. Spielst du vorher einen alten Stand zurück, löschst du sie anschließend noch einmal. Ob deine Frist kurz genug ist, musst du begründen können (Abschnitt @what-you-have-to-deliver).

</details>

### Neue Begriffe

3-2-1-Regel, RAID, NAS, RPO, RTO, Deduplizierung, Rücksicherung. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Die Projektdaten sind gerettet, bevor ihnen etwas zugestoßen ist. Postfächer, Kalender und geteilte Ordner liegen aber oft gar nicht mehr im Haus. Was der Anbieter dort für dich tut und was er dir überlässt, zeigt Kapitel @office-cloud. Der Papierkorb kommt darin auch vor.

## Quellen {-}

1. BSI: Top 10 Ransomware-Maßnahmen, Maßnahme 8, abgerufen am 25. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Cyber-Sicherheitslage/Analysen-und-Prognosen/Ransomware-Angriffe/Top-10-Ransomware-Massnahmen/top-10-ransomware-massnahmen.html>
2. Synology: WriteOnce White Paper für DSM 7.2, <https://global.download.synology.com/download/Document/Software/WhitePaper/Os/DSM/7.2/enu/WriteOnce_White_Paper_enu.pdf>
3. restic: Handbuch, Backing up, <https://restic.readthedocs.io/en/stable/040_backup.html>

<!-- translated from e9604a27c2647310288741a1427f9acf24d29cef -->
