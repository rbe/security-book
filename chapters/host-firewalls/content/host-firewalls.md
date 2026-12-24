# Firewalls auf Linux, Windows und macOS

**Lernziel:** Nach diesem Kapitel kannst du auf jedem dieser Systeme per Kommandozeile eingehenden Verkehr sperren, eine Ausnahme anlegen und beides nachweisen.

**Voraussetzungen:** Kapitel @netzwerk-und-kommandozeile, @firewalls-planen und @pf-einrichten.

## Zwei Schreibtische weiter

Auf einem Rechner im Planungsbüro läuft seit gestern ein Schadprogramm. Die Firewall zwischen den Netzen tut ihre Pflicht: Der Rechner kommt weder zur Verwaltungsoberfläche noch in die DMZ. Also sieht sich das Programm in der eigenen Zone um. Elf andere Arbeitsplätze stehen dort, alle mit derselben Dateifreigabe, alle mit demselben lokalen Administratorpasswort. Am Abend sind es zwölf befallene Rechner. Durch die Firewall ist dabei kein einziges Paket gelaufen.

In der Regelmatrix aus Kapitel @firewalls-planen stand in der Diagonale das Wort „entfällt“. Das ist die Lücke. Bewegt sich ein Angreifer im Inneren von Rechner zu Rechner, spricht man von **lateraler Bewegung** (lateral movement).

Dagegen hilft eine **Host-Firewall** (host-based firewall), also ein Paketfilter auf jedem einzelnen Rechner. Jedes gängige Betriebssystem bringt einen mit.

![Die Netzfirewall sieht nur Verkehr zwischen den Zonen, die Host-Firewalls schützen innerhalb der Zone](../images/netz-und-host.svg)

*Abbildung: Zwischen zwei Rechnern im selben Netz steht keine Netzfirewall. Dort zählt nur die Firewall auf dem Rechner.*

Netzfirewall und Host-Firewall ersetzen einander nicht:

| | Netzfirewall | Host-Firewall |
|---|---|---|
| Schützt | Zonen voneinander | Einen Rechner vor allen anderen |
| Kennt | Adressen und Ports | Zusätzlich das Programm |
| Bei einem Einbruch auf dem Rechner | Wirkt weiter | Kann vom Angreifer abgeschaltet werden |
| Unterwegs im Hotel | Fehlt | Reist mit |

## Dieselbe Aufgabe für alle

Damit du vergleichen kannst, lösen wir auf jedem System dieselbe Aufgabe:

> Eingehend ist alles gesperrt. Erlaubt ist nur SSH (TCP 22), und zwar nur aus dem Netz `10.10.10.0/24`. Ausgehend ist alles erlaubt. `ping` wird beantwortet.

Der Nachweis lautet immer gleich: Von `admin` aus ist Port 22 offen, von `web` aus gefiltert.

Ein Unterschied führt regelmäßig zu Fehlern, deshalb steht er am Anfang. Was geschieht, wenn mehrere Regeln passen?

| System | Es entscheidet |
|---|---|
| pf auf OpenBSD | die **letzte** passende Regel, außer bei `quick` |
| nftables und `ufw` auf Linux | die **erste** passende Regel |
| Windows-Firewall | **Sperren** gewinnt gegen Erlauben, unabhängig von der Reihenfolge [1] |

Wer eine Regelsammlung gedankenlos von einem System auf ein anderes überträgt, baut Löcher ein.

> **Vorsicht:** Arbeitest du per SSH oder Fernsteuerung, gilt auch hier: Rettungsleine legen, alte Sitzung offen lassen, in einer neuen testen.

## Linux

Der Paketfilter im Linux-Kernel heißt **nftables**. Der ältere Befehl `iptables` arbeitet auf heutigen Systemen meist als Übersetzer davor. Es gibt drei übliche Wege, ihn zu bedienen. Entscheide dich je Rechner für **einen**. Zwei gleichzeitig führen zu Regeln, die niemand mehr nachvollziehen kann.

### Der einfache Weg: ufw

`ufw` ist auf Ubuntu vorhanden und auf Debian schnell installiert:

```console
# ufw default deny incoming
# ufw default allow outgoing
# ufw allow from 10.10.10.0/24 to any port 22 proto tcp
# ufw enable
# ufw status verbose
```

Die Reihenfolge ist Absicht: erst die Ausnahme für SSH, dann einschalten. `ufw status numbered` nummeriert die Regeln, `ufw delete 2` entfernt die zweite. `ping` beantwortet ein System mit `ufw` in der Voreinstellung.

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

Auf Servern lohnt es sich, nftables unmittelbar zu benutzen. Die ganze Konfiguration steht in einer lesbaren Datei, `/etc/nftables.conf`:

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

