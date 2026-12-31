"""Checks the order of the repository: the chapter list, contents and plan, the shape of the chapters, images, sources, tests, prompts, and that the German chapters match the English ones. Run with: make check"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CHAPTERS = ROOT / "chapters"
PROMPTS = ROOT / "prompts" / "chapters"
# How a chapter starts, and what it ends with, in this order. A chapter without new terms leaves out that list.
START = {"en": ("Learning goal", "Prerequisites"), "de": ("Lernziel", "Voraussetzungen")}
ENDING = {"en": ["## Exercise", "## Summary", "### Review questions", "### New terms", "### What comes next", "## Sources {-}"],
          "de": ["## Übung", "## Zusammenfassung", "### Kontrollfragen", "### Neue Begriffe", "### Ausblick", "## Quellen {-}"]}
OPTIONAL = 3
# Lines of a code block. The rule is "about 15"
LONGEST = 16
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


def sections(text, language):
    """The headings of the sections before the exercise, without "## "."""
    names = [heading[3:] for heading in headings(text) if heading.startswith("## ")]
    ending = ENDING[language][0][3:]
    return names[:next((i for i, name in enumerate(names) if name.startswith(ending)), None)]


def title(section):
    """A heading without its label: "Value and reference {#references}" becomes "Value and reference"."""
    return section.split(" {")[0]


def section_label(section):
    """The label of a section: the given one, or the heading as pandoc turns it into an id."""
    given = re.search(r" \{#([^}\s]+)\}$", section)
    plain = re.sub(r"^[^a-z]+", "", re.sub(r"[^\w\s.-]", "", section.lower())).strip()
    return given[1] if given else re.sub(r"\s+", "-", plain)


def split_sources(text, language):
    body, _, sources = text.partition(f"\n{ENDING[language][-1]}\n")
    return body, sources


def citations(body):
    body = re.sub(r"^```.*?^```|`[^`\n]+`", "", body, flags=re.M | re.S)
    return {number for group in re.findall(r"\[(\d+(?:, \d+)*)\]", body) for number in group.split(", ")}


def check_shape(name, text, language):
    goal, needs = START[language]
    if not re.match(rf"# .+\n\n\*\*{goal}:\*\* .+\n\n\*\*{needs}:\*\* ", text):
        problems.append(f"{name}: must start with title, {goal} and {needs}")
    wanted = ENDING[language]
    ending = [start for heading in headings(text) for start in wanted if heading.startswith(start)]
    if ending not in (wanted, wanted[:OPTIONAL] + wanted[OPTIONAL + 1:]):
        problems.append(f"{name}: the ending must be {', '.join(wanted)}")
    for section in sections(text, language) if language == "de" else []:
        if not re.search(r" \{#[a-z][a-z0-9-]*\}$", section):
            problems.append(f"{name}: a section needs its English label, ## Titel {{#english-label}}: {section}")


def check_sources(name, text, language):
    body, sources = split_sources(text, language)
    listed = re.findall(r"^(\d+)\. ", sources, re.M)
    if listed != [str(number) for number in range(1, len(listed) + 1)]:
        problems.append(f"{name}: the sources are not numbered in order")
    compare(f"{name}, sources cited in the text", set(listed), citations(body))


def check_images(label, text, language):
    """The English text shows every image.svg, the German one every image.de.svg."""
    files = {path.name for path in (CHAPTERS / label / "images").glob("*")}
    files = {name for name in files if (".de." in name) == (language == "de")}
    compare(f"{label} ({language}), images", set(re.findall(r"\]\(\.\./images/([^)]+)\)", text)), files)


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
    for name in START["en"]:
        wanted = re.search(rf"^\*\*{name}:\*\* (.+)", text, re.M)[1]
        if f"**{name}:** {' '.join(wanted.split())}" not in prompt:
            problems.append(f"{label}: **{name}** in prompts/chapters/{label}.md differs from the chapter")
    for source in re.findall(r"^\d+\. (.+)", split_sources(text, "en")[1], re.M):
        if f"- {' '.join(source.split())}" not in prompt:
            problems.append(f"{label}: source missing in prompts/chapters/{label}.md: {source[:60]}")
    wanted = [title(section) for section in sections(text, "en")]
    outline = [line for line in re.findall(r"^- (.+)", read(PROMPTS / f"{label}.md"), re.M) if line in wanted]
    if outline != wanted:
        problems.append(f"{label}: the outline in prompts/chapters/{label}.md differs from the chapter")


def code_blocks(text):
    """Every code block of a chapter: the block, its language, and its attributes: {on="fw, OpenBSD 8.0" file="/etc/pf.conf"}."""
    return re.findall(r'^((?:> | +)?```(\w*)(?: \{(on="[^"\n]+"(?: file="[^"\n]+")?)\})?\n.*?^(?:> | +)?```$)', text, re.M | re.S)


def check_code_labels(label, text):
    """The reader sees beside every command and program where it belongs. Forms and letters have no label."""
    for block, language, on in code_blocks(text):
        if language != "text" and not on:
            problems.append(f"{label}: a code block has no label {{on=\"MACHINE, SYSTEM\"}}: {block.splitlines()[1][:60]}")


def check_code_length(label, text):
    """Nobody reads a page of code in one go: a long file is cut into pieces, with an explanation before each one."""
    for block, _, on in code_blocks(text):
        if on and block.count("\n") - 1 > LONGEST:
            problems.append(f"{label}: a code block is longer than {LONGEST} lines, cut it into pieces with the same label: "
                            f"{block.splitlines()[1][:60]}")
    found = list(re.finditer(r"^(?:> | +)?```(\w.*)\n(.*)\n(?:.*\n)*?(?:> | +)?```$", text, re.M))
    for first, second in zip(found, found[1:]):
        # Two blocks may follow each other only if they are the same kind of code for the same place
        if first[1] != second[1] and not text[first.end():second.start()].strip("> \n"):
            problems.append(f"{label}: no text between a code block and the next one: {second[2][:60]}")


def check_translation(label, english, german):
    """Same sections, code and citations. Only blocks marked as "text" may be translated."""
    if [section_label(name) for name in sections(english, "en")] != [section_label(name) for name in sections(german, "de")]:
        problems.append(f"{label}: the German sections differ from the English ones. "
                        "A German heading names the English label: ## Titel {#english-label}")
    if [on for *_, on in code_blocks(english)] != [on for *_, on in code_blocks(german)]:
        problems.append(f"{label}: machines and file names of the code differ between the German chapter and the English one")
    code = [[block for block, language, _ in code_blocks(text) if language != "text"] for text in (english, german)]
    if code[0] != code[1]:
        problems.append(f"{label}: the code in the German chapter differs from the English one")
    if citations(split_sources(english, "en")[0]) != citations(split_sources(german, "de")[0]):
        problems.append(f"{label}: the German chapter cites other sources than the English one")


def read_contents():
    """Return the parts of CONTENTS.md as in order.txt, and its chapters: label, both titles, sections."""
    parts, chapters = [], []
    for block in re.split(r"^(?=##+ )", read(ROOT / "CONTENTS.md"), flags=re.M)[1:]:
        heading, _, rest = block.partition("\n")
        if heading.startswith("## "):
            german = re.search(r"^\*(.+)\*$", rest, re.M)
            if german:
                parts.append(f"# {heading[3:]} | {german[1]}")
        else:
            names = re.search(r"^`([a-z0-9-]+)`, German: (.+)$", rest, re.M)
            if not names:
                sys.exit(f"CONTENTS.md: label and German title missing: {heading}")
            chapters.append((names[1], heading[4:], names[2], re.findall(r"^- (.+)$", rest, re.M)))
    return parts, chapters


def check_plan(plan):
    """Every label in the plan exists, and prerequisites come earlier."""
    entries = re.findall(r"^- File: chapters/([a-z0-9-]+)/(.*?)(?=^### |^\*\*|\Z)", plan, re.M | re.S)
    names = [label for label, _ in entries]
    for label in sorted(set(re.findall(r"@([a-z][a-z0-9-]*)", plan)) - set(names)):
        problems.append(f"plan.md: unknown label @{label}")
    for number, (label, entry) in enumerate(entries):
        needs = re.search(r"^- Prerequisites: (.+)", entry, re.M)
        for need in re.findall(r"@([a-z0-9-]+)", needs[1] if needs else ""):
            if need not in names[:number]:
                problems.append(f"plan.md: {label} needs {need}, which comes later")


def check_topics(plan, names):
    """Every chapter stands in the plan's table of required items and under "Topics" in the README."""
    items = plan.partition("\n## 2. ")[2].partition("\n## 3. ")[0]
    topics = read(ROOT / "README.md").partition("\n## Topics\n")[2].partition("\n## ")[0]
    compare("plan.md, required items", set(names), set(re.findall(r"@([a-z][a-z0-9-]*)", items)))
    listed = re.findall(r"`([a-z][a-z0-9-]*)`", topics)
    compare("README.md, topics", set(names), set(listed))
    if set(listed) == set(names) and listed != names:
        moved = next(found for found, wanted in zip(listed, names) if found != wanted)
        problems.append(f"README.md, topics: not in the order of the book, from {moved} on")


