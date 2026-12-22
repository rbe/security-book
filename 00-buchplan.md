# Buchplan: IT-Sicherheit für das eigene Netz

Stand: 22. Dezember 2026. Bezugssysteme: OpenBSD 8.0 (Hauptbeispiel), Linux, Windows, macOS. Labor: Proxmox VE und Podman. `[PRÜFEN]` heißt: Syntax, Version, Lizenz oder Rechtslage habe ich nicht an einer Quelle geprüft.

Der Weg durch das Buch: erst verstehen (1–4), dann sehen (5–6), dann schützen (7–14), dann überwachen, testen und reagieren (15–19).

## 1. Kapitelplan

### Kapitel 1: Sicherheit als Prozess
- Datei: 01-sicherheit-als-prozess.md
- Lernziel: Der Leser kann für sein Netz die fünf größten Risiken benennen, bewerten und nach Dringlichkeit ordnen.
- Inhalte: Schutzziele, Bedrohung, Schwachstelle, Risiko, Angreifertypen, Bedrohungsmodell, gestaffelte Verteidigung, Abwägung von Nutzen und Aufwand
- Voraussetzungen: keine
- Übung: Risikoliste für das eigene Netz mit Eintrittswahrscheinlichkeit, Schaden und Maßnahme erstellen
- Diagramme: 01-kreislauf.svg zeigt Planen, Schützen, Erkennen, Reagieren als Kreis, weil Text die Wiederholung leicht als einmalige Abfolge erscheinen lässt
- Umfang: 14 Seiten

### Kapitel 2: Recht, Erlaubnis und Labor
- Datei: 02-recht-und-labor.md
- Lernziel: Der Leser kann entscheiden, ob ein Test erlaubt ist, und besitzt ein abgeschottetes Labor.
- Inhalte: §§ 202a, 202b und 202c StGB, schriftliche Erlaubnis und ihr Mindestinhalt, Hochschulnetze und Providerregeln, Datenschutz bei Mitschnitten [PRÜFEN]; virtuelle Maschinen auf Proxmox VE 9.2 (OpenBSD, Linux, Windows), getrennte Netze und Sicherungspunkte; Container mit Podman in einer eigenen Linux-Maschine, weil Container den Kernel ihres Hosts mitbenutzen und schwächer trennen als virtuelle Maschinen; macOS und WLAN nur mit echter Hardware
- Voraussetzungen: Kapitel 1
- Übung: Labor mit drei Netzen nach Anleitung aufbauen, mit `ping` nachweisen, dass das Produktivnetz nicht erreichbar ist, und eine Testerlaubnis als Vorlage ausfüllen
- Diagramme: 02-labornetz.svg zeigt Maschinen, Netze und die Grenze zum Produktivnetz, weil alle späteren Übungen darauf verweisen; 02-vm-und-container.svg vergleicht die Trennung bei beiden Techniken
- Umfang: 18 Seiten

### Kapitel 3: Netzwerk und Kommandozeile
- Datei: 03-netzwerk-und-kommandozeile.md
- Lernziel: Der Leser kann auf jedem der vier Systeme Adressen, Routen, offene Ports und zugehörige Prozesse anzeigen.
- Inhalte: Schichtenmodell, TCP, UDP, Ports, IPv4 und IPv6; Shell und PowerShell; Befehle im Vergleich: `ip`, `ss` (Linux), `Get-NetTCPConnection` (Windows), `ifconfig`, `lsof` (macOS), `ifconfig`, `netstat`, `fstat` (OpenBSD) [PRÜFEN]
- Voraussetzungen: Kapitel 2
- Übung: Alle lauschenden Dienste des eigenen Rechners und einer Labormaschine auflisten und jeden Dienst als nötig oder unnötig einstufen
- Diagramme: 03-schichten.svg ordnet Protokolle und Werkzeuge den Schichten zu; 03-tcp-handshake.svg zeigt den Verbindungsaufbau, weil spätere Kapitel auf dieser Abfolge aufbauen
- Umfang: 20 Seiten