> **Container umgehen die Host-Firewall.** Docker und in manchen Betriebsarten auch Podman legen eigene Regeln an, die *vor* deinen greifen. Ein Container mit veröffentlichtem Port kann erreichbar sein, obwohl `ufw` ihn angeblich sperrt. Verlass dich nicht auf `ufw status`, sondern miss mit nmap von außen. Binde Ports gezielt an eine Adresse, so wie in Kapitel @recht-und-labor mit `-p 10.10.30.10:3000:3000`.

## Windows

Die Windows-Firewall ist seit Langem eingeschaltet und sperrt eingehende Verbindungen, für die es keine Regel gibt. Das Problem ist selten die Grundeinstellung, sondern die lange Liste von Ausnahmen, die sich im Lauf der Jahre ansammelt.

### Profile

Windows unterscheidet drei **Profile** (firewall profiles): *Domäne*, *Privat* und *Öffentlich*. Je nachdem, wie ein Netz eingestuft ist, gelten andere Regeln. Fast jeder hat schon auf die Frage „Soll Ihr PC in diesem Netzwerk gefunden werden?“ geantwortet, ohne zu wissen, dass er damit das Profil wählt.

```console
PS> Get-NetConnectionProfile
PS> Get-NetFirewallProfile | Select-Object Name, Enabled, DefaultInboundAction, LogBlocked
```

Steht bei `DefaultInboundAction` der Wert `NotConfigured`, ist nichts eigens festgelegt. Es gilt dann die Voreinstellung, und die sperrt.

### Die Aufgabe lösen

```console
PS> Set-NetFirewallProfile -All -Enabled True -DefaultInboundAction Block -DefaultOutboundAction Allow
PS> New-NetFirewallRule -DisplayName "SSH aus Verwaltung" -Direction Inbound `
      -Protocol TCP -LocalPort 22 -RemoteAddress 10.10.10.0/24 -Action Allow
```

Legt der installierte SSH-Dienst eine eigene, weiter gefasste Regel an, ist die neue wirkungslos: Die alte erlaubt SSH weiterhin allen. Suche deshalb nach vorhandenen Erlaubnissen für denselben Port:

```console
PS> Get-NetFirewallRule -Direction Inbound -Action Allow -Enabled True |
      Where-Object { ($_ | Get-NetFirewallPortFilter).LocalPort -contains '22' } |
      Select-Object DisplayName, Profile
