"""Compares the German chapters with the English ones they were translated from.

A German chapter ends with a line that names the English text it follows: the id that Git gives to
the content of that file. If the English chapter changes, the ids differ and the translation is behind.

make status                  list chapters that are not translated yet or are behind
make translated CHAPTER=x    note that the German chapter x now follows the English one
"""
import hashlib
import re
import sys
from pathlib import Path

CHAPTERS = Path(__file__).resolve().parents[1] / "chapters"
STAMP = re.compile(r"\n<!-- translated from ([0-9a-f]{40}) -->\n?\Z")


def paths(label):
    folder = CHAPTERS / label / "content"
    return folder / f"{label}.md", folder / f"{label}.de.md"


def git_id(path):
    """The id of the content in Git, so that "git diff ID path" shows what changed since."""
    data = path.read_bytes()
    return hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()


def state(label):
    """Return "missing", "unmarked", "behind" or "current", and the id the translation follows."""
    english, german = paths(label)
    if not german.exists():
        return "missing", None
    match = STAMP.search(german.read_text(encoding="utf-8"))
    if not match:
        return "unmarked", None
    return ("current" if match[1] == git_id(english) else "behind"), match[1]


def labels():
    lines = (CHAPTERS / "order.txt").read_text(encoding="utf-8").splitlines()
    return [line for line in lines if line and line[0] != "#" and line != "glossary"]


def report():
    """Print every chapter whose translation needs work. Return how many there are."""
    if all(state(label)[0] == "missing" for label in labels()):
        print("There is no German edition right now")
        return len(labels())
    open_work = 0
    for label in labels():
        name, old = state(label)
        if name == "current":
            continue
        open_work += 1
        text = {"missing": "not translated yet",
                "unmarked": f"German text without a mark, run: make translated CHAPTER={label}",
                "behind": f"behind, see: git diff {(old or '')[:12]} chapters/{label}/content/{label}.md"}[name]
        print(f"{label}: {text}")
    print(f"{len(labels()) - open_work} of {len(labels())} chapters are up to date in both languages")
    return open_work


def mark(label):
    english, german = paths(label)
    if not english.exists() or not german.exists():
        sys.exit(f"No German chapter to mark: {label!r}")
    text = STAMP.sub("", german.read_text(encoding="utf-8")).rstrip("\n")
    german.write_text(f"{text}\n\n<!-- translated from {git_id(english)} -->\n", encoding="utf-8")
    print(f"{label}: the German chapter follows the current English one")


if __name__ == "__main__":
    if sys.argv[1:2] == ["mark"]:
        mark(sys.argv[2] if len(sys.argv) > 2 else "")
    else:
        sys.exit(1 if report() and "--strict" in sys.argv else 0)
