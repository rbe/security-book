# The Web Proxy as a Doorkeeper

**Learning goal:** After this chapter you can put a web proxy in front of a web application that you cannot change. The proxy limits requests, puts a login in front, and checks attack patterns and files. You can also decide whether the office should open and check its outgoing traffic too.

**Prerequisites:** Chapters @lab, @keys-and-certificates, @confining-services, @owasp and @untrusted-input. On the Proxmox host, you need another 4 GB of memory and 20 GB of space.

> **Tested with:** All parts ran together in December 2026 on a test machine with Debian 13, not in the lab on Proxmox: nginx 1.26, OAuth2 Proxy 7.15.6, Dex 2.46.1, Coraza with CRS 4.25.3, ClamAV 1.4.6, Squid 6.13 and c-icap 0.5.10. The browser was `curl`. For the lines from step 5, we checked with `curl` that they arrive, with a small program in place of OAuth2 Proxy, but not what a real browser does with them. OAuth2 Proxy was the program from the project's release page, in an image we built ourselves, not the ready-made image from `quay.io`. ClamAV knew only the detection rule from this chapter, because the test machine could not download the large database. We did not try out the second factor, a login through Microsoft or Google, and Keycloak. The section about opening TLS is not legal advice and has not been reviewed by a lawyer.

## A program nobody maintains any more

The planning office's time tracking is a small web application from 2014. The vendor still exists, updates no longer do. A password may have at most eight characters, a second factor is not provided for, and after a hundred wrong attempts the same thing happens as after one: nothing.

Now everybody is supposed to enter their hours from home. "Then just make it secure," says the boss. Jonas does not have the source code. He cannot change a comma in the application. But he can put somebody in front of it.

## One place that everything has to pass

You know the **reverse proxy** from chapter @university-network. It accepts every request, checks it and passes it on. It can do four things that the old application lacks:

![A request goes through four checks at the web proxy before it reaches the application. The direct way is blocked](../images/stations.svg)

*Figure: Four stations in front of an application. All four are worthless if somebody can walk around them.*

| Station | What it keeps out | What it does not notice |
|---|---|---|
| **Limiting** (rate limiting) | trying out passwords, counting through numbers | a few targeted requests |
| **Signing in** (authentication) | everybody without an account | what a signed-in person is not allowed to do |
| **Recognizing patterns** (web application firewall) | known attacks such as SQL injection | valid requests from the wrong person |
| **Checking files** (content scanning) | known malware | unknown and encrypted malware |

Two conditions apply:

1. **No way past the proxy.** The application accepts only connections from the proxy.
2. **Headers from outside are claims.** The proxy overwrites every header that the application believes. RFC 9700 demands this too [1].

The doorkeeper does not help against a large DDoS attack. Then the line is already full before a request reaches it.

## The doorkeeper in the lab

The Juice Shop from chapter @owasp plays the application that nobody can change. A new machine `proxy` in the DMZ goes in front of it.

### Step 1: The machine

Create it from the template and download everything while it is still connected to `vmbr0`:

```console {on="Proxmox VE"}
# qm clone 900 232 --name proxy --full
# qm set 232 --memory 4096
# qm start 232
```

On the new machine:

```console {on="proxy, Debian 13"}
proxy# apt update
proxy# apt install clamav-daemon clamdscan \
    squid-openssl c-icap libc-icap-mod-virus-scan
proxy# systemctl disable --now squid c-icap
proxy$ podman pull ghcr.io/coreruleset/coraza-crs:4.25-caddy-alpine-lts
proxy$ podman pull docker.io/dexidp/dex:v2.46.1
proxy$ podman pull quay.io/oauth2-proxy/oauth2-proxy:v7.15.6
```

ClamAV fetches its database in the process, which takes a few minutes. Wait until `ls /var/lib/clamav` shows the files `main` and `daily`. After that, the machine moves with `qm set 232 --net0 virtio,bridge=vmbr30` and gets the address `10.10.30.20/24` with the gateway `10.10.30.1`.

### Step 2: Rules and names

Begin in the matrix, as always:

| No. | From | To | Allowed | What for? |
|---|---|---|---|---|
| 16 | LAN, guest network | `proxy` | TCP 443 | Applications through the web proxy |
| 17 | LAN | `proxy` | TCP 3128 | Checked way to the internet |
| 18 | `admin` | `proxy` | SSH | Administration |

In `/etc/pf.conf` on `fw`, they go before `pass out inet`. The macro `admin` is already there from chapter @setting-up-pf:

```text {on="fw, OpenBSD 8.0, pf"}
proxy = "10.10.30.20"

# --- To the web proxy ---
pass in on { $lan $guest } inet proto tcp to $proxy port 443         # (16)
pass in on $lan inet proto tcp from $lan:network to $proxy port 3128 # (17)
pass in on $lan inet proto tcp from $admin to $proxy port 22         # (18)
```

On `proxy`, `office` and `admin`, enter in `/etc/hosts`:

```text {on="proxy, Debian 13"}
10.10.30.20 shop.lab.example login.lab.example
```

### Step 3: A certificate

On `proxy`, a small certificate authority is enough, as you know it from chapter @keys-and-certificates:

```sh {on="proxy, Debian 13, nginx"}
mkdir -p /etc/nginx/lab && cd /etc/nginx/lab
openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 365 \
    -subj "/CN=Lab CA" -keyout ca.key -out ca.pem
openssl req -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes \
    -subj "/CN=shop.lab.example" -keyout proxy.key -out proxy.csr
echo "subjectAltName=DNS:shop.lab.example,DNS:login.lab.example" > names
openssl x509 -req -in proxy.csr -CA ca.pem -CAkey ca.key -CAcreateserial \
    -days 300 -extfile names -out proxy.pem
```

Copy `ca.pem` to `office` and import it in Firefox under "View Certificates", "Authorities".

### Step 4: The headers for the application

This file is the most important part of the whole setup. Create it as `/etc/nginx/lab/headers.conf`:

```text {on="proxy, Debian 13, nginx" file="/etc/nginx/lab/headers.conf"}
# Everything the application believes is set here, never passed on.
proxy_set_header Host              $host;
proxy_set_header X-Real-IP         $remote_addr;
proxy_set_header X-Forwarded-For   $remote_addr;
proxy_set_header X-Forwarded-Proto https;
proxy_set_header X-Forwarded-Uri   $request_uri;
proxy_set_header X-User            $user;
```

`X-Forwarded-For` gives the application the visitor's address, because the application itself now sees only the proxy. `X-User` gives the name from the login.

### Step 5: What the proxy adds to the answers

The other direction counts too. The browser protects its user only if the server asks for it, and a program from 2014 does not ask. The proxy can add the missing lines to every answer, without touching the application. Create `/etc/nginx/lab/answers.conf`:

```text {on="proxy, Debian 13, nginx" file="/etc/nginx/lab/answers.conf"}
# Added to every answer, with "always" also to error pages.
add_header Strict-Transport-Security "max-age=86400" always;
add_header X-Content-Type-Options "nosniff" always;
add_header Content-Security-Policy "frame-ancestors 'self'" always;
add_header Content-Security-Policy-Report-Only "default-src 'self'" always;
# If the application sends this line too, only ours remains.
proxy_hide_header X-Content-Type-Options;
# The session cookie of the application. Put its name here.
proxy_cookie_flags session secure httponly samesite=lax;
```

Each line closes one gap:

| Line | What the browser does |
|---|---|
| `Strict-Transport-Security` | calls this name only over HTTPS from now on, even if somebody types or links `http://` |
| `X-Content-Type-Options` | does not guess what kind of file it has received. An uploaded text does not become a program |
| `frame-ancestors 'self'` | shows the application only inside its own pages, which stops clickjacking |
| `...-Report-Only` | reports in its console what a strict Content Security Policy would block, and blocks nothing |
| `proxy_cookie_flags` | sends the session cookie only encrypted, hides it from program code and leaves it out of most requests from foreign pages |

You know the last three from chapter @untrusted-input. The first is called **HSTS** (HTTP Strict Transport Security). Without it, the very first request may go out unencrypted, and somebody in the same Wi-Fi can answer it instead of your server. With it, the browser remembers the instruction for as many seconds as `max-age` says, here one day. During this time, it also offers no button for getting past a certificate warning [2].

> **Careful:** You cannot take HSTS back from the outside. If your certificate expires, everybody who was there before is locked out until it is renewed. So begin with one day. When renewing the certificate has worked by itself a few times, raise the value to one year (`31536000`). Add `includeSubDomains` only if really every name below this one speaks HTTPS.

Introduce the other lines with care as well:

- **The full Content Security Policy** first runs only as `Report-Only`. Old applications often have program code in the middle of the page, and a strict policy would stop it. Use every function once and read the browser's console. When only expected reports are left, move the rules into the real line, next to `frame-ancestors`.
- **`httponly`** breaks an application whose own program code reads the cookie. Then leave out this one word and keep the other two.
- **The Juice Shop gains nothing from the last line.** Its cookie `token` is set by program code in the browser and never passes the proxy as an answer. A proxy can only change what goes through it.

nginx takes `add_header` over from the level above only if there is not a single such line further down [3]. So write no `add_header` into a `location` block, or include the file there again.

### Step 6: The proxy

The file `/etc/nginx/conf.d/shop.conf`:

```text {on="proxy, Debian 13, nginx" file="/etc/nginx/conf.d/shop.conf"}
limit_req_zone $binary_remote_addr zone=pages:10m    rate=10r/s;
limit_req_zone $binary_remote_addr zone=login:10m rate=1r/s;
limit_req_status 429;

server {
    listen 443 ssl;
    server_name shop.lab.example;
    ssl_certificate     /etc/nginx/lab/proxy.pem;
    ssl_certificate_key /etc/nginx/lab/proxy.key;
    client_max_body_size 10m;

    include lab/headers.conf;
    include lab/answers.conf;
    auth_request /oauth2/auth;
    auth_request_set $user $upstream_http_x_auth_request_email;
    error_page 401 = @login;
```

The first lines define two speeds, a fast one for pages and a slow one for logins. After that, every request goes to `/oauth2/auth` first. Whoever is not signed in lands at `@login`. Now come the addresses that lead to an application:

```text {on="proxy, Debian 13, nginx" file="/etc/nginx/conf.d/shop.conf"}
    location / {
        limit_req zone=pages burst=60 nodelay;
        proxy_pass http://127.0.0.1:8080;
    }
    location = /rest/user/login {
        limit_req zone=login burst=5 nodelay;
        proxy_pass http://127.0.0.1:8080;
    }
    location /receipts/ {
        limit_req zone=login burst=5 nodelay;
        proxy_pass http://127.0.0.1:8090;
    }
```

