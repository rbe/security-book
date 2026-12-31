# Keys and Certificates in Operation

**Learning goal:** After this chapter you can change SSH access over to keys without locking yourself out, run a certificate authority of your own for client certificates, and say for every key whom it belongs to and when it expires.

**Prerequisites:** Chapters @cryptography and @lab. For the exercises you need the lab machines `admin`, `fw` and `web`. Part E of the exercise is optional. For it, you also need a YubiKey or another FIDO2 key.

> **Tested with:** In December 2026, the commands in section @the-yubikey-in-operation were compared with the manuals of Yubico, OpenSSH and GnuPG, but not run with a real device. The list of allowed names and the revocation in Part D of the exercise ran with nginx 1.24 on Ubuntu 24.04, not on the lab machine. The records for DNSSEC and DANE are examples, and the queries in section @certificates-in-the-name-system-dnssec-and-dane were not tried out with a mail server.

## The key nobody misses

Monday, half past seven. The project software of the planning office shows everybody the same warning: certificate expired. Jonas quickly finds the reason. A service provider set up the certificate a year ago, and the renewal was in *their* calendar. Their contract ended in the summer.

Jonas signs in to the server to renew it himself. While he is there, he looks into the file with the accepted SSH keys. There are three entries. One is his. One carries the name of the service provider. The third says only `root@ubuntu`, and nobody in the house knows whose computer that was.

In a single morning, Jonas has met both kinds of trouble: a key that stops being valid too early, and two that stay valid far too long. You know the building blocks behind this from chapter @cryptography. Here it is about keeping them under control in operation.

## Check first, then trust: downloading OpenBSD

In chapter @lab, you compared only the checksum when you downloaded OpenBSD. It comes from the same source as the file. OpenBSD also publishes a *signed* list of the checksums and the public key for it. Catch up on this check now on the Proxmox host, in the folder with the downloaded file:

```console {on="Proxmox VE"}
# apt install signify-openbsd
# wget https://cdn.openbsd.org/pub/OpenBSD/8.0/amd64/SHA256.sig
# wget https://cdn.openbsd.org/pub/OpenBSD/8.0/openbsd-80-base.pub
# signify-openbsd -C -p openbsd-80-base.pub -x SHA256.sig install80.iso
Signature Verified
install80.iso: OK
```

This still leaves one question open: how do you know that the *key* is genuine? It comes from the same server as the file. It consists of a single line, so compare it with a second source, for example with the release page over a different internet connection. It is also on every OpenBSD system, under `/etc/signify/`. The one on `fw` does not count as a second source here, because `fw` comes from the very file you are checking. An older system counts: every version already brings the key of its successor.

## SSH: remote access with a key

**SSH** is the usual way to manage a server remotely. It encrypts the connection and checks both sides. Unlike TLS, it usually does without certificate authorities.

### The server shows its ID

When you connect for the first time, SSH asks whether you know the key of the server:

```text {on="admin, Debian 13, SSH"}
The authenticity of host '10.10.10.1 (10.10.10.1)' can't be established.
ED25519 key fingerprint is SHA256:...
Are you sure you want to continue connecting (yes/no/[fingerprint])?
```

Almost everybody types "yes" here without thinking. Yet it is the only moment when an attacker in the middle can be noticed. Instead, display the fingerprint directly on the server, that is, on its console:

```console {on="OpenBSD 8.0"}
# ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

Compare both values. You can also simply paste the right fingerprint in place of "yes", and SSH compares for you. After that, your computer remembers the key in `~/.ssh/known_hosts`.

If the conspicuous warning `REMOTE HOST IDENTIFICATION HAS CHANGED` appears later, either the server was reinstalled or you are talking to a different one. Find out which of the two it is before you delete the old entry.

### You show your ID

With SSH, passwords have two weaknesses. They can be tried out one after another, and programs on the internet do that around the clock. And whoever lures you to a fake server gets the password for free.

An **SSH key** has neither. The private key never leaves your computer. It only signs a challenge that the server sets.

**Step 1: Create a key**, as a normal user on `admin`:

```console {on="admin, Debian 13, SSH"}
$ ssh-keygen -t ed25519 -C "jonas@admin"
Generating public/private ed25519 key pair.
Enter passphrase (empty for no passphrase):
```

Choose a passphrase. It protects the key in case your computer is stolen. Two files are created: `id_ed25519` is the private key and stays where it is. `id_ed25519.pub` is the public one and may go anywhere.

**Step 2: Bring the public key to the server.** The destination is `fw`, and the user is the one you created during the installation:

```console {on="admin, Debian 13, SSH"}
$ ssh-copy-id -i ~/.ssh/id_ed25519.pub jonas@10.10.10.1
```

The command appends the key to the file `~/.ssh/authorized_keys` on the server.

**Step 3: Test.** Sign in again. SSH now asks for the *passphrase of the key*, no longer for the password of the server:

```console {on="admin, Debian 13, SSH"}
$ ssh jonas@10.10.10.1
```

**Step 4: Switch off passwords.** Only when step 3 works! As `root` on the server, change the file `/etc/ssh/sshd_config`:

```text {on="fw, OpenBSD 8.0"}
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
```

Do not leave out the second line. Without it, some systems can still ask for the password in another way. Check the file for typing errors before you restart the service:

```console {on="fw, OpenBSD 8.0"}
# sshd -t
# rcctl restart sshd
```

On Debian, the second line is `systemctl restart ssh`.

> **Tip against locking yourself out:** Leave the old connection open and test the sign-in in a *second* window. If it does not work, you can take everything back in the first window. Existing connections survive the restart of the service.

### Managing keys

Keys are convenient, and so they are easily forgotten. Three rules keep order:

- **One key per person and device.** Shared keys cannot be blocked one by one.
- **The comment counts.** In two years, `jonas@admin` still says whom the entry belongs to.
- **Tidy up regularly.** Look through the `authorized_keys` files when somebody leaves or a device is replaced. A key that was left behind is a way in that no password change closes.

## Certificates for your own services

For websites that can be reached publicly, Let's Encrypt, for example, issues free certificates that can be renewed automatically. OpenBSD brings the program `acme-client` for this. You should automate the renewal in any case, because the permitted lifetimes are getting shorter, and forgotten certificates are a frequent cause of outages.

### Telling the program the right certificate

Programs offer switches to turn off the check, with `curl` for example `-k`. In the lab, that is fine. In a script that runs in everyday operation, this one letter makes the whole encryption worthless against an attacker in the middle. The right way is to name the matching certificate to the program explicitly:

```console {on="admin, Debian 13"}
$ curl --cacert lab-certificate.pem https://web.lab.example/
```

## Certificates in the name system: DNSSEC and DANE

A certificate is only as good as the way in which its owner is confirmed. For mail between servers, the name system does that job. SPF, DKIM and DMARC say *who* a mail comes from (section @checking-the-sender-spf-dkim-and-dmarc). Whether somebody reads along on the way is a different question. Mail servers encrypt between themselves if both offer it. But whoever sits in between can strike out the offer, and then the mail travels on in the open without anybody noticing. Three methods close the gap:

| Method | What it does | What it needs |
|---|---|---|
| **DNSSEC** | signs the records of your domain, so that a name server that checks them rejects forgeries | The hosting company and the registrar of the domain have to support it |
| **DANE** (DNS-based Authentication of Named Entities) | names in the DNS the fingerprint of the certificate that the mail server has to show. Then the connection is always encrypted | DNSSEC, because a fingerprint that can be forged would be worthless |
| **MTA-STS** (Mail Transfer Agent Strict Transport Security) | puts the same demand on a website | A website with a valid certificate, no DNSSEC |

The BSI demands DANE from mail providers in both directions, and reports about failed encryption (TLS reporting, TLSRPT). It only recommends MTA-STS [7].

**Which part of this is your job.** If your mail is with a hosting company, the record for DANE belongs to the name of *its* mail server. All you can do is choose the company by that. Your own domain, however, you sign yourself, mostly with a switch in the administration called *DNSSEC*. The hosting company signs the records, and the fingerprint of its key, the **DS record** (delegation signer), is deposited with the registry, which for .de is DENIC. If the domain and the name server are with two companies, you carry it over by hand.

> **Careful:** Before you move to another hosting company with a signed domain, switch DNSSEC off at the old one and wait until the DS record has disappeared and its validity has expired, two days to be on the safe side. If it still points to the old key, the domain is gone for everybody whose name server checks it. The website and mail then fail at the same time.

You can check everything from outside. You put the name of the mail server from the first answer into the last line:

```console {on="Linux, macOS"}
$ dig +short MX office.example
10 mail.hoster.example.
$ dig +short DS office.example
$ dig +short TLSA _25._tcp.mail.hoster.example
```

If nothing comes back for the second question, the domain is not signed. If nothing comes back for the third, there is no DANE. A good answer begins with `3 1 1`: exactly this key counts, compared by SHA-256 [9]. As a counter-check, you ask the same for a provider for whom the BSI's E-Mail-Checker, a website for testing mail providers, reports everything as fulfilled [8].

If you run the mail server yourself, the new fingerprint goes into the DNS *before* the new key, and the old one stays beside it for the time being [9]. The other way round, exactly those senders who do it especially well will reject your mail.

> **What this does not prevent.** What is protected is the line. Both providers can still read along if they want to. Only end-to-end encryption helps against that (chapter @cryptography).

## Client certificates: the visitor shows an ID too

So far, only the server shows its ID. Who *you* are is then usually settled by a password. TLS can also do it the other way around: the server demands a **client certificate** while the connection is being set up. If both sides show their ID, this is called **mutual TLS** (mTLS).

![Mutual TLS: server and client each show their certificate before the application can be reached](../images/client-certificate.svg)

*Figure: Without a valid client certificate, no request ever gets to the application.*

The difference from a password is fundamental:

- The private key stays with the client. On the server there is nothing worth stealing.
- An attacker without a certificate does not even see the sign-in page. So they cannot reach a vulnerability in the application behind it.
- On a phishing site there is nothing to type in and so nothing to give away.

The method is well suited where you manage both ends: administration interfaces, connections between servers, Wi-Fi and VPN on your own devices. For an online shop with strangers as customers it is useless, because every device needs a certificate of its own.

**Your own certificate authority.** You issue client certificates yourself. For this you need a small certificate authority of your own. It decides who gets in, so you do *not* use a public one here: otherwise everybody would get in to whom this authority has issued some matching certificate. Let's Encrypt has not issued certificates with which a client can identify itself since July 2026 anyway [5]. The commands are in Part C of the exercise.

**The server.** In nginx, two lines in the `server` block are enough:

```text {on="web, Debian 13, nginx"}
ssl_client_certificate /etc/nginx/lab-ca.pem;
ssl_verify_client      on;
```

The web server of OpenBSD can do it as well. In `/etc/httpd.conf`, the section `tls` says [1]:

```text {on="OpenBSD 8.0, httpd"}
tls {
    certificate "/etc/ssl/web.crt"
    key         "/etc/ssl/private/web.key"
    client ca   "/etc/ssl/lab-ca.pem" crl "/etc/ssl/lab-ca.crl"
}
```

Tried on OpenBSD 8.0: without a certificate, with a foreign one and with a revoked one, the server ends the connection. The page appears only with a valid one.

**The client.** Browsers and operating systems expect the certificate and the key together in one file with the ending `.p12`. It is as valuable as a password. Set a strong password when you create it, and delete the file after importing it.

**Do not forget to revoke.** If a laptop is lost, its certificate stays valid until it expires. Two means help, best together:

- **Short lifetimes,** for example 90 days with automatic renewal.
- A **certificate revocation list** (CRL). The certificate authority signs a list of invalid certificates, and the server checks it. In nginx the setting is called `ssl_crl`. The list itself expires too: if you do not renew it in time, the server turns *everybody* away.

> **Careful with a web proxy:** If TLS ends at a proxy, the proxy checks the certificate and usually passes the name on in a header. The application behind it may accept this header only from the proxy. The proxy must remove a header of the same name that comes from outside. Otherwise attackers write their own ID.

A client certificate first of all recognizes a *device*. It does not say whether the right person is sitting in front of it, as long as the key lies around as a file. In section @the-yubikey-in-operation, you bind it to something you can hold in your hand.

## Which service may call which?

Client certificates exist for programs too. The planning office has a small service that creates PDF files. Accounting sends it invoices. On the same machine runs the order form of the website, and that one is not supposed to use it. If the form is taken over, an attacker could otherwise write invoices in the name of the office.

| Protection | Decides by | Gap |
|---|---|---|
| Firewall | Address and port | Both programs have the same address |
| Shared password | Knowing the secret | It wanders into configurations and logs, and nobody knows who has it by now |
| Client certificate, only checked | "from our certificate authority" | **Every** service of your own gets in, the form too |
| Client certificate **and** list of allowed names | Name in the certificate | Effort: issuing, renewing, revoking |

The third row is the common mistake. The certificate says *who* is calling (**authentication**). Whether the caller *may* do so is a second question (**authorization**), and `ssl_verify_client on` does not ask it. In nginx, a short list answers it [6]:

```text {on="web, Debian 13, nginx"}
map $ssl_client_s_dn $allowed {
    default            0;
    "CN=accounting"   1;
}
```

In the `server` block, below `ssl_verify_client on;`, there is then:

```text {on="web, Debian 13, nginx"}
if ($allowed = 0) { return 403; }
```

Tried with nginx 1.24:

| Caller | only `ssl_verify_client on` | with the list as well |
|---|---|---|
| without a certificate | 400 | 400 |
| `webshop`, valid certificate | **200** | 403 |
| `accounting`, valid certificate | 200 | 200 |

The manual page of `httpd` on OpenBSD names no setting for such a list. There, the application behind it decides.

**What the list does not solve:**

- Whoever takes over *accounting* has its key and may do everything it may. The PDF service must still check what it is given (chapter @untrusted-input).
- If accounting passes jobs from the form on without checking them, the form gets in by this detour after all. The technical term is **confused deputy**.
- The certificate names the service and not the person who is using it right now.

For two or three services, a firewall and such a list are enough. If thirty are running in a cluster, software issues the certificates and renews them. Chapter @kubernetes shows that.

## The YubiKey in operation

This section and part E of the exercise need a device. Why a security key helps, and which rules apply in everyday life, is in section @yubikey-keys-you-can-touch.

So far, all keys in this chapter are files, and files can be copied. On a YubiKey they are stored in such a way that they do not leave the device.

> **Careful:** The commands in this section were not run on a real device. Try them with an empty key first.

### One device, several functions

A YubiKey of the 5 series contains several applications that are separate from each other, each with its own PIN [2]. The cheaper *Security Key Series* is essentially limited to FIDO.

| Application | What for | PIN from the factory |
|---|---|---|
| **FIDO2** | Sign-in on the web, passkeys, SSH | none, you set it |
| **PIV** (Personal Identity Verification) | Certificates as on a smart card: client certificates from section @client-certificates-the-visitor-shows-an-id-too, Windows sign-in | `123456`, for unblocking (PUK, PIN unblocking key) `12345678` |
| **OpenPGP** | Private GPG keys from section @gpg-protecting-files-and-email | `123456`, for administration `12345678` |
| **OATH** (Initiative for Open Authentication) | One-time passwords (OTP) as in an authenticator app | none |

Change the preset PINs before you use a function. The program `ykman` does this:

```console {on="Debian 13, YubiKey"}
$ ykman info
$ ykman fido access change-pin
$ ykman piv access change-pin
$ ykman piv access change-puk
$ ykman openpgp access change-pin
$ ykman openpgp access change-admin-pin
```

Do not forget the PUK and the administration PIN. Whoever knows them can set a blocked PIN anew.

After eight wrong attempts, the FIDO2 application blocks itself. Then only a reset helps, and that deletes all FIDO2 entries.

### SSH with a security key

OpenSSH has supported FIDO2 since version 8.2, and the PIN prompt in the following example since 8.4 [3]. You create a key with the ending `-sk`:

```console {on="admin, Debian 13, YubiKey"}
$ ssh-keygen -t ed25519-sk -O verify-required -C "jonas@yubikey-1"
$ ssh-copy-id -i ~/.ssh/id_ed25519_sk.pub jonas@10.10.10.1
```

`verify-required` demands PIN *and* touch at every sign-in. There is a file `id_ed25519_sk` in `~/.ssh` afterwards, but it is only a reference. Without the device it is worthless. With `-O resident`, the YubiKey stores this reference as well. You can then get it back on another computer with `ssh-keygen -K`, but so can a thief with your PIN.

The server can enforce both. To do this, enter in `/etc/ssh/sshd_config`:

```text {on="fw, OpenBSD 8.0, SSH"}
PubkeyAuthOptions verify-required
```

Check first whether all keys in `authorized_keys` come from a security key. Ordinary keys know no PIN, so the setting affects only those with `-sk`. If you want to rule out ordinary ones completely, remove them from the file.

> **macOS:** The `ssh` that Apple supplies cannot handle these keys. Install OpenSSH with `brew install openssh` and make sure that the Homebrew directory comes first in the `PATH`. `which ssh-keygen` shows which program you are using [3].

### GPG keys on the YubiKey

With `gpg --edit-key jonas@office.example` and the command `keytocard`, you move a private key to the device. *Move* is meant literally: after saving, it is no longer on the disk, and it cannot be brought back from the YubiKey. Back it up first with `gpg --armor --export-secret-keys` to a storage medium that you keep locked away. Otherwise all encrypted files are lost along with the device.

Unlike FIDO2, the OpenPGP application demands no touch from the factory [4]. As long as the device is plugged in and the PIN has been entered, malware could use it unnoticed. Switch on the touch for signing and decrypting:

```console {on="Debian 13, YubiKey"}
$ ykman openpgp keys set-touch sig on
$ ykman openpgp keys set-touch enc on
```

## A register of keys and certificates

The third entry from the story at the beginning would have been noticed in a list at once. Keep it like the asset inventory from chapter @nmap, one row per key:

| Key or certificate | Whom does it belong to? | Where entered? | Valid until | If lost |
|---|---|---|---|---|
| SSH `jonas@admin` | Jonas | `fw`, `web` | checked every year | remove the line from `authorized_keys` |
| Certificate `web.lab.example` | Jonas, stand-in Mira | `web` | January 24, 2027 | issue a new one |
| Client certificate `jonas` | Jonas | laptop | March 25, 2027 | put it on the revocation list |
| Lab CA | Jonas | encrypted storage medium in the cabinet | December 25, 2027 | issue all client certificates anew |

Names and places go into the list, never the private keys themselves. The column *Valid until* also belongs in a calendar that more than one person reads. `openssl` shows the expiry date of a file:

```console {on="Debian 13, OpenSSL"}
$ openssl x509 -noout -enddate -in certificate.pem
```

With `-checkend 1209600`, the same command answers whether the certificate will still be valid in 14 days. This turns it into a check that a script does every night.

## Exercise: Key instead of password, ID instead of trust

**Part A: Changing SSH over (30 minutes).** Change the access from `admin` to `fw` over to keys as in section @ssh-remote-access-with-a-key. Take a snapshot first. Then provide these three proofs:

| No. | Attempt | Expected |
|---|---|---|
| 1 | Sign-in with the key | succeeds |
| 2 | `ssh -o PubkeyAuthentication=no jonas@10.10.10.1` | is refused without asking for a password |
| 3 | `ssh root@10.10.10.1` | is refused |

Proof 1 is the counter-check. Without it, all you would know from proof 2 is that *nobody* gets in anymore.

**Part B: Creating and checking a certificate (20 minutes).** Create a certificate of your own on `web` and start a small test server with it:

```console {on="web, Debian 13, OpenSSL"}
$ openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 30 \
    -subj /CN=web.lab.example \
    -addext "subjectAltName=DNS:web.lab.example,IP:10.10.30.10" \
    -keyout key.pem -out certificate.pem
