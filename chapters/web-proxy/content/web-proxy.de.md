# Der Webproxy als Türsteher

**Lernziel:** Nach diesem Kapitel kannst du vor eine Webanwendung, die du nicht ändern kannst, einen Webproxy stellen, der Anfragen begrenzt, die Anmeldung davorsetzt, Angriffsmuster und Dateien prüft, und du kannst entscheiden, ob das Büro auch seinen ausgehenden Verkehr öffnen und prüfen soll.

**Voraussetzungen:** Kapitel @lab, @keys-and-certificates, @confining-services, @owasp und @untrusted-input. Du brauchst auf dem Proxmox-Host weitere 4 GB Arbeitsspeicher und 20 GB Platz.

> **Zum Stand:** Alle Teile liefen im Dezember 2026 zusammen auf einer Testmaschine mit Debian 13, nicht im Labor auf Proxmox: nginx 1.26, OAuth2 Proxy 7.15.6, Dex 2.46.1, Coraza mit CRS 4.25.3, ClamAV 1.4.6, Squid 6.13 und c-icap 0.5.10. Der Browser war `curl`. OAuth2 Proxy lief als selbst übersetztes Programm derselben Version in einem eigenen Image. ClamAV kannte nur die Erkennungsregel aus diesem Kapitel, weil die Testmaschine die große Datenbank nicht laden konnte. Den zweiten Faktor, eine Anmeldung über Microsoft oder Google und Keycloak haben wir nicht ausprobiert. Der Abschnitt über das Öffnen von TLS ist keine Rechtsberatung und nicht juristisch geprüft.

## Ein Programm, das niemand mehr pflegt {#a-program-nobody-maintains-any-more}

Die Zeiterfassung des Planungsbüros ist eine kleine Webanwendung aus dem Jahr 2014. Den Hersteller gibt es noch, Updates gibt es nicht mehr. Ein Passwort darf höchstens acht Zeichen haben, ein zweiter Faktor ist nicht vorgesehen, und nach hundert falschen Versuchen passiert dasselbe wie nach einem: nichts.

Jetzt sollen alle von zu Hause aus ihre Stunden eintragen. „Dann mach sie halt sicher“, sagt die Chefin. Jonas hat den Quelltext nicht. Er kann an der Anwendung kein Komma ändern. Er kann aber jemanden davorstellen.

## Eine Stelle, an der alles vorbeimuss {#one-place-that-everything-has-to-pass}

Den **vorgeschalteten Webproxy** (reverse proxy) kennst du aus Kapitel @university-network. Er nimmt jede Anfrage an, prüft sie und reicht sie weiter. Er kann vier Dinge, die der alten Anwendung fehlen:

![Eine Anfrage geht durch vier Prüfungen am Webproxy, bevor sie die Anwendung erreicht. Der direkte Weg ist gesperrt](../images/stations.de.svg)

*Abbildung: Vier Stationen vor einer Anwendung. Alle vier sind wertlos, wenn jemand außen herumgehen kann.*

| Station | Was sie abhält | Was sie nicht merkt |
|---|---|---|
| **Begrenzen** (rate limiting) | Passwörter durchprobieren, Nummern abzählen | wenige, gezielte Anfragen |
| **Anmelden** (authentication) | alle ohne Konto | was ein angemeldeter Mensch nicht darf |
| **Muster erkennen** (Web Application Firewall) | bekannte Angriffe wie SQL-Injection | gültige Anfragen der falschen Person |
| **Dateien prüfen** (content scanning) | bekannte Schadprogramme | unbekannte und verschlüsselte |

Dafür gelten zwei Bedingungen:

1. **Kein Weg am Proxy vorbei.** Die Anwendung nimmt nur Verbindungen vom Proxy an.
2. **Kopfzeilen (headers) von außen sind Behauptungen.** Der Proxy überschreibt jede, der die Anwendung glaubt. Das verlangt auch RFC 9700 [1].

Gegen einen großen DDoS-Angriff hilft der Türsteher nicht. Dann ist die Leitung schon voll, bevor eine Anfrage bei ihm ankommt.

## Der Türsteher im Labor {#the-doorkeeper-in-the-lab}

Der Juice Shop aus Kapitel @owasp spielt die Anwendung, die niemand ändern kann. Davor kommt eine neue Maschine `proxy` in der DMZ.

### Schritt 1: Die Maschine

Erzeuge sie aus der Vorlage und lade alles, solange sie noch an `vmbr0` hängt:

```console {on="Proxmox VE"}
# qm clone 900 232 --name proxy --full
# qm set 232 --memory 4096
# qm start 232
```

Auf der neuen Maschine:

```console {on="proxy, Debian 13"}
proxy# apt update
proxy# apt install apache2-utils clamav-daemon clamdscan \
    squid-openssl c-icap libc-icap-mod-virus-scan
proxy# systemctl disable --now squid c-icap
proxy$ podman pull ghcr.io/coreruleset/coraza-crs:4.25-caddy-alpine-lts
proxy$ podman pull docker.io/dexidp/dex:v2.46.1
proxy$ podman pull quay.io/oauth2-proxy/oauth2-proxy:v7.15.6
```

