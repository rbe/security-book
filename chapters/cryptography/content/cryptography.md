# Understanding and Using Cryptography

**Learning goal:** After this chapter you can check where a file comes from, judge a certificate and a certificate warning, and decide when GPG or a security key is the right choice.

**Prerequisites:** Chapter @network-and-command-line. Your own computer is enough for the exercises. Part C needs the program GPG, part D an account that accepts passkeys or security keys.

> **Tested with:** The commands ran in December 2026 on Debian 13. The procedure with the security key was compared with Yubico's documentation, but not carried out with a real device.

## The changed account number

The planning office gets an invoice by mail. The PDF looks the same as always: logo, address, project number, everything is right. Only the account number is new, and below it there is a friendly note about the change of bank. Accounting transfers the money. Two weeks later, the supplier asks where it is.

Somebody had access to a mailbox, intercepted the real invoice, replaced the account number and sent it on. The content was not secret, so confidentiality was not the problem. What was violated was integrity and authenticity: nobody could tell that the document had been changed and no longer came from the supplier.

When they hear cryptography, most people think of keeping secrets. In practice, the other two tasks are at least as important. This chapter explains the building blocks well enough for you to use them properly. You should not develop any of them yourself. That is the first rule of applied cryptography: **use proven methods and proven programs.** Encryption that somebody has made up almost always looks secure only to its inventor.

## The building blocks

### Hash function: the fingerprint

A **hash function** turns any amount of data into a short string of a fixed length. The same data always gives the same result. If a single character changes, the result looks completely different:

```console {on="Debian 13"}
$ echo 'Invoice: 100 Euro' | sha256sum
b9f212ed0bae6de44b880daa9f90f8b7afea8349070802afcccd628996695db0  -
$ echo 'Invoice: 900 Euro' | sha256sum
6e60a454d0a6130db598f76af862dd4b52cfaa39d3a71092abcfeb1a21dad320  -
```

The data cannot be calculated back from the hash, and it is practically impossible to find two different inputs with the same result. Use SHA-256 or something newer. The older methods MD5 and SHA-1 are considered broken and are good at most for detecting random transmission errors.

A hash proves *that* something has changed, if you know the right value from a safe source. It does not prove *who* something comes from. Whoever swaps the invoice can also swap the hash next to it. The digital signature, which comes in a moment, closes this gap.

Every system comes with the tool for this, only under a different name:

| System | Checksum of a file |
|---|---|
| Linux | `sha256sum FILE` |
| macOS | `shasum -a 256 FILE` |
| Windows | `Get-FileHash FILE` |
| OpenBSD | `sha256 FILE` |

### Symmetric encryption: one key for both

With **symmetric encryption**, the sender and the recipient use the same key. The common method is called AES (Advanced Encryption Standard). It is very fast and suits large amounts of data, such as whole hard disks.

The catch is the exchange: how does the other side get the key without somebody reading it on the way? Two people can meet. With millions of customers of a web shop, that does not work.

### Asymmetric encryption: two keys that belong together

**Asymmetric encryption** solves this problem with a key pair. Everybody may know the **public** key. The **private** key stays secret. What is locked with the one can be opened only with the other.

Imagine a padlock that you send out open. Anybody can snap it shut, but only you have the key. Methods of this kind are called RSA or work with elliptic curves, for example Ed25519. They are slow. So in practice, the two are combined: asymmetric methods negotiate a shared key, and with this key the work goes on symmetrically.

### Digital signature: origin and integrity

If you turn the principle around, you get a **digital signature**: the *private* key signs, the *public* key verifies. The signature fits only exactly this data. That proves integrity and authenticity at the same time.

OpenBSD comes with the small program `signify` for this [1]. On Debian it is called `signify-openbsd` and comes from the package of the same name. It is worth trying out yourself once:

```console {on="Debian 13, signify"}
$ signify -G -p jonas.pub -s jonas.sec
$ signify -S -s jonas.sec -m invoice.txt
$ signify -V -p jonas.pub -m invoice.txt
Signature Verified
```

`-G` generates the key pair, `-S` signs and creates `invoice.txt.sig`, `-V` verifies. Now change one character in the file and verify again:

