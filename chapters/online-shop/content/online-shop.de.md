# Ein Shop, der seine Kunden nicht kennt

**Lernziel:** Nach diesem Kapitel kannst du einen Online-Shop so aufteilen, dass ein Einbruch in den Shop wenig verrät, für jede Datenart sagen, welches System sie kennt und wie lange, und an einem kleinen Modell prüfen, was ein übernommener Shop noch anrichten kann.

**Voraussetzungen:** Kapitel @data-protection, @keys-and-certificates, @planning-firewalls und @untrusted-input. Für die Übung brauchst du die Maschine `web` aus Kapitel @lab.

> **Zum Stand:** Das Modell aus diesem Kapitel lief im Dezember 2026 auf Debian 13 mit Python 3.13, nicht im Labor auf Proxmox. Es hat keinen Browser, keinen echten Zahlungsdienst und nur erfundene Kunden. Ein fertiges Shop-Programm haben wir nicht untersucht. Die rechtlichen Teile sind keine Rechtsberatung und nicht juristisch geprüft. Widerruf, Pflichtangaben, Kauf auf Rechnung und die Regeln zur Altersprüfung fehlen hier.

## Elftausend Geburtstage {#eleven-thousand-birthdays}

Das Weinkontor am Hafen verkauft seit 2013 auch im Netz. Inhaberin Petersen kennt Jonas vom Umbau ihres Ladens, den das Planungsbüro gezeichnet hat. „Kannst du mal über den Shop schauen? Nebenan wurde einer gehackt.“

Jonas meldet sich an der Verwaltungsseite an und sieht 11 000 Kunden: Name, Anschrift, Telefon, Geburtsdatum, jede Flasche seit 2013. „Wozu brauchst du die Geburtsdaten?“ – „Wegen der Volljährigkeit.“ – „Dann brauchst du kein Datum. Du brauchst ein Ja.“

An diesem Satz hängt der ganze Entwurf. Ein Shop muss selten wissen, *wer* jemand ist. Meistens braucht er eine Antwort auf eine Frage.

## Wer weiß was? {#who-knows-what}

Heute liegt alles in einer Datenbank, und zwar in der, die am Internet hängt. Der Entwurf verteilt es auf fünf Systeme. Die **Kundenkartei** ist neu. Sie steht hinter dem Shop und kennt als einziges System die Person zu einer Bestellung.

![Fünf Systeme: Der Shop fragt nur die Kundenkartei. Sie prüft beim Zahlungsdienst und beliefert Versand und Buchhaltung](../images/knowledge.de.svg)

*Abbildung: Der Shop stellt Fragen und meldet Bestellungen. Namen bekommt er nie zu sehen.*

| System | Kennt | Kennt nicht |
|---|---|---|
| Shop | eigene Kennung, Artikel, Preis, Stand der Bestellung | Name, Anschrift, Geburtsdatum, Karte |
| Kundenkartei | Name, Anschrift, Geburtsdatum, alle Kennungen, bestellte Artikel | Kartennummer, nur angesehene Artikel |
| Zahlungsdienst | Karte, Betrag, Zahlungsnummer | Inhalt des Warenkorbs |
| Versand | Anschrift und Paketnummer, bis zur Zustellung | Geburtsdatum, Zahlung |
| Buchhaltung | Rechnung mit Name und Anschrift | Passwort, Karte |

Die rechte Spalte ist die wichtigere. Jeder Eintrag dort ist etwas, das bei einem Einbruch in dieses System nicht gestohlen werden kann.

Die Aufteilung verbindet drei Grundsätze: Daten trennen, Antworten statt Daten geben und für jeden Zweck eine eigene Kennung vergeben.

## Antworten statt Daten {#answers-instead-of-data}

Die Kundenkartei bietet keine Abfrage „gib mir den Kunden“ an. Es gibt nur benannte Fragen, und jede hat eine eigene Berechtigung:

| Frage | Wer darf | Antwort |
|---|---|---|
| Ist 7f3a… volljährig? | Shop | ja oder nein |
| 7f3a… bestellt Wein 0815, bezahlt mit Zahlung 991. Geht das in Ordnung? | Shop | ja oder nein |
| Wohin geht das Paket für c41e…? | Versand | Name und Anschrift |
| Zeig mir die Kundin am Telefon | Kundenbetreuung | ein Datensatz, mit Grund im Protokoll |

Ein Nein kommt ohne Begründung. Auch eine unbekannte Kennung ergibt nur „nein“, sonst ließe sich mit der Frage herausfinden, welche Kennungen es gibt.

