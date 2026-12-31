# Arbeitsplätze, E-Mail und Konten

**Lernziel:** Nach diesem Kapitel kannst du die Rechner und Telefone eines kleinen Büros prüfen und absichern, Schreibrechte auf gemeinsamen Laufwerken aufteilen, dein Büro gegen betrügerische E-Mails wappnen und sagen, wem die Konten bei fremden Firmen gehören.

**Voraussetzungen:** Kapitel @cryptography, @common-attacks und @host-firewalls. Für die Übung brauchst du einen Windows-Rechner oder Mac mit Administratorrechten und einen leeren USB-Stick.

> **Zum Stand:** Die Befehle aus Abschnitt @windows-workplaces für Konten, Virenschutz und Messung liefen auf Windows 11 Enterprise (Build 26200), die für BitLocker dort auf einer virtuellen Platte anstelle des USB-Sticks, `winget upgrade` auf Windows Server 2025. Die Befehle für den Mac liefen auf macOS 26, mit Ausnahme von `fdesetup changerecovery`. Nicht ausprobiert sind die Geräteverwaltung für Telefone, die Geräteverschlüsselung in Windows Home, der Administratorschutz und die Office-Regel mit einem echten Makro. Diese Teile folgen der Dokumentation der Hersteller. Die DNS-Einträge in Abschnitt @email-technology-and-one-rule-for-people sind Beispiele und wurden nicht mit einem Mailserver ausprobiert. Das gilt auch für die Abfragen von DS und TLSA.

> **Praxistipp:** Das Kapitel ist lang, weil ein Büro viele Türen hat. Lies zuerst die Abschnitte, bei denen du die Antwort für dein Büro nicht kennst.

## Ein Rundgang mit Klemmbrett {#a-tour-with-a-clipboard}

Freitag, 14 Uhr, die Hälfte des Büros ist schon im Wochenende. Jonas geht von Schreibtisch zu Schreibtisch und füllt eine Liste aus. Zwölf Rechner, je vier Fragen. Eine Stunde, schätzt er.

Um 16 Uhr weiß er: An neun Rechnern arbeiten die Leute als Administrator. An zweien prüft der Virenschutz alles außer dem Laufwerk `C:`, weil das Zeichenprogramm „sonst so langsam“ war. Eine Festplatte ist verschlüsselt, und der Schlüssel dazu liegt im privaten Konto des früheren Praktikanten. Auf dem Tisch der Buchhaltung leuchtet ein privates Telefon auf und zeigt die ersten zwei Zeilen einer Rechnung.

Die Taskleiste hatte an allen zwölf Rechnern dasselbe gemeldet: alles in Ordnung.

## Windows-Arbeitsplätze {#windows-workplaces}

Gearbeitet wird im Planungsbüro an zwölf Windows-Rechnern, und dort kommt auch die Post an. Vier Dinge zählen auf jedem davon: Wer hat Administratorrechte? Arbeitet der Virenschutz? Ist die Platte verschlüsselt? Und gilt das lokale Administratorpasswort nur hier?

### Vorher messen

Öffne die PowerShell als Administrator und halte den Stand fest. Die Gruppe der Administratoren heißt je nach Sprache anders, ihre Nummer `S-1-5-32-544` ist überall gleich:

```console {on="Windows 11"}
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
| Firewall (Kapitel @host-firewalls) | alle drei Profile `True` |
| Mindestlänge des Passworts | 12 oder mehr. Ab Werk steht dort 0 |

Die Mindestlänge setzt `net accounts /minpwlen:12`. Mit `/maxpwage:unlimited` schaffst du gleich den Zwang ab, das Passwort alle 42 Tage zu ändern. Er bringt nur `Sommer2026!` und danach `Herbst2026!` hervor. Meldet ihr euch an einem zentralen Verzeichnis an, gelten dessen Werte (Kapitel @central-login).

### Ohne Administratorrechte arbeiten

Ein Schadprogramm darf, was der angemeldete Mensch darf. Das erste Konto, das Windows bei der Einrichtung anlegt, ist ein Administrator, und meist bleibt es dabei. Lege zuerst ein zweites Konto für die Verwaltung an und probiere es aus. Nimm erst dann dem Alltagskonto die Rechte:

```console {on="Windows 11"}
PS> $pw = Read-Host -AsSecureString
PS> New-LocalUser localadmin -Password $pw
PS> Add-LocalGroupMember -SID S-1-5-32-544 -Member localadmin
PS> Remove-LocalGroupMember -SID S-1-5-32-544 -Member mira
```

Mira meldet sich ab und wieder an. Will ein Programm danach etwas am System ändern, fragt Windows nach Namen und Passwort von `localadmin`. Kommt diese Frage, ohne dass Mira gerade etwas installiert, ruft sie an.

Rechne mit einem Programm, das angeblich Administratorrechte braucht. Oft will es nur in seinen eigenen Ordner schreiben. Gib dem Benutzer Rechte auf diesen einen Ordner, statt ihm den ganzen Rechner zu überlassen.

> **Neu seit August 2026:** Muss jemand Administrator bleiben, hilft der *Administratorschutz* (administrator protection) in Windows 11. Er gibt die hohen Rechte nur für die einzelne Aufgabe und verlangt dafür jedes Mal eine Bestätigung [1]. Schalte ihn zuerst auf einem einzelnen Rechner ein, denn manche ältere Software verträgt ihn nicht.

### Den Virenschutz prüfen, statt ihm zu glauben

Windows bringt mit Defender einen brauchbaren Virenschutz mit. Ob er wirklich eingreift, zeigt eine harmlose Testdatei, die EICAR-Datei. Ihr Inhalt ist zwischen den Herstellern vereinbart, und fast alle Programme schlagen darauf an [2]. Hier steht er in zwei Teilen, sonst würde womöglich dieses Buch gemeldet:

```console {on="Windows 11"}
PS> $e = 'X5O!P%@AP[4\PZX54(P^)7CC)7}$EICAR' +
         '-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*'
PS> New-Item -ItemType Directory C:\check
PS> Set-Content C:\check\test.txt $e
PS> Get-Content C:\check\test.txt
Get-Content : Operation did not complete successfully because the file
contains a virus or potentially unwanted software.
PS> Get-MpThreat | Format-List ThreatName
ThreatName : Virus:DOS/EICAR_Test_File
```

So soll es aussehen. Beim ersten Versuch für dieses Kapitel sah es anders aus: Der Testrechner meldete Virenschutz und Echtzeitschutz als eingeschaltet, und die Datei ließ sich trotzdem in Ruhe lesen. Die Erklärung stand in einer anderen Liste:

```console {on="Windows 11"}
PS> (Get-MpPreference).ExclusionPath
C:\
D:\
```

Jemand hatte beide Laufwerke von der Prüfung *ausgenommen*. Beim Betreiber dieser Testrechner war das Absicht. In einem Büro stammt so ein Eintrag von einer Software, die „mit Virenschutz nicht läuft“, oder von einem Angreifer, der sich Ruhe verschafft. Entferne ihn mit `Remove-MpPreference -ExclusionPath 'C:\'` und wiederhole den Test. Danach kam die Meldung von oben.

