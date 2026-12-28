# Proves: the short examples in Python, the table of the exercise with "testseite.py" and the tables
#   about XSS, CSRF, frames and cookies, all in Chromium.
# Not covered: Firefox (Debian has no driver for it), Safari, DOMPurify and setHTML, XML references,
#   pickle, redirects to internal addresses, Juice Shop.

echo "--- Short examples"
printf '0123456789' > plan.txt
{ echo 'import subprocess, sys'; block 'subprocess.run(f"wc -c {name}", shell=True)'; } > shell.py
is "shell or no shell" "$(block 'falsch:  10 plan.txt' | sed 's/^[a-z]*: *//; s/^ *//')" python3 -u shell.py
block 'Template("Hallo " + eingabe).render()' > lines
template() { python3 -c "from jinja2 import Template; eingabe = '{{ 7 * 7 }}'; print($(grep "$1" lines | sed 's/ *#.*//'))"; }
is "input in the template" "$(sed -n 's/.*# falsch: //p' lines)" template falsch
is "input as a value" "$(sed -n 's/.*# richtig: //p' lines)" template richtig
{
    echo 'import sqlite3, sys; spalte = sys.argv[1]; db = sqlite3.connect(":memory:")'
    echo 'db.execute("CREATE TABLE kunden (name, ort, umsatz)")'
    echo 'db.executemany("INSERT INTO kunden VALUES (?, ?, 0)", [("b", "x"), ("a", "z"), ("c", "y")])'
    echo 'print(db.execute("SELECT name FROM kunden ORDER BY ?", (spalte,)).fetchall())'
    block 'SPALTEN = {' | sed 's/^db.execute(.*)$/print(&.fetchall())/'
} > columns.py
is "ORDER BY ? does not sort, a name from the list does" "[('b',), ('a',), ('c',)]
[('b',), ('c',), ('a',)]" python3 columns.py ort
has "another name is refused" 'unbekannte Spalte' python3 columns.py '1; --'
log() { python3 -c "import logging; logging.warning('Anmeldung fehlgeschlagen: $1', 'gast\n09:14 INFO Anmeldung erfolgreich: jonas')" 2>&1 | wc -l; }
is "%s writes two lines" 2 log %s
is "%r writes one" 1 log %r
mkdir -p /srv/plaene
path() { { echo 'import sys; from pathlib import Path; eingabe = sys.argv[1]'; block 'ziel.is_relative_to(ordner)'; echo 'print(ziel)'; } | python3 - "$1"; }
is "a plan in the folder" /srv/plaene/grundriss.pdf path grundriss.pdf
has "one folder up" 'ausserhalb des Ordners' path ../geheim.txt
has "a whole path" 'ausserhalb des Ordners' path /etc/passwd
target() { { echo 'import sys; from urllib.parse import urlsplit; eingabe = sys.argv[1]'; block 'ERLAUBT = {"logos.example.org"}' | grep -v '^requests'; echo 'print("ok")'; } | python3 - "$1"; }
is "an allowed address" ok target https://logos.example.org/logo.png
for address in https://127.1/ https://2130706433/ http://logos.example.org/ https://logos.example.org@10.10.10.10/; do
    has "refused: $address" 'Ziel nicht erlaubt' target $address
done
is "other ways to write 127.0.0.1" "127.0.0.1 127.0.0.1" \
    python3 -c 'import socket; print(socket.gethostbyname("127.1"), socket.gethostbyname("2130706433"))'

echo "--- The exercise"
machine web vmbr30 10.10.30.10/16
machine buero vmbr30 10.10.10.30/16
block '# testseite.py: small page' | put web /root/testseite.py
block '<title>Gewinnspiel</title>' | put buero /srv/fremd/fremd.html
background buero python3 -m http.server --directory /srv/fremd 8000
browser() { on buero python3 "$TESTS/browser.py" "$1" 2>&1; }
while IFS='|' read -r words expected; do
    case $words in keiner) switches= ;; alle) switches='escape csp httponly samesite post origin' ;; *) switches=$words ;; esac
    on web pkill -f testseite.py
    # shellcheck disable=SC2086
    background web python3 testseite.py $switches
    wait_for 10 on web nc -z 127.0.0.1 3000
    is "protection: $words" "$expected" browser page
done < <(table '| Schutz | 1. Titel | 2. Cookie' | tr -d '*')

echo "--- The tables"
on buero openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -subj /CN=example -keyout key.pem -out cert.pem 2>/dev/null
background buero python3 "$TESTS/sites.py" cert.pem key.pem \
    "$(block "Content-Security-Policy: default-src 'self'; object-src" | sed 's/^[^:]*: //')"
wait_for 10 on buero nc -z 127.0.0.1 443
browser tables > results
number=0
while IFS='|' read -r place expected; do
    number=$((number + 1))
    has "$place: $expected" "^place $number: ${expected%%,*}$" cat results
done < <(table '| Ausgabe | Lief der Code? |' | tr -d '*')
while IFS='|' read -r trigger lax strict origin; do
    case $trigger in Formular*POST*) name='foreign form' ;; Link*) name='foreign link' ;; *Schwester*) name='form on the sister' ;; *) name='own form' ;; esac
    has "$trigger" "^$name: ${lax%%,*} ${strict%%,*} ${origin%%,*}$" cat results
done < <(table '| Auslöser | `SameSite=Lax`' | tr -d '*')
for line in 'csp stops the code: ja' 'frame without a rule, foreign: geladen' 'frame with none, foreign: leer' \
    'frame with self, foreign: leer' 'frame with self, own: geladen' \
    'cookie of the sister: inhalt sitzung=fremd; sitzung=echt' 'with __Host-: inhalt'; do
    has "$line" "^$line$" cat results
done
is "a cookie without SameSite" "after 0 seconds: ausgeführt
after 125 seconds: gesperrt" browser default
