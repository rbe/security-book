"""Checks the order of the repository: the chapter list, the shape of the chapters, images, sources,
tests and prompts. Run with: make check"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CHAPTERS = ROOT / "chapters"
PROMPTS = ROOT / "prompts" / "chapters"
# What every chapter ends with, in this order. A chapter without new terms leaves out that list.
ENDING = ["## Übung", "## Zusammenfassung", "### Kontrollfragen", "### Neue Begriffe", "### Ausblick", "## Quellen {-}"]
OPTIONAL = "### Neue Begriffe"
# A test is named after the machine it runs on. Everything else in tests/ is a helper that a test uses.
MACHINES = {"debian.sh", "lab.sh", "windows.ps1", "macos.sh"}

problems = []


def read(path):
    return path.read_text(encoding="utf-8")


def compare(what, expected, found):
    for name in sorted(expected - found):
        problems.append(f"{what}: {name} is missing")
    for name in sorted(found - expected):
        problems.append(f"{what}: {name} does not belong there")


def headings(text):
    """All headings outside code blocks."""
    return re.findall(r"^##+ .+", re.sub(r"^```.*?^```", "", text, flags=re.M | re.S), re.M)


def check_shape(label, text):
    if not re.match(r"# .+\n\n\*\*Lernziel:\*\* .+\n\n\*\*Voraussetzungen:\*\* ", text):
        problems.append(f"{label}: must start with title, Lernziel and Voraussetzungen")
    ending = [start for heading in headings(text) for start in ENDING if heading.startswith(start)]
    if ending not in (ENDING, [start for start in ENDING if start != OPTIONAL]):
        problems.append(f"{label}: the ending must be {', '.join(ENDING)}")
    for heading in headings(text):
        if heading.startswith("## Übung"):
            break
        if heading.startswith("## ") and not re.search(r" \{#[a-z][a-z0-9-]*\}$", heading):
            problems.append(f"{label}: a section needs its English label, ## Titel {{#english-label}}: {heading}")


def check_sources(label, text):
    body, _, sources = text.partition("\n## Quellen {-}\n")
    listed = re.findall(r"^(\d+)\. ", sources, re.M)
    if listed != [str(number) for number in range(1, len(listed) + 1)]:
        problems.append(f"{label}: the sources are not numbered in order")
    body = re.sub(r"^```.*?^```|`[^`\n]+`", "", body, flags=re.M | re.S)
    cited = {number for group in re.findall(r"\[(\d+(?:, \d+)*)\]", body) for number in group.split(", ")}
    compare(f"{label}, sources cited in the text", set(listed), cited)


def check_images(label, text):
    compare(f"{label}, images", set(re.findall(r"\]\(\.\./images/([^)]+)\)", text)), {path.name for path in (CHAPTERS / label / "images").glob("*")})


def check_tests(label):
    files = {path.name: read(path) for path in (CHAPTERS / label / "tests").glob("*") if path.is_file()}
    tests = MACHINES & files.keys()
    for name in sorted(files.keys() - MACHINES):
        if not any(name in files[test] for test in tests):
            problems.append(f"{label}: no test uses tests/{name}")
    for name in sorted(tests):
        if not files[name].startswith("# Proves: "):
            problems.append(f"{label}: tests/{name} must start with what it proves")
    section = re.search(r"^## Tests\n(.+?)(?=^## )", read(PROMPTS / f"{label}.md"), re.M | re.S)
    listed = set(re.findall(r"^- `([^`]+)`: ", section[1], re.M)) if section else set()
    compare(f"{label}, tests in prompts/chapters/{label}.md", tests, listed)


def check_prompt(label, text):
    """The prompt has the chapter's learning goal, prerequisites and sources word for word,
    and its outline names the sections of the chapter in the same order."""
    prompt = " ".join(read(PROMPTS / f"{label}.md").split())
    for german, english in (("Lernziel", "Learning goal"), ("Voraussetzungen", "Prerequisites")):
        wanted = re.search(rf"^\*\*{german}:\*\* (.+)", text, re.M)[1]
        if f"**{english}:** {' '.join(wanted.split())}" not in prompt:
            problems.append(f"{label}: **{english}** in prompts/chapters/{label}.md differs from the chapter")
    for source in re.findall(r"^\d+\. (.+)", text.split("## Quellen {-}")[1], re.M):
        if f"- {' '.join(source.split())}" not in prompt:
            problems.append(f"{label}: source missing in prompts/chapters/{label}.md: {source[:60]}")
    sections = [heading[3:].split(" {")[0] for heading in headings(text) if heading.startswith("## ")]
    sections = sections[:next(i for i, title in enumerate(sections) if title.startswith("Übung"))]
    outline = [line for line in re.findall(r"^- (.+)", read(PROMPTS / f"{label}.md"), re.M) if line in sections]
    if outline != sections:
        problems.append(f"{label}: the outline in prompts/chapters/{label}.md differs from the chapter")


lines = [line for line in read(CHAPTERS / "order.txt").splitlines() if line]
labels = [line for line in lines if not line.startswith("# ")]
for name in labels:
    if not re.fullmatch(r"[a-z][a-z0-9-]*", name):
        problems.append(f"order.txt: not a label: {name!r}")
compare("chapters/", set(labels), {path.name for path in CHAPTERS.iterdir() if path.is_dir()})
compare("prompts/chapters/", set(labels) - {"glossary"}, {path.stem for path in PROMPTS.glob("*.md")})

if not problems:
    for name in labels:
        chapter = read(CHAPTERS / name / "content" / f"{name}.md")
        check_images(name, chapter)
        if name != "glossary":
            check_shape(name, chapter)
            check_sources(name, chapter)
            check_prompt(name, chapter)
            check_tests(name)
if problems:
    sys.exit("\n".join(problems))
print(f"{len(labels)} chapters are in order")
