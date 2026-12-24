# Kryptografie verstehen und anwenden

**Lernziel:** Nach diesem Kapitel kannst du ein TLS-Zertifikat prüfen, einen SSH-Zugang auf Schlüssel umstellen, ohne dich auszusperren, und entscheiden, wann Client-Zertifikate, GPG oder ein Sicherheitsschlüssel die richtige Wahl sind.

**Voraussetzungen:** Kapitel @recht-und-labor und @netzwerk-und-kommandozeile. Für die Übungen brauchst du die Labormaschinen `admin`, `fw` und `web`. Für Teil F der Übung brauchst du zusätzlich einen YubiKey oder einen anderen FIDO2-Schlüssel. Er ist freiwillig.

## Die geänderte Kontonummer

Das Planungsbüro bekommt eine Rechnung per E-Mail. Das PDF sieht aus wie immer: Logo, Anschrift, Projektnummer, alles stimmt. Nur die Kontonummer ist neu, darunter steht ein freundlicher Hinweis auf die Umstellung der Bankverbindung. Die Buchhaltung überweist. Zwei Wochen später fragt der Lieferant, wo sein Geld bleibt.

Jemand hatte Zugriff auf ein Postfach, hat die echte Rechnung abgefangen, die Kontonummer ersetzt und sie weitergeschickt. Der Inhalt war nicht geheim, das Problem lag nicht bei der Vertraulichkeit. Verletzt waren Integrität und Authentizität: Niemand konnte erkennen, dass das Dokument verändert war und nicht mehr vom Lieferanten stammte.

Bei Kryptografie denken die meisten an Geheimhaltung. In der Praxis sind die beiden anderen Aufgaben mindestens so wichtig. Dieses Kapitel erklärt die Bausteine so weit, dass du sie richtig einsetzt. Selbst entwickeln solltest du nichts davon. Das ist die erste Regel der angewandten Kryptografie: **Benutze geprüfte Verfahren und geprüfte Programme.** Selbst erdachte Verschlüsselung wirkt fast immer nur auf ihren Erfinder sicher.

## Die Bausteine

### Hashfunktion: der Fingerabdruck

Eine **Hashfunktion** (hash function) macht aus beliebig vielen Daten eine kurze Zeichenfolge fester Länge. Dieselben Daten ergeben immer dasselbe Ergebnis. Ändert sich ein einziges Zeichen, sieht das Ergebnis völlig anders aus:

```console
$ echo 'Rechnung: 100 Euro' | sha256sum
722ab7086a570d259a6d9ce3f1b5c056391c1ac1719bd75f2162ec97b8230343  -
$ echo 'Rechnung: 900 Euro' | sha256sum
08d3537c1fb5b7121708b503fc034e48b97394f67a8f29c119aaf8bcacc9424e  -
```

Aus dem Hash lassen sich die Daten nicht zurückrechnen, und es gelingt praktisch nicht, zwei verschiedene Eingaben mit demselben Ergebnis zu finden. Verwende SHA-256 oder neuer. Die älteren Verfahren MD5 und SHA-1 gelten als gebrochen und taugen höchstens noch, um zufällige Übertragungsfehler zu erkennen.

Ein Hash beweist, *dass* sich etwas geändert hat, wenn du den richtigen Wert aus sicherer Quelle kennst. Er beweist nicht, *von wem* etwas stammt. Wer die Rechnung austauscht, kann auch den danebenstehenden Hash austauschen. Genau diese Lücke hatten wir in Kapitel @recht-und-labor beim Herunterladen von OpenBSD.

### Symmetrische Verschlüsselung: ein Schlüssel für beide

Bei der **symmetrischen Verschlüsselung** (symmetric encryption) benutzen Absender und Empfänger denselben Schlüssel. Das gängige Verfahren heißt AES (Advanced Encryption Standard). Es ist sehr schnell und eignet sich für große Datenmengen, etwa ganze Festplatten.

Der Haken liegt im Austausch: Wie bekommt der andere den Schlüssel, ohne dass ihn jemand mitliest? Bei zwei Personen trifft man sich. Bei Millionen Kunden eines Webshops geht das nicht.

### Asymmetrische Verschlüsselung: zwei Schlüssel, die zusammengehören

Die **asymmetrische Verschlüsselung** (asymmetric encryption) löst dieses Problem mit einem Schlüsselpaar. Der **öffentliche** Schlüssel (public key) darf jedem bekannt sein. Der **private** (private key) bleibt geheim. Was mit dem einen verschlossen wird, öffnet nur der andere.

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

Jetzt kannst du auch nachholen, was in Kapitel @recht-und-labor offenblieb. OpenBSD veröffentlicht eine signierte Liste der Prüfsummen. Der öffentliche Schlüssel für Version 8.0 liegt auf jedem OpenBSD-System dieser Version unter `/etc/signify/`:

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

Ausreichend große Quantencomputer könnten die heutigen asymmetrischen Verfahren brechen. Noch gibt es sie nicht. Ein Angreifer kann aber heute verschlüsselten Verkehr aufzeichnen und später entschlüsseln. Deshalb werden die Protokolle bereits umgestellt. OpenSSH handelt Schlüssel seit Version 10.0 standardmäßig mit einem Verfahren aus, das ein klassisches und ein quantensicheres (post-quantum) kombiniert, und warnt seit Version 10.1, wenn die Gegenseite das nicht beherrscht [1]. Für dich heißt das vor allem: Halte die Programme aktuell, dann kommt die Umstellung mit den Updates.

