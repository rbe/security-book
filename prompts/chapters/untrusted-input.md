# Untrusted Input and Cookies

Read Part A and step 3 of `../book.md` first.

- **Learning goal:** After this chapter you can say for every input of a web application where it
  could become a command, which trace that leaves in your logs and what you ask the vendor. You can
  also check the cookies of an application.
- **Prerequisites:** Chapters @lab and @owasp. You do not have to know Python. The few examples are
  short and are explained.

## Opening scene
The small web application from chapter @owasp now has comments, and the boss releases credit notes with
one click. On Monday one is released that she did not click. She was reading comments and had a page with
office chairs open. Two explanations: the comment (XSS) or the other page (CSRF). The chapter returns to
both, and the first check question asks which trace tells them apart.

## Outline and content
- "I never clicked on that"
- Who takes text for a command?
  Every receiver has its own language. Input is more than the form.
  - Validate, encode, sanitize
    Three kinds of protection that people mix up, and separating command and data, which beats them.
- All attacks at a glance
  The map of the chapter and its spine: attack, who is deceived, protection, OWASP category, section.
  - How you notice
    Traces in the logs. A web server does not log what a form sends.
  - What you can do without the source code
    Look at headers and cookies, four more questions to the vendor, a browser profile of its own.
- Receiver by receiver
  Written for administrators, not for developers. For every receiver the same three lines: what
  happens, the trace in the log, the question to the vendor. Little code: only the command line,
  because it concerns the reader's own scripts. Mistakes seen from inside a program are in *Art of
  Coding*, linked once.
  - Databases: SQL and relatives
    Only what goes beyond chapter @owasp: column names, raw SQL in an ORM, NoSQL.
  - Command line
    No shell, a list of arguments, and `--`.
  - Templates
    `{{ 7 * 7 }}` in Jinja2, in one sentence.
  - Files that do something when they are read
    XML with external references, stored objects such as `pickle`.
  - Logs, emails, directories, spreadsheets
    A table. The forged log line is shown, because it hits the evidence.
  - AI models
    Prompt injection is explained here for the first time: no reliable prevention, so limit the
    consequences. Chapter @ai-agents builds on it.
- Cookies: the ID card in the browser
  - The settings
    A table with every attribute, what it does and what happens without it. Leaving out `Domain` is
    stricter. The default without `SameSite` differs between Chromium and Firefox.
  - The name can protect too
    `__Host-` against a sister address.
  - What a good session cookie looks like
    One header line, and what the server must do: random number, new one after login, logout and expiry
    on the server, no rights in the cookie. No local storage.
  - Does this need a banner?
    Section 25 TDDDG.
    A box "Outside Germany", only in the English edition, names the ePrivacy Directive behind it.
- Foreign code in the browser: XSS
  Stored, reflected, DOM-based.
  - It depends on the place
    A table of places in the page: did the code run?
  - When HTML from others is wanted
    DOMPurify, `setHTML()`.
  - The second net: Content Security Policy
    Report-only first. `HttpOnly` and CSP do not replace encoding.
- Foreign pages, your ID card: CSRF
  A table of triggers against `Lax`, `Strict` and an origin check. GET never changes anything, token or
  origin (`Sec-Fetch-Site`, then `Origin`). XSS defeats every protection against CSRF.
  - When the click is real, but the page is not
    Clickjacking and open redirects.
- The server as a messenger: SSRF and paths
  - An address from the user
    Why a block list fails, a list of allowed targets, no redirects, and the firewall as second barrier.
    The three lines again.
  - A file name from the user
    A number instead of a name. The three lines again.
  - Files from strangers
    Uploads, and who scans what: web application firewall, virus scanner, application.
- Exercise: Securing a page piece by piece

## Figures
- `receivers.svg`: An input goes from the application to five receivers: database, command line,
  template, file system and browser. Next to each one is the attack and the matching protection
  Caption: "The same input, five receivers. Each one needs a protection of its own."
- `csrf.svg`: The boss's browser has the application's cookie. A foreign page triggers a request
  to the application, and the browser adds the cookie. The application checks the origin and
  rejects it Caption: "The foreign page never sees the cookie. It is enough that the browser adds
  it. The application recognizes the difference by the origin."
- `ssrf.svg`: An attacker gives the application an internal address. The application requests it.
  A list of allowed targets in the application and the firewall behind it stop the request
  Caption: "The attacker cannot get at the internal service, but the application can. Two
  barriers, one behind the other, take this way from it."

