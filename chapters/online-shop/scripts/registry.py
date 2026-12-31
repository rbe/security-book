"""Customer registry: answers questions, never hands out a whole customer."""
import csv, datetime, http.server, json, secrets, sqlite3, ssl, sys, time

RIGHTS = {"shop": {"adult", "order"}, "shipping": {"label"}}
PRICES = {"wine-0815": 1290, "glass-2": 890}   # cents, kept here and not in the shop
PER_CUSTOMER, PER_CALLER = 5, 30               # questions per hour

db = sqlite3.connect("registry.db")
db.executescript("""
pragma secure_delete = on;
create table if not exists customer(
    nr integer primary key autoincrement, name, address, born);
create table if not exists id(value primary key, nr, system);
create table if not exists sale(payment primary key, nr, item, amount, day);""")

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

def find(system, value):
    row = db.execute("select nr from id where system=? and value=?",
                     (system, str(value))).fetchone()
    return row and row[0]

def adult(nr, _):
    row = db.execute("select born from customer where nr=?", (nr,)).fetchone()
    today = datetime.date.today()
    return {"ok": bool(row) and row[0] <= f"{today.year - 18}{today:-%m-%d}"}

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

def label(nr, _):
    row = db.execute("select name, address from customer where nr=?", (nr,)).fetchone()
    return {"to": row}

QUESTIONS = {"adult": adult, "order": order, "label": label}

seen = {}
def too_many(key, limit):
    now = time.time()
    seen[key] = [t for t in seen.get(key, []) if t > now - 3600]
    if len(seen[key]) >= limit:
        return True
    seen[key].append(now)
    return False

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
