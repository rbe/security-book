# Schlüssel und Zertifikate im Betrieb

**Lernziel:** Nach diesem Kapitel kannst du einen SSH-Zugang auf Schlüssel umstellen, ohne dich auszusperren, eine eigene Zertifizierungsstelle für Client-Zertifikate betreiben und zu jedem Schlüssel sagen, wem er gehört und wann er abläuft.

**Voraussetzungen:** Kapitel @cryptography und @lab. Für die Übungen brauchst du die Labormaschinen `admin`, `fw` und `web`. Für Teil E der Übung brauchst du zusätzlich einen YubiKey oder einen anderen FIDO2-Schlüssel. Er ist freiwillig.

> **Zum Stand:** Die Befehle in Abschnitt @the-yubikey-in-operation wurden im Dezember 2026 mit den Handbüchern von Yubico, OpenSSH und GnuPG abgeglichen, aber nicht mit einem echten Gerät ausgeführt. Die Liste erlaubter Namen und die Sperrung aus Teil D der Übung liefen mit nginx 1.24 auf Ubuntu 24.04, nicht auf der Labormaschine.

## Der Schlüssel, den niemand vermisst {#the-key-nobody-misses}

Montag, halb acht. Die Projektsoftware des Planungsbüros zeigt allen dieselbe Warnung: Zertifikat abgelaufen. Jonas findet den Grund schnell. Das Zertifikat hat vor einem Jahr ein Dienstleister eingerichtet, und die Erneuerung stand in *dessen* Kalender. Der Vertrag mit ihm endete im Sommer.

Jonas meldet sich am Server an, um es selbst zu erneuern. Nebenbei sieht er in die Datei mit den zugelassenen SSH-Schlüsseln. Dort stehen drei Einträge. Einer gehört ihm. Einer trägt den Namen des Dienstleisters. Beim dritten steht nur `root@ubuntu`, und niemand im Haus weiß, wessen Rechner das war.

An einem einzigen Morgen hat Jonas beide Arten von Ärger kennengelernt: einen Schlüssel, der zu früh aufhört zu gelten, und zwei, die viel zu lange gelten. Die Bausteine dahinter kennst du aus Kapitel @cryptography. Hier geht es darum, sie im Betrieb zu beherrschen.

## Erst prüfen, dann vertrauen: der Download von OpenBSD {#check-first-then-trust-downloading-openbsd}

In Kapitel @lab hast du beim Herunterladen von OpenBSD nur die Prüfsumme verglichen. Sie stammt aus derselben Quelle wie die Datei. OpenBSD veröffentlicht zusätzlich eine *signierte* Liste der Prüfsummen und den öffentlichen Schlüssel dazu. Hol die Prüfung jetzt auf dem Proxmox-Host nach, im Ordner mit der heruntergeladenen Datei:

```console {on="Proxmox VE"}
# apt install signify-openbsd
# wget https://cdn.openbsd.org/pub/OpenBSD/8.0/amd64/SHA256.sig
# wget https://cdn.openbsd.org/pub/OpenBSD/8.0/openbsd-80-base.pub
# signify-openbsd -C -p openbsd-80-base.pub -x SHA256.sig install80.iso
Signature Verified
install80.iso: OK
```

Eine Frage ist damit noch offen: Woher weißt du, dass der *Schlüssel* echt ist? Er kommt vom selben Server wie die Datei. Er besteht aus einer einzigen Zeile, also vergleiche ihn mit einer zweiten Quelle, zum Beispiel mit der Seite zur Veröffentlichung über einen anderen Anschluss. Auf jedem OpenBSD-System liegt er außerdem unter `/etc/signify/`. Der auf `fw` zählt hier nicht als zweite Quelle, denn `fw` stammt aus genau der Datei, die du prüfst. Ein älteres System zählt: Jede Version bringt den Schlüssel ihrer Nachfolgerin schon mit.

## SSH: Fernzugang mit Schlüssel {#ssh-remote-access-with-a-key}

**SSH** ist der übliche Weg, einen Server aus der Ferne zu verwalten. Es verschlüsselt die Verbindung und prüft beide Seiten. Anders als TLS verzichtet es dabei meist auf Zertifizierungsstellen.

### Der Server weist sich aus

Beim ersten Verbinden fragt SSH, ob du den Schlüssel des Servers kennst:

```text {on="admin, Debian 13, SSH"}
The authenticity of host '10.10.10.1 (10.10.10.1)' can't be established.
ED25519 key fingerprint is SHA256:...
Are you sure you want to continue connecting (yes/no/[fingerprint])?
```

