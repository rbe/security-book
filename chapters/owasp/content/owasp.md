# Webanwendungen und OWASP

**Lernziel:** Nach diesem Kapitel kannst du Schwächen einer Webanwendung den zehn OWASP-Risiken zuordnen und je Risiko eine Gegenmaßnahme nennen.

**Voraussetzungen:** Kapitel @labor, @kryptografie, @netzverkehr-analysieren und @ueberwachen. Geübt wird ausschließlich an der absichtlich verwundbaren Anwendung Juice Shop im Labor.

> **Zum Stand:** Die Beschreibungen der zehn Risiken sind eigene Zusammenfassungen. Das Beispiel zur Injection wurde mit Python und SQLite ausgeführt.

## Eine Zahl in der Adresszeile

Das Planungsbüro bekommt von einem Dienstleister eine kleine Webanwendung. Kunden melden sich an und laden ihre Rechnung herunter. Eine Kundin sieht in der Adresszeile `.../rechnung?nr=1041`. Aus Neugier ersetzt sie die 1041 durch 1040 und hat die Rechnung eines anderen Kunden vor sich.

Der Server war aktuell. Die Firewall war richtig eingestellt. Die Verbindung war verschlüsselt, das Zertifikat gültig, der Schwachstellenscan ohne Befund. Alles, was du bisher in diesem Buch gelernt hast, hat hier nichts genützt. Die Anwendung hat genau das getan, was man ihr gesagt hatte. Es fehlte nur eine Frage: *Darf diese Person das?*

Webanwendungen stehen absichtlich offen, denn Port 443 ist für alle da. Deshalb müssen sie sich selbst schützen. Du brauchst keine Programmiererfahrung, um dieses Kapitel zu verstehen. Ein paar kurze Beispiele zeigen aber, wie klein der Unterschied zwischen sicher und unsicher im Code oft ist.

## Was OWASP ist

Das **OWASP** (Open Worldwide Application Security Project) ist eine gemeinnützige Organisation, die sich seit über zwanzig Jahren mit der Sicherheit von Anwendungen beschäftigt. Ihre Ergebnisse sind frei verfügbar. Vier davon solltest du kennen:

| Dokument | Beantwortet | Für wen |
|---|---|---|
| **Top 10** | Welche Risiken sind am wichtigsten? | Alle, zum Einstieg |
| **Cheat Sheet Series** [6] | Wie macht man es richtig? | Entwicklung |
| **Web Security Testing Guide** (WSTG) | Wie prüft man es? | Test und Betrieb |
| **ASVS** | Welche Anforderungen kann ich stellen? | Auftraggeber, Einkauf, Prüfung |

Die Top 10 ist keine Checkliste. Sie fasst Risiken zusammen, damit man über sie reden kann. Die aktuelle Ausgabe stammt von 2025 [1]. Findest du anderswo eine Liste mit „Server-Side Request Forgery“ an zehnter Stelle, ist das die Ausgabe von 2021.

## Der Weg einer Anfrage

![Eine Webanfrage vom Browser über Webproxy und Anwendung zur Datenbank mit den zehn Risiken](../images/anfrageweg.svg)

*Abbildung: Wo auf dem Weg einer Anfrage welches der zehn Risiken entsteht.*

Eine Einsicht hilft bei allen zehn Punkten: **Alles, was vom Browser kommt, kann frei erfunden sein.** Nicht nur Formularfelder, auch Adressen, versteckte Felder, Cookies und Dateinamen. Eine Prüfung im Browser ist Komfort. Sicherheit entsteht erst durch die Prüfung auf dem Server.

## Die zehn Risiken

### A01: Broken Access Control (fehlerhafte Zugriffskontrolle)

