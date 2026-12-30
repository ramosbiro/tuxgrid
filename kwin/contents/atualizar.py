#!/usr/bin/python3
"""Confere se ha versao nova do TuxTiles no GitHub e instala. Chamado de hora em hora pelo systemd do usuario."""
import hashlib, io, json, os, shutil, subprocess, sys, tempfile, urllib.request, zipfile
ONDE = os.environ.get('TUXTILES_VERSAO', 'https://ramosbiro.github.io/tuxtiles/versao.json')
CASA = os.path.join(os.environ.get('XDG_DATA_HOME') or os.path.expanduser('~/.local/share'), 'kwin/scripts/tuxtiles')
def numero(v): return tuple(int(n) for n in v.split('.'))
def baixa(u): return urllib.request.urlopen(u, timeout=30).read()
def kwin(*a): return subprocess.run(['busctl', '--user', 'call', 'org.kde.KWin', *a], capture_output=True, text=True).stdout
def atalho():
    """O programa no menu iniciar, e o icone dele. Refeito sempre que mudar: quem ja tinha o TuxTiles tambem recebe."""
    dados = os.path.dirname(os.path.dirname(os.path.dirname(CASA))); nome = 'io.github.ramosbiro.TuxTiles'
    texto = f"""[Desktop Entry]
Type=Application
Name=TuxTiles
GenericName=Window Layouts
GenericName[pt]=Grade de janelas
GenericName[es]=Cuadrícula de ventanas
Comment=The layouts for your windows, and how their panel looks
Comment[pt]=Os modelos para as suas janelas e a aparência do painel
Comment[es]=Los modelos para tus ventanas y el aspecto del panel
Exec=/usr/bin/python3 "{CASA}/contents/programa/tuxtiles.py"
Icon={nome}
Terminal=false
Categories=Settings;DesktopSettings;
Keywords=windows;tiles;layouts;snap;grid;janelas;grade;modelos;encaixar;
StartupNotify=true
"""
    onde = f'{dados}/applications/{nome}.desktop'
    if not os.path.isfile(onde) or open(onde, encoding='utf-8').read() != texto:
        os.makedirs(os.path.dirname(onde), exist_ok=True); open(onde, 'w', encoding='utf-8').write(texto)
    icone = f'{dados}/icons/hicolor/scalable/apps/{nome}.svg'
    if not os.path.isfile(icone):
        os.makedirs(os.path.dirname(icone), exist_ok=True); shutil.copy(CASA + '/contents/icone/tuxtiles.svg', icone)
def main():
    if not os.path.isfile(CASA + '/metadata.json'): return 'nao instalado'
    tem = json.load(open(CASA + '/metadata.json'))['KPlugin']['Version']
    atalho()
    if sys.argv[1:] == ['atalho']: return 'no menu iniciar'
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
    atalho()
    return f'{tem} -> {nova["versao"]}'
if __name__ == '__main__': print(main())
