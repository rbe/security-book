"""Write the code of all chapters into a folder: python3 tools/export.py FOLDER

The folder becomes the repository with the code of the book. Nobody edits it by hand: the chapters are
the source. Each chapter gets a folder with
- the files that the text prints in full, sorted by machine, such as setting-up-pf/fw/etc/pf.conf.
  Their code blocks name them: ```text {on="fw, OpenBSD 8.0, pf" file="/etc/pf.conf"}
  A long file stands in several blocks with the same label. Its pieces are joined with an empty line.
- commands.md with everything else in the order of the text: commands, excerpts, outputs
At the top are README.md and the license, tools/examples-license.txt.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BLOCK = re.compile(r'^(?P<indent>(?:> ?| +)?)```(?P<language>\w+) \{on="(?P<on>[^"\n]+)"(?: file="(?P<file>[^"\n]+)")?\}\n'
                   r'(?P<code>.*?)^(?:> ?| +)?```$', re.M | re.S)
README = """# Code of the book "{title}"

Every program, configuration and command that the book prints, sorted by chapter.

This repository is generated, this page included: `make export` in the
[repository of the book](https://github.com/rbe/security-book) writes it from the chapters. A change made
here is lost with the next export, so please report and correct mistakes there. The README of the book says
[how a change gets from a chapter into this repository](https://github.com/rbe/security-book#export-the-programs)
and [how the code is tested](https://github.com/rbe/security-book#run-the-tests). Nothing is tested here.

- A folder with the name of a machine or a system holds the files that belong there, under their real
  paths: `setting-up-pf/fw/etc/pf.conf` is `/etc/pf.conf` on the machine `fw`.
- `commands.md` holds the commands and excerpts of the chapter in the order of the text.
- Words in capitals such as `PRIVATE_KEY_FW` are placeholders.

The files are made for the lab of the book. Some are wrong on purpose, because an exercise looks for the
mistake. Read the chapter before you use one anywhere else.

The code has the [MIT license](LICENSE).

| Chapter | Files |
|---|---|
"""


def blocks(text):
    """Every code block with a label: the section it stands in, its attributes, and its code."""
    headings = [(m.start(), m[1]) for m in re.finditer(r"^##+ (.+)$", re.sub(r"^```.*?^```", lambda m: " " * len(m[0]), text, flags=re.M | re.S), re.M)]
    for m in BLOCK.finditer(text):
        section = [name for start, name in headings if start < m.start()]
        # A box puts "> " before each line, a list puts spaces
        width = len(m["indent"])
        lines = [re.sub(r"^> ?", "", line) if m["indent"].startswith(">") else line[width:] if not line[:width].strip() else line
                 for line in m["code"].splitlines()]
        yield section[-1] if section else "", m, "\n".join(lines) + "\n"


def target(folder, m):
    """Where a file goes: the machine, then its path. "~" is the home folder. tools/book.lua links to the same place."""
    machine = re.sub(r"[^a-z0-9]+", "-", m["on"].split(", ")[0].lower()).strip("-")
    return folder / machine / m["file"].replace("~/", "home/").lstrip("/")


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")


def export(out):
    title = re.search(r'^title: "(.+)"', (ROOT / "metadata.en.yaml").read_text(encoding="utf-8"), re.M)[1]
    contents = (ROOT / "CONTENTS.md").read_text(encoding="utf-8")
    names = {label: name for name, label in re.findall(r"^### (.+)\n\s*`([a-z0-9-]+)`", contents, re.M)}
    readme = README.format(title=title)
    for label in re.findall(r"^[a-z].*$", (ROOT / "chapters/order.txt").read_text(encoding="utf-8"), re.M):
        source = ROOT / f"chapters/{label}/content/{label}.md"
        commands, files, last = [], [], None
        for section, m, code in blocks(source.read_text(encoding="utf-8")):
            if section != last:
                commands.append(f"## {re.sub(r' *{#.*}$', '', section)}\n")
                last = section
            if m["file"]:
                path = target(out / label, m)
                if path.exists():
                    write(path, path.read_text(encoding="utf-8") + "\n" + code)
                    continue
                write(path, code)
                name = path.relative_to(out / label)
                files.append(name)
                commands.append(f"{m['on']}: [`{m['file']}`]({name})\n")
            else:
                commands.append(f"{m['on']}:\n\n```{m['language']}\n{code}```\n")
        if commands:
            write(out / label / "commands.md", f"# {names[label]}\n\n" + "\n".join(commands))
            listed = ", ".join(f"[`{name.name}`]({label}/{name})" for name in files)
            readme += f"| [{names[label]}]({label}/commands.md) | {listed} |\n"
    write(out / "README.md", readme)
    write(out / "LICENSE", (ROOT / "tools/examples-license.txt").read_text(encoding="utf-8"))


if len(sys.argv) != 2:
    sys.exit(__doc__)
folder = Path(sys.argv[1])
if folder.exists() and any(p.name != ".git" for p in folder.iterdir()):
    sys.exit(f"{folder} is not empty")
export(folder)
