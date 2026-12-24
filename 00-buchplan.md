# Buchplan: IT-Sicherheit für das eigene Netz

Stand: 22. Dezember 2026. Bezugssysteme: OpenBSD 8.0 (Hauptbeispiel), Linux, Windows, macOS. Labor: Proxmox VE und Podman. `[PRÜFEN]` heißt: Syntax, Version, Lizenz oder Rechtslage habe ich nicht an einer Quelle geprüft.

Der Weg durch das Buch: erst verstehen (1–5), dann sehen (6–7), dann schützen (8–15), dann überwachen, testen und reagieren (16–20).

## 1. Kapitelplan

### Kapitel 1: Sicherheit als Prozess
- Datei: chapters/01-sicherheit-als-prozess/content/01-sicherheit-als-prozess.md
- Lernziel: Der Leser kann für sein Netz die fünf größten Risiken benennen, bewerten und nach Dringlichkeit ordnen.
- Inhalte: Schutzziele, Schutzbedarf, Schutzklassen nach DIN 66399, Grundschutz++, Bedrohung, Schwachstelle, Risiko, Angreifertypen, Bedrohungsmodell, gestaffelte Verteidigung, Abwägung von Nutzen und Aufwand
- Voraussetzungen: keine
- Übung: Risikoliste für das eigene Netz mit Eintrittswahrscheinlichkeit, Schaden und Maßnahme erstellen
- Diagramme: kreislauf.svg zeigt Planen, Schützen, Erkennen, Reagieren als Kreis, weil Text die Wiederholung leicht als einmalige Abfolge erscheinen lässt
- Umfang: 14 Seiten

### Kapitel 2: Recht, Erlaubnis und Labor
- Datei: chapters/02-recht-und-labor/content/02-recht-und-labor.md
- Lernziel: Der Leser kann entscheiden, ob ein Test erlaubt ist, und besitzt ein abgeschottetes Labor.
- Inhalte: §§ 202a, 202b und 202c StGB, schriftliche Erlaubnis und ihr Mindestinhalt, Hochschulnetze und Providerregeln, Datenschutz bei Mitschnitten [PRÜFEN]; virtuelle Maschinen auf Proxmox VE 9.3 (OpenBSD, Linux, Windows), getrennte Netze und Sicherungspunkte; Container mit Podman in einer eigenen Linux-Maschine, weil Container den Kernel ihres Hosts mitbenutzen und schwächer trennen als virtuelle Maschinen; macOS und WLAN nur mit echter Hardware
- Voraussetzungen: Kapitel 1
- Übung: Labor mit drei Netzen nach Anleitung aufbauen, mit `ping` nachweisen, dass das Produktivnetz nicht erreichbar ist, und eine Testerlaubnis als Vorlage ausfüllen
- Diagramme: labornetz.svg zeigt Maschinen, Netze und die Grenze zum Produktivnetz, weil alle späteren Übungen darauf verweisen; vm-und-container.svg vergleicht die Trennung bei beiden Techniken
- Umfang: 18 Seiten

### Kapitel 3: Datenschutz und IT-Sicherheit
- Datei: chapters/03-datenschutz/content/03-datenschutz.md
- Lernziel: Der Leser kann für ein System das Verzeichnis ausfüllen, entscheiden, ob eine Datenschutz-Folgenabschätzung nötig ist, die Risiken eines Projekts für Organisation und Menschen gemeinsam analysieren und mit dem Standard-Datenschutzmodell prüfbare Maßnahmen ableiten.
- Inhalte: Unterschied von IT-Sicherheit und Datenschutz, sieben Gewährleistungsziele, DSGVO, BDSG und Landesrecht, Rollen, Datenschutzkonferenz (DSK), Pseudonymisierung und Anonymisierung, besondere Kategorien und Straftaten (Art. 9 und 10), Verzeichnis, technische und organisatorische Maßnahmen mit Berechtigungskonzept, Verschlüsselung und Voreinstellungen, Auftragsverarbeitung, Löschkonzept mit Aufbewahrungsfristen, Rechte der Betroffenen, Schwellwertanalyse und Folgenabschätzung (DSFA), gemeinsame Risikoanalyse von Datenschutz und IT-Sicherheit, Arbeiten mit dem Standard-Datenschutzmodell (SDM) Schritt für Schritt
- Voraussetzungen: Kapitel 1, 2
- Übung: Für ein eigenes System Verzeichniseintrag, Schwellwertanalyse und eine kleine gemeinsame Risikoanalyse schreiben
- Diagramme: zwei-blickwinkel.svg zeigt, was beide Gebiete gemeinsam haben und was nicht; dsfa.svg führt durch die Schwellwertanalyse; gemeinsame-analyse.svg zeigt, was gemeinsam geschieht und was getrennt bleibt
- Umfang: 28 Seiten