Fast alle tippen hier gedankenlos „yes“. Dabei ist es der einzige Moment, in dem ein Angreifer in der Mitte auffallen kann. Zeige den Fingerabdruck stattdessen direkt auf dem Server an, also an dessen Konsole:

```console {on="OpenBSD 8.0"}
# ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

Vergleiche beide Werte. Du kannst den richtigen Fingerabdruck auch einfach anstelle von „yes“ einfügen, dann vergleicht SSH für dich. Danach merkt sich dein Rechner den Schlüssel in `~/.ssh/known_hosts`.

Erscheint später die auffällige Warnung `REMOTE HOST IDENTIFICATION HAS CHANGED`, wurde der Server entweder neu installiert, oder du sprichst mit einem anderen. Kläre, was von beidem zutrifft, bevor du den alten Eintrag löschst.

### Du weist dich aus

Passwörter haben bei SSH zwei Schwächen. Sie lassen sich durchprobieren, und Programme im Internet tun das rund um die Uhr. Und wer dich auf einen falschen Server lockt, bekommt das Passwort frei Haus.

Ein **SSH-Schlüssel** (SSH key) hat keine von beiden. Der private Schlüssel verlässt deinen Rechner nie. Er unterschreibt nur eine Aufgabe, die der Server stellt.

**Schritt 1: Schlüssel erzeugen**, als normaler Benutzer auf `admin`:

```console {on="admin, Debian 13, SSH"}
$ ssh-keygen -t ed25519 -C "jonas@admin"
Generating public/private ed25519 key pair.
Enter passphrase (empty for no passphrase):
```

Vergib eine Passphrase. Sie schützt den Schlüssel, falls dein Rechner gestohlen wird. Es entstehen zwei Dateien: `id_ed25519` ist der private Schlüssel und bleibt, wo er ist. `id_ed25519.pub` ist der öffentliche und darf überallhin.

**Schritt 2: Öffentlichen Schlüssel auf den Server bringen.** Ziel ist `fw`, Benutzer ist der, den du bei der Installation angelegt hast:

```console {on="admin, Debian 13, SSH"}
$ ssh-copy-id -i ~/.ssh/id_ed25519.pub jonas@10.10.10.1
```

Der Befehl hängt den Schlüssel an die Datei `~/.ssh/authorized_keys` auf dem Server an.

**Schritt 3: Testen.** Melde dich neu an. SSH fragt jetzt nach der *Passphrase des Schlüssels*, nicht mehr nach dem Passwort des Servers:

```console {on="admin, Debian 13, SSH"}
$ ssh jonas@10.10.10.1
```

**Schritt 4: Passwörter abschalten.** Erst wenn Schritt 3 funktioniert! Ändere als `root` auf dem Server die Datei `/etc/ssh/sshd_config`:

```text {on="fw, OpenBSD 8.0"}
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
```

Lass die zweite Zeile nicht weg. Ohne sie kann auf manchen Systemen über einen anderen Weg weiterhin nach dem Passwort gefragt werden. Prüfe die Datei auf Tippfehler, bevor du den Dienst neu startest:

```console {on="fw, OpenBSD 8.0"}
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

## Zertifikate für eigene Dienste {#certificates-for-your-own-services}

Für öffentlich erreichbare Websites stellt zum Beispiel Let's Encrypt kostenlose Zertifikate aus, die sich automatisch erneuern lassen. OpenBSD bringt dafür das Programm `acme-client` mit. Automatisieren solltest du die Erneuerung in jedem Fall, denn die erlaubten Laufzeiten werden kürzer und vergessene Zertifikate sind eine häufige Ausfallursache.

### Dem Programm das richtige Zertifikat nennen

Programme bieten Schalter an, um die Prüfung abzustellen, bei `curl` etwa `-k`. Im Labor ist das in Ordnung. In einem Skript, das im Alltag läuft, macht dieser eine Buchstabe die ganze Verschlüsselung gegenüber einem Angreifer in der Mitte wertlos. Der richtige Weg ist, dem Programm das passende Zertifikat ausdrücklich zu nennen:

```console {on="admin, Debian 13"}
$ curl --cacert lab-certificate.pem https://web.lab.example/
```

## Client-Zertifikate: Auch der Besucher weist sich aus {#client-certificates-the-visitor-shows-an-id-too}

Bisher zeigt nur der Server seinen Ausweis. Wer *du* bist, klärt danach meist ein Passwort. TLS kann es auch andersherum: Der Server verlangt schon beim Verbindungsaufbau ein **Client-Zertifikat** (client certificate). Weisen sich beide Seiten aus, spricht man von **gegenseitigem TLS** (mutual TLS, mTLS).

