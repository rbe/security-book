# Buchplan: IT-Sicherheit für das eigene Netz

Stand: 25. Dezember 2026. Bezugssysteme: OpenBSD 8.0 (Hauptbeispiel), Linux, Windows, macOS. Labor: Proxmox VE und Podman. `[PRÜFEN]` heißt: Syntax, Version, Lizenz oder Rechtslage habe ich nicht an einer Quelle geprüft.

Der Weg durch das Buch: erst verstehen, dann sehen, dann schützen, dann überwachen, testen und reagieren.

Kapitel und Abschnitte stehen hier ohne Nummern. `@wlan` meint das Kapitel in `chapters/wlan/`. Reihenfolge und Teile stehen in `chapters/order.txt`: I „Sicher im Alltag“, II „Das kleine Büro“ und III „Netze und Server“.

## 1. Kapitelplan

### Bei mir ist doch nichts zu holen
- Datei: chapters/nichts-zu-holen/content/nichts-zu-holen.md
- Lernziel: Der Leser weiß, was bei ihm zu holen ist, und kann sagen, was er zuerst schützt.
- Inhalte: Angriffe ohne Ansehen der Person, Zahlen aus der Befragung von BSI und Polizei, was sich zu Geld machen lässt, das Postfach als Generalschlüssel, Schäden ohne Täter, drei Fragen zum Sortieren
- Voraussetzungen: keine
- Übung: Eigene Liste schreiben und an einem harmlosen Konto mit „Passwort vergessen“ prüfen, dass der Weg über das Postfach führt
- Diagramme: generalschluessel.svg zeigt, welche Konten am Postfach hängen, weil das im Alltag niemand sieht
- Umfang: 6 Seiten

### Ein Passwort für alles
- Datei: chapters/ein-passwort/content/ein-passwort.md
- Lernziel: Der Leser hat sein wichtigstes Konto mit eigenem Passwort und zweitem Nachweis gesichert und das geprüft.
- Inhalte: Datenleck, Passwortmanager und Masterpasswort, zweiter Nachweis, Ersatzcodes, Passkeys, Reihenfolge der Konten
- Voraussetzungen: Kapitel @nichts-zu-holen
- Übung: Das Postfach umstellen und in einem privaten Fenster prüfen, dass altes Passwort und fehlender Code abgelehnt werden
- Diagramme: ein-schluessel.svg vergleicht dasselbe Passwort überall mit eigenen Passwörtern
- Umfang: 8 Seiten

### Die Mail, die es eilig hat
- Datei: chapters/eilige-mail/content/eilige-mail.md
- Lernziel: Der Leser hat eine Regel, mit der er falsche Nachrichten und Anrufe abwehrt, ohne sie erkennen zu müssen.
- Inhalte: Eile als Trick, selbst hingehen, Adressen lesen, Schockanruf und falsche Bank, geänderte Kontonummer, Empfängerprüfung, falsche Shops, erste Schritte nach einem Klick, Sperr-Notruf
- Voraussetzungen: Kapitel @ein-passwort
- Übung: Fünf Nachrichten beurteilen, ein Codewort vereinbaren und sich eine eilige Nachricht bestellen
- Diagramme: selbst-hingehen.svg zeigt den Weg des Absenders und den eigenen, weil sich daraus die Regel ergibt
- Umfang: 8 Seiten

### Dein Rechner
- Datei: chapters/dein-rechner/content/dein-rechner.md
- Lernziel: Der Leser hat einen Rechner, der sich selbst aktuell hält, Installationen nur mit Passwort zulässt und bei Diebstahl nichts preisgibt.
- Inhalte: Updates, Ende der Unterstützung (Windows 10), Alltagskonto und Administratorkonto, Quellen für Programme, eingebauter Virenschutz, Geräteverschlüsselung und Wiederherstellungsschlüssel
- Voraussetzungen: Kapitel @ein-passwort
- Übung: Konten aufteilen und prüfen, dass eine Installation im Alltagskonto nach dem Verwaltungspasswort fragt
- Diagramme: zwei-konten.svg zeigt, wo die Passwortabfrage zwischen Alltag und Verwaltung sitzt
- Umfang: 8 Seiten

### Dein Telefon
- Datei: chapters/dein-telefon/content/dein-telefon.md
- Lernziel: Der Leser hat ein Telefon, das einem Finder nichts verrät, und kann es aus der Ferne klingeln lassen und sperren.
- Inhalte: Bildschirmsperre und Vorschau, SIM-PIN, Updates, Apps und Berechtigungen, Reihenfolge bei Verlust, Umzug auf ein neues Telefon
- Voraussetzungen: Kapitel @ein-passwort
- Übung: Das Telefon von einem anderen Gerät aus klingeln lassen, ohne es zu Hilfe zu nehmen
- Diagramme: telefon-weg.svg zeigt die Reihenfolge der Schritte, weil eine gesperrte SIM-Karte den Sperrbefehl verhindern kann
- Umfang: 8 Seiten

### Das Passwort an der Pinnwand
- Datei: chapters/pinnwand/content/pinnwand.md
- Lernziel: Der Leser kann sein WLAN so einrichten, dass Besuch ins Internet kommt, aber nicht an seine Geräte, und das beweisen.
- Inhalte: Router-Passwort und WLAN-Passwort, vier Einstellungen am Router, Gastnetz, smarte Geräte, Weitergeben des Passworts, fremde Netze unterwegs
- Voraussetzungen: keine
- Übung: Gastnetz einrichten und die Trennung mit zwei Telefonen nachweisen
- Diagramme: zwei-netze.svg zeigt, welche Wege aus Heimnetz und Gastnetz offen sind
- Umfang: 8 Seiten

### Der Tag, an dem die Fotos weg sind
- Datei: chapters/fotos-weg/content/fotos-weg.md
- Lernziel: Der Leser hat von allem Unersetzlichen drei Kopien an zwei Orten und hat eine Datei zurückgeholt.
- Inhalte: Unfälle und Orte für Kopien, Abgleich ist keine Sicherung, was gesichert werden muss, Festplatte und Kopie außer Haus, Zurückholen, alte Geräte löschen
- Voraussetzungen: Kapitel @nichts-zu-holen
- Übung: Eine Probedatei sichern, löschen und zurückholen
- Diagramme: drei-kopien.svg zeigt, wo die drei Kopien liegen
- Umfang: 8 Seiten

### Was andere über dich wissen
- Datei: chapters/andere-wissen/content/andere-wissen.md
- Lernziel: Der Leser weiß, wer seine geteilten Bilder sehen kann, hat eine Freigabe nachweislich beendet und ein Unternehmen um Auskunft gebeten.
- Inhalte: Drei Quellen, Freigabe per Link oder für Personen, Bilder von anderen und von Kindern, Cookies und Werbe-ID, KI-Chats, Auswahl eines Cloudanbieters, Auskunft, Berichtigung, Löschung und Widerspruch
- Voraussetzungen: Kapitel @ein-passwort
- Übung: Ein Foto per Link teilen und in einem privaten Fenster prüfen, dass der Link nach dem Beenden der Freigabe nicht mehr geht
- Diagramme: drei-quellen.svg zeigt, woher das Bild einer Person entsteht, weil jede Quelle eine andere Antwort braucht
- Umfang: 8 Seiten

### Jetzt ist es passiert
- Datei: chapters/ist-passiert/content/ist-passiert.md
- Lernziel: Der Leser weiß, was in der ersten Stunde zu tun ist, und hat eine Notfallkarte, mit der auch andere zurechtkommen.
- Inhalte: Reihenfolge der ersten Stunde, Geld zurückholen je Zahlungsart, übernommenes Konto, Identitätsdiebstahl, befallenes Gerät, Erpressung, Anzeige, falsche Helfer, Notfallkarte für zu Hause
- Voraussetzungen: keine
- Übung: Probealarm mit einer zweiten Person, einmal ohne und einmal mit Karte
- Diagramme: erste-stunde.svg zeigt die Reihenfolge der Schritte, weil im Schreck die Eile entscheidet
- Umfang: 8 Seiten

