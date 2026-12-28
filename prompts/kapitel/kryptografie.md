# Kryptografie verstehen und anwenden

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du die Herkunft einer Datei prüfen, ein
  Zertifikat und eine Zertifikatswarnung beurteilen und entscheiden, wann GPG oder ein
  Sicherheitsschlüssel die richtige Wahl ist.
- **Prerequisites:** Kapitel @netzwerk-und-kommandozeile. Für die Übungen genügt dein eigener
  Rechner. Teil C braucht das Programm GPG, Teil D ein Konto, das Passkeys oder
  Sicherheitsschlüssel annimmt.

## Opening scene
The office pays an invoice that looks as always, only the account number is new.
Somebody had access to a mailbox and changed the real invoice. Confidentiality was not
the problem; integrity and authenticity were.

## Outline and content
- Die geänderte Kontonummer
- Die Bausteine
  - Hashfunktion: der Fingerabdruck
    With the command for each system.
  - Symmetrische Verschlüsselung: ein Schlüssel für beide
  - Asymmetrische Verschlüsselung: zwei Schlüssel, die zusammengehören
  - Digitale Signatur: Herkunft und Unversehrtheit
    With `signify`. Updates of the operating system work the same way.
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
    Including the self-signed certificate of the own router.
- GPG: Dateien und E-Mails schützen
  A short note under the heading marks the section as skippable on a first reading and names the
  exercise part belonging to it.
  - Ein Schlüsselpaar anlegen
  - Der schwierige Teil: Wem gehört dieser Schlüssel?
    The fingerprint.
  - Verschlüsseln und entschlüsseln
    Also signing.
  - Was GPG bei E-Mails nicht leistet
    What it does not hide.
- YubiKey: Schlüssel zum Anfassen
  Only what everybody needs: why a device beats a file. Web sign-in needs FIDO2 only.
  - Warum Phishing daran scheitert
    FIDO2 and passkeys.
  - Regeln für den Alltag
    Always two devices. Points to chapter @schluessel-und-zertifikate for the rest.
- Passwörter aufbewahren
  Argon2id, salt.
- Wo dir die Bausteine wieder begegnen
  A table: SSH, VPN, Wi-Fi, disk encryption, client certificates, each with its section. Three
  questions to ask about every key.
- Was Kryptografie nicht kann
- Übung: Echt oder nicht?

## Figures
- `vertrauenskette.svg`: Vertrauenskette vom Serverzertifikat über die Zwischenstelle zur
  Wurzelstelle. Caption: „Der Browser prüft die Unterschriften von unten nach oben, bis er bei
  einer Stelle ankommt, der er schon vertraut.“
- `tls-ablauf.svg`: Ablauf einer TLS-Verbindung mit der Grenze zwischen lesbarem und
  verschlüsseltem Teil. Caption: „Ablauf bei TLS 1.3. Ab der Antwort des Servers ist fast alles
  verschlüsselt. Lesbar bleibt meist der Name der Website.“
- `fido2.svg`: Links wird ein Einmalcode von einer Phishing-Seite weitergereicht, rechts
  verweigert der Sicherheitsschlüssel die Unterschrift für den falschen Namen. Caption: „Ein
  Code lässt sich weiterreichen. Eine FIDO2-Unterschrift gilt nur für den echten Namen.“

## Exercise
Runs on the reader's own computer. Part C plays two people with two GPG folders (`--homedir`).

- Teil A: Ein Download auf dem Prüfstand (15 Minuten)
- Teil B: Zwei Zertifikate (15 Minuten)
- Teil C: Signieren und fälschen (25 Minuten, zu Abschnitt @gpg-dateien-und-e-mails-schützen)
- Teil D: Ein Konto ohne Phishing (20 Minuten)

## Take care
No SSH, no own CA and no client certificates here; they are in chapter
@schluessel-und-zertifikate. The sign-in with a security key was checked only against documents,
not with a device. Say so.

## Tests
- `debian.sh`: checksums, signatures with signify, a certificate as shown, GPG with two people and
  the exercise with a changed bill. Not covered: the YubiKey, the certificate of a site on the
  internet, mail programs.

## New terms
Symmetrische Verschlüsselung (symmetric encryption), Asymmetrische Verschlüsselung (asymmetric
encryption), Hashfunktion (hash function), Salt (salt), Digitale Signatur (digital signature),
Zertifikat (certificate), Zertifizierungsstelle (certificate authority, CA), Vertrauenskette
(chain of trust), SNI (Server Name Indication), TLS (Transport Layer Security),
Man-in-the-Middle-Angriff (man-in-the-middle attack), GPG (GNU Privacy Guard), OpenPGP,
Fingerabdruck (fingerprint), Widerrufszertifikat (revocation certificate), S/MIME,
Sicherheitsschlüssel (security key), YubiKey, FIDO2.

## Sources
- OpenBSD-Handbuchseite signify(1), <https://man.openbsd.org/signify.1>
- OpenSSH: Post-Quantum Cryptography, <https://www.openssh.org/pq.html>
- BSI: Technische Richtlinie TR-02102, Kryptographische Verfahren: Empfehlungen und Schlüssellängen, Version 2026-01, <https://www.bsi.bund.de>
- Yubico: YubiKey Technical Manual, Firmware Overview, <https://docs.yubico.com/hardware/yubikey/yk-tech-manual/yk5-firmware-overview.html>
- OWASP: Password Storage Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html>
