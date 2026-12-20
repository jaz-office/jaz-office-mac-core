# -*- coding: utf-8 -*-
"""Копии build/core/jaz-names*.ps1 для macOS (сами скрипты для Windows не меняем).

В скриптах пути записаны через обратную косую черту (Windows). На macOS:
  * в строках с Join-Path и в таблицах правил ('svtools\\messages.po' ...) \\ -> /;
  * проверки пути -match '\\\\helpcontent2\\\\' и '\\\\cui\\\\messages\\.po$' -> [\\\\/] (подходят обе черты).
Запуск: python3 names-for-mac.py <папка build/core> <куда положить копии>
"""
import os
import re
import sys

src, dst = sys.argv[1], sys.argv[2]
os.makedirs(dst, exist_ok=True)
TABLE = re.compile(r"^(\s*@\('(?:ru|kk)',\s*')([^']*)(')")
for name in ('jaz-names.ps1', 'jaz-names-office.ps1'):
    text = open(os.path.join(src, name), encoding='utf-8-sig').read()
    out, n = [], 0
    for line in text.split('\n'):
        new = line
        if line.lstrip().startswith('#'):
            out.append(line)
            continue
        if 'Join-Path' in line:
            new = line.replace('\\', '/')
        m = TABLE.match(new)
        if m and '\\' in m.group(2):
            new = m.group(1) + m.group(2).replace('\\', '/') + m.group(3) + new[m.end():]
        new = new.replace("-match '\\\\helpcontent2\\\\'", "-match '[\\\\/]helpcontent2[\\\\/]'")
        new = new.replace("-match '\\\\cui\\\\messages\\.po$'", "-match '[\\\\/]cui[\\\\/]messages\\.po$'")
        if new != line:
            n += 1
        out.append(new)
    open(os.path.join(dst, name), 'w', encoding='utf-8').write('\n'.join(out))
    print('%s: изменено строк %d' % (name, n))
