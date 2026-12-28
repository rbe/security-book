"""Builds the glossary chapter from glossary.txt, intro.md and self-test.md. Run with: make glossary

Each line of glossary.txt reads: chapter label|German term|English term|explanation.
A fifth field "everyday" marks a term that is also an everyday word; tools/book.lua reads it.
With CHECK=1, the script only reports whether the chapter is up to date.
The script stops if the terms do not match the "Neue Begriffe" lists in the chapters.
"""
import itertools
import os
import re
import sys
from pathlib import Path

SCRIPTS = Path(__file__).resolve().parent
GLOSSARY = SCRIPTS.parent
CHAPTERS = GLOSSARY.parent
OUTPUT = GLOSSARY / "content" / f"{GLOSSARY.name}.md"


def read(path):
    return path.read_text(encoding="utf-8")


def sort_key(term):
    """Sort umlauts like their base letter."""
    return term.lower().translate(str.maketrans({"ä": "a", "ö": "o", "ü": "u", "ß": "ss"}))


def initial(entry):
    term = entry[1]
    return "0–9" if term[0].isdigit() else sort_key(term)[0].upper()


entries = [line.split("|") for line in read(SCRIPTS / "glossary.txt").splitlines()]
listed = {(entry[0], entry[1]) for entry in entries}
expected = set()
for path in sorted(CHAPTERS.glob("*/content/*.md")):
    if path == OUTPUT:
        continue
    match = re.search(r"### Neue Begriffe\n\n(.+?)\. Kurze", read(path))
    if match:
        expected |= {(path.stem, term.strip()) for term in match[1].split(",")}
if listed != expected:
    sys.exit(f"Missing in glossary.txt: {sorted(expected - listed)}\nNot listed in any chapter: {sorted(listed - expected)}")

entries.sort(key=lambda entry: sort_key(entry[1]))
parts = [read(SCRIPTS / "intro.md")]
for letter, group in itertools.groupby(entries, key=initial):
    parts.append(f"### {letter}\n")
    for chapter, german, english, explanation, *_ in group:
        translation = "" if english == german else f" ({english})"
        parts.append(f"**{german}**{translation}. {explanation} *Kapitel @{chapter}*\n")
parts.append(read(SCRIPTS / "self-test.md"))
chapter = "\n".join(parts)
if os.environ.get("CHECK"):
    if read(OUTPUT) != chapter:
        sys.exit("Out of date, run make glossary: the glossary chapter")
    sys.exit()
OUTPUT.write_text(chapter, encoding="utf-8")
print(f"{len(entries)} terms written")
