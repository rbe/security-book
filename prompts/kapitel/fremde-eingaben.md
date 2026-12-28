# Fremde Eingaben und Cookies

Read Part A and step 3 of `../buch.md` first.

- **Learning goal:** Nach diesem Kapitel kannst du zu jeder Eingabe einer Webanwendung sagen, wo sie zum
  Befehl werden könnte und welcher Schutz dorthin gehört. Außerdem kannst du die Cookies einer Anwendung
  prüfen.
- **Prerequisites:** Kapitel @labor und @owasp. Python musst du nicht können, die Beispiele sind kurz
  und werden erklärt.

## Opening scene
The small web application from chapter @owasp now has comments, and the boss releases credit notes with
one click. On Monday one is released that she did not click. She was reading comments and had a page with
office chairs open. Two explanations: the comment (XSS) or the other page (CSRF). The chapter returns to
both, and the first check question asks which trace tells them apart.

## Outline and content
- „Ich habe da nicht draufgeklickt“
- Wer hält Text für einen Befehl?
  Every receiver has its own language. Input is more than the form.
  - Prüfen, umwandeln, bereinigen
    Three kinds of protection that people mix up, and separating command and data, which beats them.
- Injection hat viele Sprachen
  Every kind by its principle, with a harmless example ("Hallo von fremd") and its defence.
  - Datenbanken: SQL und Verwandte
    Only what goes beyond chapter @owasp: column names, raw SQL in an ORM, NoSQL.
  - Kommandozeile
    No shell, a list of arguments, and `--`.
  - Vorlagen
    `{{ 7 * 7 }}` in Jinja2.
  - Dateien, die beim Lesen etwas tun
    XML with external references, stored objects such as `pickle`.
  - Protokolle, Mails, Verzeichnisse, Tabellen
    A table. The forged log line is shown, because it hits the evidence.
  - KI-Modelle
    Prompt injection: no reliable prevention, so limit the consequences.
- Cookies: der Ausweis im Browser
  - Die Einstellungen
    A table with every attribute, what it does and what happens without it. Leaving out `Domain` is
    stricter. The default without `SameSite` differs between Chromium and Firefox.
  - Der Name kann auch schützen
    `__Host-` against a sister address.
  - So sieht ein gutes Sitzungs-Cookie aus
    One header line, and what the server must do: random number, new one after login, logout and expiry
    on the server, no rights in the cookie. No local storage.
  - Braucht das ein Banner?
    § 25 TDDDG.
- Fremder Code im Browser: XSS
  Stored, reflected, DOM-based.
  - Auf die Stelle kommt es an
    A table of places in the page: did the code run?
  - Wenn fremdes HTML erwünscht ist
    DOMPurify, `setHTML()`.
  - Das zweite Netz: Content Security Policy
    Report-only first. `HttpOnly` and CSP do not replace encoding.
- Fremde Seiten, eigener Ausweis: CSRF
  A table of triggers against `Lax`, `Strict` and an origin check. GET never changes anything, token or
  origin (`Sec-Fetch-Site`, then `Origin`). XSS defeats every protection against CSRF.
  - Wenn der Klick echt ist, aber nicht die Seite
    Clickjacking and open redirects.
- Der Server als Bote: SSRF und Pfade
  - Eine Adresse vom Benutzer
    Why a block list fails, a list of allowed targets, no redirects, and the firewall as second barrier.
  - Ein Dateiname vom Benutzer
  - Dateien von Fremden
    Uploads, and who scans what: web application firewall, virus scanner, application.
- Alle Angriffe auf einen Blick
  Attack, who is deceived, protection, OWASP category.
  - Woran du es merkst
  - Was du ohne Quelltext tun kannst
    Look at headers and cookies, four more questions to the vendor, a browser profile of its own.
- Übung: Eine Seite Stück für Stück absichern

## Figures
- `empfaenger.svg`: Eine Eingabe, fünf Empfänger (Datenbank, Kommandozeile, Vorlage, Dateisystem,
  Browser), jeder mit Angriff und Schutz.
- `csrf.svg`: Fremde und eigene Seite lösen im Browser der Chefin eine Anfrage aus, das Cookie reist
  mit, die Anwendung entscheidet nach der Herkunft.
- `ssrf.svg`: Der Angreifer nennt der Anwendung eine interne Adresse. Die Liste erlaubter Ziele und pf
  halten die Anfrage auf.

