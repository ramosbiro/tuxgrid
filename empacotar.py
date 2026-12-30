#!/usr/bin/python3
"""Gera dist/tuxtiles-VERSAO.kwinscript (release e KDE Store) e o versao.json que os instalados consultam. Sem compressao: o mesmo sha256 em qualquer maquina."""
import hashlib, json, os, subprocess, zipfile
os.chdir(os.path.dirname(os.path.abspath(__file__))); subprocess.run(['./gerar.sh'], check=True)
v = json.load(open('kwin/metadata.json'))['KPlugin']['Version']; os.makedirs('dist', exist_ok=True); saida = f'dist/tuxtiles-{v}.kwinscript'
with zipfile.ZipFile(saida, 'w', zipfile.ZIP_STORED) as z:
    for p in sorted(os.path.join(d, f) for d, _, fs in os.walk('kwin') if '__pycache__' not in d for f in fs):
        i = zipfile.ZipInfo(os.path.relpath(p, 'kwin'), (2026, 1, 1, 0, 0, 0)); i.external_attr = 0o644 << 16
        z.writestr(i, open(p, 'rb').read())
h = hashlib.sha256(open(saida, 'rb').read()).hexdigest()
json.dump({'versao': v, 'url': f'https://github.com/ramosbiro/tuxtiles/releases/download/v{v}/tuxtiles-{v}.kwinscript', 'sha256': h}, open('docs/versao.json', 'w'), indent=2)
print(saida, h)
