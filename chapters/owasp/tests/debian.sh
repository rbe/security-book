# Proves: the examples for injection and for the voucher with SQLite.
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

block 'def two_clicks' > voucher.py
python3 voucher.py > clicks
sed 's/^/      /' clicks
has "two steps: the voucher counts twice" '^wrong: redeemed twice in [1-9][0-9]* of 200 runs$' cat clicks
has "one step: never" '^right: redeemed twice in 0 of 200 runs$' cat clicks