**Was es ist:** Die Anwendung prüft nicht oder nicht überall, ob jemand etwas *darf*. Der Fall von oben gehört hierher. Andere Formen: Eine Verwaltungsseite ist nur versteckt, aber nicht gesperrt. Ein Benutzer ändert im Formular seine eigene Rolle. OWASP zählt auch untergeschobene Anfragen dazu (CSRF und SSRF, Kapitel @fremde-eingaben).

**Woran man es erkennt:** Melde dich mit zwei Konten an und versuche mit dem einen, die Daten des anderen zu öffnen.

**Was hilft:** Standardmäßig verweigern. **Zugriffskontrolle** (access control) an *einer* Stelle auf dem Server umsetzen und überall benutzen. Bei jedem Datensatz prüfen, wem er gehört. Verweigerte Zugriffe aufzeichnen.

```python
# falsch: jede angemeldete Person bekommt jede Rechnung
rechnung = lade_rechnung(nr)

# richtig: nur die eigene, sonst "nicht gefunden"
rechnung = lade_rechnung(nr, kunde=sitzung.kunde)
```

Du kennst das Prinzip: Es ist Default Deny aus Kapitel @firewalls-planen, nur eine Schicht höher.

### A02: Security Misconfiguration (Fehlkonfiguration)

**Was es ist:** Standardpasswörter, eingeschaltete Testfunktionen, Fehlermeldungen mit Innenleben, offene Verwaltungsoberflächen, zu weite Rechte in der Cloud. Eine **Fehlkonfiguration** (security misconfiguration) steckt nicht im Programm, sondern in seiner Einrichtung.

**Woran man es erkennt:** Rufe eine Seite auf, die es nicht gibt. Verrät die Fehlermeldung Pfade, Versionen oder Datenbankabfragen?

**Was hilft:** Kapitel @systeme-haerten. Dazu eine gehärtete Vorlage, die für Test und Betrieb gleich ist.

### A03: Software Supply Chain Failures (Schwächen in der Lieferkette)

**Was es ist:** Eine heutige Anwendung besteht zum größten Teil aus fremden Bausteinen. Diese **Software-Lieferkette** (software supply chain) umfasst Bibliotheken, Container-Abbilder, Entwicklungswerkzeuge und den Weg der Updates. Ein veralteter oder unterwanderter Baustein macht die ganze Anwendung angreifbar.

**Woran man es erkennt:** Frage den Hersteller nach einer Liste der verwendeten Bestandteile, der **SBOM** (software bill of materials). Kann er sie nicht liefern, weiß er es selbst nicht.

**Was hilft:** Bestandteile automatisch auf bekannte Lücken prüfen, Versionen festschreiben, nur aus vertrauenswürdigen Quellen beziehen, Unbenutztes entfernen.

### A04: Cryptographic Failures (Schwächen bei der Verschlüsselung)

**Was es ist:** Daten werden unverschlüsselt übertragen, Passwörter mit schnellen Hashes gespeichert, Schlüssel liegen im Quelltext.

**Woran man es erkennt:** Prüfe mit `nmap --script ssl-enum-ciphers`, welche Verfahren der Server zulässt. Suche im Quelltext nach `password=` und `BEGIN PRIVATE KEY`.

**Was hilft:** Kapitel @kryptografie. Überall TLS, Passwörter mit Argon2id, Schlüssel in einem dafür vorgesehenen Speicher.

### A05: Injection (Einschleusen von Befehlen)

**Was es ist:** Eine Eingabe wird nicht als Text behandelt, sondern als Teil eines Befehls (Abbildung @einschleusen). **Injection** betrifft Datenbankabfragen, Kommandozeilen, aber auch HTML-Seiten. Ein Beispiel mit einer Anmeldung:

```python
# falsch: die Eingabe wird Teil des Befehls
abfrage = f"SELECT name, rolle FROM nutzer WHERE name = '{eingabe}' AND passwort = '{pw}'"
```

