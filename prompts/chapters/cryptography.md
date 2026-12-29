# Understanding and Using Cryptography

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can check where a file comes from, judge a certificate
  and a certificate warning, and decide when GPG or a security key is the right choice.
- **Prerequisites:** Chapter @network-and-command-line. Your own computer is enough for the
  exercises. Part C needs the program GPG, part D an account that accepts passkeys or security
  keys.

## Opening scene
The office pays an invoice that looks as always, only the account number is new.
Somebody had access to a mailbox and changed the real invoice. Confidentiality was not
the problem; integrity and authenticity were.

## Outline and content
- The changed account number
- The building blocks
  - Hash function: the fingerprint
    With the command for each system.
  - Symmetric encryption: one key for both
  - Asymmetric encryption: two keys that belong together
  - Digital signature: origin and integrity
    With `signify`. Updates of the operating system work the same way.
  - Which building block for which task?
    A table.
  - And quantum computers?
    Post-quantum methods in brief, BSI TR-02102.
    A box "Outside Germany", only in the English edition, names NIST and other national
    recommendations.
- TLS: how does the browser know who it is talking to?
  - The certificate
    Chain of trust, and what the browser checks.
  - The steps
    What stays readable.
  - Looking at a certificate
    With `openssl`.
  - Reading warnings correctly
    Including the self-signed certificate of the own router.
- GPG: protecting files and email
  A short note under the heading marks the section as skippable on a first reading and names the
  exercise part belonging to it.
  - Creating a key pair
  - The hard part: whose key is this?
    The fingerprint.
  - Encrypting and decrypting
    Also signing.
  - What GPG does not do for email
    What it does not hide.
- YubiKey: keys you can touch
  Only what everybody needs: why a device beats a file. Web sign-in needs FIDO2 only.
  - Why phishing fails against it
    FIDO2 and passkeys.
  - Rules for everyday life
    Always two devices. Points to chapter @keys-and-certificates for the rest.
- Storing passwords
  Argon2id, salt.
- Where you will meet the building blocks again
  A table: SSH, VPN, Wi-Fi, disk encryption, client certificates, each with its section. Three
  questions to ask about every key.
- What cryptography cannot do
- Exercise: Real or not?

## Figures
- `chain-of-trust.svg`: Chain of trust from the server certificate through the intermediate CA to
  the root CA Caption: "The browser verifies the signatures from the bottom up until it arrives at
  an authority that it already trusts."
- `tls-steps.svg`: Steps of a TLS connection with the border between the readable and the
  encrypted part Caption: "The steps with TLS 1.3. From the server's answer on, almost everything
  is encrypted. What mostly stays readable is the name of the website."
- `fido2.svg`: On the left, a phishing site passes on a one-time code, on the right, the security
  key refuses to sign for the wrong name Caption: "A code can be passed on. A FIDO2 signature is
  valid only for the real name."

## Exercise
Runs on the reader's own computer. Part C plays two people with two GPG folders (`--homedir`).

- Part A: A download put to the test (15 minutes)
- Part B: Two certificates (15 minutes)
- Part C: Signing and forging (25 minutes, for section @gpg-protecting-files-and-email)
- Part D: An account without phishing (20 minutes)

## Take care
No SSH, no own CA and no client certificates here; they are in chapter
@keys-and-certificates. The sign-in with a security key was checked only against documents,
not with a device. Say so.

## Tests
- `debian.sh`: checksums, signatures with signify, a certificate as shown, GPG with two people and
  the exercise with a changed bill. Not covered: the YubiKey, the certificate of a site on the
  internet, mail programs.

## New terms
symmetric encryption, asymmetric encryption, hash function, salt, digital signature, certificate,
certificate authority, chain of trust, SNI, TLS, man-in-the-middle attack, GPG, OpenPGP,
fingerprint, revocation certificate, S/MIME, security key, YubiKey, FIDO2.

## Sources
- OpenBSD manual page signify(1), <https://man.openbsd.org/signify.1>
- OpenSSH: Post-Quantum Cryptography, <https://www.openssh.org/pq.html>
- BSI: Technical Guideline TR-02102, Cryptographic Mechanisms: Recommendations and Key Lengths, version 2026-01, <https://www.bsi.bund.de>
- Yubico: YubiKey Technical Manual, Firmware Overview, <https://docs.yubico.com/hardware/yubikey/yk-tech-manual/yk5-firmware-overview.html>
- OWASP: Password Storage Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html>