ClamAV holt sich dabei seine Datenbank, das dauert ein paar Minuten. Warte, bis `ls /var/lib/clamav` die Dateien `main` und `daily` zeigt. Danach zieht die Maschine mit `qm set 232 --net0 virtio,bridge=vmbr30` um und bekommt die Adresse `10.10.30.20/24` mit dem Gateway `10.10.30.1`.

### Schritt 2: Regeln und Namen

Beginne wie immer in der Matrix:

| Nr. | Von | Nach | Erlaubt | Wozu? |
|---|---|---|---|---|
| 16 | LAN, Gastnetz | `proxy` | TCP 443 | Anwendungen über den Webproxy |
| 17 | LAN | `proxy` | TCP 3128 | geprüfter Weg ins Internet |
| 18 | `admin` | `proxy` | SSH | Verwaltung |

In `/etc/pf.conf` auf `fw` kommen sie vor `pass out inet`. Hast du das Makro `admin` schon aus Kapitel @monitoring, lass die erste Zeile weg:

```text {on="fw, OpenBSD 8.0, pf"}
admin = "10.10.10.10"
proxy = "10.10.30.20"

# --- To the web proxy ---
pass in on { $lan $guest } inet proto tcp to $proxy port 443         # (16)
pass in on $lan inet proto tcp from $lan:network to $proxy port 3128 # (17)
pass in on $lan inet proto tcp from $admin to $proxy port 22         # (18)
```

Trag auf `proxy`, `office` und `admin` in `/etc/hosts` ein:

```text {on="proxy, Debian 13"}
10.10.30.20 shop.lab.example login.lab.example
```

### Schritt 3: Ein Zertifikat

Auf `proxy` genügt eine kleine Zertifizierungsstelle, wie du sie aus Kapitel @keys-and-certificates kennst:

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

Kopiere `ca.pem` nach `office` und importiere sie in Firefox unter „Zertifikate anzeigen“, „Zertifizierungsstellen“.

### Schritt 4: Die Kopfzeilen

Diese Datei ist der wichtigste Teil des ganzen Aufbaus. Lege sie als `/etc/nginx/lab/headers.conf` an:

```text {on="proxy, Debian 13, nginx" file="/etc/nginx/lab/headers.conf"}
# Everything the application believes is set here, never passed on.
proxy_set_header Host              $host;
proxy_set_header X-Real-IP         $remote_addr;
proxy_set_header X-Forwarded-For   $remote_addr;
proxy_set_header X-Forwarded-Proto https;
proxy_set_header X-Forwarded-Uri   $request_uri;
proxy_set_header X-User            $user;
```

`X-Forwarded-For` nennt der Anwendung die Adresse des Besuchers, denn sie selbst sieht nur noch den Proxy. `X-User` nennt den Namen aus der Anmeldung.

### Schritt 5: Der Proxy

Die Datei `/etc/nginx/conf.d/shop.conf`:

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
    auth_request /oauth2/auth;
    auth_request_set $user $upstream_http_x_auth_request_email;
    error_page 401 = @login;
```

Die ersten Zeilen legen zwei Geschwindigkeiten fest, eine schnelle für Seiten und eine langsame für Anmeldungen. Danach geht jede Anfrage zuerst an `/oauth2/auth`. Wer nicht angemeldet ist, landet bei `@login`. Jetzt kommen die Adressen, die zu einer Anwendung führen:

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

Die Anmeldung selbst muss ohne Anmeldung gehen, deshalb ist `auth_request` hier aus. Die Adresse, die prüft, darf nur nginx selbst aufrufen (`internal`):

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

Wer nicht angemeldet ist, wird zur Anmeldung geschickt und kommt danach auf dieselbe Seite zurück:

```text {on="proxy, Debian 13, nginx" file="/etc/nginx/conf.d/shop.conf"}
    location @login {
        auth_request off;
        return 302 /oauth2/start?rd=$request_uri;
    }
}
```

Die zentrale Anmeldung bekommt einen eigenen Namen und einen eigenen `server`-Block:

```text {on="proxy, Debian 13, nginx" file="/etc/nginx/conf.d/shop.conf"}
server {
    listen 443 ssl;
    server_name login.lab.example;
    ssl_certificate     /etc/nginx/lab/proxy.pem;
    ssl_certificate_key /etc/nginx/lab/proxy.key;
    location / {
        limit_req zone=login burst=5 nodelay;
        proxy_set_header Host $host;
        proxy_pass http://127.0.0.1:5556;
    }
}
```

Hinter `127.0.0.1` stehen die vier Helfer, die in den nächsten Abschnitten dazukommen: OAuth2 Proxy (4180), Dex (5556), die Web Application Firewall (8080) und die Annahme für Dateien (8090). Prüfe mit `nginx -t` und starte mit `systemctl enable --now nginx`.

> **Die Falle mit den Kopfzeilen:** nginx übernimmt `proxy_set_header` aus der oberen Ebene nur dann, wenn weiter unten *keine einzige* solche Zeile steht [2]. Schreibst du in einen `location`-Block auch nur eine eigene hinein, sind dort alle anderen weg. Wir haben es ausprobiert. Mira war angemeldet, schickte selbst die Zeile `X-User: boss@lab.example` mit, und die Anwendung begrüßte sie als Chefin. Deshalb stehen die Zeilen in einer Datei, die jeder Block mit eigenen Zeilen noch einmal einbindet.

### Schritt 6: Den Weg vorbei schließen

Noch erreicht das ganze LAN den Juice Shop direkt auf Port 3000. Auf `web` bekommt deshalb `/etc/nftables.conf` das Regelwerk aus Abschnitt @the-host-firewall-on-servers. Hinter der Zeile für SSH ergänzt du:

```text {on="web, Debian 13, nftables"}
    ip saddr 10.10.30.20 tcp dport { 443, 3000 } accept
