# Kryptografie verstehen und anwenden

**Lernziel:** Nach diesem Kapitel kannst du die Herkunft einer Datei prüfen, ein Zertifikat und eine Zertifikatswarnung beurteilen und entscheiden, wann GPG oder ein Sicherheitsschlüssel die richtige Wahl ist.

**Voraussetzungen:** Kapitel @network-and-command-line. Für die Übungen genügt dein eigener Rechner. Teil C braucht das Programm GPG, Teil D ein Konto, das Passkeys oder Sicherheitsschlüssel annimmt.

> **Zum Stand:** Die Befehle liefen im Dezember 2026 auf Debian 13. Das Verfahren mit dem Sicherheitsschlüssel wurde mit den Unterlagen von Yubico abgeglichen, aber nicht mit einem echten Gerät ausgeführt.

## Die geänderte Kontonummer {#the-changed-account-number}

Das Planungsbüro bekommt eine Rechnung per E-Mail. Das PDF sieht aus wie immer: Logo, Anschrift, Projektnummer, alles stimmt. Nur die Kontonummer ist neu, darunter steht ein freundlicher Hinweis auf die Umstellung der Bankverbindung. Die Buchhaltung überweist. Zwei Wochen später fragt der Lieferant, wo sein Geld bleibt.

Jemand hatte Zugriff auf ein Postfach, hat die echte Rechnung abgefangen, die Kontonummer ersetzt und sie weitergeschickt. Der Inhalt war nicht geheim, das Problem lag nicht bei der Vertraulichkeit. Verletzt waren Integrität und Authentizität: Niemand konnte erkennen, dass das Dokument verändert war und nicht mehr vom Lieferanten stammte.

Bei Kryptografie denken die meisten an Geheimhaltung. In der Praxis sind die beiden anderen Aufgaben mindestens so wichtig. Dieses Kapitel erklärt die Bausteine so weit, dass du sie richtig einsetzt. Selbst entwickeln solltest du nichts davon. Das ist die erste Regel der angewandten Kryptografie: **Benutze geprüfte Verfahren und geprüfte Programme.** Selbst erdachte Verschlüsselung wirkt fast immer nur auf ihren Erfinder sicher.

## Die Bausteine {#the-building-blocks}

### Hashfunktion: der Fingerabdruck

Eine **Hashfunktion** (hash function) macht aus beliebig vielen Daten eine kurze Zeichenfolge fester Länge. Dieselben Daten ergeben immer dasselbe Ergebnis. Ändert sich ein einziges Zeichen, sieht das Ergebnis völlig anders aus:

```console {on="Debian 13"}
$ echo 'Invoice: 100 Euro' | sha256sum
b9f212ed0bae6de44b880daa9f90f8b7afea8349070802afcccd628996695db0  -
$ echo 'Invoice: 900 Euro' | sha256sum
6e60a454d0a6130db598f76af862dd4b52cfaa39d3a71092abcfeb1a21dad320  -
```

Aus dem Hash lassen sich die Daten nicht zurückrechnen, und es gelingt praktisch nicht, zwei verschiedene Eingaben mit demselben Ergebnis zu finden. Verwende SHA-256 oder neuer. Die älteren Verfahren MD5 und SHA-1 gelten als gebrochen und taugen höchstens noch, um zufällige Übertragungsfehler zu erkennen.

Ein Hash beweist, *dass* sich etwas geändert hat, wenn du den richtigen Wert aus sicherer Quelle kennst. Er beweist nicht, *von wem* etwas stammt. Wer die Rechnung austauscht, kann auch den danebenstehenden Hash austauschen. Um diese Lücke geht es gleich bei der digitalen Signatur.

Das Werkzeug dafür bringt jedes System mit, nur unter anderem Namen:

| System | Prüfsumme einer Datei |
|---|---|
| Linux | `sha256sum FILE` |
| macOS | `shasum -a 256 FILE` |
| Windows | `Get-FileHash FILE` |
| OpenBSD | `sha256 FILE` |

### Symmetrische Verschlüsselung: ein Schlüssel für beide

Bei der **symmetrischen Verschlüsselung** (symmetric encryption) benutzen Absender und Empfänger denselben Schlüssel. Das gängige Verfahren heißt AES (Advanced Encryption Standard). Es ist sehr schnell und eignet sich für große Datenmengen, etwa ganze Festplatten.

