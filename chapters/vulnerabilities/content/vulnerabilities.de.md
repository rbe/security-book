# Schwachstellen und Warnmeldungen

**Lernziel:** Nach diesem Kapitel kannst du eine Warnmeldung lesen und begründet entscheiden, ob du sofort, später oder gar nicht handelst.

**Voraussetzungen:** Kapitel @risks, @nmap und @hardening-servers.

## 160 neue Lücken, jeden Tag {#new-holes-every-day}

Jonas hat den Newsletter mit Sicherheitswarnungen abonniert. Am ersten Tag liest er jede Meldung. Am dritten überfliegt er sie. Nach zwei Wochen legt eine Regel im Postfach sie ungelesen in einen Ordner. In der sechsten Woche ist eine dabei, die das Büro betrifft.

Niemand kann 160 neue Schwachstellen pro Tag beurteilen, so viele zählte das BSI zuletzt (Kapitel @risks). Das muss auch niemand. Fast alle betreffen Programme, die du nicht hast. Von den übrigen ist nur ein kleiner Teil unter *deinen* Umständen gefährlich. Du musst lernen, schnell und begründet auszusortieren.

## Die Sprache der Warnmeldungen {#the-language-of-advisories}

### CVE: ein Name für jede Lücke

Eine **CVE**-Nummer (Common Vulnerabilities and Exposures) wie `CVE-2024-6387` benennt genau eine Schwachstelle, damit Hersteller, Medien und Werkzeuge vom selben sprechen. Die erste Zahl ist das Jahr, die zweite fortlaufend. Mehr als ein Name ist sie nicht. Über die Gefährlichkeit sagt sie nichts.

Beschreibungen und Bewertungen dazu sammeln Datenbanken. Lange war die amerikanische NVD (National Vulnerability Database) die wichtigste. Seit April 2026 bearbeitet sie nur noch einen ausgewählten Teil der Einträge ausführlich [1]. Die europäische Datenbank **EUVD** (European Vulnerability Database) der Behörde ENISA ist seit 2025 in Betrieb und verwendet dieselben CVE-Nummern [2]. Für dich folgt daraus: Verlass dich nicht darauf, dass *eine* Datenbank vollständig ist. Die beste Quelle ist meist der Hersteller deines Systems.

### CVSS: Schwere, nicht Risiko

**CVSS** (Common Vulnerability Scoring System) bewertet eine Schwachstelle mit einer Zahl von 0 bis 10:

| Wert | Stufe |
|---|---|
| 0,1 bis 3,9 | niedrig (low) |
| 4,0 bis 6,9 | mittel (medium) |
| 7,0 bis 8,9 | hoch (high) |
| 9,0 bis 10,0 | kritisch (critical) |

Der veröffentlichte Wert ist fast immer der *Grundwert* (base score). Er beschreibt den schlimmsten vernünftigen Fall auf einem ungeschützten System und kennt deine Umgebung nicht. Die Organisation FIRST, die CVSS herausgibt, sagt ausdrücklich, dass er allein nicht zur Reihenfolge der Updates taugt [3].

Erinnere dich an Kapitel @risks. Schwachstelle und Risiko sind verschiedene Dinge. CVSS misst das Erste. Zum Risiko fehlen zwei Angaben, die nur du kennst: *Kommt jemand heran?* Und: *Was hängt daran?*

### Wird sie schon ausgenutzt?

Die wichtigste Zusatzfrage beantworten zwei freie Quellen:

- **KEV** (Known Exploited Vulnerabilities), ein Katalog der amerikanischen Behörde CISA (Cybersecurity and Infrastructure Security Agency), listet Schwachstellen, die *nachweislich* ausgenutzt werden. Auch die EUVD führt eine solche Ansicht.
- **EPSS** (Exploit Prediction Scoring System) schätzt die Wahrscheinlichkeit, dass eine Schwachstelle in den nächsten 30 Tagen ausgenutzt wird. Für die große Mehrheit ist sie gering: Im März 2022 lagen 88 Prozent aller bewerteten Schwachstellen unter zehn Prozent [10].