![Gegenseitiges TLS: Server und Client zeigen jeweils ihr Zertifikat, bevor die Anwendung erreichbar ist](../images/client-certificate.de.svg)

*Abbildung: Ohne gültiges Client-Zertifikat kommt es gar nicht erst zu einer Anfrage an die Anwendung.*

Der Unterschied zum Passwort ist grundsätzlich:

- Der private Schlüssel bleibt beim Client. Auf dem Server liegt nichts, was sich zu stehlen lohnt.
- Ein Angreifer ohne Zertifikat sieht nicht einmal die Anmeldeseite. Eine Lücke in der Anwendung dahinter erreicht er so nicht.
- Auf einer Phishing-Seite lässt sich nichts eintippen und damit nichts verraten.

Gut geeignet ist das Verfahren, wo du beide Enden verwaltest: Verwaltungsoberflächen, Verbindungen zwischen Servern, WLAN und VPN auf eigenen Geräten. Für einen Webshop mit fremden Kunden taugt es nicht, denn jedes Gerät braucht sein eigenes Zertifikat.

**Die eigene Zertifizierungsstelle.** Client-Zertifikate stellst du selbst aus. Du brauchst dafür eine kleine eigene Zertifizierungsstelle. Sie entscheidet, wer hineinkommt, deshalb nimmst du hier *keine* öffentliche: Sonst käme jeder herein, dem diese Stelle irgendein passendes Zertifikat ausgestellt hat. Let's Encrypt stellt seit Juli 2026 ohnehin keine Zertifikate mehr aus, mit denen sich ein Client ausweisen kann [5]. Die Befehle dazu stehen in Teil C der Übung.

**Der Server.** In nginx genügen zwei Zeilen im `server`-Block:

```text {on="web, Debian 13, nginx"}
ssl_client_certificate /etc/nginx/lab-ca.pem;
ssl_verify_client      on;
```

Der Webserver von OpenBSD kann es ebenfalls. In `/etc/httpd.conf` steht im Abschnitt `tls` [1]:

```text {on="OpenBSD 8.0, httpd"}
tls {
    certificate "/etc/ssl/web.crt"
    key         "/etc/ssl/private/web.key"
    client ca   "/etc/ssl/lab-ca.pem" crl "/etc/ssl/lab-ca.crl"
}
```

Auf OpenBSD 8.0 ausprobiert: Ohne Zertifikat, mit einem fremden und mit einem gesperrten Zertifikat bricht der Server die Verbindung ab. Nur mit einem gültigen erscheint die Seite.

**Der Client.** Browser und Betriebssysteme erwarten Zertifikat und Schlüssel gemeinsam in einer Datei mit der Endung `.p12`. Sie ist so wertvoll wie ein Passwort. Vergib beim Erzeugen ein starkes Passwort und lösche die Datei nach dem Einspielen.

**Sperren nicht vergessen.** Geht ein Laptop verloren, ist sein Zertifikat weiter gültig, bis es abläuft. Zwei Mittel helfen, am besten zusammen:

- **Kurze Laufzeiten,** etwa 90 Tage mit automatischer Erneuerung.
- Eine **Sperrliste** (certificate revocation list, CRL). Die Zertifizierungsstelle unterschreibt eine Liste ungültiger Zertifikate, und der Server prüft sie. In nginx heißt die Einstellung `ssl_crl`. Auch die Liste selbst läuft ab: Erneuerst du sie nicht rechtzeitig, weist der Server *alle* ab.

> **Vorsicht beim Webproxy:** Endet TLS auf einem Proxy, prüft dieser das Zertifikat und reicht den Namen meist in einer Kopfzeile weiter. Die Anwendung dahinter darf diese Zeile nur vom Proxy annehmen. Der Proxy muss eine gleichnamige Zeile, die von außen kommt, entfernen. Sonst schreibt sich ein Angreifer seinen Ausweis selbst.

Ein Client-Zertifikat erkennt zunächst ein *Gerät*. Ob der richtige Mensch davorsitzt, sagt es nicht, solange der Schlüssel als Datei herumliegt. An etwas, das man in der Hand hält, bindest du ihn in Abschnitt @the-yubikey-in-operation.

## Welcher Dienst darf welchen rufen? {#which-service-may-call-which}

Client-Zertifikate gibt es auch für Programme. Das Planungsbüro hat einen kleinen Dienst, der PDF-Dateien erzeugt. Die Buchhaltung schickt ihm Rechnungen. Auf derselben Maschine läuft das Bestellformular der Website, und das soll ihn nicht benutzen. Wird das Formular übernommen, könnte ein Angreifer sonst Rechnungen im Namen des Büros schreiben.