Der Haken liegt im Austausch: Wie bekommt der andere den Schlüssel, ohne dass ihn jemand mitliest? Bei zwei Personen trifft man sich. Bei Millionen Kunden eines Webshops geht das nicht.

### Asymmetrische Verschlüsselung: zwei Schlüssel, die zusammengehören

Die **asymmetrische Verschlüsselung** (asymmetric encryption) löst dieses Problem mit einem Schlüsselpaar. Der **öffentliche** Schlüssel (public key) darf jedem bekannt sein. Der **private** (private key) bleibt geheim. Was mit dem einen verschlossen wird, öffnet nur der andere.

Stell dir ein Vorhängeschloss vor, das du offen verschickst. Jeder kann es zuschnappen lassen, aber nur du hast den Schlüssel. Verfahren dieser Art heißen RSA oder arbeiten mit elliptischen Kurven, zum Beispiel Ed25519. Sie sind langsam. In der Praxis verbindet man deshalb beides: Asymmetrische Verfahren handeln einen gemeinsamen Schlüssel aus, und mit diesem wird dann symmetrisch weitergearbeitet.

### Digitale Signatur: Herkunft und Unversehrtheit

Dreht man das Prinzip um, entsteht eine **digitale Signatur** (digital signature): Mit dem *privaten* Schlüssel wird unterschrieben, mit dem *öffentlichen* geprüft. Die Unterschrift passt nur zu genau diesen Daten. Damit sind Integrität und Authentizität zugleich belegt.

OpenBSD liefert dafür das kleine Programm `signify` [1]. Auf Debian heißt es `signify-openbsd` und kommt aus dem gleichnamigen Paket. Es lohnt sich, das einmal selbst auszuprobieren:

```console {on="Debian 13, signify"}
$ signify -G -p jonas.pub -s jonas.sec
$ signify -S -s jonas.sec -m invoice.txt
$ signify -V -p jonas.pub -m invoice.txt
Signature Verified
```

`-G` erzeugt das Schlüsselpaar, `-S` unterschreibt und legt `invoice.txt.sig` an, `-V` prüft. Ändere jetzt ein Zeichen in der Datei und prüfe erneut:

```console {on="Debian 13, signify"}
$ signify -V -p jonas.pub -m invoice.txt
signify: signature verification failed
```

Hätte der Lieferant seine Rechnung signiert und hätte das Büro seinen öffentlichen Schlüssel gekannt, wäre der Betrug aufgefallen.

Updates für dein Betriebssystem sind auf dieselbe Weise geschützt. Dein Rechner prüft die Unterschrift des Herstellers, bevor er etwas einspielt, und du merkst davon nichts. Bei Programmen, die du selbst herunterlädst, bist du auf die Angaben des Projekts angewiesen.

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

Ausreichend große Quantencomputer könnten die heutigen asymmetrischen Verfahren brechen. Noch gibt es sie nicht. Ein Angreifer kann aber heute verschlüsselten Verkehr aufzeichnen und später entschlüsseln. Deshalb werden die Protokolle bereits umgestellt. OpenSSH handelt Schlüssel seit Version 10.0 standardmäßig mit einem Verfahren aus, das ein klassisches und ein quantensicheres (post-quantum) kombiniert, und warnt seit Version 10.1, wenn die Gegenseite das nicht beherrscht [2]. Für dich heißt das vor allem: Halte die Programme aktuell, dann kommt die Umstellung mit den Updates.

Das BSI veröffentlicht jährlich in der Richtlinie TR-02102, welche Verfahren und Schlüssellängen es empfiehlt [3]. Wer Vorgaben begründen muss, findet dort die passende Quelle.

## TLS: Woher weiß der Browser, mit wem er spricht? {#tls-how-does-the-browser-know-who-it-is-talking-to}

Eine verschlüsselte Verbindung nützt wenig, wenn am anderen Ende der Falsche sitzt. Setzt sich jemand in die Mitte und gibt sich gegenüber beiden Seiten als die jeweils andere aus, spricht man von einem **Man-in-the-Middle-Angriff**. Beide Verbindungen wären sauber verschlüsselt, nur eben mit dem Angreifer.

**TLS** (Transport Layer Security) ist das Protokoll hinter HTTPS und schützt auch E-Mail und viele andere Dienste. Es löst das Problem mit Zertifikaten.

