# A Shop That Does Not Know Its Customers

**Learning goal:** After this chapter you can divide an online shop in such a way that a break-in at the shop reveals little. You can say for every kind of data which system knows it and for how long, and use a small model to check what a hijacked shop can still do.

**Prerequisites:** Chapters @data-protection, @keys-and-certificates, @planning-firewalls and @untrusted-input. For the exercise you need the machine `web` from chapter @lab.

> **Tested with:** The model from this chapter ran in December 2026 on Debian 13 with Python 3.13, not in the lab on Proxmox. It has no browser, no real payment service and only invented customers. We did not examine a ready-made shop program. The legal parts are not legal advice and have not been reviewed by a lawyer. The right of withdrawal, mandatory information, purchase on account and the rules for age checks are missing here.

## Eleven thousand birthdays

The wine shop at the harbor has been selling online too since 2013. The owner, Petersen, knows Jonas from the renovation of the store, which the planning office drew up. "Could you have a look at the shop? Somebody next door was hacked."

Jonas signs in to the administration page and sees 11,000 customers: name, address, phone, date of birth, every bottle since 2013. "What do you need the dates of birth for?" "Because they have to be adults." "Then you do not need a date. You need a yes."

The whole design depends on this sentence. A shop rarely has to know *who* somebody is. Usually it needs an answer to a question.

## Who knows what?

Today, everything is in one database, namely the one connected to the internet. The design spreads it over five systems. The **customer registry** is new. It is behind the shop and is the only system that knows the person who belongs to an order.

![Five systems: the shop asks only the customer registry. The registry checks with the payment service and supplies shipping and accounting](../images/knowledge.svg)

*Figure: The shop asks questions and reports orders. It never gets to see names.*

| System | Knows | Does not know |
|---|---|---|
| Shop | its own identifier, items, price, state of the order | name, address, date of birth, card |
| Customer registry | name, address, date of birth, all identifiers, items ordered | card number, items only looked at |
| Payment service | card, amount, payment number | content of the basket |
| Shipping | address and parcel number, until delivery | date of birth, payment |
| Accounting | invoice with name and address | password, card |

The right-hand column is the more important one. Every entry there is something that cannot be stolen in a break-in on this system.

The division combines three principles: separate data, give answers instead of data, and assign an identifier of its own for every purpose.

## Answers instead of data

The customer registry offers no query "give me the customer". There are only named questions, and each one has a permission of its own:

| Question | Who may ask | Answer |
|---|---|---|
| Is 7f3a… an adult? | shop | yes or no |
| 7f3a… orders wine 0815, paid with payment 991. Is that all right? | shop | yes or no |
| Where does the parcel for c41e… go? | shipping | name and address |
| Show me the customer on the phone | customer service | one record, with the reason in the log |

A no comes without a reason. Even an unknown identifier only results in "no", otherwise the question could be used to find out which identifiers exist.

**This is how the shop stays flexible.** If Petersen wants to give regular customers a discount, a new question is added: "Has 7f3a… ordered before?" That is a bit of work, and somebody has to approve it deliberately. With the old setup, it would have been a single line, because the shop knew everything anyway. This convenience is the price.

Statistics do not need names either. The shop answers "How many customers buy Riesling twice?" from its own identifiers.