```

Der Container läuft ohne Administratorrechte, also entscheidet die Kette `input` (Abschnitt @containers-and-the-host-firewall). Regel 4 und 5 auf `fw` sind jetzt überflüssig. In einem echten Netz löschst du sie, sobald alles läuft. Im Labor bleiben sie stehen, weil spätere Kapitel den direkten Weg wieder brauchen.

## Anfragen begrenzen {#limiting-requests}

Die ersten drei Zeilen der Konfiguration legen fest, *wonach* gezählt wird und wie viel erlaubt ist. `rate=1r/s` lässt eine Anfrage je Sekunde durch, `burst=5` einen Vorrat für Ungeduldige. Zwölf Versuche, sich gleichzeitig mit falschem Passwort anzumelden, ergaben:

| Antwort | Anzahl |
|---|---|
| 401, falsches Passwort | 7 |
| 429, zu viele Anfragen | 5 |

Eine echte Mitarbeiterin merkt davon nichts. Ein Programm, das eine Million Passwörter probiert, braucht jetzt elf Tage statt einer Stunde.

- **Zähle nach der Adresse der Verbindung,** nie nach `X-Forwarded-For`. Diese Zeile schreibt der Besucher selbst. In unserem Versuch kam ein Skript mit erfundenen Adressen an einer so eingestellten Grenze ganz vorbei. Mit der Einstellung oben machte die erfundene Zeile keinen Unterschied.
- **Hinter einer Adresse sitzen oft viele Menschen,** ein ganzes Büro oder ein Mobilfunknetz. Setze die Grenze für normale Seiten großzügig und nur für die Anmeldung eng. Je Konto zählen kann meist nur die Anwendung oder die zentrale Anmeldung.
- **Antworte mit 429.** Von sich aus sagt nginx 503, also „überlastet“, und jemand sucht den Fehler am falschen Ende.
- **Miss zuerst.** Mit `limit_req_dry_run on` zählt nginx mit, weist aber nichts ab [3]. Nach einer Woche weißt du, wen deine Grenze getroffen hätte.

## Die Anmeldung davorsetzen {#putting-the-login-in-front}

Zwei Namen werden dabei ständig vermischt:

| | OAuth 2.0 | OpenID Connect (OIDC) |
|---|---|---|
| Frage | Was darf diese App in meinem Namen? | Wer ist das? |
| Ergebnis | Zugriffsschlüssel (access token) | dazu ein Ausweis (ID token) |
| Beispiel | Eine Kalender-App liest Miras Termine | Mira meldet sich mit dem Bürokonto an der Zeiterfassung an |

**OpenID Connect** baut auf OAuth auf [4]. Für unseren Zweck brauchst du es: Der Proxy will wissen, *wer* da kommt. So läuft es ab:

1. Mira ruft die Zeiterfassung auf. Der Proxy kennt sie nicht und schickt den Browser zur zentralen Anmeldung (identity provider).
2. Dort gibt sie Passwort und zweiten Faktor ein. Weder der Proxy noch die alte Anwendung sehen das Passwort.
3. Der Browser kommt mit einem Einmalcode zurück. Der Proxy tauscht ihn direkt bei der Anmeldung gegen den Ausweis ein.
4. Der Proxy setzt ein Cookie und reicht Miras Namen in einer Kopfzeile weiter.

Damit bekommt auch ein Programm von 2014 einen zweiten Faktor. Und verlässt jemand das Büro, sperrst du *ein* Konto. Der Preis: Fällt die zentrale Anmeldung aus, kommt niemand mehr hinein (Kapitel @central-login).

### Im Labor: Dex und OAuth2 Proxy

Das passende Modul von nginx gehört zur kostenpflichtigen Ausgabe [5]. Mit der freien fragt nginx über `auth_request` ein Hilfsprogramm, hier **OAuth2 Proxy**. Die zentrale Anmeldung spielt **Dex**, ein kleines Programm, das Ausweise ausstellt. Einen zweiten Faktor kann es selbst nicht. Im Büro steht an dieser Stelle Microsoft Entra ID, Google oder ein eigener Dienst wie Keycloak.

Lege als normaler Benutzer auf `proxy` die Datei `dex.yaml` an:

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

`staticClients` zählt auf, wer Menschen bei Dex anmelden lassen darf, hier nur der Proxy. Das einzige Konto im Labor gehört Mira:

```yaml {on="proxy, Debian 13, Podman" file="dex.yaml"}
enablePasswordDB: true
staticPasswords:
  - email: mira@lab.example
    username: mira
    userID: "1001"
    hash: "HASH"