### Risiken einschätzen
- Datei: chapters/risiken/content/risiken.md
- Lernziel: Der Leser kann für sein Netz die fünf größten Risiken benennen, bewerten und nach Dringlichkeit ordnen.
- Inhalte: Schutzziele, Schutzbedarf, Schutzklassen nach DIN 66399, Bedrohung, Schwachstelle, Risiko, Angreifertypen, Bedrohungsmodell, gestaffelte Verteidigung, Abwägung von Nutzen und Aufwand
- Voraussetzungen: keine
- Übung: Risikoliste für das eigene Netz mit Eintrittswahrscheinlichkeit, Schaden und Maßnahme erstellen
- Diagramme: kreislauf.svg zeigt Planen, Schützen, Erkennen, Reagieren als Kreis, weil Text die Wiederholung leicht als einmalige Abfolge erscheinen lässt
- Umfang: 14 Seiten

### Was du testen darfst
- Datei: chapters/erlaubnis/content/erlaubnis.md
- Lernziel: Der Leser kann für jedes Gerät in seinem Netz sagen, ob er es prüfen darf und wer zustimmen muss, und holt sich die Zustimmung schriftlich.
- Inhalte: §§ 202a, 202b, 202c, 303a und 303b StGB, Zuständigkeit, vier Fragen vor jedem Test, was man sofort prüfen darf, schriftliche Erlaubnis und ihr Mindestinhalt, IS-Penetrationstest beauftragen, Hochschulnetze und Providerregeln, Daten, die man nebenbei sieht, zufällig gefundene Lücken
- Voraussetzungen: Kapitel @risiken
- Übung: Prüfliste für das eigene Netz und Testerlaubnis ausfüllen; eine unbeteiligte Person kann daraus für drei Adressen ablesen, ob getestet werden darf
- Diagramme: vier-fragen.svg zeigt, dass ein einziges Nein den Test aufhält
- Umfang: 10 Seiten

### Datenschutz im Büro
- Datei: chapters/datenschutz/content/datenschutz.md
- Lernziel: Der Leser kann für ein System das Verzeichnis ausfüllen, eine Löschfrist festlegen und nachweisen, dass sie eingehalten wird, und erkennt, wann ein Vorhaben eine gründlichere Prüfung braucht.
- Inhalte: Unterschied von IT-Sicherheit und Datenschutz, sieben Gewährleistungsziele, DSGVO, BDSG und Landesrecht, Rollen, Datenschutzkonferenz (DSK), Pseudonymisierung und Anonymisierung, besondere Kategorien und Straftaten (Art. 9 und 10), Verzeichnis, technische und organisatorische Maßnahmen mit Berechtigungskonzept, Verschlüsselung und Voreinstellungen, Auftragsverarbeitung, Löschkonzept mit Aufbewahrungsfristen, Rechte der Betroffenen, KI-Dienste im Büro, Zeichen für eine nötige Folgenabschätzung
- Voraussetzungen: Kapitel @risiken, @erlaubnis
- Übung: Für ein eigenes System Verzeichniseintrag und Löschfrist festlegen, den ältesten Eintrag suchen und zur Gegenprobe einen von heute
- Diagramme: zwei-blickwinkel.svg zeigt, was beide Gebiete gemeinsam haben und was nicht
- Umfang: 21 Seiten

### Netzwerk und Kommandozeile
- Datei: chapters/netzwerk-und-kommandozeile/content/netzwerk-und-kommandozeile.md
- Lernziel: Der Leser kann auf jedem der vier Systeme Adressen, Routen, offene Ports und zugehörige Prozesse anzeigen.
- Inhalte: Schichtenmodell mit vier Schichten und OSI-Modell mit sieben, TCP, UDP, Ports, IPv4 und IPv6; Shell und PowerShell; Befehle im Vergleich: `ip`, `ss` (Linux), `Get-NetTCPConnection` (Windows), `ifconfig`, `lsof` (macOS), `ifconfig`, `netstat`, `fstat` (OpenBSD) [PRÜFEN]; Adressplan des Büronetzes 192.168.10.0/24, das Teil II benutzt
- Voraussetzungen: Kapitel @erlaubnis; ein eigener Rechner und ein Telefon
- Übung: Alle lauschenden Dienste des eigenen Rechners auflisten, selbst einen Port öffnen und ihn vom Telefon aus besuchen, dann jeden Dienst als nötig oder unnötig einstufen
- Diagramme: schichten.svg ordnet Protokolle und Werkzeuge den Schichten zu; osi-modell.svg stellt die sieben OSI-Schichten mit englischen Namen und Dateneinheiten neben die vier; tcp-handshake.svg zeigt den Verbindungsaufbau, weil spätere Kapitel auf dieser Abfolge aufbauen
- Umfang: 20 Seiten

### Kryptografie verstehen und anwenden
- Datei: chapters/kryptografie/content/kryptografie.md
- Lernziel: Der Leser kann ein TLS-Zertifikat und eine Prüfsumme prüfen, eine Datei signieren und sagen, wogegen Verschlüsselung nicht hilft.
- Inhalte: symmetrische und asymmetrische Verfahren, Hash, Signatur, Zertifikat und Vertrauenskette, TLS, GPG, warum ein YubiKey mehr schützt als eine Datei, FIDO2, Passwortspeicherung, Grenzen der Kryptografie; wo die Bausteine im Buch wiederkehren
- Voraussetzungen: Kapitel @netzwerk-und-kommandozeile
- Übung: Einen Download prüfen, zwei Zertifikate vergleichen, mit zwei GPG-Verzeichnissen signieren und eine Fälschung erkennen, ein Konto mit einem Verfahren ohne Phishing schützen
- Diagramme: vertrauenskette.svg zeigt den Weg vom Serverzertifikat zur Wurzel; tls-ablauf.svg zeigt, ab wann Daten verschlüsselt sind; fido2.svg zeigt, warum sich eine FIDO2-Unterschrift nicht weiterreichen lässt
- Umfang: 13 Seiten

### Häufige Angriffe verstehen
- Datei: chapters/haeufige-angriffe/content/haeufige-angriffe.md
- Lernziel: Der Leser kann die häufigsten Angriffe auf Menschen, Konten, Netze und Programme erklären, ihre Anzeichen nennen und die passende Maßnahme finden.
- Inhalte: fünf Ansatzpunkte, Zuordnung zu den OSI-Schichten; Phishing und seine Varianten, Schadsoftware, Erpressung, ClickFix; Brute Force, Password Spraying, Credential Stuffing; Man-in-the-Middle durch ARP-Spoofing, DNS-Spoofing und falsche Zugangspunkte; Pufferüberlauf, Injection und XSS, Zero-Day, Lieferkette; DoS und DDoS; je Angriff Ablauf, Anzeichen, Schutz und Verweis auf das Kapitel mit der Abwehr, ohne Anleitungen zum Durchführen
- Voraussetzungen: Kapitel @risiken, @netzwerk-und-kommandozeile, @kryptografie
- Übung: Sechs Fälle einem Angriff zuordnen, die Hardwareadresse des eigenen Routers als Normalzustand festhalten, eine Angriffsliste für das eigene Netz mit Nachweisen ausfüllen
- Diagramme: ansatzpunkte.svg ordnet die Angriffe den fünf Stellen zu; je ein Diagramm zeigt den Ablauf von phishing, erpressung, passwortangriffe, mitm, arp-spoofing, dns-spoofing, falsches-wlan, pufferueberlauf, einschleusen, zero-day, lieferkette und ddos, weil Wege und Reihenfolgen als Text schwer zu verfolgen sind
- Umfang: 20 Seiten

### Was ist in meinem Netz? Bestandsaufnahme mit nmap
- Datei: chapters/nmap/content/nmap.md
- Lernziel: Der Leser kann ein Bestandsverzeichnis seines Netzes erstellen und jeden Portzustand deuten.
- Inhalte: Hosterkennung (`-sn`, `-Pn`), Scanarten (`-sS`, `-sT`, `-sU`), Portauswahl (`-p`), Versionen (`-sV`), Betriebssystem (`-O`), Nmap Scripting Engine (`-sC`, `--script`), Begründung (`--reason`), Ausgabe (`-oA`); Zustände offen, geschlossen, gefiltert; Vergleich zweier Scans mit `ndiff`
- Voraussetzungen: Kapitel @erlaubnis, @netzwerk-und-kommandozeile
- Übung: Das eigene Netz scannen, jedes Gerät benennen, unnötige Dienste finden und die Messung mit einer späteren vergleichen
- Diagramme: portzustaende.svg stellt Anfrage und Antwort je Zustand gegenüber, weil sich die Zustände nur durch die Antwort unterscheiden
- Umfang: 22 Seiten

