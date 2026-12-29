# Die Firewall auf jedem Rechner

**Lernziel:** Nach diesem Kapitel kannst du auf Linux und Windows eingehenden Verkehr sperren, eine Ausnahme für ein einzelnes Gerät anlegen und beides nachweisen, und du weißt, was die Firewall von macOS kann und was nicht.

**Voraussetzungen:** Kapitel @network-and-command-line und @nmap. Für die Übung brauchst du deinen eigenen Rechner und ein zweites Gerät im selben Netz.

> **Zum Stand:** Die Befehle für Windows liefen im Dezember 2026 auf Windows 11 (25H2) und Windows Server 2025, die für macOS auf macOS 26. Die Wirkung der Regeln unter Windows wurde dabei nicht von einem zweiten Rechner aus gemessen.

## Zwei Schreibtische weiter {#two-desks-away}

Auf einem Rechner im Planungsbüro läuft seit gestern ein Schadprogramm. Der Router tut seine Pflicht: Von außen kommt niemand herein, und das Gastnetz ist getrennt. Also sieht sich das Programm im eigenen Netz um. Elf andere Arbeitsplätze stehen dort, alle mit derselben Dateifreigabe, alle mit demselben lokalen Administratorpasswort. Am Abend sind es zwölf befallene Rechner. Durch die Firewall im Router ist dabei kein einziges Paket gelaufen.

Was im selben Netz bleibt, geht direkt von Rechner zu Rechner. Du hast das in Kapitel @network-and-command-line an der Routingtabelle gesehen. Bewegt sich ein Angreifer im Inneren von Rechner zu Rechner, spricht man von **lateraler Bewegung** (lateral movement).

Dagegen hilft eine **Host-Firewall** (host-based firewall), also ein Paketfilter auf jedem einzelnen Rechner. Jedes gängige Betriebssystem bringt einen mit.

![Die Firewall im Router sieht nur Verkehr zwischen den Netzen, die Host-Firewalls schützen innerhalb des Büronetzes](../images/network-and-host.de.svg)

*Abbildung: Zwischen zwei Rechnern im selben Netz steht keine Netzfirewall. Dort zählt nur die Firewall auf dem Rechner.*

Die Firewall im Router, allgemeiner **Netzfirewall** (network firewall) genannt, und die Host-Firewall ersetzen einander nicht:

| | Netzfirewall | Host-Firewall |
|---|---|---|
| Schützt | Netze voneinander | Einen Rechner vor allen anderen |
| Kennt | Adressen und Ports | Zusätzlich das Programm |
| Bei einem Einbruch auf dem Rechner | Wirkt weiter | Kann vom Angreifer abgeschaltet werden |
| Unterwegs im Hotel | Fehlt | Reist mit |

## Dieselbe Aufgabe für alle {#the-same-task-for-all}

Damit du vergleichen kannst, lösen wir auf jedem System dieselbe Aufgabe:

> Eingehend ist alles gesperrt. Erlaubt ist nur SSH (TCP 22), und zwar nur vom Rechner von Jonas, `192.168.10.20`. Ausgehend ist alles erlaubt. `ping` wird beantwortet.

Der Nachweis lautet immer gleich: Vom Rechner von Jonas aus ist Port 22 offen, von Miras aus gefiltert.

Ein Unterschied führt regelmäßig zu Fehlern, deshalb steht er am Anfang. Was geschieht, wenn mehrere Regeln passen?

| System | Es entscheidet |
|---|---|
| `ufw` auf Linux | die **erste** passende Regel |
| Windows-Firewall | **Sperren** gewinnt gegen Erlauben, unabhängig von der Reihenfolge [1] |
| macOS | die Einstellung für das *Programm*, Adressen und Ports kennt die Firewall nicht |

Wer eine Regelsammlung gedankenlos von einem System auf ein anderes überträgt, baut Löcher ein.

> **Vorsicht:** Arbeitest du aus der Ferne an einem Rechner, kannst du dich mit einer einzigen Regel aussperren. Lass die alte Verbindung offen, teste in einer *neuen*, und mach das nur, wenn du notfalls hingehen kannst.

## Linux {#linux}

Der Paketfilter steckt im Linux-Kernel. Zum Bedienen genügt das Programm `ufw` (uncomplicated firewall). Es ist auf Ubuntu vorhanden und auf Debian schnell installiert:

```console {on="Debian 13, ufw"}
# ufw default deny incoming
# ufw default allow outgoing
# ufw allow from 192.168.10.20 to any port 22 proto tcp
# ufw enable
# ufw status verbose
```