```

Und `oauth2-proxy.cfg`:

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

So weit geht es um die zentrale Anmeldung. Der Rest sagt, wie nginx den Helfer erreicht und wie das Cookie aussieht:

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

Setze für `SECRET_1` und `SECRET_2` je eine eigene Ausgabe von `openssl rand -hex 16` ein, `SECRET_1` in beiden Dateien gleich. Den `HASH` macht dir `htpasswd -BnC 12 mira`, übernimm alles hinter `mira:`. Dann starte beide. Die Dateien enthalten Geheimnisse und wandern deshalb als Secret hinein:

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

OAuth2 Proxy benutzt mit `--network=host` das Netz des Rechners, weil er `login.lab.example` und damit dessen eigene Adresse erreichen muss. Er lauscht trotzdem nur auf `127.0.0.1`.

Einige Zeilen verdienen einen zweiten Blick. `redirectURIs` nennt die Rücksprungadresse vollständig. Platzhalter sind an dieser Stelle verboten, sonst landet der Einmalcode bei jemand anderem [1]. `code_challenge_method` schaltet **PKCE** ein (Proof Key for Code Exchange): Nur wer die Anmeldung begonnen hat, kann den Code einlösen. Und `trusted_proxy_ips` sagt OAuth2 Proxy, wessen Kopfzeilen er glauben darf. Ohne diese Zeile glaubt er allen.

Wie wichtig das ist, zeigte er 2026 selbst. In bestimmten Einstellungen glaubte er der Kopfzeile `X-Forwarded-Uri` eines Besuchers und ließ ihn ohne Anmeldung auf geschützte Seiten (CVE-2026-40575, Schweregrad 9,1, behoben in 7.15.2) [6]. Auch der Türsteher braucht also Updates, und zwar zuerst.

### Was die Anmeldung nicht löst

Der Proxy weiß jetzt, *wer* da ist. Ob Mira den Warenkorb Nummer 1 sehen darf, weiß er nicht. Das muss die Anwendung prüfen, wie in Kapitel @owasp.

## Angriffsmuster erkennen {#detecting-attack-patterns}

pf entscheidet nach Adresse und Port. Port 443 ist offen, damit ist seine Arbeit getan. Eine **Web Application Firewall** (WAF) liest die Anfrage selbst. Sie besteht aus zwei Teilen: einer Maschine, die Anfragen zerlegt, und einem Regelwerk, das Angriffe beschreibt. Das verbreitete freie Regelwerk ist das **CRS** (Core Rule Set) von OWASP. Für neue Installationen empfiehlt das Projekt die Maschine Coraza [7]. Beides gibt es fertig als Container:

```sh {on="proxy, Debian 13, Coraza"}
mkdir -p exceptions
podman run -d --name waf -p 127.0.0.1:8080:8080 -e BACKEND=10.10.30.10:3000 \
    -e CORAZA_RULE_ENGINE=DetectionOnly -v ./exceptions:/opt/coraza/config.d:ro \
    --cap-drop=all --cap-add=NET_BIND_SERVICE --security-opt no-new-privileges \
    ghcr.io/coreruleset/coraza-crs:4.25-caddy-alpine-lts
```

Jede Regel, die passt, gibt Punkte. Ab fünf Punkten wird die Anfrage abgewiesen. `DetectionOnly` heißt: nur mitschreiben. So sah es bei uns aus:

| Anfrage | nur beobachten | sperren |
|---|---|---|
| Suche nach `apple` | 200 | 200 |
| SQL-Injection im Suchfeld | kommt an, Fehler 500 aus der Anwendung | **403** |
| Skript im Suchfeld | 200 | **403** |
| ein fremder Warenkorb, nach eigener Anmeldung | 200 | **200** |

Die letzte Zeile ist die Szene aus Kapitel @owasp. Die Nummer ist gültig, nur die Person ist die falsche. Dazu gibt es kein Muster.

### Einführen in vier Schritten

1. **Beobachten,** einige Wochen lang.
2. **Fehlalarme** (false positives) durchsehen. Die Suche nach `1 or 2 = 3` hielt das CRS für einen Angriff. Eine Ausnahme ist so eng wie möglich: *eine* Regel, *ein* Feld, *eine* Adresse. Die Nummer der Regel steht in `podman logs waf` hinter `id`. Lege `exceptions/search.conf` an und starte den Container neu:

   ```text {on="proxy, Debian 13, Coraza" file="exceptions/search.conf"}
   SecRule REQUEST_FILENAME "@streq /rest/products/search" \
       "id:100001,phase:1,pass,nolog,ctl:ruleRemoveTargetById=RULE_NUMBER;ARGS:q"
   ```

3. **Sperren** einschalten: Container löschen und ohne die Zeile `CORAZA_RULE_ENGINE` neu starten.
4. **Strengere Stufen** (paranoia level) nur, wenn jemand Zeit für die Fehlalarme hat.

Eine WAF lohnt sich vor einer Anwendung, die du nicht ändern kannst, und als Überbrückung, bis ein Update da ist (virtual patching). Gib der Überbrückung ein Ablaufdatum, wie jeder Ausnahme aus Kapitel @vulnerabilities. Umgehen lässt sie sich auch: Forscher fanden 1.207 Wege an fünf verbreiteten Produkten vorbei, weil WAF und Anwendung dieselbe Anfrage verschieden lasen [8]. Ihre Regeln brauchen deshalb Updates wie jedes Programm. Und ihr Protokoll enthält, was Menschen eintippen. Es gehört unter die Regeln aus Kapitel @data-protection.

## Dateien von Fremden prüfen {#checking-files-from-strangers}

Bewerbungen, Belege, Baupläne: Viele Anwendungen nehmen Dateien an. Der IT-Grundschutz verlangt für veröffentlichte Dateien eine Prüfung auf Schadprogramme und für Uploads eine Höchstgröße (APP.3.2.A3) [9]. Zuerst solltest du wissen, was ein Virenscanner kann. Wir haben eine harmlose Testdatei mit eigener Erkennungsregel in vier Verpackungen gesteckt:

| Datei | ClamAV, Voreinstellung | mit den zwei Zeilen unten |
|---|---|---|
| Testdatei | gefunden | gefunden |
| im ZIP | gefunden | gefunden |
| im ZIP mit Passwort | **OK** | gemeldet |
| am Ende von 110 MB Nullen | **OK** | gemeldet |

„OK“ heißt also auch „konnte nicht hineinsehen“. In `/etc/clamav/clamd.conf` änderst du das. `AlertEncrypted` und `AlertExceedsMax` fehlen dort, hänge sie an:

```text {on="proxy, Debian 13, ClamAV"}
AlertEncrypted true
AlertExceedsMax true
```

Eine eigene Erkennungsregel ist eine einzige Zeile. Sie zeigt gut, wie ein Scanner arbeitet: Er vergleicht mit einer Liste. Was nicht darauf steht, findet er nicht.

```sh {on="proxy, Debian 13, ClamAV"}
echo "Receipt-Test:0:*:$(printf LAB-TEST-FILE | od -An -tx1 | tr -d ' \n')" > /var/lib/clamav/lab.ndb
systemctl restart clamav-daemon
```

### Eine Annahme, die prüft

Der Juice Shop lässt sich nicht ändern. Belege nimmt deshalb ein eigenes kleines Programm an. Es setzt die Regeln aus Abschnitt @the-server-as-a-messenger-ssrf-and-paths um: Größe begrenzen, die Art am Inhalt erkennen, prüfen lassen, unter neuem Namen und außerhalb des Webverzeichnisses ablegen. Es heißt `/usr/local/bin/intake.py`:

```python {on="proxy, Debian 13, Python" file="/usr/local/bin/intake.py"}
#!/usr/bin/env python3
"""Receives documents from strangers: checks size and type, scans, stores under a new name."""
import os, secrets, subprocess, tempfile
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