### Das Zertifikat

Ein **Zertifikat** (certificate) ist eine Art Ausweis. Darin steht: Dieser öffentliche Schlüssel gehört zu diesem Namen, und zwar von diesem bis zu jenem Tag. Unterschrieben ist es von einer **Zertifizierungsstelle** (certificate authority, CA).

Dein Betriebssystem oder Browser bringt eine Liste von Stellen mit, denen er vertraut. Diese Wurzelstellen (root CA) unterschreiben selten selbst. Meist beauftragen sie Zwischenstellen (intermediate CA). So entsteht eine **Vertrauenskette** (chain of trust).

![Vertrauenskette vom Serverzertifikat über die Zwischenstelle zur Wurzelstelle](../images/chain-of-trust.de.svg)

*Abbildung: Der Browser prüft die Unterschriften von unten nach oben, bis er bei einer Stelle ankommt, der er schon vertraut.*

Bei jeder Verbindung prüft der Browser vier Dinge:

1. Stimmt der **Name** im Zertifikat mit der aufgerufenen Adresse überein?
2. Ist das Zertifikat **gültig**, also schon in Kraft und noch nicht abgelaufen?
3. Führt die **Kette** zu einer vertrauten Wurzel?
4. Besitzt der Server wirklich den **privaten Schlüssel** dazu?

Das Schloss-Symbol sagt damit nur: Du sprichst verschlüsselt mit dem Inhaber *dieses Namens*. Es sagt nicht, dass der Inhaber ehrlich ist. Auch eine betrügerische Seite unter `spaarkasse-login.example` kann ein einwandfreies Zertifikat besitzen.

### Der Ablauf

![Ablauf einer TLS-Verbindung mit der Grenze zwischen lesbarem und verschlüsseltem Teil](../images/tls-steps.de.svg)

*Abbildung: Ablauf bei TLS 1.3. Ab der Antwort des Servers ist fast alles verschlüsselt. Lesbar bleibt meist der Name der Website.*

Noch *vor* der Verschlüsselung nennt der Client in seiner ersten Nachricht, dem *Client Hello*, den Namen der gewünschten Website, damit ein Server mit mehreren Websites das richtige Zertifikat vorlegen kann. Diese Angabe heißt **SNI** (Server Name Indication). Wer den Verkehr mitliest, erfährt also nicht, was du liest, aber in der Regel, *wo*. In Kapitel @traffic-analysis, in Teil @part-3, wird das sichtbar.

Erlaubt sein sollten nur TLS 1.2 und 1.3. Ältere Versionen und alle Fassungen des Vorgängers SSL sind überholt.

### Ein Zertifikat ansehen

Mit `openssl` fragst du ein Zertifikat ohne Browser ab:

```console {on="Debian 13, OpenSSL"}
$ openssl s_client -connect www.openbsd.org:443 -servername www.openbsd.org </dev/null 2>/dev/null \
    | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
```

Der erste Teil baut die Verbindung auf, der zweite zerlegt das Zertifikat. Wer lieber klickt, findet dieselben Angaben im Browser hinter dem Symbol links neben der Adresse. Viele Geräte im Büro stellen sich ihr Zertifikat selbst aus. Für einen Netzwerkspeicher sieht das Ergebnis dann so aus:

```console {on="Debian 13, OpenSSL"}
subject=CN=nas.office.example
issuer=CN=nas.office.example
notBefore=Dec 25 11:02:35 2026 GMT
notAfter=Dec 25 11:02:35 2027 GMT
X509v3 Subject Alternative Name:
    DNS:nas.office.example, IP Address:192.168.10.11
```

So liest du die Ausgabe:

- **subject** und **issuer** sind hier gleich. Das Gerät hat sich seinen Ausweis selbst ausgestellt.
- **notAfter** ist das Ablaufdatum. Danach lehnen Programme das Zertifikat ab.
- **Subject Alternative Name** zählt die Namen auf, für die es gilt. Nur diese Liste zählt für die Prüfung, nicht das Feld `CN`.

### Warnungen richtig lesen

Wer sich angewöhnt, Zertifikatswarnungen wegzuklicken, hat keinen Schutz vor einem Angreifer in der Mitte. Eine Warnung hat aber oft einen harmlosen Grund:

| Meldung sinngemäß | Mögliche Ursache | Was tun? |
|---|---|---|
| Abgelaufen | Erneuerung vergessen | Betreiber informieren, nicht umgehen |
| Name stimmt nicht überein | Falsche Adresse, Umzug oder Angriff | Adresse prüfen, nicht umgehen |
| Selbst signiert (self-signed) | Router, Drucker, Netzwerkspeicher oder Angriff | Fingerabdruck auf anderem Weg vergleichen |
| Unbekannter Aussteller | Fehlende Zwischenstelle, firmeneigene Stelle oder Angriff | Beim Betreiber nachfragen |

Beim eigenen Router oder Netzwerkspeicher wirst du der dritten Zeile oft begegnen. Vergleiche den Fingerabdruck einmal in Ruhe, wenn das Gerät direkt neben dir steht, und speichere die Ausnahme dann. Taucht die Warnung später *noch einmal* auf, hat sich etwas geändert. Dann gehst du der Sache nach.

## GPG: Dateien und E-Mails schützen {#gpg-protecting-files-and-email}

> **Beim ersten Lesen überspringbar.** Kein späteres Kapitel baut auf diesem Abschnitt auf. Komm zurück, wenn du Dateien oder E-Mails verschlüsseln oder signieren willst. Übungsteil C und Kontrollfrage 4 gehören dazu.

TLS schützt Daten *unterwegs*. Kommt eine Datei an, liegt sie wieder offen da. Soll der Schutz an der Datei selbst haften, brauchst du ein anderes Werkzeug. Das bekannteste ist **GPG** (GNU Privacy Guard, auch GnuPG), die freie Umsetzung des Standards **OpenPGP**.

GPG kann beides, was du aus Abschnitt @the-building-blocks kennst: verschlüsseln und signieren. In der Praxis begegnen dir diese Aufgaben:

- Eine Datei für bestimmte Personen verschlüsseln, zum Beispiel eine Datensicherung oder eine Liste mit Zugangsdaten.
- E-Mails verschlüsseln und signieren.
- Die Herkunft von Software prüfen. Viele Projekte signieren ihre Veröffentlichungen mit OpenPGP, auch Debian seine Paketlisten.
- Änderungen in `git` signieren.

Auf Debian heißt das Paket `gnupg`, auf OpenBSD ebenfalls (`pkg_add gnupg`), auf macOS gibt es `gnupg` über Homebrew. Für Windows ist Gpg4win verbreitet.

### Ein Schlüsselpaar anlegen

```console {on="Debian 13, GnuPG"}
$ gpg --quick-generate-key "Jonas <jonas@office.example>" default default 2y
$ gpg --list-keys
pub   ed25519 2026-12-22 [SC] [expires: 2028-12-21]
      D7CB35833AAE5932BBB06F9009462D9E50DD28E3
uid           [ultimate] Jonas <jonas@office.example>
sub   cv25519 2026-12-22 [E]
```

Es entstehen zwei Schlüsselpaare. Das erste (`SC`) unterschreibt, das zweite (`E`) verschlüsselt. Die lange Zeichenfolge ist der **Fingerabdruck** des Schlüssels. Die Laufzeit von zwei Jahren kannst du später verlängern. Sie sorgt dafür, dass ein vergessener Schlüssel irgendwann von selbst ungültig wird.

GPG legt außerdem ein **Widerrufszertifikat** (revocation certificate) im Ordner `~/.gnupg/openpgp-revocs.d/` ab. Damit erklärst du den Schlüssel für ungültig, falls er gestohlen wird oder du die Passphrase vergisst. Bewahre es getrennt vom Rechner auf, zum Beispiel ausgedruckt.

### Der schwierige Teil: Wem gehört dieser Schlüssel?

Anna bekommt Jonas' öffentlichen Schlüssel, spielt ihn ein und prüft eine signierte Rechnung:

```console {on="Debian 13, GnuPG"}
$ gpg --import jonas.asc
$ gpg --verify invoice.txt.asc invoice.txt
gpg: Good signature from "Jonas <jonas@office.example>" [unknown]
gpg: WARNING: This key is not certified with a trusted signature!
gpg:          There is no indication that the signature belongs to the owner.
```