Gibt jemand als Namen `' OR 1=1 --` ein, lautet die Abfrage: „Name ist leer *oder* 1 ist gleich 1“, und alles danach gilt als Kommentar. Unser Versuch mit einer Testdatenbank lieferte ohne gültiges Passwort sämtliche Benutzer:

```text
unsicher: [('jonas', 'admin'), ('gast', 'gast')]
```

Die Lösung ist einfach und seit Jahrzehnten bekannt. Befehl und Daten werden getrennt übergeben:

```python
# richtig: die Eingabe bleibt immer Text
abfrage = "SELECT name, rolle FROM nutzer WHERE name = ? AND passwort = ?"
db.execute(abfrage, (eingabe, pw))
```

```text
sicher:   []
```

Dieselbe Eingabe, kein Treffer. (Dass hier Passwörter im Klartext verglichen werden, wäre für sich schon ein Fall für A04.)

Zu dieser Gruppe gehört auch **Cross-Site-Scripting** (XSS). Dabei schleust jemand Programmcode in eine Seite ein, der dann im Browser *anderer* Besucher läuft, etwa über ein Kommentarfeld. Aus `<script>` muss bei der Ausgabe harmloser Text werden. Gute Webframeworks erledigen das von selbst, solange man es ihnen nicht verbietet.

**Woran man es erkennt:** Gib in jedes Feld einen einzelnen Apostroph ein. Eine Datenbankfehlermeldung ist ein deutliches Zeichen.

**Was hilft:** Abfragen mit Platzhaltern (prepared statements), automatische Umwandlung bei der Ausgabe (output encoding), strenge Prüfung der Eingaben und eine Datenbankanmeldung mit minimalen Rechten. Kapitel @fremde-eingaben geht die übrigen Arten der Injection einzeln durch.

### A06: Insecure Design (unsicherer Entwurf)

**Was es ist:** Der Fehler liegt schon im Plan. Ein **unsicherer Entwurf** lässt sich auch durch fehlerfreies Programmieren nicht retten. Beispiel: Das Zurücksetzen des Passworts verlangt den Geburtsort als Antwort. Den kennt halb Facebook.

**Woran man es erkennt:** Stelle zu jeder Funktion eine Frage wie in Übung @übung-deine-regelmatrix, Teil D: *Wie würde ich das missbrauchen?* Tausend Bestellungen, negative Mengen, zwei Klicks gleichzeitig?

**Was hilft:** Ein Bedrohungsmodell *vor* der Entwicklung (Kapitel @risiken). Zu jeder Anforderung auch eine schreiben, was *nicht* gehen darf.

### A07: Authentication Failures (Schwächen bei der Anmeldung)

**Was es ist:** Beliebig viele Fehlversuche, schwache Passwörter, eine **Sitzung** (session), die nach dem Abmelden weiterlebt. Die Sitzung ist der Zustand „diese Person ist angemeldet“, meist erkennbar an einem Cookie. Wer es stiehlt, braucht kein Passwort.

**Woran man es erkennt:** Kopiere das Sitzungs-Cookie, melde dich ab und verwende es erneut. Funktioniert es noch?

**Was hilft:** Zweiter Faktor, zentrale Anmeldung statt eigener, Bremse bei Fehlversuchen, Sitzungen auf dem Server beenden. Die sicheren Einstellungen für Cookies stehen in Kapitel @fremde-eingaben.

### A08: Software or Data Integrity Failures (fehlende Prüfung auf Unversehrtheit)

**Was es ist:** Die Anwendung vertraut Daten oder Programmteilen, ohne ihre Herkunft zu prüfen: ein Update ohne Signatur, ein Cookie, in dem `rolle=gast` steht und das niemand gegen Änderungen schützt.

**Was hilft:** Signaturen prüfen (Kapitel @kryptografie), dem Browser nichts anvertrauen, was über Rechte entscheidet.

### A09: Security Logging and Alerting Failures (fehlende Protokolle und Alarme)

