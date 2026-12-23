# Chapter 5: Kryptografie verstehen und anwenden

Use this together with `../03-kapitel.md`, which holds the goal, the house style, the
lab, the rules and the checks for every chapter.

- **File:** `chapters/05-kryptografie/content/05-kryptografie.md`
- **Learning goal (as printed):** Nach diesem Kapitel kannst du ein TLS-Zertifikat
  prüfen, einen SSH-Zugang auf Schlüssel umstellen, ohne dich auszusperren, und
  entscheiden, wann Client-Zertifikate, GPG oder ein Sicherheitsschlüssel die
  richtige Wahl sind.
- **Prerequisites (as printed):** Kapitel 2 und 4. Für die Übungen brauchst du die
  Labormaschinen `admin`, `fw` und `web`. Für Teil F der Übung brauchst du
  zusätzlich einen YubiKey oder einen anderen FIDO2-Schlüssel. Er ist
  freiwillig.
- **Length in the first edition:** about 5,900 words

## Opening scene
The office pays an invoice that looks as always, only the account number is new.
Somebody had access to a mailbox and changed the real invoice. Confidentiality was not
the problem; integrity and authenticity were.

## What the chapter must cover
- Hash, symmetric and asymmetric encryption, digital signature with `signify`, a
  table of building blocks per task, post-quantum methods in brief, BSI TR-02102.
- TLS: certificate, chain of trust, what the browser checks, what stays readable,
  reading a certificate with `openssl`, reading warnings, own certificates.
- Client certificates: own CA, `httpd` on OpenBSD, limits and revocation.
- SSH: the host key, keys instead of passwords without locking yourself out,
  managing keys. Leave a second session open.
- GPG: key pair, fingerprint, encrypt, decrypt and sign, what it does not hide.
- YubiKey: why phishing fails with FIDO2, passkeys, the applications and their
  factory PINs, SSH with `ed25519-sk`, GPG on the device, always two devices.
- Mark 5.5 (GPG) and 5.6 (YubiKey) as skippable on a first reading, in a short note
  under each heading that names the exercise part belonging to it. In 5.6 the
  introduction and the part on phishing stay required, because chapter 15 refers to them.
- Storing passwords (Argon2id, salt) and what cryptography cannot do.

## Outline
- 5.1 Die geänderte Kontonummer
- 5.2 Die Bausteine
  - Hashfunktion: der Fingerabdruck
  - Symmetrische Verschlüsselung: ein Schlüssel für beide
  - Asymmetrische Verschlüsselung: zwei Schlüssel, die zusammengehören
  - Digitale Signatur: Herkunft und Unversehrtheit
  - Welcher Baustein für welche Aufgabe?
  - Und Quantencomputer?
- 5.3 TLS: Woher weiß der Browser, mit wem er spricht?
  - Das Zertifikat
  - Der Ablauf
  - Ein Zertifikat ansehen
  - Warnungen richtig lesen
  - Eigene Zertifikate
  - Client-Zertifikate: Auch der Besucher weist sich aus
- 5.4 SSH: Fernzugang mit Schlüssel
  - Der Server weist sich aus
  - Du weist dich aus
  - Schlüssel verwalten
- 5.5 GPG: Dateien und E-Mails schützen
  - Ein Schlüsselpaar anlegen
  - Der schwierige Teil: Wem gehört dieser Schlüssel?
  - Verschlüsseln und entschlüsseln
  - Was GPG bei E-Mails nicht leistet
- 5.6 YubiKey: Schlüssel zum Anfassen
  - Warum Phishing daran scheitert
  - Ein Gerät, mehrere Funktionen
  - SSH mit Sicherheitsschlüssel
  - GPG-Schlüssel auf dem YubiKey
  - Regeln für den Alltag
- 5.7 Passwörter aufbewahren
- 5.8 Was Kryptografie nicht kann
- 5.9 Übung: Schlüssel statt Passwort, Ausweis statt Vertrauen
- 5.10 Zusammenfassung