### Kapitel 4: Kryptografie verstehen und anwenden
- Datei: 04-kryptografie.md
- Lernziel: Der Leser kann ein TLS-Zertifikat prüfen und einen SSH-Zugang auf Schlüssel umstellen.
- Inhalte: symmetrische und asymmetrische Verfahren, Hash, Signatur, Zertifikat und Vertrauenskette, TLS, SSH, Passwortspeicherung, Grenzen der Kryptografie
- Voraussetzungen: Kapitel 2, 3
- Übung: SSH-Schlüssel erzeugen, Passwortanmeldung im Labor abschalten und beides durch Anmeldeversuche nachweisen
- Diagramme: 04-vertrauenskette.svg zeigt den Weg vom Serverzertifikat zur Wurzel; 04-tls-ablauf.svg zeigt, ab wann Daten verschlüsselt sind
- Umfang: 16 Seiten

### Kapitel 5: Netzverkehr analysieren
- Datei: 05-netzverkehr-analysieren.md
- Lernziel: Der Leser kann eine Verbindung mitschneiden und erklären, warum sie gelingt oder scheitert.
- Inhalte: `tcpdump`, Wireshark, `tshark`, Mitschnitt- und Anzeigefilter, DNS, TCP und TLS im Mitschnitt, sparsamer Umgang mit personenbezogenen Daten
- Voraussetzungen: Kapitel 2, 3, 4
- Übung: Einen HTTP- und einen HTTPS-Abruf im Labor mitschneiden und vergleichen, welche Inhalte sichtbar sind
- Diagramme: 05-messpunkte.svg zeigt, an welcher Stelle im Netz welcher Verkehr sichtbar ist, weil ein falscher Messpunkt der häufigste Denkfehler ist
- Umfang: 16 Seiten

### Kapitel 6: Das eigene Netz mit nmap prüfen
- Datei: 06-nmap.md
- Lernziel: Der Leser kann ein Bestandsverzeichnis seines Netzes erstellen und jeden Portzustand deuten.
- Inhalte: Hosterkennung (`-sn`, `-Pn`), Scanarten (`-sS`, `-sT`, `-sU`), Portauswahl (`-p`), Versionen (`-sV`), Betriebssystem (`-O`), Nmap Scripting Engine (`-sC`, `--script`), Begründung (`--reason`), Ausgabe (`-oA`); Zustände offen, geschlossen, gefiltert; Erkennung von Scans
- Voraussetzungen: Kapitel 2, 3, 5
- Übung: Das Labor scannen, den Scan gleichzeitig mit `tcpdump` mitschneiden und die Spuren im Mitschnitt markieren
- Diagramme: 06-portzustaende.svg stellt Anfrage und Antwort je Zustand gegenüber, weil sich die Zustände nur durch die Antwort unterscheiden
- Umfang: 22 Seiten

### Kapitel 7: Firewalls verstehen und planen
- Datei: 07-firewalls-planen.md
- Lernziel: Der Leser kann für ein Netz mit drei Zonen eine Regelmatrix erstellen und jede Regel begründen.
- Inhalte: Paketfilter, Zustandsverfolgung, Application-Layer-Firewall, Default Deny, Zonen und DMZ, ein- und ausgehender Verkehr, NAT ist kein Schutzkonzept, IPv6, Regelmatrix, Dokumentation
- Voraussetzungen: Kapitel 1, 3, 6
- Übung: Regelmatrix für LAN, Gastnetz und DMZ erstellen und für jede Zelle den erwarteten nmap-Zustand eintragen
- Diagramme: 07-zonen.svg zeigt Zonen und erlaubte Richtungen, weil die Matrix die Wege nicht sichtbar macht; 07-zustandstabelle.svg zeigt, warum Antwortpakete keine eigene Regel brauchen
- Umfang: 18 Seiten

### Kapitel 8: pf auf OpenBSD einrichten
- Datei: 08-pf-einrichten.md
- Lernziel: Der Leser kann eine Regelmatrix als `pf.conf` umsetzen, ohne sich auszusperren.
- Inhalte: Aufbau von `pf.conf`, Makros, Listen, Tabellen; letzte passende Regel gilt, Ausnahme `quick`; `block all`; impliziter Zustand; NAT und Weiterleitung; `antispoof`, `urpf-failed`; Router mit `net.inet.ip.forwarding=1`, `dhcpd` und `unbound`; prüfen mit `pfctl -nf`, laden mit `pfctl -f`, anzeigen mit `pfctl -sr`
- Voraussetzungen: Kapitel 2, 6, 7
- Übung: Die Matrix aus Kapitel 7 als Regelwerk umsetzen und mit nmap aus jeder Zone gegen die erwarteten Zustände prüfen
- Diagramme: 08-regelauswertung.svg führt ein Paket durch das Regelwerk, mit und ohne `quick`; 08-router.svg zeigt Schnittstellen, Netze und Dienste des Routers
- Umfang: 26 Seiten

