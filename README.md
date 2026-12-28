# IT-Sicherheit für das eigene Netz

Ein deutschsprachiges Buch in drei Teilen: „Sicher im Alltag“ für alle, die Rechner, Telefon und WLAN benutzen, „Das kleine Büro“ und „Netze und Server“ für Administratoren und technisch versierte Leser in Hochschulen, kleinen Firmen und Heimlaboren. Das Hauptbeispiel ist pf auf OpenBSD, dazu kommen Linux, Windows und macOS.

Das Buch bekommt zwei Ausgaben aus diesem Repository: Englisch wird die Quelle, Deutsch die Übersetzung. Bisher ist nur der deutsche Text da. Solange ein Kapitel nicht übersetzt ist, zeigt die englische Ausgabe den deutschen Text mit einem Hinweis.

## Stand

- Alle Kapitel sind geschrieben. Das Labor (Kapitel `lab`) braucht nur Teil III.
- Die Anleitungen in Teil I folgen BSI, Polizei und Verbraucherzentrale. Mit echten Telefonen, privaten Rechnern, einem Router und Konten bestimmter Anbieter sind sie nicht ausprobiert.
- Kapitel `simulating-attacks` behandelt Planung, Nachweis und Bericht, aber keine Anleitungen zum Eindringen. Auch Kapitel `common-attacks` erklärt Angriffe nur so weit, wie es die Abwehr braucht. Die Übung von Kapitel `simulating-attacks` ist noch nicht im Labor durchgespielt.
- Mit `[CHECK: ...]` markierte Stellen in den Kapiteln sind noch nicht bestätigt. `make open-marks` listet sie auf. Zurzeit gibt es keine.
- Die Beispiele für OpenBSD (pf, httpd, WireGuard, CARP und pfsync) liefen auf OpenBSD 8.0 in virtuellen Maschinen. Was in einem Kapitel ausprobiert wurde und was nicht, steht immer am Anfang unter „Zum Stand“.
- Die Tests dazu liegen beim Kapitel in `tests/` und lassen sich wiederholen (Abschnitt [Testen](#testen)). Kapitel `lab` hat keine, weil sie einen Rechner mit Proxmox VE bräuchten.
- Die Ausgaben von `nmap` und `ufw` in Teil II stammen aus einem Nachbau des Büronetzes mit Netzwerk-Namensräumen auf Debian 13. Einrichtung und Messung aus Kapitel `wifi` sind an keinem echten Router ausprobiert.
- Die DNS-Filter und die Browser-Erweiterung (Kapitel `your-phone`, `what-others-know` und `wifi`) sind nicht auf echten Telefonen und an keinem echten Router ausprobiert. DNSSEC-Prüfung und Sperrliste in `unbound` liefen auf OpenBSD 8.0 mit einer eigenen Übungszone.
- Die Kästen „Dasselbe mit nftables“ liefen auf Debian 13 zwischen nachgebildeten Netzen, das Grundregelwerk auch mit den Werkzeugen von Alpine. Ein ganzes Alpine wurde nicht gestartet.
- Proxmox VE 9.3 lief in einer virtuellen Maschine, nicht auf einem eigenen Server.
- Die Befehle für den YubiKey (Kapitel `cryptography` und `keys-and-certificates`) sind mit den Handbüchern abgeglichen, aber nicht mit einem Gerät ausgeführt.
- Die Befehle für Windows (Kapitel `network-and-command-line`, `host-firewalls`, `workplaces`, `office-backup` und `monitoring`) liefen auf Windows 11 oder Windows Server 2025, die für macOS auf macOS 26, jeweils auf Testmaschinen von GitHub. LAPS (Kapitel `central-login`) ist nicht ausprobiert.
- Ein echtes NAS, USB-Platten im Wechsel und Telefone mit Arbeitsprofil oder Geräteverwaltung (Kapitel `workplaces` und `office-backup`) sind nicht ausprobiert. Die Freigabe für das NAS lief im Nachbau des Büronetzes.
- Kapitel `office-cloud` beruht auf den Anleitungen von Microsoft und Google. In einem echten Büro bei einem der beiden ist nichts davon ausprobiert.
- Kapitel `confining-services` lief auf einer Testmaschine mit Debian 13, nicht im Labor auf Proxmox VE. Die Firewall von Proxmox VE ist nur nachgelesen.
- Kapitel `web-proxy` lief auf einer einzelnen Testmaschine mit Debian 13, nicht im Labor auf Proxmox VE. Der Virenscanner hatte nur eine eigene Erkennungsregel, der zweite Faktor ist nicht ausprobiert.
- Kapitel `own-scripts` und `rented-servers` liefen auf einer Testmaschine mit Debian 13, nicht im Labor auf Proxmox VE und nicht bei einem Cloud-Anbieter.
- Kapitel `online-shop` enthält ein Modell mit erfundenen Kunden, das auf Debian 13 lief. Ein fertiges Shop-Programm und ein echter Zahlungsdienst sind nicht ausprobiert.
- Kapitel `kubernetes` lief mit K3s auf einer einzelnen Testmaschine, nicht im Labor auf Proxmox VE.
- Datensicherung und zentrale Anmeldung (Kapitel `server-backup` und `central-login`) liefen in einem Nachbau, nicht im Labor auf Proxmox VE.
- Die Übungsseite aus Kapitel `untrusted-input` lief mit Firefox 153 ESR und Chromium 159 in einem Nachbau, nicht im Labor auf Proxmox VE. Safari ist nicht geprüft.
- Die rechtlichen Abschnitte (Kapitel `permission`, `data-protection`, `office-cloud`, `requirements`, `emergency`, `untrusted-input`, `web-proxy`, `online-shop` und `responding`) sind nicht juristisch geprüft.
- Vor jeder Veröffentlichung neu nachsehen: Schritt 5 in [`prompts/book.md`](prompts/book.md) listet Gesetze, Fristen, Preise und Versionen auf, die sich im Dezember 2026 gerade änderten.

## Bauen

Nötig sind nur `make` und [Podman](https://podman.io). Alle anderen Werkzeuge (pandoc, XeLaTeX, `rsvg-convert`, Python, Schriften) stecken in einem Container-Image, das `Containerfile` beschreibt. Auf macOS und Windows braucht Podman eine laufende Linux-Maschine: einmal `podman machine init`, danach `podman machine start`.

Der erste Aufruf baut das Image. Das dauert einige Minuten und belegt rund 1 GB. Danach arbeitet der Bau ohne Netz.

```console
$ make            # beide Ausgaben als HTML, Word, LibreOffice und PDF nach build/, dazu ein PDF je Teil
$ make en         # nur die englische Ausgabe: build/it-security.*
$ make de         # nur die deutsche Ausgabe: build/it-security-de.*
$ make pdf        # nur ein Format, in beiden Sprachen
$ make parts      # ein PDF je Teil, jeweils mit einem Glossar seiner Begriffe
$ make check      # Kapitel, Quellen, Bilder und erzeugte Dateien prüfen
$ make status     # welche Kapitel noch in einer Sprache fehlen oder hinterher sind
$ make open-marks # offene Prüfstellen anzeigen
$ make diagrams   # Diagramme neu zeichnen
$ make glossary   # Glossar neu erzeugen
$ make test LABEL=vpn  # die Tests eines Kapitels ausführen
$ make image      # nur das Image bauen
$ make help       # alle Ziele
$ make -j4        # alles, vier Formate gleichzeitig
```

`make release` bricht ab, solange noch Prüfstellen offen sind oder Übersetzungen fehlen. `make release LANGS=en` baut nur die englische Ausgabe und achtet nur auf die Prüfstellen.

Das Image beruht auf Ubuntu 26.04 LTS mit den normalen Paketen dieser Version. Damit bleiben die Versionen von pandoc und LaTeX gleich, und Ubuntu liefert nur Fehlerkorrekturen nach. Wer sie holen will, löscht das Image und ruft `make image` auf. Nach jeder Änderung am `Containerfile` baut `make` ein neues Image. Alte Images zeigt `podman images`, `podman rmi` löscht sie.

Mit `make RUN=` laufen stattdessen die Werkzeuge, die auf dem Rechner installiert sind.

## Testen

Jedes Kapitel, dessen Einrichtung sich nachbauen lässt, hat Tests in `tests/`. Sie nehmen Befehle, Dateien und Tabellen aus dem Text des Kapitels und vergleichen das Ergebnis mit dem, was dort steht. So fällt auf, wenn eine neue Version von OpenBSD oder Debian etwas ändert oder wenn jemand den Text ändert und den Befehl dabei beschädigt.

```console
$ make test LABEL=vpn                          # ein Kapitel
$ make test LABEL="setting-up-pf running-pf" # mehrere
$ make test                                    # alle, das dauert Stunden
$ make test LABEL=vpn OPENBSD=8.1              # mit einer anderen Version von OpenBSD
```

| Datei | Läuft auf |
|---|---|
| `debian.sh` | Debian 13 in einem Container, in dem jeder Rechner des Büronetzes ein Netzwerk-Namensraum ist |
| `lab.sh` | demselben Container, dazu `fw` mit OpenBSD und bei Bedarf ein Debian-Server als virtuelle Maschinen |
| `windows.ps1` | Windows 11 oder Windows Server 2025 |
| `macos.sh` | macOS 26 |

Der Kommentar am Anfang jeder Datei sagt, was sie nachweist und was nicht. `debian.sh` und `lab.sh` ändern nichts an deinem Rechner. Ihr Container braucht `--privileged`, weil er eigene Netze anlegt. Beim ersten Mal lädt er OpenBSD vom offiziellen Server, prüft die Signatur und installiert es ohne Rückfragen. Mit KVM dauert das einige Minuten, ohne KVM rund zehn Minuten. Die fertigen Platten bleiben in `build/lab/`. Ausprobiert ist das auf einem Linux-Rechner mit x86-64, auf ARM und auf macOS nicht. Hinter einem Proxy gibt `PODMAN_OPTIONS` dem Container weitere Optionen mit, etwa ein eigenes Zertifikat.

Die Dateien für Windows und macOS legen Konten an und ändern die Firewall. Starte sie nur auf einem Rechner, den du danach wegwirfst, zum Beispiel auf einer Testmaschine von GitHub:

```console
PS> ./tools/lab/run.ps1 -Label host-firewalls -Throwaway
$ ./tools/lab/run.sh host-firewalls --throwaway
```

## Aufbau

Alles, was zu einem Kapitel gehört, liegt in einem Verzeichnis:

```text
chapters/setting-up-pf/
├── content/setting-up-pf.md       englischer Text mit Übung, Kontrollfragen und Quellen
├── content/setting-up-pf.de.md    deutscher Text
├── images/                        Diagramme: router.svg und router.de.svg
├── scripts/diagrams.py            zeichnet die Diagramme dieses Kapitels
├── scripts/diagrams.de.txt        die deutschen Wörter darin, sobald es den englischen Text gibt
└── tests/lab.sh                   prüft die Befehle dieses Kapitels
```

| Pfad | Inhalt |
|---|---|
| `chapters/` | Die Kapitel, je eines in einem Verzeichnis |
| `chapters/order.txt` | Reihenfolge der Kapitel und die Teile des Buchs |
| `metadata*.yaml` | Titel beider Ausgaben und Einstellungen für die Formate |
| `Containerfile` | Das Image mit allen Werkzeugen für den Bau |
| `ROADMAP.md` | Ideen für weitere Themen, wird nicht ins Buch übernommen |
| `prompts/` | Prompts, mit denen sich das Buch nachbauen lässt, und der Buchplan `plan.md` |
| `tools/` | Was alle Kapitel gemeinsam nutzen: Filter, Formatvorlagen, Zeichenhilfe `svg.py`, Prüfungen `check.py` und `translation.py` |
| `tools/lab/` | Was die Tests gemeinsam nutzen: Container-Image, virtuelle Maschinen, Vergleiche |

### Reihenfolge, Teile und Nummern

Die Reihenfolge der Kapitel und ihre Teile stehen in `chapters/order.txt`. In den Texten stehen keine Nummern, erst der Bau zählt:

| Im Text | Im Buch |
|---|---|
| `Kapitel @wifi` | Nummer des Kapitels in `chapters/wifi/` |
| `Abschnitt @separating-what-comes-behind-it` | Nummer des Abschnitts mit der Überschrift „Dahinter trennen“ |
| `Abbildung @wifi-zones` | Nummer der Abbildung `wifi-zones.svg` |

Die Namen sind englisch. Ein Abschnitt nennt seinen in der Überschrift: `## Dahinter trennen {#separating-what-comes-behind-it}`.

Wer ein Kapitel verschiebt, ändert nur seine Zeile in `order.txt` und ruft danach `make diagrams` auf, weil zwei Diagramme Kapitelnummern zeigen. `make check` erinnert daran. Bei einem unbekannten oder mehrdeutigen Verweis bricht der Bau ab.

Skripte sind durchgehend englisch, mit Namen, Kommentaren und Meldungen. Texte, die im Buch erscheinen, bleiben deutsch, auch wenn sie in einem Skript stehen.

Zwei Dateigruppen werden erzeugt und nicht von Hand geändert:

- Diagramme: `scripts/diagrams.py` im Kapitel ändern, dann `make diagrams`. Nur die Diagramme der Kapitel `risks` und `lab` sind von Hand gezeichnet.
- Das Glossar: `chapters/glossary/scripts/glossary.txt` ändern, dann `make glossary`. Das Skript prüft, ob die Begriffe zu den Kapiteln passen.