Die Reihenfolge ist Absicht: erst die Ausnahme für SSH, dann einschalten. `ufw status numbered` nummeriert die Regeln, `ufw delete 2` entfernt die zweite. `ping` beantwortet ein System mit `ufw` in der Voreinstellung.

In unserem Nachbau des Büronetzes ergab das genau das geplante Ergebnis, gemessen mit `nmap -Pn -p 22,445`:

| Von | Port 22 | Port 445 |
|---|---|---|
| Jonas (192.168.10.20) | open | filtered |
| Mira (192.168.10.21) | filtered | filtered |
| Gastnetz | filtered | filtered |

Die Dateifreigabe an Port 445 ist damit für *alle* gesperrt. Auf einem Arbeitsplatz ist das richtig. Auf dem Büroserver bräuchte sie eine eigene Erlaubnis für das ganze Büronetz: `ufw allow from 192.168.10.0/24 to any port 445 proto tcp`.

Fedora und Red Hat benutzen stattdessen `firewalld`, und auf Servern schreibt man die Regeln oft unmittelbar für `nftables`. Beides zeigt Abschnitt @the-host-firewall-on-servers. Entscheide dich je Rechner für *ein* Werkzeug. Zwei gleichzeitig führen zu Regeln, die niemand mehr nachvollziehen kann.

## Windows {#windows}

Die Windows-Firewall ist seit Langem eingeschaltet und sperrt eingehende Verbindungen, für die es keine Regel gibt. Das Problem ist selten die Grundeinstellung, sondern die lange Liste von Ausnahmen, die sich im Lauf der Jahre ansammelt.

### Profile

Windows unterscheidet drei **Profile** (firewall profiles): *Domäne*, *Privat* und *Öffentlich*. Je nachdem, wie ein Netz eingestuft ist, gelten andere Regeln. Fast jeder hat schon auf die Frage „Soll Ihr PC in diesem Netzwerk gefunden werden?“ geantwortet, ohne zu wissen, dass er damit das Profil wählt.

```console {on="Windows 11"}
PS> Get-NetConnectionProfile
PS> Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction, LogBlocked
```

Steht bei `DefaultInboundAction` der Wert `NotConfigured`, ist nichts eigens festgelegt. Es gilt dann die Voreinstellung, und die sperrt.

### Die Aufgabe lösen

```console {on="Windows 11"}
PS> Set-NetFirewallProfile -All -Enabled True -DefaultInboundAction Block -DefaultOutboundAction Allow
PS> New-NetFirewallRule -DisplayName "SSH from Jonas" -Direction Inbound `
      -Protocol TCP -LocalPort 22 -RemoteAddress 192.168.10.20 -Action Allow
```

Die Parameter erklärt die Dokumentation von Microsoft [2]. Legt der installierte SSH-Dienst eine eigene, weiter gefasste Regel an, ist die neue wirkungslos: Die alte erlaubt SSH weiterhin allen. Suche deshalb nach vorhandenen Erlaubnissen für denselben Port:

```console {on="Windows 11"}
PS> Get-NetFirewallRule -Direction Inbound -Action Allow -Enabled True |
      Where-Object { ($_ | Get-NetFirewallPortFilter).LocalPort -contains '22' } |
      Select-Object DisplayName, Profile