## Exercise
A small page in Python (standard library only, about 70 lines) has a login that only sets a cookie, a
comment field and a button "Approve". It starts without any protection. Each word on the command line
switches one on: `escape`, `csp`, `httponly`, `samesite`, `post`, `origin`. It runs on `web` on port 3000
in place of Juice Shop, so no firewall rule changes. A second page on `office`, port 8000, plays the foreign
site with one form and one link. Open it by its address, because Firefox warns when a form goes from
`localhost` to plain HTTP. The code that is slipped in only changes the title of the page.

The reader writes down a prediction for each protection before testing it. The counter-check is the
button on the page itself.

- Part A: Preparing (20 minutes)
- Part B: Without protection (15 minutes)
- Part C: Protection by protection (40 minutes)
- Part D: Looking at cookies (15 minutes)
- Part E: The second fence (10 minutes)

## Take care
- Explain each attack by its principle. The weight lies on the defense. No payload does more than show a
  text, and none is aimed at Juice Shop.
- Run every example and every row of the tables, in Firefox ESR (the browser of the lab) and in Chromium.
  Say in the text where they differ.
- `Secure` and `Sec-Fetch-Site` do not work over plain HTTP to an address in the lab. Say so.
- Web application firewall and virus scanner get one line each, because chapter @web-proxy covers both.
- Links to *Art of Coding*: `secure-programs` at "Receiver by receiver", `web-application` at XSS
  (rules in `../book.md`).
- The exercise begins with a snapshot of `web` and ends with going back to it.

## Tests
- `debian.sh`: the short examples in Python, the table of the exercise with "testseite.py" and the
  tables about XSS, CSRF, frames and cookies, all in Chromium. Not covered: Firefox (Debian has no
  driver for it), Safari, DOMPurify and setHTML, XML references, pickle, redirects to internal
  addresses, Juice Shop.

## New terms
input validation, output encoding, sanitization, command injection, prompt injection, SameSite,
HttpOnly, Content Security Policy, CSRF, CSRF token, origin, clickjacking, open redirect, SSRF,
path traversal.

## Sources
- OWASP: Input Validation Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Input_Validation_Cheat_Sheet.html>
- OWASP: NoSQL Security Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/NoSQL_Security_Cheat_Sheet.html>. The Injection Prevention Cheat Sheet gives an overview of all kinds, <https://cheatsheetseries.owasp.org/cheatsheets/Injection_Prevention_Cheat_Sheet.html>
- OWASP: OS Command Injection Defense Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/OS_Command_Injection_Defense_Cheat_Sheet.html>
- OWASP Web Security Testing Guide 4.2: Testing for Server-side Template Injection, <https://wstg.owasp.org/v4.2/4-Web_Application_Security_Testing/07-Input_Validation_Testing/18-Testing_for_Server-side_Template_Injection/>
- OWASP: XML External Entity Prevention Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/XML_External_Entity_Prevention_Cheat_Sheet.html>
- OWASP: Deserialization Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Deserialization_Cheat_Sheet.html>
- OWASP: Logging Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html>
- OWASP: LDAP Injection Prevention Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/LDAP_Injection_Prevention_Cheat_Sheet.html>
- OWASP: CSV Injection, <https://community.owasp.org/attacks/CSV_Injection>
- OWASP GenAI Security Project: LLM01:2026 Prompt Injection, <https://genai.owasp.org/llm2026/llm012026-prompt-injection/>
- MDN: Set-Cookie, <https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Set-Cookie>; Secure cookie configuration, <https://developer.mozilla.org/docs/Web/Security/Practical_implementation_guides/Cookies>
- Mozilla: Bug 1617609, Enable sameSite=lax by default, closed as "wontfix", <https://bugzilla.mozilla.org/show_bug.cgi?id=1617609>
- OWASP: Session Management Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html>
- Section 25 TDDDG, <https://www.gesetze-im-internet.de/ttdsg/__25.html> (in German)
- OWASP: Cross Site Scripting Prevention Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Cross_Site_Scripting_Prevention_Cheat_Sheet.html>
- Web platform features: Sanitizer API, <https://web-platform-dx.github.io/web-features-explorer/features/sanitizer/>
- OWASP: Cross-Site Request Forgery Prevention Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Cross-Site_Request_Forgery_Prevention_Cheat_Sheet.html>
- OWASP: Clickjacking Defense Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Clickjacking_Defense_Cheat_Sheet.html>
- OWASP: Unvalidated Redirects and Forwards Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Unvalidated_Redirects_and_Forwards_Cheat_Sheet.html>
- OWASP: Server-Side Request Forgery Prevention Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Server_Side_Request_Forgery_Prevention_Cheat_Sheet.html>
- OWASP: File Upload Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html>

The assignment to the categories follows the lists in OWASP Top 10:2025, <https://top10.owasp.org/2025/>.