$ openssl s_server -accept 8443 -key key.pem -cert certificate.pem -www
```

Open a second window on `web` and enter `10.10.30.10 web.lab.example` in `/etc/hosts`. Fetch the page three times and explain the differences:

```console {on="web, Debian 13"}
$ curl https://web.lab.example:8443/
$ curl --cacert certificate.pem https://web.lab.example:8443/
$ curl --cacert certificate.pem https://localhost:8443/
```

**Part C: Both sides show their ID (30 minutes).** You build a small certificate authority on `web` and issue a client certificate to Jonas:

```console {on="web, Debian 13, OpenSSL"}
$ openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 365 \
    -subj /CN=Lab-CA -keyout ca.key -out ca.pem
$ openssl req -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes \
    -subj /CN=jonas -keyout jonas.key -out jonas.csr
$ printf 'basicConstraints=CA:FALSE\nkeyUsage=digitalSignature\nextendedKeyUsage=clientAuth\n' > client.ext
$ openssl x509 -req -in jonas.csr -CA ca.pem -CAkey ca.key -CAcreateserial \
    -days 90 -extfile client.ext -out jonas.pem
```

The second command creates a *request* (`.csr`), the fourth signs it. The line `extendedKeyUsage=clientAuth` states that Jonas may use it to identify himself as a client but cannot run a server with it. In real operation, Jonas creates the key and the request on *his* device and sends you only the request. The key of the certificate authority then gets a passphrase and is not kept on the web server.

Restart the test server from Part B, this time with a client certificate required:

```console {on="web, Debian 13, OpenSSL"}
$ openssl s_server -accept 8443 -key key.pem -cert certificate.pem \
    -CAfile ca.pem -Verify 1 -verify_return_error -www