PS> Disable-NetFirewallRule -DisplayName "NAME OF THE OLD RULE"
```

Der Reflex, stattdessen eine zusätzliche *Sperrregel* für „alle anderen“ anzulegen, führt in die Irre. Sperren gewinnt immer, also wäre auch Jonas ausgesperrt.

### Protokoll

```console {on="Windows 11"}
PS> Set-NetFirewallProfile -All -LogBlocked True
```

Die Datei liegt üblicherweise unter `%SystemRoot%\System32\LogFiles\Firewall\pfirewall.log`.

### Was auf jedem Windows-Arbeitsplatz lohnt

Arbeitsplätze müssen einander fast nie direkt erreichen. Sperrst du *zwischen* ihnen die Ports für Dateifreigabe (SMB, 445), Fernsteuerung (Remote Desktop, 3389) und Fernverwaltung (WinRM, 5985 und 5986), nimmst du dem Angreifer aus Abschnitt @two-desks-away die wichtigsten Wege. Erlaubt bleiben sie nur von dem Rechner, der die anderen betreut. In einer Domäne, dem gemeinsam verwalteten Verbund von Windows-Rechnern aus Kapitel @central-login, verteilst du das zentral über eine **Gruppenrichtlinie** (Group Policy).

Im Netz findest du oft noch den älteren Befehl `netsh advfirewall`. Er funktioniert weiterhin:

```console {on="Windows 11"}
PS> netsh advfirewall firewall add rule name="SSH from Jonas" dir=in action=allow protocol=TCP localport=22 remoteip=192.168.10.20
```

## macOS {#macos}

Die **Application Firewall** (Programmfirewall) von macOS entscheidet nach *Programmen*, nicht nach Ports und Adressen, und nur für eingehende Verbindungen. In den Systemeinstellungen heißt sie „Firewall“. Auf der Kommandozeile bedienst du sie mit `socketfilterfw`:

```console {on="macOS 26"}
# FW=/usr/libexec/ApplicationFirewall/socketfilterfw
# $FW --setglobalstate on
# $FW --setstealthmode on
# $FW --getglobalstate
# $FW --listapps
```

Der Tarnmodus (*stealth mode*) lässt unverlangte Anfragen unbeantwortet. Mit `--blockapp PATH` sperrst du ein einzelnes Programm. Steht es nicht in der Liste von `--listapps`, nimmst du es vorher mit `--add PATH` auf. Sonst bleibt der Befehl ohne Wirkung und meldet auch keinen Fehler. `--setblockall on` sperrt alles außer den nötigsten Diensten.

Unsere Musteraufgabe lässt sich damit *nicht* lösen: „nur von `192.168.10.20`“ kann die Application Firewall nicht ausdrücken. Für ein Notebook ist sie trotzdem die richtige Wahl. macOS enthält noch einen zweiten Paketfilter, pf, für Sonderfälle (Abschnitt @pf-is-not-always-the-same-pf). Schalte zusätzlich unter „Freigaben“ alles ab, was du nicht brauchst.

Die Optionen ändern sich zwischen den Versionen. Schalter für das Protokoll zum Beispiel gibt es in neueren Fassungen nicht mehr [3], auch nicht unter macOS 26. `$FW -h` zeigt, was deine Fassung kennt.

Wer mehrere Macs betreut, verteilt die Einstellung mit einer Geräteverwaltung (mobile device management, MDM).

## Dieselben Aufgaben im Vergleich {#the-same-tasks-compared}

| Aufgabe | Linux (`ufw`) | Windows | macOS |
|---|---|---|---|
| Ist sie an? | `ufw status verbose` | `Get-NetFirewallProfile` | `$FW --getglobalstate` |
| Ausnahmen anzeigen | `ufw status numbered` | `Get-NetFirewallRule` | `$FW --listapps` |
| Ausnahme entfernen | `ufw delete NUMBER` | `Disable-NetFirewallRule` | `$FW --remove PATH` |
| Gesperrtes ansehen | `journalctl -k` | `pfirewall.log` | – |
| Regeln sichern | Ordner `/etc/ufw` kopieren | `netsh advfirewall export FILE` | – |

## Übung: Die Firewall auf deinem Rechner

**Teil A: Bestandsaufnahme (20 Minuten).** Prüfe die Firewall deines eigenen Systems: Ist sie an? Welche Ausnahmen gibt es? Streiche mindestens eine, deren Zweck du nicht kennst. Notiere vorher, wie sie hieß, damit du sie zurückholen kannst.

**Teil B: Die eigene Tür (30 Minuten).** Öffne wie in der Übung zu Kapitel @network-and-command-line eine Tür an Port 8000. Rufe sie vom Telefon oder einem zweiten Rechner aus auf, einmal mit eingeschalteter Sperre und einmal mit einer Ausnahme nur für dieses Gerät. Schreibe das Ergebnis vorher auf:

| Nr. | Zustand | Versuch vom zweiten Gerät | Erwartung |
|---|---|---|---|
| 1 | Sperre an, keine Ausnahme | `http://ADDRESS:8000` | nichts kommt an |
| 2 | Ausnahme für das zweite Gerät | dasselbe | Anfrage erscheint im Fenster von `nc` |
| 3 | Ausnahme für eine *andere* Adresse | dasselbe | nichts kommt an |

Versuch 2 ist die Gegenprobe. Auf macOS ersetzt du die Ausnahme nach Adresse durch das Erlauben und Sperren des Programms, und Versuch 3 entfällt. Lösche am Ende alle Regeln der Übung.

