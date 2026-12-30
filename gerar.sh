#!/usr/bin/bash
# Passa as divisoes do nucleo para cada adaptador
cd "$(dirname "$0")"
python3 -I - <<'P'
import json, re
d = json.load(open('nucleo/divisoes.json'))['divisoes']
p = 'kwin/contents/ui/tuxtiles.qml'; s = open(p).read()
# dentro do proprio programa: num arquivo a parte o KWin guardaria a lista antiga na memoria
s, n = re.subn(r'(property var divisoes: ).*?( // gerado)', lambda m: m[1] + json.dumps(d) + m[2], s)
assert n == 1
open(p, 'w').write(s)
P