| Schutz | Entscheidet nach | Lücke |
|---|---|---|
| Firewall | Adresse und Port | Beide Programme haben dieselbe Adresse |
| gemeinsames Passwort | Kenntnis des Geheimnisses | Es wandert in Konfigurationen und Protokolle, und niemand weiß, wer es alles hat |
| Client-Zertifikat, nur geprüft | „von unserer Zertifizierungsstelle“ | **Jeder** eigene Dienst kommt hinein, auch das Formular |
| Client-Zertifikat **und** Liste erlaubter Namen | Name im Zertifikat | Aufwand: ausstellen, erneuern, sperren |

Die dritte Zeile ist der verbreitete Fehler. Das Zertifikat sagt, *wer* anruft (Authentisierung, authentication). Ob er *darf*, ist eine zweite Frage (Autorisierung, authorization), und `ssl_verify_client on` stellt sie nicht. In nginx beantwortet sie eine kurze Liste [6]:

```text {on="web, Debian 13, nginx"}
map $ssl_client_s_dn $allowed {
    default            0;
    "CN=accounting"   1;
}
```

Im `server`-Block steht dann unter `ssl_verify_client on;`:

```text {on="web, Debian 13, nginx"}
if ($allowed = 0) { return 403; }
```

Mit nginx 1.24 ausprobiert:

| Anrufer | nur `ssl_verify_client on` | dazu die Liste |
|---|---|---|
| ohne Zertifikat | 400 | 400 |
| `webshop`, gültiges Zertifikat | **200** | 403 |
| `accounting`, gültiges Zertifikat | 200 | 200 |

Die Handbuchseite von `httpd` auf OpenBSD nennt keine Einstellung für eine solche Liste. Dort entscheidet die Anwendung dahinter.

**Was die Liste nicht löst:**

- Wer die *Buchhaltung* übernimmt, hat ihren Schlüssel und darf alles, was sie darf. Der PDF-Dienst muss weiter prüfen, was er bekommt (Kapitel @untrusted-input).
- Reicht die Buchhaltung Aufträge des Formulars ungeprüft weiter, kommt es über diesen Umweg doch hinein. Der Fachbegriff heißt **verwirrter Stellvertreter** (confused deputy).
- Das Zertifikat nennt den Dienst und nicht den Menschen, der ihn gerade benutzt.

Für zwei oder drei Dienste genügen Firewall und eine solche Liste. Laufen dreißig in einem Cluster, stellt eine Software die Zertifikate aus und erneuert sie. Das zeigt Kapitel @kubernetes.

## Der YubiKey im Betrieb {#the-yubikey-in-operation}

Für diesen Abschnitt und Übungsteil E brauchst du ein Gerät. Warum ein Sicherheitsschlüssel hilft und welche Regeln im Alltag gelten, steht in Abschnitt @yubikey-keys-you-can-touch.

Alle Schlüssel dieses Kapitels sind bisher Dateien, und Dateien lassen sich kopieren. Auf einem YubiKey liegen sie so, dass sie das Gerät nicht verlassen.

> **Vorsicht:** Die Befehle in diesem Abschnitt liefen nicht auf einem echten Gerät. Probiere sie zuerst mit einem leeren Schlüssel aus.

### Ein Gerät, mehrere Funktionen

Ein YubiKey der Serie 5 enthält mehrere voneinander getrennte Anwendungen, jede mit eigener PIN [2]. Die günstigere *Security Key Series* beschränkt sich im Wesentlichen auf FIDO.

| Anwendung | Wofür | PIN ab Werk |
|---|---|---|
| **FIDO2** | Anmeldung im Web, Passkeys, SSH | keine, du legst sie fest |
| **PIV** (Personal Identity Verification) | Zertifikate wie auf einer Chipkarte: Client-Zertifikate aus Abschnitt @client-certificates-the-visitor-shows-an-id-too, Windows-Anmeldung | `123456`, zum Entsperren (PUK, PIN unblocking key) `12345678` |
| **OpenPGP** | private GPG-Schlüssel aus Abschnitt @gpg-protecting-files-and-email | `123456`, für Verwaltung `12345678` |
| **OATH** (Initiative for Open Authentication) | Einmalcodes (one-time passwords, OTP) wie in einer Authenticator-App | keine |

Ändere die voreingestellten PINs, bevor du eine Funktion benutzt. Das Programm `ykman` erledigt das:

