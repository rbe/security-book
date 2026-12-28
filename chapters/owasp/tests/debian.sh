# Proves: the example for injection with SQLite.
# Not covered: ZAP and Juice Shop.

{
    cat <<'END'
import sqlite3
db = sqlite3.connect(":memory:")
db.execute("CREATE TABLE nutzer (name, rolle, passwort)")
db.executemany("INSERT INTO nutzer VALUES (?, ?, ?)", [("jonas", "admin", "a"), ("gast", "gast", "b")])
eingabe, pw = "' OR 1=1 --", ""
END
    block '# falsch: die Eingabe wird Teil des Befehls'
    echo 'print("unsicher:", db.execute(abfrage).fetchall())'
    block '# richtig: die Eingabe bleibt immer Text' | sed 's/^db.execute(\(.*\))$/print("sicher:  ", db.execute(\1).fetchall())/'
} > injection.py
is "the printed results" "$(block 'unsicher: ['; block 'sicher:   []')" python3 injection.py
