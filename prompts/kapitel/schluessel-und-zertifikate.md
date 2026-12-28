# Schlüssel und Zertifikate im Betrieb

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du einen SSH-Zugang auf Schlüssel umstellen,
  ohne dich auszusperren, eine eigene Zertifizierungsstelle für Client-Zertifikate betreiben und
  zu jedem Schlüssel sagen, wem er gehört und wann er abläuft.
- **Prerequisites:** Kapitel @kryptografie und @labor. Für die Übungen brauchst du die
  Labormaschinen `admin`, `fw` und `web`. Für Teil E der Übung brauchst du zusätzlich einen
  YubiKey oder einen anderen FIDO2-Schlüssel. Er ist freiwillig.

## Opening scene
The office software shows an expired certificate, because the renewal stood in the calendar of a
former service provider. While Jonas repairs it, he finds three SSH keys on the server: his own,
the provider's and one nobody can name.

## Outline and content
- Der Schlüssel, den niemand vermisst
- Erst prüfen, dann vertrauen: der Download von OpenBSD
  `signify -C` with the signed list of checksums, on the Proxmox host. The key needs a second
  source; the one on `fw` comes from the very file that is checked.
- SSH: Fernzugang mit Schlüssel
  - Der Server weist sich aus
    The host key.
  - Du weist dich aus
    Keys instead of passwords without locking yourself out. Leave a second session open.
  - Schlüssel verwalten
- Zertifikate für eigene Dienste
  Let's Encrypt, `acme-client`, automatic renewal.
  - Dem Programm das richtige Zertifikat nennen
    `--cacert` instead of `-k`.
- Client-Zertifikate: Auch der Besucher weist sich aus
  Own CA, `httpd` on OpenBSD, limits and revocation. Let's Encrypt no longer issues client
  certificates.
- Welcher Dienst darf welchen rufen?
  A PDF service that only the accounting program may call, not the order form on the same
  machine. Four protections and their gaps. A checked certificate lets in every own service;
  a `map` of allowed names in nginx decides who may. Table with the six tested results. What the
  list does not solve: a stolen key, the confused deputy, the person behind the service.
- Der YubiKey im Betrieb
  Marked as skippable without a device.
  - Ein Gerät, mehrere Funktionen
    The applications and their factory PINs.
  - SSH mit Sicherheitsschlüssel
    `ed25519-sk`.
  - GPG-Schlüssel auf dem YubiKey
- Ein Verzeichnis für Schlüssel und Zertifikate
  One line per key: owner, place, end, what to do when it is lost. `openssl x509 -checkend`.
- Übung: Schlüssel statt Passwort, Ausweis statt Vertrauen

## Figures
- `client-zertifikat.svg`: Gegenseitiges TLS: Server und Client zeigen jeweils ihr Zertifikat,
  bevor die Anwendung erreichbar ist. Caption: „Ohne gültiges Client-Zertifikat kommt es gar
  nicht erst zu einer Anfrage an die Anwendung.“

## Exercise
In the lab. Part C tests the client certificate against a forged one, part D the list
of allowed names and the revocation.

- Teil A: SSH umstellen (30 Minuten)
- Teil B: Zertifikat erzeugen und prüfen (20 Minuten)
- Teil C: Beide Seiten weisen sich aus (30 Minuten)
- Teil D: Ausweisen und dürfen (45 Minuten)
- Teil E: Mit YubiKey (freiwillig, 20 Minuten)
- Teil F: Aufräumen (15 Minuten)

## Take care
The YubiKey commands were checked only against the manuals, not with a device. Say so.

## Tests
- `lab.sh`: the signature of the OpenBSD image, parts A to D and F of the exercise, httpd on OpenBSD
  with client certificates and a revocation list. Not covered: everything with a YubiKey.

## New terms
SSH-Schlüssel (SSH key), Client-Zertifikat (client certificate), Gegenseitiges TLS (mutual TLS,
mTLS), Sperrliste (certificate revocation list, CRL),
Autorisierung (authorization),
Verwirrter Stellvertreter (confused deputy).

## Sources
- OpenBSD-Handbuchseite httpd.conf(5), <https://man.openbsd.org/httpd.conf>
- Yubico: YubiKey Technical Manual, Protocols and Applications, <https://docs.yubico.com/hardware/yubikey/yk-tech-manual/yk5-apps.html>
- Yubico: Securing SSH Authentication with FIDO2 Security Keys, <https://developers.yubico.com/SSH/Securing_SSH_with_FIDO2.html>
- Yubico: YubiKey Manager CLI Guide, OpenPGP Commands, <https://docs.yubico.com/software/yubikey/tools/ykman/OpenPGP_Commands.html>
- Let's Encrypt: Ending TLS Client Authentication Certificate Support in 2026, <https://letsencrypt.org/2025/05/14/ending-tls-client-authentication.html>
- nginx: Module ngx_http_ssl_module und ngx_http_map_module, <https://nginx.org/en/docs/http/ngx_http_ssl_module.html>
