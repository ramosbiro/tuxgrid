#!/usr/bin/python3
"""O programa do TuxGrid: mostra os modelos e muda a aparencia do painel. A pagina vem do proprio programa, por um endereco que so
existe nesta janela: nada escuta na rede, e nada de fora abre nela. O que a pessoa escolhe fica em kwinrc, grupo Script-tuxgrid."""
import json
import mimetypes
import os
import re
import subprocess
import sys
import time

NOME, ID, SCRIPT = "TuxGrid", "io.github.ramosbiro.TuxGrid", "tuxgrid"
AQUI = os.path.dirname(os.path.realpath(__file__))
PAGINA = os.path.join(AQUI, "pagina")
POLITICA = "default-src app:; style-src app: 'unsafe-inline'; img-src app: data:; object-src 'none'; base-uri 'none'; form-action 'none'"
APOIO = "https://ramosbiro.github.io/apoio/"
COR = re.compile(r"#[0-9a-f]{6}")
LIMITES = {"segue": (0, 1), "tamanho": (56, 130), "o": (0, 100), "bo": (0, 100), "v": (0, 100), "l": (0, 6), "r": (0, 28)}

with open(os.path.join(AQUI, "nucleo.json"), encoding="utf-8") as _a:
    NUCLEO = json.load(_a)
PADRAO = NUCLEO["aparencia"]


def limpa(dado):
    """So entra o que faz sentido; o que falta, ou esta errado, fica no padrao."""
    dado, v = dado if isinstance(dado, dict) else {}, dict(PADRAO)
    for chave, era in PADRAO.items():
        novo = dado.get(chave)
        if isinstance(era, str):
            if isinstance(novo, str) and COR.fullmatch(novo.lower()):
                v[chave] = novo.lower()
        elif isinstance(era, list):
            todos = [d["id"] for d in NUCLEO["divisoes"]]
            fora = [i for i in todos if i in novo] if isinstance(novo, list) else []
            v[chave] = fora if len(fora) < len(todos) else []
        elif type(novo) in (int, float) and novo == novo:
            menor, maior = LIMITES[chave if chave in LIMITES else chave.rsplit("_", 1)[1]]
            v[chave] = int(min(maior, max(menor, novo)))
    return v


def roda(*palavras):
    try:
        return subprocess.run(palavras, capture_output=True, text=True, timeout=15).stdout.strip()
    except (OSError, subprocess.TimeoutExpired):
        return ""


def kwin(*palavras): return roda("busctl", "--user", "call", "org.kde.KWin", *palavras)


def le():
    try:
        return limpa(json.loads(roda("kreadconfig6", "--file", "kwinrc", "--group", "Script-" + SCRIPT, "--key", "Aparencia") or "{}"))
    except ValueError:
        return dict(PADRAO)


def grava(v):
    """So o que e diferente do padrao: assim um padrao novo chega a quem nao mexeu."""
    dela = {chave: valor for chave, valor in limpa(v).items() if valor != PADRAO[chave]}
    roda("kwriteconfig6", "--file", "kwinrc", "--group", "Script-" + SCRIPT, "--key", "Aparencia", *([json.dumps(dela)] if dela else ["--delete", ""]))
    kwin("/KWin", "org.kde.KWin", "reconfigure")


def modo():
    """O modo que o TuxStyle vestiu no sistema, ou nada."""
    try:
        with open(os.path.join(os.environ.get("XDG_CONFIG_HOME") or os.path.expanduser("~/.config"), "tuxstyle", "config.json"), encoding="utf-8") as arquivo:
            tudo = json.load(arquivo)
        usa = tudo["worn"] if "worn" in tudo else tudo["mode"] if tudo.get("before") else None
        return usa if isinstance(usa, dict) and usa.get("base") else None
    except (OSError, ValueError, KeyError, AttributeError):
        return None


def papel():
    partes = roda("kreadconfig6", "--file", "kdeglobals", "--group", "Colors:Window", "--key", "BackgroundNormal").split(",")[:3]
    return "#" + "".join(f"{min(255, int(p)):02x}" for p in partes) if len(partes) == 3 and all(p.strip().isdigit() for p in partes) else ""


def ligado(): return "true" in kwin("/Scripting", "org.kde.kwin.Scripting", "isScriptLoaded", "s", SCRIPT)


def liga(sim):
    roda("kwriteconfig6", "--file", "kwinrc", "--group", "Plugins", "--key", SCRIPT + "Enabled", "true" if sim else "false")
    if not sim:
        kwin("/Scripting", "org.kde.kwin.Scripting", "unloadScript", "s", SCRIPT)
    kwin("/KWin", "org.kde.KWin", "reconfigure")


def convida(agora=None):
    """Uma vez so, depois de duas semanas de uso."""
    chave = ("--file", "kwinrc", "--group", "Script-" + SCRIPT, "--key")
    desde, agora = roda("kreadconfig6", *chave, "Desde"), int(agora or time.time())
    if not desde.isdigit():
        roda("kwriteconfig6", *chave, "Desde", str(agora))
        return False
    if roda("kreadconfig6", *chave, "Convidado") or agora - int(desde) < 15 * 86400:
        return False
    roda("kwriteconfig6", *chave, "Convidado", "1")
    return roda("kreadconfig6", *chave, "Convidado") == "1"  # se nao ficou guardado, nao pergunta: perguntaria sempre