```console {on="Debian 13, signify"}
$ signify -V -p jonas.pub -m invoice.txt
signify: signature verification failed
```

If the supplier had signed the invoice, and if the office had known the supplier's public key, the fraud would have been noticed.

Updates for your operating system are protected in the same way. Your computer verifies the maker's signature before it installs anything, and you do not notice any of it. With programs that you download yourself, you depend on what the project tells you.

One question remains: how do you know that the *key* is genuine? There is no technical answer to that, only a practical one. Compare it over several independent channels, for example with an older installation or a printed book. All cryptography needs a first point that you trust.

### Which building block for which task?

| Task | Building block | Example |
|---|---|---|
| Detecting transmission errors | Hash | `sha256sum` after a download |
| Proving the origin | Digital signature | Signed updates |
| Keeping a lot of data secret | Symmetric encryption | Encrypted hard disk |
| Talking securely to strangers | Asymmetric encryption, then symmetric | HTTPS, SSH |
| Storing passwords | Slow hash function with salt | User database |

### And quantum computers?

Quantum computers that are large enough could break today's asymmetric methods. They do not exist yet. But an attacker can record encrypted traffic today and decrypt it later. That is why the protocols are already being changed. Since version 10.0, OpenSSH by default negotiates keys with a method that combines a classic one and one that is safe against quantum computers (post-quantum), and since version 10.1 it warns if the other side cannot do that [2]. For you this mainly means: keep your programs up to date, then the change comes with the updates.

In its guideline TR-02102, the Federal Office for Information Security (BSI) publishes every year which methods and key lengths it recommends [3]. If you have to give reasons for your requirements, you find a suitable source there.

> **Outside Germany:** TR-02102 is also available in English and is a good source anywhere. If you need a national one, look for the recommendations of NIST in the United States, NCSC in the United Kingdom or ANSSI in France.

## TLS: how does the browser know who it is talking to?

An encrypted connection is of little use if the wrong person is sitting at the other end. If somebody sits in the middle and pretends to each side to be the other, that is a **man-in-the-middle attack**. Both connections would be properly encrypted, only with the attacker.

**TLS** (Transport Layer Security) is the protocol behind HTTPS, and it also protects mail and many other services. It solves the problem with certificates.

### The certificate

A **certificate** is a kind of ID card. It says: this public key belongs to this name, from this day until that one. It is signed by a **certificate authority** (CA).

Your operating system or browser comes with a list of authorities that it trusts. These root CAs rarely sign themselves. Mostly they delegate the work to intermediate CAs. This creates a **chain of trust**.

![Chain of trust from the server certificate through the intermediate CA to the root CA](../images/chain-of-trust.svg)

*Figure: The browser verifies the signatures from the bottom up until it arrives at an authority that it already trusts.*

With every connection, the browser checks four things:

1. Does the **name** in the certificate match the address that was called up?
2. Is the certificate **valid**, that is, already in force and not yet expired?
3. Does the **chain** lead to a trusted root?
4. Does the server really have the **private key** that goes with it?

So the padlock symbol only says: you are talking, encrypted, to the owner of *this name*. It does not say that the owner is honest. A fraudulent site at `spaarkasse-login.example`, one letter away from the name of the German savings banks (Sparkasse), can have a flawless certificate too.

### The steps

![Steps of a TLS connection with the border between the readable and the encrypted part](../images/tls-steps.svg)

*Figure: The steps with TLS 1.3. From the server's answer on, almost everything is encrypted. What mostly stays readable is the name of the website.*

Even *before* the encryption begins, the client names the website it wants in its first message, the *Client Hello*, so that a server with several websites can present the right certificate. This is called **SNI** (Server Name Indication). So whoever listens in on the traffic does not learn what you read, but as a rule they learn *where*. In chapter @traffic-analysis, in part @part-3, this becomes visible.

Only TLS 1.2 and 1.3 should be allowed. Older versions and all versions of its predecessor SSL are obsolete.

### Looking at a certificate

With `openssl` you can query a certificate without a browser:

```console {on="Debian 13, OpenSSL"}
$ openssl s_client -connect www.openbsd.org:443 -servername www.openbsd.org </dev/null 2>/dev/null \
    | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
```

The first part sets up the connection, the second takes the certificate apart. If you prefer to click, you find the same information in the browser behind the symbol to the left of the address. Many devices in an office issue their certificate themselves. For a network storage device, the result then looks like this:

```console {on="Debian 13, OpenSSL"}
subject=CN=nas.office.example
issuer=CN=nas.office.example
notBefore=Dec 25 11:02:35 2026 GMT
notAfter=Dec 25 11:02:35 2027 GMT
X509v3 Subject Alternative Name:
    DNS:nas.office.example, IP Address:192.168.10.11
```

This is how you read the output:

- **subject** and **issuer** are the same here. The device has issued its ID card itself.
- **notAfter** is the expiration date. After that, programs reject the certificate.
- **Subject Alternative Name** lists the names for which it is valid. Only this list counts for the check, not the field `CN`.

### Reading warnings correctly

If you get into the habit of clicking certificate warnings away, you have no protection against an attacker in the middle. But a warning often has a harmless reason:

| What the message says | Possible cause | What to do? |
|---|---|---|
| Expired | Renewal forgotten | Tell the operator, do not get around it |
| Name does not match | Wrong address, a move, or an attack | Check the address, do not get around it |
| Self-signed | Router, printer, network storage, or an attack | Compare the fingerprint over another channel |
| Unknown issuer | Missing intermediate CA, the company's own CA, or an attack | Ask the operator |

With your own router or network storage, you will often meet the third line. Take your time to compare the fingerprint once, when the device is right beside you, and then save the exception. If the warning appears *again* later, something has changed. Then you look into it.

## GPG: protecting files and email

> **You can skip this on a first reading.** No later chapter builds on this section. Come back when you want to encrypt or sign files or mail. Part C of the exercise and review question 4 belong to it.

TLS protects data *on the way*. When a file arrives, it lies there in the open again. If the protection is to stick to the file itself, you need another tool. The best known is **GPG** (GNU Privacy Guard, also GnuPG), the free implementation of the standard **OpenPGP**.

GPG can do both things that you know from section @the-building-blocks: encrypt and sign. In practice you meet these tasks:

- Encrypting a file for certain people, for example a backup or a list of logins.
- Encrypting and signing mail.
- Checking where software comes from. Many projects sign their releases with OpenPGP, and Debian signs its package lists.
- Signing changes in `git`.

On Debian the package is called `gnupg`, on OpenBSD too (`pkg_add gnupg`), and on macOS there is `gnupg` through Homebrew. For Windows, Gpg4win is common.

### Creating a key pair

```console {on="Debian 13, GnuPG"}
$ gpg --quick-generate-key "Jonas <jonas@office.example>" default default 2y
$ gpg --list-keys
pub   ed25519 2026-12-22 [SC] [expires: 2028-12-21]
      D7CB35833AAE5932BBB06F9009462D9E50DD28E3
uid           [ultimate] Jonas <jonas@office.example>
sub   cv25519 2026-12-22 [E]
```

This creates two key pairs. The first (`SC`) signs, the second (`E`) encrypts. The long string is the **fingerprint** of the key. You can extend the lifetime of two years later. It makes sure that a forgotten key becomes invalid by itself one day.

GPG also puts a **revocation certificate** in the folder `~/.gnupg/openpgp-revocs.d/`. With it you declare the key invalid if it is stolen or if you forget the passphrase. Keep it separate from the computer, for example printed out.

### The hard part: whose key is this?

Anna gets Jonas's public key, imports it and verifies a signed invoice:

```console {on="Debian 13, GnuPG"}
$ gpg --import jonas.asc
$ gpg --verify invoice.txt.asc invoice.txt
gpg: Good signature from "Jonas <jonas@office.example>" [unknown]
gpg: WARNING: This key is not certified with a trusted signature!
gpg:          There is no indication that the signature belongs to the owner.
```

Both statements are right. The signature fits the key, but that the key belongs to Jonas is only a *claim*. Anybody can create a key with his name. With TLS, a certificate authority vouches for it. With GPG, you have to check yourself.