### Kapitel 4: Netzwerk und Kommandozeile
- Datei: chapters/04-netzwerk-und-kommandozeile/content/04-netzwerk-und-kommandozeile.md
- Lernziel: Der Leser kann auf jedem der vier Systeme Adressen, Routen, offene Ports und zugehörige Prozesse anzeigen.
- Inhalte: Schichtenmodell, TCP, UDP, Ports, IPv4 und IPv6; Shell und PowerShell; Befehle im Vergleich: `ip`, `ss` (Linux), `Get-NetTCPConnection` (Windows), `ifconfig`, `lsof` (macOS), `ifconfig`, `netstat`, `fstat` (OpenBSD) [PRÜFEN]
- Voraussetzungen: Kapitel 2
- Übung: Alle lauschenden Dienste des eigenen Rechners und einer Labormaschine auflisten und jeden Dienst als nötig oder unnötig einstufen
- Diagramme: schichten.svg ordnet Protokolle und Werkzeuge den Schichten zu; tcp-handshake.svg zeigt den Verbindungsaufbau, weil spätere Kapitel auf dieser Abfolge aufbauen
- Umfang: 20 Seiten

### Kapitel 5: Kryptografie verstehen und anwenden
- Datei: chapters/05-kryptografie/content/05-kryptografie.md
- Lernziel: Der Leser kann ein TLS-Zertifikat prüfen und einen SSH-Zugang auf Schlüssel umstellen.
- Inhalte: symmetrische und asymmetrische Verfahren, Hash, Signatur, Zertifikat und Vertrauenskette, TLS, Client-Zertifikate mit eigener Zertifizierungsstelle, SSH, GPG, YubiKey und FIDO2, Passwortspeicherung, Grenzen der Kryptografie
- Voraussetzungen: Kapitel 2, 4
- Übung: SSH-Schlüssel erzeugen, Passwortanmeldung im Labor abschalten und beides durch Anmeldeversuche nachweisen
- Diagramme: vertrauenskette.svg zeigt den Weg vom Serverzertifikat zur Wurzel; tls-ablauf.svg zeigt, ab wann Daten verschlüsselt sind
- Umfang: 16 Seiten

### Kapitel 6: Netzverkehr analysieren
- Datei: chapters/06-netzverkehr-analysieren/content/06-netzverkehr-analysieren.md
- Lernziel: Der Leser kann eine Verbindung mitschneiden und erklären, warum sie gelingt oder scheitert.
- Inhalte: `tcpdump`, Wireshark, `tshark`, Mitschnitt- und Anzeigefilter, DNS, TCP und TLS im Mitschnitt, sparsamer Umgang mit personenbezogenen Daten
- Voraussetzungen: Kapitel 2, 4, 5
- Übung: Einen HTTP- und einen HTTPS-Abruf im Labor mitschneiden und vergleichen, welche Inhalte sichtbar sind
- Diagramme: messpunkte.svg zeigt, an welcher Stelle im Netz welcher Verkehr sichtbar ist, weil ein falscher Messpunkt der häufigste Denkfehler ist
- Umfang: 16 Seiten

### Kapitel 7: Das eigene Netz mit nmap prüfen
- Datei: chapters/07-nmap/content/07-nmap.md
- Lernziel: Der Leser kann ein Bestandsverzeichnis seines Netzes erstellen und jeden Portzustand deuten.
- Inhalte: Hosterkennung (`-sn`, `-Pn`), Scanarten (`-sS`, `-sT`, `-sU`), Portauswahl (`-p`), Versionen (`-sV`), Betriebssystem (`-O`), Nmap Scripting Engine (`-sC`, `--script`), Begründung (`--reason`), Ausgabe (`-oA`); Zustände offen, geschlossen, gefiltert; Erkennung von Scans
- Voraussetzungen: Kapitel 2, 4, 6
- Übung: Das Labor scannen, den Scan gleichzeitig mit `tcpdump` mitschneiden und die Spuren im Mitschnitt markieren
- Diagramme: portzustaende.svg stellt Anfrage und Antwort je Zustand gegenüber, weil sich die Zustände nur durch die Antwort unterscheiden
- Umfang: 22 Seiten

### Kapitel 8: Firewalls verstehen und planen
- Datei: chapters/08-firewalls-planen/content/08-firewalls-planen.md
- Lernziel: Der Leser kann für ein Netz mit drei Zonen eine Regelmatrix erstellen und jede Regel begründen.
- Inhalte: Paketfilter, Zustandsverfolgung, Application-Layer-Firewall, Default Deny, Zonen und DMZ, ein- und ausgehender Verkehr, NAT ist kein Schutzkonzept, IPv6, Regelmatrix, Dokumentation
- Voraussetzungen: Kapitel 1, 4, 7
- Übung: Regelmatrix für LAN, Gastnetz und DMZ erstellen und für jede Zelle den erwarteten nmap-Zustand eintragen
- Diagramme: zonen.svg zeigt Zonen und erlaubte Richtungen, weil die Matrix die Wege nicht sichtbar macht; zustandstabelle.svg zeigt, warum Antwortpakete keine eigene Regel brauchen
- Umfang: 18 Seiten

