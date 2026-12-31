# Webanwendungen und OWASP

**Lernziel:** Nach diesem Kapitel kannst du Schwächen einer Webanwendung den zehn OWASP-Risiken zuordnen und je Risiko eine Gegenmaßnahme nennen.

**Voraussetzungen:** Kapitel @lab, @cryptography, @traffic-analysis und @monitoring. Geübt wird ausschließlich an der absichtlich verwundbaren Anwendung Juice Shop im Labor.

> **Zum Stand:** Die Beschreibungen der zehn Risiken sind eigene Zusammenfassungen. Die Beispiele zur Injection und zum Gutschein wurden mit Python und SQLite ausgeführt.

## Eine Zahl in der Adresszeile {#a-number-in-the-address-bar}

Das Planungsbüro bekommt von einem Dienstleister eine kleine Webanwendung. Kunden melden sich an und laden ihre Rechnung herunter. Eine Kundin sieht in der Adresszeile `.../invoice?nr=1041`. Aus Neugier ersetzt sie die 1041 durch 1040 und hat die Rechnung eines anderen Kunden vor sich.

Der Server war aktuell. Die Firewall war richtig eingestellt. Die Verbindung war verschlüsselt, das Zertifikat gültig, der Schwachstellenscan ohne Befund. Alles, was du bisher in diesem Buch gelernt hast, hat hier nichts genützt. Die Anwendung hat genau das getan, was man ihr gesagt hatte. Es fehlte nur eine Frage: *Darf diese Person das?*

Webanwendungen stehen absichtlich offen, denn Port 443 ist für alle da. Deshalb müssen sie sich selbst schützen. Du brauchst keine Programmiererfahrung, um dieses Kapitel zu verstehen. Ein paar kurze Beispiele zeigen aber, wie klein der Unterschied zwischen sicher und unsicher im Code oft ist.

## Was OWASP ist {#what-owasp-is}

Das **OWASP** (Open Worldwide Application Security Project) ist eine gemeinnützige Organisation, die sich seit über zwanzig Jahren mit der Sicherheit von Anwendungen beschäftigt. Ihre Ergebnisse sind frei verfügbar. Vier davon solltest du kennen:

| Dokument | Beantwortet | Für wen |
|---|---|---|
| **Top 10** | Welche Risiken sind am wichtigsten? | Alle, zum Einstieg |
| **Cheat Sheet Series** [6] | Wie macht man es richtig? | Entwicklung |
| **Web Security Testing Guide** (WSTG) | Wie prüft man es? | Test und Betrieb |
| **ASVS** | Welche Anforderungen kann ich stellen? | Auftraggeber, Einkauf, Prüfung |

Die Top 10 ist keine Checkliste. Sie fasst Risiken zusammen, damit man über sie reden kann. Die aktuelle Ausgabe stammt von 2025 [1]. Findest du anderswo eine Liste mit „Server-Side Request Forgery“ an zehnter Stelle, ist das die Ausgabe von 2021.

## Der Weg einer Anfrage {#the-path-of-a-request}

![Eine Webanfrage vom Browser über Webproxy und Anwendung zur Datenbank mit den zehn Risiken](../images/request-path.de.svg)

*Abbildung: Wo auf dem Weg einer Anfrage welches der zehn Risiken entsteht.*

Eine Einsicht hilft bei allen zehn Punkten: **Alles, was vom Browser kommt, kann frei erfunden sein.** Nicht nur Formularfelder, auch Adressen, versteckte Felder, Cookies und Dateinamen. Eine Prüfung im Browser ist Komfort. Sicherheit entsteht erst durch die Prüfung auf dem Server.

## Die zehn Risiken {#the-ten-risks}

### A01: Broken Access Control (fehlerhafte Zugriffskontrolle)