### Kapitel 9: pf betreiben
- Datei: 09-pf-betreiben.md
- Lernziel: Der Leser kann Regeln im laufenden Betrieb ändern, Fehler finden und den alten Stand wiederherstellen.
- Inhalte: Protokollierung mit `log`, `pflog0` und `/var/log/pflog`; Zustände und Zähler (`pfctl -ss`, `-si`); Anker; Tabellen zur Laufzeit; Verbindungsgrenzen mit `max-src-conn-rate` und `overload`; `authpf`; Versionsverwaltung, Rückfallplan, regelmäßige Regelprüfung; Ausfallsicherheit mit CARP und pfsync im Überblick
- Voraussetzungen: Kapitel 5, 6, 8
- Übung: Drei vorbereitete Fehler im Regelwerk anhand von pflog finden, beheben und mit nmap nachprüfen
- Diagramme: 09-fehlersuche.svg führt als Entscheidungsbaum vom Symptom zur Ursache; 09-carp.svg zeigt die Übernahme beim Ausfall einer Firewall
- Umfang: 24 Seiten

### Kapitel 10: VPN einrichten und betreiben
- Datei: 10-vpn.md
- Lernziel: Der Leser kann einen Fernzugang und eine Standortkopplung einrichten und den Zugriff im Tunnel auf das Nötige begrenzen.
- Inhalte: Was ein VPN schützt und was nicht; WireGuard auf OpenBSD mit `wg(4)` und `ifconfig` (`wgkey`, `wgpeer`, `wgendpoint`, `wgaip`); IPsec mit IKEv2 und `iked`; pf-Regeln für den Tunnel; Schlüsselverwaltung, verlorene Geräte sperren; zweiter Faktor beim Fernzugang; geteilter Tunnel und DNS; WireGuard-Clients für Linux, Windows und macOS [PRÜFEN]
- Voraussetzungen: Kapitel 4, 5, 8, 9
- Übung: Einen Laptop per WireGuard mit dem Labor verbinden, nur SSH zu einer Maschine erlauben und mit nmap durch den Tunnel nachweisen, dass alles andere gesperrt ist
- Diagramme: 10-tunnel.svg zeigt, auf welcher Strecke Daten verschlüsselt sind und wo der Schutz endet; 10-vpn-arten.svg vergleicht Fernzugang und Standortkopplung
- Umfang: 22 Seiten

### Kapitel 11: WLAN absichern
- Datei: 11-wlan.md
- Lernziel: Der Leser kann ein WLAN mit getrenntem Gastnetz einrichten und veraltete Verfahren abschalten.
- Inhalte: WPA2, WPA3 mit SAE, geschützte Verwaltungsrahmen, gemeinsames Passwort oder Anmeldung je Person mit 802.1X (Hochschulen, eduroam) [PRÜFEN]; falscher Zugangspunkt und erzwungene Abmeldung, je mit Erkennung und Abwehr; OpenBSD als Client und Zugangspunkt, Grenzen durch Treiber, externer Zugangspunkt als Alternative; Gastnetz mit pf trennen
- Voraussetzungen: Kapitel 2, 4, 6, 8
- Übung: Ein eigenes Gast-WLAN aufbauen und aus diesem Netz mit nmap prüfen, dass LAN und Firewallverwaltung nicht erreichbar sind; dafür ist echte Funkhardware nötig
- Diagramme: 11-wlan-zonen.svg zeigt den Weg von zwei Funknetzen durch die Firewall, weil die Trennung nicht im Funk, sondern dahinter entsteht
- Umfang: 16 Seiten

### Kapitel 12: Firewalls auf Linux, Windows und macOS
- Datei: 12-host-firewalls.md
- Lernziel: Der Leser kann auf jedem System per Kommandozeile eingehenden Verkehr sperren und eine Ausnahme anlegen.
- Inhalte: Linux mit `nft`, `ufw` und `firewall-cmd`; Windows mit `New-NetFirewallRule` und `netsh advfirewall`; macOS mit `socketfilterfw` und `pfctl` [PRÜFEN]; Unterschiede zwischen pf auf OpenBSD, FreeBSD (Grundlage von OPNsense) und macOS; Vergleichstabelle gleicher Aufgaben
- Voraussetzungen: Kapitel 3, 7, 8
- Übung: Dieselbe Regel (nur SSH aus dem LAN) auf drei Systemen umsetzen und mit nmap vergleichen
- Diagramme: 12-netz-und-host.svg zeigt, welche Angriffe die Netzfirewall nicht sieht, etwa zwischen zwei Rechnern im selben LAN
- Umfang: 20 Seiten

