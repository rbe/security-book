# Kryptografie verstehen und anwenden

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du ein TLS-Zertifikat prüfen, einen
  SSH-Zugang auf Schlüssel umstellen, ohne dich auszusperren, und entscheiden, wann
  Client-Zertifikate, GPG oder ein Sicherheitsschlüssel die richtige Wahl sind.
- **Prerequisites:** Kapitel @netzwerk-und-kommandozeile. Für die Übungen brauchst du die Labormaschinen
  `admin`, `fw` und `web` aus Kapitel @labor, am Anfang von Teil III. Für Teil F der Übung brauchst du zusätzlich einen YubiKey oder
  einen anderen FIDO2-Schlüssel. Er ist freiwillig.

## Opening scene
The office pays an invoice that looks as always, only the account number is new.
Somebody had access to a mailbox and changed the real invoice. Confidentiality was not
the problem; integrity and authenticity were.

## Outline and content
- Die geänderte Kontonummer
- Die Bausteine
  - Hashfunktion: der Fingerabdruck
  - Symmetrische Verschlüsselung: ein Schlüssel für beide
  - Asymmetrische Verschlüsselung: zwei Schlüssel, die zusammengehören
  - Digitale Signatur: Herkunft und Unversehrtheit
    With `signify`.
  - Welcher Baustein für welche Aufgabe?
    A table.
  - Und Quantencomputer?
    Post-quantum methods in brief, BSI TR-02102.
- TLS: Woher weiß der Browser, mit wem er spricht?
  - Das Zertifikat
    Chain of trust, and what the browser checks.
  - Der Ablauf
    What stays readable.
  - Ein Zertifikat ansehen
    With `openssl`.
  - Warnungen richtig lesen
  - Eigene Zertifikate
  - Client-Zertifikate: Auch der Besucher weist sich aus
    Own CA, `httpd` on OpenBSD, limits and revocation.
- SSH: Fernzugang mit Schlüssel
  - Der Server weist sich aus
    The host key.
  - Du weist dich aus
    Keys instead of passwords without locking yourself out. Leave a second session open.
  - Schlüssel verwalten
- GPG: Dateien und E-Mails schützen
  A short note under the heading marks the section as skippable on a first reading and names
  the exercise part belonging to it.
  - Ein Schlüsselpaar anlegen
  - Der schwierige Teil: Wem gehört dieser Schlüssel?
    The fingerprint.
  - Verschlüsseln und entschlüsseln
    Also signing.
  - Was GPG bei E-Mails nicht leistet
    What it does not hide.
- YubiKey: Schlüssel zum Anfassen
  The same note as in 5.5, but the introduction and the part on phishing stay required,
  because chapter @systeme-haerten refers to them.
  - Warum Phishing daran scheitert
    FIDO2 and passkeys.
  - Ein Gerät, mehrere Funktionen
    The applications and their factory PINs.
  - SSH mit Sicherheitsschlüssel
    `ed25519-sk`.
  - GPG-Schlüssel auf dem YubiKey
  - Regeln für den Alltag
    Always two devices.
- Passwörter aufbewahren
  Argon2id, salt.
- Was Kryptografie nicht kann
- Übung: Schlüssel statt Passwort, Ausweis statt Vertrauen

## Figures
- `vertrauenskette.svg`: Vertrauenskette vom Serverzertifikat
  über die Zwischenstelle zur Wurzelstelle. Caption: „Der Browser prüft die
  Unterschriften von unten nach oben, bis er bei einer Stelle ankommt, der er
  schon vertraut.“
- `tls-ablauf.svg`: Ablauf einer TLS-Verbindung mit der Grenze
  zwischen lesbarem und verschlüsseltem Teil. Caption: „Ablauf bei TLS 1.3. Ab
  der Antwort des Servers ist fast alles verschlüsselt. Lesbar bleibt meist der
  Name der Website.“
- `client-zertifikat.svg`: Gegenseitiges TLS: Server und Client
  zeigen jeweils ihr Zertifikat, bevor die Anwendung erreichbar ist. Caption:
  „Ohne gültiges Client-Zertifikat kommt es gar nicht erst zu einer Anfrage an
  die Anwendung.“
- `fido2.svg`: Links wird ein Einmalcode von einer
  Phishing-Seite weitergereicht, rechts verweigert der Sicherheitsschlüssel die
  Unterschrift für den falschen Namen. Caption: „Ein Code lässt sich
  weiterreichen. Eine FIDO2-Unterschrift gilt nur für den echten Namen.“

## Exercise
Part D tests the client certificate against a forged one.

- Teil A: SSH umstellen (30 Minuten)
- Teil B: Zertifikat erzeugen und prüfen (20 Minuten)
- Teil C: Ein echtes Zertifikat (10 Minuten)
- Teil D: Beide Seiten weisen sich aus (30 Minuten)
- Teil E: Signieren und fälschen (20 Minuten, zu Abschnitt @gpg-dateien-und-e-mails-schützen)
- Teil F: Mit YubiKey (freiwillig, 20 Minuten)

## Take care
The YubiKey commands were checked only against the manuals, not with a device. Say so.

## New terms
Symmetrische Verschlüsselung (symmetric encryption), Asymmetrische Verschlüsselung
(asymmetric encryption), Hashfunktion (hash function), Salt (salt), Digitale Signatur
(digital signature), Zertifikat (certificate), Zertifizierungsstelle (certificate
authority, CA), Vertrauenskette (chain of trust), SNI (Server Name Indication), TLS (Transport Layer Security), SSH-Schlüssel
(SSH key), Man-in-the-Middle-Angriff (man-in-the-middle attack), Client-Zertifikat (client
certificate), Gegenseitiges TLS (mutual TLS, mTLS), Sperrliste (certificate revocation list,
CRL), GPG (GNU Privacy Guard), OpenPGP, Fingerabdruck (fingerprint), Widerrufszertifikat
(revocation certificate), S/MIME, Sicherheitsschlüssel (security key), YubiKey, FIDO2.

## Sources
- OpenSSH: Post-Quantum Cryptography, <https://www.openssh.org/pq.html>
- BSI: Technische Richtlinie TR-02102, Kryptographische Verfahren: Empfehlungen und Schlüssellängen, Version 2026-01, <https://www.bsi.bund.de>
- OWASP: Password Storage Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html>
- OpenBSD-Handbuchseite signify(1), <https://man.openbsd.org/signify.1>
- OpenBSD-Handbuchseite httpd.conf(5), <https://man.openbsd.org/httpd.conf>
- Yubico: YubiKey Technical Manual, Protocols and Applications, <https://docs.yubico.com/hardware/yubikey/yk-tech-manual/yk5-apps.html>
- Yubico: Securing SSH Authentication with FIDO2 Security Keys, <https://developers.yubico.com/SSH/Securing_SSH_with_FIDO2.html>
- Yubico: YubiKey Technical Manual, Firmware Overview, <https://docs.yubico.com/hardware/yubikey/yk-tech-manual/yk5-firmware-overview.html>
- Yubico: YubiKey Manager CLI Guide, OpenPGP Commands, <https://docs.yubico.com/software/yubikey/tools/ykman/OpenPGP_Commands.html>
