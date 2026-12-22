# Kapitel 4: Kryptografie verstehen und anwenden

**Lernziel:** Nach diesem Kapitel kannst du ein TLS-Zertifikat prüfen und einen SSH-Zugang auf Schlüssel umstellen, ohne dich auszusperren.

**Voraussetzungen:** Kapitel 2 und 3. Für die Übungen brauchst du die Labormaschinen `admin`, `fw` und `web`.

## 4.1 Die geänderte Kontonummer

Das Planungsbüro bekommt eine Rechnung per E-Mail. Das PDF sieht aus wie immer: Logo, Anschrift, Projektnummer, alles stimmt. Nur die Kontonummer ist neu, darunter steht ein freundlicher Hinweis auf die Umstellung der Bankverbindung. Die Buchhaltung überweist. Zwei Wochen später fragt der Lieferant, wo sein Geld bleibt.

Jemand hatte Zugriff auf ein Postfach, hat die echte Rechnung abgefangen, die Kontonummer ersetzt und sie weitergeschickt. Der Inhalt war nicht geheim, das Problem lag nicht bei der Vertraulichkeit. Verletzt waren Integrität und Authentizität: Niemand konnte erkennen, dass das Dokument verändert war und nicht mehr vom Lieferanten stammte.

Bei Kryptografie denken die meisten an Geheimhaltung. In der Praxis sind die beiden anderen Aufgaben mindestens so wichtig. Dieses Kapitel erklärt die Bausteine so weit, dass du sie richtig einsetzt. Selbst entwickeln solltest du nichts davon. Das ist die erste Regel der angewandten Kryptografie: **Benutze geprüfte Verfahren und geprüfte Programme.** Selbst erdachte Verschlüsselung wirkt fast immer nur auf ihren Erfinder sicher.

## 4.2 Die Bausteine

### Hashfunktion: der Fingerabdruck

Eine **Hashfunktion** (hash function) macht aus beliebig vielen Daten eine kurze Zeichenfolge fester Länge. Dieselben Daten ergeben immer dasselbe Ergebnis. Ändert sich ein einziges Zeichen, sieht das Ergebnis völlig anders aus:

```console
$ echo 'Rechnung: 100 Euro' | sha256sum
722ab7086a570d259a6d9ce3f1b5c056391c1ac1719bd75f2162ec97b8230343  -
$ echo 'Rechnung: 900 Euro' | sha256sum
08d3537c1fb5b7121708b503fc034e48b97394f67a8f29c119aaf8bcacc9424e  -
```

Aus dem Hash lassen sich die Daten nicht zurückrechnen, und es gelingt praktisch nicht, zwei verschiedene Eingaben mit demselben Ergebnis zu finden. Verwende SHA-256 oder neuer. Die älteren Verfahren MD5 und SHA-1 gelten als gebrochen und taugen höchstens noch, um zufällige Übertragungsfehler zu erkennen.

Ein Hash beweist, *dass* sich etwas geändert hat, wenn du den richtigen Wert aus sicherer Quelle kennst. Er beweist nicht, *von wem* etwas stammt. Wer die Rechnung austauscht, kann auch den danebenstehenden Hash austauschen. Genau diese Lücke hatten wir in Kapitel 2 beim Herunterladen von OpenBSD.

### Symmetrische Verschlüsselung: ein Schlüssel für beide

Bei der **symmetrischen Verschlüsselung** (symmetric encryption) benutzen Absender und Empfänger denselben Schlüssel. Das gängige Verfahren heißt AES. Es ist sehr schnell und eignet sich für große Datenmengen, etwa ganze Festplatten.

Der Haken liegt im Austausch: Wie bekommt der andere den Schlüssel, ohne dass ihn jemand mitliest? Bei zwei Personen trifft man sich. Bei Millionen Kunden eines Webshops geht das nicht.

### Asymmetrische Verschlüsselung: zwei Schlüssel, die zusammengehören