### Kapitel 13: Große Netze absichern am Beispiel einer Hochschule
- Datei: 13-hochschulnetz.md
- Lernziel: Der Leser kann ein Netz mit vielen Nutzergruppen, Anwendungen und Datenarten in Zonen aufteilen, die Regeln auf mehrere Zuständige verteilen und die Trennung nachweisen.
- Inhalte:
  - Was anders ist: tausende Nutzer, private Geräte, selbstständige Institute, offene Forschung, alte Laborsysteme
  - Fallstudie: Angriff auf die Berliner Hochschule für Technik 2024, vom gestohlenen Studierendenkonto über VPN und Labore bis zu den zentralen Servern
  - Schutzbedarf von Daten und Anwendungen (Prüfungen, Personal, Forschung, Lehre) und daraus abgeleitete Zonen: Verwaltung, Studierende, Labore, Server, Datenbanken, Gebäudetechnik, Gäste und eduroam, Fernwartung
  - Technik auf OpenBSD: VLANs, ein pf-Anker je Institut, Tabellen je Nutzergruppe, CARP und pfsync für zwei Firewalls
  - Anwendungen veröffentlichen: vorgeschalteter Webproxy, getrennte Datenbankzone, Verwaltung nur über einen Sprungrechner
  - Zugriff nach Rolle statt nach Standort: VPN-Gruppen mit zweitem Faktor, 802.1X, Grundgedanke von Zero Trust
  - Große Datenmengen: Science DMZ mit eigenen Schutzregeln neben der Firewall
  - Betrieb: Ausnahmen mit Ablaufdatum, Zuständigkeiten, schrittweise Einführung (erst protokollieren, dann sperren), Grenzen von pf
- Voraussetzungen: Kapitel 1, 7, 8, 9, 10, 11, 12
- Übung: Fünf Zonen und zwei Institutsanker im Labor aufbauen, ein gestohlenes Studierendenkonto annehmen und mit nmap nachweisen, was von dort erreichbar ist; danach eine Firewall abschalten und prüfen, ob Verbindungen bestehen bleiben
- Diagramme: 13-campus-zonen.svg zeigt Zonen und erlaubte Wege, weil sie als Text nicht mehr überschaubar sind; 13-anker.svg zeigt, wer welchen Teil des Regelwerks pflegt; 13-angriffsweg.svg zeigt den Weg der Fallstudie und die Stellen, an denen eine Trennung ihn unterbricht
- Umfang: 34 Seiten

### Kapitel 14: Systeme härten
- Datei: 14-systeme-haerten.md
- Lernziel: Der Leser kann ein System nach einer Checkliste härten und die Verbesserung messen.
- Inhalte: Angriffsfläche, Updates, minimale Rechte, `doas` und `sudo`, Mehr-Faktor-Anmeldung, SSH-Konfiguration, Datensicherung und Rücksicherung, Prüfung mit Lynis, Besonderheiten je System [PRÜFEN]
- Voraussetzungen: Kapitel 3, 4, 12
- Übung: Lynis vor und nach der Härtung ausführen und die Unterschiede begründen
- Diagramme: 14-angriffsflaeche.svg vergleicht ein System vorher und nachher, weil der Effekt vieler kleiner Schritte sonst nicht sichtbar wird
- Umfang: 16 Seiten

### Kapitel 15: Überwachen und erkennen
- Datei: 15-ueberwachen.md
- Lernziel: Der Leser kann Protokolle zentral sammeln und eine Alarmregel anlegen, die nachweislich auslöst.
- Inhalte: Was sich zu protokollieren lohnt, `syslogd`, Ereignisanzeige, einheitliches Protokoll von macOS [PRÜFEN]; Angriffserkennung im Netz (Suricata, Zeek) und auf Hosts (Wazuh); Normalzustand, Fehlalarme, Zeitabgleich, Aufbewahrung
- Voraussetzungen: Kapitel 5, 6, 9, 14
- Übung: Eine Regel für Portscans einrichten, mit nmap auslösen und die Schwelle anpassen, bis der Alltagsverkehr keinen Alarm mehr erzeugt
- Diagramme: 15-protokollwege.svg zeigt den Weg vom Gerät zum Alarm; 15-sensorplatz.svg vergleicht Sensoren vor und hinter der Firewall
- Umfang: 24 Seiten