def rows(text, header):
    """The rows of the table that starts with this header, as lists of cells without backticks."""
    table = text.partition(f"\n{header}")[2].partition("\n\n")[0]
    return [[cell.strip() for cell in line.replace("`", "").strip("| ").split("|")] for line in table.splitlines()[2:]]


def numbers(text):
    """All numbers in a text such as "10 to 13" or "21, 22"."""
    spans = re.findall(r"(\d+)(?: to (\d+))?", text)
    return {number for first, last in spans for number in range(int(first), int(last or first) + 1)}


def check_machines(chapters, book):
    """Chapter "lab" lists every machine. Its commands, its sum and prompts/book.md must fit this table."""
    machines, memory = {}, 0
    for number, name, place, size, *_ in rows(chapters["lab"], "| ID | Name | Bridge and address | Memory |"):
        memory += int(size.split()[0]) * max(len(numbers(number)), 1)
        if number.isdigit():
            bridge, address = (re.search(pattern, place) for pattern in (r"vmbr\d+", r"10(?:\.\d+){3}"))
            machines[name] = {"number": number, "memory": size, "bridge": bridge and bridge[0], "address": address and address[0]}
    if f"All of them together would need {memory} GB" not in chapters["lab"]:
        problems.append(f"lab: all machines together need {memory} GB, the text below their table says something else")
    for name, _, _, address, *_ in rows(chapters["lab"], "| Machine | System | Network | Address |"):
        if name not in machines or machines[name]["address"] not in (address, None):
            problems.append(f"lab: {name} differs between the two tables of machines")

    names = {machine["number"]: name for name, machine in machines.items()}
    for label, text in chapters.items():
        for number, name in re.findall(r"^# qm (?:clone 900|create) (\d+) --name ([\w-]+)", text, re.M):
            if number != "900" and names.get(number) != name:
                problems.append(f"{label}: {name} ({number}) is not in the table of all machines in chapter lab")
        for number, size in re.findall(r"qm set (\d+) --memory (\d+)", text):
            if number in names and f"{int(size) // 1024} GB" != machines[names[number]]["memory"]:
                problems.append(f"{label}: the memory of {names[number]} differs from the table of all machines in chapter lab")
        # The last command counts: a machine is set up on vmbr0 and moves afterwards
        for number, bridge in dict(re.findall(r"qm set (\d+) --net0 virtio,bridge=(vmbr\d+)", text)).items():
            if number in names and bridge != machines[names[number]]["bridge"]:
                problems.append(f"{label}: the bridge of {names[number]} differs from the table of all machines in chapter lab")

    listed = set()
    for cell, _, places in rows(book, "| Machine | Role | Address |"):
        found = re.findall(r"([\w-]+) \((?:VM )?(\d+)\)", cell)
        # Two machines in one row share the start of the address: "10.10.10.40, .41"
        for (name, number), place in zip(found, places.split(", ") if len(found) > 1 else [places]):
            listed.add(name)
            machine = machines.get(name, {"number": None, "address": None})
            if number != machine["number"] or not (machine["address"] or place).endswith(place):
                problems.append(f"prompts/book.md: {name} differs from the table of all machines in chapter lab")
    compare("prompts/book.md, machines of the lab", set(machines), listed)