Das BSI veröffentlicht jährlich in der Richtlinie TR-02102, welche Verfahren und Schlüssellängen es empfiehlt [2]. Wer Vorgaben begründen muss, findet dort die passende Quelle.

## TLS: Woher weiß der Browser, mit wem er spricht?

Eine verschlüsselte Verbindung nützt wenig, wenn am anderen Ende der Falsche sitzt. Setzt sich jemand in die Mitte und gibt sich gegenüber beiden Seiten als die jeweils andere aus, spricht man von einem **Man-in-the-Middle-Angriff**. Beide Verbindungen wären sauber verschlüsselt, nur eben mit dem Angreifer.

**TLS** (Transport Layer Security) ist das Protokoll hinter HTTPS und schützt auch E-Mail und viele andere Dienste. Es löst das Problem mit Zertifikaten.

### Das Zertifikat

Ein **Zertifikat** (certificate) ist eine Art Ausweis. Darin steht: Dieser öffentliche Schlüssel gehört zu diesem Namen, und zwar von diesem bis zu jenem Tag. Unterschrieben ist es von einer **Zertifizierungsstelle** (certificate authority, CA).

Dein Betriebssystem oder Browser bringt eine Liste von Stellen mit, denen er vertraut. Diese Wurzelstellen (root CA) unterschreiben selten selbst. Meist beauftragen sie Zwischenstellen (intermediate CA). So entsteht eine **Vertrauenskette** (chain of trust).

![Vertrauenskette vom Serverzertifikat über die Zwischenstelle zur Wurzelstelle](../images/vertrauenskette.svg)

*Abbildung: Der Browser prüft die Unterschriften von unten nach oben, bis er bei einer Stelle ankommt, der er schon vertraut.*

Bei jeder Verbindung prüft der Browser vier Dinge:

1. Stimmt der **Name** im Zertifikat mit der aufgerufenen Adresse überein?
2. Ist das Zertifikat **gültig**, also schon in Kraft und noch nicht abgelaufen?
3. Führt die **Kette** zu einer vertrauten Wurzel?
4. Besitzt der Server wirklich den **privaten Schlüssel** dazu?

Das Schloss-Symbol sagt damit nur: Du sprichst verschlüsselt mit dem Inhaber *dieses Namens*. Es sagt nicht, dass der Inhaber ehrlich ist. Auch eine betrügerische Seite unter `spaarkasse-login.example` kann ein einwandfreies Zertifikat besitzen.

### Der Ablauf

![Ablauf einer TLS-Verbindung mit der Grenze zwischen lesbarem und verschlüsseltem Teil](../images/tls-ablauf.svg)

*Abbildung: Ablauf bei TLS 1.3. Ab der Antwort des Servers ist fast alles verschlüsselt. Lesbar bleibt meist der Name der Website.*

Noch *vor* der Verschlüsselung nennt der Client in seiner ersten Nachricht, dem *Client Hello*, den Namen der gewünschten Website, damit ein Server mit mehreren Websites das richtige Zertifikat vorlegen kann. Diese Angabe heißt **SNI** (Server Name Indication). Wer den Verkehr mitliest, erfährt also nicht, was du liest, aber in der Regel, *wo*. In Kapitel @netzverkehr-analysieren siehst du das mit eigenen Augen.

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
| Selbst signiert (self-signed) | Neues Gerät, Labor oder Angriff | Fingerabdruck auf anderem Weg vergleichen |
| Unbekannter Aussteller | Fehlende Zwischenstelle, firmeneigene Stelle oder Angriff | Beim Betreiber nachfragen |

Programme bieten Schalter an, um die Prüfung abzustellen, bei `curl` etwa `-k`. Im Labor ist das in Ordnung. In einem Skript, das im Alltag läuft, macht dieser eine Buchstabe die ganze Verschlüsselung gegenüber einem Angreifer in der Mitte wertlos. Der richtige Weg ist, dem Programm das passende Zertifikat ausdrücklich zu nennen:

```console
$ curl --cacert labor-zertifikat.pem https://web.labor.example/
```

### Eigene Zertifikate

Für öffentlich erreichbare Websites stellt zum Beispiel Let's Encrypt kostenlose Zertifikate aus, die sich automatisch erneuern lassen. OpenBSD bringt dafür das Programm `acme-client` mit. Automatisieren solltest du die Erneuerung in jedem Fall, denn die erlaubten Laufzeiten werden kürzer und vergessene Zertifikate sind eine häufige Ausfallursache.

### Client-Zertifikate: Auch der Besucher weist sich aus

Bisher zeigt nur der Server seinen Ausweis. Wer *du* bist, klärt danach meist ein Passwort. TLS kann es auch andersherum: Der Server verlangt schon beim Verbindungsaufbau ein **Client-Zertifikat** (client certificate). Weisen sich beide Seiten aus, spricht man von **gegenseitigem TLS** (mutual TLS, mTLS).

![Gegenseitiges TLS: Server und Client zeigen jeweils ihr Zertifikat, bevor die Anwendung erreichbar ist](../images/client-zertifikat.svg)

*Abbildung: Ohne gültiges Client-Zertifikat kommt es gar nicht erst zu einer Anfrage an die Anwendung.*

Der Unterschied zum Passwort ist grundsätzlich:

- Der private Schlüssel bleibt beim Client. Auf dem Server liegt nichts, was sich zu stehlen lohnt.
- Ein Angreifer ohne Zertifikat sieht nicht einmal die Anmeldeseite. Eine Lücke in der Anwendung dahinter erreicht er so nicht.
- Auf einer Phishing-Seite lässt sich nichts eintippen und damit nichts verraten.

Gut geeignet ist das Verfahren, wo du beide Enden verwaltest: Verwaltungsoberflächen, Verbindungen zwischen Servern, WLAN und VPN auf eigenen Geräten. Für einen Webshop mit fremden Kunden taugt es nicht, denn jedes Gerät braucht sein eigenes Zertifikat.

**Die eigene Zertifizierungsstelle.** Client-Zertifikate stellst du selbst aus. Du brauchst dafür eine kleine eigene Zertifizierungsstelle. Sie entscheidet, wer hineinkommt, deshalb nimmst du hier *keine* öffentliche: Sonst käme jeder herein, dem diese Stelle irgendein passendes Zertifikat ausgestellt hat. Die Befehle dazu stehen in Teil D der Übung.

**Der Server.** In nginx genügen zwei Zeilen im `server`-Block:

```text
ssl_client_certificate /etc/nginx/labor-ca.pem;
ssl_verify_client      on;
```

Der Webserver von OpenBSD kann es ebenfalls. In `/etc/httpd.conf` steht im Abschnitt `tls` [5]:

```text
tls {
    certificate "/etc/ssl/web.crt"
    key         "/etc/ssl/private/web.key"
    client ca   "/etc/ssl/labor-ca.pem" crl "/etc/ssl/labor-ca.crl"
}
```

Auf OpenBSD 8.0 ausprobiert: Ohne Zertifikat, mit einem fremden und mit einem gesperrten Zertifikat bricht der Server die Verbindung ab. Nur mit einem gültigen erscheint die Seite.

**Der Client.** Browser und Betriebssysteme erwarten Zertifikat und Schlüssel gemeinsam in einer Datei mit der Endung `.p12`. Sie ist so wertvoll wie ein Passwort. Vergib beim Erzeugen ein starkes Passwort und lösche die Datei nach dem Einspielen.

**Sperren nicht vergessen.** Geht ein Laptop verloren, ist sein Zertifikat weiter gültig, bis es abläuft. Zwei Mittel helfen, am besten zusammen:

- **Kurze Laufzeiten,** etwa 90 Tage mit automatischer Erneuerung.
- Eine **Sperrliste** (certificate revocation list, CRL). Die Zertifizierungsstelle unterschreibt eine Liste ungültiger Zertifikate, und der Server prüft sie. In nginx heißt die Einstellung `ssl_crl`. Auch die Liste selbst läuft ab: Erneuerst du sie nicht rechtzeitig, weist der Server *alle* ab.

> **Vorsicht beim Webproxy:** Endet TLS auf einem Proxy, prüft dieser das Zertifikat und reicht den Namen meist in einer Kopfzeile weiter. Die Anwendung dahinter darf diese Zeile nur vom Proxy annehmen. Der Proxy muss eine gleichnamige Zeile, die von außen kommt, entfernen. Sonst schreibt sich ein Angreifer seinen Ausweis selbst.

Ein Client-Zertifikat erkennt zunächst ein *Gerät*. Ob der richtige Mensch davorsitzt, sagt es nicht, solange der Schlüssel als Datei herumliegt. Abschnitt @yubikey-schlüssel-zum-anfassen zeigt, wie du ihn an etwas bindest, das man in der Hand hält.

## SSH: Fernzugang mit Schlüssel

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

Lass die zweite Zeile nicht weg. Ohne sie kann auf manchen Systemen über einen anderen Weg weiterhin nach dem Passwort gefragt werden. Prüfe die Datei auf Tippfehler, bevor du den Dienst neu startest:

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

## GPG: Dateien und E-Mails schützen

> **Beim ersten Lesen überspringbar.** Kein späteres Kapitel baut auf diesem Abschnitt auf. Komm zurück, wenn du Dateien oder E-Mails verschlüsseln oder signieren willst. Übungsteil E und Kontrollfrage 6 gehören dazu.

TLS und SSH schützen Daten *unterwegs*. Kommt eine Datei an, liegt sie wieder offen da. Soll der Schutz an der Datei selbst haften, brauchst du ein anderes Werkzeug. Das bekannteste ist **GPG** (GNU Privacy Guard, auch GnuPG), die freie Umsetzung des Standards **OpenPGP**.

GPG kann beides, was du aus Abschnitt @die-bausteine kennst: verschlüsseln und signieren. In der Praxis begegnen dir diese Aufgaben:

- Eine Datei für bestimmte Personen verschlüsseln, zum Beispiel eine Datensicherung oder eine Liste mit Zugangsdaten.
- E-Mails verschlüsseln und signieren.
- Die Herkunft von Software prüfen. Viele Projekte signieren ihre Veröffentlichungen mit OpenPGP, auch Debian seine Paketlisten.
- Änderungen in `git` signieren.

Auf Debian heißt das Paket `gnupg`, auf OpenBSD ebenfalls (`pkg_add gnupg`), auf macOS gibt es `gnupg` über Homebrew. Für Windows ist Gpg4win verbreitet.

### Ein Schlüsselpaar anlegen