### Kapitel 9: pf auf OpenBSD einrichten
- Datei: chapters/09-pf-einrichten/content/09-pf-einrichten.md
- Lernziel: Der Leser kann eine Regelmatrix als `pf.conf` umsetzen, ohne sich auszusperren.
- Inhalte: Aufbau von `pf.conf`, Makros, Listen, Tabellen; letzte passende Regel gilt, Ausnahme `quick`; `block all`; impliziter Zustand; NAT und Weiterleitung; `antispoof`, `urpf-failed`; Router mit `net.inet.ip.forwarding=1`, `dhcpd` und `unbound`; prüfen mit `pfctl -nf`, laden mit `pfctl -f`, anzeigen mit `pfctl -sr`
- Voraussetzungen: Kapitel 2, 7, 8
- Übung: Die Matrix aus Kapitel 8 als Regelwerk umsetzen und mit nmap aus jeder Zone gegen die erwarteten Zustände prüfen
- Diagramme: regelauswertung.svg führt ein Paket durch das Regelwerk, mit und ohne `quick`; router.svg zeigt Schnittstellen, Netze und Dienste des Routers
- Umfang: 26 Seiten

### Kapitel 10: pf betreiben
- Datei: chapters/10-pf-betreiben/content/10-pf-betreiben.md
- Lernziel: Der Leser kann Regeln im laufenden Betrieb ändern, Fehler finden und den alten Stand wiederherstellen.
- Inhalte: Protokollierung mit `log`, `pflog0` und `/var/log/pflog`; Zustände und Zähler (`pfctl -ss`, `-si`); Anker; Tabellen zur Laufzeit; Verbindungsgrenzen mit `max-src-conn-rate` und `overload`; `authpf`; Versionsverwaltung, Rückfallplan, regelmäßige Regelprüfung; Ausfallsicherheit mit CARP und pfsync im Überblick
- Voraussetzungen: Kapitel 6, 7, 9
- Übung: Drei vorbereitete Fehler im Regelwerk anhand von pflog finden, beheben und mit nmap nachprüfen
- Diagramme: fehlersuche.svg führt als Entscheidungsbaum vom Symptom zur Ursache; carp.svg zeigt die Übernahme beim Ausfall einer Firewall
- Umfang: 24 Seiten

### Kapitel 11: VPN einrichten und betreiben
- Datei: chapters/11-vpn/content/11-vpn.md
- Lernziel: Der Leser kann einen Fernzugang und eine Standortkopplung einrichten und den Zugriff im Tunnel auf das Nötige begrenzen.
- Inhalte: Was ein VPN schützt und was nicht; WireGuard auf OpenBSD mit `wg(4)` und `ifconfig` (`wgkey`, `wgpeer`, `wgendpoint`, `wgaip`); IPsec mit IKEv2 und `iked`; pf-Regeln für den Tunnel; Schlüsselverwaltung, verlorene Geräte sperren; zweiter Faktor beim Fernzugang; geteilter Tunnel und DNS; WireGuard-Clients für Linux, Windows und macOS [PRÜFEN]
- Voraussetzungen: Kapitel 5, 6, 9, 10
- Übung: Einen Laptop per WireGuard mit dem Labor verbinden, nur SSH zu einer Maschine erlauben und mit nmap durch den Tunnel nachweisen, dass alles andere gesperrt ist
- Diagramme: tunnel.svg zeigt, auf welcher Strecke Daten verschlüsselt sind und wo der Schutz endet; vpn-arten.svg vergleicht Fernzugang und Standortkopplung
- Umfang: 22 Seiten

### Kapitel 12: WLAN absichern
- Datei: chapters/12-wlan/content/12-wlan.md
- Lernziel: Der Leser kann ein WLAN mit getrenntem Gastnetz einrichten und veraltete Verfahren abschalten.
- Inhalte: WPA2, WPA3 mit SAE, geschützte Verwaltungsrahmen, gemeinsames Passwort oder Anmeldung je Person mit 802.1X (Hochschulen, eduroam) [PRÜFEN]; falscher Zugangspunkt und erzwungene Abmeldung, je mit Erkennung und Abwehr; OpenBSD als Client und Zugangspunkt, Grenzen durch Treiber, externer Zugangspunkt als Alternative; Gastnetz mit pf trennen
- Voraussetzungen: Kapitel 2, 5, 7, 9
- Übung: Ein eigenes Gast-WLAN aufbauen und aus diesem Netz mit nmap prüfen, dass LAN und Firewallverwaltung nicht erreichbar sind; dafür ist echte Funkhardware nötig
- Diagramme: wlan-zonen.svg zeigt den Weg von zwei Funknetzen durch die Firewall, weil die Trennung nicht im Funk, sondern dahinter entsteht
- Umfang: 16 Seiten