```

As a forgery, also create a self-signed certificate that is made out to `jonas` as well, and fetch the page three times:

```console {on="web, Debian 13, OpenSSL"}
$ openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 30 \
    -subj /CN=jonas -keyout forged.key -out forged.pem
$ curl --cacert certificate.pem https://web.lab.example:8443/
$ curl --cacert certificate.pem --cert jonas.pem  --key jonas.key  https://web.lab.example:8443/
$ curl --cacert certificate.pem --cert forged.pem --key forged.key https://web.lab.example:8443/
```

**Part D: Showing an ID and being allowed (45 minutes).** On `web`, use the commands from Part C to issue two more client certificates, for `accounting` and `webshop`. Create a file `ca.cnf` with which the certificate authority keeps a revocation list:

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

Then create the two files that it names, and the first list:

```console {on="web, Debian 13, OpenSSL"}
$ touch index.txt && echo 01 > crlnumber
$ openssl ca -config ca.cnf -gencrl -out ca.crl
```

Copy `certificate.pem`, `key.pem`, `ca.pem` and `ca.crl` to `/etc/nginx/lab/` and write `/etc/nginx/conf.d/pdf.conf`. The file begins with the `map` block from section @which-service-may-call-which. After that comes:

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

Check with `nginx -t` and start with `systemctl start nginx`. Call the service three times: without a certificate, as `webshop` and as `accounting`. Then remove the `#` in front of the line with `if`, reload and repeat all three calls. Note down six results. Finally you revoke the certificate of accounting and renew the list:

```console {on="web, Debian 13, OpenSSL"}
$ openssl ca -config ca.cnf -revoke accounting.pem
$ openssl ca -config ca.cnf -gencrl -out ca.crl
```

Copy `ca.crl` to `/etc/nginx/lab/` again and reload nginx. What does accounting get now? Issue it a *new* certificate with the same name and try once more.

**Part E: With a YubiKey (optional, 20 minutes).** On your own computer, create an SSH key as in section @the-yubikey-in-operation and enter it on `fw`. Prove three things: the sign-in succeeds with the device, it fails without the device, and it fails if you do not touch it.

**Part F: Tidying up (15 minutes).** Create the register from section @a-register-of-keys-and-certificates for your lab. Enter everything that was created in Parts A to E. Then check with `-checkend` which certificate will still be valid in 60 days.

**Part G: The path of the mail (10 minutes).** On your own computer, query DS and TLSA for your own domain and for two business partners, as in section @certificates-in-the-name-system-dnssec-and-dane.

<details>
<summary>Hints</summary>

**Part B:** The first call fails because the issuer is unknown. The second succeeds because you explicitly named the certificate as trusted and the name matches. The third fails although it is the *same* server with the *same* certificate: `localhost` is not in the list of names. This is exactly the check that keeps a strange server from identifying itself with a genuine but different certificate.

