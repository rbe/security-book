# Proves: the short examples in Python, the table of the exercise with "testpage.py" and the tables
#   about XSS, CSRF, frames and cookies, all in Chromium.
# Not covered: Firefox (Debian has no driver for it), Safari, DOMPurify and setHTML, XML references,
#   pickle, redirects to internal addresses, Juice Shop.

echo "--- Short examples"
printf '0123456789' > plan.txt
{ echo 'import subprocess, sys'; block 'subprocess.run(f"wc -c {name}", shell=True)'; } > shell.py
is "shell or no shell" "$(block 'wrong:   10 plan.txt' | sed 's/^[a-z]*: *//; s/^ *//')" python3 -u shell.py
block 'Template("Hello " + text).render()' > lines
template() { python3 -c "from jinja2 import Template; text = '{{ 7 * 7 }}'; print($(grep "$1" lines | sed 's/ *#.*//'))"; }
is "input in the template" "$(sed -n 's/.*# wrong: //p' lines)" template wrong
is "input as a value" "$(sed -n 's/.*# right: //p' lines)" template right
{
    echo 'import sqlite3, sys; column = sys.argv[1]; db = sqlite3.connect(":memory:")'
    echo 'db.execute("CREATE TABLE customers (name, city, sales)")'
    echo 'db.executemany("INSERT INTO customers VALUES (?, ?, 0)", [("b", "x"), ("a", "z"), ("c", "y")])'
    echo 'print(db.execute("SELECT name FROM customers ORDER BY ?", (column,)).fetchall())'
    block 'COLUMNS = {' | sed 's/^db.execute(.*)$/print(&.fetchall())/'
} > columns.py
is "ORDER BY ? does not sort, a name from the list does" "[('b',), ('a',), ('c',)]
[('b',), ('c',), ('a',)]" python3 columns.py city
has "another name is refused" 'unknown column' python3 columns.py '1; --'
log() { python3 -c "import logging; logging.warning('login failed: $1', 'guest\n09:14 INFO login succeeded: jonas')" 2>&1 | wc -l; }
is "%s writes two lines" 2 log %s
is "%r writes one" 1 log %r
mkdir -p /srv/plans
path() { { echo 'import sys; from pathlib import Path; name = sys.argv[1]'; block 'target.is_relative_to(folder)'; echo 'print(target)'; } | python3 - "$1"; }
is "a plan in the folder" /srv/plans/floorplan.pdf path floorplan.pdf
has "one folder up" 'outside the folder' path ../secret.txt
has "a whole path" 'outside the folder' path /etc/passwd
target() { { echo 'import sys; from urllib.parse import urlsplit; text = sys.argv[1]'; block 'ALLOWED = {"logos.example.org"}' | grep -v '^requests'; echo 'print("ok")'; } | python3 - "$1"; }
is "an allowed address" ok target https://logos.example.org/logo.png
for address in https://127.1/ https://2130706433/ http://logos.example.org/ https://logos.example.org@10.10.10.10/; do
    has "refused: $address" 'target not allowed' target $address
done
is "other ways to write 127.0.0.1" "127.0.0.1 127.0.0.1" \
    python3 -c 'import socket; print(socket.gethostbyname("127.1"), socket.gethostbyname("2130706433"))'

echo "--- The exercise"
machine web vmbr30 10.10.30.10/16
machine office vmbr30 10.10.10.30/16
block '# testpage.py: small page' | put web /root/testpage.py
block '<title>Prize draw</title>' | put office /srv/stranger/stranger.html
background office python3 -m http.server --directory /srv/stranger 8000
browser() { on office python3 "$TESTS/browser.py" "$1" 2>&1; }
while IFS='|' read -r words expected; do
    case $words in keiner) switches= ;; alle) switches='escape csp httponly samesite post origin' ;; *) switches=$words ;; esac
    on web pkill -f testpage.py
    # shellcheck disable=SC2086
    background web python3 testpage.py $switches
    wait_for 10 on web nc -z 127.0.0.1 3000
    is "protection: $words" "$expected" browser page
done < <(table '| Schutz | 1. Titel | 2. Cookie' | tr -d '*')

echo "--- The tables"
on office openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -subj /CN=example -keyout key.pem -out cert.pem 2>/dev/null
background office python3 "$TESTS/sites.py" cert.pem key.pem \
    "$(block "Content-Security-Policy: default-src 'self'; object-src" | sed 's/^[^:]*: //')"
wait_for 10 on office nc -z 127.0.0.1 443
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
    'cookie of the sister: inhalt session=fremd; session=echt' 'with __Host-: inhalt'; do
    has "$line" "^$line$" cat results
done
is "a cookie without SameSite" "after 0 seconds: ausgeführt
after 125 seconds: gesperrt" browser default