### WLAN und Router im Büro
- Datei: chapters/wlan/content/wlan.md
- Lernziel: Der Leser kann WLAN und Router eines Büros einrichten, das Gastnetz abtrennen und nachweisen, was von dort und von der Straße aus nicht erreichbar ist.
- Inhalte: WPA2, WPA3 mit SAE, geschützte Verwaltungsrahmen, ein Passwort für alle oder eine Anmeldung je Person; falscher Zugangspunkt und erzwungene Abmeldung, je mit Erkennung und Abwehr; Gastnetz des Routers; Fernverwaltung, Portweiterleitung, UPnP und IPv6; Zugang von unterwegs über das VPN des Routers; Messung von außen
- Voraussetzungen: Kapitel @haeufige-angriffe, @nmap
- Übung: Gastnetz und Router des eigenen Netzes prüfen und mit nmap aus dem Gastnetz und über das Telefon messen
- Diagramme: wlan-zonen.svg zeigt den Weg von zwei Funknetzen durch den Router, weil die Trennung nicht im Funk, sondern dahinter entsteht
- Umfang: 10 Seiten

### Die Firewall auf jedem Rechner
- Datei: chapters/host-firewalls/content/host-firewalls.md
- Lernziel: Der Leser kann auf jedem System per Kommandozeile eingehenden Verkehr sperren und eine Ausnahme anlegen.
- Inhalte: Linux mit `ufw`; Windows mit `New-NetFirewallRule` und `netsh advfirewall`; macOS mit `socketfilterfw`; dieselbe Aufgabe auf allen dreien; Vergleichstabelle
- Voraussetzungen: Kapitel @netzwerk-und-kommandozeile, @nmap
- Übung: Die Firewall des eigenen Rechners prüfen, einen selbst geöffneten Port von einem zweiten Gerät aus ohne und mit Ausnahme testen
- Diagramme: netz-und-host.svg zeigt, welche Angriffe die Netzfirewall nicht sieht, etwa zwischen zwei Rechnern im selben LAN
- Umfang: 7 Seiten

### Arbeitsplätze, E-Mail und Konten
- Datei: chapters/arbeitsplaetze/content/arbeitsplaetze.md
- Lernziel: Der Leser kann Arbeitsplätze und Telefone eines kleinen Büros absichern und es gegen betrügerische E-Mails wappnen.
- Inhalte: Windows (Rechte, Virenschutz, Office, BitLocker, Updates), Macs; Diensttelefon und eigenes Telefon mit Arbeitsprofil, Telefonregel; Rechte auf gemeinsamen Laufwerken; SPF, DKIM, DMARC, Rückrufregel, kurze Übungen; Konten bei Domain- und Mailanbietern
- Voraussetzungen: Kapitel @kryptografie, @haeufige-angriffe, @host-firewalls
- Übung: Einen Rechner vorher und nachher messen, ein Telefon trennen, Schreibrechte ausprobieren, SPF und DMARC abfragen, die Tabelle der Konten ausfüllen
- Diagramme: keines, weil Tabellen den Rundgang besser abbilden
- Umfang: 18 Seiten

### Datensicherung im kleinen Büro
- Datei: chapters/sicherung-buero/content/sicherung-buero.md
- Lernziel: Der Leser hat drei Kopien der Bürodaten, eine davon in einem anderen Haus, und hat daraus etwas zurückgeholt.
- Inhalte: 3-2-1-0, RPO und RTO, RAID ist keine Sicherung, NAS holt über eine Freigabe nur zum Lesen, zwei USB-Platten mit `restic`, Onlinespeicher, Rücksicherung, Meldung jede Nacht
- Voraussetzungen: Kapitel @netzwerk-und-kommandozeile, @arbeitsplaetze
- Übung: Auf dem eigenen Rechner einen Ordner sichern, beschädigen, den letzten guten Stand finden und mit Prüfsummen beweisen
- Diagramme: drei-orte.svg zeigt, wer wo holt und welche Platte wohin wandert
- Umfang: 11 Seiten

### Das Büro in der Cloud
- Datei: chapters/buero-cloud/content/buero-cloud.md
- Lernziel: Der Leser weiß, was der Cloud-Anbieter übernimmt und was nicht, ordnet Verwaltungskonten und Freigaben und hat eine Kopie der Daten außerhalb des Dienstes.
- Inhalte: geteilte Verantwortung; Alltags-, Verwaltungs- und Notfallkonto; Sicherheitsstandards, App-Berechtigungen, Gerätecodes; Freigaben mit Enddatum; Ausscheiden; Fristen der Papierkörbe, eigene Kopie; übernommenes Postfach; Fragen vor dem Kauf, Data Act, Übermittlung in die USA
- Voraussetzungen: Kapitel @datenschutz, @arbeitsplaetze, @sicherung-buero
- Übung: Zugriffe und Freigaben am eigenen Konto prüfen, Fristen an einem Fall ausrechnen, einen Mandanten durchsehen
- Diagramme: wer-macht-was.svg zeigt sieben Schichten und wer sich darum kümmert
- Umfang: 14 Seiten

### Wo anfangen, und was im Notfall
- Datei: chapters/notfall/content/notfall.md
- Lernziel: Der Leser weiß, womit er in einem gewachsenen Büronetz anfängt, und besitzt Notfallkarte, Notbetriebsplan und Kalender.
- Inhalte: erste Woche, erster Monat, erstes Vierteljahr; die erste Viertelstunde im Notfall; Meldepflichten, Anzeige, Lösegeld, Reden; Notfallkarte; Notbetrieb, USV; Kalender mit allen Prüfungen aus Teil II
- Voraussetzungen: Kapitel @risiken, @arbeitsplaetze, @sicherung-buero
- Übung: Einen Vorfall am Tisch durchspielen, die Notfallkarte ausfüllen, einen Tag ohne Server planen
- Diagramme: keines, weil Karte und Tabellen gedruckt werden
- Umfang: 11 Seiten

### Vorgaben für größere Vorhaben
- Datei: chapters/vorgaben/content/vorgaben.md
- Lernziel: Der Leser kann begründen, welche Vorgaben für ein Vorhaben gelten, Risiken für Organisation und Menschen gemeinsam analysieren und prüfbare Maßnahmen ableiten.
- Inhalte: Vier Vorgaben im Vergleich, NIS-2 (§§ 28, 30 und 38 BSIG), Grundschutz++ mit Methode und Katalog, NIST Cybersecurity Framework, Datenschutz-Folgenabschätzung mit Schwellwertanalyse, gemeinsame Risikoanalyse, Standard-Datenschutzmodell
- Voraussetzungen: Kapitel @risiken, @datenschutz
- Übung: Für ein Vorhaben Betroffenheit, fünf Anforderungen aus dem Katalog, Schwellwertanalyse, gemeinsame Analyse und einen Sollwert aufschreiben
- Diagramme: dsfa.svg führt durch die Schwellwertanalyse; gemeinsame-analyse.svg zeigt, was gemeinsam geschieht und was getrennt bleibt; sdm-ablauf.svg zeigt die sechs Schritte mit dem SDM
- Umfang: 22 Seiten

### Das Labor
- Datei: chapters/labor/content/labor.md
- Lernziel: Der Leser besitzt ein abgeschottetes Labor und kann beweisen, dass es sein echtes Netz nicht erreicht.
- Inhalte: Virtuelle Maschinen auf Proxmox VE 9.3 (OpenBSD, Debian), getrennte Netze und Sicherungspunkte; Container mit Podman in einer eigenen Linux-Maschine, weil Container den Kernel ihres Hosts mitbenutzen und schwächer trennen als virtuelle Maschinen; Laborregeln
- Voraussetzungen: Kapitel @erlaubnis
- Übung: Labor mit drei Netzen nach Anleitung aufbauen, mit `ping` nachweisen, dass das Produktivnetz nicht erreichbar ist, und eine Maschine zerstören und zurücksetzen; den Normalzustand festhalten
- Diagramme: labornetz.svg zeigt Maschinen, Netze und die Grenze zum Produktivnetz, weil alle späteren Übungen darauf verweisen; vm-und-container.svg vergleicht die Trennung bei beiden Techniken
- Umfang: 12 Seiten