Die **asymmetrische Verschlüsselung** (asymmetric encryption) löst dieses Problem mit einem Schlüsselpaar. Der **öffentliche** Schlüssel darf jedem bekannt sein. Der **private** bleibt geheim. Was mit dem einen verschlossen wird, öffnet nur der andere.

Stell dir ein Vorhängeschloss vor, das du offen verschickst. Jeder kann es zuschnappen lassen, aber nur du hast den Schlüssel. Verfahren dieser Art heißen RSA oder arbeiten mit elliptischen Kurven, zum Beispiel Ed25519. Sie sind langsam. In der Praxis verbindet man deshalb beides: Asymmetrische Verfahren handeln einen gemeinsamen Schlüssel aus, und mit diesem wird dann symmetrisch weitergearbeitet.

### Digitale Signatur: Herkunft und Unversehrtheit

Dreht man das Prinzip um, entsteht eine **digitale Signatur** (digital signature): Mit dem *privaten* Schlüssel wird unterschrieben, mit dem *öffentlichen* geprüft. Die Unterschrift passt nur zu genau diesen Daten. Damit sind Integrität und Authentizität zugleich belegt.

OpenBSD liefert dafür das kleine Programm `signify`. Auf Debian heißt es `signify-openbsd` und kommt aus dem gleichnamigen Paket. Es lohnt sich, das einmal selbst auszuprobieren:

```console
$ signify -G -p jonas.pub -s jonas.sec
$ signify -S -s jonas.sec -m rechnung.txt
$ signify -V -p jonas.pub -m rechnung.txt
Signature Verified
```

`-G` erzeugt das Schlüsselpaar, `-S` unterschreibt und legt `rechnung.txt.sig` an, `-V` prüft. Ändere jetzt ein Zeichen in der Datei und prüfe erneut:

```console
$ signify -V -p jonas.pub -m rechnung.txt
signify: signature verification failed
```

Hätte der Lieferant seine Rechnung signiert und hätte das Büro seinen öffentlichen Schlüssel gekannt, wäre der Betrug aufgefallen.

Jetzt kannst du auch nachholen, was in Kapitel 2 offenblieb. OpenBSD veröffentlicht eine signierte Liste der Prüfsummen. Der öffentliche Schlüssel für Version 8.0 liegt auf jedem OpenBSD-System dieser Version unter `/etc/signify/`:

```console
$ signify -C -p /etc/signify/openbsd-80-base.pub -x SHA256.sig install80.iso
Signature Verified
install80.iso: OK
```

Bleibt eine Frage: Woher weißt du, dass der *Schlüssel* echt ist? Darauf gibt es keine technische Antwort, sondern nur eine praktische. Vergleiche ihn über mehrere unabhängige Wege, zum Beispiel mit einer älteren Installation oder einem gedruckten Buch. Jede Kryptografie braucht einen ersten Punkt, dem du vertraust.

### Welcher Baustein für welche Aufgabe?

| Aufgabe | Baustein | Beispiel |
|---|---|---|
| Übertragungsfehler erkennen | Hash | `sha256sum` nach einem Download |
| Herkunft beweisen | Digitale Signatur | Signierte Updates |
| Viele Daten geheim halten | Symmetrische Verschlüsselung | Verschlüsselte Festplatte |
| Mit Unbekannten sicher sprechen | Asymmetrische Verschlüsselung, dann symmetrische | HTTPS, SSH |
| Passwörter aufbewahren | Langsame Hashfunktion mit Salt | Benutzerdatenbank |

### Und Quantencomputer?

Ausreichend große Quantencomputer könnten die heutigen asymmetrischen Verfahren brechen. Noch gibt es sie nicht. Ein Angreifer kann aber heute verschlüsselten Verkehr aufzeichnen und später entschlüsseln. Deshalb werden die Protokolle bereits umgestellt. OpenSSH handelt Schlüssel seit Version 10.0 standardmäßig mit einem Verfahren aus, das ein klassisches und ein quantensicheres kombiniert, und warnt seit Version 10.1, wenn die Gegenseite das nicht beherrscht [1]. Für dich heißt das vor allem: Halte die Programme aktuell, dann kommt die Umstellung mit den Updates.