### Kapitel 16: Schwachstellen und Warnmeldungen
- Datei: 16-schwachstellen.md
- Lernziel: Der Leser kann eine Warnmeldung lesen und begründet entscheiden, ob er sofort, später oder nicht handelt.
- Inhalte: CVE, CVSS und seine Grenzen, OpenBSD-Errata, Warnungen des BSI, Herstellerhinweise, Schwachstellenscan mit Greenbone, Fehlalarme, Updateplan [PRÜFEN]
- Voraussetzungen: Kapitel 1, 6, 14
- Übung: Eine Labormaschine scannen, drei Funde von Hand bestätigen oder widerlegen und nach Risiko ordnen
- Diagramme: 16-entscheidung.svg führt von der Meldung zur Maßnahme, weil mehrere Bedingungen zusammenwirken
- Umfang: 16 Seiten

### Kapitel 17: Webanwendungen und OWASP
- Datei: 17-owasp.md
- Lernziel: Der Leser kann eine Webanwendung den zehn OWASP-Risiken zuordnen und je Risiko eine Gegenmaßnahme nennen.
- Inhalte: Was OWASP ist; alle zehn Kategorien der Top 10:2025 (A01 Broken Access Control, A02 Security Misconfiguration, A03 Software Supply Chain Failures, A04 Cryptographic Failures, A05 Injection, A06 Insecure Design, A07 Authentication Failures, A08 Software or Data Integrity Failures, A09 Security Logging and Alerting Failures, A10 Mishandling of Exceptional Conditions); Vorbeugung mit den Cheat Sheets; Testen mit dem Web Security Testing Guide 4.2; Anforderungen aus ASVS 5.0.0; ZAP
- Voraussetzungen: Kapitel 2, 4, 5, 15
- Übung: Die absichtlich verwundbare Anwendung OWASP Juice Shop als Podman-Container im Labor mit ZAP prüfen, zwei Funde einer Kategorie zuordnen und ihre Spuren im Protokoll suchen
- Diagramme: 17-anfrageweg.svg zeigt eine Webanfrage vom Browser bis zur Datenbank und wo jedes der zehn Risiken entsteht
- Umfang: 24 Seiten

### Kapitel 18: Angriffe im Labor simulieren
- Status: offen, nur Platzhalter mit Verweisen auf Prüfübungen; Begriffe dieses Kapitels fehlen deshalb im Glossar
- Datei: 18-angriffe-simulieren.md
- Lernziel: Der Leser kann einen Test planen, im Labor durchführen und belegen, ob Schutz und Erkennung wirken.
- Inhalte: Ablauf eines Penetrationstests, Umfang und Abbruchkriterien, MITRE ATT&CK als Landkarte; vier Szenarien mit je Angriff, Erkennung und Abwehr: Passwortraten gegen SSH, bekannte Schwachstelle auf einer Übungsmaschine (Metasploit), Bewegung zwischen Zonen, auffälliger ausgehender Verkehr; Testbericht
- Voraussetzungen: Kapitel 2, 6, 9, 14, 15, 16
- Übung: Passwortraten gegen ein Testkonto simulieren, den Alarm nachweisen, mit `overload` sperren und den Test wiederholen
- Diagramme: 18-angriffskette.svg ordnet jedem Angriffsschritt Erkennung und Abwehr zu, weil so Lücken sofort auffallen
- Umfang: 24 Seiten

### Kapitel 19: Reagieren und verbessern
- Datei: 19-reagieren.md
- Lernziel: Der Leser kann nach einem Vorfall in der richtigen Reihenfolge handeln und besitzt einen Jahresplan.
- Inhalte: Vorfall erkennen, eindämmen, Spuren sichern, wiederherstellen, auswerten; Meldepflichten [PRÜFEN]; Notfallkontakte; wiederkehrende Prüfungen
- Voraussetzungen: Kapitel 1, 9, 14, 15
- Übung: Einen Vorfall am Tisch durchspielen und daraus eine einseitige Notfallkarte erstellen
- Diagramme: 19-ablauf.svg zeigt Schritte und Zuständigkeiten nebeneinander, weil im Ernstfall beides zugleich gebraucht wird
- Umfang: 12 Seiten