**Was es ist:** Die Anwendung prüft nicht oder nicht überall, ob jemand etwas *darf*. Der Fall von oben gehört hierher. Andere Formen: Eine Verwaltungsseite ist nur versteckt, aber nicht gesperrt. Ein Benutzer ändert im Formular seine eigene Rolle. OWASP zählt auch untergeschobene Anfragen dazu (CSRF und SSRF, Kapitel @untrusted-input).

**Woran man es erkennt:** Melde dich mit zwei Konten an und versuche mit dem einen, die Daten des anderen zu öffnen.

**Was hilft:** Standardmäßig verweigern. **Zugriffskontrolle** (access control) an *einer* Stelle auf dem Server umsetzen und überall benutzen. Bei jedem Datensatz prüfen, wem er gehört. Verweigerte Zugriffe aufzeichnen. Dieselbe Frage stellt sich zwischen Programmen (Abschnitt @which-service-may-call-which).

```python {on="Python"}
# wrong: everybody who is logged in gets every invoice
invoice = load_invoice(nr)

# right: only their own, otherwise "not found"
invoice = load_invoice(nr, customer=session.customer)
```

Du kennst das Prinzip: Es ist Default Deny aus Kapitel @planning-firewalls, nur eine Schicht höher.

### A02: Security Misconfiguration (Fehlkonfiguration)

**Was es ist:** Standardpasswörter, eingeschaltete Testfunktionen, Fehlermeldungen mit Innenleben, offene Verwaltungsoberflächen, zu weite Rechte in der Cloud. Eine **Fehlkonfiguration** (security misconfiguration) steckt nicht im Programm, sondern in seiner Einrichtung.

**Woran man es erkennt:** Rufe eine Seite auf, die es nicht gibt. Verrät die Fehlermeldung Pfade, Versionen oder Datenbankabfragen?

**Was hilft:** Kapitel @hardening-servers. Dazu eine gehärtete Vorlage, die für Test und Betrieb gleich ist.

### A03: Software Supply Chain Failures (Schwächen in der Lieferkette)

**Was es ist:** Eine heutige Anwendung besteht zum größten Teil aus fremden Bausteinen. Diese **Software-Lieferkette** (software supply chain) umfasst Bibliotheken, Container-Abbilder, Entwicklungswerkzeuge und den Weg der Updates. Ein veralteter oder unterwanderter Baustein macht die ganze Anwendung angreifbar.

**Woran man es erkennt:** Frage den Hersteller nach einer Liste der verwendeten Bestandteile, der **SBOM** (software bill of materials). Kann er sie nicht liefern, weiß er es selbst nicht.

**Was hilft:** Bestandteile automatisch auf bekannte Lücken prüfen, Versionen festschreiben, nur aus vertrauenswürdigen Quellen beziehen, Unbenutztes entfernen.

### A04: Cryptographic Failures (Schwächen bei der Verschlüsselung)

**Was es ist:** Daten werden unverschlüsselt übertragen, Passwörter mit schnellen Hashes gespeichert, Schlüssel liegen im Quelltext.

**Woran man es erkennt:** Prüfe mit `nmap --script ssl-enum-ciphers`, welche Verfahren der Server zulässt. Suche im Quelltext nach `password=` und `BEGIN PRIVATE KEY`.

**Was hilft:** Kapitel @cryptography. Überall TLS, Passwörter mit Argon2id, Schlüssel in einem dafür vorgesehenen Speicher.

### A05: Injection (Einschleusen von Befehlen)

**Was es ist:** Eine Eingabe wird nicht als Text behandelt, sondern als Teil eines Befehls (Abbildung @injection). **Injection** betrifft Datenbankabfragen, Kommandozeilen, aber auch HTML-Seiten. Ein Beispiel mit einer Anmeldung:

```python {on="Python"}
# wrong: the input becomes part of the command
query = f"SELECT name, role FROM users WHERE name = '{input_name}' AND password = '{pw}'"
```

Gibt jemand als Namen `' OR 1=1 --` ein, lautet die Abfrage: „Name ist leer *oder* 1 ist gleich 1“, und alles danach gilt als Kommentar. Unser Versuch mit einer Testdatenbank lieferte ohne gültiges Passwort sämtliche Benutzer:

```text {on="Python, SQLite"}
unsafe: [('jonas', 'admin'), ('guest', 'guest')]
```

Die Lösung ist einfach und seit Jahrzehnten bekannt. Befehl und Daten werden getrennt übergeben:

```python {on="Python"}
# right: the input always stays text
query = "SELECT name, role FROM users WHERE name = ? AND password = ?"
db.execute(query, (input_name, pw))
```

Dieselbe Eingabe liefert jetzt:

```text {on="Python, SQLite"}
safe:    []
```

Dieselbe Eingabe, kein Treffer. (Dass hier Passwörter im Klartext verglichen werden, wäre für sich schon ein Fall für A04.)

Zu dieser Gruppe gehört auch **Cross-Site-Scripting** (XSS). Dabei schleust jemand Programmcode in eine Seite ein, der dann im Browser *anderer* Besucher läuft, etwa über ein Kommentarfeld. Aus `<script>` muss bei der Ausgabe harmloser Text werden. Gute Webframeworks erledigen das von selbst, solange man es ihnen nicht verbietet.

**Woran man es erkennt:** Gib in jedes Feld einen einzelnen Apostroph ein. Eine Datenbankfehlermeldung ist ein deutliches Zeichen.

**Was hilft:** Abfragen mit Platzhaltern (prepared statements), automatische Umwandlung bei der Ausgabe (output encoding), strenge Prüfung der Eingaben und eine Datenbankanmeldung mit minimalen Rechten. Kapitel @untrusted-input geht die übrigen Arten der Injection einzeln durch. Wie ein eigenes Programm von Anfang an mit einer Datenbank spricht, zeigt das Kapitel ["Databases: data that stays"](https://github.com/rbe/software-development-book/blob/main/chapters/databases/content/databases.md) in *Art of Coding*, unserem Buch über Softwareentwicklung (auf Englisch).

### A06: Insecure Design (unsicherer Entwurf)

**Was es ist:** Der Fehler liegt schon im Plan. Ein **unsicherer Entwurf** lässt sich auch durch fehlerfreies Programmieren nicht retten. Beispiel: Das Zurücksetzen des Passworts verlangt den Geburtsort als Antwort. Den kennt halb Facebook.

**Woran man es erkennt:** Stelle zu jeder Funktion eine Frage wie in Übung @exercise-your-rule-matrix, Teil D: *Wie würde ich das missbrauchen?* Tausend Bestellungen, negative Mengen, zwei Klicks gleichzeitig?

**Was hilft:** Ein Bedrohungsmodell *vor* der Entwicklung (Kapitel @risks). Zu jeder Anforderung auch eine schreiben, was *nicht* gehen darf.

**Zwei Klicks gleichzeitig** sind so ein Fall. Ein Gutschein darf einmal eingelöst werden. Die Anwendung fragt zuerst, ob er noch unbenutzt ist, und trägt ihn dann als benutzt ein. Jeder Schritt ist richtig, und doch ist es ein Wettlauf (race condition, Abschnitt @attacks-on-programs): Kommen zwei Klicks zusammen an, können beide fragen, bevor einer ihn eingetragen hat.

```sql {on="SQLite"}
-- wrong: two steps, and a second click fits in between
SELECT used FROM vouchers;
UPDATE vouchers SET used = 1;

-- right: one step that checks and acts
UPDATE vouchers SET used = 1 WHERE used = 0;
```

In der zweiten Fassung erledigt die Datenbank beides in einem Schritt. Die Anwendung sieht danach nur noch nach, wie viele Zeilen geändert wurden: Bei 1 gilt der Gutschein, bei 0 war jemand schneller. In unserem Versuch trafen 200-mal zwei Klicks aufeinander:

```text {on="Python, SQLite"}
wrong: redeemed twice in 191 of 200 runs
right: redeemed twice in 0 of 200 runs
```

Dasselbe gilt für den letzten Sitzplatz, das Guthaben eines Kontos und einen Link, der nur einmal benutzt werden darf. Mehr dazu steht in *Art of Coding* unter ["Concurrency: several things at once"](https://github.com/rbe/software-development-book/blob/main/chapters/concurrency/content/concurrency.md).

### A07: Authentication Failures (Schwächen bei der Anmeldung)

**Was es ist:** Beliebig viele Fehlversuche, schwache Passwörter, eine **Sitzung** (session), die nach dem Abmelden weiterlebt. Die Sitzung ist der Zustand „diese Person ist angemeldet“, meist erkennbar an einem Cookie. Wer es stiehlt, braucht kein Passwort.

**Woran man es erkennt:** Kopiere das Sitzungs-Cookie, melde dich ab und verwende es erneut. Funktioniert es noch?

**Was hilft:** Zweiter Faktor, zentrale Anmeldung statt eigener, Bremse bei Fehlversuchen, Sitzungen auf dem Server beenden. Die sicheren Einstellungen für Cookies stehen in Kapitel @untrusted-input.

### A08: Software or Data Integrity Failures (fehlende Prüfung auf Unversehrtheit)

**Was es ist:** Die Anwendung vertraut Daten oder Programmteilen, ohne ihre Herkunft zu prüfen: ein Update ohne Signatur, ein Cookie, in dem `role=guest` steht und das niemand gegen Änderungen schützt.

**Was hilft:** Signaturen prüfen (Kapitel @cryptography), dem Browser nichts anvertrauen, was über Rechte entscheidet.

### A09: Security Logging and Alerting Failures (fehlende Protokolle und Alarme)

**Was es ist:** Der Einbruch geschieht, und niemand merkt es. Du kennst die Folgen aus Kapitel @university-network.

**Woran man es erkennt:** Melde dich zehnmal falsch an. Steht das irgendwo? Hat es jemand erfahren?

**Was hilft:** Kapitel @monitoring. Aufzeichnen, was mit Anmeldung und Rechten zu tun hat, und zwar ohne Passwörter und andere Geheimnisse mitzuschreiben.

### A10: Mishandling of Exceptional Conditions (falscher Umgang mit Ausnahmefällen)

**Was es ist:** Neu in der Ausgabe 2025. Etwas Unerwartetes geschieht, und die Anwendung reagiert falsch: Sie stürzt ab, verrät Einzelheiten oder lässt im Zweifel *durch*. Beispiel: Der Dienst zur Rechteprüfung antwortet nicht, und die Anwendung behandelt das wie ein Ja.

```python {on="Python"}
try:
    allowed = check_right(person, record)
except TimeoutError:
    allowed = False      # if in doubt no, and write it down
    log.warning("rights check cannot be reached")
```

**Was hilft:** Fehler dort behandeln, wo sie auftreten. Im Zweifel verweigern. Halb erledigte Vorgänge vollständig zurücknehmen. Nach außen eine knappe Meldung, nach innen eine ausführliche.

### Alle zehn auf einen Blick

| Nr. | Risiko | Kernfrage | Mehr dazu |
|---|---|---|---|
| A01 | Broken Access Control | Darf diese Person das? | Kapitel @planning-firewalls, Default Deny |
| A02 | Security Misconfiguration | Ist es richtig eingerichtet? | Kapitel @hardening-servers |
| A03 | Software Supply Chain Failures | Woraus besteht es? | Kapitel @vulnerabilities |
| A04 | Cryptographic Failures | Ist es richtig verschlüsselt? | Kapitel @cryptography |
| A05 | Injection | Wird Eingabe zu Befehl? | dieses Kapitel und @untrusted-input |
| A06 | Insecure Design | War schon der Plan falsch? | Kapitel @risks |
| A07 | Authentication Failures | Ist es wirklich diese Person? | Kapitel @cryptography und @central-login |
| A08 | Software or Data Integrity Failures | Ist es unverändert? | Kapitel @cryptography |
| A09 | Security Logging and Alerting Failures | Merkt es jemand? | Kapitel @monitoring |
| A10 | Mishandling of Exceptional Conditions | Was passiert im Fehlerfall? | dieses Kapitel |

## Prüfen mit ZAP {#testing-with-zap}

**ZAP** (Zed Attack Proxy) ist ein freies Programm zum Testen von Webanwendungen. Du findest es oft noch unter dem Namen „OWASP ZAP“. Seit 2023 gehört es nicht mehr zu OWASP [2].

ZAP hat zwei Arbeitsweisen, und der Unterschied ist wichtig:

- **Passiv** sieht es sich an, was die Anwendung ausliefert, und meldet Auffälliges wie fehlende Schutzeinstellungen. Es verändert nichts.
- **Aktiv** verschickt es Tausende manipulierter Anfragen. Dabei entstehen Einträge, E-Mails und Bestellungen, und Daten können kaputtgehen. Aktiv testest du *nur* im Labor oder auf einem Testsystem mit ausdrücklicher Erlaubnis.

Für den Anfang genügt die passive Kurzprüfung. Weil die Labormaschinen kein Internet haben, muss das Abbild vorher in der Vorlage geladen sein. Erzeuge `admin` danach neu aus der Vorlage und sichere vorher, was du behalten willst, etwa deine Schlüssel:

```console {on="admin, Debian 13, Podman"}
$ podman pull ghcr.io/zaproxy/zaproxy:stable
```

Dann von `admin` aus:

```console {on="admin, Debian 13, Podman"}
$ mkdir -m 777 report
$ podman run --rm -v ./report:/zap/wrk/:rw ghcr.io/zaproxy/zaproxy:stable \
    zap-baseline.py -t http://10.10.30.10:3000 -r report.html
```

Die Kurzprüfung folgt etwa eine Minute lang allen Links und schreibt einen Bericht [3]. Bei unserem Lauf gegen Juice Shop blieben 59 Prüfungen ohne Befund, drei ergaben eine Warnung, darunter eine fehlende *Content Security Policy*. Mit dieser Angabe schreibt eine Website dem Browser vor, woher er Programmcode laden darf. Endet der Befehl mit dem Rückgabewert 2, ist nichts kaputt: Es gab Warnungen.

### Was ein Scanner nicht findet

Automatische Werkzeuge erkennen fehlende Einstellungen und manche Injection. Dass Kundin A die Rechnung von Kunde B sieht, bemerken sie nicht, denn dafür müssten sie wissen, wem welche Rechnung gehört. Gerade das wichtigste Risiko, A01, findest du nur mit Nachdenken. Der Testing Guide von OWASP [4] führt Schritt für Schritt durch solche Prüfungen.

## Wenn du nicht selbst programmierst {#if-you-do-not-write-the-program-yourself}

Die meisten Leserinnen und Leser kaufen Anwendungen oder lassen sie bauen. Auch dann hast du Einfluss, und zwar *vor* der Unterschrift.

Der **ASVS** (Application Security Verification Standard) von OWASP ist dafür gemacht. Er listet prüfbare Anforderungen in drei Stufen. Statt „Die Anwendung muss sicher sein“ kannst du in den Vertrag schreiben: „Die Anwendung erfüllt ASVS 5.0.0, Stufe 1. Der Nachweis wird vor der Abnahme vorgelegt“ [5].

Sechs Fragen an jeden Anbieter:

1. Wie wird geprüft, dass Kunden nur ihre eigenen Daten sehen?
2. Aus welchen fremden Bestandteilen besteht die Anwendung, und wie erfahrt ihr von Lücken darin?
3. Wie schnell liefert ihr Sicherheitsupdates, und bis wann?
4. Lässt sich unsere zentrale Anmeldung mit zweitem Faktor anbinden?
5. Was wird aufgezeichnet, und wie kommen wir daran?
6. An wen melden wir eine Schwachstelle?

Wer auf Frage 1 mit „Das macht der Login“ antwortet, hat sie nicht verstanden.

### Prüfen lassen: der IS-Webcheck

Für Webanwendungen beschreibt das BSI eine eigene, schlankere Prüfung, den **IS-Webcheck** (web security check) [7]. Er läuft über das Internet, größtenteils automatisch, und die Funde werden von Hand bestätigt. Geprüft werden unter anderem Eingaben und Ausgaben, Sitzungen, Zugriffskontrolle, Verschlüsselung, Fehlerbehandlung und hochgeladene Dateien. Du erkennst darin die Top 10 wieder.

Nicht enthalten ist die Härtung der Server dahinter. Sie gehört in einen IS-Penetrationstest, den Abschnitt @the-written-permission beschreibt. Für ein vollständiges Bild empfiehlt das BSI beides. Vor dem Test stellst du bereit:

- Adresse der Anwendung und Testkonten, am besten zwei je Rolle, damit sich A01 prüfen lässt,
- eine Beschreibung der Bestandteile und Versionen,
- eine Ansprechperson für die gesamte Dauer,
- die Zustimmung des Hosters.

Wiederhole die Prüfung nach größeren Änderungen, spätestens alle drei Jahre.

Läuft die Anwendung bei einem Cloud-Anbieter, kannst du dessen Rechenzentrum nicht selbst prüfen. Dann liest du den Bericht seines Prüfers nach dem C5 des BSI, wie in Abschnitt @buying-in-and-moving-out-again beschrieben. Konten, Rechte und Einstellungen bleiben deine Aufgabe, und dort passieren A01 und A02.

### Schutz davor: der Webproxy

Kannst du die Anwendung nicht ändern, hilft der Webproxy aus Kapitel @university-network. Er kann Anmeldung und zweiten Faktor davorsetzen, die Zahl der Anfragen begrenzen und Verwaltungsseiten nur internen Adressen zeigen. Eine **Web Application Firewall** (WAF) erkennt zusätzlich typische Angriffsmuster. Sie ist ein Sicherheitsnetz, keine Reparatur. Den Fall der Kundin mit der Rechnung hätte sie nicht bemerkt, denn die Anfrage sah völlig normal aus. Kapitel @web-proxy baut das alles auf und misst es nach.

## Übung: Juice Shop

Juice Shop ist ein absichtlich verwundbarer Webshop von OWASP mit über hundert Aufgaben. Die Anwendung erkennt selbst, wenn du eine gelöst hast. Den Browser benutzt du auf `office`, dem Arbeitsplatz im LAN des Labors (Einrichtung in Abschnitt @building-the-lab).

> Was du hier tust, kann gegen eine fremde Website ohne Erlaubnis strafbar sein (Kapitel @permission). Prüfe die Adresse, bevor du beginnst: `http://10.10.30.10:3000`.

**Teil A: Kennenlernen (20 Minuten).** Lege zwei Konten an und benutze den Shop wie eine Kundin. Notiere, welche Daten zu einer Person gehören.

**Teil B: Selbst prüfen (60 Minuten).** Suche ohne Werkzeuge nach je einem Beispiel für A01, A02 und A05. Halte zu jedem fest: Was hast du eingegeben, was geschah, welches Risiko ist es, was wäre die Gegenmaßnahme?

**Teil C: Prüfen lassen (30 Minuten).** Führe die Kurzprüfung mit ZAP aus. Ordne zwei Funde einer Kategorie zu. Welche deiner eigenen Funde hat ZAP *nicht* entdeckt?

**Teil D: Spuren suchen (30 Minuten).** Welche deiner Versuche finden sich in Protokollen wieder? Sieh auf `web` mit `podman logs juice` nach, dazu bei Suricata und auf `loghost`. Was müsste die Anwendung zusätzlich aufzeichnen?

**Teil E: Anbieter prüfen (20 Minuten).** Stelle die sechs Fragen aus Abschnitt @if-you-do-not-write-the-program-yourself zu einer Anwendung, die du wirklich benutzt. Suche die Antworten in Dokumentation und Vertrag.

**Teil F: Ein Gutschein, zwei Klicks (15 Minuten).** Speichere dieses Programm auf `admin` als `voucher.py`. Es lässt zwei Klicks im selben Augenblick ankommen, 200-mal für jede Fassung. Die drei Stücke gehören in dieselbe Datei:

```python {on="admin, Debian 13, Python, SQLite" file="voucher.py"}
import sqlite3
import threading


def wrong(db):
    used, = db.execute("SELECT used FROM vouchers").fetchone()
    if used:
        return False
    db.execute("UPDATE vouchers SET used = 1")
    return True


def right(db):
    return db.execute("UPDATE vouchers SET used = 1 WHERE used = 0").rowcount == 1
```

`wrong` fragt erst und schreibt danach. `right` tut beides in einem Befehl. Die nächste Funktion legt einen frischen Gutschein an und bereitet einen Klick vor. Die Schranke (`Barrier`) lässt beide Klicks aufeinander warten:

```python {on="admin, Debian 13, Python, SQLite" file="voucher.py"}
def two_clicks(redeem):
    db = sqlite3.connect("shop.db", isolation_level=None)
    db.execute("DROP TABLE IF EXISTS vouchers")
    db.execute("CREATE TABLE vouchers (used INTEGER)")
    db.execute("INSERT INTO vouchers VALUES (0)")
    db.close()
    accepted, start = [], threading.Barrier(2)

    def click():
        db = sqlite3.connect("shop.db", isolation_level=None)
        start.wait()
        if redeem(db):
            accepted.append("yes")
        db.close()
```

Jetzt klicken zwei Threads, und das Programm zählt, wie oft beide angenommen wurden:

```python {on="admin, Debian 13, Python, SQLite" file="voucher.py"}
    clicks = [threading.Thread(target=click) for _ in range(2)]
    for thread in clicks:
        thread.start()
    for thread in clicks:
        thread.join()
    return len(accepted)


for redeem in (wrong, right):
    twice = sum(two_clicks(redeem) == 2 for _ in range(200))
    print(f"{redeem.__name__}: redeemed twice in {twice} of 200 runs")
```

Starte es mit `python3 voucher.py`. Schreib vorher auf, welche Zahl du bei jeder Fassung erwartest. Denk dann an eine Anwendung, die du benutzt: Was darf dort nur einmal geschehen, und wie würdest du den Anbieter danach fragen?

<details>
<summary>Lösungshinweise</summary>

**Teil B:** Für A01: Sieh dir in den Entwicklerwerkzeugen des Browsers an (in Firefox Taste F12, Bereich „Netzwerk“), welche Anfrage der Shop beim Öffnen des Warenkorbs schickt, und achte auf Zahlen darin. Für A02: Rufe Adressen auf, die es nicht gibt, und suche nach Verzeichnissen, die mehr zeigen als gedacht. Für A05: Beginne beim Anmeldeformular mit einem einzelnen Apostroph und lies die Fehlermeldung. Die offizielle Begleitlektüre von Juice Shop enthält abgestufte Hinweise und Lösungen.

**Teil C:** Typisch ist, dass ZAP fehlende Schutzeinstellungen meldet (A02), den fremden Warenkorb aber nicht.

**Teil D:** Für Suricata mit unseren Laborregeln sind diese Zugriffe unsichtbar, denn es sind gewöhnliche Webanfragen. Nur die Anwendung selbst weiß, dass Person A gerade den Warenkorb von B angefragt hat. Genau das meint A09.

**Teil F:** Die erste Zahl hängt vom Rechner ab und ändert sich bei jedem Lauf. Sie kann auch klein sein. Die zweite muss jedes Mal 0 sein. Eine brauchbare Frage an den Anbieter: „Was geschieht, wenn zwei Leute denselben Gutschein in derselben Sekunde einlösen, und wie habt ihr das getestet?“

</details>

### So prüfst du deine Lösung

- Drei eigene Funde sind beschrieben, zugeordnet und mit einer Gegenmaßnahme versehen.
- Mindestens ein Fund stammt nicht vom Scanner.
- `voucher.py` meldet bei `right` 0. Die Gegenprobe ist `wrong`: Steht auch dort 0, sind sich die Klicks nie begegnet, und der Test hat nichts bewiesen.
- `web` ist auf den Sicherungspunkt von vor der Übung zurückgesetzt.

## Zusammenfassung

- Webanwendungen stehen offen und müssen sich selbst schützen.
- Alles, was vom Browser kommt, kann erfunden sein. Geprüft wird auf dem Server.
- Die OWASP Top 10:2025 ordnen die wichtigsten Risiken. An erster Stelle steht die Frage: Darf diese Person das?
- Injection verschwindet, wenn Befehl und Daten getrennt übergeben werden.
- Was nur einmal geschehen darf, wird in einem Schritt geprüft und ausgeführt.
- Im Fehlerfall wird verweigert, nicht durchgelassen.
- Scanner finden Einstellungen, keine Denkfehler.
- Wer einkauft, stellt Anforderungen mit dem ASVS, bevor er unterschreibt.

### Kontrollfragen

1. Eine Schaltfläche „Löschen“ wird normalen Benutzern nicht angezeigt. Ist die Funktion damit geschützt?
2. Der Anbieter sagt: „Wir verwenden HTTPS, also ist die Anwendung sicher.“ Welche der zehn Risiken betrifft das?
3. Warum hätte eine Web Application Firewall im Fall aus Abschnitt @a-number-in-the-address-bar nicht geholfen?
4. Eine Anwendung zeigt bei Fehlern die vollständige Datenbankabfrage an. Welche Kategorien berührt das?

<details>
<summary>Antworten</summary>

1. Nein. Die Anfrage dahinter lässt sich auch ohne Schaltfläche abschicken. Der Server muss das Recht prüfen.
2. Nur einen Teil von A04. Die anderen neun sind davon unberührt.
3. Die Anfrage nach Rechnung 1040 unterscheidet sich in der Form nicht von der nach 1041. Nur die Anwendung weiß, wem welche gehört.
4. A02, weil eine Einstellung für die Entwicklung im Betrieb aktiv ist, und A10, weil der Fehlerfall schlecht behandelt wird. Außerdem hilft die Meldung bei A05.

</details>

### Neue Begriffe

OWASP, Zugriffskontrolle, Injection, Cross-Site-Scripting, Fehlkonfiguration, Software-Lieferkette, SBOM, Unsicherer Entwurf, Sitzung, Web Application Firewall, ASVS, IS-Webcheck. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Die zehn Risiken sind die Landkarte. Kapitel @untrusted-input geht an die Stelle, an der die meisten Angriffe auf Webanwendungen ansetzen: Text, Links und Dateien, die von außen kommen. Dort geht es auch um das Cookie, an dem eine Anmeldung hängt.

## Quellen {-}

1. OWASP Top 10:2025, <https://top10.owasp.org/2025/>
2. ZAP: ZAP is no longer an OWASP project, <https://www.zaproxy.org/docs/nowaspzap/>
3. ZAP Baseline Scan, <https://www.zaproxy.org/docs/docker/baseline-scan/>
4. OWASP Web Security Testing Guide, Version 4.2, <https://wstg.owasp.org/v4.2/>
5. OWASP Application Security Verification Standard 5.0.0, <https://github.com/OWASP/ASVS>
6. OWASP Cheat Sheet Series, <https://cheatsheetseries.owasp.org>
7. BSI: Ein Praxis-Leitfaden für den IS-Webcheck, Version 1.6, 31. Januar 2020, <https://epflicht.ulb.uni-bonn.de/download/pdf/594006>

<!-- translated from 8ccd260ed285bb9667a1e2a2af4b5ae25dd88895 -->
