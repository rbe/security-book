# Eigene Skripte, die nichts verraten

**Lernziel:** Nach diesem Kapitel kannst du ein eigenes Skript so schreiben und betreiben, dass es keine Geheimnisse verrät, bei einem Fehler anhält, nur die nötigen Rechte hat und fremden Code erst nach einer Prüfung ausführt.

**Voraussetzungen:** Kapitel @hardening-servers und @confining-services. Für die Übung brauchst du die Maschine `web` aus Kapitel @lab.

> **Zum Stand:** Alle Befehle liefen im Dezember 2026 auf Debian 13, nicht im Labor auf Proxmox. Der Empfänger war ein kleines Testprogramm auf derselben Maschine.

## Vierzehn Zeilen vom Vorgänger {#fourteen-lines-from-the-predecessor}

„Das läuft seit Jahren“, hatte der frühere Dienstleister gesagt. Jonas öffnet `/usr/local/bin/report.sh` zum ersten Mal. Jede Nacht schickt es eine Übersicht des Servers an ein Portal.

In Zeile 3 steht das Passwort des Portals. In Zeile 6 lädt das Skript ein Hilfsprogramm aus dem Internet und führt es sofort aus, als `root`. In Zeile 11 löscht es alte Berichte aus einem Ordner, dessen Name in einer Variablen steht. Lesen darf die Datei jeder, der sich am Server anmelden kann.

Niemand hat hier programmiert, hätte der Dienstleister gesagt. Es sei doch nur ein Skript. Es hat aber ein Passwort, ein Netz und die Rechte von `root`. Ein Angreifer braucht nicht mehr.

Dieses Kapitel macht aus Leuten, die Server betreiben, keine Softwareentwickler. Es behandelt die paar Dutzend Zeilen, die jede Verwaltung irgendwann selbst schreibt. Wie du mit Eingaben von Fremden umgehst, steht in Kapitel @untrusted-input.

## Wohin mit dem Passwort? {#where-does-the-password-go}

Ein Skript, das nachts allein läuft, kann niemanden fragen. Das Geheimnis muss irgendwo liegen. Entscheidend ist, wer es dort sieht:

| Ort | Wer liest mit? |
|---|---|
| im Skript selbst | alle, die das Skript lesen dürfen, dazu jede Sicherung und jede Kopie |
| in Git | alle, die das Projekt je bekommen, auch nach dem Löschen der Zeile |
| als Argument eines Befehls | **jeder** angemeldete Benutzer, solange der Befehl läuft |
| in einer Umgebungsvariablen | alle Programme, die das Skript startet, und manche Fehlerberichte |
| in einer Datei mit Rechten `600` | der Besitzer und `root` |
| als Credential von systemd | nur dieser eine Dienst, solange er läuft |

![Vorher steht das Passwort im Skript und in der Prozessliste, nachher reicht systemd es nur dem einen Dienst](../images/path-of-the-secret.de.svg)

*Abbildung: Derselbe Bericht, zwei Wege für das Geheimnis.*

Die dritte Zeile überrascht die meisten. Die Liste der laufenden Programme ist auf Linux für alle sichtbar, samt Argumenten:

```console {on="web, Debian 13"}
$ ps -eo user,args | grep passwor[t]
root     /bin/sh /usr/local/bin/report.sh --password=secret
```

**Credentials** sind der saubere Weg für Dienste. Die Datei gehört `root`. systemd legt dem Dienst beim Start eine Kopie in einen eigenen Ordner und nennt ihm den Weg in `$CREDENTIALS_DIRECTORY`. Der Dienst kann das Original selbst nicht öffnen.

> **Ein Geheimnis, das einmal in Git stand, ist verbrannt.** Die alte Fassung bleibt in der Geschichte. Sperre es beim Anbieter und erzeuge ein neues. Erst danach räumst du auf.

Wenn du die Wahl hast, nimm kein Passwort eines Menschen, sondern ein Zugriffszeichen (token) nur für dieses Skript, mit möglichst wenigen Rechten und einem Ablaufdatum. Trage es in dein Verzeichnis ein (Abschnitt @a-register-of-keys-and-certificates).

## Fehler, die einfach weiterlaufen {#errors-that-simply-carry-on}

Eine Shell macht nach einem Fehler mit der nächsten Zeile weiter. Bei einer Sicherung oder beim Löschen ist das die schlechteste aller Möglichkeiten.