Anna calls Jonas at the number she already knows and has him read out the fingerprint. If it matches, she records that:

```console {on="Debian 13, GnuPG"}
$ gpg --quick-lsign-key D7CB35833AAE5932BBB06F9009462D9E50DD28E3
$ gpg --verify invoice.txt.asc invoice.txt
gpg: Good signature from "Jonas <jonas@office.example>" [full]
```

`unknown` has become `full`, and the warning is gone. The letter `l` in the command stands for *local*: Anna's confirmation holds only on her computer. If the file has been changed, GPG reports `BAD signature` in both cases.

### Encrypting and decrypting

```console {on="Debian 13, GnuPG"}
$ gpg --armor --encrypt --sign -r anna@office.example invoice.txt
$ gpg --decrypt invoice.txt.asc
```

`-r` names the recipient. After that, only she can read the file, not even Jonas himself. If he is to be able to, he names himself as a second recipient. `--armor` produces plain text that can be pasted into a mail.

### What GPG does not do for email

The text and the attachments are encrypted. The sender, the recipient and the time stay readable, and often the subject does too. Both sides have to take part and look after their keys. And whoever loses the private key also loses access to all old messages.

That is why **S/MIME** is common in companies and public authorities. It does the same with certificates from a certificate authority and is built into many mail programs. Thunderbird can do both.

| You want to | Suitable tool |
|---|---|
| secure mail with business partners | S/MIME or OpenPGP, depending on what the other side can do |
| give a file to a person you know | GPG |
| check where software comes from | what the project offers: GPG or `signify` |
| only sign, as simply as possible | `signify` |
| have a channel for confidential conversations | a messenger with end-to-end encryption (only the two devices at the ends have the keys), not mail |

If the office at the beginning of this chapter had demanded signed invoices, the changed account number would have been noticed. But calling back at the known number would have helped just as well, and it would not have needed any technology.

## YubiKey: keys you can touch

A password and a key in a file have the same weakness: they can be copied. Malware on your computer takes the file and then only has to wait for the passphrase.

A **security key** solves that with hardware. The private key is in a small device and does not leave it. The device only signs, and when you sign in with FIDO2 (Fast Identity Online), it does even that only when you touch it. The best known is the **YubiKey** by Yubico. Others are Nitrokey and SoloKeys, for example. For signing in on the web, the cheap models that can only do FIDO2 are enough.

### Why phishing fails against it

Codes from the phone are better than no second factor at all, but they can be typed in, on the wrong site too. The attacker passes the code on to the real site at once and is in.

**FIDO2** makes that impossible. When you sign in, the browser tells the key the name of the website. For `spaarkasse-login.example` there is no matching entry on the device, so there is no signature either. The check that a tired person forgets on a Friday afternoon is done by the technology.

![On the left, a phishing site passes on a one-time code, on the right, the security key refuses to sign for the wrong name](../images/fido2.svg)

*Figure: A code can be passed on. A FIDO2 signature is valid only for the real name.*

A **passkey** rests on the same technology and replaces the password entirely. It can be on a security key, or in the keychain of the phone and the operating system. In the second case, it is often synchronized through the maker's cloud. That is convenient, but the key is then no longer bound to a single device.

### Rules for everyday life

- **Always two.** Register a second key with every service and keep it in a different place. Having only one means locking yourself out sooner or later.
- **Report a loss.** Whoever loses their key reports it at once. Then you remove it from all accounts. So keep a list of which key is registered where.
- **Check the back door.** The best key is no use if the service sends a text message to reset the account.
- **There are no updates.** The firmware of a YubiKey cannot be updated [4]. If a vulnerability is found in it, the only thing left is to replace it. Buy from the maker or from a dealer you trust.

Begin with the accounts that open all the others: the mailbox, the password manager and the administrators' accounts. A YubiKey can do more, for example store SSH keys and certificates. Section @the-yubikey-in-operation shows that. Grundschutz++, the BSI's catalog of requirements for organizations, also demands a sign-in that resists phishing for everything that can be reached from outside (`BER.5.8`).

## Storing passwords