Eine „mittlere“ Lücke im KEV-Katalog ist dringender als eine „kritische“, die bisher nur in einem Fachaufsatz vorkommt.

### Wörter in Warnmeldungen

Drei Ausdrücke kommen immer wieder vor. Abschnitt @attacks-on-programs erklärt die Fehler dahinter:

- **Out-of-bounds write:** Das Programm schreibt über das Ende seines Speichers hinaus. Der Pufferüberlauf ist das bekannteste Beispiel.
- **Use after free** (Zugriff nach Freigabe): Das Programm benutzt Speicher, den es schon zurückgegeben hat.
- **Race condition** (Wettlauf): Zwei Dinge geschehen gleichzeitig, und das falsche ist schneller. `CVE-2024-6387` ist so ein Fall, im SSH-Server. Damit konnte jemand von außen und ohne Anmeldung Code ausführen. OpenBSD war dank eines sicheren Verfahrens von 2001 nicht betroffen [11].

Bei den ersten beiden gehst du davon aus, dass fremder Code laufen kann, auch wenn die Meldung nur von einem Absturz spricht. Bei `CVE-2024-1086`, einem Zugriff nach Freigabe im Linux-Kernel, wird ein lokaler Benutzer zum Administrator. Die Schwachstelle steht seit dem 30. Mai 2024 im KEV-Katalog und wird nachweislich für Erpressungssoftware benutzt [12]. Sie steckt in `nf_tables`, dem Teil, der Pakete filtert. Die Firewall selbst war die Schwachstelle, deshalb hätte keine Regel geholfen. Ein Update half.

Gegen eine Zero-Day-Lücke (Abschnitt @attacks-on-programs) hilft kein Update, weil es noch keine Korrektur gibt. Dagegen helfen die Schichten aus den vorigen Kapiteln.

## Woher die Meldungen kommen {#where-the-advisories-come-from}

Eine **Warnmeldung** (advisory) beschreibt eine Schwachstelle, betroffene Versionen und die Abhilfe. Abonniere wenige Quellen, die zu deinem Bestandsverzeichnis aus Kapitel @nmap passen:

| Quelle | Für wen |
|---|---|
| Der Hersteller deiner Systeme | Immer zuerst |
| OpenBSD: Seite **Errata** je Version | Wer OpenBSD betreibt |
| Debian Security Tracker und Mailingliste | Wer Debian betreibt |
| BSI, Warn- und Informationsdienst (WID) von CERT-Bund | Deutschsprachiger Überblick, einstellbar nach Produkten [4] |
| DFN-CERT | Hochschulen und Forschung in Deutschland |
| CISA, die amerikanische Behörde für Cybersicherheit | Englischsprachig, sinnvoll als Ergänzung: Warnungen vor laufenden Angriffen und der KEV-Katalog [5] |

Ein **CERT** (Computer Emergency Response Team) ist eine Gruppe von Fachleuten, die vor Schwachstellen warnt und bei Vorfällen hilft. Es gibt viele davon, jedes für einen eigenen Kreis. CERT-Bund gehört zum BSI und ist zuerst für die Bundesverwaltung da, DFN-CERT für die Einrichtungen im Deutschen Forschungsnetz.

Beim WID kannst du ein Profil mit deinen Produkten anlegen. Damit wird aus der Flut ein Rinnsal. Die halbe Stunde dafür ist gut angelegt.

### Nachrichten: mitlesen, nicht abarbeiten

Warnmeldungen sagen dir, was du tun musst. Nachrichten erzählen, was gerade passiert: wer angegriffen wurde, wie die Täter vorgingen, worüber die Branche streitet. Das schärft den Blick, ersetzt aber keine Warnmeldung.

**Redaktionen** wählen aus, ordnen ein und machen auch Fehler:

- **heise security** (deutsch): Meldungen zu Lücken, Updates und Angriffen. Ein guter Anfang, wenn du nur eine Seite lesen willst. <https://www.heise.de/security>
- **Security-Insider** (deutsch): Fachportal für Unternehmen, auch zu Organisation, Recht und Datenschutz. Manche Inhalte verlangen eine Anmeldung. <https://www.security-insider.de>
- **The Hacker News** (englisch): viele kurze Meldungen zu Lücken, Schadsoftware und Angriffen. <https://thehackernews.com>
- **Dark Reading** (englisch): Hintergründe für Leute, die Sicherheit beruflich verantworten. <https://www.darkreading.com>
- **TechCrunch**, Rubrik Security (englisch): Datenpannen, Überwachung und Politik, weniger Technik. <https://techcrunch.com/category/security/>

