"""Draw a border around every table cell of an .odt file: python3 tools/odt_lines.py FILE

Pandoc writes its own styles for the cells, without borders, and no template can change them.
"""
import os
import re
import sys
import zipfile

BORDER = 'fo:border="0.5pt solid #94a3b8" fo:padding="0.03in"'

path = sys.argv[1]
with zipfile.ZipFile(path) as old, zipfile.ZipFile(path + ".new", "w") as new:
    for member in old.infolist():
        data = old.read(member)
        if member.filename == "content.xml":
            text, changes = re.subn(r'(style:name="Table(?:Header)?RowCell"[^>]*>\s*<style:table-cell-properties )fo:border="none"',
                                    rf"\1{BORDER}", data.decode())
            if changes != 2:
                sys.exit(f"{path}: the cell styles of pandoc look different now")
            data = text.encode()
        new.writestr(member, data, compress_type=member.compress_type)
os.replace(path + ".new", path)