Jeder Fund steht im Ereignisprotokoll `Microsoft-Windows-Windows Defender/Operational` unter der Nummer 1116. Ein Fund, den nur Mira sieht, hilft dir wenig. Verabrede deshalb, dass jede solche Meldung bei dir ankommt, und sieh bei der vierteljährlichen Probe mit `Get-MpThreat` nach. Für größere Netze sammelt Kapitel @monitoring diese Zeilen an einer Stelle.

### Was Office nicht darf

Ein Makro ist erst gefährlich, wenn es etwas *startet*. Genau das verbietet eine Regel in Defender aus der Gruppe *Attack Surface Reduction* (ASR), unabhängig von der Ausgabe von Windows und Office [3]. Setze sie zuerst auf Beobachten:

```console {on="Windows 11"}
PS> $rule = 'd4f940ab-401b-4efc-aadc-ad5f3c50688a'
PS> Add-MpPreference -AttackSurfaceReductionRules_Ids $rule `
      -AttackSurfaceReductionRules_Actions AuditMode
PS> Get-MpPreference | Format-List AttackSurfaceReductionRules_*
```

Beim Beobachten schreibt Defender nur ins Protokoll, was er verhindert *hätte*. Findest du dort nach zwei Wochen kein Programm, das ihr braucht, ersetze `AuditMode` durch `Enabled`. Die Regel greift nur, wenn Office im üblichen Programmordner liegt und Defender der aktive Virenschutz ist.

### BitLocker und der Schlüssel, der woanders liegt

Einschalten lässt sich BitLocker ab der Ausgabe *Pro*. *Home* kennt die einfachere Geräteverschlüsselung. Sie springt von selbst an, wenn sich jemand mit einem Microsoft-Konto anmeldet, und legt den Schlüssel in *dieses* Konto [4]. Prüfe beides:

- Wer nur ein lokales Konto benutzt, kann eine verschlüsselte Platte ohne Schutz haben: Der Schlüssel liegt dann offen daneben [5]. Daran erkennst du es: `VolumeStatus` meldet `FullyEncrypted`, `ProtectionStatus` aber `Off`.
- Hat der frühere Praktikant den Rechner eingerichtet, liegt der Schlüssel womöglich in *seinem* privaten Konto. Microsoft kann einen verlorenen Schlüssel nicht wiederherstellen [6].

Den Wiederherstellungsschlüssel zeigt `manage-bde`:

```console {on="Windows 11"}
PS> manage-bde -protectors -get C:
    Numerical Password:
      ID: {9FE963EA-620B-41E7-9558-62A604CF570D}
      Password:
        257807-098197-641036-702944-538175-181500-379698-128854