**Was es ist:** Der Einbruch geschieht, und niemand merkt es. Du kennst die Folgen aus Kapitel @hochschulnetz.

**Woran man es erkennt:** Melde dich zehnmal falsch an. Steht das irgendwo? Hat es jemand erfahren?

**Was hilft:** Kapitel @ueberwachen. Aufzeichnen, was mit Anmeldung und Rechten zu tun hat, und zwar ohne Passwörter und andere Geheimnisse mitzuschreiben.

### A10: Mishandling of Exceptional Conditions (falscher Umgang mit Ausnahmefällen)

**Was es ist:** Neu in der Ausgabe 2025. Etwas Unerwartetes geschieht, und die Anwendung reagiert falsch: Sie stürzt ab, verrät Einzelheiten oder lässt im Zweifel *durch*. Beispiel: Der Dienst zur Rechteprüfung antwortet nicht, und die Anwendung behandelt das wie ein Ja.

```python
try:
    erlaubt = pruefe_recht(person, akte)
except Zeitueberschreitung:
    erlaubt = False      # im Zweifel nein, und aufzeichnen
    protokoll.warning("Rechtepruefung nicht erreichbar")
```

**Was hilft:** Fehler dort behandeln, wo sie auftreten. Im Zweifel verweigern. Halb erledigte Vorgänge vollständig zurücknehmen. Nach außen eine knappe Meldung, nach innen eine ausführliche.

### Alle zehn auf einen Blick

| Nr. | Risiko | Kernfrage | Mehr dazu |
|---|---|---|---|
| A01 | Broken Access Control | Darf diese Person das? | Kapitel @firewalls-planen, Default Deny |
| A02 | Security Misconfiguration | Ist es richtig eingerichtet? | Kapitel @systeme-haerten |
| A03 | Software Supply Chain Failures | Woraus besteht es? | Kapitel @schwachstellen |
| A04 | Cryptographic Failures | Ist es richtig verschlüsselt? | Kapitel @kryptografie |
| A05 | Injection | Wird Eingabe zu Befehl? | dieses Kapitel und @fremde-eingaben |
| A06 | Insecure Design | War schon der Plan falsch? | Kapitel @risiken |
| A07 | Authentication Failures | Ist es wirklich diese Person? | Kapitel @kryptografie und @zentrale-anmeldung |
| A08 | Software or Data Integrity Failures | Ist es unverändert? | Kapitel @kryptografie |
| A09 | Security Logging and Alerting Failures | Merkt es jemand? | Kapitel @ueberwachen |
| A10 | Mishandling of Exceptional Conditions | Was passiert im Fehlerfall? | dieses Kapitel |

## Prüfen mit ZAP

**ZAP** (Zed Attack Proxy) ist ein freies Programm zum Testen von Webanwendungen. Du findest es oft noch unter dem Namen „OWASP ZAP“. Seit 2023 gehört es nicht mehr zu OWASP [2].

ZAP hat zwei Arbeitsweisen, und der Unterschied ist wichtig:

- **Passiv** sieht es sich an, was die Anwendung ausliefert, und meldet Auffälliges wie fehlende Schutzeinstellungen. Es verändert nichts.
- **Aktiv** verschickt es Tausende manipulierter Anfragen. Dabei entstehen Einträge, E-Mails und Bestellungen, und Daten können kaputtgehen. Aktiv testest du *nur* im Labor oder auf einem Testsystem mit ausdrücklicher Erlaubnis.

Für den Anfang genügt die passive Kurzprüfung. Weil die Labormaschinen kein Internet haben, muss das Abbild vorher in der Vorlage geladen sein. Erzeuge `admin` danach neu aus der Vorlage und sichere vorher, was du behalten willst, etwa deine Schlüssel:

```console
$ podman pull ghcr.io/zaproxy/zaproxy:stable
```

Dann von `admin` aus:

```console
$ mkdir -m 777 bericht
$ podman run --rm -v ./bericht:/zap/wrk/:rw ghcr.io/zaproxy/zaproxy:stable \
    zap-baseline.py -t http://10.10.30.10:3000 -r bericht.html
```

Die Kurzprüfung folgt etwa eine Minute lang allen Links und schreibt einen Bericht [3]. Bei unserem Lauf gegen Juice Shop blieben 59 Prüfungen ohne Befund, drei ergaben eine Warnung, darunter eine fehlende *Content Security Policy*. Mit dieser Angabe schreibt eine Website dem Browser vor, woher er Programmcode laden darf. Endet der Befehl mit dem Rückgabewert 2, ist nichts kaputt: Es gab Warnungen.

### Was ein Scanner nicht findet

Automatische Werkzeuge erkennen fehlende Einstellungen und manche Injection. Dass Kundin A die Rechnung von Kunde B sieht, bemerken sie nicht, denn dafür müssten sie wissen, wem welche Rechnung gehört. Gerade das wichtigste Risiko, A01, findest du nur mit Nachdenken. Der Testing Guide von OWASP [4] führt Schritt für Schritt durch solche Prüfungen.

## Wenn du nicht selbst programmierst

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

Nicht enthalten ist die Härtung der Server dahinter. Sie gehört in einen IS-Penetrationstest, den Abschnitt @die-schriftliche-erlaubnis beschreibt. Für ein vollständiges Bild empfiehlt das BSI beides. Vor dem Test stellst du bereit:

- Adresse der Anwendung und Testkonten, am besten zwei je Rolle, damit sich A01 prüfen lässt,
- eine Beschreibung der Bestandteile und Versionen,
- eine Ansprechperson für die gesamte Dauer,
- die Zustimmung des Hosters.

Wiederhole die Prüfung nach größeren Änderungen, spätestens alle drei Jahre.

### Cloud-Dienste einkaufen: BSI C5

Läuft die Anwendung bei einem Cloud-Anbieter, kannst du dessen Rechenzentrum nicht selbst prüfen. Dafür gibt es den **C5** (Cloud Computing Compliance Criteria Catalogue) des BSI. Er legt Mindestanforderungen an Cloud-Dienste fest. Ein Wirtschaftsprüfer untersucht, ob der Anbieter sie erfüllt, und stellt ein *Testat* aus, kein Zertifikat. Zwei Arten solltest du unterscheiden [8]:

- **Typ 1:** Die Schutzmaßnahmen sind zu einem *Stichtag* angemessen geplant.
- **Typ 2:** Sie haben über einen *Zeitraum* nachweislich gewirkt. Das ist deutlich mehr wert.

Mit einem Logo auf der Website ist es nicht getan. Lass dir den Bericht geben und lies vier Stellen:

1. Gilt er für genau den Dienst und die Region, die du nutzt?
2. Ist es Typ 2, und welcher Zeitraum wurde geprüft?
3. Welche Abweichungen hat der Prüfer festgestellt?
4. Was muss *der Kunde* selbst tun? Der Bericht nennt das „korrespondierende Kontrollen der Cloud-Kunden“, auf Englisch *Complementary User Entity Controls* (CUEC).

Zum vierten Punkt führt der Katalog selbst bei ausgewählten Kriterien auf, was Kunden typischerweise beitragen müssen, betont aber, dass diese Liste nicht abschließend ist [8]. Maßgeblich ist der Bericht zu deinem Dienst. Der Anbieter schützt Gebäude, Hardware und Plattform. Konten, Rechte und Einstellungen bleiben deine Aufgabe, und dort passieren A01 und A02.

Die aktuelle Fassung C5:2026 erschien im Frühjahr 2026. Bis Mitte 2027 wirst du noch Berichte nach C5:2020 sehen, denn verbindlich wird die neue Fassung erst für Stichtage und Prüfzeiträume, die ab dem 1. Juni 2027 liegen oder beginnen [8]. Welche Fragen ein Büro vor der Unterschrift stellt und was es danach einstellt, steht in Kapitel @buero-cloud. Den Aufbau eigener Server und Netze bei einem Cloud-Anbieter behandelt dieses Buch nicht.