### Kapitel 13: Firewalls auf Linux, Windows und macOS
- Datei: chapters/13-host-firewalls/content/13-host-firewalls.md
- Lernziel: Der Leser kann auf jedem System per Kommandozeile eingehenden Verkehr sperren und eine Ausnahme anlegen.
- Inhalte: Linux mit `nft`, `ufw` und `firewall-cmd`; Windows mit `New-NetFirewallRule` und `netsh advfirewall`; macOS mit `socketfilterfw` und `pfctl` [PRÜFEN]; Unterschiede zwischen pf auf OpenBSD, FreeBSD (Grundlage von OPNsense) und macOS; Vergleichstabelle gleicher Aufgaben
- Voraussetzungen: Kapitel 4, 8, 9
- Übung: Eine Regel (nur SSH aus dem LAN) auf Linux umsetzen und mit nmap messen, dann die Firewall des eigenen Rechners prüfen
- Diagramme: netz-und-host.svg zeigt, welche Angriffe die Netzfirewall nicht sieht, etwa zwischen zwei Rechnern im selben LAN
- Umfang: 20 Seiten

### Kapitel 14: Große Netze absichern am Beispiel einer Hochschule
- Datei: chapters/14-hochschulnetz/content/14-hochschulnetz.md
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
- Voraussetzungen: Kapitel 1, 8, 9, 10, 11, 12, 13
- Übung: Fünf Zonen und zwei Institutsanker im Labor aufbauen, ein gestohlenes Studierendenkonto annehmen und mit nmap nachweisen, was von dort erreichbar ist; danach eine Firewall abschalten und prüfen, ob Verbindungen bestehen bleiben
- Diagramme: campus-zonen.svg zeigt Zonen und erlaubte Wege, weil sie als Text nicht mehr überschaubar sind; anker.svg zeigt, wer welchen Teil des Regelwerks pflegt; angriffsweg.svg zeigt den Weg der Fallstudie und die Stellen, an denen eine Trennung ihn unterbricht
- Umfang: 34 Seiten

### Kapitel 15: Systeme härten
- Datei: chapters/15-systeme-haerten/content/15-systeme-haerten.md
- Lernziel: Der Leser kann ein System nach einer Checkliste härten und die Verbesserung messen.
- Inhalte: Angriffsfläche, Updates, minimale Rechte, `doas` und `sudo`, Mehr-Faktor-Anmeldung, SSH-Konfiguration, Konten bei Domain- und Mailanbietern, Prüfung mit Lynis, Windows-Arbeitsplätze (Rechte, Virenschutz, BitLocker, LAPS), Besonderheiten je System [PRÜFEN]
- Voraussetzungen: Kapitel 4, 5, 13
- Übung: Lynis vor und nach der Härtung ausführen und die Unterschiede begründen
- Diagramme: angriffsflaeche.svg vergleicht ein System vorher und nachher, weil der Effekt vieler kleiner Schritte sonst nicht sichtbar wird
- Umfang: 16 Seiten

### Kapitel 16: Datensicherung und Rücksicherung
- Datei: chapters/16-datensicherung/content/16-datensicherung.md
- Lernziel: Der Leser kann eine Datensicherung bauen, die ein Einbrecher auf dem Server nicht löschen kann, und die Rücksicherung beweisen.
- Inhalte: 3-2-1-0, holen statt bringen, Konto mit nur lesendem Befehl (`rrsync`), Versionen mit `restic`, zweite Kopie mit `rest-server` (nur Hinzufügen), Rücksicherung in drei Stufen, Datenbanken, ganze Maschinen mit `vzdump`
- Voraussetzungen: Kapitel 2, 5, 9, 15
- Übung: Sicherung zwischen `web`, `tresor` und `fern` aufbauen, Daten zerstören, wiederherstellen und das Löschen der zweiten Kopie vergeblich versuchen
- Diagramme: sicherungsweg.svg zeigt, wer sich bei wem anmeldet und welche Wege es nicht gibt
- Umfang: 14 Seiten

### Kapitel 17: Zentrale Anmeldung und Administratorkonten
- Datei: chapters/17-zentrale-anmeldung/content/17-zentrale-anmeldung.md
- Lernziel: Der Leser kann Konten zentral verwalten und Administratorkonten so aufteilen, dass ein übernommener Arbeitsplatz nicht das ganze Netz öffnet.
- Inhalte: Verzeichnisdienst, LDAP, Kerberos, Active Directory, Entra ID; Ebenenmodell; Domäne mit Samba, Beitritt mit eigenem Konto, Anmeldung nach Gruppen; SSH-Schlüssel als Lücke; Notfallkonto, Sicherung der Domäne, Alarme; Proxmox mit persönlichen Konten
- Voraussetzungen: Kapitel 2, 5, 15, 16
- Übung: Domäne mit zwei Rechnern aufbauen, falsche Anmeldungen nachweislich ablehnen, ein Konto trotz SSH-Schlüssel wirksam sperren, den Ausfall überstehen
- Diagramme: ebenen.svg zeigt, welches Konto sich auf welcher Ebene anmelden darf
- Umfang: 14 Seiten