```console
$ gpg --quick-generate-key "Jonas <jonas@buero.example>" default default 2y
$ gpg --list-keys
pub   ed25519 2026-12-22 [SC] [expires: 2028-12-21]
      D7CB35833AAE5932BBB06F9009462D9E50DD28E3
uid           [ultimate] Jonas <jonas@buero.example>
sub   cv25519 2026-12-22 [E]
```

Es entstehen zwei Schlüsselpaare. Das erste (`SC`) unterschreibt, das zweite (`E`) verschlüsselt. Die lange Zeichenfolge ist der **Fingerabdruck** des Schlüssels. Die Laufzeit von zwei Jahren kannst du später verlängern. Sie sorgt dafür, dass ein vergessener Schlüssel irgendwann von selbst ungültig wird.

GPG legt außerdem ein **Widerrufszertifikat** (revocation certificate) im Ordner `~/.gnupg/openpgp-revocs.d/` ab. Damit erklärst du den Schlüssel für ungültig, falls er gestohlen wird oder du die Passphrase vergisst. Bewahre es getrennt vom Rechner auf, zum Beispiel ausgedruckt.

### Der schwierige Teil: Wem gehört dieser Schlüssel?

Anna bekommt Jonas' öffentlichen Schlüssel, spielt ihn ein und prüft eine signierte Rechnung:

```console
$ gpg --import jonas.asc
$ gpg --verify rechnung.txt.asc rechnung.txt
gpg: Good signature from "Jonas <jonas@buero.example>" [unknown]
gpg: WARNING: This key is not certified with a trusted signature!
gpg:          There is no indication that the signature belongs to the owner.
```

Beide Aussagen stimmen. Die Unterschrift passt zum Schlüssel, aber dass der Schlüssel Jonas gehört, ist nur *behauptet*. Einen Schlüssel mit seinem Namen kann jeder erzeugen. Bei TLS bürgt eine Zertifizierungsstelle, bei GPG musst du selbst nachsehen.

Anna ruft Jonas unter der Nummer an, die sie schon kennt, und lässt sich den Fingerabdruck vorlesen. Stimmt er, hält sie das fest:

```console
$ gpg --quick-lsign-key D7CB35833AAE5932BBB06F9009462D9E50DD28E3
$ gpg --verify rechnung.txt.asc rechnung.txt
gpg: Good signature from "Jonas <jonas@buero.example>" [full]
```

Aus `unknown` ist `full` geworden, die Warnung ist weg. Der Buchstabe `l` im Befehl steht für *lokal*: Annas Bestätigung gilt nur auf ihrem Rechner. Ist die Datei verändert, meldet GPG in beiden Fällen `BAD signature`.

### Verschlüsseln und entschlüsseln

```console
$ gpg --armor --encrypt --sign -r anna@buero.example rechnung.txt
$ gpg --decrypt rechnung.txt.asc
```

`-r` nennt die Empfängerin. Lesen kann die Datei danach nur sie, auch Jonas selbst nicht mehr. Soll er es können, nennt er sich als zweiten Empfänger. `--armor` erzeugt reinen Text, der sich in eine E-Mail einfügen lässt.

### Was GPG bei E-Mails nicht leistet

Verschlüsselt werden Text und Anhänge. Absender, Empfänger und Zeit bleiben lesbar, der Betreff oft auch. Beide Seiten müssen mitmachen und ihre Schlüssel pflegen. Und wer den privaten Schlüssel verliert, verliert auch den Zugang zu allen alten Nachrichten.

In Unternehmen und Behörden ist deshalb **S/MIME** verbreitet. Es leistet dasselbe mit Zertifikaten einer Zertifizierungsstelle und ist in vielen Mailprogrammen eingebaut. Thunderbird beherrscht beides.

| Du willst | Passendes Werkzeug |
|---|---|
| E-Mails mit Geschäftspartnern absichern | S/MIME oder OpenPGP, je nachdem, was die Gegenseite kann |
| Eine Datei an eine bekannte Person geben | GPG |
| Software-Herkunft prüfen | was das Projekt anbietet: GPG oder `signify` |
| Nur signieren, möglichst einfach | `signify` |
| Einen Kanal für vertrauliche Gespräche | ein Messenger mit Ende-zu-Ende-Verschlüsselung (end-to-end encryption, nur die beiden Endgeräte haben die Schlüssel), nicht E-Mail |

Hätte das Büro vom Anfang des Kapitels signierte Rechnungen verlangt, wäre die geänderte Kontonummer aufgefallen. Ein Rückruf unter der bekannten Nummer hätte allerdings ebenso geholfen und keine Technik gebraucht.

## YubiKey: Schlüssel zum Anfassen

> **Beim ersten Lesen überspringbar,** bis auf die Einleitung und „Warum Phishing daran scheitert“. Auf diese beiden Teile verweist Kapitel @systeme-haerten. Der Rest lohnt sich, sobald du ein Gerät hast. Übungsteil F gehört dazu.

Alle Schlüssel dieses Kapitels sind bisher Dateien, und das ist ihre gemeinsame Schwäche. Ein Schadprogramm auf deinem Rechner kann sie kopieren und wartet dann nur noch auf die Passphrase.

Ein **Sicherheitsschlüssel** (security key) löst das mit Hardware. Der private Schlüssel liegt in einem kleinen Gerät und verlässt es nicht. Das Gerät unterschreibt nur, bei der Anmeldung mit FIDO2 (Fast Identity Online) auch das erst, wenn du es berührst. Am bekanntesten ist der **YubiKey** von Yubico. Daneben gibt es zum Beispiel Nitrokey und SoloKeys.