### Schutz davor: der Webproxy

Kannst du die Anwendung nicht ändern, hilft der Webproxy aus Kapitel @hochschulnetz. Er kann Anmeldung und zweiten Faktor davorsetzen, die Zahl der Anfragen begrenzen und Verwaltungsseiten nur internen Adressen zeigen. Eine **Web Application Firewall** (WAF) erkennt zusätzlich typische Angriffsmuster. Sie ist ein Sicherheitsnetz, keine Reparatur. Den Fall der Kundin mit der Rechnung hätte sie nicht bemerkt, denn die Anfrage sah völlig normal aus.

## Übung: Juice Shop

Juice Shop ist ein absichtlich verwundbarer Webshop von OWASP mit über hundert Aufgaben. Die Anwendung erkennt selbst, wenn du eine gelöst hast. Den Browser benutzt du auf `buero`, dem Arbeitsplatz im LAN des Labors (Einrichtung in Abschnitt @das-labor-aufbau).

> Was du hier tust, kann gegen eine fremde Website ohne Erlaubnis strafbar sein (Kapitel @erlaubnis). Prüfe die Adresse, bevor du beginnst: `http://10.10.30.10:3000`.

**Teil A: Kennenlernen (20 Minuten).** Lege zwei Konten an und benutze den Shop wie eine Kundin. Notiere, welche Daten zu einer Person gehören.

**Teil B: Selbst prüfen (60 Minuten).** Suche ohne Werkzeuge nach je einem Beispiel für A01, A02 und A05. Halte zu jedem fest: Was hast du eingegeben, was geschah, welches Risiko ist es, was wäre die Gegenmaßnahme?

**Teil C: Prüfen lassen (30 Minuten).** Führe die Kurzprüfung mit ZAP aus. Ordne zwei Funde einer Kategorie zu. Welche deiner eigenen Funde hat ZAP *nicht* entdeckt?

**Teil D: Spuren suchen (30 Minuten).** Welche deiner Versuche finden sich in Protokollen wieder? Sieh auf `web` mit `podman logs juice` nach, dazu bei Suricata und auf `wacht`. Was müsste die Anwendung zusätzlich aufzeichnen?

**Teil E: Anbieter prüfen (20 Minuten).** Stelle die sechs Fragen aus Abschnitt @wenn-du-nicht-selbst-programmierst zu einer Anwendung, die du wirklich benutzt. Suche die Antworten in Dokumentation und Vertrag.

<details>
<summary>Lösungshinweise</summary>

**Teil B:** Für A01: Sieh dir in den Entwicklerwerkzeugen des Browsers an (in Firefox Taste F12, Bereich „Netzwerk“), welche Anfrage der Shop beim Öffnen des Warenkorbs schickt, und achte auf Zahlen darin. Für A02: Rufe Adressen auf, die es nicht gibt, und suche nach Verzeichnissen, die mehr zeigen als gedacht. Für A05: Beginne beim Anmeldeformular mit einem einzelnen Apostroph und lies die Fehlermeldung. Die offizielle Begleitlektüre von Juice Shop enthält abgestufte Hinweise und Lösungen.

**Teil C:** Typisch ist, dass ZAP fehlende Schutzeinstellungen meldet (A02), den fremden Warenkorb aber nicht.

**Teil D:** Für Suricata mit unseren Laborregeln sind diese Zugriffe unsichtbar, denn es sind gewöhnliche Webanfragen. Nur die Anwendung selbst weiß, dass Person A gerade den Warenkorb von B angefragt hat. Genau das meint A09.

</details>

### So prüfst du deine Lösung