### Kapitel 20: Glossar
- Datei: 20-glossar.md
- Lernziel: Der Leser kann jeden Begriff in einem Satz erklären und die Fundstelle im Buch finden.
- Inhalte: alle Begriffe aus Abschnitt 4 mit englischer Entsprechung, Erklärung und Kapitelverweis
- Voraussetzungen: keine
- Übung: Selbsttest mit zehn leicht verwechselbaren Begriffspaaren, etwa Schwachstelle und Bedrohung
- Diagramme: keine, weil eine Begriffsliste dadurch nicht klarer wird
- Umfang: 16 Seiten

**Geschätzter Gesamtumfang: 398 Seiten**, nur zur Information.

## 2. Abdeckung der Pflichtinhalte

| Pflichtinhalt | Kapitel |
|---|---|
| Wichtige Begriffe im Text | 1, 3, 4, 7 (Grundlagen), sonst bei erster Verwendung |
| Glossar | 20 |
| Werkzeuge: Analyse | 5, 6, 16 |
| Werkzeuge: Überwachung | 9, 15 |
| Werkzeuge: Angriffssimulation | 17, 18 |
| nmap | 6; Anwendung in 7 bis 13 und 15 |
| Firewall von außen prüfen | 8, 9, 12, 13 |
| OWASP | 17 |
| Firewall: Konzepte und Planung | 7, 13 |
| Firewall: Einrichtung | 8, 13 |
| Firewall: Betrieb | 9, 13 |
| Firewall: Kommandozeile | 8, 9, 13 (OpenBSD), 12 (Linux, Windows, macOS) |
| VPN | 10, 13 |
| WLAN | 11, 13 |
| Komplexe Netze (Hochschule) | 13 |
| Kommandozeile Linux, Windows, macOS | 3, 12, 14 |
| SVG-Diagramme | 1 bis 19 |

## 3. Getroffene Entscheidungen

1. **Umfang:** kein Seitenlimit. Kapitel 1 bis 9 entstehen zuerst, weil sie allein schon ein nutzbares Buch ergeben.
2. **Warnmeldungen (CVE, OpenBSD-Errata, BSI):** eigenes Kapitel 16.
3. **pf auf macOS:** nur im Vergleich, `socketfilterfw` steht im Vordergrund.
4. **Laborplattform:** Proxmox VE für virtuelle Maschinen, Podman für Container.
5. **Grenzen des Themas:** Kapitel 19 (Reagieren), VPN und WLAN gehören dazu. Cloud und Mobilgeräte bleiben außen vor.
6. **Reihenfolge:** erst Prozess, Recht und Labor (1 und 2), dann Technik (ab 3).
7. **Große Netze:** eigenes Kapitel 13 statt einer Erweiterung von Kapitel 12.
8. **Anrede:** du.

## 4. Glossarbegriffe