> **Zum Stand:** Die Befehle in diesem Abschnitt wurden im Dezember 2026 mit den Handbüchern von Yubico, OpenSSH und GnuPG abgeglichen, aber nicht mit einem echten Gerät ausgeführt. Probiere sie zuerst mit einem leeren Schlüssel aus.

### Warum Phishing daran scheitert

Codes vom Telefon sind besser als gar kein zweiter Faktor, aber man kann sie abtippen, auch auf der falschen Seite. Der Angreifer reicht den Code sofort an die echte Seite weiter und ist drin.

**FIDO2** macht das unmöglich. Bei der Anmeldung nennt der Browser dem Schlüssel den Namen der Website. Für `spaarkasse-login.example` gibt es auf dem Gerät keinen passenden Eintrag, also gibt es auch keine Unterschrift. Die Prüfung, die ein müder Mensch am Freitagnachmittag vergisst, übernimmt die Technik.

![Links wird ein Einmalcode von einer Phishing-Seite weitergereicht, rechts verweigert der Sicherheitsschlüssel die Unterschrift für den falschen Namen](../images/fido2.svg)

*Abbildung: Ein Code lässt sich weiterreichen. Eine FIDO2-Unterschrift gilt nur für den echten Namen.*

Ein **Passkey** beruht auf derselben Technik und ersetzt das Passwort ganz. Er kann auf einem Sicherheitsschlüssel liegen oder im Schlüsselbund von Telefon und Betriebssystem. Im zweiten Fall wird er häufig über die Cloud des Herstellers abgeglichen. Das ist bequem, aber der Schlüssel ist dann nicht mehr an ein einziges Gerät gebunden.

### Ein Gerät, mehrere Funktionen

Ein YubiKey der Serie 5 enthält mehrere voneinander getrennte Anwendungen, jede mit eigener PIN [6]. Die günstigere *Security Key Series* beschränkt sich im Wesentlichen auf FIDO.

| Anwendung | Wofür | PIN ab Werk |
|---|---|---|
| **FIDO2** | Anmeldung im Web, Passkeys, SSH | keine, du legst sie fest |
| **PIV** (Personal Identity Verification) | Zertifikate wie auf einer Chipkarte: Client-Zertifikate aus Abschnitt @tls-woher-weiß-der-browser-mit-wem-er-spricht, Windows-Anmeldung | `123456`, zum Entsperren (PUK, PIN unblocking key) `12345678` |
| **OpenPGP** | private GPG-Schlüssel aus Abschnitt @gpg-dateien-und-e-mails-schützen | `123456`, für Verwaltung `12345678` |
| **OATH** (Initiative for Open Authentication) | Einmalcodes (one-time passwords, OTP) wie in einer Authenticator-App | keine |

Ändere die voreingestellten PINs, bevor du eine Funktion benutzt. Das Programm `ykman` erledigt das:

```console
$ ykman info
$ ykman fido access change-pin
$ ykman piv access change-pin
$ ykman piv access change-puk
$ ykman openpgp access change-pin
$ ykman openpgp access change-admin-pin
```

Vergiss die PUK und die Verwaltungs-PIN nicht. Wer sie kennt, kann eine gesperrte PIN neu setzen.

Nach acht falschen Versuchen sperrt sich die FIDO2-Anwendung. Dann hilft nur ein Zurücksetzen, und das löscht alle FIDO2-Einträge.

### SSH mit Sicherheitsschlüssel

OpenSSH unterstützt FIDO2 seit Version 8.2, die PIN-Abfrage im folgenden Beispiel seit 8.4 [7]. Du erzeugst einen Schlüssel mit der Endung `-sk`:

```console
$ ssh-keygen -t ed25519-sk -O verify-required -C "jonas@yubikey-1"
$ ssh-copy-id -i ~/.ssh/id_ed25519_sk.pub jonas@10.10.10.1
```

`verify-required` verlangt bei jeder Anmeldung PIN *und* Berührung. In `~/.ssh` liegt danach zwar eine Datei `id_ed25519_sk`, sie ist aber nur ein Verweis. Ohne das Gerät ist sie wertlos. Mit `-O resident` speichert der YubiKey auch diesen Verweis. Du kannst ihn dann an einem fremden Rechner mit `ssh-keygen -K` zurückholen, ein Dieb mit deiner PIN allerdings auch.

Der Server kann beides erzwingen. Trage dazu in `/etc/ssh/sshd_config` ein:

```text
PubkeyAuthOptions verify-required
```

Prüfe vorher, ob alle Schlüssel in `authorized_keys` von einem Sicherheitsschlüssel stammen. Gewöhnliche Schlüssel kennen keine PIN, darum betrifft die Einstellung nur die mit `-sk`. Willst du gewöhnliche ganz ausschließen, entferne sie aus der Datei.

> **macOS:** Das mitgelieferte `ssh` von Apple kann mit diesen Schlüsseln nicht umgehen. Installiere OpenSSH mit `brew install openssh` und achte darauf, dass das Verzeichnis von Homebrew im `PATH` vorne steht. `which ssh-keygen` zeigt, welches Programm du benutzt [7].

### GPG-Schlüssel auf dem YubiKey