### Kapitel 18: Überwachen und erkennen
- Datei: chapters/18-ueberwachen/content/18-ueberwachen.md
- Lernziel: Der Leser kann Protokolle zentral sammeln und eine Alarmregel anlegen, die nachweislich auslöst.
- Inhalte: Was sich zu protokollieren lohnt, `syslogd`, Ereignisanzeige, einheitliches Protokoll von macOS [PRÜFEN]; Angriffserkennung im Netz (Suricata, Zeek) und auf Hosts (Wazuh); Normalzustand, Fehlalarme, Zeitabgleich, Aufbewahrung
- Voraussetzungen: Kapitel 6, 7, 10, 15
- Übung: Eine Regel für Portscans einrichten, mit nmap auslösen und die Schwelle anpassen, bis der Alltagsverkehr keinen Alarm mehr erzeugt
- Diagramme: protokollwege.svg zeigt den Weg vom Gerät zum Alarm; sensorplatz.svg vergleicht Sensoren vor und hinter der Firewall
- Umfang: 24 Seiten

### Kapitel 19: Schwachstellen und Warnmeldungen
- Datei: chapters/19-schwachstellen/content/19-schwachstellen.md
- Lernziel: Der Leser kann eine Warnmeldung lesen und begründet entscheiden, ob er sofort, später oder nicht handelt.
- Inhalte: CVE, CVSS und seine Grenzen, OpenBSD-Errata, Warnungen des BSI, Herstellerhinweise, Nachrichtenquellen, Datenbanken für Schwachstellen und Vorfälle, Schwachstellenscan mit Greenbone, Fehlalarme, Updateplan [PRÜFEN]
- Voraussetzungen: Kapitel 1, 7, 15
- Übung: Eine Labormaschine scannen, drei Funde von Hand bestätigen oder widerlegen und nach Risiko ordnen
- Diagramme: entscheidung.svg führt von der Meldung zur Maßnahme, weil mehrere Bedingungen zusammenwirken
- Umfang: 16 Seiten

### Kapitel 20: Webanwendungen und OWASP
- Datei: chapters/20-owasp/content/20-owasp.md
- Lernziel: Der Leser kann eine Webanwendung den zehn OWASP-Risiken zuordnen und je Risiko eine Gegenmaßnahme nennen.
- Inhalte: Was OWASP ist; alle zehn Kategorien der Top 10:2025 (A01 Broken Access Control, A02 Security Misconfiguration, A03 Software Supply Chain Failures, A04 Cryptographic Failures, A05 Injection, A06 Insecure Design, A07 Authentication Failures, A08 Software or Data Integrity Failures, A09 Security Logging and Alerting Failures, A10 Mishandling of Exceptional Conditions); Vorbeugung mit den Cheat Sheets; Testen mit dem Web Security Testing Guide 4.2; Anforderungen aus ASVS 5.0.0; ZAP
- Voraussetzungen: Kapitel 2, 5, 6, 18
- Übung: Die absichtlich verwundbare Anwendung OWASP Juice Shop als Podman-Container im Labor mit ZAP prüfen, zwei Funde einer Kategorie zuordnen und ihre Spuren im Protokoll suchen
- Diagramme: anfrageweg.svg zeigt eine Webanfrage vom Browser bis zur Datenbank und wo jedes der zehn Risiken entsteht
- Umfang: 24 Seiten

### Kapitel 21: Angriffe im Labor simulieren
- Status: geschrieben ohne Anleitungen zum Eindringen
- Datei: chapters/21-angriffe-simulieren/content/21-angriffe-simulieren.md
- Lernziel: Der Leser kann einen Test planen, seine Grenzen festlegen und belegen, ob Schutz und Erkennung wirken.
- Inhalte: Penetrationstest und Angriffssimulation, Testplan, Umfang und Abbruchkriterien, MITRE ATT&CK als Landkarte; vier Szenarien mit Erkennung, Abwehr und Nachweis: Passwortraten, bekannte Schwachstelle, Bewegung zwischen Zonen, Datenabfluss; Testbericht
- Voraussetzungen: Kapitel 2, 7, 10, 15, 18, 19
- Übung: Prüfen, ob ein Verbindungsversuch aus der DMZ ins LAN gesperrt und gemeldet wird, das erste fehlende Glied beheben und nachprüfen
- Diagramme: angriffskette.svg ordnet jedem Angriffsschritt Erkennung und Abwehr zu, weil so Lücken sofort auffallen
- Umfang: 24 Seiten

### Kapitel 22: Reagieren und verbessern
- Datei: chapters/22-reagieren/content/22-reagieren.md
- Lernziel: Der Leser kann nach einem Vorfall in der richtigen Reihenfolge handeln und besitzt einen Jahresplan.
- Inhalte: Vorfall erkennen, eindämmen, Spuren sichern, wiederherstellen, auswerten; Meldepflichten [PRÜFEN]; NIS-2 (§§ 30 und 38 BSIG); Notfallkontakte; Notbetrieb; Einstieg in ein gewachsenes Netz; wiederkehrende Prüfungen
- Voraussetzungen: Kapitel 1, 10, 15, 18
- Übung: Einen Vorfall am Tisch durchspielen und daraus eine einseitige Notfallkarte erstellen
- Diagramme: ablauf.svg zeigt Schritte und Zuständigkeiten nebeneinander, weil im Ernstfall beides zugleich gebraucht wird
- Umfang: 12 Seiten