The login itself must work without a login, so `auth_request` is off here. Only nginx may call the address that checks (`internal`):

```text {on="proxy, Debian 13, nginx" file="/etc/nginx/conf.d/shop.conf"}
    location /oauth2/ {
        auth_request off;
        proxy_pass http://127.0.0.1:4180;
    }
    location = /oauth2/auth {
        internal;
        auth_request off;
        proxy_pass_request_body off;
        proxy_set_header Content-Length "";
        include lab/headers.conf;
        proxy_pass http://127.0.0.1:4180;
    }
```

Whoever is not signed in is sent to the login and comes back to the same page afterwards:

```text {on="proxy, Debian 13, nginx" file="/etc/nginx/conf.d/shop.conf"}
    location @login {
        auth_request off;
        return 302 /oauth2/start?rd=$request_uri;
    }
}
```

The central login gets a name and a `server` block of its own:

```text {on="proxy, Debian 13, nginx" file="/etc/nginx/conf.d/shop.conf"}
server {
    listen 443 ssl;
    server_name login.lab.example;
    ssl_certificate     /etc/nginx/lab/proxy.pem;
    ssl_certificate_key /etc/nginx/lab/proxy.key;
    include lab/answers.conf;
    location / {
        limit_req zone=login burst=5 nodelay;
        proxy_set_header Host $host;
        proxy_pass http://127.0.0.1:5556;
    }
}
```

Behind `127.0.0.1` are the four helpers that are added in the next sections: OAuth2 Proxy (4180), Dex (5556), the web application firewall (8080) and the intake for files (8090). Check with `nginx -t` and start with `systemctl enable --now nginx`.

> **The trap with the headers:** nginx takes `proxy_set_header` over from the level above only if there is *not a single* such line further down [4]. If you write even one line of your own into a `location` block, all the others are gone there. We tried it out. Mira was signed in, sent the line `X-User: boss@lab.example` along herself, and the application greeted her as the boss. That is why the lines are in a file that every block with lines of its own includes once more.

### Step 7: Closing the way past

So far, the whole LAN still reaches the Juice Shop directly on port 3000. So on `web`, `/etc/nftables.conf` gets the ruleset from section @the-host-firewall-on-servers. After the line for SSH, you add:

```text {on="web, Debian 13, nftables"}
    ip saddr 10.10.30.20 tcp dport { 443, 3000 } accept
```

The container runs without administrator rights, so the chain `input` decides (section @containers-and-the-host-firewall). Rules 4 and 5 on `fw` are now unnecessary. In a real network, you delete them as soon as everything works. In the lab they stay, because later chapters need the direct way again.

## Limiting requests

The first three lines of the configuration determine *by what* the counting is done and how much is allowed. `rate=1r/s` lets one request per second through, `burst=5` a reserve for impatient people. Twelve attempts to sign in at the same time with a wrong password resulted in:

| Response | Number |
|---|---|
| 401, wrong password | 7 |
| 429, too many requests | 5 |

A real employee notices nothing of this. A program that tries a million passwords now needs eleven days instead of an hour.

- **Count by the address of the connection,** never by `X-Forwarded-For`. The visitor writes this line themselves. In our experiment, a script with invented addresses got past a limit set up like that entirely. With the setting above, the invented line made no difference.
- **There are often many people behind one address,** a whole office or a mobile network. Set the limit for normal pages generously, and only the one for the login tightly. Usually only the application or the central login can count per account.
- **Respond with 429.** By default, nginx says 503, that is, "overloaded", and somebody looks for the fault at the wrong end.
- **Measure first.** With `limit_req_dry_run on`, nginx counts along but rejects nothing [5]. After a week, you know whom your limit would have hit.

## Putting the login in front

Two names are constantly mixed up here:

| | OAuth 2.0 | OpenID Connect (OIDC) |
|---|---|---|
| Question | What may this app do in my name? | Who is this? |
| Result | access token | an ID token as well |
| Example | A calendar app reads Mira's appointments | Mira signs in to the time tracking with her office account |

**OpenID Connect** builds on OAuth [6]. For our purpose you need it: the proxy wants to know *who* is coming. This is how it goes:

1. Mira opens the time tracking. The proxy does not know her and sends the browser to the central login (identity provider).
2. There she enters her password and second factor. Neither the proxy nor the old application sees the password.
3. The browser comes back with a one-time code. The proxy exchanges it directly at the central login for the ID token.
4. The proxy sets a cookie and passes Mira's name on in a header.

This gives even a program from 2014 a second factor. And when somebody leaves the office, you lock *one* account. The price: if the central login fails, nobody gets in anymore (chapter @central-login).

### In the lab: Dex and OAuth2 Proxy

The matching nginx module belongs to the commercial edition [7]. With the free one, nginx asks a helper program through `auth_request`, here **OAuth2 Proxy**. The central login is played by **Dex**, a small program that issues ID tokens. It cannot do a second factor itself. In the office, Microsoft Entra ID, Google or a service of your own such as Keycloak is in this place.

As a normal user on `proxy`, create the file `dex.yaml`:

```yaml {on="proxy, Debian 13, Podman" file="dex.yaml"}
issuer: https://login.lab.example
storage:
  type: memory
web:
  http: 0.0.0.0:5556
oauth2:
  skipApprovalScreen: true
staticClients:
  - id: webproxy
    name: Webproxy
    secret: SECRET_1
    redirectURIs: ['https://shop.lab.example/oauth2/callback']
```