You will probably not write a user management system of your own. But you should be able to judge whether an application handles passwords properly.

Passwords must not be stored in plaintext, and not *encrypted* either, because whoever finds the key has all of them at once. Only a hash is stored. When somebody signs in, the password they enter is hashed again and compared.

But an ordinary hash like SHA-256 is unsuitable for this, precisely because it is so fast. An attacker with a stolen database uses it to try billions of passwords per second. So good methods have two properties:

- They are **slow on purpose** and need a lot of memory.
- They mix a random value into every password, the **salt**. As a result, equal passwords give different hashes, and each one has to be attacked separately.

OWASP, a project for the security of web applications, recommends Argon2id for this. Where it is not available, scrypt is an option, and in older systems bcrypt [5]. If you find MD5 or SHA-1 hashes without salt in an application, that is a case for your risk list.

For your own passwords, this means: length beats special characters, and every service gets its own. Nobody can remember that. Use a password manager.

## Where you will meet the building blocks again

You now know all the parts. Whatever else you meet in the office is put together from them:

| What | Made of | Where in the book |
|---|---|---|
| Remote access to a server (SSH) | Key pair instead of a password, the server's fingerprint | Section @ssh-remote-access-with-a-key |
| Tunnel into the office (VPN) | Key pairs, then symmetric encryption | Section @into-the-office-from-outside, in detail in chapter @vpn |
| Wi-Fi | Symmetric encryption, key from the password | Chapter @wifi |
| Encrypted hard disk | Symmetric encryption | Section @the-seven-steps |
| Access only for certain devices | Certificates on both sides | Section @client-certificates-the-visitor-shows-an-id-too |

Three questions help you in every one of these cases: Where is the private key? Who has checked that the public one is genuine? And what happens if the private one is lost?

## What cryptography cannot do

Cryptography is rarely the weakest link. Attackers do not break it, they go around it:

- **The ends are open.** On your computer and on the server, the data is in plaintext. Malware there reads it before it is encrypted.
- **Circumstances stay visible.** Who talks to whom, when and how much often tells enough.
- **Keys get lost.** An encrypted backup whose key cannot be found is garbage. Keep keys separately and more than once.
- **People are talked into things.** The best method does not help if somebody gives away their password on the phone.
- **It does not replace trust.** A valid certificate does not turn a fraudster into an honest dealer.

## Exercise: Real or not?

**Part A: A download put to the test (15 minutes).** Download a program that you need anyway and whose maker gives a SHA-256 checksum. Calculate it with the command for your system and compare. Then do the counter-check: copy the file, append one character, and calculate the checksum of the copy. On Linux and macOS that works with `echo x >> COPY`, on Windows with `Add-Content COPY x`. Delete the copy afterwards. Where did the checksum come from, and so what does it protect against?

**Part B: Two certificates (15 minutes).** From your own computer, examine the certificate of your bank or university, in the browser or with `openssl`. Who issued it, how long is it still valid, and for which names? You only retrieve public information, as every browser does. Then open the settings page of your router or printer with `https://` and the *address* instead of a name. Which of the four checks from section @tls-how-does-the-browser-know-who-it-is-talking-to fail?

**Part C: Signing and forging (25 minutes, for section @gpg-protecting-files-and-email).** You need two people, but only one computer. GPG keeps everything that belongs to one person in one folder. With `--homedir`, each of them gets their own:

```console {on="Debian 13, GnuPG"}
$ mkdir -m 700 gpg-jonas gpg-anna
$ gpg --homedir gpg-jonas --quick-generate-key "Jonas <jonas@office.example>" default default 1m
$ gpg --homedir gpg-anna --quick-generate-key "Anna <anna@office.example>" default default 1m
$ gpg --homedir gpg-jonas --armor --export > jonas.asc
$ gpg --homedir gpg-jonas --armor --detach-sign invoice.txt
$ gpg --homedir gpg-anna --import jonas.asc
```

Write a short `invoice.txt` yourself beforehand. Then verify it as Anna with `gpg --homedir gpg-anna --verify invoice.txt.asc invoice.txt` in three states: before comparing the fingerprint, after `--quick-lsign-key`, and after you have changed one character in the file. Delete both folders at the end.