Mit `gpg --edit-key jonas@buero.example` und dem Befehl `keytocard` verschiebst du einen privaten Schlüssel auf das Gerät. *Verschiebst* ist wörtlich gemeint: Nach dem Speichern liegt er nicht mehr auf der Festplatte und lässt sich vom YubiKey nicht zurückholen. Sichere ihn vorher mit `gpg --armor --export-secret-keys` auf einen Datenträger, den du verschlossen aufbewahrst. Sonst sind mit dem Gerät auch alle verschlüsselten Dateien verloren.

Anders als FIDO2 verlangt die OpenPGP-Anwendung ab Werk keine Berührung [9]. Solange das Gerät steckt und die PIN eingegeben ist, könnte ein Schadprogramm es unbemerkt benutzen. Schalte die Berührung für Signatur und Entschlüsselung ein:

```console
$ ykman openpgp keys set-touch sig on
$ ykman openpgp keys set-touch enc on
```

### Regeln für den Alltag

- **Immer zwei.** Registriere bei jedem Dienst einen zweiten Schlüssel und lege ihn an einen anderen Ort. Ein einziger ist ein Aussperren auf Raten.
- **Verlust melden.** Wer seinen Schlüssel verliert, meldet das sofort. Dann entfernst du ihn aus allen Konten. Führe deshalb eine Liste, welcher Schlüssel wo eingetragen ist.
- **Den Hintereingang prüfen.** Der beste Schlüssel nützt nichts, wenn der Dienst zum Zurücksetzen eine SMS schickt.
- **Updates gibt es nicht.** Die Firmware eines YubiKeys lässt sich nicht aktualisieren [8]. Wird darin eine Lücke bekannt, bleibt nur der Austausch. Kaufe beim Hersteller oder einem Händler, dem du vertraust.

Fang mit den Konten an, die alle anderen öffnen: dem Postfach, dem Passwortmanager und den Zugängen der Administratoren. Auch Grundschutz++ verlangt für alles, was von außen erreichbar ist, eine gegen Phishing beständige Anmeldung (`BER.5.8`).

## Passwörter aufbewahren

Du wirst vermutlich keine eigene Benutzerverwaltung schreiben. Du solltest aber beurteilen können, ob eine Anwendung mit Passwörtern ordentlich umgeht.

Passwörter gehören nicht im Klartext (plaintext) gespeichert und auch nicht *verschlüsselt*, denn wer den Schlüssel findet, hat alle auf einmal. Gespeichert wird nur ein Hash. Bei der Anmeldung wird das eingegebene Passwort erneut gehasht und verglichen.

Ein gewöhnlicher Hash wie SHA-256 ist dafür allerdings ungeeignet, gerade weil er so schnell ist. Ein Angreifer mit einer gestohlenen Datenbank probiert damit Milliarden Passwörter pro Sekunde durch. Gute Verfahren haben deshalb zwei Eigenschaften:

- Sie sind **absichtlich langsam** und brauchen viel Speicher.
- Sie mischen jedem Passwort einen zufälligen Wert bei, das **Salt**. Gleiche Passwörter ergeben dadurch verschiedene Hashes, und jedes muss einzeln angegriffen werden.

OWASP empfiehlt dafür Argon2id. Wo es fehlt, kommt scrypt infrage, in älteren Systemen bcrypt [3]. Findest du in einer Anwendung MD5- oder SHA-1-Hashes ohne Salt, ist das ein Fall für deine Risikoliste.

Für deine eigenen Passwörter folgt daraus: Länge schlägt Sonderzeichen, und jeder Dienst bekommt ein eigenes. Merken kann sich das niemand. Benutze einen Passwortmanager.

## Was Kryptografie nicht kann

Kryptografie ist selten das schwächste Glied. Angreifer knacken sie nicht, sie gehen darum herum:

- **Die Enden sind offen.** Auf deinem Rechner und auf dem Server liegen die Daten im Klartext. Ein Schadprogramm dort liest mit, bevor verschlüsselt wird.
- **Umstände bleiben sichtbar.** Wer wann mit wem und wie viel spricht, verrät oft genug.
- **Schlüssel gehen verloren.** Eine verschlüsselte Datensicherung ohne auffindbaren Schlüssel ist Datenmüll. Bewahre Schlüssel getrennt und mehrfach auf.
- **Menschen werden überredet.** Das beste Verfahren hilft nicht, wenn jemand sein Passwort am Telefon verrät.
- **Vertrauen ersetzt sie nicht.** Ein gültiges Zertifikat macht aus einem Betrüger keinen ehrlichen Händler.

## Übung: Schlüssel statt Passwort, Ausweis statt Vertrauen

**Teil A: SSH umstellen (30 Minuten).** Stelle den Zugang von `admin` zu `fw` nach Abschnitt @ssh-fernzugang-mit-schlüssel auf Schlüssel um. Lege vorher einen Sicherungspunkt an. Führe anschließend diese drei Nachweise:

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

**Teil D: Beide Seiten weisen sich aus (30 Minuten).** Du baust auf `web` eine kleine Zertifizierungsstelle und stellst Jonas ein Client-Zertifikat aus:

```console
$ openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 365 \
    -subj /CN=Labor-CA -keyout ca.key -out ca.pem
$ openssl req -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes \
    -subj /CN=jonas -keyout jonas.key -out jonas.csr
$ printf 'basicConstraints=CA:FALSE\nkeyUsage=digitalSignature\nextendedKeyUsage=clientAuth\n' > client.ext
$ openssl x509 -req -in jonas.csr -CA ca.pem -CAkey ca.key -CAcreateserial \
    -days 90 -extfile client.ext -out jonas.pem
```