| Ohne Vorsorge | Was geschieht | Abhilfe |
|---|---|---|
| `rm -r $TARGTE/old`, vertippt statt `$TARGET` | aus der leeren Variablen wird `rm -r /old` | `set -u`: Unbekannte Variablen brechen ab |
| `cd /srv/report; rm *`, Ordner fehlt | gelöscht wird, wo du gerade bist | `set -e`: Der erste Fehler bricht ab |
| `make-backup \| gzip > x.gz` | `make-backup` scheitert, `gzip` meldet Erfolg | `set -o pipefail` |
| `ls $file` bei „Plan North.pdf“ | zwei Dateien, `Plan` und `North.pdf` | Anführungszeichen: `"$file"` |
| `/tmp/report` als fester Name | jemand anderes legt die Datei vorher an | `mktemp` |
| der Auftrag startet, während der letzte Lauf noch arbeitet | zwei Läufe schreiben in dieselben Dateien | `flock` |

Aus den ersten drei Zeilen wird ein Kopf, der in jedes Skript gehört:

```bash {on="web, Debian 13, Bash"}
#!/bin/bash
set -euo pipefail
```

`pipefail` kennt nicht jede Shell, deshalb steht oben `bash`. Auch mit diesem Kopf übersieht die Shell manche Fehler, zum Beispiel in einer Bedingung nach `if`. Prüfe das Ergebnis, das dir wichtig ist, deshalb selbst.

Die letzten beiden Zeilen sind Wettläufe (Abschnitt @attacks-on-programs). Wer erst nachsieht, ob der Name frei ist, und dann schreibt, lässt eine Lücke. `mktemp` wählt einen zufälligen Namen und legt die Datei im selben Schritt an. Ist der Name schon vergeben, nimmt es einen anderen. `flock` macht dasselbe mit dem Recht zu laufen. Starte in einem Fenster `flock --nonblock ~/report.lock sleep 60` und in einem zweiten das hier:

```console {on="web, Debian 13"}
$ flock --nonblock ~/report.lock echo "second run"; echo $?
1
```

Der zweite Lauf gibt sofort auf, meldet einen Fehler und schreibt sonst nichts. Für Dienste mit Timer brauchst du das nicht, denn systemd startet einen Dienst, der noch läuft, kein zweites Mal.

**ShellCheck** liest ein Skript und findet solche Stellen, ohne es auszuführen. Beim vertippten Beispiel meldet es `SC2034`: `TARGET` bekommt einen Wert, aber niemand benutzt ihn. Das ist der Hinweis auf den Tippfehler.

## Code von anderen {#code-from-others}

Die berüchtigte Zeile lautet `curl https://… | sh`. Sie führt aus, was der fremde Server *in diesem Moment* liefert. Wird er übernommen, hast du es im nächsten Lauf auf deinem Server, und zwar mit den Rechten deines Skripts. Der Umweg über den Lieferanten aus Kapitel @common-attacks ist damit eine Zeile lang.

In dieser Reihenfolge suchst du etwas Besseres:

1. **Brauchst du es überhaupt?** Vieles können `curl`, `jq` oder die Bibliothek von Python selbst.
2. **Paket der Distribution.** Es ist unterschrieben und bekommt mit den übrigen Updates seine Korrekturen.
3. **Feste Version mit Prüfsumme.** Du lädst einmal, siehst hinein, notierst die Prüfsumme und legst die Datei zu deinem Skript. Beim Einrichten vergleichst du:

```console {on="web, Debian 13"}
$ sha256sum -c helper-tool.sha256
helper-tool-2.4.1.tar.gz: OK
```

Für Python gibt es dasselbe eingebaut: `pip install --require-hashes -r requirements.txt` lehnt jedes Paket ab, dessen Prüfsumme nicht in der Liste steht [1].

Der dritte Weg hat einen Preis. Von selbst aktualisiert sich dann nichts mehr, und die Meldungen des Herstellers musst du lesen.