- **Kapitel 1:** Schutzziel (security objective), Vertraulichkeit (confidentiality), Integrität (integrity), Verfügbarkeit (availability), Authentizität (authenticity), Bedrohung (threat), Schwachstelle (vulnerability), Risiko (risk), Restrisiko (residual risk), Bedrohungsmodell (threat model), Gestaffelte Verteidigung (defense in depth)
- **Kapitel 2:** Penetrationstest-Erlaubnis (permission to test), Testumfang (scope), Isoliertes Labor (isolated lab), Virtuelle Maschine (virtual machine), Sicherungspunkt (snapshot), Hypervisor (hypervisor), Container (container)
- **Kapitel 3:** Port (port), Protokoll (protocol), TCP-Handshake (TCP handshake), UDP (UDP), Lauschender Dienst (listening service), Route (route), DNS (DNS), IPv6 (IPv6), Loopback (loopback)
- **Kapitel 4:** Symmetrische Verschlüsselung (symmetric encryption), Asymmetrische Verschlüsselung (asymmetric encryption), Hashfunktion (hash function), Salt (salt), Digitale Signatur (digital signature), Zertifikat (certificate), Zertifizierungsstelle (certificate authority), Vertrauenskette (chain of trust), TLS (TLS), SSH-Schlüssel (SSH key), Man-in-the-Middle-Angriff (man-in-the-middle attack)
- **Kapitel 5:** Paket (packet), Mitschnitt (packet capture), Mitschnittfilter (capture filter), Anzeigefilter (display filter), Promiscuous Mode (promiscuous mode), Metadaten (metadata)
- **Kapitel 6:** Hosterkennung (host discovery), Portscan (port scan), SYN-Scan (SYN scan), Versionserkennung (version detection), Betriebssystemerkennung (OS detection), Nmap Scripting Engine (NSE), Gefilterter Port (filtered port), Bestandsverzeichnis (asset inventory)
- **Kapitel 7:** Paketfilter (packet filter), Zustandsverfolgung (stateful inspection), Application-Layer-Firewall (application-layer firewall), Default Deny (default deny), Zone (zone), DMZ (demilitarized zone), Netzsegmentierung (network segmentation), NAT (network address translation), Portweiterleitung (port forwarding), Regelmatrix (rule matrix)
- **Kapitel 8:** Regelwerk (ruleset), Makro (macro), Tabelle (table), Zustandstabelle (state table), Antispoofing (antispoofing), Adressfälschung (spoofing), uRPF (unicast reverse path forwarding), Paketweiterleitung (IP forwarding)
- **Kapitel 9:** Anker (anchor), pflog (pflog), Verbindungsgrenze (connection limit), Rückfallplan (rollback plan), CARP (Common Address Redundancy Protocol), pfsync (pfsync)
- **Kapitel 10:** VPN (virtual private network), Tunnel (tunnel), WireGuard (WireGuard), IPsec (IPsec), IKEv2 (Internet Key Exchange), Fernzugang (remote access), Standortkopplung (site-to-site VPN), Geteilter Tunnel (split tunneling), Mehr-Faktor-Authentisierung (multi-factor authentication)
- **Kapitel 11:** Zugangspunkt (access point), WPA2 (WPA2), WPA3 (WPA3), SAE (Simultaneous Authentication of Equals), Geschützte Verwaltungsrahmen (protected management frames), 802.1X (802.1X), Falscher Zugangspunkt (evil twin), Gastnetz (guest network)
- **Kapitel 12:** Host-Firewall (host-based firewall), nftables (nftables), Profil (firewall profile), Laterale Bewegung (lateral movement)
- **Kapitel 13:** VLAN (virtual LAN), Schutzbedarf (protection requirement), Sprungrechner (jump host), Vorgeschalteter Webproxy (reverse proxy), Science DMZ (Science DMZ), Zero Trust (zero trust), Ausnahme mit Ablaufdatum (time-limited exception), Delegierte Regelpflege (delegated administration)
- **Kapitel 14:** Härtung (hardening), Angriffsfläche (attack surface), Minimale Rechte (least privilege), Rechteausweitung (privilege escalation), Rücksicherung (restore)
- **Kapitel 15:** Protokollierung (logging), Angriffserkennung (intrusion detection, IDS), Angriffsverhinderung (intrusion prevention, IPS), SIEM (SIEM), Signatur (detection signature), Normalzustand (baseline), Fehlalarm (false positive), Übersehener Angriff (false negative), Zeitabgleich (time synchronization)
- **Kapitel 16:** CVE (CVE), CVSS (CVSS), Warnmeldung (advisory), Errata (errata), Zero-Day-Lücke (zero-day), Schwachstellenscan (vulnerability scan), Updateplan (patch management)
- **Kapitel 17:** OWASP (OWASP), Zugriffskontrolle (access control), Injection (injection), Cross-Site-Scripting (cross-site scripting), Fehlkonfiguration (security misconfiguration), Software-Lieferkette (software supply chain), Unsicherer Entwurf (insecure design), Sitzung (session), ASVS (ASVS)
- **Kapitel 18:** Penetrationstest (penetration test), Exploit (exploit), Payload (payload), Passwortraten (password guessing), Angriffskette (kill chain), MITRE ATT&CK (MITRE ATT&CK), Datenabfluss (exfiltration)
- **Kapitel 19:** Sicherheitsvorfall (security incident), Eindämmung (containment), Beweissicherung (evidence preservation), Nachbereitung (lessons learned)

- **Ergänzt:** IT-Grundschutz (Kapitel 1), IS-Penetrationstest (Kapitel 2), IS-Webcheck und C5 (Kapitel 17). Die gepflegte Liste ist `tools/glossar.txt`.

## 5. Werkzeuge

