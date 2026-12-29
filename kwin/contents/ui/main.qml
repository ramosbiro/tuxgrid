// TuxTiles no KWin: um risco no topo ao arrastar; perto dele desce o painel das divisoes; soltou na celula, a janela vai para la.
import QtQuick
import QtQuick.Window
import org.kde.kwin as KWin
import "divisoes.js" as Divisoes

QtObject {  // nao pode ser Item: a janela de dentro ficaria presa a um pai invisivel e nunca apareceria
    id: raiz
    property var janela: null          // a que esta sendo arrastada
    property real opacidadeAntes: 1
    property bool aberto: false        // o painel desceu
    property int divisao: -1
    property int celula: -1
    property rect tela: Qt.rect(0, 0, 0, 0)
    property rect util: Qt.rect(0, 0, 0, 0)
    property point cursor: Qt.point(0, 0)   // dentro da tela
    // com o dedo o KWin nao diz onde ele esta (cursorPos fica parado): vale o movimento da propria janela
    property bool toque: false
    property point inicio: Qt.point(0, 0)   // cursor ao comecar
    property point origem: Qt.point(0, 0)   // canto da janela ao comecar
    property real passoX: 0
    property var tamanhos: ({})        // o tamanho que cada janela tinha antes de encaixar
    readonly property bool miniatura: aberto && janela !== null

    function lugar(d, c) {
        const r = d >= 0 ? Divisoes.LISTA[d].celulas[c] : undefined;
        if (!r) return Qt.rect(0, 0, 0, 0); // no meio da troca de uma divisao para outra
        const x = Math.round(util.x + r[0] * util.width), y = Math.round(util.y + r[1] * util.height);
        return Qt.rect(x, y, Math.round(util.x + (r[0] + r[2]) * util.width) - x, Math.round(util.y + (r[1] + r[3]) * util.height) - y);
    }
    function serve(w) { return w && w.normalWindow && w.moveable && w.resizeable && !w.fullScreen && !w.specialWindow; }

    function comecou(w) {
        if (!w.move || !serve(w)) return;
        janela = w; opacidadeAntes = w.opacity; aberto = false; divisao = celula = -1; toque = false;
        inicio = Qt.point(KWin.Workspace.cursorPos.x, KWin.Workspace.cursorPos.y); origem = Qt.point(w.frameGeometry.x, w.frameGeometry.y);
        segue();
    }
    function segue() {
        if (!janela) return;
        const p = KWin.Workspace.cursorPos, f = janela.frameGeometry, mexeu = p.x !== inicio.x || p.y !== inicio.y;
        toque = !mexeu && (toque || Math.abs(f.x - origem.x) + Math.abs(f.y - origem.y) > 3);
        const saida = (!toque && KWin.Workspace.screenAt(p)) || janela.output, g = saida.geometry;
        if (g.x !== tela.x || g.y !== tela.y || g.width !== tela.width || g.height !== tela.height) tela = Qt.rect(g.x, g.y, g.width, g.height);
        const u = KWin.Workspace.clientArea(KWin.Workspace.MaximizeArea, saida, KWin.Workspace.currentDesktop);
        util = Qt.rect(u.x, u.y, u.width, u.height);
        if (toque) { // o ponto e o meio da barra de titulo; com o painel aberto ele anda mais que o dedo, para alcancar as pontas
            const meioX = f.x + f.width / 2 - g.x, borda = painel.x + 14;
            const x = aberto ? cursor.x + (meioX - passoX) * 1.6 : meioX;
            cursor = Qt.point(aberto ? Math.max(borda, Math.min(tela.width - borda, x)) : x, f.y - g.y + 16);
            passoX = meioX;
        } else cursor = Qt.point(p.x - g.x, p.y - g.y);
        const meio = Math.abs(cursor.x - tela.width / 2), folga = aberto ? 60 : 0;
        aberto = (mexeu || toque) && cursor.y < painel.topo + painel.height * (aberto ? 1 : .6) + folga && meio < painel.width / 2 + 40 + folga;
        let d = -1, c = -1;
        if (aberto) {
            for (let i = 0; i < desenhos.count && d < 0; i++) {
                const um = desenhos.itemAt(i), x = cursor.x - painel.x - fila.x - um.x, y = cursor.y - painel.topo - fila.y - um.y;
                if (x < -4 || y < -10 || x > um.width + 4 || y > um.height + 10) continue;
                const fx = Math.min(.999, Math.max(0, x / um.width)), fy = Math.min(.999, Math.max(0, y / um.height));
                d = i; c = Divisoes.LISTA[i].celulas.findIndex(r => fx >= r[0] && fx < r[0] + r[2] && fy >= r[1] && fy < r[1] + r[3]);
            }
        }
        if (c < 0) d = -1;
        divisao = d; celula = c;
    }
    function terminou(w) {
        if (w !== janela) return;
        const id = String(w.internalId), escolheu = celula >= 0, r = escolheu ? lugar(divisao, celula) : null, antes = tamanhos[id], dedo = toque;
        larga();
        if (escolheu) {
            if (!antes) tamanhos[id] = inicial || { w: w.frameGeometry.width, h: w.frameGeometry.height };
            w.setMaximize(false, false);
            w.frameGeometry = r;
        } else if (antes) { // saiu do encaixe: volta ao tamanho que tinha
            delete tamanhos[id];
            const g = w.frameGeometry;
            if (!w.tile && w.maximizeMode === 0) {
                const p = KWin.Workspace.cursorPos, parte = dedo ? .5 : (p.x - g.x) / Math.max(1, g.width);
                w.frameGeometry = Qt.rect(Math.round((dedo ? g.x + g.width / 2 : p.x) - parte * antes.w), g.y, antes.w, antes.h);
            }
        }
    }
    property var inicial: null
    function larga() {
        if (janela) janela.opacity = opacidadeAntes;
        janela = null; aberto = false; divisao = celula = -1;
    }
    // a miniatura e um retrato: tira a foto primeiro e so depois esconde a janela (escondida, ela sairia vazia)
    onMiniaturaChanged: if (miniatura) esconde.restart(); else { esconde.stop(); if (janela) janela.opacity = opacidadeAntes; }
    property Timer esconde: Timer { interval: 40; onTriggered: if (raiz.miniatura) raiz.janela.opacity = 0 }

    function cuida(w) {
        if (!w || !w.normalWindow) return;
        w.interactiveMoveResizeStarted.connect(() => { inicial = w.maximizeMode ? null : { w: w.frameGeometry.width, h: w.frameGeometry.height }; comecou(w); });
        w.interactiveMoveResizeStepped.connect(() => { if (w === janela) segue(); });
        w.interactiveMoveResizeFinished.connect(() => terminou(w));
        w.closed.connect(() => { if (w === janela) { janela = null; aberto = false; } delete tamanhos[String(w.internalId)]; });
    }
    Component.onCompleted: { for (const w of KWin.Workspace.windows) cuida(w); }
    Component.onDestruction: larga()
    property Connections liga: Connections {
        target: KWin.Workspace
        function onWindowAdded(w) { raiz.cuida(w); }
        function onCursorPosChanged() { raiz.segue(); }
    }

    property Window camada: Window {
        id: folha
        title: "TuxTiles"
        visible: raiz.janela !== null && raiz.tela.width > 0
        flags: Qt.BypassWindowManagerHint | Qt.FramelessWindowHint | Qt.WindowTransparentForInput | Qt.WindowDoesNotAcceptFocus | Qt.WindowStaysOnTopHint
        color: "transparent"
        x: raiz.tela.x; y: raiz.tela.y; width: raiz.tela.width; height: raiz.tela.height

        // onde ela vai cair
        Rectangle {
            readonly property rect alvo: raiz.celula >= 0 ? raiz.lugar(raiz.divisao, raiz.celula) : Qt.rect(0, 0, 0, 0)
            property rect ultimo: Qt.rect(0, 0, 0, 0)
            onAlvoChanged: if (alvo.width > 0) ultimo = alvo
            x: ultimo.x - raiz.tela.x + 6; y: ultimo.y - raiz.tela.y + 6; width: Math.max(0, ultimo.width - 12); height: Math.max(0, ultimo.height - 12)
            radius: 12; color: "#59a9b8c9"; border.color: "#b3dfe8f2"; border.width: 1
            opacity: raiz.celula >= 0 ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 130 } }
            Behavior on x { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
            Behavior on y { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
            Behavior on width { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
            Behavior on height { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
        }

        // o risco: diz que o painel esta ali
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: raiz.aberto ? -8 : 6; width: painel.width * .8; height: 5; radius: 2.5
            color: "#a6c3ccd6"; border.color: "#40000000"; border.width: 1
            Behavior on y { NumberAnimation { duration: 140 } }
        }

        Rectangle {
            id: painel
            readonly property real topo: 14
            readonly property real celulaL: Math.min(96, (raiz.tela.width * .94 - 12) / Divisoes.LISTA.length - 10)
            width: Divisoes.LISTA.length * (celulaL + 10) - 10 + 24; height: Math.round(celulaL * .64) + 24
            anchors.horizontalCenter: parent.horizontalCenter
            y: raiz.aberto ? topo : -height - 10
            radius: 12; color: "#e6353c45"; border.color: "#66aab6c3"; border.width: 1
            Behavior on y { NumberAnimation { duration: 170; easing.type: Easing.OutCubic } }
            Row {
                id: fila
                x: 12; y: 12; spacing: 10
                Repeater {
                    id: desenhos
                    model: Divisoes.LISTA
                    Item {
                        id: desenho
                        required property int index
                        required property var modelData
                        width: painel.celulaL; height: Math.round(width * .64)
                        Repeater {
                            model: desenho.modelData.celulas
                            Rectangle {
                                required property int index
                                required property var modelData
                                readonly property bool acesa: raiz.divisao === desenho.index && raiz.celula === index
                                x: modelData[0] * desenho.width + 1; y: modelData[1] * desenho.height + 1
                                width: modelData[2] * desenho.width - 2; height: modelData[3] * desenho.height - 2
                                radius: 4; color: acesa ? "#3daee9" : "#5c7d8a98"; border.color: acesa ? "#d9f1ff" : "#99c9d3dd"; border.width: 1
                                Behavior on color { ColorAnimation { duration: 90 } }
                            }
                        }
                    }
                }
            }
        }

        KWin.WindowThumbnail { id: viva; width: mini.width; height: mini.height; wId: raiz.janela ? raiz.janela.internalId : "" }
        // a janela, pequena, presa ao cursor
        Item {
            id: mini
            readonly property real razao: raiz.janela ? raiz.janela.frameGeometry.height / Math.max(1, raiz.janela.frameGeometry.width) : .6
            width: 160; height: Math.min(130, Math.round(160 * razao))
            x: raiz.cursor.x - width / 2; y: raiz.cursor.y + 22
            opacity: raiz.miniatura ? .95 : 0
            Behavior on opacity { NumberAnimation { duration: 90 } }
            ShaderEffectSource { anchors.fill: parent; sourceItem: viva; hideSource: true; live: !raiz.miniatura }
        }
    }
}
