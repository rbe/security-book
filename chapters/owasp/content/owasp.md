# Web Applications and OWASP

**Learning goal:** After this chapter you can assign the weaknesses of a web application to the ten OWASP risks and name a countermeasure for each risk.

**Prerequisites:** Chapters @lab, @cryptography, @traffic-analysis and @monitoring. You practice only on the deliberately vulnerable application Juice Shop in the lab.

> **Tested with:** The descriptions of the ten risks are our own summaries. The examples for injection and for the voucher were run with Python and SQLite.

## A number in the address bar

The planning office gets a small web application from a service provider. Clients sign in and download their invoice. In the address bar, a client sees `.../invoice?nr=1041`. Out of curiosity, she replaces the 1041 with 1040 and has another client's invoice in front of her.

The server was up to date. The firewall was set up correctly. The connection was encrypted, the certificate valid, the vulnerability scan without findings. Everything you have learned in this book so far was of no use here. The application did exactly what it had been told to do. Only one question was missing: *Is this person allowed to do that?*

Web applications are open on purpose, because port 443 is there for everybody. So they have to protect themselves. You need no programming experience to understand this chapter. But a few short examples show how small the difference between secure and insecure often is in the code.

## What OWASP is

The **OWASP** (Open Worldwide Application Security Project) is a non-profit organization that has been concerned with the security of applications for more than twenty years. Its results are freely available. You should know four of them:

| Document | Answers | For whom |
|---|---|---|
| **Top 10** | Which risks are the most important? | Everybody, to get started |
| **Cheat Sheet Series** [6] | How is it done right? | Development |
| **Web Security Testing Guide** (WSTG) | How is it tested? | Testing and operation |
| **ASVS** | Which requirements can I set? | Clients, purchasing, auditing |

The Top 10 is not a checklist. It groups risks so that people can talk about them. The current edition is from 2025 [1]. If you find a list elsewhere with "Server-Side Request Forgery" in tenth place, that is the 2021 edition.

## The path of a request

![A web request from the browser through web proxy and application to the database, with the ten risks](../images/request-path.svg)

*Figure: Where each of the ten risks arises on the path of a request.*

One insight helps with all ten points: **Everything that comes from the browser can be made up.** Not only form fields, but also addresses, hidden fields, cookies and file names. A check in the browser is convenience. Security comes only from the check on the server.

## The ten risks

### A01: Broken Access Control

**What it is:** The application does not check, or does not check everywhere, whether somebody is *allowed* to do something. The case above belongs here. Other forms: an administration page is only hidden, but not blocked. A user changes their own role in a form. OWASP also counts forged requests here (CSRF and SSRF, chapter @untrusted-input).

**How to recognize it:** Sign in with two accounts and try to open the data of one with the other.

**What helps:** Deny by default. Implement **access control** in *one* place on the server and use it everywhere. For every record, check whom it belongs to. Record denied accesses. The same question comes up between programs (section @which-service-may-call-which).

```python {on="Python"}
# wrong: everybody who is logged in gets every invoice
invoice = load_invoice(nr)

# right: only their own, otherwise "not found"
invoice = load_invoice(nr, customer=session.customer)
```

You know the principle: it is default deny from chapter @planning-firewalls, just one layer higher.

### A02: Security Misconfiguration

**What it is:** Default passwords, test functions left on, error messages that show the inner workings, open administration interfaces, rights in the cloud that are too broad. A **security misconfiguration** is not in the program, but in how it was set up.

**How to recognize it:** Open a page that does not exist. Does the error message reveal paths, versions or database queries?

**What helps:** Chapter @hardening-servers. Plus a hardened template that is the same for testing and production.

### A03: Software Supply Chain Failures

**What it is:** Today, an application consists mostly of other people's building blocks. This **software supply chain** includes libraries, container images, development tools and the way updates take. An outdated or infiltrated building block makes the whole application vulnerable.

**How to recognize it:** Ask the vendor for a list of the components used, the **SBOM** (software bill of materials). If they cannot supply it, they do not know themselves.

**What helps:** Automatically check components for known holes, pin versions, obtain them only from trustworthy sources, remove what is unused.

### A04: Cryptographic Failures

**What it is:** Data is transmitted unencrypted, passwords are stored with fast hashes, keys are in the source code.

**How to recognize it:** Check with `nmap --script ssl-enum-ciphers` which methods the server allows. Search the source code for `password=` and `BEGIN PRIVATE KEY`.

