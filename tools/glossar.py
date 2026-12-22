import re,glob,itertools
T=[l.rstrip('\n').split('|') for l in open('tools/glossar.txt')]
have={(int(t[0]),t[1]) for t in T}; want=set()
for f in sorted(glob.glob('[01]*.md')):
    m=re.search(r'### Neue Begriffe\n\n(.+?)\. Kurze',open(f).read())
    if m and not f.startswith('00'): want|={(int(f[:2]),x.strip()) for x in m[1].split(',')}
print('fehlt',want-have,'zuviel',have-want,len(T)); assert want==have
key=lambda s:s.lower().translate(str.maketrans({'ä':'a','ö':'o','ü':'u','ß':'ss'}))
T.sort(key=lambda t:key(t[1]))
o=['''# Kapitel 20: Glossar

**Lernziel:** Nach diesem Kapitel kannst du jeden Fachbegriff des Buches nachschlagen und ähnliche Begriffe voneinander abgrenzen.

**Voraussetzungen:** keine. Du kannst jederzeit hierher blättern.

Jeder Eintrag nennt den deutschen Begriff, die englische Bezeichnung und das Kapitel mit der ausführlichen Erklärung. Die englische Form brauchst du, sobald du Handbücher oder Warnmeldungen liest. Umlaute sind wie der Grundbuchstabe einsortiert.

## 20.1 Begriffe von A bis Z
''']
for b,g in itertools.groupby(T,key=lambda t:'0–9' if t[1][0].isdigit() else key(t[1])[0].upper()):
    o.append(f'### {b}\n')
    for k,d,e,x in g:
        en='' if e==d else f' ({e})'
        o.append(f'**{d}**{en}. {x} *Kapitel {k}*\n')
o.append(open('tools/glossar-selbsttest.md').read()); open('20-glossar.md','w').write('\n'.join(o))