**Eine Gemeinschaft** sammelt Links, ohne dass eine Redaktion sie prüft:

- **Hacker News** von Y Combinator (englisch): Mitglieder reichen Links ein, stimmen ab und diskutieren. Es geht um Technik aller Art, Sicherheit ist nur ein Teil davon. Wertvoll sind oft die Kommentare von Fachleuten, aber jeder darf schreiben. <https://news.ycombinator.com>

> **Verwechslungsgefahr:** *The Hacker News* und *Hacker News* haben nichts miteinander zu tun. Das eine ist ein Nachrichtenportal für IT-Sicherheit, das andere eine Linksammlung der amerikanischen Gründerförderung Y Combinator.

Fachportale leben von Werbung. Achte auf Hinweise wie „gesponsert“ oder „Pressemitteilung“: Dort spricht ein Anbieter, keine Redaktion.

Betrifft dich eine Nachricht, handle nicht nach dem Artikel. Suche darin die CVE-Nummer oder den Produktnamen und öffne damit die Meldung des Herstellers. Erst dort stehen die betroffenen Versionen und die Abhilfe verlässlich. Danach helfen dir die vier Fragen aus Abschnitt @deciding-in-five-minutes.

### Datenbanken: nachschlagen und vergleichen

Eine Datenbank abonnierst du nicht, du fragst sie. NVD, EUVD und KEV kennst du aus Abschnitt @the-language-of-advisories. Zwei weitere helfen dir, sobald du Software selbst baust oder aus freien Paketen zusammensetzt. Beide sind englisch:

- **OSV.dev** führt Meldungen zu freier Software aus vielen Quellen zusammen, darunter Paketsammlungen wie npm, PyPI und Maven sowie Linux-Distributionen wie Debian. Du fragst nach Paket und Version. Das Werkzeug `osv-scanner` prüft ganze Verzeichnisse und Bestandteillisten (SBOM, Kapitel @owasp). Grenze: Gekaufte Programme stehen nicht darin, und OpenBSD fehlt. <https://osv.dev>
- **GitHub Advisory Database** sammelt Meldungen zu Paketen für Programmiersprachen. Einträge mit dem Vermerk *reviewed* hat GitHub geprüft, *unreviewed* kommt ungeprüft aus der NVD. Liegt dein Code bei GitHub, warnt dich Dependabot auf dieser Grundlage. OSV.dev übernimmt die Datenbank, eine von beiden genügt also. <https://github.com/advisories>

**Vorfallsammlungen** beantworten eine andere Frage: Was ist anderen passiert, und wie?

- **EuRepoC** (englisch) ist ein europäisches Forschungsprojekt unter Leitung der Universität Heidelberg. Es erfasst öffentlich bekannte Vorfälle seit dem Jahr 2000, die politisch bedeutsam sind oder kritische Infrastruktur treffen. Grenze: Viele gewöhnliche Erpressungen von Firmen fehlen mit Absicht. Die Daten darfst du nur für nicht kommerzielle Zwecke nutzen. <https://eurepoc.eu/database/>
- **VERIS Community Database** (englisch) beschreibt über 11.000 öffentlich bekannte Vorfälle in einem einheitlichen Format, gut für eigene Auswertungen. Sie wird gepflegt, zuletzt im Dezember 2026. Grenze: Fast drei Viertel der Fälle stammen aus den USA, Gesundheitswesen und Behörden sind stark vertreten, und manche Jahre sind kaum erfasst. Vergleiche deshalb keine Jahre miteinander. <https://github.com/vz-risk/vcdb>
- **Verizon DBIR** (Data Breach Investigations Report, englisch) ist keine Datenbank, sondern ein kostenloser Jahresbericht. Die Ausgabe 2026 wertet über 31.000 Vorfälle aus. Wenn du nur eine dieser drei Quellen ansiehst, nimm diese: Sie zeigt am schnellsten, auf welchen Wegen Angreifer hineinkommen. Grenze: Die Zahlen hängen davon ab, welche Partner Daten liefern. <https://www.verizon.com/dbir>