Der zweite Befehl erzeugt einen *Antrag* (`.csr`), der vierte unterschreibt ihn. Die Zeile `extendedKeyUsage=clientAuth` legt fest, dass Jonas sich damit als Client ausweisen darf, aber keinen Server betreiben kann. Im echten Betrieb erzeugt Jonas Schlüssel und Antrag auf *seinem* Gerät und schickt dir nur den Antrag. Der Schlüssel der Zertifizierungsstelle bekommt dann eine Passphrase und liegt nicht auf dem Webserver.

Starte den Testserver aus Teil B neu, diesmal mit Pflicht zum Client-Zertifikat:

```console
$ openssl s_server -accept 8443 -key schluessel.pem -cert zertifikat.pem \
    -CAfile ca.pem -Verify 1 -verify_return_error -www
```

Erzeuge als Fälschung noch ein selbst signiertes Zertifikat, das ebenfalls auf `jonas` lautet, und rufe die Seite dreimal auf:

```console
$ openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 30 \
    -subj /CN=jonas -keyout falsch.key -out falsch.pem
$ curl --cacert zertifikat.pem https://web.labor.example:8443/
$ curl --cacert zertifikat.pem --cert jonas.pem  --key jonas.key  https://web.labor.example:8443/
$ curl --cacert zertifikat.pem --cert falsch.pem --key falsch.key https://web.labor.example:8443/
```

**Teil E: Signieren und fälschen (20 Minuten, zu Abschnitt @gpg-dateien-und-e-mails-schützen).** Du brauchst zwei Personen, aber nur eine Maschine. Lege auf `admin` mit `adduser anna` ein zweites Konto an und melde dich damit in einem zweiten Fenster an (`ssh anna@localhost`). Ein Wechsel mit `su` genügt nicht, weil GPG sein Passwortfenster dann oft nicht öffnen kann. Erzeuge in beiden Konten ein GPG-Schlüsselpaar und tausche die öffentlichen Schlüssel über `/tmp` aus (`gpg --armor --export`). Signiere als du selbst eine Datei mit `gpg --armor --detach-sign rechnung.txt`, lege beide Dateien nach `/tmp` und prüfe sie als `anna` in drei Zuständen: vor dem Vergleich des Fingerabdrucks, danach und nachdem du ein Zeichen in der Datei geändert hast.

**Teil F: Mit YubiKey (freiwillig, 20 Minuten).** Lege auf deinem eigenen Rechner einen SSH-Schlüssel nach Abschnitt @yubikey-schlüssel-zum-anfassen an und trage ihn auf `fw` ein. Weise drei Dinge nach: Die Anmeldung gelingt mit Gerät, sie scheitert ohne Gerät, und sie scheitert, wenn du es nicht berührst.

<details>
<summary>Lösungshinweise</summary>

**Teil B:** Der erste Aufruf scheitert, weil der Aussteller unbekannt ist. Der zweite gelingt, weil du das Zertifikat ausdrücklich als vertrauenswürdig angegeben hast und der Name passt. Der dritte scheitert, obwohl es *derselbe* Server mit *demselben* Zertifikat ist: `localhost` steht nicht in der Liste der Namen. Genau diese Prüfung verhindert, dass sich ein fremder Server mit einem echten, aber anderen Zertifikat ausweist.

**Teil D:** Der erste Aufruf endet mit `certificate required`, der zweite gelingt, der dritte endet mit `unknown ca`. Der *Name* im Zertifikat hilft dem Fälscher nicht. Entscheidend ist, wer unterschrieben hat. Auf der Seite des zweiten Aufrufs findest du die Angaben `Issuer: CN=Labor-CA` und `Subject: CN=jonas`. Zwei Meldungen lohnen den Vergleich: Bei TLS 1.3 erscheint der Fehler erst beim Lesen der Antwort, weil der Client seinen Teil des Verbindungsaufbaus schon für abgeschlossen hält. nginx beendet die Verbindung nicht hart, sondern antwortet mit dem Fehler 400 und dem Hinweis `No required SSL certificate was sent`.

**Teil E:** Die drei Ergebnisse sind `Good signature` mit Warnung und `[unknown]`, `Good signature` mit `[full]` und schließlich `BAD signature`.

</details>

### So prüfst du deine Lösung

- Alle drei Nachweise aus Teil A haben das erwartete Ergebnis.
- Dein privater Schlüssel ist durch eine Passphrase geschützt.
- In Teil D gelingt genau einer der drei Aufrufe, und du kannst begründen, warum.
- Du kannst für jeden der drei Aufrufe in Teil B sagen, welche der vier Prüfungen aus Abschnitt @tls-woher-weiß-der-browser-mit-wem-er-spricht gelungen oder gescheitert ist.

## Zusammenfassung