Worauf du bei einer fremden Bibliothek achtest, zeigt das Kapitel ["Libraries, legacy code and open source"](https://github.com/rbe/software-development-book/blob/main/chapters/other-peoples-code/content/other-peoples-code.md) in *Art of Coding*, unserem Buch über Softwareentwicklung (auf Englisch).

**Und Code von der KI?** Er ist fremder Code. Lies ihn, bevor du ihn ausführst, und gib dem Assistenten keine echten Geheimnisse. Achte besonders auf Paketnamen: In einer Untersuchung aus dem Jahr 2024 gab es 19,7 Prozent der vorgeschlagenen Pakete gar nicht [2]. Angreifer können solche Namen selbst anmelden. Wer dann ungeprüft installiert, bekommt ihr Paket. Wie du mit so einem Assistenten arbeitest und das Ergebnis trotzdem noch verstehst, behandelt ["Coding with AI"](https://github.com/rbe/software-development-book/blob/main/chapters/coding-with-ai/content/coding-with-ai.md) im selben Buch.

## Ein Skript mit Zaun {#a-script-with-a-fence}

So sieht der nächtliche Bericht nach dem Aufräumen aus. Der Kopf nennt den Zweck und jemanden, der sich kümmert:

```bash {on="web, Debian 13, Bash" file="/usr/local/bin/send-report"}
#!/bin/bash
# Sends the disk report to the portal once a day.
# Owner: Jonas. Token expires: 2027-06-30. Started by: send-report.timer
set -euo pipefail

url="${REPORT_URL:?is not set}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

df -h --output=target,pcent > "$tmp/report"
printf 'Authorization: Bearer %s\n' "$(cat "$CREDENTIALS_DIRECTORY/token")" > "$tmp/header"

curl --fail --silent --show-error --max-time 30 \
    -H "@$tmp/header" --data-binary "@$tmp/report" "$url"
```

Das Token steht in keinem Argument: `printf` ist ein Teil der Shell und taucht in der Prozessliste nicht auf, und `curl` liest die Kopfzeile aus der Datei. `--fail` macht aus einer Fehlermeldung des Portals auch für das Skript einen Fehler.

Die Rechte vergibt `/etc/systemd/system/send-report.service`:

```ini {on="web, Debian 13, systemd" file="/etc/systemd/system/send-report.service"}
[Unit]
Description=Send the disk report to the portal

[Service]
Type=oneshot
ExecStart=/usr/local/bin/send-report
Environment=REPORT_URL=https://portal.example/upload
LoadCredential=token:/etc/send-report.token
DynamicUser=yes
ProtectHome=yes
CapabilityBoundingSet=
SystemCallFilter=@system-service
```

`DynamicUser=yes` erfindet für jeden Lauf einen Benutzer, den es danach nicht mehr gibt. Er darf fast nirgends schreiben, und `/tmp` hat er für sich allein. Die übrigen Zeilen kennst du aus Kapitel @confining-services. Den Zeitpunkt bestimmt `/etc/systemd/system/send-report.timer`:

```ini {on="web, Debian 13, systemd" file="/etc/systemd/system/send-report.timer"}
[Timer]
OnCalendar=*-*-* 02:30
Persistent=true

[Install]
WantedBy=timers.target
```

**Wer merkt, wenn es nicht läuft?** Ein gescheiterter Lauf steht in `systemctl --failed` und im Protokoll. Von dort muss er zu einem Menschen, am besten über den Alarmweg aus Kapitel @monitoring.

## Übung: Das geerbte Skript

Du spielst auf `web` erst den Vorgänger und dann Jonas. Lege vorher einen Sicherungspunkt an.

**Teil A: Finden (20 Minuten).** Speichere dieses Skript als `/usr/local/bin/report.sh` und schreibe zu jeder Zeile auf, was daran schiefgehen kann. *Starte es nicht.*

```sh {on="web, Debian 13, sh" file="/usr/local/bin/report.sh"}
#!/bin/sh
TARGET=/srv/reports
PASSWORD=secret
cd $TARGTE
df -h > /tmp/report
curl http://portal.example/helper.sh | sh
curl -u report:$PASSWORD -T /tmp/report http://portal.example/
rm -r $TARGTE/old
echo "Report sent"
```

Vergleiche deine Liste mit der von ShellCheck:

```console {on="web, Debian 13"}
# apt install shellcheck curl
# shellcheck /usr/local/bin/report.sh
```

**Teil B: Der Empfänger (15 Minuten).** Damit du etwas zum Hinschicken hast, speichere dieses Programm als `portal.py` und starte es als normaler Benutzer mit `python3 portal.py`:

```python {on="web, Debian 13, Python" file="portal.py"}
from http.server import BaseHTTPRequestHandler, HTTPServer

class Portal(BaseHTTPRequestHandler):
    def do_POST(self):
        text = self.rfile.read(int(self.headers["Content-Length"])).decode()
        known = self.headers["Authorization"] == "Bearer lab-token"
        print("known sender" if known else "REFUSED", len(text), "characters")
        self.send_response(200 if known else 403)
        self.end_headers()

HTTPServer(("127.0.0.1", 8080), Portal).serve_forever()
```

**Teil C: Neu schreiben (45 Minuten).** Lege Skript, Dienst und Zeitgeber aus Abschnitt @a-script-with-a-fence an. Als Adresse nimmst du `http://127.0.0.1:8080/`. Das Token kommt in eine Datei, die nur `root` lesen darf:

```console {on="web, Debian 13"}
# install -m 600 /dev/null /etc/send-report.token
# echo lab-token > /etc/send-report.token
# chmod 755 /usr/local/bin/send-report
# systemctl daemon-reload
# systemctl start send-report.service
# systemctl enable --now send-report.timer
```

**Teil D: Kaputt machen (30 Minuten).** Führe nacheinander herbei: ein falsches Token, einen beendeten Empfänger und einen Tippfehler in einem Variablennamen. Was meldet `systemctl start` jedes Mal, und was steht in `journalctl -u send-report`?

**Teil E: Lauschen (15 Minuten).** Ergänze im Skript vor `curl` die Zeile `sleep 20` und starte den Dienst. Suche als *anderer* Benutzer währenddessen in `ps -eo args` nach dem Token und versuche, `/etc/send-report.token` zu lesen. Entferne die Zeile wieder.

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Zeile 3: Passwort im Skript. Zeile 4: `TARGTE` ist ein Tippfehler. `cd` ohne Ziel wechselt in das Heimatverzeichnis, und niemand merkt es. Zeile 5: fester Name in `/tmp`. Zeile 6: fremder Code, unverschlüsselt geladen und sofort ausgeführt. Zeile 7: Das Passwort steht in der Prozessliste und geht unverschlüsselt durchs Netz. Zeile 8: löscht wegen des Tippfehlers `/old`. Zeile 9: meldet immer Erfolg. ShellCheck findet den Tippfehler auf dem Umweg über das unbenutzte `TARGET`, dazu das ungeprüfte `cd` und die fehlenden Anführungszeichen. Über das Passwort und Zeile 6 sagt es nichts.

**Teil D:** Jedes Mal meldet `systemctl start` „Job for send-report.service failed“. Das Protokoll nennt den Grund: beim falschen Token `curl: (22) The requested URL returned error: 403`, ohne Empfänger `curl: (7) Failed to connect`, beim Tippfehler `unbound variable` mit der Zeilennummer. Bekommst du statt `403` eine andere Zahl, antwortet auf Port 8080 ein anderes Programm. Nimm dann überall einen freien Port.

**Teil E:** In der Prozessliste stehen `/usr/local/bin/send-report` und `sleep 20`, aber kein Token. Die Datei antwortet mit `Permission denied`.

</details>

### So prüfst du deine Lösung

- Eine Suche nach dem Token findet es nur in `/etc/send-report.token` und im Testprogramm.
- Alle drei Fehler aus Teil D machen den Dienst rot. Keiner läuft still durch.
- Im Kopf des Skripts steht ein Name.
- `systemctl list-timers` zeigt den nächsten Lauf.

## Zusammenfassung

- Ein Skript mit Passwort, Netz und Rechten ist ein Programm und verdient dieselbe Sorgfalt.
- Geheimnisse gehören in eine eigene Datei oder ein Credential, nie in Argumente, Git oder das Skript.
- `set -euo pipefail`, Anführungszeichen und `mktemp` verhindern die häufigsten Unfälle.
- Fremder Code läuft erst nach dem Lesen, in einer festen Version mit Prüfsumme. Das gilt auch für Vorschläge einer KI.
- systemd gibt dem Skript einen eigenen Benutzer, einen Zaun und einen Zeitplan.

### Kontrollfragen

1. Warum ist ein Passwort als Argument schlechter als in einer Datei mit Rechten `600`?
2. Du hast ein Token versehentlich in Git gespeichert und die Zeile sofort gelöscht. Was tust du?
3. Ein Skript endet mit `mysqldump … | gzip > backup.gz` und meldet seit Monaten Erfolg. Was prüfst du?
4. Ein Assistent schlägt ein Paket vor, das du nicht kennst. Welche Prüfung kommt vor dem Installieren?

<details>
<summary>Antworten</summary>

1. Argumente laufender Programme sehen alle angemeldeten Benutzer. Die Datei liest nur ihr Besitzer und `root`.
2. Das Token beim Anbieter sperren und ein neues erzeugen. Die alte Fassung steht weiter in der Geschichte.
3. Ob `pipefail` gesetzt ist und ob sich die Sicherung zurückspielen lässt. Ohne `pipefail` zählt nur das Ergebnis von `gzip`.
4. Ob es das Paket gibt, wer es herausgibt, seit wann, und ob die Distribution es selbst anbietet.

</details>

### Neue Begriffe

Credential, ShellCheck. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Ein Skript tut genau, was darin steht, Fehler eingeschlossen. Ein KI-Agent entscheidet selbst, was er als Nächstes tut. Kapitel @ai-agents zieht auch um ihn einen Zaun.

## Quellen {-}

1. pip: Secure installs, <https://pip.pypa.io/en/stable/topics/secure-installs/>
2. Spracklen u. a.: We Have a Package for You! A Comprehensive Analysis of Package Hallucinations by Code Generating LLMs, 2024, <https://arxiv.org/abs/2406.10279v1>

<!-- translated from 4a94741962f9a5cd318df71300856ae859f776e7 -->