Beide Aussagen stimmen. Die Unterschrift passt zum Schlüssel, aber dass der Schlüssel Jonas gehört, ist nur *behauptet*. Einen Schlüssel mit seinem Namen kann jeder erzeugen. Bei TLS bürgt eine Zertifizierungsstelle, bei GPG musst du selbst nachsehen.

Anna ruft Jonas unter der Nummer an, die sie schon kennt, und lässt sich den Fingerabdruck vorlesen. Stimmt er, hält sie das fest:

```console {on="Debian 13, GnuPG"}
$ gpg --quick-lsign-key D7CB35833AAE5932BBB06F9009462D9E50DD28E3
$ gpg --verify invoice.txt.asc invoice.txt
gpg: Good signature from "Jonas <jonas@office.example>" [full]
```

Aus `unknown` ist `full` geworden, die Warnung ist weg. Der Buchstabe `l` im Befehl steht für *lokal*: Annas Bestätigung gilt nur auf ihrem Rechner. Ist die Datei verändert, meldet GPG in beiden Fällen `BAD signature`.

### Verschlüsseln und entschlüsseln

```console {on="Debian 13, GnuPG"}
$ gpg --armor --encrypt --sign -r anna@office.example invoice.txt
$ gpg --decrypt invoice.txt.asc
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

## YubiKey: Schlüssel zum Anfassen {#yubikey-keys-you-can-touch}

Ein Passwort und ein Schlüssel in einer Datei haben dieselbe Schwäche: Man kann sie kopieren. Ein Schadprogramm auf deinem Rechner nimmt die Datei mit und wartet dann nur noch auf die Passphrase.

Ein **Sicherheitsschlüssel** (security key) löst das mit Hardware. Der private Schlüssel liegt in einem kleinen Gerät und verlässt es nicht. Das Gerät unterschreibt nur, bei der Anmeldung mit FIDO2 (Fast Identity Online) auch das erst, wenn du es berührst. Am bekanntesten ist der **YubiKey** von Yubico. Daneben gibt es zum Beispiel Nitrokey und SoloKeys. Für die Anmeldung im Web genügen die günstigen Modelle, die nur FIDO2 können.

### Warum Phishing daran scheitert

Codes vom Telefon sind besser als gar kein zweiter Faktor, aber man kann sie abtippen, auch auf der falschen Seite. Der Angreifer reicht den Code sofort an die echte Seite weiter und ist drin.

**FIDO2** macht das unmöglich. Bei der Anmeldung nennt der Browser dem Schlüssel den Namen der Website. Für `spaarkasse-login.example` gibt es auf dem Gerät keinen passenden Eintrag, also gibt es auch keine Unterschrift. Die Prüfung, die ein müder Mensch am Freitagnachmittag vergisst, übernimmt die Technik.

![Links wird ein Einmalcode von einer Phishing-Seite weitergereicht, rechts verweigert der Sicherheitsschlüssel die Unterschrift für den falschen Namen](../images/fido2.de.svg)

*Abbildung: Ein Code lässt sich weiterreichen. Eine FIDO2-Unterschrift gilt nur für den echten Namen.*

Ein **Passkey** beruht auf derselben Technik und ersetzt das Passwort ganz. Er kann auf einem Sicherheitsschlüssel liegen oder im Schlüsselbund von Telefon und Betriebssystem. Im zweiten Fall wird er häufig über die Cloud des Herstellers abgeglichen. Das ist bequem, aber der Schlüssel ist dann nicht mehr an ein einziges Gerät gebunden.

### Regeln für den Alltag

- **Immer zwei.** Registriere bei jedem Dienst einen zweiten Schlüssel und lege ihn an einen anderen Ort. Ein einziger ist ein Aussperren auf Raten.
- **Verlust melden.** Wer seinen Schlüssel verliert, meldet das sofort. Dann entfernst du ihn aus allen Konten. Führe deshalb eine Liste, welcher Schlüssel wo eingetragen ist.
- **Den Hintereingang prüfen.** Der beste Schlüssel nützt nichts, wenn der Dienst zum Zurücksetzen eine SMS schickt.
- **Updates gibt es nicht.** Die Firmware eines YubiKeys lässt sich nicht aktualisieren [4]. Wird darin eine Lücke bekannt, bleibt nur der Austausch. Kaufe beim Hersteller oder einem Händler, dem du vertraust.

Fang mit den Konten an, die alle anderen öffnen: dem Postfach, dem Passwortmanager und den Zugängen der Administratoren. Ein YubiKey kann noch mehr, etwa SSH-Zugänge und Zertifikate aufbewahren. Das zeigt Abschnitt @the-yubikey-in-operation. Auch Grundschutz++ verlangt für alles, was von außen erreichbar ist, eine gegen Phishing beständige Anmeldung (`BER.5.8`).

## Passwörter aufbewahren {#storing-passwords}

Du wirst vermutlich keine eigene Benutzerverwaltung schreiben. Du solltest aber beurteilen können, ob eine Anwendung mit Passwörtern ordentlich umgeht.

Passwörter gehören nicht im Klartext (plaintext) gespeichert und auch nicht *verschlüsselt*, denn wer den Schlüssel findet, hat alle auf einmal. Gespeichert wird nur ein Hash. Bei der Anmeldung wird das eingegebene Passwort erneut gehasht und verglichen.

Ein gewöhnlicher Hash wie SHA-256 ist dafür allerdings ungeeignet, gerade weil er so schnell ist. Ein Angreifer mit einer gestohlenen Datenbank probiert damit Milliarden Passwörter pro Sekunde durch. Gute Verfahren haben deshalb zwei Eigenschaften:

- Sie sind **absichtlich langsam** und brauchen viel Speicher.
- Sie mischen jedem Passwort einen zufälligen Wert bei, das **Salt**. Gleiche Passwörter ergeben dadurch verschiedene Hashes, und jedes muss einzeln angegriffen werden.

OWASP empfiehlt dafür Argon2id. Wo es fehlt, kommt scrypt infrage, in älteren Systemen bcrypt [5]. Findest du in einer Anwendung MD5- oder SHA-1-Hashes ohne Salt, ist das ein Fall für deine Risikoliste.

Für deine eigenen Passwörter folgt daraus: Länge schlägt Sonderzeichen, und jeder Dienst bekommt ein eigenes. Merken kann sich das niemand. Benutze einen Passwortmanager.

## Wo dir die Bausteine wieder begegnen {#where-you-will-meet-the-building-blocks-again}

Du kennst jetzt alle Teile. Was dir im Büro sonst noch begegnet, ist daraus zusammengesetzt:

| Was | Woraus | Wo im Buch |
|---|---|---|
| Fernzugang zu einem Server (SSH) | Schlüsselpaar statt Passwort, Fingerabdruck des Servers | Abschnitt @ssh-remote-access-with-a-key |
| Tunnel ins Büro (VPN) | Schlüsselpaare, dann symmetrische Verschlüsselung | Abschnitt @into-the-office-from-outside, ausführlich in Kapitel @vpn |
| WLAN | Symmetrische Verschlüsselung, Schlüssel aus dem Passwort | Kapitel @wifi |
| Verschlüsselte Festplatte | Symmetrische Verschlüsselung | Abschnitt @the-seven-steps |
| Zugang nur für bestimmte Geräte | Zertifikate auf beiden Seiten | Abschnitt @client-certificates-the-visitor-shows-an-id-too |

Drei Fragen helfen dir bei jedem dieser Fälle weiter: Wo liegt der private Schlüssel? Wer hat geprüft, dass der öffentliche echt ist? Und was geschieht, wenn der private verloren geht?

## Was Kryptografie nicht kann {#what-cryptography-cannot-do}

Kryptografie ist selten das schwächste Glied. Angreifer knacken sie nicht, sie gehen darum herum:

- **Die Enden sind offen.** Auf deinem Rechner und auf dem Server liegen die Daten im Klartext. Ein Schadprogramm dort liest mit, bevor verschlüsselt wird.
- **Umstände bleiben sichtbar.** Wer wann mit wem und wie viel spricht, verrät oft genug.
- **Schlüssel gehen verloren.** Eine verschlüsselte Datensicherung ohne auffindbaren Schlüssel ist Datenmüll. Bewahre Schlüssel getrennt und mehrfach auf.
- **Menschen werden überredet.** Das beste Verfahren hilft nicht, wenn jemand sein Passwort am Telefon verrät.
- **Vertrauen ersetzt sie nicht.** Ein gültiges Zertifikat macht aus einem Betrüger keinen ehrlichen Händler.

## Übung: Echt oder nicht?

**Teil A: Ein Download auf dem Prüfstand (15 Minuten).** Lade ein Programm herunter, das du ohnehin brauchst und dessen Hersteller eine SHA-256-Prüfsumme angibt. Berechne sie mit dem Befehl für dein System und vergleiche. Mach dann die Gegenprobe: Kopiere die Datei, hänge ein Zeichen an und berechne die Prüfsumme der Kopie. Auf Linux und macOS geht das mit `echo x >> COPY`, auf Windows mit `Add-Content COPY x`. Lösche die Kopie danach. Woher stammte die Prüfsumme, und wogegen schützt sie also?

**Teil B: Zwei Zertifikate (15 Minuten).** Untersuche von deinem eigenen Rechner aus das Zertifikat deiner Bank oder Hochschule, im Browser oder mit `openssl`. Wer hat es ausgestellt, wie lange gilt es noch, für welche Namen? Du rufst dabei nur öffentliche Angaben ab, so wie es jeder Browser tut. Öffne danach die Oberfläche deines Routers oder Druckers mit `https://` und der *Adresse* statt eines Namens. Welche der vier Prüfungen aus Abschnitt @tls-how-does-the-browser-know-who-it-is-talking-to scheitern?