**Teil C: Wer muss wen erreichen? (15 Minuten).** Nimm dein Bestandsverzeichnis und zeichne eine Tabelle: links alle Geräte im Büronetz, oben noch einmal dieselben. Trage ein, wer wen *wirklich* erreichen muss. Welche Ausnahmen auf den Rechnern folgen daraus?

<details>
<summary>Lösungshinweise</summary>

**Teil B:** Auf Linux ist die Ausnahme `ufw allow from ADDRESS to any port 8000 proto tcp`, auf Windows eine Regel wie in Abschnitt @windows mit `-LocalPort 8000`. Kommt bei Versuch 1 trotzdem etwas an, sieh unter Windows nach, ob PowerShell schon eine eigene Ausnahme hat. Sie entsteht, wenn du die Nachfrage der Firewall mit „Zulassen“ beantwortet hast, und gilt für alle Absender. Bleibt Versuch 2 stumm, prüfe die Adresse des Telefons: Manche Geräte wechseln sie von Netz zu Netz.

**Teil C:** Zwischen Arbeitsplätzen bleibt die Tabelle meist leer. Gefüllt sind die Spalten für Drucker und Server und die Zeile des Rechners, der die anderen betreut.

</details>

### So prüfst du deine Lösung

- Alle drei Versuche aus Teil B sind gemessen, nicht nur konfiguriert.
- Nach einem Neustart gelten die Regeln noch.
- Du kannst für jedes System sagen, wer gewinnt, wenn mehrere Regeln passen.
- Von der Übung ist keine Ausnahme übrig.

## Zusammenfassung

- Innerhalb eines Netzes wirkt die Firewall im Router nicht. Dort schützt nur die Host-Firewall.
- Arbeitsplätze müssen einander fast nie erreichen. Diese Sperre bremst laterale Bewegung.
- Linux: Die erste passende Regel entscheidet, und je Rechner gibt es nur ein Werkzeug.
- Windows: Sperren gewinnt immer. Alte, weite Erlaubnisse suchen und abschalten.
- macOS: Die Firewall entscheidet nach Programmen, nicht nach Adressen.
- Gezählt wird, was von einem zweiten Gerät aus gemessen ist.

### Kontrollfragen

1. Ein Angreifer hat Administratorrechte auf einem Rechner. Was nützt dessen Host-Firewall noch, was die der Nachbarn?
2. Auf Windows gibt es eine Regel „SSH erlauben von Jonas“ und eine „SSH sperren für alle“. Was gilt?
3. Dein Notebook hängt im Hotel-WLAN. Welches Profil sollte Windows dort benutzen, und warum?
4. Du prüfst deine neue Sperre mit `nmap 127.0.0.1` auf dem Rechner selbst und findest Port 8000 offen. Ist die Sperre wirkungslos?

<details>
<summary>Antworten</summary>

1. Die eigene kann er abschalten. Die der Nachbarn wirken weiter und verhindern, dass er sich von dort aus ausbreitet.
2. Gesperrt, auch für Jonas. Ausdrückliches Sperren hat Vorrang.
3. *Öffentlich*. Dort gelten die wenigsten Ausnahmen. Im Hotel sitzen Fremde im selben Netz, und keine Netzfirewall steht dazwischen.
4. Das weißt du damit nicht. Verkehr zum eigenen Rechner läuft über Loopback, und den lassen Host-Firewalls durch. Messen musst du von einem anderen Gerät aus.

</details>

### Neue Begriffe

Host-Firewall, Profil, Gruppenrichtlinie, Laterale Bewegung. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Im Büro schützt sich jetzt jeder Rechner auch vor seinem Nachbarn. Was er sonst noch braucht, nämlich Updates, enge Rechte und eine Kopie an einem anderen Ort, steht in den Kapiteln @workplaces und @office-backup. Willst du die Netze selbst mit einer eigenen Firewall trennen, beginnt der Weg dorthin in Kapitel @lab.

## Quellen {-}

1. Microsoft: Windows Firewall rules, <https://learn.microsoft.com/windows/security/operating-system-security/network-security/windows-firewall/rules>
2. Microsoft: New-NetFirewallRule, <https://learn.microsoft.com/en-us/powershell/module/netsecurity/new-netfirewallrule>
3. Apple Community: Protokollschalter von socketfilterfw unter macOS 26, <https://discussions.apple.com/thread/256159586>

<!-- translated from 58c36e96d1748c5fc7c45fedf82905a7fcf4b2ac -->