def textos():
    with open(os.path.join(PAGINA, "textos.json"), encoding="utf-8") as arquivo:
        todos = json.load(arquivo)
    for lingua in (os.environ.get("LANGUAGE", "").split(":") + [os.environ.get(k, "") for k in ("LC_ALL", "LC_MESSAGES", "LANG")]):
        curta = lingua.split(".")[0].split("_")[0]
        if curta in todos:
            return {**todos["en"], **todos[curta], "_": curta}
    return {**todos["en"], "_": "en"}


def versao():
    with open(os.path.join(AQUI, "..", "..", "metadata.json"), encoding="utf-8") as arquivo:
        return json.load(arquivo)["KPlugin"]["Version"]


def main():
    try:
        import gi
        gi.require_version("Gdk", "3.0")
        gi.require_version("Gtk", "3.0")
        for numero in ("4.1", "4.0"):
            try:
                gi.require_version("WebKit2", numero)
                break
            except ValueError:
                continue
        from gi.repository import Gdk, Gio, GLib, Gtk, WebKit2
    except (ImportError, ValueError):
        falta = textos()["falta"]
        roda("kdialog", "--title", NOME, "--sorry", falta)
        return falta

    class Programa(Gtk.Application):
        def __init__(self):
            super().__init__(application_id=ID)
            GLib.set_prgname(ID)  # por este nome o Wayland acha o icone
            self.janela, self.espera, self.novo = None, 0, None

        def do_activate(self):
            if not self.janela:
                self.abre()
            self.janela.present()

        def do_shutdown(self):
            self.ja()
            Gtk.Application.do_shutdown(self)

        def abre(self):
            contexto = WebKit2.WebContext.new_ephemeral()  # nao guarda nada
            contexto.register_uri_scheme("app", self.serve)
            contexto.get_security_manager().register_uri_scheme_as_secure("app")
            vista = self.vista = WebKit2.WebView.new_with_context(contexto)
            quem = vista.get_user_content_manager()
            quem.register_script_message_handler("app")
            quem.connect("script-message-received::app", self.pedido)
            vista.set_background_color(Gdk.RGBA(0, 0, 0, 1))
            vista.connect("decide-policy", self.decide)
            vista.connect("context-menu", lambda *_a: True)
            vista.load_uri("app:///index.html")
            self.janela = Gtk.ApplicationWindow(application=self, title=NOME, icon_name=ID)
            tela = Gdk.Display.get_default().get_monitor(0).get_geometry()
            if tela.width < 1180 or tela.height < 860:
                self.janela.maximize()
            self.janela.set_default_size(min(1140, tela.width - 24), min(740, tela.height - 110))
            self.janela.set_size_request(360, 480)
            self.janela.add(vista)
            self.janela.show_all()

        def serve(self, pedido):
            nome = os.path.normpath(pedido.get_path().lstrip("/"))
            onde = os.path.join(AQUI, "..", "icone", "tuxgrid.svg") if nome == "icone.svg" else os.path.join(PAGINA, nome)
            try:
                if nome.startswith("..") or os.path.isabs(nome):
                    raise OSError(nome)
                with open(onde, "rb") as arquivo:
                    dado = arquivo.read()
            except OSError:
                pedido.finish_error(GLib.Error.new_literal(GLib.quark_from_string("app"), nome, 404))
                return
            tipo = {".js": "text/javascript"}.get(os.path.splitext(nome)[1]) or mimetypes.guess_type(nome)[0] or "application/octet-stream"
            if nome == "index.html":
                dado = dado.replace(b"<head>", f'<head><meta http-equiv="Content-Security-Policy" content="{POLITICA}">'.encode())
            pedido.finish(Gio.MemoryInputStream.new_from_bytes(GLib.Bytes.new(dado)), len(dado), tipo)

        @staticmethod
        def decide(_vista, decisao, tipo):
            if tipo == WebKit2.PolicyDecisionType.RESPONSE or tipo == WebKit2.PolicyDecisionType.NAVIGATION_ACTION and decisao.get_navigation_action().get_request().get_uri().startswith("app:///"):
                return False
            decisao.ignore()
            return True

        def diz(self, **o_que):
            fala = f"recebe({json.dumps(o_que)})"
            if hasattr(self.vista, "evaluate_javascript"):
                self.vista.evaluate_javascript(fala, -1, None, None, None, None, None)
            else:
                self.vista.run_javascript(fala, None, None, None)

        def pedido(self, _quem, mensagem):
            try:
                o_que = json.loads(mensagem.get_js_value().to_string())
                faz = o_que["faz"]
            except (ValueError, KeyError, TypeError):
                return
            if faz == "comeca":
                self.diz(textos=textos(), v=le(), padrao=PADRAO, divisoes=NUCLEO["divisoes"], ligado=ligado(), versao=versao(), nome=NOME, modo=modo(), papel=papel(), convite=convida())
            elif faz == "grava":  # o KWin rele tudo a cada aviso: um so, quando a mao para
                self.novo = o_que.get("v")
                if self.espera:
                    GLib.source_remove(self.espera)
                self.espera = GLib.timeout_add(450, self.ja)
            elif faz == "apoio":
                Gtk.show_uri_on_window(self.janela, APOIO, Gdk.CURRENT_TIME)
            elif faz == "liga":
                liga(bool(o_que.get("sim")))

        def ja(self):
            self.espera = 0
            if self.novo is not None:
                v, self.novo = self.novo, None
                grava(v)
            return False

    return Programa().run([sys.argv[0]])


if __name__ == "__main__":
    sys.exit(main())
