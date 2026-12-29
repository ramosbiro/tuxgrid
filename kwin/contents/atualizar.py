#!/usr/bin/python3
"""Confere se ha versao nova do TuxTiles no GitHub e instala. Chamado de hora em hora pelo systemd do usuario."""
import hashlib, io, json, os, shutil, subprocess, sys, tempfile, urllib.request, zipfile
ONDE = os.environ.get('TUXTILES_VERSAO', 'https://ramosbiro.github.io/tuxtiles/versao.json')
CASA = os.path.join(os.environ.get('XDG_DATA_HOME') or os.path.expanduser('~/.local/share'), 'kwin/scripts/tuxtiles')
def numero(v): return tuple(int(n) for n in v.split('.'))
def baixa(u): return urllib.request.urlopen(u, timeout=30).read()
def kwin(*a): return subprocess.run(['busctl', '--user', 'call', 'org.kde.KWin', *a], capture_output=True, text=True).stdout
def main():
    if not os.path.isfile(CASA + '/metadata.json'): return 'nao instalado'
    tem = json.load(open(CASA + '/metadata.json'))['KPlugin']['Version']
    try: nova = json.loads(baixa(ONDE))
    except (OSError, ValueError) as e: return f'sem resposta: {e}'
    if numero(nova['versao']) <= numero(tem): return f'em dia ({tem})'
    try: dados = baixa(nova['url'])
    except OSError as e: return f'a {nova["versao"]} ainda nao pode ser baixada: {e}'
    if hashlib.sha256(dados).hexdigest() != nova['sha256']: sys.exit('o arquivo baixado nao confere; nada mudou')
    novo = tempfile.mkdtemp(dir=os.path.dirname(CASA), prefix='.tuxtiles-')
    with zipfile.ZipFile(io.BytesIO(dados)) as z: z.extractall(novo)
    os.chmod(novo, 0o755)
    if json.load(open(novo + '/metadata.json'))['KPlugin']['Version'] != nova['versao']:
        shutil.rmtree(novo); sys.exit('a versao do pacote nao confere; nada mudou')
    ligado = 'true' in kwin('/Scripting', 'org.kde.kwin.Scripting', 'isScriptLoaded', 's', 'tuxtiles')
    velho = novo + '-antes'; os.rename(CASA, velho); os.rename(novo, CASA); shutil.rmtree(velho)
    if ligado:
        kwin('/Scripting', 'org.kde.kwin.Scripting', 'unloadScript', 's', 'tuxtiles'); kwin('/KWin', 'org.kde.KWin', 'reconfigure')
    return f'{tem} -> {nova["versao"]}'
if __name__ == '__main__': print(main())
