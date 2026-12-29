#!/usr/bin/bash
# Passa as divisoes do nucleo para cada adaptador
cd "$(dirname "$0")"
python3 -I - <<'P'
import json
d = json.load(open('nucleo/divisoes.json'))['divisoes']
open('kwin/contents/ui/divisoes.js', 'w').write('.pragma library\n// gerado por gerar.sh a partir de nucleo/divisoes.json\nvar LISTA = ' + json.dumps(d) + ';\n')
P