```console {on="Debian 13, YubiKey"}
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

OpenSSH unterstützt FIDO2 seit Version 8.2, die PIN-Abfrage im folgenden Beispiel seit 8.4 [3]. Du erzeugst einen Schlüssel mit der Endung `-sk`:

```console {on="admin, Debian 13, YubiKey"}
$ ssh-keygen -t ed25519-sk -O verify-required -C "jonas@yubikey-1"
$ ssh-copy-id -i ~/.ssh/id_ed25519_sk.pub jonas@10.10.10.1
```

`verify-required` verlangt bei jeder Anmeldung PIN *und* Berührung. In `~/.ssh` liegt danach zwar eine Datei `id_ed25519_sk`, sie ist aber nur ein Verweis. Ohne das Gerät ist sie wertlos. Mit `-O resident` speichert der YubiKey auch diesen Verweis. Du kannst ihn dann an einem fremden Rechner mit `ssh-keygen -K` zurückholen, ein Dieb mit deiner PIN allerdings auch.

Der Server kann beides erzwingen. Trage dazu in `/etc/ssh/sshd_config` ein:

```text {on="fw, OpenBSD 8.0, SSH"}
PubkeyAuthOptions verify-required
```

Prüfe vorher, ob alle Schlüssel in `authorized_keys` von einem Sicherheitsschlüssel stammen. Gewöhnliche Schlüssel kennen keine PIN, darum betrifft die Einstellung nur die mit `-sk`. Willst du gewöhnliche ganz ausschließen, entferne sie aus der Datei.

> **macOS:** Das mitgelieferte `ssh` von Apple kann mit diesen Schlüsseln nicht umgehen. Installiere OpenSSH mit `brew install openssh` und achte darauf, dass das Verzeichnis von Homebrew im `PATH` vorne steht. `which ssh-keygen` zeigt, welches Programm du benutzt [3].

### GPG-Schlüssel auf dem YubiKey

Mit `gpg --edit-key jonas@office.example` und dem Befehl `keytocard` verschiebst du einen privaten Schlüssel auf das Gerät. *Verschiebst* ist wörtlich gemeint: Nach dem Speichern liegt er nicht mehr auf der Festplatte und lässt sich vom YubiKey nicht zurückholen. Sichere ihn vorher mit `gpg --armor --export-secret-keys` auf einen Datenträger, den du verschlossen aufbewahrst. Sonst sind mit dem Gerät auch alle verschlüsselten Dateien verloren.

Anders als FIDO2 verlangt die OpenPGP-Anwendung ab Werk keine Berührung [4]. Solange das Gerät steckt und die PIN eingegeben ist, könnte ein Schadprogramm es unbemerkt benutzen. Schalte die Berührung für Signatur und Entschlüsselung ein:

```console {on="Debian 13, YubiKey"}
$ ykman openpgp keys set-touch sig on
$ ykman openpgp keys set-touch enc on
```

## Ein Verzeichnis für Schlüssel und Zertifikate {#a-register-of-keys-and-certificates}

Der dritte Eintrag aus der Geschichte am Anfang wäre in einer Liste sofort aufgefallen. Führe sie wie das Bestandsverzeichnis aus Kapitel @nmap, eine Zeile je Schlüssel:

| Schlüssel oder Zertifikat | Wem gehört es? | Wo eingetragen? | Gilt bis | Bei Verlust |
|---|---|---|---|---|
| SSH `jonas@admin` | Jonas | `fw`, `web` | jährlich geprüft | Zeile aus `authorized_keys` entfernen |
| Zertifikat `web.lab.example` | Jonas, Vertretung Mira | `web` | 24.01.2027 | neu ausstellen |
| Client-Zertifikat `jonas` | Jonas | Notebook | 25.03.2027 | auf die Sperrliste setzen |
| Lab-CA | Jonas | verschlüsselter Datenträger im Schrank | 25.12.2027 | alle Client-Zertifikate neu ausstellen |

In die Liste kommen Namen und Orte, nie die privaten Schlüssel selbst. Die Spalte *Gilt bis* gehört zusätzlich in einen Kalender, den mehr als eine Person liest. Das Ablaufdatum einer Datei zeigt `openssl`:

```console {on="Debian 13, OpenSSL"}
$ openssl x509 -noout -enddate -in certificate.pem
```

Mit `-checkend 1209600` antwortet derselbe Befehl, ob das Zertifikat in 14 Tagen noch gilt. So wird daraus eine Prüfung, die ein Skript jede Nacht erledigt.

## Übung: Schlüssel statt Passwort, Ausweis statt Vertrauen

**Teil A: SSH umstellen (30 Minuten).** Stelle den Zugang von `admin` zu `fw` nach Abschnitt @ssh-remote-access-with-a-key auf Schlüssel um. Lege vorher einen Sicherungspunkt an. Führe anschließend diese drei Nachweise:

| Nr. | Versuch | Erwartung |
|---|---|---|
| 1 | Anmeldung mit Schlüssel | gelingt |
| 2 | `ssh -o PubkeyAuthentication=no jonas@10.10.10.1` | wird abgelehnt, ohne nach einem Passwort zu fragen |
| 3 | `ssh root@10.10.10.1` | wird abgelehnt |

Nachweis 1 ist die Gegenprobe. Ohne ihn wüsstest du bei Nachweis 2 nur, dass *niemand* mehr hineinkommt.

**Teil B: Zertifikat erzeugen und prüfen (20 Minuten).** Erzeuge auf `web` ein eigenes Zertifikat und starte damit einen kleinen Testserver:

```console {on="web, Debian 13, OpenSSL"}
$ openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 30 \
    -subj /CN=web.lab.example \
    -addext "subjectAltName=DNS:web.lab.example,IP:10.10.30.10" \
    -keyout key.pem -out certificate.pem
