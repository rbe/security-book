# Keys and Certificates in Operation

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can change SSH access over to keys without locking
  yourself out, run a certificate authority of your own for client certificates, and say for every
  key whom it belongs to and when it expires.
- **Prerequisites:** Chapters @cryptography and @lab. For the exercises you need the lab machines
  `admin`, `fw` and `web`. Part E of the exercise is optional. For it, you also need a YubiKey or
  another FIDO2 key.

## Opening scene
The office software shows an expired certificate, because the renewal stood in the calendar of a
former service provider. While Jonas repairs it, he finds three SSH keys on the server: his own,
the provider's and one nobody can name.

## Outline and content
- The key nobody misses
- Check first, then trust: downloading OpenBSD
  `signify -C` with the signed list of checksums, on the Proxmox host. The key needs a second
  source; the one on `fw` comes from the very file that is checked.
- SSH: remote access with a key
  - The server shows its ID
    The host key.
  - You show your ID
    Keys instead of passwords without locking yourself out. Leave a second session open.
  - Managing keys
- Certificates for your own services
  Let's Encrypt, `acme-client`, automatic renewal.
  - Telling the program the right certificate
    `--cacert` instead of `-k`.
- Certificates in the name system: DNSSEC and DANE
  A table of DNSSEC, DANE and MTA-STS. What the office does itself (sign the domain) and what only the provider can
  do (DANE belongs to the name of the mail server). Switch DNSSEC off before moving the domain. Three
  `dig` queries and a counter-check with a provider from the BSI's E-Mail-Checker. Chapter @office-email comes before
  this one, so SPF, DKIM and DMARC are known.
- Client certificates: the visitor shows an ID too
  Own CA, `httpd` on OpenBSD, limits and revocation. Let's Encrypt no longer issues client
  certificates.
- Which service may call which?
  A PDF service that only the accounting program may call, not the order form on the same
  machine. Four protections and their gaps. A checked certificate lets in every own service;
  a `map` of allowed names in nginx decides who may. Table with the six tested results. What the
  list does not solve: a stolen key, the confused deputy, the person behind the service.
- The YubiKey in operation
  Says that the section and part E of the exercise need a device.
  - One device, several functions
    The applications and their factory PINs.
  - SSH with a security key
    `ed25519-sk`.
  - GPG keys on the YubiKey
- A register of keys and certificates
  One line per key: owner, place, end, what to do when it is lost. `openssl x509 -checkend`.
- Exercise: Key instead of password, ID instead of trust

## Figures
- `client-certificate.svg`: Mutual TLS: server and client each show their certificate before the
  application can be reached Caption: "Without a valid client certificate, no request ever gets to
  the application."

## Exercise
In the lab. Part C tests the client certificate against a forged one, part D the list
of allowed names and the revocation.

- Part A: Changing SSH over (30 minutes)
- Part B: Creating and checking a certificate (20 minutes)
- Part C: Both sides show their ID (30 minutes)
- Part D: Showing an ID and being allowed (45 minutes)
- Part E: With a YubiKey (optional, 20 minutes)
- Part F: Tidying up (15 minutes)
- Part G: The path of the mail (10 minutes)

## Take care
The YubiKey commands were checked only against the manuals, not with a device. Say so.

## Tests
- `lab.sh`: the signature of the OpenBSD image, parts A to D and F of the exercise, httpd on OpenBSD
  with client certificates and a revocation list. Not covered: everything with a YubiKey, the queries for DNSSEC and DANE.

## New terms
SSH key, DANE, MTA-STS, DS record, client certificate, mutual TLS, certificate revocation list,
authorization, confused deputy.

## Sources
- OpenBSD manual page httpd.conf(5), <https://man.openbsd.org/httpd.conf>
- Yubico: YubiKey Technical Manual, Protocols and Applications, <https://docs.yubico.com/hardware/yubikey/yk-tech-manual/yk5-apps.html>
- Yubico: Securing SSH Authentication with FIDO2 Security Keys, <https://developers.yubico.com/SSH/Securing_SSH_with_FIDO2.html>
- Yubico: YubiKey Manager CLI Guide, OpenPGP Commands, <https://docs.yubico.com/software/yubikey/tools/ykman/OpenPGP_Commands.html>
- Let's Encrypt: Ending TLS Client Authentication Certificate Support in 2026, <https://letsencrypt.org/2025/05/14/ending-tls-client-authentication.html>
- nginx: Module ngx_http_ssl_module and ngx_http_map_module, <https://nginx.org/en/docs/http/ngx_http_ssl_module.html>
- BSI: TR-03108 Secure Email Transport, version 2.0, June 1, 2023, sections 4.1.5 to 4.1.10, <https://www.bsi.bund.de/dok/TR-03108-en>
- BSI: E-Mail-Checker (in German), retrieved on December 28, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Onlinekommunikation/E-Mail-Sicherheit/E-Mail-Checker/E-Mail-Checker_node.html>
- CaptainDNS: DANE/TLSA, die Komplettanleitung (the complete guide, in German), retrieved on December 28, 2026, <https://www.captaindns.com/de/blog/dane-tlsa-complete-guide>