`staticClients` lists who may have people signed in by Dex, here only the proxy. The only account in the lab is Mira's:

```yaml {on="proxy, Debian 13, Podman" file="dex.yaml"}
enablePasswordDB: true
staticPasswords:
  - email: mira@lab.example
    username: mira
    userID: "1001"
    hash: "HASH"
```

And `oauth2-proxy.cfg`:

```text {on="proxy, Debian 13, Podman" file="oauth2-proxy.cfg"}
provider = "oidc"
oidc_issuer_url = "https://login.lab.example"
provider_ca_files = ["/etc/lab/ca.pem"]
client_id = "webproxy"
client_secret = "SECRET_1"
cookie_secret = "SECRET_2"
redirect_url = "https://shop.lab.example/oauth2/callback"
code_challenge_method = "S256"
approval_prompt = "auto"
email_domains = ["lab.example"]
```

This much concerns the central login. The rest says how nginx reaches the helper and what the cookie looks like:

```text {on="proxy, Debian 13, Podman" file="oauth2-proxy.cfg"}
http_address = "127.0.0.1:4180"
reverse_proxy = true
trusted_proxy_ips = ["127.0.0.1"]
upstreams = ["static://202"]
set_xauthrequest = true
skip_provider_button = true
cookie_name = "__Host-login"
cookie_samesite = "lax"
cookie_expire = "8h"
```

For `SECRET_1` and `SECRET_2`, insert one output each of `openssl rand -hex 16`, with `SECRET_1` the same in both files. `htpasswd -BnC 12 mira` makes the `HASH` for you; take everything after `mira:`. Then start both. The files contain secrets, so they go in as Podman secrets:

```sh {on="proxy, Debian 13, Podman"}
podman secret create dex dex.yaml
podman secret create oauth oauth2-proxy.cfg
podman run -d --name dex -p 127.0.0.1:5556:5556 --cap-drop=all \
    --secret dex,uid=1001,mode=0400 \
    docker.io/dexidp/dex:v2.46.1 dex serve /run/secrets/dex
podman run -d --name login --network=host --cap-drop=all \
    --secret oauth,uid=65532,mode=0400 -v /etc/nginx/lab/ca.pem:/etc/lab/ca.pem:ro \
    quay.io/oauth2-proxy/oauth2-proxy:v7.15.6 --config=/run/secrets/oauth
```

With `--network=host`, OAuth2 Proxy uses the computer's network, because it has to reach `login.lab.example` and thus the computer's own address. It still listens only on `127.0.0.1`.

Some lines deserve a second look. `redirectURIs` gives the return address in full. Wildcards are forbidden in this place, otherwise the one-time code ends up with somebody else [1]. `code_challenge_method` switches on **PKCE** (Proof Key for Code Exchange): only whoever began the login can redeem the code. And `trusted_proxy_ips` tells OAuth2 Proxy whose headers it may believe. Without this line, it believes everybody.

OAuth2 Proxy itself showed in 2026 how important this is. With certain settings, it believed the header `X-Forwarded-Uri` from a visitor and let them onto protected pages without a login (CVE-2026-40575, severity 9.1, fixed in 7.15.2) [8]. So the doorkeeper needs updates too, and before all the others.

### What the login does not solve

The proxy now knows *who* is there. It does not know whether Mira may see basket number 1. The application must check that, as in chapter @owasp.

## Detecting attack patterns

pf decides by address and port. Port 443 is open, and with that its work is done. A **web application firewall** (WAF) reads the request itself. It consists of two parts: an engine that takes requests apart, and a ruleset that describes attacks. The widely used free ruleset is the **CRS** (Core Rule Set) by OWASP. For new installations, the project recommends the engine Coraza [9]. Both are available ready-made as a container:

```sh {on="proxy, Debian 13, Coraza"}
mkdir -p exceptions
podman run -d --name waf -p 127.0.0.1:8080:8080 -e BACKEND=10.10.30.10:3000 \
    -e CORAZA_RULE_ENGINE=DetectionOnly -v ./exceptions:/opt/coraza/config.d:ro \
    --cap-drop=all --cap-add=NET_BIND_SERVICE --security-opt no-new-privileges \
    ghcr.io/coreruleset/coraza-crs:4.25-caddy-alpine-lts
```

Every rule that matches gives points. From five points up, the request is rejected. `DetectionOnly` means: only write it down. This is how it looked for us:

| Request | only watching | blocking |
|---|---|---|
| Search for `apple` | 200 | 200 |
| SQL injection in the search field | gets through, error 500 from the application | **403** |
| Script in the search field | 200 | **403** |
| somebody else's basket, after your own login | 200 | **200** |

The last row is the scene from chapter @owasp. The number is valid, only the person is the wrong one. There is no pattern for that.

### Introducing it in four steps

1. **Watch,** for a few weeks.
2. Go through the **false alarms** (false positives). The CRS took the search for `1 or 2 = 3` for an attack. An exception is as narrow as possible: *one* rule, *one* field, *one* address. The number of the rule is in `podman logs waf` after `id`. Create `exceptions/search.conf` and restart the container:

   ```text {on="proxy, Debian 13, Coraza" file="exceptions/search.conf"}
   SecRule REQUEST_FILENAME "@streq /rest/products/search" \
       "id:100001,phase:1,pass,nolog,ctl:ruleRemoveTargetById=RULE_NUMBER;ARGS:q"
   ```