**What helps:** Chapter @cryptography. TLS everywhere, passwords with Argon2id, keys in a store made for the purpose.

### A05: Injection

**What it is:** An input is not treated as text, but as part of a command (figure @injection). **Injection** affects database queries and command lines, but HTML pages too. An example with a login:

```python {on="Python"}
# wrong: the input becomes part of the command
query = f"SELECT name, role FROM users WHERE name = '{input_name}' AND password = '{pw}'"
```

If somebody enters `' OR 1=1 --` as the name, the query reads: "The name is empty *or* 1 equals 1", and everything after that counts as a comment. Our experiment with a test database returned all users without a valid password:

```text {on="Python, SQLite"}
unsafe: [('jonas', 'admin'), ('guest', 'guest')]
```

The solution is simple and has been known for decades. Command and data are handed over separately:

```python {on="Python"}
# right: the input always stays text
query = "SELECT name, role FROM users WHERE name = ? AND password = ?"
db.execute(query, (input_name, pw))
```

Now the same input returns:

```text {on="Python, SQLite"}
safe:    []
```

The same input, no match. (That passwords are compared in plain text here would be a case for A04 in its own right.)

**Cross-site scripting** (XSS) belongs to this group too. Somebody injects program code into a page, and it then runs in the browser of *other* visitors, for example through a comment field. On output, `<script>` must become harmless text. Good web frameworks do this by themselves, as long as nobody forbids them to.

**How to recognize it:** Enter a single apostrophe into every field. A database error message is a clear sign.