def check_rules(chapters, book):
    """The rule matrix in prompts/book.md has every rule number that a chapter prints, and names the right chapter."""
    printed = {label: numbers(" ".join(re.findall(r"# \((\d+)\)", text))) for label, text in chapters.items()}
    matrix = {number: re.findall(r"chapter @([a-z0-9-]+)", allowed)
              for cell, *_, allowed in rows(book, "| No. | From | To | Allowed |") for number in numbers(cell)}
    compare("prompts/book.md, rule matrix", {f"rule {number}" for number in set().union(*printed.values())},
            {f"rule {number}" for number in matrix})
    for number, labels_of_rule in matrix.items():
        if labels_of_rule and not any(number in printed.get(label, ()) for label in labels_of_rule):
            problems.append(f"prompts/book.md, rule matrix: rule {number} is not in chapter {' or '.join(labels_of_rule)}")


def check_contents(order_parts, written):
    """CONTENTS.md, the plan and order.txt agree, and so do the titles and sections of the chapters."""
    parts, chapters = read_contents()
    plan = read(ROOT / "prompts" / "plan.md")
    check_plan(plan)
    check_topics(plan, written)
    if parts != order_parts:
        problems.append("CONTENTS.md: the parts differ from chapters/order.txt")
    planned = re.findall(r"^### (.+)\n- File: chapters/([a-z0-9-]+)/", plan, re.M)
    if planned != [(f"{english} ({german})", label) for label, english, german, _ in chapters]:
        problems.append("CONTENTS.md: the chapters differ from prompts/plan.md, in name, title or order")
    if [chapter[0] for chapter in chapters] != written:
        problems.append("CONTENTS.md: the chapters differ from chapters/order.txt")
    for label, english, german, names in chapters:
        for language, expected, suffix in (("en", english, ""), ("de", german, ".de")):
            path = CHAPTERS / label / "content" / f"{label}{suffix}.md"
            if not path.exists():
                continue
            text = read(path)
            found = sections(text, language)
            if text.partition("\n")[0] != f"# {expected}":
                problems.append(f"{path.name}: the title differs from CONTENTS.md")
            # German headings are not in CONTENTS.md, so only their number can be compared
            if [title(name) for name in found] != names if language == "en" else len(found) != len(names):
                problems.append(f"{path.name}: the sections differ from CONTENTS.md")