FOLDER = "/srv/receipts"
LIMIT = 5_000_000
TYPES = {b"%PDF-": ".pdf", b"\x89PNG\r\n": ".png", b"\xff\xd8\xff": ".jpg"}
```

`TYPES` enthält die ersten Bytes der erlaubten Arten. Der Name der Datei und die Angabe des Browsers zählen nicht. Eine Antwort ist eine Zeile Text, und ein gewöhnlicher Aufruf zeigt, wer angemeldet ist:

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

Kommt eine Datei an, prüft das Programm die Größe, bevor es überhaupt liest, und dann die Art:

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

Was übrig bleibt, geht als vorläufige Datei an den Scanner. Nur eine saubere Datei bekommt einen dauerhaften Namen, und den denkt sich das Programm selbst aus:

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

`--stream` schickt dem Scanner den Inhalt statt der Datei. Unser erster Versuch reichte die Datei selbst weiter. Das ging, bis das Programm hinter seinem Zaun lief: Dann verbot AppArmor dem Scanner den Zugriff. Zwei Schutzmaßnahmen können sich gegenseitig stören, auch das zeigt erst die Probe.

Wenn der Scanner nicht antwortet, sagt das Programm 503 und speichert nichts. Das ist Absicht. Wer im Zweifel durchwinkt, hat genau dann keinen Schutz, wenn jemand den Scanner zum Absturz bringt.

Als Dienst bekommt es einen eigenen Benutzer und einen Zaun wie in Kapitel @confining-services, `/etc/systemd/system/intake.service`:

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

Zuerst kommen Benutzer und Ordner, dann startet der Dienst:

```sh {on="proxy, Debian 13"}
useradd --system --shell /usr/sbin/nologin receipts
install -d -o receipts -m 750 /srv/receipts
systemctl daemon-reload
systemctl enable --now intake
```

Zwei Warnungen: Der Scanner öffnet fremde Dateien und ist damit selbst ein Ziel. Auf einem echten Server gehört er auf eine Maschine, auf der sonst nichts liegt. Und wer Dateien zur Prüfung bei einem Dienst im Netz hochlädt, gibt sie weiter. Bei Bewerbungen ist das ein Fall für Kapitel @data-protection.

## Den ausgehenden Verkehr prüfen {#checking-outgoing-traffic}

Bisher stand der Proxy vor einem Server. Ein **Webproxy für den Weg hinaus** (forward proxy) steht vor den Arbeitsplätzen: Die Browser im Büro fragen ihn, und er fragt das Internet. Er kann mitschreiben, Adressen sperren und Dateien prüfen, bevor sie auf einem Rechner landen. Nur ist fast alles mit TLS verschlüsselt, und dann sieht er lediglich den Namen des Servers.

Will er mehr sehen, muss er die Verschlüsselung öffnen (TLS inspection). Er gibt sich dem Browser gegenüber als die fremde Website aus, mit einem Zertifikat, das er in diesem Moment selbst ausstellt. Der Browser nimmt das nur hin, weil das Büro ihm vorher beigebracht hat, dieser Stelle zu vertrauen.

![Der prüfende Proxy zwischen Arbeitsplatz und Internet: Für die meisten Seiten sind es zwei verschlüsselte Strecken mit offenem Text dazwischen. Die Verbindung zur Bank läuft ungeöffnet hindurch](../images/opening-tls.de.svg)

*Abbildung: Aus einer verschlüsselten Strecke werden zwei. Dazwischen liegt alles offen, auch Passwörter.*

### Lohnt sich das?

| Dafür | Dagegen |
|---|---|
| Schadprogramme fallen auf, bevor sie auf einem Rechner sind | Der Virenschutz auf dem Rechner sieht dieselbe Datei auch, ganz ohne geöffnetes TLS |
| Abfluss von Daten lässt sich erkennen | Ein Einbruch in diesen einen Rechner öffnet *jede* Verbindung des Büros |
| Eine Stelle für alle Geräte, auch für solche ohne eigenen Schutz | Gerade solche Geräte nehmen die eigene Zertifizierungsstelle oft nicht an |
| | Programme mit fest eingebautem Zertifikat brechen ab, jemand muss Ausnahmen pflegen |
| | Der Browser sieht das echte Zertifikat nicht mehr. Der Proxy muss an seiner Stelle prüfen |

Der IT-Grundschutz empfiehlt das zeitweise Entschlüsseln trotzdem, mit dem Zusatz, die rechtlichen Rahmenbedingungen zu beachten (NET.3.2.A21) [9]. Er richtet sich an Häuser mit eigener IT-Abteilung. Für das Planungsbüro raten wir ab: Aktueller Virenschutz auf jedem Rechner und ein DNS-Filter wie in Abschnitt @from-the-lab-to-the-real-line bringen dort mehr und schaden weniger. Wer sich dafür entscheidet, sollte es können und dürfen.

### Was vorher geklärt sein muss

Der Proxy liest mit, was Menschen tun: Suchanfragen, Nachrichten, Arzttermine. Das ist ein tiefer Eingriff, und er lässt sich nicht mit „Sicherheit“ allein begründen.

- **Betriebsrat.** Gibt es einen, bestimmt er mit. Das gilt bei jeder technischen Einrichtung, die Verhalten oder Leistung überwachen kann (§ 87 Abs. 1 Nr. 6 BetrVG) [10].
- **Offen sagen.** Alle wissen vorher schriftlich, was geöffnet wird, was nicht, was gespeichert wird, wie lange und wer es ansehen darf. Heimlich geht es nicht.
- **Private Nutzung regeln.** Lange galt: Erlaubt das Büro privates Surfen, ist es an das Fernmeldegeheimnis gebunden. Die Bundesnetzagentur und mehrere Datenschutzbehörden sehen das inzwischen anders, abschließend geklärt ist es nicht [11, 12]. Die DSGVO gilt in jedem Fall.
- **Folgenabschätzung.** Prüfe mit Kapitel @data-protection, ob eine DSFA nötig ist. Bei einer Überwachung aller Beschäftigten spricht viel dafür.
- **Ausnahmen.** Banken, Krankenkassen, Ärzte, Betriebsrat, Gewerkschaft und Anwälte bleiben zu.

### Im Labor: Squid mit Virenscanner

Du brauchst eine zweite Zertifizierungsstelle, nur für diesen Zweck. Ihr Schlüssel ist das Gefährlichste, was dieses Kapitel erzeugt: Wer ihn hat, kann sich gegenüber jedem Rechner im Büro als jede Website ausgeben.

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

`/etc/squid/squid.conf` ersetzt du ganz:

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

Die drei Zeilen mit `ssl_bump` entscheiden alles [13]. `peek` schaut nur nach, welchen Server der Browser meint. `splice` reicht die Verbindung ungeöffnet durch, `bump` öffnet sie.

Der Rest schickt jede Antwort zum Virenscanner und lässt nur das Büro herein:

```text {on="proxy, Debian 13, Squid" file="/etc/squid/squid.conf"}
icap_enable on
icap_service scanner respmod_precache bypass=off icap://127.0.0.1:1344/virus_scan
adaptation_access scanner allow all