- Kryptografie schützt nicht nur Geheimnisse, sondern auch Unversehrtheit und Herkunft.
- Ein Hash erkennt Veränderungen, eine Signatur beweist zusätzlich die Herkunft.
- Symmetrische Verfahren sind schnell, asymmetrische lösen das Problem des Schlüsselaustauschs. In der Praxis arbeiten beide zusammen.
- Ein Zertifikat bindet einen Schlüssel an einen Namen. Über die Ehrlichkeit des Inhabers sagt es nichts.
- Zertifikatswarnungen werden geklärt, nicht weggeklickt.
- Mit Client-Zertifikaten weist sich auch der Besucher aus. Sie brauchen eine eigene Zertifizierungsstelle und einen Plan zum Sperren.
- SSH-Schlüssel ersetzen Passwörter. Vergleiche den Fingerabdruck des Servers beim ersten Mal.
- GPG schützt die Datei selbst. Der Wert einer Signatur hängt daran, ob du den Fingerabdruck geprüft hast.
- Ein Sicherheitsschlüssel wie der YubiKey gibt den privaten Schlüssel nicht heraus und unterschreibt nur für die echte Website. Man braucht immer zwei.
- Passwörter werden mit einem langsamen Verfahren und Salt gespeichert.

### Kontrollfragen

1. Neben einem Download steht ein SHA-256-Wert auf derselben Website. Wovor schützt er und wovor nicht?
2. Warum verwendet TLS sowohl asymmetrische als auch symmetrische Verfahren?
3. Eine Phishing-Seite zeigt ein geschlossenes Schloss. Ist das ein Fehler des Browsers?
4. Ein Kollege verlässt das Büro. Alle Passwörter werden geändert. Was wurde womöglich vergessen?
5. Warum nimmst du für Client-Zertifikate eine eigene Zertifizierungsstelle und nicht Let's Encrypt?
6. GPG meldet `Good signature` und zugleich eine Warnung. Ist die Rechnung echt?
7. Warum hilft ein YubiKey gegen eine Phishing-Seite, ein sechsstelliger Code vom Telefon aber nicht?

<details>
<summary>Antworten</summary>

1. Er schützt vor Übertragungsfehlern. Wer die Website beherrscht, kann Datei und Wert gemeinsam austauschen. Dagegen hilft eine Signatur.
2. Asymmetrische Verfahren ermöglichen, mit einem Unbekannten einen Schlüssel auszuhandeln und ihn zu prüfen, sind aber langsam. Für die eigentlichen Daten ist ein symmetrisches Verfahren viel schneller.
3. Nein. Die Verbindung ist verschlüsselt und führt wirklich zum Inhaber dieses Namens. Der Name ist nur nicht der, für den man ihn halten soll.
4. Seine SSH-Schlüssel in den Dateien `authorized_keys`. Dazu kommen Zugänge zu Diensten, die nicht am zentralen Passwort hängen. Auch sein Client-Zertifikat und sein Sicherheitsschlüssel müssen gesperrt werden.
5. Der Server lässt jeden herein, dessen Zertifikat die eingetragene Stelle unterschrieben hat. Bei einer öffentlichen Stelle wären das beliebige Fremde.
6. Das weißt du noch nicht. Sie ist unverändert und mit diesem Schlüssel unterschrieben. Ob der Schlüssel dem Lieferanten gehört, klärt erst der Vergleich des Fingerabdrucks.
7. Den Code kann man auf der falschen Seite eintippen, und der Angreifer reicht ihn weiter. Der Sicherheitsschlüssel unterschreibt nur für den Namen, bei dem er registriert wurde.

</details>

### Neue Begriffe

Symmetrische Verschlüsselung, Asymmetrische Verschlüsselung, Hashfunktion, Salt, Digitale Signatur, Zertifikat, Zertifizierungsstelle, Vertrauenskette, SNI, TLS, Client-Zertifikat, Gegenseitiges TLS, Sperrliste, SSH-Schlüssel, Man-in-the-Middle-Angriff, GPG, OpenPGP, Fingerabdruck, Widerrufszertifikat, S/MIME, Sicherheitsschlüssel, YubiKey, FIDO2, Passkey. Kurze Erklärungen stehen im Glossar (Kapitel @glossar).

### Ausblick

Phishing-Seite, Angreifer in der Mitte, durchprobierte Passwörter: In diesem Kapitel tauchten Angriffe nur am Rand auf. Kapitel @haeufige-angriffe stellt die häufigsten nebeneinander und erklärt, woran du sie erkennst und was sie aufhält.

## Quellen {-}

1. OpenSSH: Post-Quantum Cryptography, <https://www.openssh.org/pq.html>
2. BSI: Technische Richtlinie TR-02102, Kryptographische Verfahren: Empfehlungen und Schlüssellängen, Version 2026-01, <https://www.bsi.bund.de>
3. OWASP: Password Storage Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html>
4. OpenBSD-Handbuchseite signify(1), <https://man.openbsd.org/signify.1>
5. OpenBSD-Handbuchseite httpd.conf(5), <https://man.openbsd.org/httpd.conf>
6. Yubico: YubiKey Technical Manual, Protocols and Applications, <https://docs.yubico.com/hardware/yubikey/yk-tech-manual/yk5-apps.html>
7. Yubico: Securing SSH Authentication with FIDO2 Security Keys, <https://developers.yubico.com/SSH/Securing_SSH_with_FIDO2.html>
8. Yubico: YubiKey Technical Manual, Firmware Overview, <https://docs.yubico.com/hardware/yubikey/yk-tech-manual/yk5-firmware-overview.html>
9. Yubico: YubiKey Manager CLI Guide, OpenPGP Commands, <https://docs.yubico.com/software/yubikey/tools/ykman/OpenPGP_Commands.html>