Das BSI veröffentlicht jährlich in der Richtlinie TR-02102, welche Verfahren und Schlüssellängen es empfiehlt [2]. Wer Vorgaben begründen muss, findet dort die passende Quelle.

## 4.3 TLS: Woher weiß der Browser, mit wem er spricht?

Eine verschlüsselte Verbindung nützt wenig, wenn am anderen Ende der Falsche sitzt. Setzt sich jemand in die Mitte und gibt sich gegenüber beiden Seiten als die jeweils andere aus, spricht man von einem **Man-in-the-Middle-Angriff**. Beide Verbindungen wären sauber verschlüsselt, nur eben mit dem Angreifer.

**TLS** ist das Protokoll hinter HTTPS und schützt auch E-Mail und viele andere Dienste. Es löst das Problem mit Zertifikaten.

### Das Zertifikat

Ein **Zertifikat** (certificate) ist eine Art Ausweis. Darin steht: Dieser öffentliche Schlüssel gehört zu diesem Namen, und zwar von diesem bis zu jenem Tag. Unterschrieben ist es von einer **Zertifizierungsstelle** (certificate authority).

Dein Betriebssystem oder Browser bringt eine Liste von Stellen mit, denen er vertraut. Diese Wurzelstellen unterschreiben selten selbst. Meist beauftragen sie Zwischenstellen. So entsteht eine **Vertrauenskette** (chain of trust).

![Vertrauenskette vom Serverzertifikat über die Zwischenstelle zur Wurzelstelle](04-vertrauenskette.svg)

*Abbildung 4.1: Der Browser prüft die Unterschriften von unten nach oben, bis er bei einer Stelle ankommt, der er schon vertraut.*

Bei jeder Verbindung prüft der Browser vier Dinge:

1. Stimmt der **Name** im Zertifikat mit der aufgerufenen Adresse überein?
2. Ist das Zertifikat **gültig**, also weder abgelaufen noch noch nicht gültig?
3. Führt die **Kette** zu einer vertrauten Wurzel?
4. Besitzt der Server wirklich den **privaten Schlüssel** dazu?

Das Schloss-Symbol sagt damit nur: Du sprichst verschlüsselt mit dem Inhaber *dieses Namens*. Es sagt nicht, dass der Inhaber ehrlich ist. Auch eine betrügerische Seite unter `spaarkasse-login.example` kann ein einwandfreies Zertifikat besitzen.

### Der Ablauf

![Ablauf einer TLS-Verbindung mit der Grenze zwischen lesbarem und verschlüsseltem Teil](04-tls-ablauf.svg)

*Abbildung 4.2: Ablauf bei TLS 1.3. Ab der Antwort des Servers ist fast alles verschlüsselt. Lesbar bleibt meist der Name der Website.*

Bemerkenswert ist, was *vor* der Verschlüsselung geschieht. Der Client nennt in seiner ersten Nachricht den Namen der gewünschten Website, damit ein Server mit mehreren Websites das richtige Zertifikat vorlegen kann. Wer den Verkehr mitliest, erfährt also nicht, was du liest, aber in der Regel, *wo*. In Kapitel 5 siehst du das mit eigenen Augen.

Erlaubt sein sollten nur TLS 1.2 und 1.3. Ältere Versionen und alle Fassungen des Vorgängers SSL sind überholt.

### Ein Zertifikat ansehen

Mit `openssl` fragst du ein Zertifikat ohne Browser ab:

```console
$ openssl s_client -connect www.openbsd.org:443 -servername www.openbsd.org </dev/null 2>/dev/null \
    | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
```

Der erste Teil baut die Verbindung auf, der zweite zerlegt das Zertifikat. Für ein selbst erstelltes Zertifikat aus dem Labor sieht das Ergebnis so aus:

```console
subject=CN = web.labor.example
issuer=CN = web.labor.example
notBefore=Dec 22 15:03:18 2026 GMT
notAfter=Jan 21 15:03:18 2027 GMT
X509v3 Subject Alternative Name:
    DNS:web.labor.example, IP Address:10.10.30.10
```

So liest du die Ausgabe:

- **subject** und **issuer** sind hier gleich. Der Server hat sich seinen Ausweis selbst ausgestellt.
- **notAfter** ist das Ablaufdatum. Danach lehnen Programme das Zertifikat ab.
- **Subject Alternative Name** zählt die Namen auf, für die es gilt. Nur diese Liste zählt für die Prüfung, nicht das Feld `CN`.

### Warnungen richtig lesen

Wer sich angewöhnt, Zertifikatswarnungen wegzuklicken, hat keinen Schutz vor einem Angreifer in der Mitte. Eine Warnung hat aber oft einen harmlosen Grund:

| Meldung sinngemäß | Mögliche Ursache | Was tun? |
|---|---|---|
| Abgelaufen | Erneuerung vergessen | Betreiber informieren, nicht umgehen |
| Name stimmt nicht überein | Falsche Adresse, Umzug oder Angriff | Adresse prüfen, nicht umgehen |
| Selbst signiert | Neues Gerät, Labor oder Angriff | Fingerabdruck auf anderem Weg vergleichen |
| Unbekannter Aussteller | Fehlende Zwischenstelle, firmeneigene Stelle oder Angriff | Beim Betreiber nachfragen |

Programme bieten Schalter an, um die Prüfung abzustellen, bei `curl` etwa `-k`. Im Labor ist das in Ordnung. In einem Skript, das im Alltag läuft, macht dieser eine Buchstabe die ganze Verschlüsselung gegenüber einem Angreifer in der Mitte wertlos. Der richtige Weg ist, dem Programm das passende Zertifikat ausdrücklich zu nennen:

```console
$ curl --cacert labor-zertifikat.pem https://web.labor.example/
```

### Eigene Zertifikate

Für öffentlich erreichbare Websites stellt zum Beispiel Let's Encrypt kostenlose Zertifikate aus, die sich automatisch erneuern lassen. OpenBSD bringt dafür das Programm `acme-client` mit. Automatisieren solltest du die Erneuerung in jedem Fall, denn die erlaubten Laufzeiten werden kürzer und vergessene Zertifikate sind eine häufige Ausfallursache.

## 4.4 SSH: Fernzugang mit Schlüssel

**SSH** ist der übliche Weg, einen Server aus der Ferne zu verwalten. Es verschlüsselt die Verbindung und prüft beide Seiten. Anders als TLS verzichtet es dabei meist auf Zertifizierungsstellen.

### Der Server weist sich aus

Beim ersten Verbinden fragt SSH, ob du den Schlüssel des Servers kennst:

```text
The authenticity of host '10.10.10.1 (10.10.10.1)' can't be established.
ED25519 key fingerprint is SHA256:...
Are you sure you want to continue connecting (yes/no/[fingerprint])?
```

Fast alle tippen hier gedankenlos „yes“. Dabei ist es der einzige Moment, in dem ein Angreifer in der Mitte auffallen kann. Zeige den Fingerabdruck stattdessen direkt auf dem Server an, also an dessen Konsole:

```console
# ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

Vergleiche beide Werte. Du kannst den richtigen Fingerabdruck auch einfach anstelle von „yes“ einfügen, dann vergleicht SSH für dich. Danach merkt sich dein Rechner den Schlüssel in `~/.ssh/known_hosts`.

Erscheint später die auffällige Warnung `REMOTE HOST IDENTIFICATION HAS CHANGED`, wurde der Server entweder neu installiert, oder du sprichst mit einem anderen. Kläre, was von beidem zutrifft, bevor du den alten Eintrag löschst.

### Du weist dich aus

Passwörter haben bei SSH zwei Schwächen. Sie lassen sich durchprobieren, und Programme im Internet tun das rund um die Uhr. Und wer dich auf einen falschen Server lockt, bekommt das Passwort frei Haus.

Ein **SSH-Schlüssel** (SSH key) hat keine von beiden. Der private Schlüssel verlässt deinen Rechner nie. Er unterschreibt nur eine Aufgabe, die der Server stellt.

**Schritt 1: Schlüssel erzeugen**, als normaler Benutzer auf `admin`:

```console
$ ssh-keygen -t ed25519 -C "jonas@admin"
Generating public/private ed25519 key pair.
Enter passphrase (empty for no passphrase):
```

Vergib eine Passphrase. Sie schützt den Schlüssel, falls dein Rechner gestohlen wird. Es entstehen zwei Dateien: `id_ed25519` ist der private Schlüssel und bleibt, wo er ist. `id_ed25519.pub` ist der öffentliche und darf überallhin.

**Schritt 2: Öffentlichen Schlüssel auf den Server bringen.** Ziel ist `fw`, Benutzer ist der, den du bei der Installation angelegt hast:

```console
$ ssh-copy-id -i ~/.ssh/id_ed25519.pub jonas@10.10.10.1
```

Der Befehl hängt den Schlüssel an die Datei `~/.ssh/authorized_keys` auf dem Server an.

**Schritt 3: Testen.** Melde dich neu an. SSH fragt jetzt nach der *Passphrase des Schlüssels*, nicht mehr nach dem Passwort des Servers:

```console
$ ssh jonas@10.10.10.1
```

**Schritt 4: Passwörter abschalten.** Erst wenn Schritt 3 funktioniert! Ändere als `root` auf dem Server die Datei `/etc/ssh/sshd_config`:

```text
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
```

Die zweite Zeile wird gern vergessen. Ohne sie kann auf manchen Systemen über einen anderen Weg weiterhin nach dem Passwort gefragt werden. Prüfe die Datei auf Tippfehler, bevor du den Dienst neu startest:

```console
# sshd -t
# rcctl restart sshd
```

Auf Debian lautet die zweite Zeile `systemctl restart ssh`.

> **Praxistipp gegen das Aussperren:** Lass die alte Verbindung offen und teste die Anmeldung in einem *zweiten* Fenster. Klappt sie nicht, kannst du im ersten Fenster alles zurücknehmen. Bestehende Verbindungen überleben den Neustart des Dienstes.

### Schlüssel verwalten

Schlüssel sind bequem und werden deshalb gern vergessen. Drei Regeln halten Ordnung:

- **Ein Schlüssel pro Person und Gerät.** Geteilte Schlüssel lassen sich nicht einzeln sperren.
- **Der Kommentar zählt.** `jonas@admin` sagt in zwei Jahren noch, wem der Eintrag gehört.
- **Regelmäßig aufräumen.** Sieh dir die Dateien `authorized_keys` durch, wenn jemand geht oder ein Gerät ersetzt wird. Ein verbliebener Schlüssel ist ein Zugang, den keine Passwortänderung schließt.

## 4.5 Passwörter aufbewahren

Du wirst vermutlich keine eigene Benutzerverwaltung schreiben. Du solltest aber beurteilen können, ob eine Anwendung mit Passwörtern ordentlich umgeht.

Passwörter gehören nicht im Klartext gespeichert und auch nicht *verschlüsselt*, denn wer den Schlüssel findet, hat alle auf einmal. Gespeichert wird nur ein Hash. Bei der Anmeldung wird das eingegebene Passwort erneut gehasht und verglichen.

Ein gewöhnlicher Hash wie SHA-256 ist dafür allerdings ungeeignet, gerade weil er so schnell ist. Ein Angreifer mit einer gestohlenen Datenbank probiert damit Milliarden Passwörter pro Sekunde durch. Gute Verfahren haben deshalb zwei Eigenschaften:

- Sie sind **absichtlich langsam** und brauchen viel Speicher.
- Sie mischen jedem Passwort einen zufälligen Wert bei, das **Salt**. Gleiche Passwörter ergeben dadurch verschiedene Hashes, und jedes muss einzeln angegriffen werden.

OWASP empfiehlt dafür Argon2id. Wo es fehlt, kommt scrypt infrage, in älteren Systemen bcrypt [3]. Findest du in einer Anwendung MD5- oder SHA-1-Hashes ohne Salt, ist das ein Fall für deine Risikoliste.

Für deine eigenen Passwörter folgt daraus: Länge schlägt Sonderzeichen, und jeder Dienst bekommt ein eigenes. Merken kann sich das niemand. Benutze einen Passwortmanager.

## 4.6 Was Kryptografie nicht kann

Kryptografie ist selten das schwächste Glied. Angreifer knacken sie nicht, sie gehen darum herum:

- **Die Enden sind offen.** Auf deinem Rechner und auf dem Server liegen die Daten im Klartext. Ein Schadprogramm dort liest mit, bevor verschlüsselt wird.
- **Umstände bleiben sichtbar.** Wer wann mit wem und wie viel spricht, verrät oft genug.
- **Schlüssel gehen verloren.** Eine verschlüsselte Datensicherung ohne auffindbaren Schlüssel ist Datenmüll. Bewahre Schlüssel getrennt und mehrfach auf.
- **Menschen werden überredet.** Das beste Verfahren hilft nicht, wenn jemand sein Passwort am Telefon verrät.
- **Vertrauen ersetzt sie nicht.** Ein gültiges Zertifikat macht aus einem Betrüger keinen ehrlichen Händler.

## 4.7 Übung: Schlüssel statt Passwort, Ausweis statt Vertrauen

**Teil A: SSH umstellen (30 Minuten).** Stelle den Zugang von `admin` zu `fw` nach Abschnitt 4.4 auf Schlüssel um. Lege vorher einen Sicherungspunkt an. Führe anschließend diese drei Nachweise:

| Nr. | Versuch | Erwartung |
|---|---|---|
| 1 | Anmeldung mit Schlüssel | gelingt |
| 2 | `ssh -o PubkeyAuthentication=no jonas@10.10.10.1` | wird abgelehnt, ohne nach einem Passwort zu fragen |
| 3 | `ssh root@10.10.10.1` | wird abgelehnt |

Nachweis 1 ist die Gegenprobe. Ohne ihn wüsstest du bei Nachweis 2 nur, dass *niemand* mehr hineinkommt.

**Teil B: Zertifikat erzeugen und prüfen (20 Minuten).** Erzeuge auf `web` ein eigenes Zertifikat und starte damit einen kleinen Testserver:

```console
$ openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 30 \
    -subj /CN=web.labor.example \
    -addext "subjectAltName=DNS:web.labor.example,IP:10.10.30.10" \
    -keyout schluessel.pem -out zertifikat.pem