## Figures
- `vertrauenskette.svg` (Abbildung 5.1): Vertrauenskette vom Serverzertifikat
  über die Zwischenstelle zur Wurzelstelle. Caption: „Der Browser prüft die
  Unterschriften von unten nach oben, bis er bei einer Stelle ankommt, der er
  schon vertraut.“
- `tls-ablauf.svg` (Abbildung 5.2): Ablauf einer TLS-Verbindung mit der Grenze
  zwischen lesbarem und verschlüsseltem Teil. Caption: „Ablauf bei TLS 1.3. Ab
  der Antwort des Servers ist fast alles verschlüsselt. Lesbar bleibt meist der
  Name der Website.“
- `client-zertifikat.svg` (Abbildung 5.3): Gegenseitiges TLS: Server und Client
  zeigen jeweils ihr Zertifikat, bevor die Anwendung erreichbar ist. Caption:
  „Ohne gültiges Client-Zertifikat kommt es gar nicht erst zu einer Anfrage an
  die Anwendung.“
- `fido2.svg` (Abbildung 5.4): Links wird ein Einmalcode von einer
  Phishing-Seite weitergereicht, rechts verweigert der Sicherheitsschlüssel die
  Unterschrift für den falschen Namen. Caption: „Ein Code lässt sich
  weiterreichen. Eine FIDO2-Unterschrift gilt nur für den echten Namen.“

## Exercise
Six parts: SSH keys, own certificate, a real certificate, client certificate
against a forged one, sign and forge with GPG, YubiKey (optional).

Parts as printed: Teil A: SSH umstellen (30 Minuten); Teil B: Zertifikat erzeugen und prüfen (20 Minuten); Teil C: Ein echtes Zertifikat (10 Minuten); Teil D: Beide Seiten weisen sich aus (30 Minuten); Teil E: Signieren und fälschen (20 Minuten, zu Abschnitt 5.5); Teil F: Mit YubiKey (freiwillig, 20 Minuten).

## Take care
The YubiKey commands were checked only against the manuals, not with a device. Say so.

## New terms
Symmetrische Verschlüsselung (symmetric encryption), Asymmetrische
Verschlüsselung (asymmetric encryption), Hashfunktion (hash function), Salt
(salt), Digitale Signatur (digital signature), Zertifikat (certificate),
Zertifizierungsstelle (certificate authority), Vertrauenskette (chain of trust),
TLS (Transport Layer Security), SSH-Schlüssel (SSH key),
Man-in-the-Middle-Angriff (man-in-the-middle attack), Client-Zertifikat (client
certificate), Gegenseitiges TLS (mutual TLS, mTLS), Sperrliste (certificate
revocation list, CRL), GPG (GNU Privacy Guard), OpenPGP (OpenPGP), Fingerabdruck
(fingerprint), Widerrufszertifikat (revocation certificate), S/MIME (S/MIME),
Sicherheitsschlüssel (security key), YubiKey (YubiKey), FIDO2 (FIDO2), Passkey
(passkey).

## Sources of the first edition
Open each one again and check whether there is a newer version.

- OpenSSH: Post-Quantum Cryptography, <https://www.openssh.org/pq.html>
- BSI: Technische Richtlinie TR-02102, Kryptographische Verfahren: Empfehlungen und Schlüssellängen, Version 2026-01, <https://www.bsi.bund.de>
- OWASP: Password Storage Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html>
- OpenBSD-Handbuchseite signify(1), <https://man.openbsd.org/signify.1>
- OpenBSD-Handbuchseite httpd.conf(5), <https://man.openbsd.org/httpd.conf>
- Yubico: YubiKey Technical Manual, Protocols and Applications, <https://docs.yubico.com/hardware/yubikey/yk-tech-manual/yk5-apps.html>
- Yubico: Securing SSH Authentication with FIDO2 Security Keys, <https://developers.yubico.com/SSH/Securing_SSH_with_FIDO2.html>
- Yubico: YubiKey Technical Manual, Firmware Overview, <https://docs.yubico.com/hardware/yubikey/yk-tech-manual/yk5-firmware-overview.html>
- Yubico: YubiKey Manager CLI Guide, OpenPGP Commands, <https://docs.yubico.com/software/yubikey/tools/ykman/OpenPGP_Commands.html>