3. Switch on **blocking**: delete the container and start it again without the line `CORAZA_RULE_ENGINE`.
4. **Stricter levels** (paranoia level) only if somebody has time for the false alarms.

A WAF is worthwhile in front of an application that you cannot change, and to bridge the time until an update is there (virtual patching). Give this bridge an expiry date, like every exception from chapter @vulnerabilities. It can be bypassed too: researchers found 1,207 ways past five widely used products, because WAF and application read the same request differently [10]. So its rules need updates like any program. And its log contains what people type. It falls under the rules from chapter @data-protection.

## Checking files from strangers

Job applications, receipts, building plans: many applications accept files. IT-Grundschutz demands a check for malware for published files and a maximum size for uploads (APP.3.2.A3) [11]. First you should know what a virus scanner can do. We put a harmless test file with a detection rule of its own into four kinds of packaging:

| File | ClamAV, default | with the two lines below |
|---|---|---|
| Test file | found | found |
| in a ZIP | found | found |
| in a ZIP with a password | **OK** | reported |
| at the end of 110 MB of zeros | **OK** | reported |

So "OK" also means "could not look inside". You change this in `/etc/clamav/clamd.conf`. `AlertEncrypted` and `AlertExceedsMax` are missing there, so append them:

```text {on="proxy, Debian 13, ClamAV"}
AlertEncrypted true
AlertExceedsMax true
```

A detection rule of your own is a single line. It shows well how a scanner works: it compares with a list. What is not on it, it does not find.

```sh {on="proxy, Debian 13, ClamAV"}
echo "Receipt-Test:0:*:$(printf LAB-TEST-FILE | od -An -tx1 | tr -d ' \n')" > /var/lib/clamav/lab.ndb
systemctl restart clamav-daemon
```

### An intake that checks

The Juice Shop cannot be changed. So a small program of its own accepts receipts. It implements the rules from section @the-server-as-a-messenger-ssrf-and-paths: limit the size, recognize the type by the content, have it scanned, store it under a new name and outside the web directory. It is called `/usr/local/bin/intake.py`:

```python {on="proxy, Debian 13, Python" file="/usr/local/bin/intake.py"}
#!/usr/bin/env python3
"""Receives documents from strangers: checks size and type, scans, stores under a new name."""
import os, secrets, subprocess, tempfile
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

FOLDER = "/srv/receipts"
LIMIT = 5_000_000
TYPES = {b"%PDF-": ".pdf", b"\x89PNG\r\n": ".png", b"\xff\xd8\xff": ".jpg"}
```

`TYPES` holds the first bytes of the permitted types. The name of the file and what the browser says about it do not count. An answer is one line of text, and a normal call shows who is signed in:

```python {on="proxy, Debian 13, Python" file="/usr/local/bin/intake.py"}
class Receiver(BaseHTTPRequestHandler):
    def answer(self, code, text):
        self.send_response(code)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.end_headers()
        self.wfile.write((text + "\n").encode())

    def do_GET(self):
        self.answer(200, f"Logged in as: {self.headers.get('X-User', 'nobody')}")
```

When a file arrives, the program checks the size before it reads anything, and then the type:

```python {on="proxy, Debian 13, Python" file="/usr/local/bin/intake.py"}
    def do_POST(self):
        size = int(self.headers.get("Content-Length", 0))
        if not 0 < size <= LIMIT:
            return self.answer(413, "too large or empty")
        data = self.rfile.read(size)
        ending = next((e for start, e in TYPES.items() if data.startswith(start)), None)
        if ending is None:
            return self.answer(415, "only PDF, PNG and JPEG")
```

What is left goes to the scanner as a temporary file. Only a clean file gets a permanent name, and the program makes it up itself:

```python {on="proxy, Debian 13, Python" file="/usr/local/bin/intake.py"}
        with tempfile.NamedTemporaryFile(dir=FOLDER, prefix="scan-") as temp:
            temp.write(data)
            temp.flush()
            scan = subprocess.run(["clamdscan", "--stream", "--no-summary", temp.name],
                                  capture_output=True, text=True)
            print(self.headers.get("X-User"), scan.stdout.strip(), flush=True)
            if scan.returncode == 1:
                return self.answer(422, "refused by the virus scanner")
            if scan.returncode != 0:
                return self.answer(503, "the virus scanner does not answer")
            name = secrets.token_hex(16) + ending
            os.link(temp.name, os.path.join(FOLDER, name))
        self.answer(201, f"stored as {name}")

ThreadingHTTPServer(("127.0.0.1", 8090), Receiver).serve_forever()
```

`--stream` sends the scanner the content instead of the file. Our first attempt passed on the file itself. That worked until the program ran behind its fence: then AppArmor forbade the scanner to access it. Two protective measures can get in each other's way, and only the test shows that too.

If the scanner does not answer, the program says 503 and stores nothing. This is on purpose. Whoever waves things through when in doubt has no protection exactly when somebody makes the scanner crash.

As a service, it gets a user of its own and a fence as in chapter @confining-services, `/etc/systemd/system/intake.service`:

```text {on="proxy, Debian 13" file="/etc/systemd/system/intake.service"}
[Service]
User=receipts
ExecStart=/usr/bin/python3 /usr/local/bin/intake.py
ProtectSystem=strict
ReadWritePaths=/srv/receipts
ProtectHome=yes
PrivateTmp=yes
NoNewPrivileges=yes
CapabilityBoundingSet=

[Install]
WantedBy=multi-user.target
```

The user and the folder come first, then the service starts:

```sh {on="proxy, Debian 13"}
useradd --system --shell /usr/sbin/nologin receipts
install -d -o receipts -m 750 /srv/receipts
systemctl daemon-reload
systemctl enable --now intake
```

Two warnings: the scanner opens files from strangers and so is a target itself. On a real server, it belongs on a machine that holds nothing else. And whoever uploads files to a service on the internet to have them checked passes them on. With job applications, that is a case for chapter @data-protection.

## Checking outgoing traffic

So far, the proxy stood in front of a server. A web proxy for the way out (**forward proxy**) stands in front of the workplaces: the browsers in the office ask it, and it asks the internet. It can write a log, block addresses and check files before they land on a computer. Only, almost everything is encrypted with TLS, and then it sees merely the name of the server.

If it is to see more, it has to open the encryption (**TLS inspection**). Towards the browser, it poses as the other website, with a certificate that it issues itself at that moment. The browser accepts this only because the office taught it beforehand to trust this authority.

![The inspecting proxy between workplace and internet: for most sites there are two encrypted stretches with open text in between. The connection to the bank passes through unopened](../images/opening-tls.svg)

*Figure: One encrypted stretch becomes two. In between, everything is open, passwords included.*

### Is it worth it?

| In favor | Against |
|---|---|
| Malware is noticed before it is on a computer | The antivirus on the computer sees the same file too, without any TLS being opened |
| Data being leaked can be recognized | A break-in on this one computer opens *every* connection of the office |
| One place for all devices, including those without protection of their own | Exactly such devices often do not accept your own certificate authority |
| | Programs with a built-in certificate break off, and somebody has to maintain exceptions |
| | The browser no longer sees the real certificate. The proxy must check it in its place |

IT-Grundschutz recommends temporary decryption all the same, with the addition that the legal conditions must be observed (NET.3.2.A21) [11]. It is aimed at organizations with an IT department of their own. For the planning office, we advise against it: up-to-date antivirus on every computer and a DNS filter as in section @from-the-lab-to-the-real-line achieve more there and do less harm. Whoever decides in favor should have the skills and the right to do it.

### What must be settled beforehand

The proxy reads along with what people do: searches, messages, doctor's appointments. This is a deep intrusion, and "security" alone does not justify it.

- **Works council.** If there is one, it has a say. This applies to every technical device that can monitor behavior or performance (Section 87(1) No. 6 BetrVG, the Works Constitution Act) [12].
- **Say it openly.** Everybody knows beforehand, in writing, what is opened, what is not, what is stored, for how long and who may look at it. It cannot be done in secret.
- **Settle private use.** For a long time, the view was: if the office allows private browsing, it is bound by the secrecy of telecommunications. The Federal Network Agency and several data protection authorities now see this differently, but it has not been settled conclusively [13, 14]. The GDPR applies in any case.
- **Impact assessment.** With chapter @data-protection, check whether a DPIA is necessary. If all employees are monitored, there is much to be said for one.
- **Exceptions.** Banks, health insurers, doctors, works council, trade union and lawyers stay closed.

> **Outside Germany:** The BetrVG applies only in Germany, but most countries limit how employers may monitor their staff. In the EU, the GDPR demands a reason, openness and moderation everywhere. Elsewhere, ask a lawyer before you open other people's connections, and tell your staff in any case.

### In the lab: Squid with a virus scanner

You need a second certificate authority, only for this purpose. Its key is the most dangerous thing that this chapter creates: whoever has it can pose as any website towards every computer in the office.

```sh {on="proxy, Debian 13, Squid"}
openssl req -x509 -newkey rsa:3072 -nodes -days 365 -subj "/CN=Inspection proxy of the office" \
    -addext basicConstraints=critical,CA:TRUE,pathlen:0 \
    -addext keyUsage=critical,keyCertSign,cRLSign \
    -keyout /etc/squid/inspect.key -out /etc/squid/inspect-ca.pem
cat /etc/squid/inspect.key /etc/squid/inspect-ca.pem > /etc/squid/inspect.pem
rm /etc/squid/inspect.key
chown root:proxy /etc/squid/inspect.pem
chmod 640 /etc/squid/inspect.pem
echo .bank.example > /etc/squid/do-not-open.txt
/usr/lib/squid/security_file_certgen -c -s /var/spool/squid/ssl_db -M 4MB
chown -R proxy: /var/spool/squid/ssl_db
```

You replace `/etc/squid/squid.conf` entirely:

```text {on="proxy, Debian 13, Squid" file="/etc/squid/squid.conf"}
http_port 10.10.30.20:3128 ssl-bump tls-cert=/etc/squid/inspect.pem generate-host-certificates=on
sslcrtd_program /usr/lib/squid/security_file_certgen -s /var/spool/squid/ssl_db -M 4MB
tls_outgoing_options cafile=/etc/ssl/certs/ca-certificates.crt

acl office src 10.10.10.0/24
acl start at_step SslBump1
acl private ssl::server_name "/etc/squid/do-not-open.txt"
ssl_bump peek start
ssl_bump splice private
ssl_bump bump all
```

The three lines with `ssl_bump` decide everything [15]. `peek` only looks at which server the browser means. `splice` passes the connection through unopened, `bump` opens it.

The rest sends every answer to the virus scanner and lets only the office in:

```text {on="proxy, Debian 13, Squid" file="/etc/squid/squid.conf"}
icap_enable on
icap_service scanner respmod_precache bypass=off icap://127.0.0.1:1344/virus_scan
adaptation_access scanner allow all

http_access allow office
http_access deny all
cache deny all
```