```

Speichere ihn im Passwortmanager des Büros, zusammen mit dem Namen des Rechners und den ersten acht Zeichen der ID. Nach denen fragt der blaue Bildschirm, wenn es so weit ist. Meist ist es nach einem Update des BIOS so weit, am Montagmorgen.

Ob du mit so einem Schlüssel umgehen kannst, probierst du an einem leeren USB-Stick aus, hier `T:`. Verschlüssele ihn, sperre ihn und öffne ihn *nur* mit dem Wiederherstellungsschlüssel:

```console {on="Windows 11"}
PS> Enable-BitLocker T: -UsedSpaceOnly -PasswordProtector -Password $pw
PS> Set-Content T:\plan.txt hello
PS> Add-BitLockerKeyProtector T: -RecoveryPasswordProtector
PS> Lock-BitLocker T: -ForceDismount
PS> Test-Path T:\plan.txt
False
PS> Unlock-BitLocker T: -RecoveryPassword 257807-098197-...
PS> Get-Content T:\plan.txt
hello
```

### Ein Passwort je Rechner

Das Konto `localadmin` gibt es jetzt auf zwölf Rechnern. Hat es überall dasselbe Passwort, genügt einem Einbrecher der schwächste von ihnen. Bei zwölf Rechnern reicht dagegen der Passwortmanager: zwölf Einträge, zwölf Zufallspasswörter. In größeren Netzen nimmt dir das eine Funktion von Windows ab. Sie braucht ein zentrales Verzeichnis und steht deshalb in Abschnitt @laps-no-administrator-password-twice.

### Was Windows nicht aktualisiert

Windows Update kümmert sich um Windows und Office. Das Zeichenprogramm, der PDF-Betrachter und das Werkzeug zum Packen haben jeweils ihre eigene Vorstellung davon, wann es Zeit ist. Eine Liste bekommst du mit einem Befehl:

```console {on="Windows 11"}
PS> winget upgrade
```

Er zeigt jedes Programm, zu dem `winget` eine neuere Version kennt. `winget upgrade --all` spielt sie ein. Probiere das zuerst an *einem* Rechner, denn manche Fachsoftware verträgt nur bestimmte Versionen ihrer Helfer. Was in der Liste fehlt, aktualisierst du von Hand. Schreib diese Programme auf, sonst fallen sie erst auf, wenn sie Ärger machen.

### Und die Macs?

Auf macOS stellst du dieselben Fragen, nur mit anderen Befehlen:

```console {on="macOS 26"}
$ fdesetup status
$ dseditgroup -o checkmember -m mira admin
$ sysadminctl -screenLock status
$ softwareupdate --schedule
```

| Befehl | Gut ist |
|---|---|
| `fdesetup status` | `FileVault is On.` |
| `dseditgroup` | `no mira is NOT a member of admin` |
| `sysadminctl` | eine Sperre nach wenigen Sekunden, nicht `off` |
| `softwareupdate` | `Automatic checking for updates is turned on` |

Die letzte Meldung besagt nur, dass der Mac nach Updates *sucht*. Auf unserem Testrechner stand sie dort, obwohl nichts davon automatisch installiert wurde. Sieh deshalb zusätzlich in den Systemeinstellungen unter *Allgemein, Softwareupdate* nach.

Die Rechte nimmst du in den Systemeinstellungen unter *Benutzer & Gruppen* weg oder mit `sudo dseditgroup -o edit -d mira -t user admin`. Auch hier gilt: Erst das zweite Konto anlegen und ausprobieren. Den Wiederherstellungsschlüssel zeigt FileVault nur beim Einschalten. Habt ihr ihn nicht, erzeugt `sudo fdesetup changerecovery -personal` einen neuen.

### Nachher messen

Wiederhole die Befehle vom Anfang und lege die zweite Liste neben die erste. Trage je Rechner fünf Werte ein: Administratoren, Virenschutz, Ausnahmen, `ProtectionStatus`, Ablageort des Schlüssels. Bei zwölf Rechnern ist das eine halbe Seite, und mindestens ein Feld wird dich überraschen.

## Telefone, mit denen gearbeitet wird {#phones-used-for-work}

Mira beantwortet Mails in der Straßenbahn. Auf der Baustelle fotografiert der Bauleiter den Riss in der Wand und schickt das Bild in eine Chatgruppe. Beide benutzen ihr eigenes Telefon, und niemand hat sie je gebeten, es anders zu machen. Damit liegen Kundendaten auf Geräten, die dem Büro nicht gehören, die niemand kennt und die in Zügen liegen bleiben.

Wie man ein Telefon sperrt, aktuell hält und im Verlustfall löscht, steht in Kapitel @your-phone. Hier geht es um die Frage, die erst im Büro entsteht: Wem gehört, was darauf ist?

### Drei Wege

| Weg | Dafür spricht | Dagegen spricht |
|---|---|---|
| **Telefon vom Büro** | Du bestimmst Updates und Apps, beim Abschied kommt es zurück | Kostet Geld, und viele tragen ungern zwei Geräte |
| **Privates Telefon mit getrenntem Bereich** | Büro und Privates liegen in zwei Fächern, das Büro kann nur seines löschen | Braucht eine Geräteverwaltung |
| **Kein Büro auf dem Telefon** | Nichts, was verloren gehen kann | Hält im Alltag nur, wer unterwegs wirklich nichts braucht |

Der vierte Weg ist der häufigste: Alle richten ihr Bürokonto irgendwo ein, und es gibt keine Regel. Handbücher nennen die dienstliche Nutzung privater Geräte **BYOD** (bring your own device). Das BSI zählt die Folgen auf: Wer das Gerät im Notfall löscht, trifft womöglich auch die privaten Daten. Die Technik kann nicht jedes Gerät prüfen. Und bei einer Reparatur sieht ein Fremder die Firmendaten [7].

### Zwei Fächer in einem Gerät

Für den mittleren Weg bringen beide Welten etwas mit. Android nennt es **Arbeitsprofil** (work profile), Apple *Benutzerregistrierung* (User Enrollment). Büro-Apps und ihre Daten liegen dabei in einem eigenen, abgetrennten Bereich. Eine **Geräteverwaltung** (mobile device management, MDM) schaltet ihn ein und kann ihn wieder entfernen. Eine einfache Fassung steckt in vielen Büropaketen aus der Cloud. Sieh nach, bevor du etwas kaufst.

Die erste Frage der Kollegen lautet: *Kann der Chef dann meine Fotos sehen?* Du kannst sie beruhigen:

| | Büro kann | Büro kann nicht |
|---|---|---|
| Android mit Arbeitsprofil [8] | Apps im Arbeitsprofil verwalten, das Arbeitsprofil aus der Ferne löschen | sehen, welche privaten Apps du benutzt, den privaten Bereich löschen |
| iPhone mit Benutzerregistrierung [9] | Büro-Apps und Konten einrichten, einen Code verlangen, Bürodaten löschen | private Daten oder Apps sehen, den Standort abfragen, das ganze Gerät löschen |

Häng diese Tabelle aus, bevor du die Verwaltung einschaltest. Sonst entsteht ein Gerücht, und das ist dann schneller als jede Erklärung.

### Die Telefonregel

Wie bei der Rückrufregel genügt eine halbe Seite. Das BSI verlangt für mobile Geräte eine verbindliche Richtlinie, die auch Aufbewahrung und Verlustmeldung regelt [7]:

```text
Telefonregel des Planungsbüros

Büropost und Dateien nur in den Apps, die das Büro eingerichtet hat.
Keine Kundennummern, Pläne oder Baustellenfotos in privaten Chats.
Bildschirmsperre mit mindestens sechs Ziffern, Updates eingeschaltet.
Verloren oder gestohlen: SOFORT anrufen, auch nachts, auch wenn es
  vielleicht nur im Auto liegt. Nummer: ____________
Beim Abschied entfernt das Büro seinen Bereich. Privates bleibt.
Zusage: Niemand bekommt Ärger, weil er einen Verlust gemeldet hat.