How to split a program into parts that know little about each other is the subject of the chapter ["Software architecture: arranging the whole"](https://github.com/rbe/software-development-book/blob/main/chapters/architecture/content/architecture.md) of *Art of Coding*, our book on software development.

> **A date of birth that was typed in is a claim.** The customer registry calculates correctly, but with what the customer stated. Whether that is enough for a product, or whether somebody has to see an ID at the front door, is a question you settle legally and not technically.

## An identifier for every purpose

Shop, shipping and accounting call the same person by different names. Only the customer registry can translate. Whoever steals the databases of shop and shipping cannot join them by the identifier. It sometimes still works by times and items, especially with few orders a day.

**The trap: the hash of the email address.** It looks random and can be computed without a table. But the thief can do exactly that too. They try out addresses until the value matches:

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

It works just as well with a list of real addresses from earlier data leaks. So an identifier must be **random** and be in a table. The alternative is a computation with a secret key (HMAC) that is only in the customer registry.

**Identifiers make nobody anonymous.** This is called pseudonymization, and you know it from chapter @data-protection. As long as the wine shop has the table, the data in the shop also stays personal data for the wine shop. This is how the Court of Justice of the EU saw it in 2025 [1]. So access, erasure and the reporting of data breaches apply to the shop too. The GDPR names pseudonymization as a protective measure (Art. 25 and 32) [2]. It does not release you from its duties.

## One order, step by step

1. The customer signs in at the login service or orders as a guest. The shop gets an identifier and no password. Chapter @web-proxy shows how this works with OpenID Connect.
2. The shop asks whether this identifier may buy wine.
3. She types the address into a page that does not belong to the shop and has an address of its own. Payment takes place at the payment service.
4. The shop reports the identifier, the item and the payment number.
5. The customer registry **itself** asks the payment service whether the money is there. It compares the amount with its own price list and remembers that the payment has been used up.
6. Shipping and accounting get their part from the customer registry and never from the shop.

The border between "the shop says" and "we know" runs through step 5. If the customer registry believed the shop's price, a hijacked shop would sell every bottle for one euro. Without the note, one payment could be used to order ten times.

## In the network

The shop is in the DMZ, the customer registry in a zone behind it. According to the rule to remember from chapter @planning-firewalls, the weaker zone should not start a connection. But here a customer is waiting for the answer. So distinguish by urgency:

| Operation | Who starts? | Why |
|---|---|---|
| "Is 7f3a… an adult?" | the shop, as a justified exception | the customer is waiting |
| Reporting an order | better the other way around: the shop puts it down, the customer registry fetches it | a few seconds bother nobody |
| New address | the other way around: the page puts it down encrypted, the customer registry fetches it | the page on the internet keeps nothing readable |

For the new address, a public key is enough. The input page encrypts with it and afterwards cannot itself read what it has put down (chapter @cryptography).

The exception gets a rule with *one* source, *one* destination and *one* port. An entry in the log belongs to it. In pf, with `$registry` for the address of the customer registry:

```text {on="fw, OpenBSD 8.0, pf"}
pass in log quick on $dmz inet proto tcp from $web to $registry port 8445
```

> **The same with nftables: the one exception.** In the chain `forward`:
>
> ```text {on="Debian 13, nftables"}
> iifname $dmz ip saddr $web ip daddr $registry tcp dport 8445 log prefix "registry: " accept
> ```

Both rules only allow the way. The client certificate checks who is speaking at the other end, and a list checks what they may ask (chapter @keys-and-certificates).

## The model

The following program is the customer registry in miniature. It shows the places that matter and does not replace a finished product: the payment service is a file, accounting is a second one, and the counters are empty after a restart. It begins with the rights, the prices and the upper limits:

```python {on="web, Debian 13, Python" file="/home/registry/registry.py"}
"""Customer registry: answers questions, never hands out a whole customer."""
import csv, datetime, http.server, json, secrets, sqlite3, ssl, sys, time

RIGHTS = {"shop": {"adult", "order"}, "shipping": {"label"}}
PRICES = {"wine-0815": 1290, "glass-2": 890}   # cents, kept here and not in the shop
PER_CUSTOMER, PER_CALLER = 5, 30               # questions per hour
```

`RIGHTS` assigns its questions to every name from the certificate. What is not in the list is denied and logged. The database comes next:

```python {on="web, Debian 13, Python" file="/home/registry/registry.py"}
db = sqlite3.connect("registry.db")
db.executescript("""
pragma secure_delete = on;
create table if not exists customer(
    nr integer primary key autoincrement, name, address, born);
create table if not exists id(value primary key, nr, system);
create table if not exists sale(payment primary key, nr, item, amount, day);""")
```

`secure_delete` overwrites what has been deleted. Otherwise SQLite only takes the entry out of the directory, and the name is still in the file. In the test, a simple text search found it. Debian's version of SQLite overwrites by default, others do not.

Two functions create and delete a customer. Every system gets its own random identifier:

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

When a customer is deleted, the sale stays for accounting, but without the number of the customer. The next function looks up who is behind an identifier, and the first question uses the result:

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

`find` looks for an identifier only among those of the *caller*. Shipping cannot do anything with the identifier from the shop. `adult` answers yes or no and does not reveal the date of birth.

Reporting an order takes the most work, because the registry does not believe the shop. It compares the price and asks the payment service itself:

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

The payment is the key of the table `sale`, so the same payment counts only once. The third question is the one from shipping. After it, a list says which function answers which question:

```python {on="web, Debian 13, Python" file="/home/registry/registry.py"}
def label(nr, _):
    row = db.execute("select name, address from customer where nr=?", (nr,)).fetchone()
    return {"to": row}

QUESTIONS = {"adult": adult, "order": order, "label": label}
```

A counter limits how many questions are allowed in an hour:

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

What is left is the part that talks to the network. It takes the name of the caller from the client certificate, not from the request:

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

Only a caller with the right to this question gets here. Now the program reads the request, at most 1000 bytes, and counts:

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

`too_many` counts twice: per customer and per caller. The exercise shows why both are necessary.

The end is the start of the program. With words on the command line, it creates or deletes a customer. Without them, it answers questions, and only over TLS with a client certificate:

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

Four places are worth a second look:

- `RIGHTS` assigns its questions to every name from the certificate. What is not in the list is denied and logged.
- `find` looks for an identifier only among those of the *caller*. Shipping cannot do anything with the identifier from the shop.
- `too_many` counts twice: per customer and per caller. The exercise shows why both are necessary.
- `secure_delete` overwrites what has been deleted. Otherwise SQLite only takes the entry out of the directory, and the name is still in the file. In the test, a simple text search found it. Debian's version of SQLite overwrites by default, others do not.

## What even this does not solve

- **The hijacked shop watches.** Foreign code on the page can show a fake payment page or ask for the address. Separate addresses for checkout and address entry help only customers who look closely.
- **The hijacked shop asks.** After all, it has the right to. OWASP lists two matching risks: nobody checks whom a record belongs to (API1), and a business process can be repeated without a brake (API6) [3]. Upper limits make the damage small and slow.
- **An upper limit can be abused.** Whoever uses it up on purpose stops the sales. Set it well above your busiest day, and get a warning before that.
- **The customer registry is now the most worthwhile target,** and without it sales stand still. It needs the most care, a backup and a plan for its failure. Encrypting a few fields in addition helps against stolen backups, as long as the key is somewhere else.
- **An automatic no** can fall under Art. 22 GDPR if it significantly affects somebody, for example after a credit check without a human [2]. Then there must be a way to reach a person.

## What the law demands of the design

**Ordering without an account.** The German data protection authorities in principle demand guest access, even if there are customer accounts as well. Storing a card for the next purchase requires consent [4]. The European Data Protection Board takes a similar view in its Recommendations 2/2025 and permits a mandatory account only in a few cases, such as a subscription [5]. The consultation on this ended in February 2026. We did not find a final version in December 2026.

**Keeping versus erasing.** Invoices stay for eight years, counted from the end of the calendar year [6]. This applies to the invoice and not to the customer account. Here the separation pays off:

| After erasure | What remains |
|---|---|
| Customer registry | nothing about the person |
| Accounting | the invoice, blocked for everything else |
| Shop | orders for an identifier that no longer points to anybody |
| Backups | everything, until they have been overwritten. After restoring one, carry out the erasures again |

**Cards.** Even with somebody else's payment page, duties from **PCI DSS** apply, the card companies' set of rules. How many depends on a decision in the design. If you embed the payment form in your page, you additionally have to confirm that the page is not vulnerable to attacks through scripts. If you redirect to the payment service, this confirmation is not needed [7]. Regular vulnerability scans may be added [8]. The payment service tells you exactly what has to be submitted. **For a small shop, redirecting is the simpler way.**

**What could change.** The EU is negotiating changes to the GDPR. The Council wants to leave the definition of personal data unchanged and regulate pseudonymization in more detail in a new article [9]. None of this had been adopted in December 2026.

> **Outside Germany:** The eight years come from German tax law, and other countries set periods of their own. The GDPR and the recommendations of the European Data Protection Board apply in the whole EU. PCI DSS applies worldwide, wherever cards are accepted. The design itself does not depend on any law: a system that does not know something cannot lose it anywhere.

## And the wine shop?

Petersen has four employees and a ready-made shop program. Nobody there will build a customer registry of their own. Three steps achieve the most and cost little:

1. **Redirect for payment.** Cards never touch the shop.
2. **Offer guest orders** and ask for the date of birth only when it is needed. After that, "adult: yes" stays and the date disappears.
3. **Erase addresses after shipping,** as soon as the period for queries is over. The invoice is kept separately in accounting.

So before buying a shop program, you ask: Can it erase customer data by itself after a set period, and can the invoice be kept outside it?

This way, 11,000 records would become the few dozen whose parcel is on its way at the moment.

## Exercise: Play the stolen shop

On `web`, you set up two users who cannot look into each other's files: `registry` and `shop`. After that, you take the role of the intruder in the shop. In real operation, they would be two machines in two zones.

**Part A: Designing (30 minutes).** Take a shop that you know and fill in the table from section @who-knows-what for it. Then cross out one entry from the "Knows" column in every row. Next to it, write which question replaces it.

**Part B: Building (30 minutes).** Create the users and save the program as `/home/registry/registry.py`:

```console {on="web, Debian 13"}
web# apt install curl openssl python3
web# useradd -m -s /bin/bash registry
web# useradd -m -s /bin/bash shop
web# chmod 700 /home/registry /home/shop
web# su - registry
```

As `registry`, create a certificate authority and three certificates:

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

Enter two customers, one of them underage, and note the identifiers printed. Then create three payments and start the customer registry:

```console {on="web, Debian 13"}
$ python3 registry.py add "Aunt Helga" "Deichweg 3" 1950-04-02
$ python3 registry.py add "Lena" "Hafenstr. 1" 2012-06-01
$ printf 'pay-1,1290\npay-2,100\npay-3,890\n' > paid.csv
$ python3 registry.py
```

In a second window, the shop gets only what it needs:

```console {on="web, Debian 13"}
web# cd /home/registry
web# install -o shop -m 600 ca.pem shop.pem shop.key /home/shop/
web# su - shop
$ ask() { curl -s -w '%{http_code}\n' --cacert ca.pem --cert shop.pem \
    --key shop.key -d "$2" "https://localhost:8445/$1"; }
```

**Part C: Selling (20 minutes).** For `IDENTIFIER`, insert Helga's identifier from the line `shop`, and run the calls one after the other. Before each one, note what you expect:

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

**Part D: Breaking in (30 minutes).** The shop now belongs to you. You are the user `shop` and have everything it has.

1. Search your home directory for "Helga" and "Deichweg". Try to read `/home/registry/registry.db`.
2. Ask 40 times for *different* identifiers. From which request does the registry put on the brakes?
3. Restart the customer registry so that the counters are empty, and then ask eight times for *the same* one.
4. What appears in the window of the customer registry in the meantime?
5. Calculate: How long does an intruder with all identifiers need to ask one question for each of 11,000 customers?

```console {on="web, Debian 13"}
$ for i in $(seq 40); do ask adult "{\"id\":\"probe-$i\"}"; done | grep -E '^[0-9]+$' | uniq -c
$ for i in $(seq 8); do ask adult '{"id":"IDENTIFIER"}'; done
```

**Part E: Forgetting (20 minutes).** As the user `registry`, erase Helga and look in every file for what is left of her:

```console {on="web, Debian 13"}
$ python3 registry.py forget IDENTIFIER
$ grep -a -c Helga registry.db
$ cat invoices.csv
$ cp registry.db copy.db
```

For every remainder, give a reason why it may stay. What if you had made the copy *before* the erasure?

**Part F: A new question (optional, 30 minutes).** In the program, add the question `known`: Has this customer ordered before? It should answer only `true` or `false` and be open only to the shop.

<details>
<summary>Hints</summary>

**Part A:** Typical ones are: date of birth → "adult?", phone number → "send a message to customer 7f3a…", card number → payment number. If you find nothing to cross out in a row, ask about the duration: Does the system *still* have to know it?

**Part C:** In order, the answers are `true`, `false`, `false`, `true`, `false`, `false`. Lena and the invented identifier result in the same answer. The second order fails because `pay-1` has been used up, the third because one euro is not the price. The question `label` ends with `403`: the shop may not ask it.

**Part D:** You have only identifier, item and payment number, and the database reports `Permission denied`. In step 2, the number depends on what you asked before: altogether it is 30 permitted questions, then comes `429`. Questions denied with `403` do not count. In step 3, it is over after five answers. Without the limit per caller, step 2 would have run through without a brake, because each identifier came up only once. In the other window there is `ALARM shop asks too often` for every rejected question. For 11,000 customers, the intruder needs 11,000 / 30 = 367 hours, that is, a good 15 days with a constant alarm. In the end, they know a yes or no for every identifier and not a single name.

**Part E:** In the database, the payment `pay-1` stays without a customer, so that nobody uses it a second time. In `invoices.csv` is the invoice with the name, which must be kept. In the shop, an identifier stays for which there is no longer a person. An older copy would still contain Helga. That is why you need a list of erasures that you work through after every restore, and it contains identifiers and no names.

**Part F:** One solution is three changes: `"known"` in `RIGHTS` for the shop, an entry in `QUESTIONS` and this function:

```python {on="web, Debian 13, Python"}
def known(nr, _):
    row = db.execute("select 1 from sale where nr=?", (nr,)).fetchone()
    return {"ok": bool(row)}
```

</details>

### How to check your solution

- For every kind of data, your table has at least one system that does *not* know it.
- As the user `shop`, a search for name and address finds nothing.
- You can say after how many questions the registry puts on the brakes and who reads the alarm.
- After the erasure, you can give a reason for everything that remains.

Clean up by ending the customer registry with Ctrl+C and deleting both users with `userdel -r`.

## Summary

- A shop usually needs answers and rarely data. Every question gets a name and a permission of its own.
- Only one system behind the shop knows the person who belongs to an order. Every system has random identifiers of its own.
- The customer registry itself checks money, price and single use.
- A hijacked shop may keep asking. Two upper limits and an alarm turn this into small, slow damage.
- Pseudonymous data stays personal data as long as the mapping exists.
- Small shops redirect for payment, offer guest orders and erase addresses after shipping.

### Review questions

1. Why is the hash of an email address not a good identifier?
2. The shop reports: "Payment 991 has arrived, 12.90 euros." What does the customer registry check?
3. Why is an upper limit per customer not enough?
4. A customer demands erasure. The invoice is two years old. What do you erase?
5. Why does the shop get "no" for an unknown identifier and not an error message?

<details>
<summary>Answers</summary>

1. Anybody can compute it for known or guessed addresses and compare. An identifier must be random or depend on a secret key.
2. With the payment service: whether the payment exists and which amount arrived. In its own data: whether the amount matches the price and whether the payment has already been used up.
3. An intruder asks only one question for each customer and stays below the limit everywhere. Only the sum over all of them stands out.
4. The record in the customer registry including the identifiers. The invoice stays in accounting until the end of the eight years and is used for nothing else.
5. Otherwise somebody could find out which identifiers exist.

</details>

### New terms

customer registry, HMAC, PCI DSS. Short explanations are in the glossary (chapter @glossary).

### What comes next

The shop knows little, and you have already taken it over once yourself. Chapter @simulating-attacks shows how to plan such an attempt for a whole network without causing damage.

## Sources {-}

1. Court of Justice of the EU, judgment of September 4, 2025, C-413/23 P, paragraphs 76 to 86, <https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:62023CJ0413>. It was given on Regulation 2018/1725 for the institutions of the EU, which uses the same definition
2. GDPR, Art. 4(5), Art. 22, 25 and 32, <https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32016R0679>
3. OWASP: API Security Top 10 2023, <https://owasp.org/www-project-api-security/>
4. Datenschutzkonferenz: Datenminimierung im Online-Handel, resolution of March 24, 2022, <https://www.datenschutzkonferenz-online.de/media/dskb/20222604_beschluss_datenminimierung_onlinehandel.pdf> (data minimization in online retail, in German)
5. European Data Protection Board: Recommendations 2/2025, <https://www.edpb.europa.eu/our-work-tools/documents/public-consultations/2025/recommendations-22025-legal-basis-requiring_en>; announcement, <https://www.edpb.europa.eu/news/edpb-gives-recommendations-to-make-online-shopping-more-respectful-of-users-privacy-discusses_en>
6. Section 147 AO, <https://www.gesetze-im-internet.de/ao_1977/__147.html>; Section 14b UStG, <https://www.gesetze-im-internet.de/ustg_1980/__14b.html> (tax laws, in German)
7. PCI Security Standards Council: FAQ 1588, <https://www.pcisecuritystandards.org/faqs/1588/>
8. Adyen: SAQ A eligibility, <https://docs.adyen.com/development-resources/pci-dss-compliance-guide/saq-a-eligibility>
9. datenschutzticker.de: Digital Omnibus: EU-Rat legt Standpunkt zu Änderungen der DSGVO und ePrivacy-RL fest, November 2026, <https://www.datenschutzticker.de/2026/11/digital-omnibus-eu-rat-legt-standpunkt-zu-aenderungen-der-dsgvo-und-eprivacy-rl-fest/> (the EU Council's position on changes to the GDPR and the ePrivacy Directive, in German)
