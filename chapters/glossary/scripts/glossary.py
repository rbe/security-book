"""Builds the glossary chapter of every edition from glossary.txt, intro and self-test. Run with: make glossary

Each line of glossary.txt reads:
chapter label|English term|German term|English explanation|German explanation|everyday
The English term may have a second name in brackets: "TLS (Transport Layer Security)".
An explanation may stay empty until the chapter exists in that language. The last field may be left out. It names the languages (en, de or both) in which the term is also an everyday word; tools/book.lua reads it.
With CHECK=1, the script only reports whether the chapter is up to date.
The script stops if the terms do not match the "New terms" lists in the chapters.
"""
import itertools
import os
import re
import sys
from pathlib import Path

SCRIPTS = Path(__file__).resolve().parent
GLOSSARY = SCRIPTS.parent
CHAPTERS = GLOSSARY.parent
# File suffix, word for "chapter", and the list of terms in a chapter. An edition without an intro is not built.
EDITIONS = {
    "en": ("", "Chapter", r"### New terms\n\n(.+?)\. Short"),
    "de": (".de", "Kapitel", r"### Neue Begriffe\n\n(.+?)\. Kurze"),
}
EDITIONS = {language: edition for language, edition in EDITIONS.items() if (SCRIPTS / f"intro{edition[0]}.md").exists()}


def read(path):
    return path.read_text(encoding="utf-8")


def names(english):
    """Split "TLS (Transport Layer Security)" into the term and its second name."""
    return re.fullmatch(r"(.+?)(?: \((.+)\))?", english).groups()


def sort_key(term):
    """Sort umlauts like their base letter."""
    return term.lower().translate(str.maketrans({"ä": "a", "ö": "o", "ü": "u", "ß": "ss"}))


def initial(term):
    return "0–9" if term[0].isdigit() else sort_key(term)[0].upper()


def check_terms(entries, language):
    """Every chapter of this edition lists exactly the terms that glossary.txt has for it."""
    suffix, _, pattern = EDITIONS[language]
    column, explanation = (1, 3) if language == "en" else (2, 4)
    problems = []
    for folder in sorted(CHAPTERS.iterdir()):
        path = folder / "content" / f"{folder.name}{suffix}.md"
        if folder == GLOSSARY or not path.exists():
            continue
        match = re.search(pattern, read(path))
        listed = {term.strip() for term in match[1].split(",")} if match else set()
        known = {names(entry[1])[0] if column == 1 else entry[2] for entry in entries if entry[0] == folder.name}
        problems += [f"{path.name}: not in glossary.txt: {term}" for term in sorted(listed - known)]
        problems += [f"{path.name}: not listed in the chapter: {term}" for term in sorted(known - listed)]
        problems += [f"{path.name}: no explanation in this language in glossary.txt: {entry[1]}"
                     for entry in entries if entry[0] == folder.name and not entry[explanation]]
    return problems


def build(entries, language):
    suffix, word, _ = EDITIONS[language]
    rows = []
    for label, english, german, explanation, translated, *_ in entries:
        term, second = names(english)
        if language == "en":
            others = [second, german if german.lower() not in (term.lower(), (second or "").lower()) else None]
            rows.append((term, "; ".join(filter(None, others)), explanation or translated, label))
        else:
            others = [term if term != german else None, second if second != german else None]
            rows.append((german, ", ".join(filter(None, others)), translated or explanation, label))
    rows.sort(key=lambda row: sort_key(row[0]))
    parts = [read(SCRIPTS / f"intro{suffix}.md")]
    for letter, group in itertools.groupby(rows, key=lambda row: initial(row[0])):
        parts.append(f"### {letter}\n")
        for term, other, explanation, label in group:
            translation = f" ({other})" if other else ""
            parts.append(f"**{term}**{translation}. {explanation} *{word} @{label}*\n")
    parts.append(read(SCRIPTS / f"self-test{suffix}.md"))
    return GLOSSARY / "content" / f"{GLOSSARY.name}{suffix}.md", "\n".join(parts)


entries = [line.split("|") for line in read(SCRIPTS / "glossary.txt").splitlines()]
problems = [f"glossary.txt: needs 5 or 6 fields: {'|'.join(entry)[:60]}" for entry in entries if len(entry) not in (5, 6)]
problems = problems or [problem for language in EDITIONS for problem in check_terms(entries, language)]
labels = {folder.name for folder in CHAPTERS.iterdir()}
problems += [f"glossary.txt: no such chapter: {entry[0]}" for entry in entries if entry[0] not in labels]
if problems:
    sys.exit("\n".join(problems))
for language in EDITIONS:
    path, chapter = build(entries, language)
    if not os.environ.get("CHECK"):
        path.write_text(chapter, encoding="utf-8")
    elif not path.exists() or read(path) != chapter:
        sys.exit(f"Out of date, run make glossary: {path.name}")
if not os.environ.get("CHECK"):
    print(f"{len(entries)} terms written")