Squid talks to the virus scanner through **ICAP** (Internet Content Adaptation Protocol). `c-icap` sits in between and needs three lines:

```sh {on="proxy, Debian 13, c-icap"}
printf 'Include clamd_mod.conf\nInclude virus_scan.conf\n' >> /etc/c-icap/c-icap.conf
echo 'virus_scan.DefaultEngine clamd' >> /etc/c-icap/virus_scan.conf
sed -i 's/^START=no/START=yes/' /etc/default/c-icap
systemctl enable --now c-icap squid
```

This is how it looked for us from the workplace:

| Request through the proxy | Certificate issued by | Result |
|---|---|---|
| `https://store.example/` | Inspection proxy of the office | page |
| `https://store.example/bad.pdf` | Inspection proxy of the office | 403, "VIRUS FOUND" |
| `https://bank.example/` | the real authority | page |
| `https://bank.example/bad.pdf` | the real authority | **gets through** |
| a server with a homemade certificate | Inspection proxy of the office | 503, rejected by the proxy |
| virus scanner stopped | Inspection proxy of the office | 500 |

Afterwards, look at `/var/log/squid/access.log`. For the bank, only the name is there. For the store, every single address is there. This is the difference that you talk about with your colleagues.

And one more thing belongs to it: with rule 23 from chapter @setting-up-pf, every browser still gets to the internet directly. Only when nobody but `proxy` may go out is the checked way the only one.

## Exercise: Measure first, then believe

Beforehand, create a snapshot of `web` and `fw`. Carry out steps 1 to 7 and the sections after them in order. Measure after every part. The browser runs on `office`, the other commands on `admin`.

**Part A: The way past and the answers (40 minutes).** Before step 7, open the Juice Shop directly and through the proxy. Afterwards, do it again. Beforehand, write down what nmap will show for port 3000 from `admin` and from `guest`. When the login works, sign in on `office` and look at the header lines of a page of the shop, in the developer tools under "Network". Which ones come from the Juice Shop, and which from the proxy? What does the console report about the Content Security Policy?

**Part B: The login (60 minutes).** Open `https://shop.lab.example` in the browser and sign in as Mira. In the developer tools, look at the cookie `__Host-login`. Which marks from chapter @untrusted-input does it carry? Then open `https://shop.lab.example/receipts/`. Copy the cookie to `admin` and try to be the boss:

```console {on="admin, Debian 13"}
$ curl --cacert ca.pem -b '__Host-login=...' \
    -H 'X-User: boss@lab.example' https://shop.lab.example/receipts/
```

**Part C: Patterns (45 minutes).** In the shop, search for `apple`, for `<script>alert(1)</script>` and for `1 or 2 = 3`, first watching, then blocking. Write an exception for `1 or 2 = 3`. After that, sign in *inside* the Juice Shop and open somebody else's basket as in chapter @owasp.

**Part D: Files (30 minutes).** Make two files and send them up:

```console {on="admin, Debian 13"}
$ printf '%%PDF-1.4\nharmless\n' > good.pdf
$ printf '%%PDF-1.4\nLAB-TEST-FILE\n' > bad.pdf
$ curl --cacert ca.pem -b '__Host-login=...' --data-binary @bad.pdf \
    https://shop.lab.example/receipts/
```

Then rename a program to `prog.pdf`. Finally, stop the scanner with `systemctl stop clamav-daemon.socket clamav-daemon` and send `good.pdf` once more.

**Part E: Opening the way out (60 minutes).** nginx on `web` plays the internet. There, create two sites `store.example` and `bank.example` on port 443, with certificates from the Lab CA, and add `bad.pdf` to both. On `proxy`, both need an entry in `/etc/hosts`, and the Lab CA must be in `/usr/local/share/ca-certificates/` there (then `update-ca-certificates`). From `admin`, check:

```console {on="admin, Debian 13"}
$ curl -v -x http://10.10.30.20:3128 --cacert inspect-ca.pem https://store.example/
$ curl -v -x http://10.10.30.20:3128 --cacert ca.pem https://bank.example/
```

Who issued which certificate? At the end, shut `proxy` down and return to the snapshot on `web` and `fw`.

<details>
<summary>Hints</summary>