**What helps:** Queries with placeholders (prepared statements), automatic conversion on output (output encoding), strict validation of inputs and a database login with minimal rights. Chapter @untrusted-input goes through the other kinds of injection one by one. How a program of your own talks to a database from the start is shown in the chapter ["Databases: data that stays"](https://github.com/rbe/software-development-book/blob/main/chapters/databases/content/databases.md) of *Art of Coding*, our book on software development.

### A06: Insecure Design

**What it is:** The mistake is already in the plan. An **insecure design** cannot be saved, not even by flawless programming. Example: resetting the password asks for the place of birth as the answer. Half of Facebook knows that.

**How to recognize it:** For every function, ask a question as in exercise @exercise-your-rule-matrix, Part D: *How would I abuse this?* A thousand orders, negative quantities, two clicks at the same time?

**What helps:** A threat model *before* development (chapter @risks). For every requirement, also write one that says what must *not* be possible.

**Two clicks at the same time** are such a case. A voucher may be redeemed once. The application first asks whether it is unused, and then marks it as used. Every step is right, and yet there is a race condition (section [Faster than the check](#faster-than-the-check)): if two clicks arrive together, both can ask before one of them has marked it.

```sql {on="SQLite"}
-- wrong: two steps, and a second click fits in between
SELECT used FROM vouchers;
UPDATE vouchers SET used = 1;

-- right: one step that checks and acts
UPDATE vouchers SET used = 1 WHERE used = 0;
```

With the second version, the database does both in one step. The application then only looks at how many rows were changed: with 1, the voucher counts, with 0, somebody was faster. In our trial, two clicks met 200 times:

```text {on="Python, SQLite"}
wrong: redeemed twice in 191 of 200 runs
right: redeemed twice in 0 of 200 runs
```

The same holds for the last seat, the credit of an account and a link that may be used once. ["Concurrency: several things at once"](https://github.com/rbe/software-development-book/blob/main/chapters/concurrency/content/concurrency.md) in *Art of Coding* goes further into this.

### A07: Authentication Failures

**What it is:** Any number of failed attempts, weak passwords, a **session** that lives on after signing out. The session is the state "this person is signed in", usually recognizable by a cookie. Whoever steals it needs no password.

**How to recognize it:** Copy the session cookie, sign out and use it again. Does it still work?

**What helps:** A second factor, a central login instead of your own, a brake on failed attempts, ending sessions on the server. The secure settings for cookies are in chapter @untrusted-input.

### A08: Software or Data Integrity Failures

**What it is:** The application trusts data or parts of programs without checking where they come from: an update without a signature, a cookie that says `role=guest` and that nobody protects against changes.

**What helps:** Check signatures (chapter @cryptography), and entrust nothing to the browser that decides about rights.

### A09: Security Logging and Alerting Failures

**What it is:** The break-in happens, and nobody notices. You know the consequences from chapter @university-network.

**How to recognize it:** Get your login wrong ten times. Is that written down anywhere? Has anybody been told?

**What helps:** Chapter @monitoring. Record what has to do with login and rights, without writing down passwords and other secrets along with it.

### A10: Mishandling of Exceptional Conditions

**What it is:** New in the 2025 edition. Something unexpected happens, and the application reacts wrongly: it crashes, reveals details or, when in doubt, lets things *through*. Example: the service that checks rights does not answer, and the application treats this like a yes.

```python {on="Python"}
try:
    allowed = check_right(person, record)
except TimeoutError:
    allowed = False      # if in doubt no, and write it down
    log.warning("rights check cannot be reached")
```

**What helps:** Handle errors where they occur. When in doubt, deny. Fully undo operations that are half finished. A brief message to the outside, a detailed one to the inside.

### All ten at a glance

| No. | Risk | Key question | More about it |
|---|---|---|---|
| A01 | Broken Access Control | Is this person allowed to do that? | Chapter @planning-firewalls, default deny |
| A02 | Security Misconfiguration | Is it set up correctly? | Chapter @hardening-servers |
| A03 | Software Supply Chain Failures | What is it made of? | Chapter @vulnerabilities |
| A04 | Cryptographic Failures | Is it encrypted correctly? | Chapter @cryptography |
| A05 | Injection | Does input become a command? | this chapter and @untrusted-input |
| A06 | Insecure Design | Was the plan already wrong? | Chapter @risks |
| A07 | Authentication Failures | Is it really this person? | Chapters @cryptography and @central-login |
| A08 | Software or Data Integrity Failures | Is it unchanged? | Chapter @cryptography |
| A09 | Security Logging and Alerting Failures | Does anybody notice? | Chapter @monitoring |
| A10 | Mishandling of Exceptional Conditions | What happens when something fails? | this chapter |

## Testing with ZAP

**ZAP** (Zed Attack Proxy) is a free program for testing web applications. You will often still find it under the name "OWASP ZAP". It has not been part of OWASP since 2023 [2].

ZAP has two ways of working, and the difference is important:

- **Passively,** it looks at what the application delivers and reports what is unusual, such as missing protective settings. It changes nothing.
- **Actively,** it sends thousands of manipulated requests. This creates entries, emails and orders, and data can be destroyed. You test actively *only* in the lab or on a test system with explicit permission.

To start with, the passive baseline scan is enough. The image has been in the template since section @building-the-lab, so `admin` has it too. Check it as the same normal user who fetched it there:

```console {on="admin, Debian 13, Podman"}
$ podman images
```

If `zaproxy` is missing in the list, your lab is older than the template of today. Then load the image on a fresh clone on `vmbr0` with `podman pull ghcr.io/zaproxy/zaproxy:stable` and save it with `podman save -o zap.tar ghcr.io/zaproxy/zaproxy:stable`. Copy the file to `admin` and read it in with `podman load -i zap.tar`. Then start the scan:

```console {on="admin, Debian 13, Podman"}
$ mkdir -m 777 report
$ podman run --rm -v ./report:/zap/wrk/:rw ghcr.io/zaproxy/zaproxy:stable \
    zap-baseline.py -t http://10.10.30.10:3000 -r report.html
```

The baseline scan follows all links for about a minute and writes a report [3]. In our run against Juice Shop, 59 checks had no findings and three gave a warning, among them a missing *Content Security Policy*. With this setting, a website tells the browser where it may load program code from. If the command ends with the return value 2, nothing is broken: there were warnings.

### What a scanner does not find

Automatic tools recognize missing settings and some injections. They do not notice that client A sees client B's invoice, because for that they would have to know which invoice belongs to whom. The most important risk of all, A01, you find only by thinking. OWASP's Testing Guide [4] leads you through such checks step by step.

## If you do not write the program yourself

Most readers buy applications or have them built. Even then you have influence, namely *before* you sign.

OWASP's **ASVS** (Application Security Verification Standard) is made for this. It lists verifiable requirements in three levels. Instead of "The application must be secure", you can write into the contract: "The application meets ASVS 5.0.0, level 1. The proof is presented before acceptance" [5].

Six questions for every vendor:

1. How do you check that customers see only their own data?
2. Which components from others does the application consist of, and how do you learn of holes in them?
3. How quickly do you deliver security updates, and until when?
4. Can our central login with a second factor be connected?
5. What is recorded, and how do we get at it?
6. Whom do we report a vulnerability to?

Whoever answers question 1 with "The login does that" has not understood it.

### Having it tested: the IS web check

For web applications, the BSI describes a leaner test of its own, the **IS web check** (IS stands for information security) [7]. It runs over the internet, mostly automatically, and the findings are confirmed by hand. Among other things, it tests inputs and outputs, sessions, access control, encryption, error handling and uploaded files. You will recognize the Top 10 in it.

It does not include the hardening of the servers behind the application. That belongs in an IS penetration test, which section @the-written-permission describes. For a complete picture, the BSI recommends both. Before the test, you provide:

- the address of the application and test accounts, best two for each role, so that A01 can be tested,
- a description of the components and versions,
- a contact person for the entire duration,
- the consent of the hosting provider.

Repeat the test after larger changes, at the latest every three years.

If the application runs at a cloud provider, you cannot test their computing center yourself. Then you read their auditor's report according to the BSI's C5, as described in section @buying-in-and-moving-out-again. Accounts, rights and settings remain your job, and that is where A01 and A02 happen.

> **Outside Germany:** The IS web check is a German format, but every serious testing company offers something like it. Ask for a test based on the OWASP Web Security Testing Guide or for a proof of ASVS level 1. Both are understood everywhere. Instead of a C5 report, a cloud provider usually shows a SOC 2 report.

### Protection in front of it: the web proxy

If you cannot change the application, a web proxy in front of it helps. It can put a login and a second factor in front, limit the number of requests and show administration pages only to internal addresses. A **web application firewall** (WAF) additionally recognizes typical attack patterns. It is a safety net, not a repair. It would not have noticed the case of the client with the invoice, because the request looked completely normal. Chapter @web-proxy builds all of this and measures it.

## Exercise: Juice Shop

Juice Shop is a deliberately vulnerable web shop by OWASP with more than a hundred challenges. The application itself recognizes when you have solved one. You use the browser on `office`, the workplace in the lab's LAN (setup in section @building-the-lab).

> What you do here can be a criminal offense against somebody else's website without permission (chapter @permission). Check the address before you begin: `http://10.10.30.10:3000`.

Before you begin, take a snapshot of `web`, because you will fill the shop with accounts and test data. On the Proxmox host:

```console {on="Proxmox VE"}
# qm snapshot 231 before-owasp
```

**Part A: Getting to know it (20 minutes).** Create two accounts and use the shop like a customer. Note which data belongs to a person.

**Part B: Testing by yourself (60 minutes).** Without tools, look for one example each of A01, A02 and A05. For each one, write down: What did you enter, what happened, which risk is it, what would be the countermeasure?

**Part C: Having it tested (30 minutes).** Run the baseline scan with ZAP. Assign two findings to a category. Which of your own findings did ZAP *not* discover?

**Part D: Looking for traces (30 minutes).** Which of your attempts show up in logs? Look on `web` with `podman logs juice`, and also at Suricata and on `loghost`. What would the application have to record in addition?

**Part E: Checking a vendor (20 minutes).** Ask the six questions from section @if-you-do-not-write-the-program-yourself about an application that you really use. Look for the answers in the documentation and the contract.

**Part F: One voucher, two clicks (15 minutes).** On `admin`, save this program as `voucher.py`. It lets two clicks arrive at the same moment, 200 times for each version. The three pieces belong in the same file:

```python {on="admin, Debian 13, Python, SQLite" file="voucher.py"}
import sqlite3
import threading


def wrong(db):
    used, = db.execute("SELECT used FROM vouchers").fetchone()
    if used:
        return False
    db.execute("UPDATE vouchers SET used = 1")
    return True


def right(db):
    return db.execute("UPDATE vouchers SET used = 1 WHERE used = 0").rowcount == 1
```

`wrong` asks first and writes afterwards. `right` does both in one command. The next function creates a fresh voucher and prepares a click. The barrier makes both clicks wait for each other:

```python {on="admin, Debian 13, Python, SQLite" file="voucher.py"}
def two_clicks(redeem):
    db = sqlite3.connect("shop.db", isolation_level=None)
    db.execute("DROP TABLE IF EXISTS vouchers")
    db.execute("CREATE TABLE vouchers (used INTEGER)")
    db.execute("INSERT INTO vouchers VALUES (0)")
    db.close()
    accepted, start = [], threading.Barrier(2)

    def click():
        db = sqlite3.connect("shop.db", isolation_level=None)
        start.wait()
        if redeem(db):
            accepted.append("yes")
        db.close()
```

Now two threads click, and the program counts how often both were accepted:

```python {on="admin, Debian 13, Python, SQLite" file="voucher.py"}
    clicks = [threading.Thread(target=click) for _ in range(2)]
    for thread in clicks:
        thread.start()
    for thread in clicks:
        thread.join()
    return len(accepted)


for redeem in (wrong, right):
    twice = sum(two_clicks(redeem) == 2 for _ in range(200))
    print(f"{redeem.__name__}: redeemed twice in {twice} of 200 runs")
```

Start it with `python3 voucher.py`. Write down beforehand which number you expect for each version. Then think of an application you use: what may happen only once there, and how would you ask the vendor about it?

<details>
<summary>Hints</summary>

**Part B:** For A01: In the browser's developer tools (in Firefox key F12, section "Network"), look at the request that the shop sends when you open the basket, and watch for numbers in it. For A02: Open addresses that do not exist, and look for directories that show more than intended. For A05: Begin at the login form with a single apostrophe and read the error message. The official companion guide to Juice Shop contains graded hints and solutions.

**Part C:** Typically, ZAP reports missing protective settings (A02), but not somebody else's basket.

**Part D:** For Suricata with our lab rules, these accesses are invisible, because they are ordinary web requests. Only the application itself knows that person A has just requested B's basket. This is exactly what A09 is about.

**Part F:** The first number depends on the computer and changes with every run. It can also be small. The second one must be 0 every time. A useful question to the vendor: "What happens if two people redeem the same voucher in the same second, and how did you test it?"

</details>

### How to check your solution

- Three findings of your own are described, assigned and given a countermeasure.
- At least one finding did not come from the scanner.
- `voucher.py` reports 0 for `right`. The counter-check is `wrong`: if it reports 0 too, the clicks never met, and the test has proved nothing.
- `web` has been rolled back to the snapshot from before the exercise, with `qm rollback 231 before-owasp`.

## Summary

- Web applications are open and have to protect themselves.
- Everything that comes from the browser can be made up. The check happens on the server.
- The OWASP Top 10:2025 put the most important risks in order. In first place is the question: Is this person allowed to do that?
- Injection disappears when command and data are handed over separately.
- What may happen only once is checked and carried out in one step.
- When something fails, access is denied, not granted.
- Scanners find settings, not errors in reasoning.
- Whoever buys sets requirements with the ASVS before signing.

### Review questions

1. A "Delete" button is not shown to normal users. Does that protect the function?
2. The vendor says: "We use HTTPS, so the application is secure." Which of the ten risks does this concern?
3. Why would a web application firewall not have helped in the case from section @a-number-in-the-address-bar?
4. When an error occurs, an application shows the complete database query. Which categories does this touch?

<details>
<summary>Answers</summary>

1. No. The request behind it can be sent without the button too. The server must check the right.
2. Only a part of A04. The other nine are not affected by it.
3. The request for invoice 1040 has the same form as the one for 1041. Only the application knows which one belongs to whom.
4. A02, because a setting meant for development is active in production, and A10, because the error is handled badly. The message also helps with A05.

</details>

### New terms

OWASP, access control, injection, cross-site scripting, security misconfiguration, software supply chain, SBOM, insecure design, session, web application firewall, ASVS, IS web check. Short explanations are in the glossary (chapter @glossary).

### What comes next

The ten risks are the map. Chapter @untrusted-input goes to the place where most attacks on web applications begin: text, links and files that come from outside. It is also about the cookie that a login depends on.

## Sources {-}

1. OWASP Top 10:2025, <https://top10.owasp.org/2025/>
2. ZAP: ZAP is no longer an OWASP project, <https://www.zaproxy.org/docs/nowaspzap/>
3. ZAP Baseline Scan, <https://www.zaproxy.org/docs/docker/baseline-scan/>
4. OWASP Web Security Testing Guide, version 4.2, <https://wstg.owasp.org/v4.2/>
5. OWASP Application Security Verification Standard 5.0.0, <https://github.com/OWASP/ASVS>
6. OWASP Cheat Sheet Series, <https://cheatsheetseries.owasp.org>
7. BSI: Ein Praxis-Leitfaden für den IS-Webcheck, version 1.6, January 31, 2020, <https://epflicht.ulb.uni-bonn.de/download/pdf/594006> (a practical guide to the IS web check, in German)