### Schlüssel und Zertifikate im Betrieb
- Datei: chapters/schluessel-und-zertifikate/content/schluessel-und-zertifikate.md
- Lernziel: Der Leser kann einen SSH-Zugang auf Schlüssel umstellen, ohne sich auszusperren, eine eigene Zertifizierungsstelle für Client-Zertifikate betreiben und zu jedem Schlüssel Besitzer und Ablauf nennen.
- Inhalte: Download von OpenBSD mit `signify` prüfen; SSH mit Schlüsseln, Hostschlüssel; Zertifikate für eigene Dienste und ihre Erneuerung; Client-Zertifikate mit eigener Zertifizierungsstelle und Sperrliste; YubiKey für SSH und GPG; Verzeichnis für Schlüssel und Zertifikate
- Voraussetzungen: Kapitel @kryptografie, @labor
- Übung: SSH im Labor auf Schlüssel umstellen, ein Zertifikat erzeugen und prüfen, eine Anmeldung mit echtem und gefälschtem Client-Zertifikat versuchen, alles in ein Verzeichnis eintragen
- Diagramme: client-zertifikat.svg zeigt, wie sich beide Seiten ausweisen
- Umfang: 11 Seiten

### Netzverkehr analysieren
- Datei: chapters/netzverkehr-analysieren/content/netzverkehr-analysieren.md
- Lernziel: Der Leser kann eine Verbindung mitschneiden und erklären, warum sie gelingt oder scheitert.
- Inhalte: `tcpdump`, Wireshark, `tshark`, Mitschnitt- und Anzeigefilter, DNS, TCP und TLS im Mitschnitt, sparsamer Umgang mit personenbezogenen Daten; Spuren eines Scans
- Voraussetzungen: Kapitel @erlaubnis, @netzwerk-und-kommandozeile, @kryptografie, @labor, @nmap
- Übung: Einen HTTP- und einen HTTPS-Abruf im Labor mitschneiden und vergleichen, welche Inhalte sichtbar sind; einen Scan von beiden Seiten beobachten
- Diagramme: messpunkte.svg zeigt, an welcher Stelle im Netz welcher Verkehr sichtbar ist, weil ein falscher Messpunkt der häufigste Denkfehler ist
- Umfang: 16 Seiten

### Firewalls verstehen und planen
- Datei: chapters/firewalls-planen/content/firewalls-planen.md
- Lernziel: Der Leser kann für ein Netz mit drei Zonen eine Regelmatrix erstellen und jede Regel begründen.
- Inhalte: Paketfilter, Zustandsverfolgung, Application-Layer-Firewall, Default Deny, Zonen und DMZ, ein- und ausgehender Verkehr, NAT ist kein Schutzkonzept, IPv6, Regelmatrix, Dokumentation
- Voraussetzungen: Kapitel @risiken, @netzwerk-und-kommandozeile, @nmap, @netzverkehr-analysieren
- Übung: Regelmatrix für LAN, Gastnetz und DMZ erstellen und für jede Zelle den erwarteten nmap-Zustand eintragen
- Diagramme: zonen.svg zeigt Zonen und erlaubte Richtungen, weil die Matrix die Wege nicht sichtbar macht; zustandstabelle.svg zeigt, warum Antwortpakete keine eigene Regel brauchen
- Umfang: 18 Seiten

### pf auf OpenBSD einrichten
- Datei: chapters/pf-einrichten/content/pf-einrichten.md
- Lernziel: Der Leser kann eine Regelmatrix als `pf.conf` umsetzen, ohne sich auszusperren.
- Inhalte: Aufbau von `pf.conf`, Makros, Listen, Tabellen; letzte passende Regel gilt, Ausnahme `quick`; `block all`; impliziter Zustand; NAT und Weiterleitung; `antispoof`, `urpf-failed`; Router mit `net.inet.ip.forwarding=1`, `dhcpd` und `unbound`; prüfen mit `pfctl -nf`, laden mit `pfctl -f`, anzeigen mit `pfctl -sr`
- Voraussetzungen: Kapitel @labor, @nmap, @firewalls-planen
- Übung: Die Matrix aus Kapitel @firewalls-planen als Regelwerk umsetzen und mit nmap aus jeder Zone gegen die erwarteten Zustände prüfen
- Diagramme: regelauswertung.svg führt ein Paket durch das Regelwerk, mit und ohne `quick`; router.svg zeigt Schnittstellen, Netze und Dienste des Routers
- Umfang: 26 Seiten

### pf betreiben
- Datei: chapters/pf-betreiben/content/pf-betreiben.md
- Lernziel: Der Leser kann Regeln im laufenden Betrieb ändern, Fehler finden und den alten Stand wiederherstellen.
- Inhalte: Protokollierung mit `log`, `pflog0` und `/var/log/pflog`; Zustände und Zähler (`pfctl -ss`, `-si`); Anker; Tabellen zur Laufzeit; Verbindungsgrenzen mit `max-src-conn-rate` und `overload`; `authpf`; Versionsverwaltung, Rückfallplan, regelmäßige Regelprüfung; Ausfallsicherheit mit CARP und pfsync im Überblick; Unterschiede zwischen pf auf OpenBSD, FreeBSD (Grundlage von OPNsense) und macOS
- Voraussetzungen: Kapitel @netzverkehr-analysieren, @nmap, @pf-einrichten
- Übung: Drei vorbereitete Fehler im Regelwerk anhand von pflog finden, beheben und mit nmap nachprüfen
- Diagramme: fehlersuche.svg führt als Entscheidungsbaum vom Symptom zur Ursache; carp.svg zeigt die Übernahme beim Ausfall einer Firewall
- Umfang: 24 Seiten

### VPN einrichten und betreiben
- Datei: chapters/vpn/content/vpn.md
- Lernziel: Der Leser kann einen Fernzugang und eine Standortkopplung einrichten und den Zugriff im Tunnel auf das Nötige begrenzen.
- Inhalte: Was ein VPN schützt und was nicht; WireGuard auf OpenBSD mit `wg(4)` und `ifconfig` (`wgkey`, `wgpeer`, `wgendpoint`, `wgaip`); IPsec mit IKEv2 und `iked`; pf-Regeln für den Tunnel; Schlüsselverwaltung, verlorene Geräte sperren; zweiter Faktor beim Fernzugang; geteilter Tunnel und DNS; WireGuard-Clients für Linux, Windows und macOS [PRÜFEN]
- Voraussetzungen: Kapitel @schluessel-und-zertifikate, @netzverkehr-analysieren, @pf-einrichten, @pf-betreiben
- Übung: Einen Laptop per WireGuard mit dem Labor verbinden, nur SSH zu einer Maschine erlauben und mit nmap durch den Tunnel nachweisen, dass alles andere gesperrt ist
- Diagramme: tunnel.svg zeigt, auf welcher Strecke Daten verschlüsselt sind und wo der Schutz endet; vpn-arten.svg vergleicht Fernzugang und Standortkopplung
- Umfang: 22 Seiten

### Große Netze absichern am Beispiel einer Hochschule
- Datei: chapters/hochschulnetz/content/hochschulnetz.md
- Lernziel: Der Leser kann ein Netz mit vielen Nutzergruppen, Anwendungen und Datenarten in Zonen aufteilen, die Regeln auf mehrere Zuständige verteilen und die Trennung nachweisen.
- Inhalte:
  - Was anders ist: tausende Nutzer, private Geräte, selbstständige Institute, offene Forschung, alte Laborsysteme
  - Fallstudie: Angriff auf die Berliner Hochschule für Technik 2024, vom gestohlenen Studierendenkonto über VPN und Labore bis zu den zentralen Servern
  - Schutzbedarf von Daten und Anwendungen (Prüfungen, Personal, Forschung, Lehre) und daraus abgeleitete Zonen: Verwaltung, Studierende, Labore, Server, Datenbanken, Gebäudetechnik, Gäste und eduroam, Fernwartung
  - Technik auf OpenBSD: VLANs, ein pf-Anker je Institut, Tabellen je Nutzergruppe, CARP und pfsync für zwei Firewalls
  - Anwendungen veröffentlichen: vorgeschalteter Webproxy, getrennte Datenbankzone, Verwaltung nur über einen Sprungrechner
  - Zugriff nach Rolle statt nach Standort: VPN-Gruppen mit zweitem Faktor, 802.1X, Grundgedanke von Zero Trust
  - WLAN mit eigener Anmeldung: 802.1X, RADIUS, eduroam; Gast-WLAN mit VLAN und pf; OpenBSD als Client und Zugangspunkt
  - Große Datenmengen: Science DMZ mit eigenen Schutzregeln neben der Firewall
  - Betrieb: Ausnahmen mit Ablaufdatum, Zuständigkeiten, schrittweise Einführung (erst protokollieren, dann sperren), Grenzen von pf