**Part C:** The first call ends with `certificate required`, the second succeeds, the third ends with `unknown ca`. The *name* in the certificate does not help the forger. What counts is who signed it. On the page of the second call you find the details `Issuer: CN=Lab-CA` and `Subject: CN=jonas`. Two messages are worth comparing: with TLS 1.3, the error appears only when the answer is read, because the client considers its part of the connection setup finished already. nginx does not end the connection abruptly but answers with error 400 and the note `No required SSL certificate was sent`.

**Part D:** The six results are in the table in section @which-service-may-call-which. After the revocation, accounting gets error 400, because nginx already rejects the certificate. The new certificate is accepted with 200: what is revoked is the serial number, not the name. In practice this means: if you want to shut out a service completely, take it off the list. If only its key is lost, revoke the certificate. Afterwards, stop nginx with `systemctl stop nginx`.

**Part F:** The certificate from Part B is valid for 30 days, and the command reports `Certificate will expire` for it. The client certificate from Part C is valid for 90 days and passes the check. Do not forget `forged.pem` in the list: leftovers from exercises must be entered or deleted too.

**Part G:** Silence is the normal case for both questions. Note it down as a question for the hosting company.

</details>

### How to check your solution

- All three proofs from Part A have the expected result.
- Your private key is protected by a passphrase.
- For each of the three calls in Part B, you can say which of the four checks from section @tls-how-does-the-browser-know-who-it-is-talking-to succeeded or failed.
- In Part C exactly one of the three calls succeeds, and you can explain why.
- In Part D, `webshop` gets in without the list and no longer gets in with it.
- For every entry in `authorized_keys` there is a row in the register.