### Kapitel 23: Glossar
- Datei: chapters/23-glossar/content/23-glossar.md
- Lernziel: Der Leser kann jeden Begriff in einem Satz erklären und die Fundstelle im Buch finden.
- Inhalte: alle Begriffe aus Abschnitt 4 mit englischer Entsprechung, Erklärung und Kapitelverweis
- Voraussetzungen: keine
- Übung: Selbsttest mit zehn leicht verwechselbaren Begriffspaaren, etwa Schwachstelle und Bedrohung
- Diagramme: keine, weil eine Begriffsliste dadurch nicht klarer wird
- Umfang: 16 Seiten

**Geschätzter Gesamtumfang: 420 Seiten**, nur zur Information.

## 2. Abdeckung der Pflichtinhalte

| Pflichtinhalt | Kapitel |
|---|---|
| Wichtige Begriffe im Text | 1, 4, 5, 8 (Grundlagen), sonst bei erster Verwendung |
| Glossar | 23 |
| Werkzeuge: Analyse | 6, 7, 19 |
| Werkzeuge: Überwachung | 10, 18 |
| Werkzeuge: Angriffssimulation | 20 |
| nmap | 7; Anwendung in 8 bis 14 und 18 |
| Firewall von außen prüfen | 9, 10, 13, 14 |
| OWASP | 20 |
| Schutzziele, Schutzbedarf, Schutzklassen | 1, 14 |
| Grundschutz++ | 1 |
| Datenschutz: DSGVO, BDSG, DSK, DSFA | 3; Meldepflichten in 22 |
| TLS-Client-Zertifikate, GPG, YubiKey | 5 |
| Firewall: Konzepte und Planung | 8, 14 |
| Firewall: Einrichtung | 9, 14 |
| Firewall: Betrieb | 10, 14 |
| Firewall: Kommandozeile | 9, 10, 14 (OpenBSD), 13 (Linux, Windows, macOS) |
| Datensicherung | 16 |
| Zentrale Anmeldung | 17 |
| VPN | 11, 14 |
| WLAN | 12, 14 |
| Komplexe Netze (Hochschule) | 14 |
| Kommandozeile Linux, Windows, macOS | 4, 13, 15 |
| SVG-Diagramme | 1 bis 22 |

## 3. Getroffene Entscheidungen

1. **Umfang:** kein Seitenlimit. Kapitel 1 bis 10 entstehen zuerst, weil sie allein schon ein nutzbares Buch ergeben.
2. **Warnmeldungen (CVE, OpenBSD-Errata, BSI):** eigenes Kapitel 19.
3. **pf auf macOS:** nur im Vergleich, `socketfilterfw` steht im Vordergrund.
4. **Laborplattform:** Proxmox VE für virtuelle Maschinen, Podman für Container.
5. **Grenzen des Themas:** Kapitel 22 (Reagieren), VPN und WLAN gehören dazu. Cloud und Mobilgeräte bleiben außen vor.
6. **Reihenfolge:** erst Prozess, Recht und Labor (1 bis 3), dann Technik (ab 4).
7. **Große Netze:** eigenes Kapitel 14 statt einer Erweiterung von Kapitel 13.
8. **Anrede:** du.
9. **Grundschutz:** Grundschutz++ ist die Hauptfassung, das alte Kompendium wird nur noch eingeordnet.
10. **Datenschutz:** eigenes Kapitel 3 nach Recht und Labor, vor der Technik.

## 4. Glossarbegriffe