**Teil C: Signieren und fälschen (25 Minuten, zu Abschnitt @gpg-protecting-files-and-email).** Du brauchst zwei Personen, aber nur einen Rechner. GPG hebt alles, was zu einer Person gehört, in einem Ordner auf. Mit `--homedir` bekommt jede ihren eigenen:

```console {on="Debian 13, GnuPG"}
$ mkdir -m 700 gpg-jonas gpg-anna
$ gpg --homedir gpg-jonas --quick-generate-key "Jonas <jonas@office.example>" default default 1m
$ gpg --homedir gpg-anna --quick-generate-key "Anna <anna@office.example>" default default 1m
$ gpg --homedir gpg-jonas --armor --export > jonas.asc
$ gpg --homedir gpg-jonas --armor --detach-sign invoice.txt
$ gpg --homedir gpg-anna --import jonas.asc
```

Schreibe vorher selbst eine kurze `invoice.txt`. Prüfe sie dann als Anna mit `gpg --homedir gpg-anna --verify invoice.txt.asc invoice.txt` in drei Zuständen: vor dem Vergleich des Fingerabdrucks, nach `--quick-lsign-key` und nachdem du ein Zeichen in der Datei geändert hast. Lösche beide Ordner am Ende.

**Teil D: Ein Konto ohne Phishing (20 Minuten).** Nimm dein wichtigstes Konto, meist das Postfach. Richte einen Passkey oder Sicherheitsschlüssel ein, wenn der Anbieter das erlaubt. Prüfe danach den Hintereingang: Wie käme jemand hinein, der behauptet, das Gerät verloren zu haben? Schreibe es auf.

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Stand die Prüfsumme auf derselben Website wie die Datei, schützt sie vor einem beschädigten Download und nicht vor jemandem, der die Website beherrscht. Schon ein angehängtes Zeichen ergibt einen völlig anderen Wert. Kommt bei der unveränderten Datei ein anderer Wert heraus, lade sie neu und vergleiche auch die Versionsnummer.