## Summary

- SSH keys replace passwords. Compare the fingerprint of the server the first time.
- You switch off passwords only when the sign-in with a key is proven to work.
- It is best if certificates renew themselves. Forgotten ones are a frequent cause of outages.
- DNSSEC and DANE protect the path of the mail. Your part is a signed domain and the choice of the provider.
- With client certificates, the visitor shows an ID too. They need a certificate authority of your own and a plan for revoking.
- A valid certificate says who is calling. A list decides whether the caller may.
- A YubiKey keeps SSH keys, certificates and GPG keys in such a way that nobody can copy them.
- Every key needs a name, a place and an end.

### Review questions

1. A colleague leaves the office. All passwords are changed. What may have been forgotten?
2. Why do you use a certificate authority of your own for client certificates and not Let's Encrypt?
3. SSH reports `REMOTE HOST IDENTIFICATION HAS CHANGED`. What do you do before you delete the old entry?
4. Since last night, all clients have been turned away although their certificates are still valid. What can be the reason?
5. An internal service demands a client certificate from your own certificate authority. Who gets in?

<details>
<summary>Answers</summary>

1. Their SSH keys in the `authorized_keys` files. Then there is access to services that do not depend on the central password. Their client certificate and their security key must be blocked as well.
2. The server lets in everybody whose certificate was signed by the authority you entered. With a public authority, that would be any stranger.
3. Find out whether the server was reinstalled, and compare the fingerprint on its console. If it does not match, you are talking to a different one.
4. The revocation list has probably expired. The server can then no longer check what is revoked and turns everybody away.
5. Everybody to whom you ever issued a certificate, as long as it is valid. If you want only certain callers, you also need a list of allowed names.

</details>

### New terms

SSH key, DANE, MTA-STS, DS record, client certificate, mutual TLS, certificate revocation list, authorization, confused deputy. Short explanations are in the glossary (chapter @glossary).

### What comes next

The access to your lab now depends on keys. What travels over the lines, you have only guessed so far. Chapter @traffic-analysis shows you how to capture and read the traffic.

## Sources {-}

1. OpenBSD manual page httpd.conf(5), <https://man.openbsd.org/httpd.conf>
2. Yubico: YubiKey Technical Manual, Protocols and Applications, <https://docs.yubico.com/hardware/yubikey/yk-tech-manual/yk5-apps.html>
3. Yubico: Securing SSH Authentication with FIDO2 Security Keys, <https://developers.yubico.com/SSH/Securing_SSH_with_FIDO2.html>
4. Yubico: YubiKey Manager CLI Guide, OpenPGP Commands, <https://docs.yubico.com/software/yubikey/tools/ykman/OpenPGP_Commands.html>
5. Let's Encrypt: Ending TLS Client Authentication Certificate Support in 2026, <https://letsencrypt.org/2025/05/14/ending-tls-client-authentication.html>
6. nginx: Module ngx_http_ssl_module and ngx_http_map_module, <https://nginx.org/en/docs/http/ngx_http_ssl_module.html>
7. BSI: TR-03108 Secure Email Transport, version 2.0, June 1, 2023, sections 4.1.5 to 4.1.10, <https://www.bsi.bund.de/dok/TR-03108-en>
8. BSI: E-Mail-Checker (in German), retrieved on December 28, 2026, <https://www.bsi.bund.de/DE/Themen/Verbraucherinnen-und-Verbraucher/Informationen-und-Empfehlungen/Onlinekommunikation/E-Mail-Sicherheit/E-Mail-Checker/E-Mail-Checker_node.html>
9. CaptainDNS: DANE/TLSA, die Komplettanleitung (the complete guide, in German), retrieved on December 28, 2026, <https://www.captaindns.com/de/blog/dane-tlsa-complete-guide>
