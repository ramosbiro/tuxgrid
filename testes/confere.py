#!/usr/bin/python3
"""python3 testes/confere.py: o que o programa aceita, e se a pagina, o painel e as linguas combinam."""
import json, os, re, sys
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../kwin/contents')); sys.dont_write_bytecode = True; sys.path.insert(0, 'programa')
import tuxtiles as p
v = p.limpa({'painel_o': 999, 'painel': 'url(x)', 'fora': ['2-linhas', 'zz'], 'celula_r': -3, 'alvo': '#ABCDEF', 'risco_o': float('nan'), 'tamanho': True, 'nova': 1})
assert (v['painel_o'], v['painel'], v['fora'], v['celula_r'], v['alvo'], v['risco_o'], v['tamanho']) == (100, p.PADRAO['painel'], ['2-linhas'], 0, '#abcdef', 65, 88) and 'nova' not in v
assert p.limpa({'fora': [d['id'] for d in p.NUCLEO['divisoes']]})['fora'] == [], 'sempre sobra um modelo'
assert p.limpa(None) == p.PADRAO
qml, pagina, t = open('ui/tuxtiles.qml').read(), open('programa/pagina/app.js').read(), json.load(open('programa/pagina/textos.json'))
assert set(re.findall(r'raiz\.v\.(\w+)', qml)) | {x for par in re.findall(r'raiz\.cor\("(\w+)", "(\w+)"\)', qml) for x in par} <= set(p.PADRAO)
assert len(t) == 18 and all(set(x) == set(t['en']) and all(x.values()) for x in t.values())
assert set(re.findall(r'\bt\("(\w+)"\)', pagina)) <= set(t['en'])
print('tudo certo')