> **Vorsicht:** Aus solchen Sammlungen kannst du nicht ablesen, wie wahrscheinlich ein Angriff auf *dich* ist. Viele Vorfälle werden nie bekannt, und was bekannt wird, ist keine zufällige Auswahl. Nutze sie für Beispiele und Muster: Welche Wege kommen immer wieder vor, und wären sie bei dir offen?

### OpenBSD-Errata lesen

OpenBSD führt für jede Version eine Seite mit nummerierten Korrekturen, den **Errata**. Jeder Eintrag nennt Nummer, Art, Datum, betroffene Rechnerarten und eine Beschreibung. Ein Beispiel aus Version 8.0, sinngemäß [6]:

> **003, SECURITY FIX, 20. Oktober 2026, amd64 und octeon.** Bei IPsec mit AES-GMAC kann ein Angreifer aus der Ferne einen Speicherfehler im Kernel auslösen. AES-GCM ist nicht betroffen.

Das Wort *SECURITY* unterscheidet die Meldung von *RELIABILITY*, einer Korrektur für die Stabilität. Wer kein IPsec oder nur AES-GCM benutzt, ist nicht in Eile, spielt sie aber trotzdem ein. Das geht mit einem Befehl:

```console {on="fw, OpenBSD 8.0"}
# syspatch -c
# syspatch
```

`-c` zeigt nur, was aussteht. Nach einer Korrektur am Kernel ist ein Neustart fällig.

### Die Falle mit der Versionsnummer

nmap meldet auf einem Debian-12-Server `OpenSSH 9.2p1`. In der Warnmeldung zu `CVE-2024-6387` steht: „Betroffen sind Versionen vor 9.8“. Alarm?

Nicht unbedingt. Debian ändert während der Lebenszeit einer Version die Hauptnummern nicht, sondern überträgt die *Korrektur* in die vorhandene Fassung. Das heißt **Backport**. Ob sie enthalten ist, verrät der hintere Teil der Nummer:

```console {on="Debian 13"}
$ dpkg-query -W openssh-server
openssh-server  1:9.2p1-2+deb12u7
```

Der Debian Security Tracker sagt für diese Schwachstelle: behoben ab `1:9.2p1-2+deb12u3` [7]. Der Server ist also nicht betroffen, obwohl die Zahl 9.2 es vermuten lässt. Automatische Scanner stolpern regelmäßig darüber. Diese Prüfung brauchst du gleich wieder.

## Entscheiden in fünf Minuten {#deciding-in-five-minutes}

![Entscheidungsweg von der Meldung zur Maßnahme](../images/decision.de.svg)

*Abbildung: Vier Fragen führen zur Frist. Die meisten Meldungen enden bei der ersten.*

1. **Haben wir das?** Ein Blick ins Bestandsverzeichnis. Kein Treffer: fertig. Hier enden die meisten Meldungen.
2. **Trifft es auf unsere Version und Einstellung zu?** Dazu die Prüfung von oben. Wird die betroffene Funktion überhaupt benutzt?
3. **Kommt jemand heran?** Aus dem Internet, aus dem Gastnetz, nur aus der Technikverwaltung, nur nach Anmeldung?
4. **Wird es schon ausgenutzt?** KEV, Meldung des Herstellers, WID.

Daraus ergibt sich eine Frist. Lege sie *vorher* fest, dann wird im Ernstfall nicht verhandelt:

| Lage | Frist |
|---|---|
| Für Fremde erreichbar (Internet, Gastnetz) **und** wird ausgenutzt | sofort, auch nachts und am Wochenende |
| Für Fremde erreichbar, schwerwiegend | innerhalb von 3 Tagen |
| Nur intern erreichbar, schwerwiegend | innerhalb von 2 Wochen |
| Alles Übrige | mit dem nächsten regulären Update |

Die Zahlen sind Vorschläge. Wichtig ist, dass es welche gibt und dass sie erreichbar sind.