Unterschrift der Chefin
```

Die zweite Zeile braucht einen Ersatz, sonst hält sie bis Dienstag. Richte einen Ort ein, an den Baustellenfotos *einfacher* gelangen als in den Chat, etwa eine App für den Projektordner. Private Messenger lesen oft das ganze Adressbuch aus [7], und in dem stehen dann eure Kunden.

### Wenn eines fehlt

Bei einem Verlust zählt die Reihenfolge:

1. **Sitzungen beenden und Passwort ändern,** im Bürokonto und von einem anderen Gerät aus. Das wirkt sofort, auch wenn das Telefon ausgeschaltet ist.
2. **Den Bürobereich löschen,** über die Geräteverwaltung. Das wirkt erst, wenn das Telefon wieder online ist.
3. **SIM-Karte sperren** lassen und das Gerät orten, sperren, löschen, wie in Abschnitt @gone-now-what.
4. **Aufschreiben,** was darauf war, ob die Sperre an war und seit wann es fehlt. Daraus entscheidet ihr, ob der Verlust der Datenschutzaufsicht zu melden ist (Abschnitt @whom-you-call-and-what-you-report).

> **Der Beweis:** Nimm ein altes Telefon, richte den Bürobereich ein und lege daneben ein privates Foto ab. Entferne dann den Bürobereich über die Verwaltung. Erwartet: Die Büropost ist weg, das Foto ist noch da. Erst danach versprichst du den Kollegen, dass es so ist.

## Gemeinsame Laufwerke: ein Projekt, nicht alle {#shared-drives-one-project-not-all}

Das Netzlaufwerk des Planungsbüros war für alle beschreibbar. Deshalb brauchte die Erpressungssoftware keine einzige Sicherheitslücke. Sie lief mit den Rechten der Mitarbeiterin, die den Anhang geöffnet hatte, und diese Rechte reichten für jede Datei der Firma. Ein Schadprogramm kann genau so viel zerstören, wie der angemeldete Mensch ändern darf.

Daraus folgt eine einfache Frage für jeden Ordner: *Wer muss hier schreiben?* Lesen ist eine zweite, getrennte Frage.

| Ordner | Schreiben | Lesen |
|---|---|---|
| Laufendes Projekt | Projektgruppe | Alle im Büro |
| Abgeschlossenes Projekt | Niemand | Alle im Büro |
| Personal | Personalgruppe | Nur die Personalgruppe |

Vergib Rechte immer an **Gruppen** und nie an einzelne Personen. Wechselt jemand das Projekt, änderst du eine Mitgliedschaft und nicht die Rechte von tausend Dateien. Und nimm die Chefin nicht aus: Auch ihr Konto braucht keine Schreibrechte auf alles. Ihr Postfach ist das begehrteste.

### Einrichten

Auf einem Speichergerät (network attached storage, NAS) legst du Gruppen und Ordnerrechte in der Weboberfläche an. Unter Windows sind es Gruppen, eine Freigabe und die Rechte im Dateisystem NTFS. Auf einem Linux-Server geschieht es mit Samba, Zeile für Zeile beschrieben in Abschnitt @a-share-with-group-permissions. Überall gilt dasselbe:

1. Eine Gruppe je Projekt, dazu eine für das ganze Büro.
2. Ein Ordner je Projekt. Schreiben darf die Projektgruppe, lesen das Büro.
3. Freigabe und Dateisystem haben je eigene Rechte. Es gewinnt die strengere Angabe.
4. Ein Ordner wie „Personal“ ist für alle anderen nicht einmal zu öffnen.

### Ausprobieren

Setz dich an Miras Rechner, melde dich als Mira an und tu, was Erpressungssoftware tun würde: eine Datei im fremden Projekt Nord überschreiben, umbenennen, löschen. Schreibe vorher auf, was du erwartest.

| Versuch in „Nord“ | Erwartet |
|---|---|
| Datei öffnen | geht |
| Datei ändern und speichern | abgelehnt |
| Datei umbenennen | abgelehnt |
| Datei löschen | abgelehnt |
| Dieselben Schritte in Miras eigenem Projekt Süd | gehen alle |

Die letzte Zeile ist die Gegenprobe. Ohne sie weißt du nicht, ob die Rechte greifen oder das ganze Laufwerk gerade klemmt.

### Projekte schließen

Ein fertiges Projekt ändert niemand mehr. Nimm allen die Schreibrechte, auch denen, die daran gearbeitet haben, und es scheidet als Beute aus. Nach einigen Jahren ist auf diese Weise der größte Teil des Laufwerks geschützt, ohne dass es jemanden stört.

Zwei Lücken bleiben. Eine Erpressungssoftware, die Projektdaten nicht zerstört, sondern *kopiert* und mit Veröffentlichung droht, braucht nur Leserechte. Beschränke deshalb bei vertraulichen Projekten auch das Lesen. Und wer Administrator des Speichers wird, für den gelten all diese Rechte nicht. Dagegen hilft nur eine Datensicherung, die von dort aus niemand löschen kann. Sie ist das Thema von Kapitel @office-backup.

## E-Mail: Technik und eine Regel für Menschen {#email-technology-and-one-rule-for-people}

Die Geschichte in Kapitel @risks begann mit einem Mailanhang, und die beiden Risiken an der Spitze der Beispielliste kamen ebenfalls per Mail. Keine Firewall hält sie auf, denn E-Mail *soll* ja hereinkommen. Drei Maschen solltest du auseinanderhalten:

| Masche | Was der Absender will | Was am besten hilft |
|---|---|---|
| Verseuchter Anhang | Ein Programm auf deinem Rechner starten | Filter, gesperrte Makros, Benutzer ohne Administratorrechte |
| Phishing (Abschnitt @attacks-on-people) | Zugangsdaten auf einer gefälschten Seite abgreifen | Sicherheitsschlüssel oder Passkey (Abschnitt @yubikey-keys-you-can-touch), Passwortmanager |
| **Chef-Betrug** (CEO fraud) | Eine Überweisung oder geänderte Kontodaten | Rückruf über eine bekannte Nummer |

Die letzte Zeile ist die unbequemste. Eine solche Mail enthält weder Schadsoftware noch einen Link. Es gibt nichts zu filtern, nur einen Menschen, der freundlich und dringend um etwas bittet.

### Anhänge entschärfen

Betreibt ein Hoster dein Postfach, sind das Fragen an ihn. Betreibst du den Mailserver selbst, sind es Einstellungen:

- **Gefährliche Dateiarten abweisen.** Programme und Skripte (`.exe`, `.js`, `.vbs`, `.lnk`), Datenträgerabbilder (`.iso`) und Office-Dateien mit Makros (`.docm`, `.xlsm`) schickt fast niemand aus gutem Grund. Gibt es doch einen, nutzt ihr einen anderen Weg, zum Beispiel eine Dateiablage.
- **Verschlüsselte Archive anhalten.** Der Filter kann nicht hineinsehen. Genau deshalb sind sie beliebt. Ein Mensch gibt sie nach Rückfrage frei.
- **Makros aus dem Internet sperren.** Office unter Windows tut das von sich aus bei Dateien, die Windows als „aus dem Internet“ kennzeichnet [10]. Mach daraus mit der Gruppenrichtlinie *Block macros from running in Office files from the Internet* eine feste Vorgabe, sonst hebt jemand die Sperre mit zwei Klicks auf. Beachten müssen solche Vorgaben nur die Enterprise-Ausgaben von Microsoft 365. Wer eine Business-Ausgabe hat, nimmt die Regel aus Abschnitt @windows-workplaces. Verlass dich nicht allein darauf: Die Kennzeichnung geht zum Beispiel auf Datenträgern verloren, die nicht mit NTFS formatiert sind.

Kommt trotzdem etwas durch, entscheidet der Rest dieses Kapitels über die Größe des Schadens: wenige Rechte, eine unabhängige Datensicherung.

### Den Absender prüfen: SPF, DKIM und DMARC

Eine Absenderadresse in einer E-Mail ist so verlässlich wie ein Absender auf einem Briefumschlag: Jeder kann hinschreiben, was er will. Drei Einträge im DNS deiner Domain machen Fälschungen erkennbar. Jeder für sich hat eine Lücke, zusammen wirken sie:

| Verfahren | Was es sagt |
|---|---|
| **SPF** (Sender Policy Framework) | Diese Server dürfen für meine Domain Mails verschicken |
| **DKIM** (DomainKeys Identified Mail) | Diese Mail trägt eine digitale Signatur meiner Domain und ist unverändert |
| **DMARC** (Domain-based Message Authentication, Reporting and Conformance) | Mindestens eines von beiden muss zur sichtbaren Absenderadresse passen. Sonst verfahre so, und schicke mir Berichte |

Für das Planungsbüro sehen die Einträge so aus. Die Werte für SPF und DKIM nennt dir dein Hoster:

```text {on="DNS"}
office.example.                     TXT "v=spf1 include:_spf.hoster.example -all"
s2026._domainkey.office.example.    TXT "v=DKIM1; k=rsa; p=MIIBIjANBgkq..."
_dmarc.office.example.              TXT "v=DMARC1; p=none; rua=mailto:dmarc@office.example"
```

Das `p=` ist die Bitte an die Empfänger: `none` heißt nur berichten, `quarantine` in den Spamordner legen, `reject` ablehnen. Beginne mit `none`. Lies einige Wochen lang die Berichte. Meist taucht dabei ein Absender auf, den alle vergessen hatten, etwa das Programm für Rechnungen oder der Newsletter. Trage ihn nach und gehe dann über `quarantine` zu `reject`. Das BSI lässt in seiner Technischen Richtlinie nur die beiden strengeren Stufen gelten und nennt `reject` als Ziel [11].

Vergiss Domains nicht, über die ihr *keine* Post verschickt. Auch sie lassen sich als Absender missbrauchen. Dort trägst du `v=spf1 -all`, `v=DMARC1; p=reject` samt Berichtsadresse und einen leeren Mailserver (`MX 0 .`) ein, so verlangt es auch das BSI [11].

Was für eine Domain eingetragen ist, kann jeder abfragen, auch du bei deinen Geschäftspartnern:

```console {on="Linux, macOS"}
$ dig +short TXT office.example
$ dig +short TXT _dmarc.office.example
```

Auf Windows geht es mit diesem Befehl:

```console {on="Windows 11"}
PS> Resolve-DnsName -Type TXT _dmarc.office.example
```

DMARC wurde im Mai 2026 neu gefasst [12]. Ältere Anleitungen empfehlen, die Strenge mit `pct=` schrittweise zu erhöhen. Diese Angabe ist überholt.

> **Was das nicht verhindert.** Die Einträge schützen *deinen* Namen. Sie helfen nicht gegen eine ähnlich geschriebene Domain, gegen einen falschen Anzeigenamen vor einer fremden Adresse und nicht gegen eine Mail aus dem *echten*, aber übernommenen Postfach eines Lieferanten. Deshalb braucht es zusätzlich den nächsten Schritt.

### Den Weg schützen: DNSSEC, DANE und MTA-STS

SPF, DKIM und DMARC sagen, von *wem* eine Mail kommt. Ob unterwegs jemand mitliest, ist eine andere Frage. Mailserver verschlüsseln untereinander, wenn beide es anbieten. Wer dazwischensitzt, kann das Angebot aber herausstreichen, und dann reist die Mail offen weiter, ohne dass es jemand merkt. Drei Verfahren schließen die Lücke:

| Verfahren | Was es tut | Was es braucht |
|---|---|---|
| **DNSSEC** | unterschreibt die Einträge deiner Domain, sodass ein prüfender Namensserver Fälschungen abweist | Hoster und Verwalter der Domain müssen es können |
| **DANE** (DNS-based Authentication of Named Entities) | nennt im DNS den Fingerabdruck des Zertifikats, das der Mailserver vorzeigen muss. Verschlüsselt wird dann immer | DNSSEC, denn ein fälschbarer Fingerabdruck wäre wertlos |
| **MTA-STS** (Mail Transfer Agent Strict Transport Security) | legt dieselbe Forderung auf eine Website | eine Website mit gültigem Zertifikat, kein DNSSEC |

Das BSI verlangt von Mailanbietern DANE in beide Richtungen, dazu Berichte über gescheiterte Verschlüsselung (TLS reporting, TLSRPT). MTA-STS empfiehlt es nur [15].

**Was davon deine Aufgabe ist.** Liegt eure Post bei einem Hoster, gehört der Eintrag für DANE zum Namen *seines* Mailservers. Du kannst ihn nur danach aussuchen. Deine eigene Domain signierst du dagegen selbst, meist mit einem Schalter in der Verwaltung namens *DNSSEC*. Der Hoster unterschreibt die Einträge, und bei der Vergabestelle, für .de ist das DENIC, wird der Fingerabdruck seines Schlüssels hinterlegt, der **DS-Eintrag** (delegation signer). Liegen Domain und Namensserver bei zwei Firmen, trägst du ihn von Hand hinüber.

> **Vorsicht:** Bevor du mit einer signierten Domain zu einem anderen Hoster umziehst, schalte DNSSEC beim alten ab und warte, bis der DS-Eintrag verschwunden und seine Gültigkeit abgelaufen ist, sicherheitshalber zwei Tage. Zeigt er noch auf den alten Schlüssel, ist die Domain für alle weg, deren Namensserver prüft. Website und Post fallen dann gleichzeitig aus.

Nachsehen kannst du alles von außen. Den Namen des Mailservers aus der ersten Antwort setzt du in die letzte Zeile ein:

```console {on="Linux, macOS"}
$ dig +short MX office.example
10 mail.hoster.example.
$ dig +short DS office.example
$ dig +short TLSA _25._tcp.mail.hoster.example
```

Kommt auf die zweite Frage nichts zurück, ist die Domain nicht signiert. Kommt auf die dritte nichts, gibt es kein DANE. Eine gute Antwort beginnt mit `3 1 1`: Es zählt genau dieser Schlüssel, verglichen mit SHA-256 [17]. Zur Gegenprobe fragst du dasselbe für einen Anbieter ab, bei dem der E-Mail-Checker des BSI alles als erfüllt meldet [16].

Betreibst du den Mailserver selbst, kommt der neue Fingerabdruck *vor* dem neuen Schlüssel ins DNS, und der alte bleibt so lange daneben stehen [17]. Andersherum weisen genau die Absender eure Post ab, die es besonders richtig machen.

> **Was das nicht verhindert.** Geschützt ist die Leitung. Beide Anbieter lesen weiterhin mit, wenn sie wollen. Dagegen hilft nur Verschlüsselung von Ende zu Ende (Kapitel @cryptography).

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

Die Zusage ist der wichtigste Satz. Betrüger spielen mit der Angst, die Chefin zu stören. Hat die Chefin selbst unterschrieben, dass sie gestört werden *will*, ist der Hebel weg. Auch die Polizei rät, ungewöhnliche Zahlungen per Rückruf zu prüfen [13]. Ruf dabei immer selbst an. Ein eingehender Anruf beweist nichts, denn Rufnummern lassen sich fälschen und Stimmen auch.

Was man früher als Erkennungszeichen lernte, gilt nicht mehr. Schlechtes Deutsch und seltsame Anreden verschwinden, seit Betrüger ihre Texte von einer KI schreiben lassen. Aus Aufnahmen einer Stimme lässt sich eine Fälschung herstellen, die laut BSI für Menschen und für automatische Erkennung wie die echte Person klingt, und auch Gesichter in Videos lassen sich austauschen [14]. Eine Chefin mit Vorträgen im Netz liefert das Material frei Haus. Bringe deshalb niemandem bei, Fälschungen zu *hören*. Die Regel fragt nicht, ob der Anruf echt klingt. Sie verlangt, aufzulegen und die bekannte Nummer zu wählen, auch nach einer Videokonferenz.

Einmal im halben Jahr probt ihr die Regel. Bitte die Chefin, eine passende Mail zu schreiben, und schau, ob das Telefon klingelt. Kündige *an, dass* es solche Proben gibt, aber nicht wann. Werte aus, ob die Regel funktioniert, und nicht, wer hereingefallen ist. Gibt es einen Betriebsrat oder einen Datenschutzbeauftragten, sprich vorher mit ihnen.

### Üben statt belehren

Einmal im Jahr müssen alle eine Stunde lang Folien ansehen und unterschreiben. Danach ist die Unterschrift da. Damit sich im Alltag etwas ändert, braucht eine Schulung etwas zum Tun:

| Wann | Wer | Was | Dauer |
|---|---|---|---|
| Am ersten Arbeitstag | neue Leute | Passwortmanager und zweiter Faktor *gemeinsam einrichten*, Rückrufregel lesen, Notfallnummer ins Telefon speichern | 45 Minuten |
| Alle drei Monate | alle | Ein echter Fall aus dem Büro oder aus den Nachrichten: Woran hätten wir es gemerkt? Was hätten wir getan? | 15 Minuten in der Teamrunde |
| Halbjährlich | alle, die überweisen | Probe der Rückrufregel | nebenbei |
| Jährlich | Leitung | Risikoliste, Vorfall am Tisch (Kapitel @emergency) | ein halber Tag |

Drei Sätze sollen am Ende sitzen: *Ich rufe zurück. Ich melde sofort. Ich bekomme dafür keinen Ärger.* Mehr behält ohnehin niemand.

Führe eine Liste mit Datum, Thema und Namen. Wer unter das BSI-Gesetz fällt, braucht sie als Nachweis (Abschnitt @nis-2-ten-points-and-a-signature). Miss den Erfolg an der Zahl der Meldungen und nicht daran, wie wenige bei einer Probe klicken. Steigt sie nach einer Schulung, hat sie gewirkt.

### Wenn doch jemand geklickt hat

Es wird passieren. Entscheidend ist, ob du es nach fünf Minuten erfährst oder nach sechs Tagen. Nenne allen eine Telefonnummer für diesen Fall und bedanke dich bei jedem Anruf. Danach: Rechner vom Netz trennen, aber *nicht* ausschalten, Passwort von einem sauberen Gerät aus ändern, laufende Sitzungen beenden. Wie es weitergeht, steht in Kapitel @emergency.

## Konten außerhalb des Hauses {#accounts-outside-the-house}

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

**Beim Ausscheiden** arbeitest du dieselbe Liste ab. Konten außerhalb des Hauses kennt keine zentrale Anmeldung, und niemand sperrt sie automatisch. Entziehe den Zugang, beende laufende Sitzungen, ändere gemeinsam benutzte Passwörter und prüfe, ob Weiterleitungen im Postfach eingerichtet sind. Eine vergessene Weiterleitung schickt noch jahrelang Kopien nach draußen. Bei Postfächern in der Cloud kommt es auf die Reihenfolge an (Abschnitt @when-somebody-leaves).

> **Praxistipp:** Trage das Ablaufdatum deiner Domains in den Kalender ein und bezahle für mehrere Jahre im Voraus. Eine Domain, die wegen einer geplatzten Lastschrift frei wird, kann jeder kaufen, samt aller Post, die noch an sie geschickt wird.

## Kommen, wechseln, gehen {#joining-moving-leaving}

Am ersten Tag soll alles sofort funktionieren, am letzten nichts mehr. Dazwischen liegt der Tag, an den niemand denkt: Jemand übernimmt eine neue Aufgabe, bekommt neue Rechte und behält die alten. Nach drei Wechseln darf der frühere Praktikant alles. Das BSI verlangt für Anfang und Ende feste Abläufe [18]. Eine Liste mit drei Spalten genügt:

| Erster Tag | Neue Aufgabe | Letzter Tag |
|---|---|---|
| eigenes Konto, nie ein geteiltes oder geerbtes | **alte Rechte zuerst entziehen,** dann neue geben | Anmeldung sperren, Sitzungen beenden |
| Rechte nach Aufgabe, nicht „wie bei Mira“ | Gruppen und Projekte durchgehen | Geräte, Schlüssel, Karten, Sicherheitsschlüssel zurück |
| zweiter Faktor, zusammen eingerichtet | geteilte Passwörter ändern, die nicht mehr gebraucht werden | geteilte Passwörter ändern, auch WLAN und Türcode |
| Rückrufregel und Meldenummer, zehn Minuten im Gespräch | Vertretung neu regeln | Konten außerhalb des Hauses, Weiterleitungen |
| Unterschrift für Geräte und Schlüssel | Stand in der Liste ändern | Übergabe: Wer bekommt Dateien und Aufgaben? |

„Wie bei Mira“ ist die teuerste Abkürzung. Mira hat in acht Jahren einiges angesammelt, und ab heute haben es zwei.

**Wer sagt Bescheid?** Der Ablauf scheitert selten an der Technik. Meist hat niemand Jonas gesagt, dass Paul gestern den letzten Tag hatte. Leg fest, dass Personalstelle oder Chefin jeden Eintritt, Wechsel und Austritt melden, *bevor* er stattfindet. Bei einem Austritt im Streit wird während des Gesprächs gesperrt und nicht danach.

Die Reihenfolge für Cloud-Konten steht in Abschnitt @when-somebody-leaves, SSH-Schlüssel und Zertifikate findest du im Verzeichnis aus Kapitel @keys-and-certificates.

## Zu Hause, unterwegs und der gefundene Stick {#at-home-on-the-road-and-the-usb-stick-you-found}

Ein verschlüsseltes Notebook mit VPN ist technisch zu Hause so sicher wie im Büro. Der Rest hängt am Raum und an den Menschen darin.

**Zu Hause** gelten vier Absprachen:

- Das Dienstgerät benutzt niemand sonst, auch nicht kurz für die Hausaufgaben.
- Beim Aufstehen sperren (Windows-Taste und L, am Mac Ctrl, Cmd und Q).
- Papier kommt zurück ins Büro und dort in den Aktenvernichter. Die Papiertonne vor dem Haus ist öffentlich.
- Sprachassistenten im selben Zimmer sind bei vertraulichen Gesprächen aus.

Gibt es einen Betriebsrat, gehören die Regeln für mobile Arbeit vorher mit ihm besprochen [20].

**Unterwegs** ist das Mitlesen einfacher als jeder Angriff. Eine Blickschutzfolie kostet wenig. Telefoniere im Zug nicht mit Namen und Beträgen. Lade an fremden USB-Buchsen nur mit eigenem Netzteil, und nimm statt des offenen WLANs den Hotspot des Telefons oder das VPN (Kapitel @what-others-know). Meldet jemand einen Verlust, zählt die Stunde, und niemand wird dafür gerügt.

**An der Grenze** dürfen manche Länder Geräte durchsuchen. Die USA beschreiben es offen: Wer das Entsperren verweigert, muss damit rechnen, dass das Gerät einbehalten wird, und bei Reisenden ohne US-Pass darf es in die Entscheidung über die Einreise eingehen. Betroffen waren im Haushaltsjahr 2024 weniger als 0,01 Prozent der Ankommenden [19]. Untersucht werden soll dabei nur, was auf dem Gerät liegt. Daraus folgt der einfachste Schutz: **Nimm nur mit, was du für die Reise brauchst,** am besten auf einem leeren Reisegerät. Das rät auch das BSI [18]. Die Regeln des Landes prüfst du vor der Buchung.

**Der gefundene Stick** auf dem Parkplatz ist ein alter Trick. Manche Sticks melden sich als Tastatur und tippen in Sekunden Befehle. Ein Virenscanner sieht dann keine Datei, die er prüfen könnte. Deshalb gilt ohne Ausnahme: nicht einstecken, bei Jonas abgeben [18]. Jonas steckt ihn auch nicht ein. Er wird vernichtet.

Der Stick eines *Kunden* ist der schwierigere Fall, denn er kommt mit freundlichem Gesicht. Biete einen besseren Weg an, zum Beispiel einen Link zum Hochladen. Geht es nicht anders, öffnest du ihn an einem Rechner ohne Verbindung ins Büronetz, mit aktuellem Virenschutz, und holst nur die eine Datei.

## Übung: Der Rundgang

**Teil A: Ein Arbeitsplatz (30 Minuten).** Miss einen Rechner mit den Befehlen aus Abschnitt @windows-workplaces. Lege die Testdatei an und lies die Liste der Ausnahmen. Finde dann den Wiederherstellungsschlüssel dieses Rechners, *ohne* den Rechner zu benutzen. Lösche am Ende den Ordner `C:\check`.

**Teil B: Der Stick (20 Minuten).** Verschlüssele einen leeren USB-Stick, sperre ihn und öffne ihn nur mit dem Wiederherstellungsschlüssel.

**Teil C: Das fremde Projekt (20 Minuten).** Fülle die Tabelle aus Abschnitt @shared-drives-one-project-not-all für einen Ordner aus, den du eigentlich nur lesen solltest. Benutze eine Testdatei, die niemand vermisst.

**Teil D: Die eigene Post (30 Minuten).** Frage SPF, DMARC, DS und TLSA für deine Domain und für zwei Geschäftspartner ab. Schreibe dann die Rückrufregel für dein Büro oder deinen Verein und lass sie unterschreiben.

**Teil E: Die Konten draußen (30 Minuten).** Fülle die Tabelle aus Abschnitt @accounts-outside-the-house für deine eigene Domain und dein wichtigstes Postfach aus. Probiere bei einem der beiden den Weg zurück wirklich aus.

**Teil F: Die Telefone (20 Minuten).** Frage in deinem Büro oder Verein nach, auf welchen Telefonen Post oder Dateien liegen. Sieh in der Kontoverwaltung eures Postfachs nach, welche Geräte dort angemeldet sind, und vergleiche. Entscheide dich für einen der drei Wege.

**Teil G: Der erste und der letzte Tag (30 Minuten).** Nimm eine Person, die im letzten Jahr die Aufgabe gewechselt hat oder gegangen ist. Prüfe jede Zeile der passenden Spalte aus Abschnitt @joining-moving-leaving nach. Schreibe daneben, *wie* du es geprüft hast.

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Bleibt die Testdatei lesbar, sieh zuerst nach den Ausnahmen und dann nach `AMRunningMode`. Steht dort nicht `Normal`, ist ein anderer Virenschutz zuständig, und du prüfst dessen Meldung. Findest du den Schlüssel nicht, zeigt ihn `manage-bde`, solange der Rechner noch läuft. Das ist der richtige Tag, ihn aufzuschreiben.

**Teil C:** Kannst du die Datei ändern, obwohl du nicht zum Projekt gehörst, sind die Rechte an „Jeder“ oder an die ganze Firma vergeben. Kannst du sie nicht einmal in *deinem* Projekt ändern, fehlt die Gegenprobe, und du hast nichts bewiesen.

**Teil D:** Antwortet `dig` bei `_dmarc` gar nicht, gibt es keinen Eintrag, und jeder kann den Namen missbrauchen. Steht dort `p=none`, wird bisher nur beobachtet. Das ist ein guter Anfang, aber noch kein Schutz. Ein `~all` im SPF-Eintrag stuft fremde Server als verdächtig ein, ein `-all` als unzulässig. Bei DS und TLSA ist Schweigen der Normalfall. Notiere es als Frage an den Hoster.

**Teil E:** Ein häufiger Fund: Das Konto der Domain gehört einer Person, die ihr nicht mehr erreicht. Dann beginnt der Umzug des Vertrags heute, denn er kann Wochen dauern.

**Teil F:** Die Liste der angemeldeten Geräte ist fast immer länger als die Antworten der Kollegen. Dazu gehören alte Telefone in Schubladen und verkaufte Tablets. Melde ab, was niemand mehr kennt.

**Teil G:** Am häufigsten übrig sind geteilte Passwörter, die niemand geändert hat, und Gruppen aus der alten Aufgabe. Eine Zeile, die du nur mit „müsste erledigt sein“ beantworten kannst, zählt als offen.

</details>

### So prüfst du deine Lösung

- Der Virenschutz hat die Testdatei gemeldet, und der Wiederherstellungsschlüssel liegt an einem zweiten Ort.
- Im Alltag arbeitet niemand als Administrator, und du hast an einem Rechner gesehen, dass Windows nach dem anderen Konto fragt.
- Du kannst in einem fremden Projekt lesen, aber nichts ändern, umbenennen oder löschen.
- Du kennst die DMARC-Stufe deiner Domain, und die Rückrufregel hängt unterschrieben dort, wo überwiesen wird.
- Du weißt, wem deine Domain gehört und wie du ohne Passwort an ihr Konto kommst.
- Zu jedem Telefon mit Bürodaten kennst du den Menschen.

## Zusammenfassung

- An Arbeitsplätzen zählen vier Dinge: keine Administratorrechte im Alltag, ein *geprüfter* Virenschutz, eine verschlüsselte Platte mit Schlüssel an anderem Ort, kein lokales Passwort zweimal.
- Auf Telefonen gehören Büro und Privates in getrennte Bereiche. Beim Verlust zuerst die Sitzungen beenden, dann das Gerät löschen.
- Auf gemeinsamen Laufwerken schreibt nur die Projektgruppe, in abgeschlossenen Projekten niemand.
- SPF, DKIM und DMARC schützen den eigenen Namen, DNSSEC und DANE den Weg der Mail, die Rückrufregel schützt das Geld.
- Geübt wird kurz und oft, mit echten Fällen. Mehr Meldungen sind ein gutes Zeichen.
- Die Konten für Domain, Post und Anschluss gehören dem Büro, haben einen zweiten Faktor und einen geprüften Weg zurück.
- Beim Wechsel der Aufgabe werden alte Rechte zuerst entzogen. Fremde Sticks steckt niemand ein.

### Kontrollfragen

1. Ein Rechner meldet den Echtzeitschutz als eingeschaltet. Was fehlt noch zum Beweis?
2. Warum bekommt auch die Chefin nicht überall Schreibrechte?
3. Ein Lieferant teilt per Mail eine neue Bankverbindung mit. Absender und DMARC stimmen. Was tust du?
4. Warum ist das Konto beim Verwalter der Domain wertvoller als das Passwort eines einzelnen Rechners?
5. Miras Telefon liegt im Zug und ist ausgeschaltet. Warum beendest du zuerst die Sitzungen ihres Kontos und löschst nicht zuerst das Gerät?

<details>
<summary>Antworten</summary>

1. Eine Testdatei, die er auch meldet. Ausnahmen für ganze Laufwerke ändern an der Statusanzeige nichts.
2. Ein Schadprogramm in ihrem Konto dürfte sonst alles ändern. Rechte richten sich nach der Aufgabe, nicht nach dem Rang.
3. Zurückrufen, unter der Nummer aus dem eigenen Adressbuch. DMARC belegt nur, dass die Mail aus dem Postfach des Lieferanten kommt. Ob dort noch der Lieferant sitzt, belegt es nicht.
4. Wer die Domain umleitet, bekommt die Post und kann damit Passwörter bei anderen Diensten zurücksetzen. Von einem einzelnen Rechner aus kommt man nicht so weit.
5. Der Befehl zum Löschen erreicht ein ausgeschaltetes Telefon nicht. Das Ende der Sitzungen wirkt beim Anbieter, also sofort.

</details>

### Neue Begriffe

Chef-Betrug, SPF, DKIM, DMARC, BYOD, Arbeitsprofil, Geräteverwaltung, DANE, MTA-STS, DS-Eintrag. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Die Rechner, Laufwerke und Konten sind geordnet. Bleibt die Frage, wer an die Geräte herankommt, ohne sich anzumelden: der Mann mit der Leiter, die Reinigungskraft und die Firma, die sich jeden Dienstag aus der Ferne aufschaltet. Um sie geht es in Kapitel @visitors-and-providers.

## Quellen {-}

1. Microsoft: Administrator protection, <https://learn.microsoft.com/en-us/windows/security/application-security/application-control/administrator-protection>
2. EICAR: Anti-Malware Testfile, <https://www.eicar.org/download-anti-malware-testfile/>
3. Microsoft: Attack surface reduction rules reference, <https://learn.microsoft.com/en-us/defender-endpoint/attack-surface-reduction-rules-reference>
4. Microsoft: Device Encryption in Windows, <https://support.microsoft.com/help/4502379/windows-10-device-encryption>
5. Microsoft: BitLocker overview, <https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker/>
6. Microsoft: Find your BitLocker recovery key, <https://support.microsoft.com/help/4530477/windows-10-finding-your-bitlocker-recovery-key>
7. BSI: IT-Grundschutz-Kompendium, Edition 2023, Baustein SYS.3.2.1 Allgemeine Smartphones und Tablets, Abschnitte 2.8, 2.9 und Anforderung A10, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium_Einzel_PDFs_2023/07_SYS_IT_Systeme/SYS_3_2_1_Allgemeine_Smartphones_und_Tablets_Edition_2023.pdf>
8. Google: Android Enterprise, Work Profile, abgerufen am 25. Dezember 2026, <https://www.android.com/intl/en_us/enterprise/work-profile/>
9. Apple: Managing Devices and Corporate Data, abgerufen am 25. Dezember 2026, <https://www.apple.com/business/docs/resources/Managing_Devices_and_Corporate_Data.pdf>
10. Microsoft: Macros from the internet are blocked by default in Office, <https://learn.microsoft.com/en-us/microsoft-365-apps/security/internet-macros-blocked>
11. BSI: Technische Richtlinie TR-03182, Email Authentication, Version 1.0, 24. Januar 2024, Abschnitte 4.1.1 bis 4.1.11, <https://www.bsi.bund.de/dok/TR-03182>
12. IETF: RFC 9989, Domain-Based Message Authentication, Reporting, and Conformance (DMARC), Mai 2026, <https://datatracker.ietf.org/doc/rfc9989/>
13. Polizei Berlin: Geschäftsführer-Schwindel (CEO-Fraud), <https://www.berlin.de/polizei/aufgaben/praevention/betrug/artikel.693958.php>
14. BSI: Deepfakes, Gefahren und Gegenmaßnahmen, abgerufen am 24. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Informationen-und-Empfehlungen/Kuenstliche-Intelligenz/Deepfakes/deepfakes.html>
15. BSI: TR-03108 Secure Email Transport, Version 2.0, 1. Juni 2023, Abschnitte 4.1.5 bis 4.1.10, <https://www.bsi.bund.de/dok/TR-03108-en>
16. BSI: E-Mail-Checker, abgerufen am 28. Dezember 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Onlinekommunikation/E-Mail-Sicherheit/E-Mail-Checker/E-Mail-Checker_node.html>
17. CaptainDNS: DANE/TLSA, die Komplettanleitung, abgerufen am 28. Dezember 2026, <https://www.captaindns.com/de/blog/dane-tlsa-complete-guide>
18. BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine ORP.2 Personal (A1 und A2), CON.7 Informationssicherheit auf Auslandsreisen (A3 und A13) und SYS.4.5 Wechseldatenträger (A1), <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
19. U.S. Customs and Border Protection: Border Search of Electronic Devices, abgerufen am 28. Dezember 2026, <https://cbp.gov/travel/cbp-search-authority/border-search-electronic-devices>
20. § 87 BetrVG, <https://www.gesetze-im-internet.de/betrvg/__87.html>

<!-- translated from 1b99bf7e2ef9ea28a1e1a382ca6a5050139da085 -->
