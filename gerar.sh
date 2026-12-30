#!/usr/bin/bash
# Passa as divisoes do nucleo para cada adaptador
cd "$(dirname "$0")"
python3 -I - <<'P'
import json, os, re
d = json.load(open('nucleo/divisoes.json'))['divisoes']
p = 'kwin/contents/ui/tuxtiles.qml'; s = open(p).read()
# dentro do proprio programa: num arquivo a parte o KWin guardaria a lista antiga na memoria
s, n = re.subn(r'(property var todas: ).*?( // gerado por)', lambda m: m[1] + json.dumps(d) + m[2], s)
assert n == 1
a = json.load(open('nucleo/aparencia.json'))
s, n = re.subn(r'(property var padrao: ).*?( // gerado: )', lambda m: m[1] + '(' + json.dumps(a) + ')' + m[2], s)
assert n == 1
os.makedirs('kwin/contents/programa', exist_ok=True)
json.dump({'divisoes': d, 'aparencia': a}, open('kwin/contents/programa/nucleo.json', 'w'), ensure_ascii=False)
open(p, 'w').write(s)
P