$ openssl s_server -accept 8443 -key schluessel.pem -cert zertifikat.pem -www
```

Öffne auf `web` ein zweites Fenster und trage `10.10.30.10 web.labor.example` in `/etc/hosts` ein. Rufe die Seite dreimal auf und erkläre die Unterschiede:

```console
$ curl https://web.labor.example:8443/
$ curl --cacert zertifikat.pem https://web.labor.example:8443/
$ curl --cacert zertifikat.pem https://localhost:8443/
```

**Teil C: Ein echtes Zertifikat (10 Minuten).** Untersuche von deinem eigenen Rechner aus das Zertifikat deiner Bank oder Hochschule. Wer hat es ausgestellt, wie lange gilt es noch, für welche Namen? Du rufst dabei nur öffentliche Angaben ab, so wie es jeder Browser tut.

<details>
<summary>Lösungshinweise</summary>

**Teil B:** Der erste Aufruf scheitert, weil der Aussteller unbekannt ist. Der zweite gelingt, weil du das Zertifikat ausdrücklich als vertrauenswürdig angegeben hast und der Name passt. Der dritte scheitert, obwohl es *derselbe* Server mit *demselben* Zertifikat ist: `localhost` steht nicht in der Liste der Namen. Genau diese Prüfung verhindert, dass sich ein fremder Server mit einem echten, aber anderen Zertifikat ausweist.

</details>

### So prüfst du deine Lösung

- Alle drei Nachweise aus Teil A haben das erwartete Ergebnis.
- Dein privater Schlüssel ist durch eine Passphrase geschützt.
- Du kannst für jeden der drei Aufrufe in Teil B sagen, welche der vier Prüfungen aus Abschnitt 4.3 gelungen oder gescheitert ist.

## 4.8 Zusammenfassung

- Kryptografie schützt nicht nur Geheimnisse, sondern auch Unversehrtheit und Herkunft.
- Ein Hash erkennt Veränderungen, eine Signatur beweist zusätzlich die Herkunft.
- Symmetrische Verfahren sind schnell, asymmetrische lösen das Problem des Schlüsselaustauschs. In der Praxis arbeiten beide zusammen.
- Ein Zertifikat bindet einen Schlüssel an einen Namen. Über die Ehrlichkeit des Inhabers sagt es nichts.
- Zertifikatswarnungen werden geklärt, nicht weggeklickt.
- SSH-Schlüssel ersetzen Passwörter. Vergleiche den Fingerabdruck des Servers beim ersten Mal.
- Passwörter werden mit einem langsamen Verfahren und Salt gespeichert.

### Kontrollfragen

1. Neben einem Download steht ein SHA-256-Wert auf derselben Website. Wovor schützt er und wovor nicht?
2. Warum verwendet TLS sowohl asymmetrische als auch symmetrische Verfahren?
3. Eine Phishing-Seite zeigt ein geschlossenes Schloss. Ist das ein Fehler des Browsers?
4. Ein Kollege verlässt das Büro. Alle Passwörter werden geändert. Was wurde womöglich vergessen?

<details>
<summary>Antworten</summary>

1. Er schützt vor Übertragungsfehlern. Wer die Website beherrscht, kann Datei und Wert gemeinsam austauschen. Dagegen hilft eine Signatur.
2. Asymmetrische Verfahren ermöglichen, mit einem Unbekannten einen Schlüssel auszuhandeln und ihn zu prüfen, sind aber langsam. Für die eigentlichen Daten ist ein symmetrisches Verfahren viel schneller.
3. Nein. Die Verbindung ist verschlüsselt und führt wirklich zum Inhaber dieses Namens. Der Name ist nur nicht der, für den man ihn halten soll.
4. Seine SSH-Schlüssel in den Dateien `authorized_keys`. Dazu kommen Zugänge zu Diensten, die nicht am zentralen Passwort hängen.

</details>

### Neue Begriffe

Symmetrische Verschlüsselung, Asymmetrische Verschlüsselung, Hashfunktion, Salt, Digitale Signatur, Zertifikat, Zertifizierungsstelle, Vertrauenskette, TLS, SSH-Schlüssel, Man-in-the-Middle-Angriff. Kurze Erklärungen stehen im Glossar (Kapitel 20).

### Ausblick

Du weißt jetzt, was verschlüsselt sein sollte. In Kapitel 5 siehst du nach, ob es stimmt: Du schneidest eine unverschlüsselte und eine verschlüsselte Verbindung mit und vergleichst.

## Quellen

1. OpenSSH: Post-Quantum Cryptography, <https://www.openssh.org/pq.html>
2. BSI: Technische Richtlinie TR-02102, Kryptographische Verfahren: Empfehlungen und Schlüssellängen, Version 2026-01, <https://www.bsi.bund.de>
3. OWASP: Password Storage Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html>
4. OpenBSD-Handbuchseite signify(1), <https://man.openbsd.org/signify.1>