- **Kapitel 1:** Schutzziel (security objective), Vertraulichkeit (confidentiality), Integrität (integrity), Verfügbarkeit (availability), Authentizität (authenticity), Bedrohung (threat), Schwachstelle (vulnerability), Risiko (risk), Restrisiko (residual risk), Bedrohungsmodell (threat model), Gestaffelte Verteidigung (defense in depth)
- **Kapitel 2:** Penetrationstest-Erlaubnis (permission to test), Testumfang (scope), Isoliertes Labor (isolated lab), Virtuelle Maschine (virtual machine), Sicherungspunkt (snapshot), Hypervisor (hypervisor), Container (container)
- **Kapitel 3:** siehe `chapters/23-glossar/scripts/glossary.txt`
- **Kapitel 4:** Port (port), Protokoll (protocol), TCP-Handshake (TCP handshake), UDP (UDP), Lauschender Dienst (listening service), Route (route), DNS (DNS), IPv6 (IPv6), Loopback (loopback)
- **Kapitel 5:** Symmetrische Verschlüsselung (symmetric encryption), Asymmetrische Verschlüsselung (asymmetric encryption), Hashfunktion (hash function), Salt (salt), Digitale Signatur (digital signature), Zertifikat (certificate), Zertifizierungsstelle (certificate authority), Vertrauenskette (chain of trust), TLS (TLS), SSH-Schlüssel (SSH key), Man-in-the-Middle-Angriff (man-in-the-middle attack)
- **Kapitel 6:** Paket (packet), Mitschnitt (packet capture), Mitschnittfilter (capture filter), Anzeigefilter (display filter), Promiscuous Mode (promiscuous mode), Metadaten (metadata)
- **Kapitel 7:** Hosterkennung (host discovery), Portscan (port scan), SYN-Scan (SYN scan), Versionserkennung (version detection), Betriebssystemerkennung (OS detection), Nmap Scripting Engine (NSE), Gefilterter Port (filtered port), Bestandsverzeichnis (asset inventory)
- **Kapitel 8:** Paketfilter (packet filter), Zustandsverfolgung (stateful inspection), Application-Layer-Firewall (application-layer firewall), Default Deny (default deny), Zone (zone), DMZ (demilitarized zone), Netzsegmentierung (network segmentation), NAT (network address translation), Portweiterleitung (port forwarding), Regelmatrix (rule matrix)
- **Kapitel 9:** Regelwerk (ruleset), Makro (macro), Tabelle (table), Zustandstabelle (state table), Antispoofing (antispoofing), Adressfälschung (spoofing), uRPF (unicast reverse path forwarding), Paketweiterleitung (IP forwarding)
- **Kapitel 10:** Anker (anchor), pflog (pflog), Verbindungsgrenze (connection limit), Rückfallplan (rollback plan), CARP (Common Address Redundancy Protocol), pfsync (pfsync)
- **Kapitel 11:** VPN (virtual private network), Tunnel (tunnel), WireGuard (WireGuard), IPsec (IPsec), IKEv2 (Internet Key Exchange), Fernzugang (remote access), Standortkopplung (site-to-site VPN), Geteilter Tunnel (split tunneling), Mehr-Faktor-Authentisierung (multi-factor authentication)
- **Kapitel 12:** Zugangspunkt (access point), WPA2 (WPA2), WPA3 (WPA3), SAE (Simultaneous Authentication of Equals), Geschützte Verwaltungsrahmen (protected management frames), 802.1X (802.1X), Falscher Zugangspunkt (evil twin), Gastnetz (guest network)
- **Kapitel 13:** Host-Firewall (host-based firewall), nftables (nftables), Profil (firewall profile), Laterale Bewegung (lateral movement)
- **Kapitel 14:** VLAN (virtual LAN), Sprungrechner (jump host), Vorgeschalteter Webproxy (reverse proxy), Science DMZ (Science DMZ), Zero Trust (zero trust), Ausnahme mit Ablaufdatum (time-limited exception), Delegierte Regelpflege (delegated administration)
- **Kapitel 15:** Härtung (hardening), Angriffsfläche (attack surface), Minimale Rechte (least privilege), Rechteausweitung (privilege escalation)
- **Kapitel 16:** 3-2-1-Regel (3-2-1 rule), Deduplizierung (deduplication), Nur-Hinzufügen (append-only), Rücksicherung (restore)
- **Kapitel 17:** Verzeichnisdienst (directory service), Domäne (domain), Domänencontroller (domain controller), Active Directory (Active Directory), Kerberos (Kerberos), Ebenenmodell (tier model), Notfallkonto (break-glass account)
- **Kapitel 18:** Protokollierung (logging), Angriffserkennung (intrusion detection, IDS), Angriffsverhinderung (intrusion prevention, IPS), SIEM (SIEM), Signatur (detection signature), Normalzustand (baseline), Fehlalarm (false positive), Übersehener Angriff (false negative), Zeitabgleich (time synchronization)
- **Kapitel 19:** CVE (CVE), CVSS (CVSS), Warnmeldung (advisory), Errata (errata), Zero-Day-Lücke (zero-day), CERT (Computer Emergency Response Team), Schwachstellenscan (vulnerability scan), Updateplan (patch management)
- **Kapitel 20:** OWASP (OWASP), Zugriffskontrolle (access control), Injection (injection), Cross-Site-Scripting (cross-site scripting), Fehlkonfiguration (security misconfiguration), Software-Lieferkette (software supply chain), Unsicherer Entwurf (insecure design), Sitzung (session), ASVS (ASVS)
- **Kapitel 21:** Penetrationstest (penetration test), Angriffssimulation (attack simulation), Exploit (exploit), Abbruchkriterium (stop criterion), Angriffskette (kill chain), MITRE ATT&CK (MITRE ATT&CK), Passwortraten (password guessing), Datenabfluss (exfiltration)
- **Kapitel 22:** Sicherheitsvorfall (security incident), Eindämmung (containment), Beweissicherung (evidence preservation), Nachbereitung (lessons learned), Notbetrieb (fallback operation), NIS-2 (NIS 2 Directive)