$ openssl s_server -accept 8443 -key key.pem -cert certificate.pem -www
```

Öffne auf `web` ein zweites Fenster und trage `10.10.30.10 web.lab.example` in `/etc/hosts` ein. Rufe die Seite dreimal auf und erkläre die Unterschiede:

```console {on="admin, Debian 13"}
$ curl https://web.lab.example:8443/
$ curl --cacert certificate.pem https://web.lab.example:8443/
$ curl --cacert certificate.pem https://localhost:8443/
```

**Teil C: Beide Seiten weisen sich aus (30 Minuten).** Du baust auf `web` eine kleine Zertifizierungsstelle und stellst Jonas ein Client-Zertifikat aus:

```console {on="web, Debian 13, OpenSSL"}
$ openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 365 \
    -subj /CN=Lab-CA -keyout ca.key -out ca.pem
$ openssl req -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes \
    -subj /CN=jonas -keyout jonas.key -out jonas.csr
$ printf 'basicConstraints=CA:FALSE\nkeyUsage=digitalSignature\nextendedKeyUsage=clientAuth\n' > client.ext
$ openssl x509 -req -in jonas.csr -CA ca.pem -CAkey ca.key -CAcreateserial \
    -days 90 -extfile client.ext -out jonas.pem
```

Der zweite Befehl erzeugt einen *Antrag* (`.csr`), der vierte unterschreibt ihn. Die Zeile `extendedKeyUsage=clientAuth` legt fest, dass Jonas sich damit als Client ausweisen darf, aber keinen Server betreiben kann. Im echten Betrieb erzeugt Jonas Schlüssel und Antrag auf *seinem* Gerät und schickt dir nur den Antrag. Der Schlüssel der Zertifizierungsstelle bekommt dann eine Passphrase und liegt nicht auf dem Webserver.

Starte den Testserver aus Teil B neu, diesmal mit Pflicht zum Client-Zertifikat:

```console {on="web, Debian 13, OpenSSL"}
$ openssl s_server -accept 8443 -key key.pem -cert certificate.pem \
    -CAfile ca.pem -Verify 1 -verify_return_error -www
```

Erzeuge als Fälschung noch ein selbst signiertes Zertifikat, das ebenfalls auf `jonas` lautet, und rufe die Seite dreimal auf:

```console {on="web, Debian 13, OpenSSL"}
$ openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 30 \
    -subj /CN=jonas -keyout forged.key -out forged.pem
$ curl --cacert certificate.pem https://web.lab.example:8443/
$ curl --cacert certificate.pem --cert jonas.pem  --key jonas.key  https://web.lab.example:8443/
$ curl --cacert certificate.pem --cert forged.pem --key forged.key https://web.lab.example:8443/
```

**Teil D: Ausweisen und dürfen (45 Minuten).** Stelle auf `web` mit den Befehlen aus Teil C zwei weitere Client-Zertifikate aus, für `accounting` und `webshop`. Lege eine Datei `ca.cnf` an, mit der die Zertifizierungsstelle eine Sperrliste führt:

```text {on="web, Debian 13, OpenSSL" file="ca.cnf"}
[ca]
default_ca = lab
[lab]
database         = index.txt
crlnumber        = crlnumber
certificate      = ca.pem
private_key      = ca.key
default_md       = sha256
default_crl_days = 30
```

Lege dann die beiden Dateien an, die sie nennt, und die erste Liste:

```console {on="web, Debian 13, OpenSSL"}
$ touch index.txt && echo 01 > crlnumber
$ openssl ca -config ca.cnf -gencrl -out ca.crl
```

Kopiere `certificate.pem`, `key.pem`, `ca.pem` und `ca.crl` nach `/etc/nginx/lab/` und schreibe `/etc/nginx/conf.d/pdf.conf`. Die Datei beginnt mit dem Block `map` aus Abschnitt @which-service-may-call-which. Danach folgt:

```text {on="web, Debian 13, nginx"}
server {
    listen 10.10.30.10:8444 ssl;
    ssl_certificate        /etc/nginx/lab/certificate.pem;
    ssl_certificate_key    /etc/nginx/lab/key.pem;
    ssl_client_certificate /etc/nginx/lab/ca.pem;
    ssl_crl                /etc/nginx/lab/ca.crl;
    ssl_verify_client      on;
    # if ($allowed = 0) { return 403; }
    location / { return 200 "PDF for $ssl_client_s_dn\n"; }
}
```

Prüfe mit `nginx -t` und starte mit `systemctl start nginx`. Rufe den Dienst dreimal auf: ohne Zertifikat, als `webshop` und als `accounting`. Entferne dann das `#` vor der Zeile mit `if`, lade neu und wiederhole alle drei Aufrufe. Notiere sechs Ergebnisse. Zum Schluss sperrst du das Zertifikat der Buchhaltung und erneuerst die Liste:

```console {on="web, Debian 13, OpenSSL"}
$ openssl ca -config ca.cnf -revoke accounting.pem
$ openssl ca -config ca.cnf -gencrl -out ca.crl
```

Kopiere `ca.crl` wieder nach `/etc/nginx/lab/` und lade nginx neu. Was bekommt die Buchhaltung jetzt? Stelle ihr ein *neues* Zertifikat auf denselben Namen aus und versuche es noch einmal.

**Teil E: Mit YubiKey (freiwillig, 20 Minuten).** Lege auf deinem eigenen Rechner einen SSH-Schlüssel nach Abschnitt @the-yubikey-in-operation an und trage ihn auf `fw` ein. Weise drei Dinge nach: Die Anmeldung gelingt mit Gerät, sie scheitert ohne Gerät, und sie scheitert, wenn du es nicht berührst.

**Teil F: Aufräumen (15 Minuten).** Lege das Verzeichnis aus Abschnitt @a-register-of-keys-and-certificates für dein Labor an. Trage alles ein, was in den Teilen A bis E entstanden ist. Prüfe dann mit `-checkend`, welches Zertifikat in 60 Tagen noch gilt.

<details>
<summary>Lösungshinweise</summary>

**Teil B:** Der erste Aufruf scheitert, weil der Aussteller unbekannt ist. Der zweite gelingt, weil du das Zertifikat ausdrücklich als vertrauenswürdig angegeben hast und der Name passt. Der dritte scheitert, obwohl es *derselbe* Server mit *demselben* Zertifikat ist: `localhost` steht nicht in der Liste der Namen. Genau diese Prüfung verhindert, dass sich ein fremder Server mit einem echten, aber anderen Zertifikat ausweist.

**Teil C:** Der erste Aufruf endet mit `certificate required`, der zweite gelingt, der dritte endet mit `unknown ca`. Der *Name* im Zertifikat hilft dem Fälscher nicht. Entscheidend ist, wer unterschrieben hat. Auf der Seite des zweiten Aufrufs findest du die Angaben `Issuer: CN=Lab-CA` und `Subject: CN=jonas`. Zwei Meldungen lohnen den Vergleich: Bei TLS 1.3 erscheint der Fehler erst beim Lesen der Antwort, weil der Client seinen Teil des Verbindungsaufbaus schon für abgeschlossen hält. nginx beendet die Verbindung nicht hart, sondern antwortet mit dem Fehler 400 und dem Hinweis `No required SSL certificate was sent`.

**Teil D:** Die sechs Ergebnisse stehen in der Tabelle in Abschnitt @which-service-may-call-which. Nach dem Sperren bekommt die Buchhaltung den Fehler 400, denn nginx lehnt schon das Zertifikat ab. Das neue Zertifikat wird mit 200 angenommen: Gesperrt ist die Seriennummer, nicht der Name. Für die Praxis heißt das: Willst du einen Dienst ganz aussperren, nimm ihn aus der Liste. Ist nur sein Schlüssel verloren, sperre das Zertifikat. Beende nginx danach mit `systemctl stop nginx`.

**Teil F:** Das Zertifikat aus Teil B gilt 30 Tage, der Befehl meldet dafür `Certificate will expire`. Das Client-Zertifikat aus Teil C gilt 90 Tage und besteht die Prüfung. Vergiss in der Liste `forged.pem` nicht: Auch Übungsreste gehören eingetragen oder gelöscht.

</details>

### So prüfst du deine Lösung

