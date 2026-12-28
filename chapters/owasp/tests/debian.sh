# Proves: the example for injection with SQLite.
# Not covered: ZAP and Juice Shop.

{
    cat <<'END'
import sqlite3
db = sqlite3.connect(":memory:")
db.execute("CREATE TABLE users (name, role, password)")
db.executemany("INSERT INTO users VALUES (?, ?, ?)", [("jonas", "admin", "a"), ("guest", "guest", "b")])
input_name, pw = "' OR 1=1 --", ""
END
    block '# wrong: the input becomes part of the command'
    echo 'print("unsafe:", db.execute(query).fetchall())'
    block '# right: the input always stays text' | sed 's/^db.execute(\(.*\))$/print("safe:   ", db.execute(\1).fetchall())/'
} > injection.py
is "the printed results" "$(block 'unsafe: ['; block 'safe:    []')" python3 injection.py