http_access allow office
http_access deny all
cache deny all
```

Squid spricht mit dem Virenscanner über **ICAP** (Internet Content Adaptation Protocol). Dazwischen sitzt `c-icap`, das drei Zeilen braucht:

```sh {on="proxy, Debian 13, c-icap"}
printf 'Include clamd_mod.conf\nInclude virus_scan.conf\n' >> /etc/c-icap/c-icap.conf
echo 'virus_scan.DefaultEngine clamd' >> /etc/c-icap/virus_scan.conf
sed -i 's/^START=no/START=yes/' /etc/default/c-icap
systemctl enable --now c-icap squid
```

So sah es bei uns vom Arbeitsplatz aus:

| Aufruf über den Proxy | Zertifikat ausgestellt von | Ergebnis |
|---|---|---|
| `https://store.example/` | Inspection proxy of the office | Seite |
| `https://store.example/bad.pdf` | Inspection proxy of the office | 403, „VIRUS FOUND“ |
| `https://bank.example/` | der echten Stelle | Seite |
| `https://bank.example/bad.pdf` | der echten Stelle | **kommt an** |
| ein Server mit selbst gebautem Zertifikat | Inspection proxy of the office | 503, vom Proxy abgelehnt |
| Virenscanner angehalten | Inspection proxy of the office | 500 |