### Wenn es noch keine Korrektur gibt

Vier Möglichkeiten, von stark nach schwach:

1. Den Dienst vorübergehend abschalten.
2. Ihn nur noch für wenige Adressen erreichbar machen, mit der Firewall in einer Minute erledigt.
3. Die betroffene Funktion abschalten, wenn der Hersteller das als Abhilfe nennt.
4. Die Überwachung verschärfen und abwarten.

Notiere, welche du gewählt hast und wann du wieder nachsiehst. Übergangslösungen (workarounds) neigen dazu, ewig zu halten.

### War schon jemand da?

Bei einer Lücke, die bereits ausgenutzt wird, ist das Update nur die halbe Arbeit. Es schließt die Tür, wirft aber niemanden hinaus. Prüfe die Protokolle ab dem Zeitpunkt, an dem die Ausnutzung bekannt wurde, und zwar die auf der Sammelstelle. Findest du etwas, geht es mit Kapitel @responding weiter.

## Suchen lassen: der Schwachstellenscan {#let-it-search-the-vulnerability-scan}

Beim **Schwachstellenscan** (vulnerability scan) vergleicht ein Programm deine Systeme mit einer großen Sammlung bekannter Lücken. Verbreitet und frei ist die **Greenbone Community Edition**, deren Suchmaschine OpenVAS heißt. Das BSI beschreibt sie auf seinen Seiten [8].

Greenbone läuft im Labor als Gruppe von Containern in einer eigenen Maschine mit mindestens 4 GB Arbeitsspeicher und 20 GB Platz. Die offizielle Anleitung nennt Podman als Alternative, beschreibt die einzelnen Schritte aber nur für Docker [9]. Nimm hier deshalb Docker, dann passt die Anleitung. Die Maschine braucht zum Herunterladen der Prüfdaten Internet. Richte sie deshalb vollständig an `vmbr0` ein und hänge sie erst danach ins Labor.

### Zwei Blickwinkel

- **Ohne Anmeldung** (unauthenticated scan) sieht der Scanner, was ein Angreifer von außen sieht. Er rät Versionen aus Antworten und liegt öfter falsch.
- **Mit Anmeldung** (authenticated scan) bekommt er ein Konto auf dem Ziel und liest die installierten Pakete aus. Das ist viel genauer. Richte dafür ein eigenes Konto mit geringen Rechten ein und behandle dessen Zugangsdaten wie die eines Administrators, denn sie öffnen viele Türen.

### Der Bericht ist der Anfang

Ein erster Scan liefert leicht 200 Funde. Bevor du sie an jemanden weiterreichst, sortiere:

1. **Zusammenfassen.** Fünfzig Funde verschwinden oft mit *einem* Update.
2. **Fehlalarme prüfen.** Bei jedem wichtigen Fund von Hand nachsehen, ob er stimmt.
3. **Nach Risiko ordnen,** mit den Fragen aus Abschnitt @deciding-in-five-minutes.
4. **Einen Zuständigen und eine Frist** eintragen.
5. **Nach der Behebung erneut scannen.** Erst dann ist der Fund erledigt.

Einem Institut einen Bericht von 180 Seiten zu schicken, erzeugt keine Sicherheit, sondern Ablehnung. „Diese drei Dinge bis Freitag, hier ist die Anleitung“ wirkt.

> **Vorsicht:** Schwachstellenscans greifen tiefer ein als nmap und können empfindliche Geräte stören. Kündige sie an und beginne mit einem einzelnen Ziel.

### Ein kleines Werkzeug für Debian

Für einzelne Debian-Rechner genügt oft `debsecan`. Es vergleicht installierte Pakete mit dem Security Tracker:

```console {on="Debian 13"}
# apt install debsecan
# debsecan --suite trixie --only-fixed
```

`--only-fixed` zeigt nur Lücken, für die es bereits eine Korrektur gibt. Ist die Liste nicht leer, fehlt ein Update.

## Ein Updateplan {#an-update-plan}

Ein **Updateplan** (patch management) macht aus Einzelentscheidungen eine Gewohnheit:

| Wann | Was |
|---|---|
| täglich | Automatische Sicherheitsupdates laufen, das Ergebnis kommt als Bericht |
| täglich, 5 Minuten | Gefilterte Warnmeldungen ansehen |
| monatlich, fester Termin | Neustarts, Netzgeräte, alles ohne Automatik |
| vierteljährlich | Schwachstellenscan, Vergleich mit dem vorigen |
| halbjährlich | OpenBSD auf die neue Version heben |
| jährlich | Welche Geräte verlieren im nächsten Jahr die Unterstützung? |

Teste Updates auf einem weniger wichtigen System zuerst. Aber lass den Test nicht zur Ausrede werden: Ein Update, das drei Monate „getestet“ wird, schützt drei Monate lang niemanden.

## Übung: Drei Meldungen, drei Entscheidungen

**Teil A: Entscheiden (30 Minuten).** Drei erfundene Meldungen für das Planungsbüro. Entscheide mit den vier Fragen und lege eine Frist fest.

1. *CVSS 9,8, kritisch.* Ein Datenbankprodukt, Version 11 bis 14, lässt sich ohne Anmeldung übernehmen. Das Büro hat Version 13, sie lauscht auf `127.0.0.1`.
2. *CVSS 6,5, mittel, im KEV-Katalog.* Die Weboberfläche eines WLAN-Zugangspunkts gibt Konfigurationsdaten preis. Das Büro hat dieses Modell, die Oberfläche ist aus dem LAN und aus dem Gastnetz erreichbar.
3. *CVSS 9,1, kritisch.* Ein Mailserver, betroffen „vor Version 4.99“. Der Hoster des Büros betreibt ihn, eine Versionsnummer ist nicht bekannt.

**Teil B: Prüfen (45 Minuten).** Suche auf der Labormaschine `web` mit `nmap -sV` oder Greenbone nach Schwachstellen. Nimm drei Funde und bestätige oder widerlege sie von Hand. Benutze dazu die genaue Paketversion und den Debian Security Tracker.

**Teil C: Ordnen (15 Minuten).** Bringe die bestätigten Funde in eine Reihenfolge. Begründe sie, ohne das Wort CVSS zu benutzen.

**Teil D: Abonnieren (30 Minuten).** Richte für dein eigenes Bestandsverzeichnis höchstens drei Quellen für Warnmeldungen ein, dazu höchstens eine Nachrichtenseite. Notiere nach zwei Wochen: Wie viele Meldungen kamen, wie viele betrafen dich?

<details>
<summary>Lösungshinweise</summary>

**Teil A:**

1. Trotz 9,8 kein Notfall. Die Datenbank ist nur vom eigenen Rechner aus erreichbar. Frist zwei Wochen. Wer allerdings schon auf dem Server ist, könnte sie zur Rechteausweitung nutzen, deshalb nicht vergessen.
2. Der dringendste Fall, obwohl der Wert am niedrigsten ist: nachweislich ausgenutzt *und* für jeden Besucher erreichbar. Sofort die Oberfläche aus dem Gastnetz sperren, dann aktualisieren, dann prüfen, ob schon jemand da war.
3. Hier kannst du nicht selbst handeln, aber fragen. Schreibe dem Hoster heute: „Sind wir betroffen, und seit wann ist es behoben?“ Notiere, wann du ohne Antwort nachfragst.

**Teil B:** Rechne bei Funden ohne Anmeldung mit Fehlalarmen durch zurückübertragene Korrekturen. Juice Shop selbst wird kaum bekannte CVE-Nummern zeigen, obwohl es voller Lücken steckt. Es sind eigene Programmierfehler, die in keiner Datenbank stehen. Dafür ist Kapitel @owasp da.

</details>

### So prüfst du deine Lösung

- Jede Entscheidung nennt die Antwort auf alle vier Fragen.
- Alle drei Funde sind von Hand widerlegt oder bestätigt, mit Angabe der Quelle.
- Es gibt eine schriftliche Tabelle mit Fristen, der die Leitung zugestimmt hat.

## Zusammenfassung