**So bleibt der Shop beweglich.** Will Petersen Stammkunden einen Rabatt geben, kommt eine neue Frage hinzu: „Hat 7f3a… schon einmal bestellt?“ Das ist etwas Arbeit, und jemand muss sie bewusst freigeben. Beim alten Aufbau wäre es eine Zeile gewesen, denn der Shop wusste ohnehin alles. Diese Bequemlichkeit ist der Preis.

Auswertungen brauchen ebenfalls keine Namen. „Wie viele Kunden kaufen Riesling zweimal?“ beantwortet der Shop aus seinen eigenen Kennungen.

Wie man ein Programm in Teile zerlegt, die wenig voneinander wissen, behandelt das Kapitel ["Software architecture: arranging the whole"](https://github.com/rbe/software-development-book/blob/main/chapters/architecture/content/architecture.md) in *Art of Coding*, unserem Buch über Softwareentwicklung (auf Englisch).

> **Ein eingetipptes Geburtsdatum ist eine Behauptung.** Die Kundenkartei rechnet richtig, aber mit dem, was der Kunde angegeben hat. Ob das für eine Ware genügt oder ob jemand an der Haustür einen Ausweis sehen muss, klärst du rechtlich und nicht technisch.

## Eine Kennung für jeden Zweck {#an-identifier-for-every-purpose}

Shop, Versand und Buchhaltung nennen denselben Menschen verschieden. Nur die Kundenkartei kann übersetzen. Wer die Datenbanken von Shop und Versand stiehlt, kann sie über die Kennung nicht zusammenführen. Über Zeitpunkte und Artikel gelingt es manchmal trotzdem, vor allem bei wenigen Bestellungen am Tag.

**Die Falle: der Hashwert der E-Mail-Adresse.** Er sieht zufällig aus und lässt sich ohne Tabelle berechnen. Genau das kann der Dieb auch. Er probiert Adressen durch, bis der Wert passt:

```console {on="Debian 13, Python"}
$ python3 - <<'EOF'
import hashlib
stolen = hashlib.sha256(b"helga.petersen@post.example").hexdigest()
tries = 0
for first in ("anna", "ole", "helga", "mira"):
    for last in ("lindner", "petersen", "hansen"):
        for sep in (".", "", "-"):
            tries += 1
            mail = f"{first}{sep}{last}@post.example"
            if hashlib.sha256(mail.encode()).hexdigest() == stolen:
                print(mail, "after", tries, "tries")
EOF
helga.petersen@post.example after 22 tries
```

Mit einer Liste echter Adressen aus früheren Datenlecks geht es genauso. Eine Kennung muss deshalb **zufällig** sein und in einer Tabelle stehen. Die Alternative ist eine Berechnung mit einem geheimen Schlüssel (HMAC), der nur in der Kundenkartei liegt.

**Kennungen machen niemanden anonym.** Das heißt Pseudonymisierung, und du kennst sie aus Kapitel @data-protection. Solange das Weinkontor die Tabelle hat, bleiben auch die Daten im Shop für das Weinkontor personenbezogen. So sah es der EuGH 2025 [1]. Auskunft, Löschung und die Meldung von Pannen gelten also auch für den Shop. Die DSGVO nennt die Pseudonymisierung als Schutzmaßnahme (Art. 25 und 32) [2]. Aus ihren Pflichten entlässt sie dich nicht.

## Eine Bestellung, Schritt für Schritt {#one-order-step-by-step}

1. Die Kundin meldet sich beim Anmeldedienst an oder bestellt als Gast. Der Shop bekommt eine Kennung und kein Passwort. Den Ablauf mit OpenID Connect zeigt Kapitel @web-proxy.
2. Der Shop fragt, ob diese Kennung Wein kaufen darf.
3. Die Anschrift tippt sie auf einer Seite ein, die nicht zum Shop gehört und eine eigene Adresse hat. Bezahlt wird beim Zahlungsdienst.
4. Der Shop meldet Kennung, Artikel und Zahlungsnummer.
5. Die Kundenkartei fragt **selbst** beim Zahlungsdienst nach, ob das Geld da ist. Sie vergleicht den Betrag mit ihrer eigenen Preisliste und merkt sich, dass die Zahlung verbraucht ist.
6. Versand und Buchhaltung bekommen ihren Teil von der Kundenkartei und nie vom Shop.

Bei Schritt 5 verläuft die Grenze zwischen „der Shop sagt“ und „wir wissen“. Glaubte die Kundenkartei dem Shop den Preis, verkaufte ein übernommener Shop jede Flasche für einen Euro. Ohne den Vermerk ließe sich mit einer Zahlung zehnmal bestellen.

## Im Netz {#in-the-network}

Der Shop steht in der DMZ, die Kundenkartei in einer Zone dahinter. Nach dem Merksatz aus Kapitel @planning-firewalls soll die schwächere Zone keine Verbindung beginnen. Hier wartet aber eine Kundin auf die Antwort. Unterscheide deshalb nach Eile:

| Vorgang | Wer beginnt? | Warum |
|---|---|---|
| „Ist 7f3a… volljährig?“ | Shop, als begründete Ausnahme | die Kundin wartet |
| Bestellung melden | besser umgedreht: Der Shop legt ab, die Kundenkartei holt | ein paar Sekunden stören niemanden |
| Neue Anschrift | umgedreht: Die Seite legt verschlüsselt ab, die Kundenkartei holt | die Seite am Internet behält nichts Lesbares |

Für die neue Anschrift genügt ein öffentlicher Schlüssel. Die Eingabeseite verschlüsselt damit und kann danach selbst nicht mehr lesen, was sie abgelegt hat (Kapitel @cryptography).

Die Ausnahme bekommt eine Regel mit *einer* Quelle, *einem* Ziel und *einem* Port. Dazu gehört ein Eintrag im Protokoll. In pf, mit `$registry` für die Adresse der Kundenkartei:

```text {on="fw, OpenBSD 8.0, pf"}
pass in log quick on $dmz inet proto tcp from $web to $registry port 8445
```

> **Dasselbe mit nftables: die eine Ausnahme.** In der Kette `forward`:
>
> ```text {on="Debian 13, nftables"}
> iifname $dmz ip saddr $web ip daddr $registry tcp dport 8445 log prefix "registry: " accept
> ```

Beide Regeln erlauben nur den Weg. Wer am anderen Ende spricht, prüft das Client-Zertifikat, und was er fragen darf, eine Liste (Kapitel @keys-and-certificates).

## Das Modell {#the-model}

Das folgende Programm ist die Kundenkartei in klein. Es zeigt die Stellen, auf die es ankommt, und ersetzt kein fertiges Produkt: Der Zahlungsdienst ist eine Datei, die Buchhaltung eine zweite, und die Zähler sind nach einem Neustart leer. Am Anfang stehen die Rechte, die Preise und die Obergrenzen:

```python {on="web, Debian 13, Python" file="/home/registry/registry.py"}
"""Customer registry: answers questions, never hands out a whole customer."""
import csv, datetime, http.server, json, secrets, sqlite3, ssl, sys, time

RIGHTS = {"shop": {"adult", "order"}, "shipping": {"label"}}
PRICES = {"wine-0815": 1290, "glass-2": 890}   # cents, kept here and not in the shop
PER_CUSTOMER, PER_CALLER = 5, 30               # questions per hour
```

`RIGHTS` ordnet jedem Namen aus dem Zertifikat seine Fragen zu. Was nicht in der Liste steht, wird abgelehnt und protokolliert. Als Nächstes die Datenbank:

```python {on="web, Debian 13, Python" file="/home/registry/registry.py"}
db = sqlite3.connect("registry.db")
db.executescript("""
pragma secure_delete = on;
create table if not exists customer(
    nr integer primary key autoincrement, name, address, born);
create table if not exists id(value primary key, nr, system);
create table if not exists sale(payment primary key, nr, item, amount, day);""")
```

`secure_delete` überschreibt Gelöschtes. Sonst nimmt SQLite nur den Eintrag aus dem Verzeichnis, und der Name steht weiter in der Datei. Im Test war er mit einer einfachen Textsuche zu finden. Die SQLite-Version von Debian überschreibt schon von sich aus, andere tun es nicht.

Zwei Funktionen legen einen Kunden an und löschen ihn. Jedes System bekommt seine eigene zufällige Kennung:

```python {on="web, Debian 13, Python" file="/home/registry/registry.py"}
def add(name, address, born):
    nr = db.execute("insert into customer(name, address, born) values(?,?,?)",
                    (name, address, born)).lastrowid
    for system in RIGHTS:
        value = secrets.token_hex(8)
        db.execute("insert into id values(?,?,?)", (value, nr, system))
        print(system, value)

def forget(shop_id):
    nr = find("shop", shop_id)
    db.execute("delete from customer where nr=?", (nr,))
    db.execute("delete from id where nr=?", (nr,))
    db.execute("update sale set nr=null where nr=?", (nr,))
```

Wird ein Kunde gelöscht, bleibt der Verkauf für die Buchhaltung stehen, aber ohne die Nummer des Kunden. Die nächste Funktion sucht, wer hinter einer Kennung steckt, und die erste Frage benutzt das Ergebnis:

```python {on="web, Debian 13, Python" file="/home/registry/registry.py"}
def find(system, value):
    row = db.execute("select nr from id where system=? and value=?",
                     (system, str(value))).fetchone()
    return row and row[0]

def adult(nr, _):
    row = db.execute("select born from customer where nr=?", (nr,)).fetchone()
    today = datetime.date.today()
    return {"ok": bool(row) and row[0] <= f"{today.year - 18}{today:-%m-%d}"}
```

`find` sucht eine Kennung nur unter denen des *Anrufers*. Mit der Kennung aus dem Shop kann der Versand nichts anfangen. `adult` antwortet mit Ja oder Nein und verrät das Geburtsdatum nicht.

Am meisten Arbeit macht die Meldung einer Bestellung, denn die Kartei glaubt dem Shop nicht. Sie vergleicht den Preis und fragt selbst beim Zahlungsdienst nach:

```python {on="web, Debian 13, Python" file="/home/registry/registry.py"}
def order(nr, q):
    item, payment = q.get("item"), q.get("payment")
    with open("paid.csv") as f:                # stands for asking the payment service
        paid = {p: int(cents) for p, cents in csv.reader(f)}
    if not nr or item not in PRICES or paid.get(payment) != PRICES[item]:
        return {"ok": False}
    try:
        db.execute("insert into sale values(?,?,?,?,?)", (payment, nr, item,
                   PRICES[item], datetime.date.today().isoformat()))
    except sqlite3.IntegrityError:             # this payment was used before
        return {"ok": False}
    who = db.execute("select name, address from customer where nr=?", (nr,)).fetchone()
    with open("invoices.csv", "a") as f:       # stands for the accounting system
        csv.writer(f).writerow([*who, item, PRICES[item], datetime.date.today()])
    return {"ok": True}
```

Die Zahlung ist der Schlüssel der Tabelle `sale`, deshalb zählt dieselbe Zahlung nur einmal. Die dritte Frage stellt der Versand. Danach sagt eine Liste, welche Funktion welche Frage beantwortet:

```python {on="web, Debian 13, Python" file="/home/registry/registry.py"}
def label(nr, _):
    row = db.execute("select name, address from customer where nr=?", (nr,)).fetchone()
    return {"to": row}

QUESTIONS = {"adult": adult, "order": order, "label": label}
```

Ein Zähler begrenzt, wie viele Fragen in einer Stunde erlaubt sind:

```python {on="web, Debian 13, Python" file="/home/registry/registry.py"}
seen = {}
def too_many(key, limit):
    now = time.time()
    seen[key] = [t for t in seen.get(key, []) if t > now - 3600]
    if len(seen[key]) >= limit:
        return True
    seen[key].append(now)
    return False
```

Übrig ist der Teil, der mit dem Netz spricht. Den Namen des Anrufers nimmt er aus dem Client-Zertifikat und nicht aus der Anfrage:

```python {on="web, Debian 13, Python" file="/home/registry/registry.py"}
class Handler(http.server.BaseHTTPRequestHandler):
    timeout = 5
    def reply(self, code, data):
        self.send_response(code)
        self.end_headers()
        self.wfile.write(json.dumps(data).encode() + b"\n")
    def do_POST(self):
        subject = self.connection.getpeercert()["subject"]
        caller = dict(pair for part in subject for pair in part)["commonName"]
        question = self.path.strip("/")
        if question not in RIGHTS.get(caller, ()):
            print("DENIED", caller, question, flush=True)
            return self.reply(403, {})
```

Bis hierher kommt nur, wer das Recht zu dieser Frage hat. Jetzt liest das Programm die Anfrage, höchstens 1000 Byte, und zählt:

```python {on="web, Debian 13, Python" file="/home/registry/registry.py"}
        size = min(int(self.headers.get("Content-Length", 0)), 1000)
        q = json.loads(self.rfile.read(size))
        if (too_many(caller, PER_CALLER)
                or too_many((caller, str(q.get("id"))), PER_CUSTOMER)):
            print("ALARM", caller, "asks too often", flush=True)
            return self.reply(429, {})
        with db:
            answer = QUESTIONS[question](find(caller, q.get("id")), q)
        self.reply(200, answer)
    def log_message(self, *args):
        pass
```

`too_many` zählt doppelt: je Kunde und je Anrufer. Warum beides nötig ist, zeigt die Übung.

Am Ende steht der Start des Programms. Mit Wörtern auf der Kommandozeile legt es einen Kunden an oder löscht ihn. Ohne sie beantwortet es Fragen, und zwar nur über TLS mit Client-Zertifikat:

```python {on="web, Debian 13, Python" file="/home/registry/registry.py"}
if __name__ == "__main__":
    if len(sys.argv) > 1:                      # add NAME ADDRESS BORN | forget SHOP_ID
        with db:
            {"add": add, "forget": forget}[sys.argv[1]](*sys.argv[2:])
        sys.exit()
    tls = ssl.create_default_context(ssl.Purpose.CLIENT_AUTH, cafile="ca.pem")
    tls.verify_mode = ssl.CERT_REQUIRED
    tls.load_cert_chain("registry.pem", "registry.key")
    server = http.server.HTTPServer(("127.0.0.1", 8445), Handler)
    server.socket = tls.wrap_socket(server.socket, server_side=True,
                                    do_handshake_on_connect=False)
    server.serve_forever()
```

## Was auch das nicht löst {#what-even-this-does-not-solve}

- **Der übernommene Shop sieht zu.** Fremder Code auf der Seite kann eine falsche Bezahlseite einblenden oder nach der Anschrift fragen. Eigene Adressen für Kasse und Anschrift helfen nur Kunden, die hinsehen.
- **Der übernommene Shop fragt.** Er hat ja das Recht dazu. OWASP führt zwei passende Risiken: Niemand prüft, wem ein Datensatz gehört (API1), und ein Geschäftsablauf lässt sich ungebremst wiederholen (API6) [3]. Obergrenzen machen den Schaden klein und langsam.
- **Eine Obergrenze lässt sich missbrauchen.** Wer sie absichtlich ausschöpft, hält den Verkauf an. Setze sie deutlich über deinen stärksten Tag, und lass dich schon vorher warnen.
- **Die Kundenkartei ist jetzt das lohnendste Ziel,** und ohne sie steht der Verkauf. Sie braucht die meiste Pflege, eine Sicherung und einen Plan für den Ausfall. Ein paar Felder zusätzlich zu verschlüsseln hilft gegen gestohlene Sicherungen, solange der Schlüssel woanders liegt.
- **Ein automatisches Nein** kann unter Art. 22 DSGVO fallen, wenn es jemanden erheblich beeinträchtigt, zum Beispiel nach einer Bonitätsprüfung ohne Menschen [2]. Dann braucht es einen Weg zu einer Person.

## Was das Recht vom Entwurf verlangt {#what-the-law-demands-of-the-design}

**Bestellen ohne Konto.** Die deutschen Datenschutzbehörden verlangen grundsätzlich einen Gastzugang, auch wenn es daneben Kundenkonten gibt. Eine Karte für den nächsten Einkauf zu speichern, braucht eine Einwilligung [4]. Der Europäische Datenschutzausschuss sieht es in seinen Empfehlungen 2/2025 ähnlich und lässt ein Pflichtkonto nur in wenigen Fällen zu, etwa bei einem Abonnement [5]. Die Anhörung dazu endete im Februar 2026. Eine endgültige Fassung haben wir im Dezember 2026 nicht gefunden.

**Aufheben gegen Löschen.** Rechnungen bleiben acht Jahre, gerechnet ab dem Ende des Kalenderjahres [6]. Das gilt für die Rechnung und nicht für das Kundenkonto. Hier zahlt sich die Trennung aus:

| Nach dem Löschen | Was bleibt |
|---|---|
| Kundenkartei | nichts über die Person |
| Buchhaltung | die Rechnung, gesperrt für alles andere |
| Shop | Bestellungen zu einer Kennung, die auf niemanden mehr zeigt |
| Sicherungen | alles, bis sie überschrieben sind. Führe die Löschungen nach einem Zurückspielen erneut aus |

**Karten.** Auch mit fremder Bezahlseite gelten Pflichten aus **PCI DSS**, dem Regelwerk der Kartenfirmen. Wie viele, hängt an einer Entscheidung im Entwurf. Bettest du das Bezahlformular in deine Seite ein, musst du zusätzlich bestätigen, dass sie nicht für Angriffe über Skripte anfällig ist. Leitest du zum Zahlungsdienst weiter, entfällt diese Bestätigung [7]. Dazu können regelmäßige Schwachstellenscans kommen [8]. Was genau einzureichen ist, sagt dir der Zahlungsdienst. **Für einen kleinen Shop ist Weiterleiten der einfachere Weg.**

**Was sich ändern könnte.** Die EU verhandelt über Änderungen der DSGVO. Der Rat will den Begriff der personenbezogenen Daten unverändert lassen und die Pseudonymisierung in einem neuen Artikel genauer regeln [9]. Beschlossen war davon im Dezember 2026 nichts.

## Und das Weinkontor? {#and-the-wine-shop}

Petersen hat vier Angestellte und ein fertiges Shop-Programm. Eine eigene Kundenkartei baut dort niemand. Drei Schritte bringen am meisten und kosten wenig:

1. **Weiterleiten zum Bezahlen.** Karten berühren den Shop nie.
2. **Gastbestellung anbieten** und nach dem Geburtsdatum nur fragen, wenn es gebraucht wird. Danach bleibt „volljährig: ja“ und das Datum verschwindet.
3. **Anschriften nach dem Versand löschen,** sobald die Frist für Rückfragen vorbei ist. Die Rechnung liegt getrennt in der Buchhaltung.

Vor dem Kauf eines Shop-Programms fragst du deshalb: Kann es Kundendaten nach einer Frist selbst löschen, und lässt sich die Rechnung außerhalb aufbewahren?

Aus 11 000 Datensätzen würden so die paar Dutzend, deren Paket gerade unterwegs ist.

## Übung: Spiel den gestohlenen Shop

Du richtest auf `web` zwei Benutzer ein, die einander nicht in die Dateien sehen: `registry` und `shop`. Danach übernimmst du die Rolle des Einbrechers im Shop. Im echten Betrieb wären es zwei Maschinen in zwei Zonen.

**Teil A: Entwerfen (30 Minuten).** Nimm einen Shop, den du kennst, und fülle die Tabelle aus Abschnitt @who-knows-what für ihn aus. Streiche dann in jeder Zeile einen Eintrag aus der Spalte „Kennt“. Schreibe daneben, welche Frage ihn ersetzt.

**Teil B: Aufbauen (30 Minuten).** Lege die Benutzer an und speichere das Programm als `/home/registry/registry.py`:

```console {on="web, Debian 13"}
web# apt install curl openssl python3
web# useradd -m -s /bin/bash registry
web# useradd -m -s /bin/bash shop
web# chmod 700 /home/registry /home/shop
web# su - registry
```

Erzeuge als `registry` eine Zertifizierungsstelle und drei Zertifikate:

```console {on="web, Debian 13"}
$ K="-newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes"
$ openssl req -x509 $K -days 365 -subj /CN=Shop-CA -keyout ca.key -out ca.pem \
    -addext keyUsage=critical,keyCertSign,cRLSign
$ printf 'extendedKeyUsage=serverAuth,clientAuth\nsubjectAltName=DNS:localhost\n' > ext
$ for n in registry shop shipping; do
    openssl req $K -subj /CN=$n -keyout $n.key -out $n.csr
    openssl x509 -req -in $n.csr -CA ca.pem -CAkey ca.key -CAcreateserial \
      -days 90 -extfile ext -out $n.pem
  done
```

Trage zwei Kunden ein, eine davon minderjährig, und notiere die ausgegebenen Kennungen. Lege dann drei Zahlungen an und starte die Kundenkartei:

```console {on="web, Debian 13"}
$ python3 registry.py add "Aunt Helga" "Deichweg 3" 1950-04-02
$ python3 registry.py add "Lena" "Hafenstr. 1" 2012-06-01
$ printf 'pay-1,1290\npay-2,100\npay-3,890\n' > paid.csv
$ python3 registry.py
```

Der Shop bekommt in einem zweiten Fenster nur, was er braucht:

```console {on="web, Debian 13"}
web# cd /home/registry
web# install -o shop -m 600 ca.pem shop.pem shop.key /home/shop/
web# su - shop
$ ask() { curl -s -w '%{http_code}\n' --cacert ca.pem --cert shop.pem \
    --key shop.key -d "$2" "https://localhost:8445/$1"; }
```

**Teil C: Verkaufen (20 Minuten).** Setze für `IDENTIFIER` Helgas Kennung aus der Zeile `shop` ein und führe die Aufrufe nacheinander aus. Notiere vor jedem, was du erwartest:

```console {on="web, Debian 13"}
$ ask adult '{"id":"IDENTIFIER"}'
$ ask adult '{"id":"IDENTIFIER-OF-LENA"}'
$ ask adult '{"id":"does-not-exist"}'
$ ask order '{"id":"IDENTIFIER","item":"wine-0815","payment":"pay-1"}'
$ ask order '{"id":"IDENTIFIER","item":"wine-0815","payment":"pay-1"}'
$ ask order '{"id":"IDENTIFIER","item":"wine-0815","payment":"pay-2"}'
$ ask label '{"id":"IDENTIFIER"}'
$ echo "IDENTIFIER,wine-0815,pay-1" >> orders.csv
```

**Teil D: Einbrechen (30 Minuten).** Der Shop gehört jetzt dir. Du bist Benutzer `shop` und hast alles, was er hat.

1. Durchsuche dein Heimatverzeichnis nach „Helga“ und „Deichweg“. Versuche, `/home/registry/registry.db` zu lesen.
2. Frage 40-mal nach *verschiedenen* Kennungen. Ab welcher Anfrage bremst die Kartei?
3. Starte die Kundenkartei neu, damit die Zähler leer sind, und frage dann achtmal nach *derselben*.
4. Was erscheint währenddessen im Fenster der Kundenkartei?
5. Rechne aus: Wie lange braucht ein Einbrecher mit allen Kennungen, um bei 11 000 Kunden je eine Frage zu stellen?

```console {on="web, Debian 13"}
$ for i in $(seq 40); do ask adult "{\"id\":\"probe-$i\"}"; done | grep -E '^[0-9]+$' | uniq -c
$ for i in $(seq 8); do ask adult '{"id":"IDENTIFIER"}'; done
```

**Teil E: Vergessen (20 Minuten).** Lösche Helga als Benutzer `registry` und sieh in jeder Datei nach, was von ihr übrig ist:

```console {on="web, Debian 13"}
$ python3 registry.py forget IDENTIFIER
$ grep -a -c Helga registry.db
$ cat invoices.csv
$ cp registry.db copy.db
```

Begründe zu jedem Rest, warum er bleiben darf. Was wäre, wenn du die Kopie *vor* dem Löschen angelegt hättest?

**Teil F: Eine neue Frage (freiwillig, 30 Minuten).** Ergänze im Programm die Frage `known`: Hat dieser Kunde schon einmal bestellt? Sie soll nur `true` oder `false` antworten und nur dem Shop offenstehen.

<details>
<summary>Lösungshinweise</summary>

**Teil A:** Typisch sind: Geburtsdatum → „volljährig?“, Telefonnummer → „Nachricht an Kunde 7f3a… schicken“, Kartennummer → Zahlungsnummer. Findest du in einer Zeile nichts zum Streichen, frage nach der Dauer: Muss das System es *noch* wissen?

**Teil C:** Die Antworten lauten der Reihe nach `true`, `false`, `false`, `true`, `false`, `false`. Lena und die erfundene Kennung ergeben dieselbe Antwort. Die zweite Bestellung scheitert, weil `pay-1` verbraucht ist, die dritte, weil ein Euro nicht der Preis ist. Die Frage `label` endet mit `403`: Der Shop darf sie nicht stellen.

**Teil D:** Bei dir liegen nur Kennung, Artikel und Zahlungsnummer, und die Datenbank meldet `Permission denied`. In Schritt 2 hängt die Zahl davon ab, was du vorher gefragt hast: Zusammen sind es 30 erlaubte Fragen, danach kommt `429`. Abgelehnte Fragen nach `403` zählen nicht mit. In Schritt 3 ist nach fünf Antworten Schluss. Ohne die Grenze je Anrufer wäre Schritt 2 ungebremst durchgelaufen, denn jede Kennung kam nur einmal vor. Im anderen Fenster steht für jede abgewiesene Frage `ALARM shop asks too often`. Für 11 000 Kunden braucht der Einbrecher 11 000 / 30 = 367 Stunden, also gut 15 Tage mit ständigem Alarm. Am Ende kennt er zu jeder Kennung ein Ja oder Nein und keinen Namen.

**Teil E:** In der Datenbank bleibt die Zahlung `pay-1` ohne Kunden stehen, damit niemand sie ein zweites Mal benutzt. In `invoices.csv` steht die Rechnung mit Namen, die aufbewahrt werden muss. Im Shop bleibt eine Kennung, zu der es keine Person mehr gibt. Eine ältere Kopie enthielte Helga noch. Deshalb brauchst du eine Liste der Löschungen, die du nach jedem Zurückspielen abarbeitest, und darin stehen Kennungen und keine Namen.

**Teil F:** Eine Lösung sind drei Änderungen: `"known"` in `RIGHTS` beim Shop, ein Eintrag in `QUESTIONS` und diese Funktion:

```python {on="web, Debian 13, Python"}
def known(nr, _):
    row = db.execute("select 1 from sale where nr=?", (nr,)).fetchone()
    return {"ok": bool(row)}
```

</details>

### So prüfst du deine Lösung

- In deiner Tabelle steht zu jeder Datenart mindestens ein System, das sie *nicht* kennt.
- Eine Suche nach Namen und Anschrift findet als Benutzer `shop` nichts.
- Du kannst sagen, nach wie vielen Fragen die Kartei bremst und wer den Alarm liest.
- Nach dem Löschen kannst du jeden verbliebenen Rest begründen.

Räume auf, indem du die Kundenkartei mit Strg+C beendest und beide Benutzer mit `userdel -r` löschst.

## Zusammenfassung

- Ein Shop braucht meistens Antworten und selten Daten. Jede Frage bekommt einen Namen und ein eigenes Recht.
- Die Person zur Bestellung kennt nur ein System hinter dem Shop. Jedes System hat eigene, zufällige Kennungen.
- Geld, Preis und einmalige Verwendung prüft die Kundenkartei selbst.
- Ein übernommener Shop darf weiter fragen. Zwei Obergrenzen und ein Alarm machen daraus einen kleinen, langsamen Schaden.
- Pseudonyme Daten bleiben personenbezogen, solange es die Zuordnung gibt.
- Kleine Shops leiten zum Bezahlen weiter, bieten Gastbestellungen an und löschen Anschriften nach dem Versand.

### Kontrollfragen

1. Warum ist der Hashwert einer E-Mail-Adresse keine gute Kennung?
2. Der Shop meldet: „Zahlung 991 ist eingegangen, 12,90 Euro.“ Was prüft die Kundenkartei?
3. Warum genügt eine Obergrenze je Kunde nicht?
4. Eine Kundin verlangt die Löschung. Die Rechnung ist zwei Jahre alt. Was löschst du?
5. Warum bekommt der Shop auf eine unbekannte Kennung „nein“ und keine Fehlermeldung?

<details>
<summary>Antworten</summary>

1. Jeder kann ihn für bekannte oder erratene Adressen ausrechnen und vergleichen. Eine Kennung muss zufällig sein oder von einem geheimen Schlüssel abhängen.
2. Beim Zahlungsdienst: ob es die Zahlung gibt und welcher Betrag ankam. In den eigenen Daten: ob der Betrag zum Preis passt und ob die Zahlung schon verbraucht ist.
3. Ein Einbrecher stellt zu jedem Kunden nur eine Frage und bleibt überall unter der Grenze. Erst die Summe über alle fällt auf.
4. Den Datensatz in der Kundenkartei samt Kennungen. Die Rechnung bleibt bis zum Ende der acht Jahre in der Buchhaltung und wird für nichts anderes benutzt.
5. Sonst ließe sich herausfinden, welche Kennungen es gibt.

</details>

### Neue Begriffe

Kundenkartei, HMAC, PCI DSS. Kurze Erklärungen stehen im Glossar (Kapitel @glossary).

### Ausblick

Der Shop weiß wenig, und du hast ihn selbst schon einmal übernommen. Wie du einen solchen Versuch für ein ganzes Netz planst, ohne Schaden anzurichten, zeigt Kapitel @simulating-attacks.

## Quellen {-}

1. EuGH, Urteil vom 4. September 2025, C-413/23 P, Rn. 76 bis 86, <https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:62023CJ0413>. Es erging zur Verordnung 2018/1725 für die Organe der EU, die denselben Begriff verwendet
2. DSGVO, Art. 4 Nr. 5, Art. 22, 25 und 32, <https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:32016R0679>
3. OWASP: API Security Top 10 2023, <https://owasp.org/www-project-api-security/>
4. Datenschutzkonferenz: Datenminimierung im Online-Handel, Beschluss vom 24. März 2022, <https://www.datenschutzkonferenz-online.de/media/dskb/20222604_beschluss_datenminimierung_onlinehandel.pdf>
5. Europäischer Datenschutzausschuss: Recommendations 2/2025, <https://www.edpb.europa.eu/our-work-tools/documents/public-consultations/2025/recommendations-22025-legal-basis-requiring_en>; Mitteilung dazu, <https://www.edpb.europa.eu/news/edpb-gives-recommendations-to-make-online-shopping-more-respectful-of-users-privacy-discusses_en>
6. § 147 AO, <https://www.gesetze-im-internet.de/ao_1977/__147.html>; § 14b UStG, <https://www.gesetze-im-internet.de/ustg_1980/__14b.html>
7. PCI Security Standards Council: FAQ 1588, <https://www.pcisecuritystandards.org/faqs/1588/>
8. Adyen: SAQ A eligibility, <https://docs.adyen.com/development-resources/pci-dss-compliance-guide/saq-a-eligibility>
9. datenschutzticker.de: Digital Omnibus: EU-Rat legt Standpunkt zu Änderungen der DSGVO und ePrivacy-RL fest, November 2026, <https://www.datenschutzticker.de/2026/11/digital-omnibus-eu-rat-legt-standpunkt-zu-aenderungen-der-dsgvo-und-eprivacy-rl-fest/>

<!-- translated from 3e428361ae19a187dabdb2d512b9db5c49aab267 -->
