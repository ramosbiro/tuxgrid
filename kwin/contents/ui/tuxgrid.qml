// TuxGrid no KWin: um risco no topo ao arrastar; perto dele desce o painel das divisoes; soltou na celula, a janela vai para la.
// Encaixadas, as janelas ficam grudadas: puxar a borda de uma leva as vizinhas.
import QtQuick
import QtQml
import QtCore
import QtQuick.Effects
import QtQuick.Shapes
import QtQuick.Window
import org.kde.kwin as KWin
import org.kde.kirigami as Kirigami

QtObject {  // nao pode ser Item: a janela de dentro ficaria presa a um pai invisivel e nunca apareceria
    id: raiz
    readonly property var todas: [{"id": "2-colunas", "celulas": [[0, 0, 0.5, 1], [0.5, 0, 0.5, 1]]}, {"id": "2-colunas-larga", "celulas": [[0, 0, 0.666667, 1], [0.666667, 0, 0.333333, 1]]}, {"id": "2-colunas-larga-direita", "celulas": [[0, 0, 0.333333, 1], [0.333333, 0, 0.666667, 1]]}, {"id": "1-mais-2", "celulas": [[0, 0, 0.5, 1], [0.5, 0, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]]}, {"id": "2-mais-1", "celulas": [[0, 0, 0.5, 0.5], [0, 0.5, 0.5, 0.5], [0.5, 0, 0.5, 1]]}, {"id": "2-em-cima", "celulas": [[0, 0, 0.5, 0.5], [0.5, 0, 0.5, 0.5], [0, 0.5, 1, 0.5]]}, {"id": "2-embaixo", "celulas": [[0, 0, 1, 0.5], [0, 0.5, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]]}, {"id": "4-partes", "celulas": [[0, 0, 0.5, 0.5], [0.5, 0, 0.5, 0.5], [0, 0.5, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]]}, {"id": "3-colunas", "celulas": [[0, 0, 0.333333, 1], [0.333333, 0, 0.333334, 1], [0.666667, 0, 0.333333, 1]]}, {"id": "3-colunas-centro", "celulas": [[0, 0, 0.25, 1], [0.25, 0, 0.5, 1], [0.75, 0, 0.25, 1]]}, {"id": "3-colunas-lados", "celulas": [[0, 0, 0.375, 1], [0.375, 0, 0.25, 1], [0.625, 0, 0.375, 1]]}, {"id": "2-linhas", "celulas": [[0, 0, 1, 0.5], [0, 0.5, 1, 0.5]]}, {"id": "3-linhas", "celulas": [[0, 0, 1, 0.333333], [0, 0.333333, 1, 0.333334], [0, 0.666667, 1, 0.333333]]}, {"id": "6-partes", "celulas": [[0, 0, 0.333333, 0.5], [0.333333, 0, 0.333334, 0.5], [0.666667, 0, 0.333333, 0.5], [0, 0.5, 0.333333, 0.5], [0.333333, 0.5, 0.333334, 0.5], [0.666667, 0.5, 0.333333, 0.5]]}] // gerado por gerar.sh a partir de nucleo/divisoes.json
    readonly property var padrao: ({"painel": "#353c45", "painel_o": 90, "painel_b": "#aab6c3", "painel_bo": 40, "painel_l": 1, "painel_r": 16, "painel_v": 0, "tamanho": 88, "card": "#ffffff", "card_o": 0, "card_b": "#aab6c3", "card_bo": 0, "card_l": 1, "card_r": 9, "celula": "#7d8a98", "celula_o": 36, "celula_b": "#c9d3dd", "celula_bo": 60, "celula_l": 1, "celula_r": 6, "acesa": "#3daee9", "acesa_o": 100, "acesa_b": "#d9f1ff", "acesa_bo": 100, "alvo": "#a9b8c9", "alvo_o": 35, "alvo_b": "#dfe8f2", "alvo_bo": 70, "alvo_l": 1, "alvo_r": 16, "alvo_v": 0, "grade": "#101317", "grade_o": 100, "grade_b": "#aab6c3", "grade_bo": 40, "grade_l": 1, "grade_r": 16, "grade_v": 0, "acao": "#152229", "acao_b": "#4cb4eb", "acao_l": 1, "segue": 1, "risco": "#c3ccd6", "risco_o": 65, "fora": []}) // gerado: nucleo/aparencia.json
    // ---- a aparencia: o que a pessoa escolheu no programa, por cima do padrao. Fica em kwinrc, grupo Script-tuxgrid
    property var v: padrao
    readonly property var divisoes: { const f = v.fora || [], d = todas.filter(m => f.indexOf(m.id) < 0); return d.length ? d : todas; }
    property Ajuste ajuste: Ajuste {}
    function aparencia() {
        let dela = {};
        try { dela = JSON.parse(ajuste.le("Aparencia") || "{}"); } catch (e) {}
        const n = {};
        for (const k in padrao) n[k] = typeof dela[k] === typeof padrao[k] && dela[k] !== null ? dela[k] : padrao[k];
        if (n.segue) { const m = modoDele(); if (m) Object.assign(n, doModo(m, papel())); }
        if (JSON.stringify(n) !== JSON.stringify(v)) { encerra(); if (janela) larga(); v = n; }
    }
    // segue: gerado de nucleo/segue.js
    function doModo(m, papel) {
        const e = c => /^#[0-9a-f]{6}$/i.test(c || ""), num = (v, falta) => typeof v === "number" ? v : falta, lim = (v, a, b) => Math.max(a, Math.min(b, Math.round(v)));
        const rgb = c => [1, 3, 5].map(i => parseInt(c.slice(i, i + 2), 16)), hexa = l => "#" + l.map(x => Math.max(0, Math.min(255, Math.round(x))).toString(16).padStart(2, "0")).join("");
        const folha = e(m.folder) ? m.folder : "#3daee9", tom = e(m.tint) ? m.tint : folha, dona = e(m.tint) ? m.tint : e(m.border) ? m.border : folha;
        const claro = m.scheme === "light" || !m.scheme && m.base === "light";
        const [r, g, b] = rgb(tom).map(x => x / 255), alto = Math.max(r, g, b), baixo = Math.min(r, g, b), d = alto - baixo, meio = (alto + baixo) / 2;
        const h = !d ? 0 : alto === r ? ((g - b) / d + 6) % 6 : alto === g ? (b - r) / d + 2 : (r - g) / d + 4, s = !d ? 0 : d / (1 - Math.abs(2 * meio - 1)), cinza = s < .16;
        const cor = (l, sat) => { const a = sat * Math.min(l, 1 - l); return hexa([0, 8, 4].map(n => { const k = (n + h * 2) % 12; return 255 * (l - a * Math.max(-1, Math.min(k - 3, 9 - k, 1))); })); };
        const base = claro ? [255, 255, 255] : [8, 9, 11], parte = claro ? .13 : .16;
        const fundo = m.paper === "auto" ? hexa(rgb(dona).map((x, i) => base[i] + (x - base[i]) * parte)) : e(m.paper) ? m.paper : e(papel) ? papel : claro ? "#f5f7fa" : "#101317";
        const dele = m.frame ? ["frame", "rim", "frame_o"] : m.hem ? ["hem", "hem_w", "hem_o"] : null, fio = dele && m[dele[0]];
        const cores = m.base === "light" ? [cor(.92, cinza ? .12 : .75), cor(.46, Math.min(s, .75))] : m.base === "dark" ? [cor(.12, cinza ? .1 : .32), cor(.62, Math.max(s, .1))] : [dona, (.299 * rgb(dona)[0] + .587 * rgb(dona)[1] + .114 * rgb(dona)[2]) > 150 ? "#14181d" : "#ffffff"];
        if (m.base !== "colorful" && e(m.border)) cores[1] = m.border;
        return { grade: fundo, grade_o: lim(num(m.air, 100), 0, 100), grade_b: fio === "auto" ? dona : e(fio) ? fio : "#aab6c3", grade_bo: fio === "none" ? 0 : dele ? lim(num(m[dele[2]], 100), 0, 100) : 40,
            grade_l: dele ? lim(num(m[dele[1]], 1), 0, 6) : 1, grade_r: lim(num(m.curve, 16), 0, 28), grade_v: lim(num(m.glass, 0), 0, 100), acao: cores[0], acao_b: cores[1], acao_l: 1 };
    }
    // segue: fim
    property Component leitor: Component { TextEdit { visible: false; textFormat: TextEdit.PlainText } }
    // so num Qt 6.7 ou mais novo; antes disso nao sai nada, e vale a aparencia propria
    function arquivo(nome) {
        const le = leitor.createObject(menuBorda.contentItem);  // um novo a cada vez: o mesmo nao le de novo o mesmo arquivo
        try { le.textDocument.source = StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/" + nome; return le.text; } catch (e) { return ""; } finally { le.destroy(); }
    }
    // o modo que o TuxStyle vestiu no sistema, ou nada
    function modoDele() {
        try {
            const c = JSON.parse(arquivo("tuxstyle/config.json")), m = c.worn !== undefined ? c.worn : c.before && Object.keys(c.before).length ? c.mode : null;
            return m && m.base ? m : null;
        } catch (e) { return null; }
    }
    // a cor das janelas no esquema de cores em uso
    function papel() {
        const p = /\[Colors:Window\]\s*\n(?:(?!\[)[^\n]*\n)*?BackgroundNormal=(\d+),(\d+),(\d+)/.exec(arquivo("kdeglobals"));
        return p ? "#" + p.slice(1, 4).map(x => Math.min(255, +x).toString(16).padStart(2, "0")).join("") : "";
    }
    function tinta(c) { c = Qt.color(c); return .299 * c.r + .587 * c.g + .114 * c.b < .55 ? "#eef2f6" : "#14181d"; }
    function cor(qual, opaco) { const c = Qt.color(v[qual]); return Qt.rgba(c.r, c.g, c.b, v[opaco] / 100); }
    readonly property bool escuro: { const c = Qt.color(v.grade); return .299 * c.r + .587 * c.g + .114 * c.b < .55; }  // para o que esta escrito na grade
    property Connections ajustes: Connections { target: KWin.Options; function onConfigChanged() { raiz.aparencia(); } }

    // o vidro: um retrato vivo do que esta atras desta parte da tela, levemente desfocado e com os mesmos cantos
    component Vidro: Item {
        id: vidro
        property rect parte: Qt.rect(0, 0, 0, 0)  // na tela
        property real forca: 0
        property real raio: 0
        property bool ligado: true
        readonly property bool usa: ligado && forca > 0 && parte.width > 0
        property var atras: []
        // do fundo para a frente, so o que aparece ali; a que esta sendo arrastada, nao
        function olha() {
            const a = [], d = KWin.Workspace.currentDesktop;
            for (const w of usa ? KWin.Workspace.stackingOrder : []) {
                const g = w.frameGeometry;
                if (w === raiz.janela || w.caption === "TuxGrid" && !String(w.resourceClass) || w.minimized || w.deleted || !(w.normalWindow || w.dialog || w.desktopWindow || w.dock) || !w.onAllDesktops && w.desktops.indexOf(d) < 0) continue;
                if (g.x < parte.x + parte.width && g.x + g.width > parte.x && g.y < parte.y + parte.height && g.y + g.height > parte.y) a.push(w);
            }
            if (a.length !== atras.length || a.some((w, i) => w !== atras[i])) atras = a;
        }
        onUsaChanged: olha()
        onParteChanged: olha()
        Item {
            id: cena
            anchors.fill: parent; clip: true; visible: false
            layer.enabled: vidro.usa
            Repeater {
                model: vidro.atras
                KWin.WindowThumbnail {
                    required property var modelData
                    x: modelData.frameGeometry.x - vidro.parte.x; y: modelData.frameGeometry.y - vidro.parte.y
                    width: modelData.frameGeometry.width; height: modelData.frameGeometry.height; wId: modelData.internalId
                }
            }
        }
        Rectangle { id: forma; anchors.fill: parent; radius: vidro.raio; visible: false; layer.enabled: vidro.usa }
        MultiEffect {
            anchors.fill: parent; visible: vidro.usa; source: cena
            autoPaddingEnabled: false; blurEnabled: true; blurMax: 48; blur: .15 + vidro.forca / 100 * .85
            maskEnabled: true; maskSource: forma; maskThresholdMin: .5; maskSpreadAtMin: 1
        }
    }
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
    // o KWin poe a janela em "dedo menos fracao x tamanho": quando o tamanho muda no meio do arrasto, o salto dela conta onde o dedo pegou
    property var agarrou: null            // a fracao da janela em que o dedo esta: { x, y }, ou nada enquanto nao se sabe
    property var passo: null           // a geometria do passo anterior
    property var encolhida: null       // o tamanho a devolver: com o painel aberto a janela, escondida, diminui para revelar o dedo
    function descobre(g) {
        const a = passo; passo = Qt.rect(g.x, g.y, g.width, g.height);
        if (!a || agarrou || Math.abs(a.width - g.width) < 60) return;
        const x = (a.x - g.x) / (g.width - a.width), dh = g.height - a.height, y = Math.abs(dh) < 60 ? 0 : (a.y - g.y) / dh;
        agarrou = { x: Math.max(0, Math.min(1, x)), y: Math.max(0, Math.min(y, 40 / Math.max(1, g.height))) };
    }
    function encolhe() {
        const f = janela.frameGeometry;
        if (!toque || agarrou || encolhida || f.width < 240) return;
        encolhida = { w: f.width, h: f.height };
        janela.frameGeometry = Qt.rect(f.x, f.y, Math.round(f.width / 2), Math.round(f.height / 2));
    }
    function devolve(w) {
        const t = encolhida, f = w.frameGeometry; encolhida = null;
        if (t && !w.maximizeMode) w.frameGeometry = Qt.rect(Math.round(f.x + (agarrou ? agarrou.x : .5) * (f.width - t.w)), f.y, t.w, t.h);
    }
    property var tamanhos: ({})        // o tamanho que cada janela tinha antes de encaixar
    property bool dentro: false        // o ponteiro, ou o dedo, esta em cima do painel: so ai a janela vira miniatura
    readonly property bool miniatura: aberto && dentro && janela !== null

    property var celulas: ({})         // a celula em que cada janela encaixou, em fracoes da tela
    function lugar(d, c) {
        const r = d >= 0 ? raiz.divisoes[d].celulas[c] : undefined;
        if (!r) return Qt.rect(0, 0, 0, 0); // no meio da troca de uma divisao para outra
        const x = linha(r, 0, 0), y = linha(r, 1, 0);
        return semCobrir(Qt.rect(x, y, linha(r, 0, 1) - x, linha(r, 1, 1) - y));
    }
    // modelos misturados: por qual lado a vizinha w entra no lugar p (parte dentro, parte fora), e se ela pode encolher ate a beirada dele.
    // Quem esta toda dentro do lugar, ou o atravessa, fica como esta
    function invade(w, p) {
        const g = [pontas(w.frameGeometry, 0), pontas(w.frameGeometry, 1)];
        if ([0, 1].some(e => g[e][1] <= p[e][0] + 2 || g[e][0] >= p[e][1] - 2)) return null; // nao se tocam
        let melhor = null;
        for (const e of [0, 1]) for (const fim of [0, 1]) {
            const fora = fim ? g[e][1] - p[e][1] : p[e][0] - g[e][0], dentro = fim ? p[e][1] - g[e][0] : g[e][1] - p[e][0], tam = p[e][1] - p[e][0];
            if (fora <= 2 || dentro > tam + 2) continue;
            const menor = Math.max(e ? 80 : 120, e ? w.minSize.height : w.minSize.width);
            if (!melhor || dentro / tam < melhor.parte) melhor = { e: e, fim: fim, borda: Math.round(fim ? g[e][0] : g[e][1]), parte: dentro / tam, sobra: tam - dentro, cede: fora >= menor };
        }
        return melhor;
    }
    // so quando a vizinha nao pode encolher e que o lugar comeca onde ela termina
    function semCobrir(q) {
        const p = [pontas(q, 0), pontas(q, 1)];
        for (const w of vizinhas) {
            const m = invade(w, p);
            if (m && !m.cede && m.parte <= .45 && m.sobra >= 160) p[m.e][m.fim] = m.borda;
        }
        return Qt.rect(p[0][0], p[1][0], p[0][1] - p[0][0], p[1][1] - p[1][0]);
    }
    // a janela acabou de encaixar em q (celula r): as que ja estavam ali encolhem ate a beirada dela
    function ajusta(quais, q, r) {
        const p = [pontas(q, 0), pontas(q, 1)];
        for (const w of quais) {
            const m = invade(w, p);
            if (!m || !m.cede) continue;
            const n = [pontas(w.frameGeometry, 0), pontas(w.frameGeometry, 1)], id = String(w.internalId), c = celulas[id] ? celulas[id].slice() : null;
            n[m.e][m.fim ? 0 : 1] = p[m.e][m.fim];
            poe(w, n);
            if (!c) continue;
            const ate = c[m.e] + c[m.e + 2];
            if (m.fim) { c[m.e] = r[m.e] + r[m.e + 2]; c[m.e + 2] = ate - c[m.e]; } else c[m.e + 2] = r[m.e] - c[m.e];
            celulas[id] = c;
        }
    }
    // onde fica um lado da celula (eixo 0 = x, 1 = y; fim 0 = comeco, 1 = fim). Se uma janela encaixada ja levou essa linha
    // para outro ponto, vale o ponto dela: com a da esquerda em 60%, a da direita entra nos 40% que sobraram
    function linha(r, eixo, fim) {
        const fr = r[eixo] + fim * r[eixo + 2], u0 = eixo ? util.y : util.x, tam = eixo ? util.height : util.width, padrao = Math.round(u0 + fr * tam);
        if (fr < .002 || fr > .998) return padrao;
        const o = 1 - eixo;
        for (const w of vizinhas) {
            const q = celulas[String(w.internalId)], g = w.frameGeometry;
            if (!q || q[o] > r[o] + r[o + 2] + .002 || q[o] + q[o + 2] < r[o] - .002) continue;
            const a = eixo ? g.y : g.x, b = a + (eixo ? g.height : g.width);
            const v = Math.abs(q[eixo] - fr) < .002 ? a : Math.abs(q[eixo] + q[eixo + 2] - fr) < .002 ? b : NaN;
            // a linha nao pode passar para fora da celula, nem deixa-la estreita demais
            if (v > u0 + (r[eixo] + (fim ? 0 : -1)) * tam + 160 && v < u0 + (r[eixo] + r[eixo + 2] + (fim ? 1 : 0)) * tam - 160 && v > u0 + 160 && v < u0 + tam - 160) return Math.round(v);
        }
        return padrao;
    }
    property var vizinhas: []          // as encaixadas que aparecem nesta tela, da frente para o fundo
    function mesmoLugar(w, saida, ateMaximizada) {
        return serve(w) && !w.minimized && (ateMaximizada || w.maximizeMode !== 3) && w.output === saida
            && (w.onAllDesktops || w.desktops.indexOf(KWin.Workspace.currentDesktop) >= 0)
            && (w.activities.length === 0 || w.activities.indexOf(KWin.Workspace.currentActivity) >= 0);
    }
    // movida depois por atalho ou por outro programa, ja nao encosta nas beiradas da tela que a celula dela tocava
    function aindaEncaixada(w, g) {
        const q = celulas[String(w.internalId)];
        if (!q) return false;
        const perto = (a, b) => Math.abs(a - b) <= 3;
        return (q[0] > .002 || perto(g.x, util.x)) && (q[1] > .002 || perto(g.y, util.y))
            && (q[0] + q[2] < .998 || perto(g.x + g.width, util.x + util.width)) && (q[1] + q[3] < .998 || perto(g.y + g.height, util.y + util.height));
    }
    function acha(saida) {
        const vistas = [], frente = [], pilha = KWin.Workspace.stackingOrder;
        for (let i = pilha.length - 1; i >= 0; i--) {
            const w = pilha[i];
            if (w === janela || !mesmoLugar(w, saida)) continue;
            const g = w.frameGeometry;
            if (frente.some(f => f.x <= g.x + 2 && f.y <= g.y + 2 && f.x + f.width >= g.x + g.width - 2 && f.y + f.height >= g.y + g.height - 2)) continue; // toda coberta
            frente.push(g); if (aindaEncaixada(w, g)) vistas.push(w);
        }
        vizinhas = vistas;
    }

    // ---- bordas juntas: puxar a borda de uma janela leva todas as que encostam nela ----
    property var puxada: null          // { w, g: como era, alvo, lados: { left/right/top/bottom: { x0, min, max, membros } } }
    readonly property real encosto: 3  // ate esta distancia as bordas contam como grudadas
    function pontas(g, eixo) { return eixo ? [g.y, g.y + g.height] : [g.x, g.x + g.width]; }
    function agarra(w) {
        puxada = null; antesDePuxar = null;
        if (!serve(w)) return;
        antesDePuxar = { w: w, g: Qt.rect(w.frameGeometry.x, w.frameGeometry.y, w.frameGeometry.width, w.frameGeometry.height) };
        const saida = w.output, u = KWin.Workspace.clientArea(KWin.Workspace.MaximizeArea, saida, KWin.Workspace.currentDesktop), todas = [];
        for (const v of KWin.Workspace.stackingOrder) {
            if (v === w || !mesmoLugar(v, saida) || (w.tile && v.tile)) continue; // as encaixadas pelo proprio KWin ele mesmo leva
            const g = v.frameGeometry; todas.push({ w: v, g: Qt.rect(g.x, g.y, g.width, g.height) });
        }
        const f = w.frameGeometry, eu = { w: w, g: Qt.rect(f.x, f.y, f.width, f.height) }, lados = {};
        let algum = false;
        for (const [nome, eixo, fim] of [["left", 0, 0], ["right", 0, 1], ["top", 1, 0], ["bottom", 1, 1]]) {
            const x0 = pontas(eu.g, eixo)[fim], b = pontas(u, eixo);
            if (Math.abs(x0 - b[0]) <= encosto || Math.abs(x0 - b[1]) <= encosto) continue; // a beira da tela nao leva ninguem
            const [membros, resto] = naMesmaLinha(eu, todas, eixo, fim, x0);
            // vale quem esta do outro lado da linha ou ao lado, na mesma linha; a que so esta por tras da janela nao conta
            const meu = pontas(eu.g, 1 - eixo);
            if (!membros.some(m => { const q = pontas(m.j.g, 1 - eixo); return m.fim !== fim || q[0] >= meu[1] - encosto || q[1] <= meu[0] + encosto; })) continue;
            if (sozinha(x0, eixo, membros, resto, pontas(u, 1 - eixo))) continue;
            let min = b[0], max = b[1];
            for (const m of membros) {
                const p = pontas(m.j.g, eixo), menor = Math.max(eixo ? 80 : 120, eixo ? m.j.w.minSize.height : m.j.w.minSize.width);
                if (m.fim) min = Math.max(min, Math.min(x0, p[0] + menor)); else max = Math.min(max, Math.max(x0, p[1] - menor));
            }
            lados[nome] = { eixo: eixo, fim: fim, x0: x0, min: min, max: max, membros: membros.slice(1) }; algum = true;
        }
        if (algum) puxada = { w: w, g: eu.g, alvo: eu.g, lados: lados };
    }
    function naMesmaLinha(eu, todas, eixo, fim, x0) {
        const membros = [{ j: eu, fim: fim }], resto = todas.slice();
        for (let i = 0; i < membros.length; i++) { // quem encosta em quem ja esta na linha tambem entra
            const m = pontas(membros[i].j.g, 1 - eixo);
            for (let k = resto.length - 1; k >= 0; k--) {
                const p = pontas(resto[k].g, eixo), q = pontas(resto[k].g, 1 - eixo), lado = Math.abs(p[0] - x0) <= encosto ? 0 : Math.abs(p[1] - x0) <= encosto ? 1 : -1;
                if (lado < 0 || q[0] > m[1] + encosto || q[1] < m[0] - encosto) continue;
                membros.push({ j: resto[k], fim: lado }); resto.splice(k, 1);
            }
        }
        return [membros, resto];
    }
    // pegou perto da ponta da linha: muda so esta janela. No resto da linha, todas juntas
    function sozinha(x0, eixo, membros, resto, tela) {
        const c = KWin.Workspace.cursorPos, longe = eixo ? c.y : c.x, onde = eixo ? c.x : c.y;
        if (Math.abs(longe - x0) > 40) return false; // com o dedo o cursor esta em outro lugar: juntas
        let a = Infinity, b = -Infinity;
        for (const m of membros) { const q = pontas(m.j.g, 1 - eixo); a = Math.min(a, q[0]); b = Math.max(b, q[1]); }
        const zona = Math.max(40, Math.min(140, (b - a) * .15)), ponta = onde < a + zona ? a : onde > b - zona ? b : NaN;
        if (isNaN(ponta)) return false;
        if (Math.abs(ponta - tela[0]) <= encosto || Math.abs(ponta - tela[1]) <= encosto) return true;
        // a linha termina em outra janela encaixada: ali e um cruzamento, e tudo anda junto
        return !resto.some(v => { const p = pontas(v.g, eixo), q = pontas(v.g, 1 - eixo);
            return x0 >= p[0] - encosto && x0 <= p[1] + encosto && (Math.abs(q[0] - ponta) <= encosto || Math.abs(q[1] - ponta) <= encosto); });
    }
    function leva(alvo) {
        if (!puxada) return null;
        puxada.alvo = Qt.rect(alvo.x, alvo.y, alvo.width, alvo.height);
        const novas = new Map(), certo = [pontas(alvo, 0), pontas(alvo, 1)];
        for (const nome in puxada.lados) {
            const l = puxada.lados[nome], agora = pontas(alvo, l.eixo)[l.fim];
            if (Math.abs(agora - l.x0) < .5 && !l.mexeu) continue;
            l.mexeu = true;
            const v = Math.max(l.min, Math.min(l.max, agora)); certo[l.eixo][l.fim] = v;
            for (const m of l.membros) {
                if (!novas.has(m.j)) novas.set(m.j, [pontas(m.j.g, 0), pontas(m.j.g, 1)]);
                novas.get(m.j)[l.eixo][m.fim] = v;
            }
        }
        novas.forEach((n, j) => { if (j.w && !j.w.deleted) { if (j.w.tile) j.w.tile = null; poe(j.w, n); } });
        return certo;
    }
    function poe(w, n) {
        const g = w.frameGeometry, x = n[0][0], y = n[1][0], l = n[0][1] - x, a = n[1][1] - y;
        if (Math.abs(g.x - x) + Math.abs(g.y - y) + Math.abs(g.width - l) + Math.abs(g.height - a) > .4) w.frameGeometry = Qt.rect(x, y, l, a);
    }
    // borda solta perto da linha de uma vizinha: encosta nela, para as duas voltarem a andar juntas
    property var antesDePuxar: null
    readonly property real ima: 14
    function imanta(w, certo, juntas) {
        const era = antesDePuxar; antesDePuxar = null;
        if (!era || era.w !== w || !serve(w) || w.tile || w.maximizeMode) return;
        const g = w.frameGeometry, n = certo || [pontas(g, 0), pontas(g, 1)], v = KWin.Workspace.stackingOrder.filter(o => o !== w && mesmoLugar(o, w.output));
        for (const eixo of [0, 1]) for (const fim of [0, 1]) {
            if (juntas && juntas[eixo ? (fim ? "bottom" : "top") : (fim ? "right" : "left")]) continue; // ja andou com as vizinhas
            if (Math.abs(n[eixo][fim] - pontas(era.g, eixo)[fim]) < 1) continue; // esta borda ninguem mexeu
            let perto = ima, onde = NaN;
            for (const o of v) {
                const q = pontas(o.frameGeometry, 1 - eixo), m = n[1 - eixo];
                if (q[0] > m[1] + ima || q[1] < m[0] - ima) continue;
                for (const l of pontas(o.frameGeometry, eixo)) if (Math.abs(l - n[eixo][fim]) <= perto) { perto = Math.abs(l - n[eixo][fim]); onde = l; }
            }
            if (!isNaN(onde)) n[eixo][fim] = onde;
        }
        poe(w, n);
    }
    function solta(w) {
        if (!puxada || puxada.w !== w) { imanta(w); return; }
        const juntas = puxada.lados, certo = leva(puxada.alvo); // se a vizinha chegou ao tamanho minimo, a borda volta ate onde ela alcanca
        puxada = null;
        if (!w.tile) { poe(w, certo); imanta(w, certo, juntas); }
    }

    // ---- a borda em destaque: com o ponteiro nela a linha acende e mostra o pegador, com tres pontos, no meio. Segurar e arrastar,
    // em qualquer lugar da linha, leva a borda; as acoes so abrem com um clique no pegador ----
    property var marcada: null         // a faixa acesa, a que o pegador pertence
    property bool temAcoes: false
    property bool levando: false       // a borda esta sendo arrastada
    property var cruzes: []            // os cruzamentos nas pontas da faixa acesa: o botao deles aparece junto
    property Timer demora: Timer { interval: 90; onTriggered: if (raiz.livre() && !raiz.comDedo && raiz.faixas.length === 1) raiz.acende(raiz.faixas[0]) }  // so passou por cima: nao acende
    function centro(f) { const m = f.quatro ? f.y0 : (f.y0 + f.y1) / 2; return f.eixo ? Qt.point(m, f.x0) : Qt.point(f.x0, m); }
    function comprido(f) { return f.quatro ? 28 : Math.max(36, Math.min(80, f.y1 - f.y0 - 8)); }
    // onde o clique vale. Logo abaixo de uma linha deitada, e nos cantos do cruzamento, ficam os botoes de minimizar, maximizar e fechar:
    // na estrela o clique vale so em cima dos riscos, em cruz, e o dedo pega mais da janela de cima do que do titulo da de baixo
    property var barras: []
    function areasPega(f) {
        const c = centro(f), acima = comDedo ? 14 : 5, abaixo = comDedo ? 6 : 5, lado = comDedo ? 10 : 5;
        if (f.quatro) return [Qt.rect(c.x - 26, c.y - acima, 52, acima + abaixo), Qt.rect(c.x - lado, c.y - 26, 2 * lado, 52)];
        const l = (comprido(f) + (comDedo ? 16 : 0)) / 2, g = comDedo ? 20 : 10;
        if (!f.eixo) return [Qt.rect(c.x - g, c.y - l, 2 * g, 2 * l)];
        const baixo = comDedo || (f.y1 - f.y0) / 2 - l < 110 ? abaixo : 10;  // numa janela estreita os botoes chegam perto do meio
        return [Qt.rect(c.x - l, c.y - (comDedo ? 16 : 10), 2 * l, (comDedo ? 16 : 10) + baixo)];
    }
    function noPegador(f, p) { return (f === marcada ? barras : areasPega(f)).some(r => p.x >= r.x && p.x <= r.x + r.width && p.y >= r.y && p.y <= r.y + r.height); }
    function acende(f) {
        if (!f || f.a.deleted || f.b.deleted) return;
        const vao = (l, e) => [Math.min(...l.map(m => pontas(m.j.g, e)[0])), Math.max(...l.map(m => pontas(m.j.g, e)[1]))];
        if (marcada !== f) { aparencia(); marcada = f; barras = areasPega(f); temAcoes = possiveis(f, centro(f)) !== null;
            cruzes = f.quatro ? [] : [f.y0, f.y1].map(m => noCruzamento(f.eixo ? Qt.point(m, f.x0) : Qt.point(f.x0, m), encosto + 1)).filter(c => c && possiveis(c, centro(c))).map(centro); }
        fios = [null, null];
        if (f.quatro) {
            const q = f.quatro, v = vao(linhaDe({ a: q[0], eixo: 0, x0: f.x0 }), 1), h = vao(linhaDe({ a: q[0], eixo: 1, x0: f.y0 }), 0);
            fio(q[0], 0, f.x0, v[0], v[1]); fio(q[0], 1, f.y0, h[0], h[1]);
        } else { const v = vao(linhaDe(f), 1 - f.eixo); fio(f.a, f.eixo, f.x0, v[0], v[1]); }
    }
    property var faixas: []            // [{ eixo, x0, y0, y1, a, b }]: a linha sob o ponteiro, com a janela antes e a depois dela. Com o dedo, todas
    property var faixa: null           // a que foi apertada
    property bool comDedo: false       // o ultimo gesto foi com o dedo: ele nao passa por cima antes de apertar, entao as faixas ficam prontas
    property var pegada: null          // { w, eixo, fim, x0, de: ponto ao apertar, andou }
    property var acoes: null           // { eixo, i, x0, f, a: [jan], b: [jan], ponto, meio, girar }
    property var fios: [null, null]    // por eixo: { p, a, b } na tela
    property bool aceso: false
    property rect telaFio: Qt.rect(0, 0, 0, 0)
    property Timer apaga: Timer { onTriggered: raiz.aceso = false }
    property Timer refaz: Timer { interval: 250; onTriggered: raiz.todasAsLinhas() }
    property Timer vigia: Timer { interval: 50; onTriggered: raiz.vigiaLinha() }
    function livre() { return !janela && !puxada && !pegada && !acoes && !oferta; }
    function vigiaLinha() {
        if (!livre()) return;
        const p = KWin.Workspace.cursorPos;
        if (!comDedo && aceso && marcada && faixas.length === 1 && faixas[0] === marcada && noPegador(marcada, p)) return apaga.stop();  // o pegador e mais largo que a linha
        const l = naLinha(p), n = noCruzamento(p, l ? 26 : 5) || l, f = faixas[0];  // em cima da linha, o botao redondo inteiro vale
        if (faixas.length > 1 || !n !== !f || n && f && (n.a !== f.a || n.b !== f.b || n.x0 !== f.x0 || n.y0 !== f.y0 || n.y1 !== f.y1 || !n.quatro !== !f.quatro)) faixas = n ? [n] : [];
        if (comDedo) return;
        if (!n) { demora.stop(); if (!apaga.running) some(220); }
        else if (!aceso || marcada !== faixas[0]) { if (!demora.running) demora.start(); }
        else apaga.stop();
    }
    function todasAsLinhas() {
        if (!comDedo || !livre()) return;
        const n = [], w = KWin.Workspace.stackingOrder.filter(v => serve(v) && mesmoLugar(v, v.output));
        for (const a of w) for (const b of w) for (const eixo of a === b ? [] : [0, 1]) {
            const x0 = pontas(a.frameGeometry, eixo)[1], q = pontas(a.frameGeometry, 1 - eixo), t = pontas(b.frameGeometry, 1 - eixo), m = (Math.max(q[0], t[0]) + Math.min(q[1], t[1])) / 2;
            if (Math.abs(pontas(b.frameGeometry, eixo)[0] - x0) > encosto || Math.min(q[1], t[1]) - Math.max(q[0], t[0]) < 40) continue;
            const l = naLinha(eixo ? Qt.point(m, x0) : Qt.point(x0, m));
            if (l && l.a === a && l.b === b) n.push(l);
        }
        // os cruzamentos por ultimo, para ficarem por cima das linhas
        for (const w1 of w) { const g = w1.frameGeometry, c = noCruzamento(Qt.point(g.x + g.width, g.y + g.height), 1); if (c && c.a === w1) n.push(c); }
        for (const f of n) f.tem = possiveis(f, centro(f)) !== null;
        faixas = n;
    }
    // as duas janelas da frente neste ponto se encostam nele?
    function naLinha(p) {
        const duas = [], pilha = KWin.Workspace.stackingOrder, d = KWin.Workspace.currentDesktop;
        for (let i = pilha.length - 1; i >= 0 && duas.length < 2; i--) {
            const w = pilha[i], g = w.frameGeometry;
            if (w.minimized || w.deleted || w.desktopWindow || w.caption === "TuxGrid" && !String(w.resourceClass) || p.x < g.x - 5 || p.x > g.x + g.width + 5 || p.y < g.y - 5 || p.y > g.y + g.height + 5) continue;
            if (!w.onAllDesktops && w.desktops.indexOf(d) < 0) continue;
            if (!mesmoLugar(w, w.output)) return null;
            duas.push(w);
        }
        if (duas.length < 2 || duas[0].output !== duas[1].output || (duas[0].tile && duas[1].tile)) return null;
        for (const eixo of [0, 1]) for (const [a, b] of [duas, [duas[1], duas[0]]]) {
            const x0 = pontas(a.frameGeometry, eixo)[1], v = eixo ? p.y : p.x, o = eixo ? p.x : p.y;
            if (Math.abs(pontas(b.frameGeometry, eixo)[0] - x0) > encosto || Math.abs(v - x0) > 5) continue;
            const q = pontas(a.frameGeometry, 1 - eixo), t = pontas(b.frameGeometry, 1 - eixo), y0 = Math.max(q[0], t[0]), y1 = Math.min(q[1], t[1]);
            if (o >= y0 && o <= y1) return { eixo: eixo, x0: x0, y0: y0, y1: y1, a: a, b: b };
        }
        return null;
    }
    // o ponto em que quatro janelas se encontram, a ate folga de p. quatro: [cima esquerda, cima direita, baixo esquerda, baixo direita]
    function noCruzamento(p, folga) {
        const pilha = KWin.Workspace.stackingOrder, q = [null, null, null, null], perto = (a, b, d) => Math.abs(a - b) <= d;
        let c = null;
        for (let k = 0; k < 4 && (!k || c); k++) for (let i = pilha.length - 1; i >= 0 && !q[k]; i--) {
            const w = pilha[i], g = w.frameGeometry, x = k % 2 ? g.x : g.x + g.width, y = k > 1 ? g.y : g.y + g.height;
            if (!(c ? perto(x, c.x, encosto) && perto(y, c.y, encosto) : perto(x, p.x, folga) && perto(y, p.y, folga)) || !serve(w) || !mesmoLugar(w, w.output) || k && w.output !== q[0].output) continue;
            q[k] = w; if (!k) c = Qt.point(x, y);
        }
        if (q.some(w => !w) || q.every(w => w.tile)) return null;
        // nada por cima delas neste ponto
        const d = KWin.Workspace.currentDesktop;
        for (let i = pilha.length - 1, vistas = 0; i >= 0 && vistas < 4; i--) {
            const w = pilha[i], g = w.frameGeometry;
            if (q.indexOf(w) >= 0) { vistas++; continue; }
            if (w.minimized || w.deleted || w.desktopWindow || w.caption === "TuxGrid" && !String(w.resourceClass) || !w.onAllDesktops && w.desktops.indexOf(d) < 0) continue;
            if (c.x >= g.x - 5 && c.x <= g.x + g.width + 5 && c.y >= g.y - 5 && c.y <= g.y + g.height + 5) return null;
        }
        return { eixo: 0, x0: c.x, y0: c.y, y1: c.y, a: q[0], b: q[1], quatro: q };
    }
    function fio(w, eixo, p, a, b) {
        const g = w.output.geometry, n = fios.slice();
        telaFio = Qt.rect(g.x, g.y, g.width, g.height);
        n[eixo] = { p: p, a: a, b: b }; fios = n; aceso = true; apaga.stop();
    }
    function some(tempo) { if (aceso) { apaga.interval = tempo; apaga.restart(); } }
    // as linhas que w esta levando, na medida em que elas estao agora
    function realca(w, certo) {
        const era = antesDePuxar;
        if (!era || era.w !== w) return;
        for (const [nome, eixo, fim] of [["left", 0, 0], ["right", 0, 1], ["top", 1, 0], ["bottom", 1, 1]]) {
            if (Math.abs(certo[eixo][fim] - pontas(era.g, eixo)[fim]) < 1 && !(pegada && pegada.lados.some(l => l[0] === eixo && l[1] === fim))) continue;
            let [a, b] = pontas(era.g, 1 - eixo);
            for (const m of puxada && puxada.lados[nome] ? puxada.lados[nome].membros : []) { const q = pontas(m.j.g, 1 - eixo); a = Math.min(a, q[0]); b = Math.max(b, q[1]); }
            fio(w, eixo, certo[eixo][fim], a, b);
        }
    }
    function comMedida(w) { const g = w.frameGeometry; return { w: w, g: Qt.rect(g.x, g.y, g.width, g.height) }; }
    function linhaDe(f) {
        const todas = KWin.Workspace.stackingOrder.filter(v => v !== f.a && mesmoLugar(v, f.a.output)).map(comMedida);
        return naMesmaLinha(comMedida(f.a), todas, f.eixo, 1, f.x0)[0];
    }
    function aperta(f, p) {
        if (!f || f.a.deleted || f.b.deleted) return;
        faixa = f;
        demora.stop(); acende(f);
        if (f.quatro) {
            const direita = p.x >= f.x0, baixo = p.y >= f.y0, q = f.quatro;
            pegada = { w: q[(baixo ? 2 : 0) + (direita ? 1 : 0)], lados: [[0, direita ? 0 : 1], [1, baixo ? 0 : 1]], de: p, andou: false };
            return;
        }
        const depois = (f.eixo ? p.y : p.x) >= f.x0;
        pegada = { w: depois ? f.b : f.a, lados: [[f.eixo, depois ? 0 : 1]], de: p, andou: false };
    }
    function arrasta(p) {
        const j = pegada;
        if (!j || !serve(j.w)) return;
        if (!j.andou) { if (!j.lados.some(l => Math.abs(l[0] ? p.y - j.de.y : p.x - j.de.x) >= 4)) return; j.andou = levando = true; agarra(j.w); fios = [null, null]; }
        const n = [pontas(antesDePuxar.g, 0), pontas(antesDePuxar.g, 1)], area = KWin.Workspace.clientArea(KWin.Workspace.MaximizeArea, j.w.output, KWin.Workspace.currentDesktop);
        for (const [e, fim] of j.lados) {
            const menor = Math.max(e ? 80 : 120, e ? j.w.minSize.height : j.w.minSize.width), v = n[e][fim] + (e ? p.y - j.de.y : p.x - j.de.x), u = pontas(area, e);
            n[e][fim] = Math.round(fim ? Math.min(u[1], Math.max(n[e][0] + menor, v)) : Math.max(u[0], Math.min(n[e][1] - menor, v)));
        }
        const certo = leva(Qt.rect(n[0][0], n[1][0], n[0][1] - n[0][0], n[1][1] - n[1][0])) || n;
        poe(j.w, certo); realca(j.w, certo);
    }
    function largaBorda(p) {
        const e = pegada;
        pegada = null; if (levando) cruzes = [];  // eles mudaram de lugar
        levando = false;
        if (e && e.andou) { solta(e.w); some(150); Qt.callLater(novasFaixas); }
        else if (e && p && temAcoes && noPegador(faixa, p)) abreAcoes();
        else if (comDedo) some(2500);  // da tempo de tocar no pegador
    }
    function novasFaixas() { if (pegada) return; faixas = []; if (comDedo) refaz.restart(); }
    function formaRetangulo(a, b, e) { // a e b dividem um retangulo pela linha do eixo e?
        const i = pontas(a[0].g, e)[0], f = pontas(b[0].g, e)[1], vao = l => [Math.min(...l.map(j => pontas(j.g, 1 - e)[0])), Math.max(...l.map(j => pontas(j.g, 1 - e)[1]))], q = vao(a), t = vao(b);
        return a.every(j => Math.abs(pontas(j.g, e)[0] - i) <= encosto) && b.every(j => Math.abs(pontas(j.g, e)[1] - f) <= encosto) && Math.abs(q[0] - t[0]) <= encosto && Math.abs(q[1] - t[1]) <= encosto;
    }
    // o que da para fazer ali. Numa linha: trocar as duas sob o ponteiro (ou os grupos, se uma delas divide o lado com outras), dividir ao
    // meio a linha toda e girar as duas. No cruzamento: os lados, cima e baixo, e a diagonal, com as quatro
    function possiveis(f, ponto) {
        const area = KWin.Workspace.clientArea(KWin.Workspace.MaximizeArea, f.a.output, KWin.Workspace.currentDesktop);
        const c = f.quatro ? f : null;
        if (c) {
            const q = c.quatro.map(comMedida);
            if (formaRetangulo([q[0], q[2]], [q[1], q[3]], 0) && formaRetangulo([q[0], q[1]], [q[2], q[3]], 1))
                return { quatro: q, eixo: 1, ponto: Qt.point(c.x0, c.y0), area: area, botoes: [["lados", true], ["alturas", true], ["diagonal", true]] };
            if (f.quatro) return null;
        }
        const e = f.eixo, m = linhaDe(f), minimo = (j, eixo) => Math.max(eixo ? 80 : 120, eixo ? j.w.minSize.height : j.w.minSize.width);
        const ga = m.filter(x => x.fim).map(x => x.j), gb = m.filter(x => !x.fim).map(x => x.j), grupo = formaRetangulo(ga, gb, e), pa = comMedida(f.a), pb = comMedida(f.b), par = formaRetangulo([pa], [pb], e);
        if (!grupo && !par) return null;
        const i = pontas(ga[0].g, e)[0], fim = pontas(gb[0].g, e)[1], meio = Math.round((i + fim) / 2), t = pontas(pa.g, 1 - e), cabe = [pa, pb].every(j => minimo(j, 1 - e) <= (t[1] - t[0]) / 2 && minimo(j, e) <= pontas(pb.g, e)[1] - pontas(pa.g, e)[0]);
        return { eixo: e, x0: f.x0, a: ga, b: gb, pa: pa, pb: pb, par: par, so: ga.length === 1 && gb.length === 1, i: i, f: fim, ponto: ponto, area: area,
            botoes: [[e ? "alturas" : "lados", true], ["meio", grupo && Math.abs(meio - f.x0) > 2 && ga.concat(gb).every(j => minimo(j, e) <= (fim - i) / 2)], ["girar", par && cabe]] };
    }
    function abreAcoes() {
        const f = faixa;
        pegada = null;
        if (!f) return;
        aparencia();
        const n = possiveis(f, centro(f));
        if (!n) return some(900);
        apaga.stop(); acoes = n; Qt.callLater(novasFaixas);
    }
    function fechaAcoes() { if (acoes) { acoes = null; some(150); Qt.callLater(novasFaixas); } }
    function celulaDe(j) { return celulas[String(j.w.internalId)]; }
    // os dois grupos trocam de lado, cada janela com o tamanho que tem
    function trocaGrupos(a, b, x0, e) {
        const tem = a.concat(b).every(celulaDe), vai = pontas(b[0].g, e)[1] - x0, vem = x0 - pontas(a[0].g, e)[0], fa = tem ? celulaDe(a[0])[e + 2] : 0, fb = tem ? celulaDe(b[0])[e + 2] : 0;
        for (const [l, d, fr] of [[a, vai, fb], [b, -vem, -fa]]) for (const j of l) {
            const g = j.g; j.g = Qt.rect(g.x + (e ? 0 : d), g.y + (e ? d : 0), g.width, g.height);
            if (tem) { const c = celulaDe(j).slice(); c[e] += fr; celulas[String(j.w.internalId)] = c; }
        }
    }
    function faz(qual) {
        const n = acoes;
        if (!n) return;
        fechaAcoes();
        const todas = n.quatro || n.a.concat(n.b), e = n.eixo;
        if (todas.some(j => !j.w || j.w.deleted || !serve(j.w))) return;
        for (const j of todas) if (j.w.tile) j.w.tile = null;
        const muda = [];
        if (n.quatro) {
            const q = n.quatro, x0 = pontas(q[0].g, 0)[1], y0 = pontas(q[0].g, 1)[1];
            if (qual !== "alturas") trocaGrupos([q[0], q[2]], [q[1], q[3]], x0, 0);
            if (qual !== "lados") trocaGrupos([q[0], q[1]], [q[2], q[3]], y0, 1);
            muda.push(...q);
        } else if (qual === "meio") {
            const m = Math.round((n.i + n.f) / 2);
            for (const [l, fim] of [[n.a, 1], [n.b, 0]]) for (const j of l) { const q = [pontas(j.g, 0), pontas(j.g, 1)]; q[e][fim] = m; poe(j.w, q); }
        } else if (qual === "girar") {
            const o = 1 - e, c = pontas(n.pa.g, o), i = pontas(n.pa.g, e)[0], f = pontas(n.pb.g, e)[1], m = Math.round((c[0] + c[1]) / 2), A = celulaDe(n.pa), B = celulaDe(n.pb);
            for (const [j, k] of [[n.pa, 0], [n.pb, 1]]) {
                const q = []; q[e] = [i, f]; q[o] = k ? [m, c[1]] : [c[0], m]; poe(j.w, q);
                if (A && B) { const r = []; r[e] = A[e]; r[e + 2] = A[e + 2] + B[e + 2]; r[o] = A[o] + k * A[o + 2] / 2; r[o + 2] = A[o + 2] / 2; celulas[String(j.w.internalId)] = r; }
            }
        } else if (n.so || !n.par) { trocaGrupos(n.a, n.b, n.x0, e); muda.push(...todas); }
        else { // a linha continua com as outras: as duas so trocam de lugar
            const A = celulaDe(n.pa), B = celulaDe(n.pb), g = n.pa.g;
            if (A && B) { celulas[String(n.pa.w.internalId)] = B; celulas[String(n.pb.w.internalId)] = A; }
            n.pa.g = n.pb.g; n.pb.g = g; muda.push(n.pa, n.pb);
        }
        for (const j of muda) poe(j.w, [pontas(j.g, 0), pontas(j.g, 1)]);
    }
    readonly property var nomes: ({ en: ["Swap sides", "Split in half", "Rotate", "Swap top and bottom", "Swap diagonally"], pt: ["Trocar lados", "Dividir ao meio", "Girar", "Trocar cima e baixo", "Trocar na diagonal"], es: ["Cambiar lados", "Dividir a la mitad", "Girar", "Cambiar arriba y abajo", "Cambiar en diagonal"], fr: ["Inverser les côtés", "Partager en deux", "Pivoter", "Inverser haut et bas", "Inverser en diagonale"],
        de: ["Seiten tauschen", "Halbieren", "Drehen", "Oben und unten tauschen", "Diagonal tauschen"], it: ["Scambia i lati", "Dividi a metà", "Ruota", "Scambia sopra e sotto", "Scambia in diagonale"], nl: ["Zijden omwisselen", "Halveren", "Draaien", "Boven en onder omwisselen", "Diagonaal omwisselen"], pl: ["Zamień strony", "Podziel na pół", "Obróć", "Zamień górę z dołem", "Zamień po przekątnej"],
        ru: ["Поменять стороны", "Разделить пополам", "Повернуть", "Поменять верх и низ", "Поменять по диагонали"], uk: ["Поміняти сторони", "Поділити навпіл", "Повернути", "Поміняти верх і низ", "Поміняти по діагоналі"], tr: ["Yanları değiştir", "Ortadan böl", "Döndür", "Üst ve altı değiştir", "Çapraz değiştir"], id: ["Tukar sisi", "Bagi dua", "Putar", "Tukar atas dan bawah", "Tukar diagonal"],
        vi: ["Đổi bên", "Chia đôi", "Xoay", "Đổi trên và dưới", "Đổi chéo"], ar: ["تبديل الجانبين", "تقسيم بالنصف", "تدوير", "تبديل الأعلى والأسفل", "تبديل قطري"], hi: ["बाएँ-दाएँ बदलें", "आधा बाँटें", "घुमाएँ", "ऊपर-नीचे बदलें", "तिरछा बदलें"], ja: ["左右を入れ替え", "半分に分割", "回転", "上下を入れ替え", "対角に入れ替え"], ko: ["좌우 바꾸기", "반으로 나누기", "회전", "위아래 바꾸기", "대각선으로 바꾸기"], zh: ["交换左右", "平分", "旋转", "交换上下", "对角交换"] })
    function nome(qual) { return (nomes[Qt.locale().name.slice(0, 2)] || nomes.en)[["lados", "meio", "girar", "alturas", "diagonal"].indexOf(qual)]; }

    function serve(w) { return w && w.normalWindow && w.moveable && w.resizeable && !w.fullScreen && !w.specialWindow; }

    function comecou(w) {
        if (!w.move || !serve(w)) return;
        janela = w; opacidadeAntes = w.opacity; aberto = dentro = false; divisao = celula = -1; toque = false; agarrou = passo = encolhida = null;
        saidaVista = null;
        inicio = Qt.point(KWin.Workspace.cursorPos.x, KWin.Workspace.cursorPos.y); origem = Qt.point(w.frameGeometry.x, w.frameGeometry.y);
        segue();
    }
    function firme(novo, antes) { const d = novo - antes; return Math.abs(d) <= 2.5 ? antes : novo - Math.sign(d) * 2.5; }
    function segue(novo) {
        if (!janela) return;
        const p = KWin.Workspace.cursorPos, f = novo || janela.frameGeometry, mexeu = p.x !== inicio.x || p.y !== inicio.y;
        toque = !mexeu && (toque || Math.abs(f.x - origem.x) + Math.abs(f.y - origem.y) > 3);
        const saida = (!toque && KWin.Workspace.screenAt(p)) || janela.output, g = saida.geometry;
        if (g.x !== tela.x || g.y !== tela.y || g.width !== tela.width || g.height !== tela.height) tela = Qt.rect(g.x, g.y, g.width, g.height);
        const u = KWin.Workspace.clientArea(KWin.Workspace.MaximizeArea, saida, KWin.Workspace.currentDesktop);
        util = Qt.rect(u.x, u.y, u.width, u.height);
        if (saida !== saidaVista) { saidaVista = saida; acha(saida); }
        if (toque && novo) descobre(novo);
        const sabia = passoX === -1e6;
        if (toque && agarrou) { // o ponto e o proprio dedo. Ele nunca fica imovel: com o painel aberto, o que treme nao passa para a miniatura
            const x = f.x + agarrou.x * f.width - g.x, y = f.y + (agarrou.y * f.height || 16) - g.y;
            cursor = aberto && sabia ? Qt.point(firme(x, cursor.x), firme(y, cursor.y)) : Qt.point(x, y);
            passoX = -1e6;
        } else if (toque) { // enquanto nao se sabe: o meio da barra de titulo, que com o painel aberto anda mais que o dedo para alcancar as pontas
            const agoraX = f.x + f.width / 2 - g.x, agoraY = f.y - g.y + 16, meioX = aberto && !sabia ? firme(agoraX, passoX) : agoraX, borda = painel.x + 14;
            const x = aberto && !sabia ? cursor.x + (meioX - passoX) * 1.6 : meioX;
            cursor = Qt.point(aberto ? Math.max(borda, Math.min(tela.width - borda, x)) : x, aberto ? firme(agoraY, cursor.y) : agoraY);
            passoX = meioX;
        } else cursor = Qt.point(p.x - g.x, p.y - g.y);
        const meio = Math.abs(cursor.x - tela.width / 2), folga = aberto ? 60 : 0;
        aberto = (mexeu || toque) && cursor.y < painel.topo + painel.height * (aberto ? 1 : .6) + folga && ((toque && !agarrou) || meio < painel.width / 2 + 40 + folga);
        // fora do painel, para cima tambem, a janela segue solta: ele continua a vista e nada acende. Enquanto nao se sabe onde o dedo esta, vale a altura
        const lado = cursor.x - painel.x, alto = cursor.y - painel.topo;
        dentro = aberto && alto >= 0 && alto <= painel.height && ((toque && !agarrou) || lado >= 0 && lado <= painel.width);
        let d = -1, c = -1;
        if (dentro) {
            for (let i = 0; i < desenhos.count && d < 0; i++) {
                const um = desenhos.itemAt(i), x = cursor.x - painel.x - fila.x - um.x, y = cursor.y - painel.topo - fila.y - um.y;
                if (x < 0 || y < 0 || x > um.width || y > um.height) continue;
                const fx = Math.min(.999, x / um.width), fy = Math.min(.999, y / um.height);
                d = i; c = raiz.divisoes[i].celulas.findIndex(r => fx >= r[0] && fx < r[0] + r[2] && fy >= r[1] && fy < r[1] + r[3]);
            }
        }
        if (c < 0) d = -1;
        divisao = d; celula = c;
    }
    function terminou(w) {
        if (w !== janela) return;
        const id = String(w.internalId), escolheu = celula >= 0, r = escolheu ? lugar(divisao, celula) : null, antes = tamanhos[id], dedo = toque, parte0 = agarrou ? agarrou.x : .5, outras = vizinhas.slice(), onde = escolheu ? raiz.divisoes[divisao].celulas[celula] : null;
        const qual = divisao, qualCelula = celula, saida = saidaVista;
        larga();
        if (!onde) delete celulas[id];
        if (escolheu) encolhida = null; else devolve(w);
        if (escolheu) {
            encaixa(w, r, onde, outras, inicial);
            oferece(saida, qual, [qualCelula], [w]);
        } else if (antes) { // saiu do encaixe: volta ao tamanho que tinha
            delete tamanhos[id];
            const g = w.frameGeometry;
            if (!w.tile && w.maximizeMode === 0) {
                const p = KWin.Workspace.cursorPos, parte = dedo ? parte0 : (p.x - g.x) / Math.max(1, g.width);
                w.frameGeometry = Qt.rect(Math.round((dedo ? g.x + g.width * parte0 : p.x) - parte * antes.w), g.y, antes.w, antes.h);
            }
        }
    }
    function encaixa(w, r, onde, outras, tamanho) {
        const id = String(w.internalId);
        celulas[id] = onde;
        if (!tamanhos[id]) tamanhos[id] = tamanho || { w: w.frameGeometry.width, h: w.frameGeometry.height };
        w.setMaximize(false, false);
        w.frameGeometry = r;
        ajusta(outras, r, onde);
    }

    // ---- completar o modelo: cada lugar que sobrou mostra as outras janelas, e a escolhida vai para la ----
    property var oferta: null          // { saida, divisao, feitas: celulas ja escolhidas nesta rodada, postas: as janelas delas }
    property int vaga: -1
    property rect ondeVaga: Qt.rect(0, 0, 0, 0)
    property var opcoes: []
    function oferece(saida, d, feitas, postas) {
        oferta = { saida: saida, divisao: d, feitas: feitas, postas: postas };
        espera.restart();
    }
    function encerra() { fechaAcoes(); espera.stop(); oferta = null; vaga = -1; opcoes = []; }
    // as janelas demoram um instante para assumir o tamanho novo; as medidas so valem depois
    property Timer espera: Timer { interval: 260; onTriggered: raiz.proxima() }
    function proxima() {
        if (!oferta || janela || puxada) return encerra();
        acha(oferta.saida);
        // todo lugar que a pessoa ainda nao escolheu nesta rodada e oferecido, mesmo que uma janela de antes esteja ali
        aparencia();
        if (!oferta) return;
        const c = divisoes[oferta.divisao].celulas.findIndex((r, i) => oferta.feitas.indexOf(i) < 0);
        const outras = KWin.Workspace.stackingOrder.filter(w => serve(w) && !w.minimized && !w.skipTaskbar && mesmoLugar(w, w.output, true) && oferta.postas.indexOf(w) < 0).reverse();
        if (c < 0 || !outras.length) return encerra();
        opcoes = outras.slice(0, 12); ondeVaga = lugar(oferta.divisao, c); vaga = c;
    }
    function escolhe(w) {
        if (!oferta || vaga < 0 || !serve(w)) return encerra();
        const o = oferta, c = vaga;
        vaga = -1; opcoes = [];
        const r = lugar(o.divisao, c);
        oferece(o.saida, o.divisao, o.feitas.concat(c), o.postas.concat(w));
        encaixa(w, r, divisoes[o.divisao].celulas[c], vizinhas.slice(), w.maximizeMode ? { w: Math.round(util.width * .6), h: Math.round(util.height * .6) } : null);
        KWin.Workspace.activeWindow = w;
    }
    property var inicial: null
    property var saidaVista: null
    function larga() {
        if (janela) janela.opacity = opacidadeAntes;
        janela = null; aberto = dentro = false; divisao = celula = -1;
    }
    // a miniatura e um retrato: tira a foto primeiro e so depois esconde a janela (escondida, ela sairia vazia)
    onMiniaturaChanged: if (miniatura) esconde.restart(); else { esconde.stop(); if (janela) { janela.opacity = opacidadeAntes; devolve(janela); } }
    property Timer esconde: Timer { interval: 40; onTriggered: if (raiz.miniatura) { raiz.janela.opacity = 0; raiz.encolhe(); } }

    property var ligacoes: []
    function liga(sinal, f) { sinal.connect(f); ligacoes.push(() => sinal.disconnect(f)); }
    function cuida(w) {
        if (!w || !w.normalWindow) return;
        liga(w.interactiveMoveResizeStarted, () => { encerra(); inicial = w.maximizeMode ? null : { w: w.frameGeometry.width, h: w.frameGeometry.height }; faixas = []; if (w.resize) { fios = [null, null]; agarra(w); } else comecou(w); });
        liga(w.interactiveMoveResizeStepped, g => { if (w === janela) segue(g); else if (w.resize) { const c = puxada && puxada.w === w ? leva(g) : null; realca(w, c || [pontas(g, 0), pontas(g, 1)]); } });
        liga(w.interactiveMoveResizeFinished, () => { if (janela === w) comDedo = toque; solta(w); terminou(w); some(150); refaz.restart(); });
        liga(w.closed, () => { if (faixas.some(f => f.a === w || f.b === w || f.quatro && f.quatro.indexOf(w) >= 0)) { pegada = null; levando = false; some(150); Qt.callLater(novasFaixas); }
            if (acoes && (acoes.quatro || acoes.a.concat(acoes.b)).some(j => j.w === w)) fechaAcoes();
            if (oferta && (oferta.postas.indexOf(w) >= 0 || opcoes.indexOf(w) >= 0)) encerra(); if (w === janela) { janela = null; aberto = dentro = false; }
            if (puxada) { if (puxada.w === w) puxada = null; else for (const n in puxada.lados) puxada.lados[n].membros = puxada.lados[n].membros.filter(m => m.j.w !== w); }
            delete tamanhos[String(w.internalId)]; delete celulas[String(w.internalId)]; });
    }
    Component.onCompleted: { aparencia(); for (const w of KWin.Workspace.windows) cuida(w); }
    Component.onDestruction: { for (const d of ligacoes) try { d(); } catch (e) {} encerra(); larga(); }
    property Connections escuta: Connections {
        target: KWin.Workspace
        function onWindowAdded(w) { raiz.cuida(w); }
        function onCursorPosChanged() { if (raiz.janela) return raiz.segue(); raiz.comDedo = false; if (!raiz.vigia.running) raiz.vigia.start(); }
        // clicou em outra janela, trocou de area de trabalho ou mexeu nas telas: a pessoa foi fazer outra coisa
        function onWindowActivated(w) { if (raiz.comDedo) raiz.refaz.restart(); if (raiz.oferta && w && raiz.oferta.postas.indexOf(w) < 0 && w.normalWindow) raiz.encerra(); }
        function onCurrentDesktopChanged() { raiz.encerra(); raiz.novasFaixas(); }
        function onScreensChanged() { raiz.encerra(); raiz.novasFaixas(); }
    }

    // a faixa que recebe o ponteiro em cima da linha entre duas janelas: so existe enquanto ele esta ali. Durante o arrasto
    // ela nao anda: o ponteiro continua sendo dela
    property Instantiator alcas: Instantiator {
        model: raiz.faixas
        delegate: Window {
            id: alca
            required property var modelData
            readonly property int folga: raiz.comDedo ? 10 : 4
            title: "TuxGrid"
            visible: true
            flags: Qt.BypassWindowManagerHint | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus
            color: "transparent"
            readonly property bool cruz: !!modelData.quatro
            readonly property int acima: raiz.comDedo ? 14 : cruz ? 5 : 4
            readonly property int abaixo: raiz.comDedo ? 6 : cruz ? 5 : 4
            x: modelData.eixo && !cruz ? modelData.y0 : modelData.x0 - folga; y: cruz ? modelData.y0 - acima : modelData.eixo ? modelData.x0 - acima : modelData.y0
            width: modelData.eixo && !cruz ? modelData.y1 - modelData.y0 : 2 * folga; height: cruz || modelData.eixo ? acima + abaixo : modelData.y1 - modelData.y0
            Pega { f: alca.modelData; onde: Qt.point(alca.x, alca.y); cursorShape: alca.cruz ? Qt.SizeAllCursor : alca.modelData.eixo ? Qt.SplitVCursor : Qt.SplitHCursor }
        }
    }
    // o dedo nao passa por cima antes: os pontos ficam sempre ali, apagados. O desenho e maior que o lugar do toque
    property Instantiator marcas: Instantiator {
        model: raiz.comDedo ? raiz.faixas.filter(f => f.tem) : []
        delegate: Window {
            id: marca
            required property var modelData
            readonly property bool cruz: !!modelData.quatro
            readonly property point meio: raiz.centro(modelData)
            title: "TuxGrid"; visible: true; color: "transparent"
            flags: Qt.BypassWindowManagerHint | Qt.FramelessWindowHint | Qt.WindowTransparentForInput | Qt.WindowDoesNotAcceptFocus | Qt.WindowStaysOnTopHint
            x: meio.x - width / 2; y: meio.y - height / 2; width: sinal.width; height: sinal.height
            Chanfro {
                id: sinal
                cruz: marca.cruz; eixo: marca.modelData.eixo; longo: raiz.comprido(marca.modelData)
                opacity: raiz.acoes || raiz.aceso && (raiz.marcada === marca.modelData || raiz.cruzes.some(c => cruz && c.x === marca.meio.x && c.y === marca.meio.y)) ? 0 : .5
                Behavior on opacity { NumberAnimation { duration: 140 } }
            }
        }
    }
    component Pega: MouseArea {
        property var f: null
        property point onde: Qt.point(0, 0)
        anchors.fill: parent
        function p(m) { return Qt.point(onde.x + m.x, onde.y + m.y); }
        onPressed: m => raiz.aperta(f, p(m))
        onPositionChanged: m => { if (pressed) raiz.arrasta(p(m)); }
        onReleased: m => raiz.largaBorda(p(m))
        onCanceled: raiz.largaBorda(null)
    }
    // o lugar do clique no pegador. Parado durante o arrasto, como a faixa
    property Instantiator pega: Instantiator {
        model: raiz.aceso && raiz.temAcoes && raiz.marcada !== null && !raiz.acoes ? raiz.barras : []
        delegate: Window {
            id: barra
            required property var modelData
            property var f: null
            Component.onCompleted: f = raiz.marcada
            title: "TuxGrid"; visible: true; color: "transparent"
            flags: Qt.BypassWindowManagerHint | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus
            x: modelData.x; y: modelData.y; width: modelData.width; height: modelData.height
            Pega { f: barra.f; onde: Qt.point(barra.x, barra.y); hoverEnabled: true; cursorShape: Qt.PointingHandCursor }
        }
    }

    property Window linhas: Window {
        title: "TuxGrid"
        visible: raiz.telaFio.width > 0 && (raiz.aceso || deitada.opacity > 0 || em_pe.opacity > 0 || pegador.opacity > 0)
        flags: Qt.BypassWindowManagerHint | Qt.FramelessWindowHint | Qt.WindowTransparentForInput | Qt.WindowDoesNotAcceptFocus | Qt.WindowStaysOnTopHint
        color: "transparent"
        x: raiz.telaFio.x; y: raiz.telaFio.y; width: raiz.telaFio.width; height: raiz.telaFio.height
        component Fio: Item {   // so um risco, que se abre em volta dos pontos
            property int eixo: 0
            readonly property var l: raiz.fios[eixo]
            property var ultimo: null
            onLChanged: if (l) ultimo = l
            readonly property real comeco: ultimo ? ultimo.a + 8 : 0
            readonly property real tam: ultimo ? Math.max(0, ultimo.b - ultimo.a - 16) : 0
            x: ultimo ? (eixo ? comeco : ultimo.p - 5) - raiz.telaFio.x : 0; y: ultimo ? (eixo ? ultimo.p - 5 : comeco) - raiz.telaFio.y : 0
            width: eixo ? tam : 10; height: eixo ? 10 : tam
            opacity: raiz.aceso && l ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 140 } }
            // os pedacos do risco entre um pegador e outro
            readonly property var pedacos: {
                if (!ultimo) return [];
                const c = [], n = [];
                if (pegador.f !== null && pegador.opacity > 0 && (pegador.cruz || pegador.f.eixo === eixo)) {
                    c.push([eixo ? pegador.px : pegador.py, pegador.longo / 2 - .5]);
                    if (pegador.ha && !raiz.levando) for (const p of raiz.cruzes) c.push([eixo ? p.x : p.y, 25.5]);
                }
                let de = 0;
                for (const [m, l] of c.sort((a, b) => a[0] - b[0])) { n.push([de, Math.min(tam, m - comeco - l)]); de = m - comeco + l; }
                n.push([de, tam]);
                return n.filter(p => p[1] > p[0]);
            }
            Repeater {
                model: parent.pedacos
                Rectangle {
                    required property var modelData
                    x: parent.eixo ? modelData[0] : 4; y: parent.eixo ? 4 : modelData[0]
                    width: parent.eixo ? modelData[1] - modelData[0] : 2; height: parent.eixo ? 2 : modelData[1] - modelData[0]
                    color: raiz.v.acao_b
                }
            }
        }
        Fio { id: em_pe; eixo: 0 }
        Fio { id: deitada; eixo: 1 }
        // o pegador: a propria linha se alarga, com tres pontos dentro; no cruzamento, um botao redondo
        Item {
            id: pegador
            property var f: null
            readonly property bool ha: raiz.aceso && raiz.temAcoes && raiz.marcada !== null && !raiz.acoes
            readonly property var agora: raiz.marcada
            onHaChanged: if (ha) f = raiz.marcada
            onAgoraChanged: if (ha) f = raiz.marcada
            readonly property bool cruz: f !== null && !!f.quatro
            readonly property real longo: cruz ? 52 : f ? raiz.comprido(f) : 80
            readonly property point meio: f ? raiz.centro(f) : Qt.point(0, 0)
            // acompanha a linha enquanto ela e arrastada
            readonly property real px: f && (cruz || !f.eixo) && em_pe.ultimo ? em_pe.ultimo.p : meio.x
            readonly property real py: f && (cruz || f.eixo) && deitada.ultimo ? deitada.ultimo.p : meio.y
            x: px - raiz.telaFio.x - width / 2; y: py - raiz.telaFio.y - height / 2; width: 0; height: 0
            opacity: ha ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 140 } }
            Chanfro { anchors.centerIn: parent; cruz: pegador.cruz; eixo: pegador.f ? pegador.f.eixo : 0; longo: pegador.longo }
        }
        Repeater {
            model: pegador.ha && !raiz.levando ? raiz.cruzes : []
            Chanfro { required property point modelData; cruz: true; x: modelData.x - raiz.telaFio.x - width / 2; y: modelData.y - raiz.telaFio.y - height / 2 }
        }
    }
    // o risco que se abre, com a cor da janela dentro e tres pontos; no cruzamento, redondo
    component Chanfro: Item {
        id: ch
        property bool cruz: false
        property int eixo: 0
        property real longo: 28
        width: cruz ? 52 : eixo ? longo : 18; height: cruz ? 52 : eixo ? 18 : longo
        Shape {  // a estrela que sobra entre quatro cantos redondos, com um raio maior que o das janelas
            visible: ch.cruz; anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: 1.5; strokeColor: raiz.v.acao_b; fillColor: raiz.cor("grade", "grade_o"); joinStyle: ShapePath.RoundJoin
                PathSvg { path: "M26 0A26 26 0 0 0 52 26A26 26 0 0 0 26 52A26 26 0 0 0 0 26A26 26 0 0 0 26 0Z" }
            }
        }
        Shape {
            visible: !ch.cruz; anchors.centerIn: parent; width: 18; height: ch.longo; rotation: ch.eixo ? 90 : 0; preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: 1.5; strokeColor: raiz.v.acao_b; fillColor: raiz.cor("grade", "grade_o"); joinStyle: ShapePath.RoundJoin
                PathSvg { readonly property real l: ch.longo; readonly property real c: Math.min(18, l / 4); path: `M9 0C9 ${c * .6} 1 ${c * .45} 1 ${c}V${l - c}C1 ${l - c * .45} 9 ${l - c * .6} 9 ${l}C9 ${l - c * .6} 17 ${l - c * .45} 17 ${l - c}V${c}C17 ${c * .45} 9 ${c * .6} 9 0Z` }
            }
        }
        Repeater {
            model: ch.cruz ? 4 : 3   // na estrela, um para cada ponta
            Rectangle {
                required property int index
                readonly property real d: ch.cruz ? (index < 2 ? -8 : 8) : (index - 1) * Math.min(11, ch.longo / 6)
                readonly property bool deitado: ch.cruz ? index % 2 === 0 : ch.eixo === 1
                width: 4; height: 4; radius: 2; color: raiz.tinta(raiz.v.grade)
                x: (ch.width - 4) / 2 + (deitado ? d : 0); y: (ch.height - 4) / 2 + (deitado ? 0 : d)
            }
        }
    }

    property Window menuBorda: Window {
        id: menuBorda
        title: "TuxGrid"
        readonly property var n: raiz.acoes
        property var u: Qt.rect(0, 0, 1, 1)
        property point ponto: Qt.point(0, 0)
        property int eixo: 0   // o painel acompanha a borda: em pe na vertical, deitado na horizontal e no cruzamento
        onNChanged: if (n) { u = n.area; ponto = n.ponto; eixo = n.eixo; }
        visible: n !== null
        flags: Qt.BypassWindowManagerHint | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus
        color: "transparent"
        x: u.x; y: u.y; width: u.width; height: u.height
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onClicked: raiz.fechaAcoes() }
        Vidro { x: botoes.x; y: botoes.y; width: botoes.width; height: botoes.height; raio: raiz.v.grade_r; forca: raiz.v.grade_v; ligado: menuBorda.visible; parte: Qt.rect(menuBorda.x + x, menuBorda.y + y, width, height) }
        Rectangle {
            id: botoes
            x: Math.max(8, Math.min(parent.width - width - 8, menuBorda.ponto.x - menuBorda.x - width / 2)); y: Math.max(8, Math.min(parent.height - height - 8, menuBorda.ponto.y - menuBorda.y - height / 2))
            width: linhaBotoes.width + 16; height: linhaBotoes.height + 16
            radius: raiz.v.grade_r; color: raiz.cor("grade", "grade_o"); border.color: raiz.cor("grade_b", "grade_bo"); border.width: raiz.v.grade_l
            MouseArea { anchors.fill: parent }
            Grid {
                id: linhaBotoes
                x: 8; y: 8; spacing: 6; columns: menuBorda.eixo ? 3 : 1; horizontalItemAlignment: Grid.AlignHCenter
                readonly property real largo: { let m = 92; for (let i = 0; i < children.length; i++) m = Math.max(m, children[i].quer || 0); return m; }
                Repeater {
                    model: menuBorda.visible && raiz.acoes ? raiz.acoes.botoes : []  // refeitos a cada vez: escondidos, guardariam o destaque
                    Rectangle {
                        id: botao
                        required property var modelData
                        readonly property string qual: modelData[0]
                        readonly property bool pode: modelData[1]
                        readonly property bool cruz: raiz.acoes !== null && !!raiz.acoes.quatro
                        readonly property real quer: letra.implicitWidth + 20
                        readonly property bool deitadas: qual === "girar" ? !menuBorda.eixo : menuBorda.eixo // as janelas do desenho, uma sobre a outra
                        readonly property color apagada: Qt.alpha(raiz.v.acao_b, .3)
                        width: linhaBotoes.largo; height: 74
                        radius: Math.max(4, raiz.v.grade_r - 6)
                        color: sobreBotao.containsMouse && pode ? Qt.tint(raiz.v.acao, Qt.alpha(raiz.v.acao_b, .22)) : raiz.v.acao   // sempre inteiro: a opacidade e so do fundo
                        border.width: raiz.v.acao_l; border.color: sobreBotao.containsMouse && pode ? raiz.v.acao_b : Qt.alpha(raiz.v.acao_b, .45)
                        Item {
                            id: desenhoAcao
                            opacity: botao.pode ? 1 : .35
                            anchors.horizontalCenter: parent.horizontalCenter; y: 10; width: 46; height: 32
                            Repeater {
                                model: botao.cruz ? 4 : 2
                                Rectangle {
                                    required property int index
                                    readonly property bool col: botao.cruz || !botao.deitadas   // divide a largura
                                    readonly property bool lin: botao.cruz || botao.deitadas    // divide a altura
                                    readonly property int c: botao.cruz ? index % 2 : col ? index : 0
                                    readonly property int l: botao.cruz ? index >> 1 : lin ? index : 0
                                    width: col ? 22 : 46; height: lin ? 15 : 32; x: c * 24; y: l * 17; radius: 4
                                    color: (botao.qual === "lados" ? c === 0 : botao.qual === "alturas" ? l === 0 : botao.qual === "diagonal" && c === l) ? Qt.alpha(raiz.v.acao_b, .75) : botao.apagada
                                }
                            }
                            Rectangle { visible: botao.qual === "meio"; anchors.centerIn: parent; width: botao.deitadas ? 52 : 3; height: botao.deitadas ? 3 : 38; radius: 1.5; color: raiz.v.acao_b }
                            Shape {
                                visible: botao.qual !== "meio"; anchors.centerIn: parent; width: 24; height: 24; preferredRendererType: Shape.CurveRenderer
                                rotation: botao.qual === "alturas" ? 90 : 0
                                ShapePath {
                                    fillColor: "transparent"; strokeColor: raiz.tinta(raiz.v.acao); strokeWidth: 2; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
                                    PathSvg { path: botao.qual === "girar" ? "M18.500 9.200A7.300 7.300 0 1 0 19.300 12.500M19.200 4.500V9.500H14.200" : botao.qual === "diagonal" ? "M5.500 5.500L18.500 18.500M5.500 10.500V5.500H10.500M18.500 13.500V18.500H13.500" : "M4 8.500H20M16.500 5L20 8.500L16.500 12M20 15.500H4M7.500 12L4 15.500L7.500 19" }
                                }
                            }
                        }
                        Text { id: letra; opacity: botao.pode ? 1 : .4; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 9 } text: raiz.nome(botao.qual); font.pixelSize: 12; color: raiz.tinta(raiz.v.acao) }
                        MouseArea { id: sobreBotao; anchors.fill: parent; hoverEnabled: true; cursorShape: botao.pode ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: if (botao.pode) Qt.callLater(raiz.faz, botao.qual) }
                    }
                }
            }
        }
    }

    property Window escolha: Window {
        id: quadro
        title: "TuxGrid"
        visible: raiz.vaga >= 0 && raiz.ondeVaga.width > 0
        flags: Qt.BypassWindowManagerHint | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
        color: "transparent"
        // cobre a area util (menos a barra de tarefas) para um clique fora da grade fecha-la
        x: raiz.util.x; y: raiz.util.y; width: raiz.util.width; height: raiz.util.height
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onClicked: raiz.encerra() }
        // o lugar que esta sendo preenchido
        Rectangle {
            id: marca
            x: raiz.ondeVaga.x - raiz.util.x + 6; y: raiz.ondeVaga.y - raiz.util.y + 6; width: raiz.ondeVaga.width - 12; height: raiz.ondeVaga.height - 12
            radius: raiz.v.alvo_r; color: raiz.cor("alvo", "alvo_o"); border.color: raiz.cor("alvo_b", "alvo_bo"); border.width: raiz.v.alvo_l
        }
        Vidro { x: caixa.x; y: caixa.y; width: caixa.width; height: caixa.height; raio: raiz.v.grade_r; forca: raiz.v.grade_v; ligado: quadro.visible; parte: Qt.rect(raiz.util.x + x, raiz.util.y + y, width, height) }
        Rectangle {
            id: caixa
            anchors.centerIn: marca
            width: grade.width + 28; height: grade.height + 54
            radius: raiz.v.grade_r; color: raiz.cor("grade", "grade_o"); border.color: raiz.cor("grade_b", "grade_bo"); border.width: raiz.v.grade_l
            MouseArea { anchors.fill: parent } // entre as miniaturas nao faz nada
            Grid {
                id: grade
                readonly property int n: raiz.opcoes.length
                // quantas colunas deixam as miniaturas maiores
                readonly property var medida: {
                    let m = { l: 0, a: 0, c: 1 };
                    for (let c = 1; c <= Math.max(1, n); c++) {
                        const f = Math.ceil(n / c), l = Math.min(210, (marca.width * .9 - 28 - (c - 1) * 10) / c, ((marca.height * .9 - 54 - (f - 1) * 10) / Math.max(1, f) - 38) / .6);
                        if (l >= m.l) m = { l: l, a: l * .6 + 38, c: c };
                    }
                    return m;
                }
                x: 14; y: 40
                columns: medida.c; spacing: 10
                Repeater {
                    model: raiz.opcoes
                    Rectangle {
                        id: cartao
                        required property var modelData
                        width: Math.floor(grade.medida.l); height: Math.floor(grade.medida.a)
                        radius: Math.min(12, raiz.v.grade_r); color: sobre.containsMouse ? Qt.tint(raiz.v.acao, Qt.alpha(raiz.v.acao_b, .22)) : raiz.v.acao
                        border.width: raiz.v.acao_l; border.color: sobre.containsMouse ? raiz.v.acao_b : Qt.alpha(raiz.v.acao_b, .45)
                        Kirigami.Icon { id: icone; x: 9; y: 7; width: 18; height: 18; source: cartao.modelData ? cartao.modelData.icon : "" }
                        Text {
                            anchors { left: icone.right; leftMargin: 7; right: parent.right; rightMargin: 9; verticalCenter: icone.verticalCenter }
                            text: cartao.modelData ? cartao.modelData.caption : ""; textFormat: Text.PlainText
                            color: raiz.tinta(raiz.v.acao); font.pixelSize: 12; elide: Text.ElideRight
                        }
                        KWin.WindowThumbnail { x: 7; y: 31; width: parent.width - 14; height: parent.height - 38; wId: cartao.modelData ? cartao.modelData.internalId : "" }
                        MouseArea { id: sobre; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: raiz.escolhe(cartao.modelData) }
                    }
                }
            }
            // o teclado continua com o programa da pessoa (o KWin nao o entrega a esta janela): por isso o X
            Rectangle {
                anchors { right: parent.right; top: parent.top; margins: 7 }
                width: 26; height: 26; radius: 13; color: raiz.escuro ? (sai.containsMouse ? "#40ffffff" : "#1affffff") : sai.containsMouse ? "#40000000" : "#1a000000"
                Kirigami.Icon { anchors.centerIn: parent; width: 16; height: 16; source: "window-close-symbolic"; isMask: true; color: raiz.escuro ? "#eef2f6" : "#14181d" }
                MouseArea { id: sai; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: raiz.encerra() }
            }
        }
    }

    property Window camada: Window {
        id: folha
        title: "TuxGrid"
        visible: raiz.janela !== null && raiz.tela.width > 0
        flags: Qt.BypassWindowManagerHint | Qt.FramelessWindowHint | Qt.WindowTransparentForInput | Qt.WindowDoesNotAcceptFocus | Qt.WindowStaysOnTopHint
        color: "transparent"
        x: raiz.tela.x; y: raiz.tela.y; width: raiz.tela.width; height: raiz.tela.height

        // onde ela vai cair
        Vidro { x: destino.x; y: destino.y; width: destino.width; height: destino.height; opacity: destino.opacity; raio: raiz.v.alvo_r; forca: raiz.v.alvo_v; ligado: raiz.celula >= 0; parte: Qt.rect(raiz.tela.x + x, raiz.tela.y + y, width, height) }
        Rectangle {
            id: destino
            readonly property rect alvo: raiz.celula >= 0 ? raiz.lugar(raiz.divisao, raiz.celula) : Qt.rect(0, 0, 0, 0)
            property rect ultimo: Qt.rect(0, 0, 0, 0)
            onAlvoChanged: if (alvo.width > 0) ultimo = alvo
            x: ultimo.x - raiz.tela.x + 6; y: ultimo.y - raiz.tela.y + 6; width: Math.max(0, ultimo.width - 12); height: Math.max(0, ultimo.height - 12)
            radius: raiz.v.alvo_r; color: raiz.cor("alvo", "alvo_o"); border.color: raiz.cor("alvo_b", "alvo_bo"); border.width: raiz.v.alvo_l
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
            color: raiz.cor("risco", "risco_o"); border.color: "#40000000"; border.width: 1
            Behavior on y { NumberAnimation { duration: 140 } }
        }

        Vidro { x: painel.x; y: painel.y; width: painel.width; height: painel.height; raio: raiz.v.painel_r; forca: raiz.v.painel_v; ligado: raiz.aberto; parte: Qt.rect(raiz.tela.x + x, raiz.tela.y + y, width, height) }
        Rectangle {
            id: painel
            readonly property real topo: 40   // acima dele sobra lugar para deixar a janela no topo da tela
            readonly property real celulaL: Math.min(raiz.v.tamanho, (raiz.tela.width * .94 - 12) / raiz.divisoes.length - 10)
            width: raiz.divisoes.length * (celulaL + 10) - 10 + 24; height: Math.round(celulaL * .64) + 24
            anchors.horizontalCenter: parent.horizontalCenter
            y: raiz.aberto ? topo : -height - 10
            radius: raiz.v.painel_r; color: raiz.cor("painel", "painel_o"); border.color: raiz.cor("painel_b", "painel_bo"); border.width: raiz.v.painel_l
            Behavior on y { NumberAnimation { duration: 170; easing.type: Easing.OutCubic } }
            Row {
                id: fila
                x: 12; y: 12; spacing: 10
                Repeater {
                    id: desenhos
                    model: raiz.divisoes
                    Item {
                        id: desenho
                        required property int index
                        required property var modelData
                        width: painel.celulaL; height: Math.round(width * .64)
                        Rectangle { anchors { fill: parent; margins: -4 } radius: raiz.v.card_r; color: raiz.cor("card", "card_o"); border.color: raiz.cor("card_b", "card_bo"); border.width: raiz.v.card_l }
                        Repeater {
                            model: desenho.modelData.celulas
                            Rectangle {
                                required property int index
                                required property var modelData
                                readonly property bool acesa: raiz.divisao === desenho.index && raiz.celula === index
                                x: modelData[0] * desenho.width + 1; y: modelData[1] * desenho.height + 1
                                width: modelData[2] * desenho.width - 2; height: modelData[3] * desenho.height - 2
                                radius: raiz.v.celula_r; color: acesa ? raiz.cor("acesa", "acesa_o") : raiz.cor("celula", "celula_o"); border.color: acesa ? raiz.cor("acesa_b", "acesa_bo") : raiz.cor("celula_b", "celula_bo"); border.width: raiz.v.celula_l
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