PS> Disable-NetFirewallRule -DisplayName "NAME DER ALTEN REGEL"
```

Der Reflex, stattdessen eine zusätzliche *Sperrregel* für „alle anderen“ anzulegen, führt in die Irre. Sperren gewinnt immer, also wäre auch die Verwaltung ausgesperrt.

### Protokoll

```console
PS> Set-NetFirewallProfile -All -LogBlocked True
```

Die Datei liegt üblicherweise unter `%SystemRoot%\System32\LogFiles\Firewall\pfirewall.log`.

### Was auf jedem Windows-Arbeitsplatz lohnt

Arbeitsplätze müssen einander fast nie direkt erreichen. Sperrst du *zwischen* ihnen die Ports für Dateifreigabe (SMB, 445), Fernsteuerung (Remote Desktop, 3389) und Fernverwaltung (WinRM, 5985 und 5986), nimmst du dem Angreifer aus Abschnitt @zwei-schreibtische-weiter die wichtigsten Wege. Erlaubt bleiben sie nur aus der Verwaltungszone. In einer Domäne, dem gemeinsam verwalteten Verbund von Windows-Rechnern aus Kapitel @zentrale-anmeldung, verteilst du das zentral über eine **Gruppenrichtlinie** (Group Policy).

Im Netz findest du oft noch den älteren Befehl `netsh advfirewall`. Er funktioniert weiterhin:

```console
PS> netsh advfirewall firewall add rule name="SSH aus Verwaltung" dir=in action=allow protocol=TCP localport=22 remoteip=10.10.10.0/24
```

Alle Befehle dieses Abschnitts liefen im Dezember 2026 auf Windows 11 (25H2) und Windows Server 2025. Die Wirkung der Regeln wurde dabei nicht von einem zweiten Rechner aus gemessen.

## macOS

macOS hat zwei Firewalls, und sie haben wenig miteinander zu tun.

### Die Application Firewall

Sie entscheidet nach *Programmen*, nicht nach Ports und Adressen, und nur für eingehende Verbindungen. In den Systemeinstellungen heißt sie „Firewall“. Auf der Kommandozeile bedienst du sie mit `socketfilterfw`:

```console
# FW=/usr/libexec/ApplicationFirewall/socketfilterfw
# $FW --setglobalstate on
# $FW --setstealthmode on
# $FW --getglobalstate
# $FW --listapps
```

Der Tarnmodus (*stealth mode*) lässt unverlangte Anfragen unbeantwortet. Mit `--blockapp PFAD` sperrst du ein einzelnes Programm. Steht es nicht in der Liste von `--listapps`, nimmst du es vorher mit `--add PFAD` auf. Sonst bleibt der Befehl ohne Wirkung und meldet auch keinen Fehler. `--setblockall on` sperrt alles außer den nötigsten Diensten.

Unsere Musteraufgabe lässt sich damit *nicht* lösen: „nur aus `10.10.10.0/24`“ kann die Application Firewall nicht ausdrücken. Für ein Notebook ist sie trotzdem die richtige Wahl. Schalte zusätzlich unter „Freigaben“ alles ab, was du nicht brauchst.

Die Optionen ändern sich zwischen den Versionen. Schalter für das Protokoll zum Beispiel gibt es in neueren Fassungen nicht mehr [2], auch nicht unter macOS 26. Dort liefen die Befehle oben im Dezember 2026. `$FW -h` zeigt, was deine Fassung kennt.

### pf auf macOS

Auch macOS enthält pf, allerdings in einer alten, von Apple veränderten Fassung. Apple bezeichnet pf ausdrücklich nicht als Schnittstelle für Entwickler [3], und das System selbst legt dort Regeln an, zum Beispiel für die Internetfreigabe.

Für einzelne Rechner im Labor kannst du unsere Aufgabe damit lösen. Schreibe die Regeln in eine **eigene** Datei und verändere `/etc/pf.conf` nicht:

```text
block in all
pass in proto tcp from 10.10.10.0/24 to any port 22 flags S/SA keep state
pass in inet proto icmp all icmp-type echoreq keep state
pass out all keep state
```

Unter macOS 26 nimmt `pfctl -nf` diese Datei an. Geladen und gemessen wurde sie dort nicht.

Wer mehrere Macs verwaltet, nimmt besser eine Geräteverwaltung (mobile device management, MDM) und die Application Firewall. Berichte über Fehlverhalten von pf nach Systemaktualisierungen [4] sprechen dagegen, darauf dauerhaft zu bauen.

## pf ist nicht gleich pf

Du wirst pf-Beispiele aus dem Netz finden, die auf deinem System nicht funktionieren. Der Grund ist die gemeinsame Herkunft mit getrennter Entwicklung:

| | OpenBSD | FreeBSD, Grundlage von OPNsense | macOS |
|---|---|---|---|
| Stand | Original, wird laufend weiterentwickelt | Älterer Ableger mit eigenen Erweiterungen | Alter Ableger |
| Adressübersetzung | `match out ... nat-to` | klassisch `nat on ... -> ...`, seit FreeBSD 15.0 auch `nat-to` | `nat on ... -> ...` |
| Weiterleitung | `pass in ... rdr-to` | klassisch `rdr on ... -> ...`, seit FreeBSD 15.0 auch `rdr-to` | `rdr on ... -> ...` |
| Bedienung | Textdatei | Textdatei, bei OPNsense Weboberfläche | Textdatei, zusammen mit Systemregeln |

FreeBSD nähert sich also wieder an. Die alte Schreibweise gilt dort weiterhin [6]. Verlass dich trotzdem nicht darauf, dass ein Regelwerk unverändert auf beiden Systemen läuft.

Bei **OPNsense** kommt etwas Wichtiges hinzu: Regeln aus der Weboberfläche haben in der Voreinstellung `quick`. Dort gewinnt also die *erste* passende Regel. Wer dieses Buch gelesen hat und zum ersten Mal vor OPNsense sitzt, sollte sich das groß an den Bildschirm schreiben. Alles andere, Zonen, Matrix, Nachweis, bleibt gleich.

## Dieselben Aufgaben im Vergleich

| Aufgabe | OpenBSD | Linux (nft) | Windows | macOS |
|---|---|---|---|---|
| Regeln anzeigen | `pfctl -sr` | `nft list ruleset` | `Get-NetFirewallRule` | `socketfilterfw --listapps` |
| Datei prüfen | `pfctl -nf DATEI` | `nft -c -f DATEI` | – | `pfctl -nf DATEI` |
| Laden | `pfctl -f DATEI` | `nft -f DATEI` | sofort wirksam | `pfctl -f DATEI` |
| Verbindungen anzeigen | `pfctl -ss` | `conntrack -L` | `Get-NetTCPConnection` | `lsof -i` |
| Protokoll lesen | `tcpdump -i pflog0` | `journalctl -k` | `pfirewall.log` | Konsole |
| Regeln sichern | Datei kopieren | Datei kopieren | `netsh advfirewall export DATEI` | – |

## Übung: Die Firewall auf dem Rechner

**Teil A: Linux (30 Minuten).** Setze die Musteraufgabe auf `gast` mit nftables um. Damit du die Wirkung der Host-Firewall siehst, musst du auf `fw` vorübergehend den Weg freigeben: von LAN und DMZ zum Gastnetz, Port 22. Führe die Nachweise von `admin` und von `web`.

**Teil B: Dein Arbeitsrechner (20 Minuten).** Prüfe die Firewall deines eigenen Systems: Ist sie an? Welche Ausnahmen gibt es? Streiche mindestens eine, deren Zweck du nicht kennst.

**Teil C: Reihenfolge (15 Minuten).** Setze in der nft-Datei die Zeile `tcp dport 22 drop` einmal vor und einmal hinter die Erlaubnis. Sage das Ergebnis vorher voraus und vergleiche es mit Übung @übung-von-der-matrix-zum-bestandenen-test, Teil D.

**Teil D: Die Lücke in der Diagonale (15 Minuten).** Ergänze deine Regelmatrix aus Kapitel @firewalls-planen um eine Spalte „innerhalb der Zone“. Was müssen Geräte derselben Zone voneinander wirklich?

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Vergiss nicht, die vorübergehende Regel auf `fw` wieder zu entfernen und die Nachweistabelle aus Kapitel @pf-einrichten noch einmal zu prüfen.

**Teil C:** Steht die Sperre vor der Erlaubnis, ist SSH gesperrt, denn die erste passende Regel entscheidet. Dahinter hat sie für die Verwaltung keine Wirkung. Bei pf war es genau umgekehrt.

**Teil D:** Bei Arbeitsplätzen lautet die Antwort meist „nichts“. Bei Servern können es Datenbankverbindungen oder Datensicherungen sein, und zwar benannte zwischen bestimmten Rechnern.

</details>

### So prüfst du deine Lösung

- `admin` erreicht Port 22, `web` nicht. Beides ist gemessen, nicht nur konfiguriert.
- Nach einem Neustart von `gast` gelten die Regeln noch.
- Du kannst für jedes System sagen, welche Regel bei mehreren Treffern gewinnt.

## Zusammenfassung

- Innerhalb einer Zone wirkt die Netzfirewall nicht. Dort schützt nur die Host-Firewall.
- Arbeitsplätze müssen einander fast nie erreichen. Diese Sperre bremst laterale Bewegung.
- Linux: ein Werkzeug je Rechner, `inet` für beide IP-Versionen, bestehende Verbindungen ausdrücklich erlauben.
- Windows: Sperren gewinnt immer. Alte, weite Erlaubnisse suchen und abschalten.
- macOS: Application Firewall nach Programmen, pf nur für Sonderfälle.
- pf auf FreeBSD und macOS weicht von OpenBSD ab, und OPNsense arbeitet mit `quick`.
- Container können Host-Firewalls umgehen. Miss von außen.

### Kontrollfragen

1. Ein Angreifer hat Administratorrechte auf einem Rechner. Was nützt dessen Host-Firewall noch, was die der Nachbarn?
2. Auf Windows gibt es eine Regel „SSH erlauben aus LAN“ und eine „SSH sperren für alle“. Was gilt?
3. Warum steht in der nft-Datei `table inet` und nicht `table ip`?
4. `ufw status` zeigt Port 3000 als gesperrt, nmap meldet ihn als offen. Wie kann das sein?

<details>
<summary>Antworten</summary>

1. Die eigene kann er abschalten. Die der Nachbarn wirken weiter und verhindern, dass er sich von dort aus ausbreitet.
2. Gesperrt, auch für das LAN. Ausdrückliches Sperren hat Vorrang.
3. Damit dieselben Regeln auch für IPv6 gelten.
4. Wahrscheinlich veröffentlicht ein Container den Port, und dessen Regeln greifen vor denen von `ufw`.

</details>

### Neue Begriffe

Host-Firewall, nftables, Profil, Gruppenrichtlinie, Laterale Bewegung. Kurze Erklärungen stehen im Glossar (Kapitel @glossar).

### Ausblick

Kapitel @hochschulnetz setzt Zonen, pf, VPN, WLAN und Host-Firewalls zu einem großen Ganzen zusammen, an einem Ort, der es niemandem leicht macht: einer Hochschule.

## Quellen {-}

1. Microsoft: Windows Firewall rules, <https://learn.microsoft.com/windows/security/operating-system-security/network-security/windows-firewall/rules>
2. Apple Community: Protokollschalter von socketfilterfw unter macOS 26, <https://discussions.apple.com/thread/256159586>
3. Apple: TN3165, Packet Filter is not API, <https://developer.apple.com/documentation/technotes/tn3165-packet-filter-is-not-api>
4. Apple Developer Forums: PF rules issue on macOS 15, <https://developer.apple.com/forums/thread/776914>
5. Microsoft: New-NetFirewallRule, <https://learn.microsoft.com/en-us/powershell/module/netsecurity/new-netfirewallrule>
6. FreeBSD 15.0 Release Notes, <https://www.freebsd.org/releases/15.0R/relnotes/>
