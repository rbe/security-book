# IT-Sicherheit für das eigene Netz

Ein deutschsprachiges Buch für Administratoren und technisch versierte Leser in Hochschulen, kleinen Firmen und Heimlaboren. Das Hauptbeispiel ist pf auf OpenBSD, dazu kommen Linux, Windows und macOS.

## Stand

- Alle 24 Kapitel sind geschrieben. Kapitel 22 behandelt Planung, Nachweis und Bericht, aber keine Anleitungen zum Eindringen. Auch Kapitel 6 erklärt Angriffe nur so weit, wie es die Abwehr braucht. Die Übung von Kapitel 22 ist noch nicht im Labor durchgespielt.
- Mit `[PRÜFEN: ...]` markierte Stellen sind noch nicht bestätigt. `make open-marks` listet sie auf. Zurzeit gibt es keine.
- Die Beispiele für OpenBSD (pf, httpd, WireGuard, CARP und pfsync) liefen auf OpenBSD 8.0 in virtuellen Maschinen. Was dabei nicht geprüft wurde, steht jeweils unter „Zum Stand“ am Kapitelanfang.
- Proxmox VE 9.3 lief in einer virtuellen Maschine, nicht auf einem eigenen Server.
- Die Befehle für den YubiKey (Kapitel 5) sind mit den Handbüchern abgeglichen, aber nicht mit einem Gerät ausgeführt.
- Die Befehle für Windows (Kapitel 4, 14, 16 und 19) liefen auf Windows 11 und Windows Server 2025, die für macOS auf macOS 26, jeweils auf Testmaschinen von GitHub. Kapitel 16 lief nur auf Windows 11. Was dort nicht ausprobiert ist, steht am Ende des Kapitels.
- Datensicherung und zentrale Anmeldung (Kapitel 17 und 18) liefen in Containern, nicht im Labor auf Proxmox VE.
- Die rechtlichen Abschnitte (Kapitel 2, 3 und 23) sind nicht juristisch geprüft.
- Vor jeder Veröffentlichung neu nachsehen: Reform von § 202a StGB (Kapitel 2) und drei Vorhaben in Kapitel 3: Digital Omnibus zur DSGVO, Omnibus IV (Verzeichnis der Verarbeitungstätigkeiten) und Streichung von § 38 BDSG. Keines war im Dezember 2026 in Kraft.

## Bauen

Nötig sind nur `make` und [Podman](https://podman.io). Alle anderen Werkzeuge (pandoc, XeLaTeX, `rsvg-convert`, Python, Schriften) stecken in einem Container-Image, das `Containerfile` beschreibt. Auf macOS und Windows braucht Podman eine laufende Linux-Maschine: einmal `podman machine init`, danach `podman machine start`.

Der erste Aufruf baut das Image. Das dauert einige Minuten und belegt rund 1 GB. Danach arbeitet der Bau ohne Netz.

```console
$ make            # HTML, Word, LibreOffice und PDF nach build/
$ make pdf        # nur ein Format
$ make check      # Bilder prüfen
$ make open-marks # offene Prüfstellen anzeigen
$ make diagrams   # Diagramme neu zeichnen
$ make glossary   # Glossar neu erzeugen
$ make image      # nur das Image bauen
$ make help       # alle Ziele
```

`make release` bricht ab, solange noch Prüfstellen offen sind.

Das Image beruht auf Ubuntu 26.04 LTS mit den normalen Paketen dieser Version. Damit bleiben die Versionen von pandoc und LaTeX gleich, und Ubuntu liefert nur Fehlerkorrekturen nach. Wer sie holen will, löscht das Image und ruft `make image` auf. Nach jeder Änderung am `Containerfile` baut `make` ein neues Image. Alte Images zeigt `podman images`, `podman rmi` löscht sie.

Mit `make RUN=` laufen stattdessen die Werkzeuge, die auf dem Rechner installiert sind.

## Aufbau

Alles, was zu einem Kapitel gehört, liegt in einem Verzeichnis:

```text
chapters/10-pf-einrichten/
├── content/10-pf-einrichten.md    Text mit Übung, Kontrollfragen und Quellen
├── images/                        Diagramme, im Text als ../images/router.svg verlinkt
└── scripts/diagrams.py            zeichnet die Diagramme dieses Kapitels
```

| Pfad | Inhalt |
|---|---|
| `chapters/01-*` bis `chapters/24-*` | Die Kapitel. Das Buch folgt der Nummer am Anfang des Namens |
| `Containerfile` | Das Image mit allen Werkzeugen für den Bau |
| `00-buchplan.md` | Buchplan, wird nicht ins Buch übernommen |
| `drafts/` | Entwürfe für neue Kapitel. Sie sind noch nicht Teil des gebauten Buchs |
| `prompts/` | Prompts, mit denen sich das Buch nachbauen lässt |
| `tools/` | Was alle Kapitel gemeinsam nutzen: Filter, Formatvorlagen, Zeichenhilfe `svg.py` |

Skripte sind durchgehend englisch, mit Namen, Kommentaren und Meldungen. Texte, die im Buch erscheinen, bleiben deutsch, auch wenn sie in einem Skript stehen.

Zwei Dateigruppen werden erzeugt und nicht von Hand geändert:

- Diagramme ab Kapitel 3: `scripts/diagrams.py` im Kapitel ändern, dann `make diagrams`. Die Diagramme der Kapitel 1 und 2 sind von Hand gezeichnet.
- Das Glossar (Kapitel 24): `chapters/24-glossar/scripts/glossary.txt` ändern, dann `make glossary`. Das Skript prüft, ob die Begriffe zu den Kapiteln passen.