- Drei eigene Funde sind beschrieben, zugeordnet und mit einer Gegenmaßnahme versehen.
- Mindestens ein Fund stammt nicht vom Scanner.
- `web` ist auf den Sicherungspunkt von vor der Übung zurückgesetzt.

## Zusammenfassung

- Webanwendungen stehen offen und müssen sich selbst schützen.
- Alles, was vom Browser kommt, kann erfunden sein. Geprüft wird auf dem Server.
- Die OWASP Top 10:2025 ordnen die wichtigsten Risiken. An erster Stelle steht die Frage: Darf diese Person das?
- Injection verschwindet, wenn Befehl und Daten getrennt übergeben werden.
- Im Fehlerfall wird verweigert, nicht durchgelassen.
- Scanner finden Einstellungen, keine Denkfehler.
- Wer einkauft, stellt Anforderungen mit dem ASVS, bevor er unterschreibt, und liest bei Cloud-Diensten den C5-Bericht.

### Kontrollfragen

1. Eine Schaltfläche „Löschen“ wird normalen Benutzern nicht angezeigt. Ist die Funktion damit geschützt?
2. Der Anbieter sagt: „Wir verwenden HTTPS, also ist die Anwendung sicher.“ Welche der zehn Risiken betrifft das?
3. Warum hätte eine Web Application Firewall im Fall aus Abschnitt @eine-zahl-in-der-adresszeile nicht geholfen?
4. Eine Anwendung zeigt bei Fehlern die vollständige Datenbankabfrage an. Welche Kategorien berührt das?

<details>
<summary>Antworten</summary>

1. Nein. Die Anfrage dahinter lässt sich auch ohne Schaltfläche abschicken. Der Server muss das Recht prüfen.
2. Nur einen Teil von A04. Die anderen neun sind davon unberührt.
3. Die Anfrage nach Rechnung 1040 unterscheidet sich in der Form nicht von der nach 1041. Nur die Anwendung weiß, wem welche gehört.
4. A02, weil eine Einstellung für die Entwicklung im Betrieb aktiv ist, und A10, weil der Fehlerfall schlecht behandelt wird. Außerdem hilft die Meldung bei A05.

</details>

### Neue Begriffe

OWASP, Zugriffskontrolle, Injection, Cross-Site-Scripting, Fehlkonfiguration, Software-Lieferkette, SBOM, Unsicherer Entwurf, Sitzung, Web Application Firewall, ASVS, IS-Webcheck, C5. Kurze Erklärungen stehen im Glossar (Kapitel @glossar).

### Ausblick

Die zehn Risiken sind die Landkarte. Kapitel @fremde-eingaben geht an die Stelle, an der die meisten Angriffe auf Webanwendungen ansetzen: Text, Links und Dateien, die von außen kommen. Dort geht es auch um das Cookie, an dem eine Anmeldung hängt.

## Quellen {-}

1. OWASP Top 10:2025, <https://top10.owasp.org/2025/>
2. ZAP: ZAP is no longer an OWASP project, <https://www.zaproxy.org/docs/nowaspzap/>
3. ZAP Baseline Scan, <https://www.zaproxy.org/docs/docker/baseline-scan/>
4. OWASP Web Security Testing Guide, Version 4.2, <https://wstg.owasp.org/v4.2/>
5. OWASP Application Security Verification Standard 5.0.0, <https://github.com/OWASP/ASVS>
6. OWASP Cheat Sheet Series, <https://cheatsheetseries.owasp.org>
7. BSI: Ein Praxis-Leitfaden für den IS-Webcheck, Version 1.6, 31. Januar 2020, <https://epflicht.ulb.uni-bonn.de/download/pdf/594006>
8. BSI: Cloud Computing Compliance Criteria Catalogue (C5:2026), deutsche Fassung, Version 1.1.1, Erstveröffentlichung am 7. April 2026, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/CloudComputing/Anforderungskatalog/2026/C5_2026.pdf?__blob=publicationFile>