- Alle drei Nachweise aus Teil A haben das erwartete Ergebnis.
- Dein privater Schlüssel ist durch eine Passphrase geschützt.
- Du kannst für jeden der drei Aufrufe in Teil B sagen, welche der vier Prüfungen aus Abschnitt @tls-how-does-the-browser-know-who-it-is-talking-to gelungen oder gescheitert ist.
- In Teil C gelingt genau einer der drei Aufrufe, und du kannst begründen, warum.
- In Teil D kommt `webshop` ohne die Liste hinein und mit ihr nicht mehr.
- Zu jedem Eintrag in `authorized_keys` gibt es eine Zeile im Verzeichnis.

## Zusammenfassung

- SSH-Schlüssel ersetzen Passwörter. Vergleiche den Fingerabdruck des Servers beim ersten Mal.
- Passwörter schaltest du erst ab, wenn die Anmeldung mit Schlüssel nachweislich gelingt.
- Zertifikate erneuern sich am besten von selbst. Vergessene sind eine häufige Ausfallursache.
- Mit Client-Zertifikaten weist sich auch der Besucher aus. Sie brauchen eine eigene Zertifizierungsstelle und einen Plan zum Sperren.
- Ein gültiges Zertifikat sagt, wer anruft. Ob er darf, entscheidet eine Liste.
- Ein YubiKey bewahrt SSH-Schlüssel, Zertifikate und GPG-Schlüssel so auf, dass sie niemand kopieren kann.
- Zu jedem Schlüssel gehören ein Name, ein Ort und ein Ende.

### Kontrollfragen

1. Ein Kollege verlässt das Büro. Alle Passwörter werden geändert. Was wurde womöglich vergessen?
2. Warum nimmst du für Client-Zertifikate eine eigene Zertifizierungsstelle und nicht Let's Encrypt?
3. SSH meldet `REMOTE HOST IDENTIFICATION HAS CHANGED`. Was tust du, bevor du den alten Eintrag löschst?
4. Alle Clients werden seit heute Nacht abgewiesen, obwohl ihre Zertifikate noch gelten. Woran kann es liegen?
5. Ein interner Dienst verlangt ein Client-Zertifikat deiner eigenen Zertifizierungsstelle. Wer kommt hinein?

<details>
<summary>Antworten</summary>

1. Seine SSH-Schlüssel in den Dateien `authorized_keys`. Dazu kommen Zugänge zu Diensten, die nicht am zentralen Passwort hängen. Auch sein Client-Zertifikat und sein Sicherheitsschlüssel müssen gesperrt werden.
2. Der Server lässt jeden herein, dessen Zertifikat die eingetragene Stelle unterschrieben hat. Bei einer öffentlichen Stelle wären das beliebige Fremde.
3. Klären, ob der Server neu installiert wurde, und den Fingerabdruck an seiner Konsole vergleichen. Stimmt er nicht, sprichst du mit einem anderen.
4. Vermutlich ist die Sperrliste abgelaufen. Der Server kann dann nicht mehr prüfen, was gesperrt ist, und weist alle ab.
5. Jeder, dem du je ein Zertifikat ausgestellt hast, solange es gilt. Wer nur bestimmte Anrufer will, braucht zusätzlich eine Liste erlaubter Namen.

</details>

### Neue Begriffe

SSH-Schlüssel, Client-Zertifikat, Gegenseitiges TLS, Sperrliste, Autorisierung, Verwirrter Stellvertreter. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Der Zugang zu deinem Labor hängt jetzt an Schlüsseln. Was über die Leitungen geht, hast du bisher nur vermutet. Kapitel @traffic-analysis zeigt dir, wie du den Verkehr mitschneidest und liest.

## Quellen {-}

1. OpenBSD-Handbuchseite httpd.conf(5), <https://man.openbsd.org/httpd.conf>
2. Yubico: YubiKey Technical Manual, Protocols and Applications, <https://docs.yubico.com/hardware/yubikey/yk-tech-manual/yk5-apps.html>
3. Yubico: Securing SSH Authentication with FIDO2 Security Keys, <https://developers.yubico.com/SSH/Securing_SSH_with_FIDO2.html>
4. Yubico: YubiKey Manager CLI Guide, OpenPGP Commands, <https://docs.yubico.com/software/yubikey/tools/ykman/OpenPGP_Commands.html>
5. Let's Encrypt: Ending TLS Client Authentication Certificate Support in 2026, <https://letsencrypt.org/2025/05/14/ending-tls-client-authentication.html>
6. nginx: Module ngx_http_ssl_module und ngx_http_map_module, <https://nginx.org/en/docs/http/ngx_http_ssl_module.html>

<!-- translated from 6302bed0528d556988e33e55bdf6d20ab09a30b8 -->