## Exercise
A small page in Python (standard library only, about 70 lines) has a login that only sets a cookie, a
comment field and a button "Freigeben". It starts without any protection. Each word on the command line
switches one on: `escape`, `csp`, `httponly`, `samesite`, `post`, `origin`. It runs on `web` on port 3000
in place of Juice Shop, so no firewall rule changes. A second page on `buero`, port 8000, plays the foreign
site with one form and one link. Open it by its address, because Firefox warns when a form goes from
`localhost` to plain HTTP. The code that is slipped in only changes the title of the page.

The reader writes down a prediction for each protection before testing it. The counter-check is the
button on the page itself.

- Teil A: Vorbereiten (20 Minuten)
- Teil B: Ohne Schutz (15 Minuten)
- Teil C: Schutz für Schutz (40 Minuten)
- Teil D: Cookies ansehen (15 Minuten)
- Teil E: Der zweite Zaun (10 Minuten)

## Take care
- Explain each attack by its principle. The weight lies on the defence. No payload does more than show a
  text, and none is aimed at Juice Shop.
- Run every example and every row of the tables, in Firefox ESR (the browser of the lab) and in Chromium.
  Say in the text where they differ.
- `Secure` and `Sec-Fetch-Site` do not work over plain HTTP to an address in the lab. Say so.
- Web application firewall and virus scanner get one line each, because the roadmap plans a chapter on
  the web proxy.

## Tests
- `debian.sh`: the short examples in Python, the table of the exercise with "testseite.py" and the
  tables about XSS, CSRF, frames and cookies, all in Chromium. Not covered: Firefox (Debian has no
  driver for it), Safari, DOMPurify and setHTML, XML references, pickle, redirects to internal
  addresses, Juice Shop.

## New terms
Eingabeprüfung (input validation), Ausgabeumwandlung (output encoding), Bereinigung (sanitization),
Befehlsinjektion (command injection), Prompt Injection, SameSite, HttpOnly, Content Security Policy (CSP),
CSRF (cross-site request forgery, XSRF), CSRF-Token (CSRF token), Herkunft (origin), Clickjacking, Offene
Weiterleitung (open redirect), SSRF (server-side request forgery), Pfadausbruch (path traversal).

## Sources
- OWASP: Input Validation Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Input_Validation_Cheat_Sheet.html>
- OWASP: NoSQL Security Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/NoSQL_Security_Cheat_Sheet.html>. Einen Überblick über alle Arten gibt das Injection Prevention Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Injection_Prevention_Cheat_Sheet.html>
- OWASP: OS Command Injection Defense Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/OS_Command_Injection_Defense_Cheat_Sheet.html>
- OWASP Web Security Testing Guide 4.2: Testing for Server-side Template Injection, <https://wstg.owasp.org/v4.2/4-Web_Application_Security_Testing/07-Input_Validation_Testing/18-Testing_for_Server-side_Template_Injection/>
- OWASP: XML External Entity Prevention Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/XML_External_Entity_Prevention_Cheat_Sheet.html>
- OWASP: Deserialization Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Deserialization_Cheat_Sheet.html>
- OWASP: Logging Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html>
- OWASP: LDAP Injection Prevention Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/LDAP_Injection_Prevention_Cheat_Sheet.html>
- OWASP: CSV Injection, <https://community.owasp.org/attacks/CSV_Injection>
- OWASP GenAI Security Project: LLM01:2026 Prompt Injection, <https://genai.owasp.org/llm2026/llm012026-prompt-injection/>
- MDN: Set-Cookie, <https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Set-Cookie>; Secure cookie configuration, <https://developer.mozilla.org/docs/Web/Security/Practical_implementation_guides/Cookies>
- Mozilla: Bug 1617609, Enable sameSite=lax by default, geschlossen mit „wontfix“, <https://bugzilla.mozilla.org/show_bug.cgi?id=1617609>
- OWASP: Session Management Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html>
- § 25 TDDDG, <https://www.gesetze-im-internet.de/ttdsg/__25.html>
- OWASP: Cross Site Scripting Prevention Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Cross_Site_Scripting_Prevention_Cheat_Sheet.html>
- Web platform features: Sanitizer API, <https://web-platform-dx.github.io/web-features-explorer/features/sanitizer/>
- OWASP: Cross-Site Request Forgery Prevention Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Cross-Site_Request_Forgery_Prevention_Cheat_Sheet.html>
- OWASP: Clickjacking Defense Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Clickjacking_Defense_Cheat_Sheet.html>
- OWASP: Unvalidated Redirects and Forwards Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Unvalidated_Redirects_and_Forwards_Cheat_Sheet.html>
- OWASP: Server-Side Request Forgery Prevention Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/Server_Side_Request_Forgery_Prevention_Cheat_Sheet.html>
- OWASP: File Upload Cheat Sheet, <https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html>
- OWASP Top 10:2025, <https://top10.owasp.org/2025/>