- Voraussetzungen: Kapitel @risiken, @firewalls-planen, @pf-einrichten, @pf-betreiben, @vpn, @wlan, @host-firewalls
- Übung: Fünf Zonen und zwei Institutsanker im Labor aufbauen, ein gestohlenes Studierendenkonto annehmen und mit nmap nachweisen, was von dort erreichbar ist; danach eine Firewall abschalten und prüfen, ob Verbindungen bestehen bleiben
- Diagramme: campus-zonen.svg zeigt Zonen und erlaubte Wege, weil sie als Text nicht mehr überschaubar sind; anker.svg zeigt, wer welchen Teil des Regelwerks pflegt; angriffsweg.svg zeigt den Weg der Fallstudie und die Stellen, an denen eine Trennung ihn unterbricht
- Umfang: 34 Seiten

### Server härten
- Datei: chapters/systeme-haerten/content/systeme-haerten.md
- Lernziel: Der Leser kann einen Server nach einer Checkliste härten und die Verbesserung messen.
- Inhalte: Angriffsfläche, Updates, minimale Rechte, `doas` und `sudo`, Mehr-Faktor-Anmeldung, SSH-Konfiguration, Prüfung mit Lynis, Host-Firewall auf Servern mit `nft` und `firewall-cmd`, Freigabe mit Gruppenrechten (Samba), Besonderheiten je System [PRÜFEN]
- Voraussetzungen: Kapitel @schluessel-und-zertifikate, @host-firewalls, @pf-einrichten
- Übung: Lynis vor und nach der Härtung ausführen und die Unterschiede begründen; auf `gast` mit nftables nur SSH aus dem LAN erlauben und aus zwei Zonen messen
- Diagramme: angriffsflaeche.svg vergleicht ein System vorher und nachher, weil der Effekt vieler kleiner Schritte sonst nicht sichtbar wird
- Umfang: 12 Seiten

### Datensicherung, die niemand löschen kann
- Datei: chapters/datensicherung/content/datensicherung.md
- Lernziel: Der Leser kann eine Datensicherung bauen, die ein Einbrecher auf dem Server nicht löschen kann, und die Rücksicherung beweisen.
- Inhalte: holen statt bringen, Konto mit nur lesendem Befehl (`rrsync`), Versionen mit `restic`, zweite Kopie mit `rest-server` (nur Hinzufügen), Rücksicherung ganzer Server, Datenbanken, ganze Maschinen mit `vzdump`
- Voraussetzungen: Kapitel @labor, @sicherung-buero, @schluessel-und-zertifikate, @pf-einrichten, @systeme-haerten
- Übung: Sicherung zwischen `web`, `tresor` und `fern` aufbauen, Daten zerstören, wiederherstellen und das Löschen der zweiten Kopie vergeblich versuchen
- Diagramme: sicherungsweg.svg zeigt, wer sich bei wem anmeldet und welche Wege es nicht gibt
- Umfang: 13 Seiten

### Zentrale Anmeldung und Administratorkonten
- Datei: chapters/zentrale-anmeldung/content/zentrale-anmeldung.md
- Lernziel: Der Leser kann Konten zentral verwalten und Administratorkonten so aufteilen, dass ein übernommener Arbeitsplatz nicht das ganze Netz öffnet.
- Inhalte: Verzeichnisdienst, LDAP, Kerberos, Active Directory, Entra ID; Ebenenmodell; Domäne mit Samba, Beitritt mit eigenem Konto, Anmeldung nach Gruppen; SSH-Schlüssel als Lücke; Notfallkonto, Sicherung der Domäne, Alarme; Proxmox mit persönlichen Konten; LAPS
- Voraussetzungen: Kapitel @labor, @kryptografie, @systeme-haerten, @datensicherung
- Übung: Domäne mit zwei Rechnern aufbauen, falsche Anmeldungen nachweislich ablehnen, ein Konto trotz SSH-Schlüssel wirksam sperren, den Ausfall überstehen
- Diagramme: ebenen.svg zeigt, welches Konto sich auf welcher Ebene anmelden darf
- Umfang: 13 Seiten

### Überwachen und erkennen
- Datei: chapters/ueberwachen/content/ueberwachen.md
- Lernziel: Der Leser kann Protokolle zentral sammeln und eine Alarmregel anlegen, die nachweislich auslöst.
- Inhalte: Was sich zu protokollieren lohnt, `syslogd`, Ereignisanzeige, einheitliches Protokoll von macOS [PRÜFEN]; Angriffserkennung im Netz (Suricata, Zeek) und auf Hosts (Wazuh); Normalzustand, Fehlalarme, Zeitabgleich, Aufbewahrung
- Voraussetzungen: Kapitel @netzverkehr-analysieren, @nmap, @pf-betreiben, @systeme-haerten
- Übung: Eine Regel für Portscans einrichten, mit nmap auslösen und die Schwelle anpassen, bis der Alltagsverkehr keinen Alarm mehr erzeugt
- Diagramme: protokollwege.svg zeigt den Weg vom Gerät zum Alarm; sensorplatz.svg vergleicht Sensoren vor und hinter der Firewall
- Umfang: 24 Seiten

### Schwachstellen und Warnmeldungen
- Datei: chapters/schwachstellen/content/schwachstellen.md
- Lernziel: Der Leser kann eine Warnmeldung lesen und begründet entscheiden, ob er sofort, später oder nicht handelt.
- Inhalte: CVE, CVSS und seine Grenzen, OpenBSD-Errata, Warnungen des BSI, Herstellerhinweise, Nachrichtenquellen, Datenbanken für Schwachstellen und Vorfälle, Schwachstellenscan mit Greenbone, Fehlalarme, Updateplan [PRÜFEN]
- Voraussetzungen: Kapitel @risiken, @nmap, @systeme-haerten
- Übung: Eine Labormaschine scannen, drei Funde von Hand bestätigen oder widerlegen und nach Risiko ordnen
- Diagramme: entscheidung.svg führt von der Meldung zur Maßnahme, weil mehrere Bedingungen zusammenwirken
- Umfang: 16 Seiten

### Webanwendungen und OWASP
- Datei: chapters/owasp/content/owasp.md
- Lernziel: Der Leser kann eine Webanwendung den zehn OWASP-Risiken zuordnen und je Risiko eine Gegenmaßnahme nennen.
- Inhalte: Was OWASP ist; alle zehn Kategorien der Top 10:2025 (A01 Broken Access Control, A02 Security Misconfiguration, A03 Software Supply Chain Failures, A04 Cryptographic Failures, A05 Injection, A06 Insecure Design, A07 Authentication Failures, A08 Software or Data Integrity Failures, A09 Security Logging and Alerting Failures, A10 Mishandling of Exceptional Conditions); Vorbeugung mit den Cheat Sheets; Testen mit dem Web Security Testing Guide 4.2; Anforderungen aus ASVS 5.0.0; ZAP
- Voraussetzungen: Kapitel @labor, @kryptografie, @netzverkehr-analysieren, @ueberwachen
- Übung: Die absichtlich verwundbare Anwendung OWASP Juice Shop als Podman-Container im Labor mit ZAP prüfen, zwei Funde einer Kategorie zuordnen und ihre Spuren im Protokoll suchen
- Diagramme: anfrageweg.svg zeigt eine Webanfrage vom Browser bis zur Datenbank und wo jedes der zehn Risiken entsteht
- Umfang: 24 Seiten

### Fremde Eingaben und Cookies
- Datei: chapters/fremde-eingaben/content/fremde-eingaben.md
- Lernziel: Der Leser kann zu jeder Eingabe sagen, wo sie zum Befehl werden könnte und welcher Schutz dorthin gehört, und er kann die Cookies einer Anwendung prüfen.
- Inhalte: Prüfen, umwandeln, bereinigen; Injection in SQL und NoSQL, Kommandozeile, Vorlagen, XML und gespeicherte Objekte, Protokolle, Mails, LDAP, Tabellen und KI-Modelle; Cookies und Sitzungen mit sicheren Einstellungen; XSS und Content Security Policy; CSRF, Clickjacking, offene Weiterleitung; SSRF, Pfadausbruch, hochgeladene Dateien
- Voraussetzungen: Kapitel @labor, @owasp
- Übung: Eine ungeschützte Testseite im Labor Schutz für Schutz absichern und jede Wirkung vorhersagen, danach die Cookies von Juice Shop ansehen
- Diagramme: empfaenger.svg ordnet jedem Empfänger Angriff und Schutz zu; csrf.svg zeigt, warum das Cookie allein nichts beweist; ssrf.svg zeigt die beiden Sperren hintereinander
- Umfang: 19 Seiten