**Part A:** Before step 7, port 3000 responds directly, and all the effort with the proxy would be for nothing. After it, the port is `filtered` from everywhere except from `proxy`. To tell the header lines apart, compare them with the direct answer in section [What you can do without the source code](#what-you-can-do-without-the-source-code). `X-Frame-Options` comes from the Juice Shop, the four lines from step 5 come from the proxy.

**Part B:** The cookie carries `Secure`, `HttpOnly` and `SameSite=Lax`, and the name begins with `__Host-`. The intake responds with `Logged in as: mira@lab.example`, even if you send the boss along.

**Part C:** Somebody else's basket comes back with 200 when blocking too. If you still get 403 for `1 or 2 = 3` after the exception, a second rule has triggered. It is in the log as well.

**Part D:** `good.pdf` is stored (201), `bad.pdf` refused (422), and so is the renamed program (415), because it does not begin with `%PDF-`. Without the scanner, the intake responds with 503.

**Part E:** For `store.example`, `curl -v` names `Inspection proxy of the office` as the issuer, for `bank.example` the `Lab CA`. If you stop the virus scanner, the proxy delivers nothing at all anymore.

</details>

### How to check your solution

| Check | Expected |
|---|---|
| Port 3000 on `web`, from `admin` and `guest` | `filtered` |
| Shop without a cookie | 302 to the login |
| header lines of any answer | HSTS, `nosniff`, `frame-ancestors` and the policy as `Report-Only`, each of them once |
| forged line `X-User` | your own name |
| 20 requests at once to `/receipts/` | some of them 429 |
| the same with an invented `X-Forwarded-For` | the same |
| SQL injection, blocking | 403 |
| somebody else's basket | 200, and that is not a failure of the WAF |
| `bad.pdf` up and down | 422 and 403 |

## Summary

- A web proxy protects an application only if there is no way past it.
- The proxy itself sets the headers that the application believes, in every block.
- It also adds to the answers what the browser needs for protection: HSTS, `nosniff`, `frame-ancestors` and flags for the cookie.
- Counting is by the address of the connection. The limit for the login is tight, for pages wide.
- OpenID Connect says who somebody is. The application still checks whether they are allowed to do something.
- A WAF recognizes patterns. First watch, then exceptions, then block.
- "OK" from the virus scanner also means "could not look inside".
- Opening TLS intrudes on everybody's privacy. For a small office, the disadvantages usually outweigh the benefits.

### Review questions

1. A limit counts by `X-Forwarded-For`. How does an attacker get past it?
2. Jonas adds a single line with `proxy_set_header` to a `location` block. What can break because of this?
3. For a year, the WAF has not reported a single attack. Name two explanations.
4. Through the proxy, Mira sees Jonas's time sheets. Which of the four stations failed?
5. The boss wants to open the outgoing traffic, "just for security, nobody needs to know". What do you answer?
6. Jonas sets `max-age` to one year on the first day. A week later the certificate expires. What do the visitors see, and what would have been different without HSTS?

<details>
<summary>Answers</summary>

1. They invent a new address for every request. Each one gets a reserve of its own.
2. In this block, all inherited headers are missing. The visitor can then give the application somebody else's name.
3. They all go past it, it is still set to watching, or nobody reads the log.
4. None. The request is valid, and Mira is signed in. The application does not check whom the sheets belong to.
5. That it cannot be done in secret: everybody must know beforehand, a works council has a say, and an impact assessment must be considered. Then the question of what the antivirus on the computers does not already do.
6. An error page without a way past it, until the certificate is renewed. Without HSTS, they could have clicked the warning away, which is no good solution either. So first make the renewal reliable, then raise the value.

</details>

### New terms

HTTP Strict Transport Security, rate limiting, OpenID Connect, PKCE, Core Rule Set, forward proxy, TLS inspection, ICAP. Short explanations are in the glossary (chapter @glossary).

### What comes next

The doorkeeper is in place, and the application behind it is still the same. Whoever designs an application themselves can begin earlier and not even give it the data worth stealing. Chapter @online-shop shows what this looks like for an online shop.

## Sources {-}

1. IETF: RFC 9700, Best Current Practice for OAuth 2.0 Security, sections 2.1 and 4.13, <https://rfc-editor.org/rfc/rfc9700.html>
2. MDN: Strict-Transport-Security, <https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Strict-Transport-Security>. Further header lines are in the HTTP Headers Cheat Sheet by OWASP, <https://cheatsheetseries.owasp.org/cheatsheets/HTTP_Headers_Cheat_Sheet.html>
3. nginx: Module ngx_http_headers_module, <https://nginx.org/en/docs/http/ngx_http_headers_module.html>
4. nginx: Module ngx_http_proxy_module, <https://nginx.org/en/docs/http/ngx_http_proxy_module.html>
5. nginx: Module ngx_http_limit_req_module, <https://nginx.org/r/limit_req>
6. OpenID Foundation: How OpenID Connect Works, <https://openid.net/foundation/how-connect-works/>
7. nginx: Module ngx_http_oidc_module, <https://nginx.org/en/docs/http/ngx_http_oidc_module.html>
8. OSV: CVE-2026-40575, <https://osv.dev/vulnerability/CVE-2026-40575>
9. OWASP CRS: Migrating CRS 3 to 4, Part 7: Engines, May 11, 2026, <https://coreruleset.org/20260511/migrating-crs-3-to-4-part-7-engines/>
10. WAFFLED: Exploiting Parsing Discrepancies to Bypass Web Application Firewalls, 2025 (abstract), <https://arxiv.org/abs/2503.10846v1>
11. BSI: IT-Grundschutz-Kompendium, Edition 2023, modules APP.3.2 and NET.3.2, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4> (in German)
12. Section 87 BetrVG, <https://www.gesetze-im-internet.de/betrvg/__87.html> (in German)
13. UIMC: Privatnutzung, report on the guidance paper of the Federal Network Agency, October 28, 2025, <https://www.uimc.de/privatnutzung-bnetzag/> (private use at work, in German)
14. de lege data: report on the 2024 annual report of the data protection authority of North Rhine-Westphalia, July 2024, <https://www.delegedata.de/2024/07/endlich-keine-anwendbarkeit-des-fernmeldegeheimnisses-fuer-arbeitgeber-bei-erlaubter-geduldeter-privater-nutzung-von-betrieblichen-e-mail-oder-internetdiensten-datenschutzbehoerde-nrw/> (in German)
15. Squid: ssl_bump, <http://www.squid-cache.org/Doc/config/ssl_bump/>