Sieh dir danach `/var/log/squid/access.log` an. Von der Bank steht dort nur der Name. Vom Laden steht dort jede einzelne Adresse. Das ist der Unterschied, über den du mit den Kolleginnen sprichst.

Und noch etwas gehört dazu: Mit Regel 23 aus Kapitel @setting-up-pf kommt jeder Browser weiterhin direkt ins Internet. Erst wenn nur noch `proxy` hinausdarf, ist der geprüfte Weg der einzige.

## Übung: Erst messen, dann glauben

Lege vorher einen Sicherungspunkt von `web` und `fw` an. Führe die Schritte 1 bis 6 und die Abschnitte danach der Reihe nach aus. Miss nach jedem Teil. Der Browser läuft auf `office`, die übrigen Befehle auf `admin`.

**Teil A: Der Weg vorbei (30 Minuten).** Rufe den Juice Shop vor Schritt 6 direkt auf und über den Proxy. Danach noch einmal. Schreib vorher auf, was nmap für Port 3000 von `admin` und von `guest` aus zeigen wird.

**Teil B: Die Anmeldung (60 Minuten).** Öffne `https://shop.lab.example` im Browser und melde dich als Mira an. Sieh in den Entwicklerwerkzeugen das Cookie `__Host-login` an. Welche Kennzeichen aus Kapitel @untrusted-input trägt es? Rufe dann `https://shop.lab.example/receipts/` auf. Kopiere das Cookie nach `admin` und versuche, die Chefin zu sein:

```console {on="admin, Debian 13"}
$ curl --cacert ca.pem -b '__Host-login=...' \
    -H 'X-User: boss@lab.example' https://shop.lab.example/receipts/
```

**Teil C: Muster (45 Minuten).** Such im Shop nach `apple`, nach `<script>alert(1)</script>` und nach `1 or 2 = 3`, erst beobachtend, dann sperrend. Schreib für `1 or 2 = 3` eine Ausnahme. Melde dich danach *im* Juice Shop an und rufe einen fremden Warenkorb auf wie in Kapitel @owasp.

**Teil D: Dateien (30 Minuten).** Bau zwei Dateien und schick sie hinauf:

```console {on="admin, Debian 13"}
$ printf '%%PDF-1.4\nharmless\n' > good.pdf
$ printf '%%PDF-1.4\nLAB-TEST-FILE\n' > bad.pdf
$ curl --cacert ca.pem -b '__Host-login=...' --data-binary @bad.pdf \
    https://shop.lab.example/receipts/
```

Benenne dann ein Programm in `prog.pdf` um. Halte zuletzt den Scanner an, mit `systemctl stop clamav-daemon.socket clamav-daemon`, und schick `good.pdf` noch einmal.

**Teil E: Den Weg hinaus öffnen (60 Minuten).** nginx auf `web` spielt das Internet. Lege dort zwei Seiten `store.example` und `bank.example` auf Port 443 an, mit Zertifikaten der Lab CA, und lege `bad.pdf` dazu. Auf `proxy` brauchen beide einen Eintrag in `/etc/hosts`, und die Lab CA muss dort in `/usr/local/share/ca-certificates/` liegen (danach `update-ca-certificates`). Prüfe von `admin` aus:

```console {on="admin, Debian 13"}
$ curl -v -x http://10.10.30.20:3128 --cacert inspect-ca.pem https://store.example/
$ curl -v -x http://10.10.30.20:3128 --cacert ca.pem https://bank.example/
```

Wer hat welches Zertifikat ausgestellt? Fahre `proxy` am Ende herunter und kehre auf `web` und `fw` zum Sicherungspunkt zurück.

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Vor Schritt 6 antwortet Port 3000 direkt, und die ganze Mühe mit dem Proxy wäre umsonst. Danach steht er von überall auf `filtered`, außer von `proxy` aus.

**Teil B:** Das Cookie trägt `Secure`, `HttpOnly` und `SameSite=Lax`, und der Name beginnt mit `__Host-`. Die Annahme antwortet mit `Logged in as: mira@lab.example`, auch wenn du die Chefin mitschickst.

**Teil C:** Der fremde Warenkorb kommt auch beim Sperren mit 200 zurück. Bekommst du für `1 or 2 = 3` nach der Ausnahme immer noch 403, hat eine zweite Regel angeschlagen. Sie steht ebenfalls im Protokoll.

**Teil D:** `good.pdf` wird gespeichert (201), `bad.pdf` abgelehnt (422), das umbenannte Programm auch (415), denn es beginnt nicht mit `%PDF-`. Ohne Scanner antwortet die Annahme mit 503.

**Teil E:** Für `store.example` nennt `curl -v` als Aussteller `Inspection proxy of the office`, für `bank.example` die `Lab CA`. Beendest du den Virenscanner, liefert der Proxy gar nichts mehr aus.

</details>

### So prüfst du deine Lösung

| Prüfung | Erwartet |
|---|---|
| Port 3000 auf `web`, von `admin` und `guest` | `filtered` |
| Shop ohne Cookie | 302 zur Anmeldung |
| gefälschte Zeile `X-User` | der eigene Name |
| 20 Anfragen auf einmal an `/receipts/` | ein Teil 429 |
| dasselbe mit erfundenem `X-Forwarded-For` | ebenso |
| SQL-Injection, sperrend | 403 |
| ein fremder Warenkorb | 200, und das ist keine Panne der WAF |
| `bad.pdf` hinauf und herunter | 422 und 403 |