- **Ergänzt:** Schutzbedarf, Schutzklasse, Sicherheitsstufe, Grundschutz++, IT-Grundschutz (Kapitel 1), Begriffe zum Datenschutz (Kapitel 3), Begriffe zu Client-Zertifikaten, GPG und YubiKey (Kapitel 5), IS-Penetrationstest (Kapitel 2), IS-Webcheck und C5 (Kapitel 20). Die gepflegte Liste ist `chapters/23-glossar/scripts/glossary.txt`.

## 5. Werkzeuge

Alle Versionen werden beim Schreiben des jeweiligen Kapitels geprüft.

| Werkzeug | Gruppe | Zweck | Systeme | Lizenz | Kapitel |
|---|---|---|---|---|---|
| nmap | Analyse | Hosts, Ports, Dienste finden | Linux, Windows, macOS, OpenBSD | NPSL | 7 |
| tcpdump | Analyse | Mitschnitt auf der Kommandozeile | Linux, macOS, OpenBSD | BSD | 6 |
| Wireshark, tshark | Analyse | Mitschnitte auswerten | Linux, Windows, macOS | GPL | 6 |
| Lynis | Analyse | Systemhärtung prüfen | Linux, macOS, OpenBSD [PRÜFEN] | GPL | 15 |
| Greenbone Community Edition | Analyse | Schwachstellen suchen | Linux [PRÜFEN] | [PRÜFEN] | 19 |
| OpenSSL | Analyse | Zertifikate und TLS prüfen, eigene Zertifizierungsstelle | alle vier; auf OpenBSD LibreSSL [PRÜFEN] | [PRÜFEN] | 5 |
| GnuPG (gpg) | Kryptografie | Dateien und E-Mails verschlüsseln und signieren | Linux, Windows (Gpg4win), macOS, OpenBSD | GPL | 5 |
| ykman | Kryptografie | YubiKey einrichten | [PRÜFEN] | [PRÜFEN] | 5 |
| restic, rest-server | Datensicherung | Verschlüsselte Versionen, zweite Kopie nur zum Hinzufügen | Linux, Windows, macOS, OpenBSD; hier Debian | BSD | 16 |
| Samba | Anmeldung | Domänencontroller, Freigaben | Linux | GPL | 15, 17 |
| pflog, pflogd | Überwachung | Entscheidungen von pf aufzeichnen | OpenBSD | [PRÜFEN] | 10 |
| syslogd | Überwachung | Protokolle sammeln | OpenBSD; Linux mit Varianten [PRÜFEN] | [PRÜFEN] | 18 |
| Suricata | Überwachung | Angriffe im Netzverkehr erkennen | [PRÜFEN] | [PRÜFEN] | 18 |
| Zeek | Überwachung | Netzverkehr als Ereignisse protokollieren | [PRÜFEN] | BSD | 18 |
| Wazuh | Überwachung | Hosts überwachen, Alarme auswerten | Agenten: Linux, Windows, macOS [PRÜFEN] | GPLv2 [PRÜFEN] | 18 |
| ZAP | Angriffssimulation | Webanwendungen testen | Linux, Windows, macOS [PRÜFEN] | Apache 2.0 [PRÜFEN] | 20 |
| OWASP Juice Shop | Angriffssimulation | Verwundbare Übungsanwendung | [PRÜFEN] | [PRÜFEN] | 20 |
| pf, pfctl | Firewall | Paketfilter, Hauptbeispiel | OpenBSD; abweichend FreeBSD, macOS | [PRÜFEN] | 9, 10 |
| nft, ufw, firewall-cmd | Firewall | Paketfilter steuern | Linux | [PRÜFEN] | 13 |
| New-NetFirewallRule, netsh advfirewall | Firewall | Windows-Firewall steuern | Windows | Teil von Windows | 13 |
| socketfilterfw | Firewall | Application Firewall steuern | macOS | Teil von macOS | 13 |
| wg, ifconfig | VPN | WireGuard-Tunnel | OpenBSD; Clients für Linux, Windows, macOS [PRÜFEN] | [PRÜFEN] | 11 |
| iked, ikectl | VPN | IPsec mit IKEv2 | OpenBSD | [PRÜFEN] | 11 |
| Proxmox VE | Labor | Virtuelle Maschinen und Labornetze | eigener Server (x86-64; Arm nur auf ausgewählter Serverhardware) | [PRÜFEN] | 2 |
| Podman | Labor | Verwundbare Übungsanwendungen als Container | Linux | [PRÜFEN] | 2, 20 |

## 6. Zusätzliche Quellen für Kapitel 14

- Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, 29. April 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf>
- BSI IT-Grundschutz-Kompendium, Bausteine NET.1.1 (Netzarchitektur und -design) und NET.3.2 (Firewall) (Edition 2023)
- NIST SP 800-207: Zero Trust Architecture, August 2020, <https://csrc.nist.gov/pubs/sp/800/207/final>
- Dart u. a.: The Science DMZ. A Network Design Pattern for Data-Intensive Science, <https://escholarship.org/uc/item/9h875207>
- OpenBSD PF User's Guide: Anker <https://www.openbsd.org/faq/pf/anchors.html>, CARP und pfsync <https://www.openbsd.org/faq/pf/carp.html>