lines = [line for line in read(CHAPTERS / "order.txt").splitlines() if line]
labels = [line for line in lines if not line.startswith("# ")]
for name in labels:
    if not re.fullmatch(r"[a-z][a-z0-9-]*", name):
        problems.append(f"order.txt: not a label: {name!r}")
for line in lines:
    if line.startswith("# ") and not re.fullmatch(r"# Part [IVX]+: .+ \| Teil [IVX]+: .+", line):
        problems.append(f"order.txt: a part needs both titles: {line!r}")
compare("chapters/", set(labels), {path.name for path in CHAPTERS.iterdir() if path.is_dir()})
compare("prompts/chapters/", set(labels) - {"glossary"}, {path.stem for path in PROMPTS.glob("*.md")})

if not problems:
    import translation

    check_contents([line for line in lines if line.startswith("# ")], labels)
    for name in labels:
        texts = {language: CHAPTERS / name / "content" / f"{name}{suffix}.md" for language, suffix in (("en", ""), ("de", ".de"))}
        texts = {language: read(path) for language, path in texts.items() if path.exists()}
        if "en" not in texts:
            problems.append(f"{name}: no English text")
            continue
        for language, text in texts.items():
            check_images(name, text, language)
            if name != "glossary":
                check_shape(f"{name} ({language})", text, language)
                check_sources(f"{name} ({language})", text, language)
                check_code_labels(f"{name} ({language})", text)
                check_code_length(f"{name} ({language})", text)
        if name == "glossary":
            continue
        check_prompt(name, texts["en"])
        check_tests(name)
        if translation.state(name)[0] == "current":  # one that is behind may differ
            check_translation(name, texts["en"], texts["de"])
    if not problems:
        chapters = {name: read(CHAPTERS / name / "content" / f"{name}.md") for name in labels}
        book = read(ROOT / "prompts" / "book.md")
        check_machines(chapters, book)
        check_rules(chapters, book)
if problems:
    sys.exit("\n".join(problems))
print(f"{len(labels)} chapters are in order")
translation.report()