**Teil B:** Bei Router und Drucker scheitert meist die Kette, denn das Gerät hat selbst unterschrieben. Oft scheitert auch der Name, weil im Zertifikat keine Adresse steht. Verschlüsselt wäre die Verbindung trotzdem. Bietet das Gerät gar kein HTTPS an, reist dein Verwaltungspasswort im Klartext durch das Büronetz. Auch das gehört auf die Risikoliste.

**Teil C:** Die drei Ergebnisse sind `Good signature` mit Warnung und `[unknown]`, `Good signature` mit `[full]` und schließlich `BAD signature`.

**Teil D:** Häufige Hintereingänge sind eine alte Mobilnummer, eine zweite Mailadresse ohne zweiten Faktor und ausgedruckte Ersatzcodes. Alle drei sind in Ordnung, wenn du weißt, wo sie sind und wer herankommt.

</details>

### So prüfst du deine Lösung

- Du kannst sagen, woher die Prüfsumme aus Teil A stammte und was sie beweist.
- Du kannst für das Zertifikat in Teil B jede der vier Prüfungen einzeln benennen.
- Annas dritte Prüfung in Teil C schlägt fehl, obwohl sie Jonas' Schlüssel vertraut.
- Zu deinem wichtigsten Konto steht auf, wie man ohne Gerät hineinkommt.