**Part D: An account without phishing (20 minutes).** Take your most important account, mostly the mailbox. Set up a passkey or a security key, if the provider allows it. Then check the back door: how would somebody get in who claims to have lost the device? Write it down.

<details>
<summary>Hints</summary>

**Part A:** If the checksum was on the same website as the file, it protects against a damaged download, and not against somebody who controls the website. A single appended character already gives a completely different value. If the unchanged file gives a different value, download it again and compare the version number too.

**Part B:** With routers and printers it is mostly the chain that fails, because the device has signed for itself. Often the name fails too, because there is no address in the certificate. The connection would be encrypted all the same. If the device offers no HTTPS at all, your administration password travels through the office network in plaintext. That belongs on the risk list too.

**Part C:** The three results are `Good signature` with a warning and `[unknown]`, `Good signature` with `[full]`, and finally `BAD signature`.

**Part D:** Common back doors are an old cell phone number, a second mail address without a second factor, and printed recovery codes. All three are fine if you know where they are and who can get at them.

</details>

### How to check your solution

- You can say where the checksum from part A came from and what it proves.
- For the certificate in part B, you can name each of the four checks.
- Anna's third verification in part C fails, although she trusts Jonas's key.
- For your most important account, it is written down how to get in without the device.

## Summary

- Cryptography also protects integrity and origin. That is exactly what the invoice fraud was about.
- A hash detects changes, a signature also proves the origin.
- Symmetric methods are fast, asymmetric ones solve the problem of exchanging keys. In practice the two work together.
- A certificate binds a key to a name. It says nothing about the honesty of the owner.
- Certificate warnings are cleared up, not clicked away.
- GPG protects the file itself. The value of a signature depends on whether you have checked the fingerprint.
- A security key like the YubiKey does not give out the private key and signs only for the real website. You always need two.
- Passwords are stored with a slow method and salt.

### Review questions

1. Beside a download there is a SHA-256 value on the same website. What does it protect against, and what not?
2. Why does TLS use both asymmetric and symmetric methods?
3. A phishing site shows a closed padlock. Is that a mistake of the browser?
4. GPG reports `Good signature` and a warning at the same time. Is the invoice genuine?
5. Why does a YubiKey help against a phishing site, while a six-digit code from the phone does not?

<details>
<summary>Answers</summary>

1. It protects against transmission errors. Whoever controls the website can swap the file and the value together. A signature helps against that.
2. Asymmetric methods make it possible to negotiate a key with a stranger and to check who they are, but they are slow. For the actual data, a symmetric method is much faster.
3. No. The connection is encrypted and really leads to the owner of this name. It is just not the name that you are supposed to take it for.
4. You do not know yet. It is unchanged and was signed with this key. Whether the key belongs to the supplier is settled only by comparing the fingerprint.
5. The code can be typed in on the wrong site, and the attacker passes it on. The security key signs only for the name it was registered with.

</details>

### New terms

symmetric encryption, asymmetric encryption, hash function, salt, digital signature, certificate, certificate authority, chain of trust, SNI, TLS, man-in-the-middle attack, GPG, OpenPGP, fingerprint, revocation certificate, S/MIME, security key, YubiKey, FIDO2. Short explanations are in the glossary (chapter @glossary).

### What comes next

A phishing site, an attacker in the middle, passwords tried one after the other: in this chapter, attacks appeared only in passing. Chapter @common-attacks puts the most common ones side by side and explains how to recognize them and what stops them.

## Sources {-}

1. OpenBSD manual page signify(1), <https://man.openbsd.org/signify.1>
2. OpenSSH: Post-Quantum Cryptography, <https://www.openssh.org/pq.html>
3. BSI: Technical Guideline TR-02102, Cryptographic Mechanisms: Recommendations and Key Lengths, version 2026-01, <https://www.bsi.bund.de>
4. Yubico: YubiKey Technical Manual, Firmware Overview, <https://docs.yubico.com/hardware/yubikey/yk-tech-manual/yk5-firmware-overview.html>
5. OWASP: Password Storage Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html>