### Angriffe im Labor simulieren
- Status: geschrieben ohne Anleitungen zum Eindringen
- Datei: chapters/angriffe-simulieren/content/angriffe-simulieren.md
- Lernziel: Der Leser kann einen Test planen, seine Grenzen festlegen und belegen, ob Schutz und Erkennung wirken.
- Inhalte: Penetrationstest und Angriffssimulation, Testplan, Umfang und Abbruchkriterien, MITRE ATT&CK als Landkarte; vier Szenarien mit Erkennung, Abwehr und Nachweis: Passwortraten, bekannte Schwachstelle, Bewegung zwischen Zonen, Datenabfluss; Testbericht
- Voraussetzungen: Kapitel @labor, @nmap, @pf-betreiben, @systeme-haerten, @ueberwachen, @schwachstellen
- Übung: Prüfen, ob ein Verbindungsversuch aus der DMZ ins LAN gesperrt und gemeldet wird, das erste fehlende Glied beheben und nachprüfen
- Diagramme: angriffskette.svg ordnet jedem Angriffsschritt Erkennung und Abwehr zu, weil so Lücken sofort auffallen
- Umfang: 24 Seiten

### Reagieren und verbessern
- Datei: chapters/reagieren/content/reagieren.md
- Lernziel: Der Leser kann nach einem Vorfall in der richtigen Reihenfolge handeln und besitzt einen Jahresplan.
- Inhalte: Vorfall erkennen, eindämmen, Spuren sichern, wiederherstellen, auswerten; Meldung nach dem BSI-Gesetz; Regelwerk für den Notfall; wiederkehrende Prüfungen für Server und Firewall
- Voraussetzungen: Kapitel @notfall, @pf-betreiben, @systeme-haerten, @ueberwachen
- Übung: Einen Vorfall am Tisch durchspielen; ein Regelwerk für den Notfall schreiben und im Labor laden
- Diagramme: ablauf.svg zeigt Schritte und Zuständigkeiten nebeneinander, weil im Ernstfall beides zugleich gebraucht wird
- Umfang: 8 Seiten

### Glossar
- Datei: chapters/glossar/content/glossar.md
- Lernziel: Der Leser kann jeden Begriff in einem Satz erklären und die Fundstelle im Buch finden.
- Inhalte: alle Begriffe des Buchs mit englischer Entsprechung, Erklärung und Kapitelverweis
- Voraussetzungen: keine
- Übung: Selbsttest mit zwanzig leicht verwechselbaren Begriffspaaren, nach Teilen geordnet, etwa Schwachstelle und Risiko
- Diagramme: keine, weil eine Begriffsliste dadurch nicht klarer wird
- Umfang: 16 Seiten

**Geschätzter Gesamtumfang: 615 Seiten**, nur zur Information.

## 2. Abdeckung der Pflichtinhalte

| Pflichtinhalt | Kapitel |
|---|---|
| Wichtige Begriffe im Text | @risiken, @netzwerk-und-kommandozeile, @kryptografie, @firewalls-planen (Grundlagen), sonst bei erster Verwendung |
| Glossar | @glossar |
| Grundwissen für den Alltag | @nichts-zu-holen, @ein-passwort, @eilige-mail, @dein-rechner, @dein-telefon, @pinnwand, @fotos-weg, @andere-wissen, @ist-passiert |
| Häufige Angriffe | @haeufige-angriffe; Abwehr in den dort genannten Kapiteln |
| Werkzeuge: Analyse | @netzverkehr-analysieren, @nmap, @schwachstellen |
| Werkzeuge: Überwachung | @pf-betreiben, @ueberwachen |
| Werkzeuge: Angriffssimulation | @owasp |
| nmap | @nmap; Anwendung in @firewalls-planen bis @hochschulnetz und @ueberwachen |
| Firewall von außen prüfen | @pf-einrichten, @pf-betreiben, @host-firewalls, @hochschulnetz |
| OWASP | @owasp |
| Fremde Eingaben, Injection, XSS, CSRF, SSRF, Cookies | @fremde-eingaben, Überblick in @owasp und @haeufige-angriffe |
| Schutzziele, Schutzbedarf, Schutzklassen | @risiken, @hochschulnetz |
| Grundschutz++, NIS-2 | @vorgaben |
| Datenschutz: DSGVO, BDSG, DSK, DSFA | @andere-wissen (eigene Rechte), @datenschutz, @vorgaben (DSFA); Meldepflichten in @notfall und @reagieren |
| TLS-Client-Zertifikate, GPG, YubiKey | @kryptografie, @schluessel-und-zertifikate |
| Firewall: Konzepte und Planung | @firewalls-planen, @hochschulnetz |
| Firewall: Einrichtung | @pf-einrichten, @hochschulnetz |
| Firewall: Betrieb | @pf-betreiben, @hochschulnetz |
| Firewall: Kommandozeile | @pf-einrichten, @pf-betreiben, @hochschulnetz (OpenBSD), @host-firewalls (Linux, Windows, macOS), @systeme-haerten (Server) |
| Datensicherung | @fotos-weg (zu Hause), @sicherung-buero und @buero-cloud (Büro), @datensicherung (Server) |
| Arbeitsplätze, Telefone, E-Mail | @arbeitsplaetze |
| Cloud-Dienste | @fotos-weg (zu Hause), @buero-cloud (Büro), @owasp (Prüfberichte) |
| Wo anfangen, Notfall, Notbetrieb | @ist-passiert (zu Hause), @notfall (Büro), @reagieren (Server) |
| Zentrale Anmeldung | @zentrale-anmeldung |
| VPN | @vpn, @hochschulnetz |
| WLAN | @pinnwand (zu Hause), @wlan, @hochschulnetz |
| Komplexe Netze (Hochschule) | @hochschulnetz |
| Kommandozeile Linux, Windows, macOS | @netzwerk-und-kommandozeile, @host-firewalls, @arbeitsplaetze, @systeme-haerten |
| SVG-Diagramme | @nichts-zu-holen bis @reagieren |

## 3. Getroffene Entscheidungen

1. **Umfang:** kein Seitenlimit. Kapitel @risiken bis @pf-betreiben entstanden zuerst, weil sie allein schon ein nutzbares Buch ergeben.
2. **Warnmeldungen (CVE, OpenBSD-Errata, BSI):** eigenes Kapitel @schwachstellen.
3. **pf auf macOS:** nur im Vergleich, `socketfilterfw` steht im Vordergrund.
4. **Laborplattform:** Proxmox VE für virtuelle Maschinen, Podman für Container.
5. **Grenzen des Themas:** Kapitel @reagieren (Reagieren), VPN und WLAN gehören dazu. Mobilgeräte stehen in @dein-telefon und @arbeitsplaetze, die Cloud in @buero-cloud. Eigene Server und Netze bei einem Cloud-Anbieter sind kein Thema.
6. **Reihenfolge:** erst Risiken, Recht und Datenschutz, dann Technik. Das gilt je Teil: Teil II beginnt mit den Kapiteln @risiken bis @datenschutz, Teil III mit @vorgaben und @labor.
7. **Große Netze:** eigenes Kapitel @hochschulnetz statt einer Erweiterung von Kapitel @host-firewalls.
8. **Anrede:** du.
9. **Grundschutz:** Grundschutz++ ist die Hauptfassung, das alte Kompendium wird nur noch eingeordnet.
10. **Datenschutz:** eigenes Kapitel @datenschutz vor der Technik, die Folgenabschätzung und das Standard-Datenschutzmodell in Kapitel @vorgaben.
11. **Drei Teile:** Einsteiger, kleines Büro, Administration. Zusammen sind es 41 Kapitel. Das Labor braucht nur Teil III. Die Beispiele in Teil II spielen im Büronetz 192.168.10.0/24.

## 4. Glossarbegriffe