## Zusammenfassung

- Kryptografie schützt auch Unversehrtheit und Herkunft. Beim Rechnungsbetrug ging es genau darum.
- Ein Hash erkennt Veränderungen, eine Signatur beweist zusätzlich die Herkunft.
- Symmetrische Verfahren sind schnell, asymmetrische lösen das Problem des Schlüsselaustauschs. In der Praxis arbeiten beide zusammen.
- Ein Zertifikat bindet einen Schlüssel an einen Namen. Über die Ehrlichkeit des Inhabers sagt es nichts.
- Zertifikatswarnungen werden geklärt, nicht weggeklickt.
- GPG schützt die Datei selbst. Der Wert einer Signatur hängt daran, ob du den Fingerabdruck geprüft hast.
- Ein Sicherheitsschlüssel wie der YubiKey gibt den privaten Schlüssel nicht heraus und unterschreibt nur für die echte Website. Man braucht immer zwei.
- Passwörter werden mit einem langsamen Verfahren und Salt gespeichert.

### Kontrollfragen

1. Neben einem Download steht ein SHA-256-Wert auf derselben Website. Wovor schützt er und wovor nicht?
2. Warum verwendet TLS sowohl asymmetrische als auch symmetrische Verfahren?
3. Eine Phishing-Seite zeigt ein geschlossenes Schloss. Ist das ein Fehler des Browsers?
4. GPG meldet `Good signature` und zugleich eine Warnung. Ist die Rechnung echt?
5. Warum hilft ein YubiKey gegen eine Phishing-Seite, ein sechsstelliger Code vom Telefon aber nicht?

<details>
<summary>Antworten</summary>

1. Er schützt vor Übertragungsfehlern. Wer die Website beherrscht, kann Datei und Wert gemeinsam austauschen. Dagegen hilft eine Signatur.
2. Asymmetrische Verfahren ermöglichen, mit einem Unbekannten einen Schlüssel auszuhandeln und ihn zu prüfen, sind aber langsam. Für die eigentlichen Daten ist ein symmetrisches Verfahren viel schneller.
3. Nein. Die Verbindung ist verschlüsselt und führt wirklich zum Inhaber dieses Namens. Der Name ist nur nicht der, für den man ihn halten soll.
4. Das weißt du noch nicht. Sie ist unverändert und mit diesem Schlüssel unterschrieben. Ob der Schlüssel dem Lieferanten gehört, klärt erst der Vergleich des Fingerabdrucks.
5. Den Code kann man auf der falschen Seite eintippen, und der Angreifer reicht ihn weiter. Der Sicherheitsschlüssel unterschreibt nur für den Namen, bei dem er registriert wurde.

</details>

### Neue Begriffe

Symmetrische Verschlüsselung, Asymmetrische Verschlüsselung, Hashfunktion, Salt, Digitale Signatur, Zertifikat, Zertifizierungsstelle, Vertrauenskette, SNI, TLS, Man-in-the-Middle-Angriff, GPG, OpenPGP, Fingerabdruck, Widerrufszertifikat, S/MIME, Sicherheitsschlüssel, YubiKey, FIDO2. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Phishing-Seite, Angreifer in der Mitte, durchprobierte Passwörter: In diesem Kapitel tauchten Angriffe nur am Rand auf. Kapitel @common-attacks stellt die häufigsten nebeneinander und erklärt, woran du sie erkennst und was sie aufhält.

## Quellen {-}

1. OpenBSD-Handbuchseite signify(1), <https://man.openbsd.org/signify.1>
2. OpenSSH: Post-Quantum Cryptography, <https://www.openssh.org/pq.html>
3. BSI: Technische Richtlinie TR-02102, Kryptographische Verfahren: Empfehlungen und Schlüssellängen, Version 2026-01, <https://www.bsi.bund.de>
4. Yubico: YubiKey Technical Manual, Firmware Overview, <https://docs.yubico.com/hardware/yubikey/yk-tech-manual/yk5-firmware-overview.html>
5. OWASP: Password Storage Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html>

<!-- translated from a722ea00942305ddc83fc034455835b825527653 -->