## Zusammenfassung

- Ein Webproxy schützt eine Anwendung nur, wenn es keinen Weg an ihm vorbei gibt.
- Kopfzeilen, denen die Anwendung glaubt, setzt der Proxy selbst, in jedem Block.
- Gezählt wird nach der Adresse der Verbindung. Die Grenze für die Anmeldung ist eng, für Seiten weit.
- OpenID Connect sagt, wer jemand ist. Ob er etwas darf, prüft weiterhin die Anwendung.
- Eine WAF erkennt Muster. Erst beobachten, dann Ausnahmen, dann sperren.
- „OK“ vom Virenscanner heißt auch „konnte nicht hineinsehen“.
- TLS zu öffnen ist ein Eingriff in die Privatsphäre aller. Für ein kleines Büro überwiegen meist die Nachteile.

### Kontrollfragen

1. Eine Grenze zählt nach `X-Forwarded-For`. Wie kommt ein Angreifer daran vorbei?
2. Jonas ergänzt in einem `location`-Block eine einzige Zeile mit `proxy_set_header`. Was kann dadurch kaputtgehen?
3. Die WAF meldet seit einem Jahr keinen einzigen Angriff. Nenne zwei Erklärungen.
4. Mira sieht über den Proxy die Stundenzettel von Jonas. Welche der vier Stationen hat versagt?
5. Die Chefin will den ausgehenden Verkehr öffnen, „nur zur Sicherheit, das muss ja keiner wissen“. Was antwortest du?

<details>
<summary>Antworten</summary>

1. Er erfindet für jede Anfrage eine neue Adresse. Jede bekommt ihren eigenen Vorrat.
2. In diesem Block fehlen alle geerbten Kopfzeilen. Der Besucher kann der Anwendung dann einen fremden Namen nennen.
3. Alle gehen an ihr vorbei, sie steht noch auf Beobachten, oder niemand liest das Protokoll.
4. Keine. Die Anfrage ist gültig, und Mira ist angemeldet. Die Anwendung prüft nicht, wem die Zettel gehören.
5. Dass es heimlich nicht geht: Alle müssen es vorher wissen, ein Betriebsrat bestimmt mit, und eine Folgenabschätzung ist zu prüfen. Danach die Frage, was der Virenschutz auf den Rechnern nicht schon leistet.

</details>

### Neue Begriffe

Rate Limiting, OpenID Connect, PKCE, Core Rule Set, Forward Proxy, TLS Inspection, ICAP. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Der Türsteher steht, und die Anwendung dahinter ist noch immer dieselbe. Wer eine Anwendung selbst entwirft, kann früher anfangen und ihr die lohnenden Daten gar nicht erst geben. Wie das bei einem Online-Shop aussieht, zeigt Kapitel @online-shop.

## Quellen {-}

1. IETF: RFC 9700, Best Current Practice for OAuth 2.0 Security, Abschnitte 2.1 und 4.13, <https://rfc-editor.org/rfc/rfc9700.html>
2. nginx: Module ngx_http_proxy_module, <https://nginx.org/en/docs/http/ngx_http_proxy_module.html>
3. nginx: Module ngx_http_limit_req_module, <https://nginx.org/r/limit_req>
4. OpenID Foundation: How OpenID Connect Works, <https://openid.net/foundation/how-connect-works/>
5. nginx: Module ngx_http_oidc_module, <https://nginx.org/en/docs/http/ngx_http_oidc_module.html>
6. OSV: CVE-2026-40575, <https://osv.dev/vulnerability/CVE-2026-40575>
7. OWASP CRS: Migrating CRS 3 to 4, Part 7: Engines, 11. Mai 2026, <https://coreruleset.org/20260511/migrating-crs-3-to-4-part-7-engines/>
8. WAFFLED: Exploiting Parsing Discrepancies to Bypass Web Application Firewalls, 2025 (Zusammenfassung), <https://arxiv.org/abs/2503.10846v1>
9. BSI: IT-Grundschutz-Kompendium, Edition 2023, Bausteine APP.3.2 und NET.3.2, <https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Grundschutz/IT-GS-Kompendium/XML_Kompendium_2023.xml?__blob=publicationFile&v=4>
10. § 87 BetrVG, <https://www.gesetze-im-internet.de/betrvg/__87.html>
11. UIMC: Privatnutzung, Bericht über das Hinweispapier der Bundesnetzagentur, 28. Oktober 2025, <https://www.uimc.de/privatnutzung-bnetzag/>
12. de lege data: Bericht über den Jahresbericht 2024 der LDI NRW, Juli 2024, <https://www.delegedata.de/2024/07/endlich-keine-anwendbarkeit-des-fernmeldegeheimnisses-fuer-arbeitgeber-bei-erlaubter-geduldeter-privater-nutzung-von-betrieblichen-e-mail-oder-internetdiensten-datenschutzbehoerde-nrw/>
13. Squid: ssl_bump, <http://www.squid-cache.org/Doc/config/ssl_bump/>

<!-- translated from 14dcab01900258673ef7159815bbdd57394761e2 -->