- **Kapitel @ein-passwort:** Datenleck (data breach), Passwortmanager (password manager), Masterpasswort (master password), Zwei-Faktor-Anmeldung (two-factor authentication), Ersatzcode (recovery code), Passkey (passkey)
- **Kapitel @eilige-mail:** Phishing (phishing), Schockanruf (shock call), Codewort (code word), Sperr-Notruf (card blocking hotline)
- **Kapitel @dein-rechner:** Update (update), Administratorkonto (administrator account), Virenschutz (antivirus), Geräteverschlüsselung (device encryption), Wiederherstellungsschlüssel (recovery key)
- **Kapitel @dein-telefon:** Bildschirmsperre (screen lock), Berechtigung (permission), IMEI (International Mobile Equipment Identity), Zurücksetzen (factory reset)
- **Kapitel @fotos-weg:** Datensicherung (backup), Abgleich (synchronization), Onlinespeicher (cloud storage)
- **Kapitel @andere-wissen:** Cookie (cookie), Werbe-ID (advertising ID), Auskunft (right of access)
- **Kapitel @ist-passiert:** Rückbuchung (chargeback), Mail-Weiterleitung (mail forwarding), Identitätsdiebstahl (identity theft), Notfallkarte (emergency card)
- **Kapitel @pinnwand:** Router (router), WLAN (Wi-Fi), Heimnetz (home network), Gastnetz (guest network)
- **Kapitel @risiken:** Schutzziel (security objective), Vertraulichkeit (confidentiality), Integrität (integrity), Verfügbarkeit (availability), Authentizität (authenticity), Bedrohung (threat), Schwachstelle (vulnerability), Risiko (risk), Restrisiko (residual risk), Bedrohungsmodell (threat model), Gestaffelte Verteidigung (defense in depth)
- **Kapitel @erlaubnis:** Testerlaubnis (permission to test), Testumfang (scope), IS-Penetrationstest (penetration test)
- **Kapitel @vorgaben:** NIS-2 (NIS 2 Directive), Grundschutz++, IT-Grundschutz, Datenschutz-Folgenabschätzung (DPIA), Schwellwertanalyse (threshold analysis), SDM-Würfel (SDM cube), Referenzmaßnahmen-Katalog (catalogue of reference measures), Sollwert (target value)
- **Kapitel @labor:** Isoliertes Labor (isolated lab), Virtuelle Maschine (virtual machine), Sicherungspunkt (snapshot), Hypervisor (hypervisor), Container (container)
- **Kapitel @datenschutz:** siehe `chapters/glossar/scripts/glossary.txt`
- **Kapitel @netzwerk-und-kommandozeile:** OSI-Modell (OSI model), Port (port), Protokoll (protocol), TCP-Handshake (TCP handshake), UDP (UDP), Lauschender Dienst (listening service), Route (route), DNS (DNS), IPv6 (IPv6), Loopback (loopback)
- **Kapitel @kryptografie:** Symmetrische Verschlüsselung (symmetric encryption), Asymmetrische Verschlüsselung (asymmetric encryption), Hashfunktion (hash function), Salt (salt), Digitale Signatur (digital signature), Zertifikat (certificate), Zertifizierungsstelle (certificate authority, CA), Vertrauenskette (chain of trust), SNI (Server Name Indication), TLS (Transport Layer Security), Man-in-the-Middle-Angriff (man-in-the-middle attack), GPG (GNU Privacy Guard), OpenPGP, Fingerabdruck (fingerprint), Widerrufszertifikat (revocation certificate), S/MIME, Sicherheitsschlüssel (security key), YubiKey, FIDO2
- **Kapitel @schluessel-und-zertifikate:** SSH-Schlüssel (SSH key), Client-Zertifikat (client certificate), Gegenseitiges TLS (mutual TLS, mTLS), Sperrliste (certificate revocation list, CRL)
- **Kapitel @haeufige-angriffe:** Social Engineering (social engineering), Schadsoftware (malware), Erpressungssoftware (ransomware), ClickFix (ClickFix), Brute Force (brute force), Password Spraying (password spraying), Credential Stuffing (credential stuffing), ARP (Address Resolution Protocol), ARP-Spoofing (ARP spoofing), DNS-Spoofing (DNS spoofing), DNSSEC (DNS Security Extensions), Pufferüberlauf (buffer overflow), Zero-Day-Lücke (zero-day), Denial of Service (DoS), DDoS (distributed denial of service), Botnetz (botnet)
- **Kapitel @netzverkehr-analysieren:** Paket (packet), Mitschnitt (packet capture), Mitschnittfilter (capture filter), Anzeigefilter (display filter), Promiscuous Mode (promiscuous mode), Metadaten (metadata)
- **Kapitel @nmap:** Hosterkennung (host discovery), Portscan (port scan), SYN-Scan (SYN scan), Versionserkennung (version detection), Betriebssystemerkennung (OS detection), Nmap Scripting Engine (NSE), Gefilterter Port (filtered port), Bestandsverzeichnis (asset inventory)
- **Kapitel @firewalls-planen:** Paketfilter (packet filter), Zustandsverfolgung (stateful inspection), Application-Layer-Firewall (application-layer firewall), Default Deny (default deny), Zone (zone), DMZ (demilitarized zone), Netzsegmentierung (network segmentation), NAT (network address translation), Portweiterleitung (port forwarding), Regelmatrix (rule matrix)
- **Kapitel @pf-einrichten:** Regelwerk (ruleset), Makro (macro), Tabelle (table), Zustandstabelle (state table), Antispoofing (antispoofing), Adressfälschung (spoofing), uRPF (unicast reverse path forwarding), Paketweiterleitung (IP forwarding)
- **Kapitel @pf-betreiben:** Anker (anchor), pflog (pflog), Verbindungsgrenze (connection limit), Rückfallplan (rollback plan), CARP (Common Address Redundancy Protocol), pfsync (pfsync)
- **Kapitel @vpn:** VPN (virtual private network), Tunnel (tunnel), WireGuard (WireGuard), IPsec (IPsec), IKEv2 (Internet Key Exchange), Fernzugang (remote access), Standortkopplung (site-to-site VPN), Geteilter Tunnel (split tunneling), Mehr-Faktor-Authentisierung (multi-factor authentication)
- **Kapitel @wlan:** Portweiterleitung (port forwarding), UPnP (Universal Plug and Play), Zugangspunkt (access point), WPA2 (Wi-Fi Protected Access 2), WPA3 (Wi-Fi Protected Access 3), SAE (Simultaneous Authentication of Equals), Geschützte Verwaltungsrahmen (protected management frames), SSID (service set identifier), Falscher Zugangspunkt (evil twin)
- **Kapitel @host-firewalls:** Host-Firewall (host-based firewall), Profil (firewall profile), Gruppenrichtlinie (Group Policy), Laterale Bewegung (lateral movement)
- **Kapitel @arbeitsplaetze:** Chef-Betrug (CEO fraud), SPF (Sender Policy Framework), DKIM (DomainKeys Identified Mail), DMARC (Domain-based Message Authentication, Reporting and Conformance), BYOD (bring your own device), Arbeitsprofil (work profile), Geräteverwaltung (mobile device management (MDM))
- **Kapitel @sicherung-buero:** 3-2-1-Regel (3-2-1 rule), RPO (recovery point objective), RTO (recovery time objective), Deduplizierung (deduplication), Rücksicherung (restore), RAID (redundant array of independent disks), NAS (network attached storage)
- **Kapitel @buero-cloud:** Geteilte Verantwortung (shared responsibility), Mandant (tenant), Verwaltungskonto (administrator account), Notfallkonto (emergency access account, break-glass account), Sicherheitsstandards (security defaults), App-Berechtigung (app consent, OAuth), Gerätecode (device code), Gastkonto (guest account), Data Act
- **Kapitel @notfall:** Notbetrieb (fallback operation), USV (uninterruptible power supply)
- **Kapitel @hochschulnetz:** 802.1X (IEEE 802.1X), RADIUS (Remote Authentication Dial-In User Service), VLAN (virtual LAN), Sprungrechner (jump host), Vorgeschalteter Webproxy (reverse proxy), Science DMZ, Zero Trust (zero trust), Ausnahme mit Ablaufdatum (time-limited exception), Delegierte Regelpflege (delegated administration)
- **Kapitel @systeme-haerten:** nftables (nftables), Härtung (hardening), Angriffsfläche (attack surface), Minimale Rechte (least privilege), Rechteausweitung (privilege escalation), Setgid (setgid)
- **Kapitel @datensicherung:** Nur-Hinzufügen (append-only)
- **Kapitel @zentrale-anmeldung:** LAPS (Local Administrator Password Solution), Verzeichnisdienst (directory service), Domäne (domain), Domänencontroller (domain controller), Active Directory (Active Directory, AD), Kerberos (Kerberos), Ebenenmodell (tier model)
- **Kapitel @ueberwachen:** Protokollierung (logging), Angriffserkennung (intrusion detection, IDS), Angriffsverhinderung (intrusion prevention, IPS), SIEM (SIEM), Signatur (detection signature), Normalzustand (baseline), Fehlalarm (false positive), Übersehener Angriff (false negative), Zeitabgleich (time synchronization)
- **Kapitel @schwachstellen:** CVE (CVE), EUVD (European Vulnerability Database), CVSS (CVSS), KEV (Known Exploited Vulnerabilities), EPSS (Exploit Prediction Scoring System), Warnmeldung (advisory), Errata (errata), CERT (Computer Emergency Response Team), Schwachstellenscan (vulnerability scan), Updateplan (patch management)
- **Kapitel @owasp:** OWASP (OWASP), Zugriffskontrolle (access control), Injection (injection), Cross-Site-Scripting (cross-site scripting), Fehlkonfiguration (security misconfiguration), Software-Lieferkette (software supply chain), Unsicherer Entwurf (insecure design), Sitzung (session), ASVS (ASVS)
- **Kapitel @fremde-eingaben:** Eingabeprüfung (input validation), Ausgabeumwandlung (output encoding), Bereinigung (sanitization), Befehlsinjektion (command injection), Prompt Injection, SameSite, HttpOnly, Content Security Policy (CSP), CSRF (cross-site request forgery), CSRF-Token (CSRF token), Herkunft (origin), Clickjacking, Offene Weiterleitung (open redirect), SSRF (server-side request forgery), Pfadausbruch (path traversal)
- **Kapitel @angriffe-simulieren:** Penetrationstest (penetration test), Angriffssimulation (attack simulation), Exploit (exploit), Abbruchkriterium (stop criterion), Angriffskette (kill chain), MITRE ATT&CK (MITRE ATT&CK), Passwortraten (password guessing), Datenabfluss (exfiltration)
- **Kapitel @reagieren:** Sicherheitsvorfall (security incident), Eindämmung (containment), Beweissicherung (evidence preservation), Nachbereitung (lessons learned)