- CVE ist ein Name, CVSS misst die Schwere, das Risiko bestimmst du.
- „Wird ausgenutzt“ schlägt jeden Punktwert.
- Ohne Bestandsverzeichnis kann man keine Meldung beurteilen.
- Vier Fragen: Haben wir das? Trifft es zu? Kommt jemand heran? Wird es ausgenutzt?
- Versionsnummern trügen, weil Korrekturen zurückübertragen werden.
- Ein Scanbericht ist Rohmaterial. Erst sortieren, dann verteilen, dann nachmessen.
- Nach dem Schließen einer ausgenutzten Lücke folgt die Frage, wer schon da war.

### Kontrollfragen

1. Zwei Lücken, eine mit 9,8, eine mit 5,3. Unter welchen Umständen ziehst du die zweite vor?
2. Warum findet ein Scan mit Anmeldung mehr und zugleich weniger Falsches?
3. Der Hersteller hat eine Lücke gemeldet, eine Korrektur gibt es noch nicht. Was tust du in den nächsten zehn Minuten?
4. Ein Scan meldet null Funde. Ist das System sicher?

<details>
<summary>Antworten</summary>

1. Wenn die zweite aus dem Internet erreichbar ist oder bereits ausgenutzt wird, die erste dagegen nur schwer erreichbar ist.
2. Er liest die installierten Pakete aus, statt aus Netzantworten zu raten. So sieht er auch Programme, die nicht im Netz lauschen, und erkennt zurückübertragene Korrekturen.
3. Prüfen, ob du betroffen und wie du erreichbar bist, dann den Zugang mit der Firewall einschränken oder den Dienst abschalten und einen Zeitpunkt für die nächste Prüfung notieren.
4. Nein. Der Scan kennt nur bekannte Lücken in bekannten Programmen. Eigene Fehler, schwache Passwörter und falsche Rechte findet er oft nicht.

</details>

### Neue Begriffe

CVE, EUVD, CVSS, KEV, EPSS, Warnmeldung, Errata, CERT, Schwachstellenscan, Backport, Updateplan. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Bekannte Lücken in fertigen Programmen lassen sich nachschlagen. In selbst entwickelten Webanwendungen steckt etwas anderes: Fehler, die noch niemand beschrieben hat, aber fast immer demselben Muster folgen. Diese Muster hat OWASP gesammelt, und ihnen widmet sich Kapitel @owasp.

## Quellen {-}

1. Help Net Security: NIST will enrich only highest-risk CVEs going forward, 16. April 2026, <https://www.helpnetsecurity.com/2026/04/16/nist-national-vulnerability-database-nvd-enrichment/>
2. ENISA: European Vulnerability Database, <https://euvd.enisa.europa.eu>
3. FIRST: Common Vulnerability Scoring System v4.0, User Guide, <https://www.first.org/cvss/>
4. BSI: Warn- und Informationsdienst, <https://wid.cert-bund.de>
5. CISA: Cybersecurity Alerts & Advisories, <https://www.cisa.gov/news-events/cybersecurity-advisories>
6. OpenBSD 8.0 Errata, <https://www.openbsd.org/errata80.html>
7. Debian Security Tracker, CVE-2024-6387, <https://security-tracker.debian.org/tracker/CVE-2024-6387>
8. BSI: Open Vulnerability Assessment System (OpenVAS), <https://www.bsi.bund.de>
9. Greenbone Community Containers, <https://greenbone.github.io/docs/latest/22.4/container/index.html>
10. FIRST: Probability, Percentiles, and Binning. How to understand and interpret EPSS Scores, <https://www.first.org/epss/articles/prob_percentile_bins>
11. Qualys: regreSSHion, Remote Unauthenticated Code Execution Vulnerability in OpenSSH server, 1. Juli 2024, <https://blog.qualys.com/vulnerabilities-threat-research/2024/07/01/regresshion-remote-unauthenticated-code-execution-vulnerability-in-openssh-server>
12. CISA: Known Exploited Vulnerabilities Catalog, CVE-2024-1086, <https://www.cisa.gov/known-exploited-vulnerabilities-catalog?search_api_fulltext=CVE-2024-1086>

<!-- translated from 279c61173674895614fb1ce4fe83e5b36e4f4123 -->