Alle Versionen werden beim Schreiben des jeweiligen Kapitels geprüft.

| Werkzeug | Gruppe | Zweck | Systeme | Lizenz | Kapitel |
|---|---|---|---|---|---|
| nmap | Analyse | Hosts, Ports, Dienste finden | Linux, Windows, macOS, OpenBSD | NPSL | 6 |
| tcpdump | Analyse | Mitschnitt auf der Kommandozeile | Linux, macOS, OpenBSD | BSD | 5 |
| Wireshark, tshark | Analyse | Mitschnitte auswerten | Linux, Windows, macOS | GPL | 5 |
| Lynis | Analyse | Systemhärtung prüfen | Linux, macOS, OpenBSD [PRÜFEN] | GPL | 14 |
| Greenbone Community Edition | Analyse | Schwachstellen suchen | Linux [PRÜFEN] | [PRÜFEN] | 16 |
| OpenSSL | Analyse | Zertifikate und TLS prüfen | alle vier; auf OpenBSD LibreSSL [PRÜFEN] | [PRÜFEN] | 4 |
| pflog, pflogd | Überwachung | Entscheidungen von pf aufzeichnen | OpenBSD | [PRÜFEN] | 9 |
| syslogd | Überwachung | Protokolle sammeln | OpenBSD; Linux mit Varianten [PRÜFEN] | [PRÜFEN] | 15 |
| Suricata | Überwachung | Angriffe im Netzverkehr erkennen | [PRÜFEN] | [PRÜFEN] | 15 |
| Zeek | Überwachung | Netzverkehr als Ereignisse protokollieren | [PRÜFEN] | BSD | 15 |
| Wazuh | Überwachung | Hosts überwachen, Alarme auswerten | Agenten: Linux, Windows, macOS [PRÜFEN] | GPLv2 [PRÜFEN] | 15 |
| ZAP | Angriffssimulation | Webanwendungen testen | Linux, Windows, macOS [PRÜFEN] | Apache 2.0 [PRÜFEN] | 17 |
| OWASP Juice Shop | Angriffssimulation | Verwundbare Übungsanwendung | [PRÜFEN] | [PRÜFEN] | 17 |
| Metasploit Framework | Angriffssimulation | Bekannte Schwachstellen im Labor nachstellen | [PRÜFEN] | BSD [PRÜFEN] | 18 |
| Hydra | Angriffssimulation | Passwortraten gegen Testkonten | [PRÜFEN] | [PRÜFEN] | 18 |
| pf, pfctl | Firewall | Paketfilter, Hauptbeispiel | OpenBSD; abweichend FreeBSD, macOS | [PRÜFEN] | 8, 9 |
| nft, ufw, firewall-cmd | Firewall | Paketfilter steuern | Linux | [PRÜFEN] | 12 |
| New-NetFirewallRule, netsh advfirewall | Firewall | Windows-Firewall steuern | Windows | Teil von Windows | 12 |
| socketfilterfw | Firewall | Application Firewall steuern | macOS | Teil von macOS | 12 |
| wg, ifconfig | VPN | WireGuard-Tunnel | OpenBSD; Clients für Linux, Windows, macOS [PRÜFEN] | [PRÜFEN] | 10 |
| iked, ikectl | VPN | IPsec mit IKEv2 | OpenBSD | [PRÜFEN] | 10 |
| Proxmox VE | Labor | Virtuelle Maschinen und Labornetze | eigener Server (x86-64; Arm nur auf ausgewählter Serverhardware) | [PRÜFEN] | 2 |
| Podman | Labor | Verwundbare Übungsanwendungen als Container | Linux | [PRÜFEN] | 2, 17 |

## 6. Zusätzliche Quellen für Kapitel 13

- Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, 29. April 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf>
- BSI IT-Grundschutz-Kompendium, Bausteine NET.1.1 (Netzarchitektur und -design) und NET.3.2 (Firewall) (Edition 2023)
- NIST SP 800-207: Zero Trust Architecture, August 2020, <https://csrc.nist.gov/pubs/sp/800/207/final>
- Dart u. a.: The Science DMZ. A Network Design Pattern for Data-Intensive Science, <https://escholarship.org/uc/item/9h875207>
- OpenBSD PF User's Guide: Anker <https://www.openbsd.org/faq/pf/anchors.html>, CARP und pfsync <https://www.openbsd.org/faq/pf/carp.html>