- **Ergänzt:** Schutzbedarf, Schutzklasse, Sicherheitsstufe (Kapitel @risiken), Kapselung, PDU, MAC-Adresse und Gateway (Kapitel @netzwerk-und-kommandozeile), SNI (Kapitel @kryptografie), SSID (Kapitel @wlan), RADIUS (Kapitel @hochschulnetz), Gruppenrichtlinie (Kapitel @host-firewalls), RPO und RTO (Kapitel @sicherung-buero), Backport (Kapitel @schwachstellen), SBOM (Kapitel @owasp), Begriffe zum Datenschutz (Kapitel @datenschutz), Begriffe zu GPG und YubiKey (Kapitel @kryptografie), Begriffe zu Client-Zertifikaten (Kapitel @schluessel-und-zertifikate), IS-Webcheck und C5 (Kapitel @owasp). Die gepflegte Liste ist `chapters/glossar/scripts/glossary.txt`.

## 5. Werkzeuge

Alle Versionen werden beim Schreiben des jeweiligen Kapitels geprüft.

| Werkzeug | Gruppe | Zweck | Systeme | Lizenz | Kapitel |
|---|---|---|---|---|---|
| nmap | Analyse | Hosts, Ports, Dienste finden | Linux, Windows, macOS, OpenBSD | NPSL | @nmap |
| tcpdump | Analyse | Mitschnitt auf der Kommandozeile | Linux, macOS, OpenBSD | BSD | @netzverkehr-analysieren |
| Wireshark, tshark | Analyse | Mitschnitte auswerten | Linux, Windows, macOS | GPL | @netzverkehr-analysieren |
| Lynis | Analyse | Systemhärtung prüfen | Linux, macOS, OpenBSD [PRÜFEN] | GPL | @systeme-haerten |
| Greenbone Community Edition | Analyse | Schwachstellen suchen | Linux [PRÜFEN] | [PRÜFEN] | @schwachstellen |
| OpenSSL | Analyse | Zertifikate und TLS prüfen, eigene Zertifizierungsstelle | alle vier; auf OpenBSD LibreSSL [PRÜFEN] | [PRÜFEN] | @kryptografie, @schluessel-und-zertifikate |
| GnuPG (gpg) | Kryptografie | Dateien und E-Mails verschlüsseln und signieren | Linux, Windows (Gpg4win), macOS, OpenBSD | GPL | @kryptografie |
| ykman | Kryptografie | YubiKey einrichten | [PRÜFEN] | [PRÜFEN] | @schluessel-und-zertifikate |
| restic, rest-server | Datensicherung | Verschlüsselte Versionen, zweite Kopie nur zum Hinzufügen | Linux, Windows, macOS, OpenBSD; hier Debian | BSD | @sicherung-buero, @datensicherung |
| Samba | Anmeldung | Domänencontroller, Freigaben | Linux | GPL | @systeme-haerten, @zentrale-anmeldung |
| pflog, pflogd | Überwachung | Entscheidungen von pf aufzeichnen | OpenBSD | [PRÜFEN] | @pf-betreiben |
| syslogd | Überwachung | Protokolle sammeln | OpenBSD; Linux mit Varianten [PRÜFEN] | [PRÜFEN] | @ueberwachen |
| Suricata | Überwachung | Angriffe im Netzverkehr erkennen | [PRÜFEN] | [PRÜFEN] | @ueberwachen |
| Zeek | Überwachung | Netzverkehr als Ereignisse protokollieren | [PRÜFEN] | BSD | @ueberwachen |
| Wazuh | Überwachung | Hosts überwachen, Alarme auswerten | Agenten: Linux, Windows, macOS [PRÜFEN] | GPLv2 [PRÜFEN] | @ueberwachen |
| ZAP | Angriffssimulation | Webanwendungen testen | Linux, Windows, macOS [PRÜFEN] | Apache 2.0 [PRÜFEN] | @owasp |
| OWASP Juice Shop | Angriffssimulation | Verwundbare Übungsanwendung | [PRÜFEN] | [PRÜFEN] | @owasp |
| pf, pfctl | Firewall | Paketfilter, Hauptbeispiel | OpenBSD; abweichend FreeBSD, macOS | [PRÜFEN] | @pf-einrichten, @pf-betreiben |
| ufw | Firewall | Paketfilter steuern | Linux | [PRÜFEN] | @host-firewalls |
| nft, firewall-cmd | Firewall | Paketfilter steuern | Linux | [PRÜFEN] | @systeme-haerten |
| New-NetFirewallRule, netsh advfirewall | Firewall | Windows-Firewall steuern | Windows | Teil von Windows | @host-firewalls |
| socketfilterfw | Firewall | Application Firewall steuern | macOS | Teil von macOS | @host-firewalls |
| wg, ifconfig | VPN | WireGuard-Tunnel | OpenBSD; Clients für Linux, Windows, macOS [PRÜFEN] | [PRÜFEN] | @vpn |
| iked, ikectl | VPN | IPsec mit IKEv2 | OpenBSD | [PRÜFEN] | @vpn |
| Proxmox VE | Labor | Virtuelle Maschinen und Labornetze | eigener Server (x86-64; Arm nur auf ausgewählter Serverhardware) | [PRÜFEN] | @labor |
| Podman | Labor | Verwundbare Übungsanwendungen als Container | Linux | [PRÜFEN] | @labor, @owasp |

## 6. Zusätzliche Quellen für Kapitel @hochschulnetz

- Berliner Hochschule für Technik: Post-Mortem-Bericht zum Akira-Cyberangriff, 29. April 2024, <https://bht-berlin.de/fileadmin/oe/hrz/akira-post-mortem.pdf>
- BSI IT-Grundschutz-Kompendium, Bausteine NET.1.1 (Netzarchitektur und -design) und NET.3.2 (Firewall) (Edition 2023)
- NIST SP 800-207: Zero Trust Architecture, August 2020, <https://csrc.nist.gov/pubs/sp/800/207/final>
- Dart u. a.: The Science DMZ. A Network Design Pattern for Data-Intensive Science, <https://escholarship.org/uc/item/9h875207>
- OpenBSD PF User's Guide: Anker <https://www.openbsd.org/faq/pf/anchors.html>, CARP und pfsync <https://www.openbsd.org/faq/pf/carp.html>
