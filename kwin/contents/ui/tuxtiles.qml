// TuxTiles no KWin: um risco no topo ao arrastar; perto dele desce o painel das divisoes; soltou na celula, a janela vai para la.
// Encaixadas, as janelas ficam grudadas: puxar a borda de uma leva as vizinhas.
import QtQuick
import QtQuick.Effects
import QtQuick.Window
import org.kde.kwin as KWin
import org.kde.kirigami as Kirigami

QtObject {  // nao pode ser Item: a janela de dentro ficaria presa a um pai invisivel e nunca apareceria
    id: raiz
    readonly property var todas: [{"id": "2-colunas", "celulas": [[0, 0, 0.5, 1], [0.5, 0, 0.5, 1]]}, {"id": "2-colunas-larga", "celulas": [[0, 0, 0.666667, 1], [0.666667, 0, 0.333333, 1]]}, {"id": "2-colunas-larga-direita", "celulas": [[0, 0, 0.333333, 1], [0.333333, 0, 0.666667, 1]]}, {"id": "1-mais-2", "celulas": [[0, 0, 0.5, 1], [0.5, 0, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]]}, {"id": "2-mais-1", "celulas": [[0, 0, 0.5, 0.5], [0, 0.5, 0.5, 0.5], [0.5, 0, 0.5, 1]]}, {"id": "2-em-cima", "celulas": [[0, 0, 0.5, 0.5], [0.5, 0, 0.5, 0.5], [0, 0.5, 1, 0.5]]}, {"id": "2-embaixo", "celulas": [[0, 0, 1, 0.5], [0, 0.5, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]]}, {"id": "4-partes", "celulas": [[0, 0, 0.5, 0.5], [0.5, 0, 0.5, 0.5], [0, 0.5, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]]}, {"id": "3-colunas", "celulas": [[0, 0, 0.333333, 1], [0.333333, 0, 0.333334, 1], [0.666667, 0, 0.333333, 1]]}, {"id": "3-colunas-centro", "celulas": [[0, 0, 0.25, 1], [0.25, 0, 0.5, 1], [0.75, 0, 0.25, 1]]}, {"id": "3-colunas-lados", "celulas": [[0, 0, 0.375, 1], [0.375, 0, 0.25, 1], [0.625, 0, 0.375, 1]]}, {"id": "2-linhas", "celulas": [[0, 0, 1, 0.5], [0, 0.5, 1, 0.5]]}, {"id": "3-linhas", "celulas": [[0, 0, 1, 0.333333], [0, 0.333333, 1, 0.333334], [0, 0.666667, 1, 0.333333]]}, {"id": "6-partes", "celulas": [[0, 0, 0.333333, 0.5], [0.333333, 0, 0.333334, 0.5], [0.666667, 0, 0.333333, 0.5], [0, 0.5, 0.333333, 0.5], [0.333333, 0.5, 0.333334, 0.5], [0.666667, 0.5, 0.333333, 0.5]]}] // gerado por gerar.sh a partir de nucleo/divisoes.json
    readonly property var padrao: ({"painel": "#353c45", "painel_o": 90, "painel_b": "#aab6c3", "painel_bo": 40, "painel_l": 1, "painel_r": 16, "painel_v": 0, "tamanho": 88, "card": "#ffffff", "card_o": 0, "card_b": "#aab6c3", "card_bo": 0, "card_l": 1, "card_r": 9, "celula": "#7d8a98", "celula_o": 36, "celula_b": "#c9d3dd", "celula_bo": 60, "celula_l": 1, "celula_r": 6, "acesa": "#3daee9", "acesa_o": 100, "acesa_b": "#d9f1ff", "acesa_bo": 100, "alvo": "#a9b8c9", "alvo_o": 35, "alvo_b": "#dfe8f2", "alvo_bo": 70, "alvo_l": 1, "alvo_r": 16, "alvo_v": 0, "grade": "#101317", "grade_o": 100, "grade_b": "#aab6c3", "grade_bo": 40, "grade_l": 1, "grade_r": 16, "grade_v": 0, "risco": "#c3ccd6", "risco_o": 65, "fora": []}) // gerado: nucleo/aparencia.json
    // ---- a aparencia: o que a pessoa escolheu no programa, por cima do padrao. Fica em kwinrc, grupo Script-tuxtiles
    property var v: padrao
    readonly property var divisoes: { const f = v.fora || [], d = todas.filter(m => f.indexOf(m.id) < 0); return d.length ? d : todas; }
    property Ajuste ajuste: Ajuste {}
    function aparencia() {
        let dela = {};
        try { dela = JSON.parse(ajuste.le("Aparencia") || "{}"); } catch (e) {}
        const n = {};
        for (const k in padrao) n[k] = typeof dela[k] === typeof padrao[k] && dela[k] !== null ? dela[k] : padrao[k];
        if (JSON.stringify(n) !== JSON.stringify(v)) { encerra(); if (janela) larga(); v = n; }
    }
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
                if (w === raiz.janela || w.caption === "TuxTiles" && !String(w.resourceClass) || w.minimized || w.deleted || !(w.normalWindow || w.dialog || w.desktopWindow || w.dock) || !w.onAllDesktops && w.desktops.indexOf(d) < 0) continue;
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
    property var tamanhos: ({})        // o tamanho que cada janela tinha antes de encaixar
    readonly property bool miniatura: aberto && janela !== null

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
            const membros = [{ j: eu, fim: fim }], resto = todas.slice();
            for (let i = 0; i < membros.length; i++) { // quem encosta em quem ja esta na linha tambem entra
                const m = pontas(membros[i].j.g, 1 - eixo);
                for (let k = resto.length - 1; k >= 0; k--) {
                    const p = pontas(resto[k].g, eixo), q = pontas(resto[k].g, 1 - eixo), lado = Math.abs(p[0] - x0) <= encosto ? 0 : Math.abs(p[1] - x0) <= encosto ? 1 : -1;
                    if (lado < 0 || q[0] > m[1] + encosto || q[1] < m[0] - encosto) continue;
                    membros.push({ j: resto[k], fim: lado }); resto.splice(k, 1);
                }
            }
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

    function serve(w) { return w && w.normalWindow && w.moveable && w.resizeable && !w.fullScreen && !w.specialWindow; }

    function comecou(w) {
        if (!w.move || !serve(w)) return;
        janela = w; opacidadeAntes = w.opacity; aberto = false; divisao = celula = -1; toque = false;
        saidaVista = null;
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
        if (saida !== saidaVista) { saidaVista = saida; acha(saida); }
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
                d = i; c = raiz.divisoes[i].celulas.findIndex(r => fx >= r[0] && fx < r[0] + r[2] && fy >= r[1] && fy < r[1] + r[3]);
            }
        }
        if (c < 0) d = -1;
        divisao = d; celula = c;
    }
    function terminou(w) {
        if (w !== janela) return;
        const id = String(w.internalId), escolheu = celula >= 0, r = escolheu ? lugar(divisao, celula) : null, antes = tamanhos[id], dedo = toque, outras = vizinhas.slice(), onde = escolheu ? raiz.divisoes[divisao].celulas[celula] : null;
        const qual = divisao, qualCelula = celula, saida = saidaVista;
        larga();
        if (!onde) delete celulas[id];
        if (escolheu) {
            encaixa(w, r, onde, outras, inicial);
            oferece(saida, qual, [qualCelula], [w]);
        } else if (antes) { // saiu do encaixe: volta ao tamanho que tinha
            delete tamanhos[id];
            const g = w.frameGeometry;
            if (!w.tile && w.maximizeMode === 0) {
                const p = KWin.Workspace.cursorPos, parte = dedo ? .5 : (p.x - g.x) / Math.max(1, g.width);
                w.frameGeometry = Qt.rect(Math.round((dedo ? g.x + g.width / 2 : p.x) - parte * antes.w), g.y, antes.w, antes.h);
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
    function encerra() { espera.stop(); oferta = null; vaga = -1; opcoes = []; }
    // as janelas demoram um instante para assumir o tamanho novo; as medidas so valem depois
    property Timer espera: Timer { interval: 260; onTriggered: raiz.proxima() }
    function proxima() {
        if (!oferta || janela || puxada) return encerra();
        acha(oferta.saida);
        // todo lugar que a pessoa ainda nao escolheu nesta rodada e oferecido, mesmo que uma janela de antes esteja ali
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
        janela = null; aberto = false; divisao = celula = -1;
    }
    // a miniatura e um retrato: tira a foto primeiro e so depois esconde a janela (escondida, ela sairia vazia)
    onMiniaturaChanged: if (miniatura) esconde.restart(); else { esconde.stop(); if (janela) janela.opacity = opacidadeAntes; }
    property Timer esconde: Timer { interval: 40; onTriggered: if (raiz.miniatura) raiz.janela.opacity = 0 }

    property var ligacoes: []
    function liga(sinal, f) { sinal.connect(f); ligacoes.push(() => sinal.disconnect(f)); }
    function cuida(w) {
        if (!w || !w.normalWindow) return;
        liga(w.interactiveMoveResizeStarted, () => { encerra(); inicial = w.maximizeMode ? null : { w: w.frameGeometry.width, h: w.frameGeometry.height }; if (w.resize) agarra(w); else comecou(w); });
        liga(w.interactiveMoveResizeStepped, g => { if (w === janela) segue(); else if (puxada && puxada.w === w) leva(g); });
        liga(w.interactiveMoveResizeFinished, () => { solta(w); terminou(w); });
        liga(w.closed, () => { if (oferta && (oferta.postas.indexOf(w) >= 0 || opcoes.indexOf(w) >= 0)) encerra(); if (w === janela) { janela = null; aberto = false; }
            if (puxada) { if (puxada.w === w) puxada = null; else for (const n in puxada.lados) puxada.lados[n].membros = puxada.lados[n].membros.filter(m => m.j.w !== w); }
            delete tamanhos[String(w.internalId)]; delete celulas[String(w.internalId)]; });
    }
    Component.onCompleted: { aparencia(); for (const w of KWin.Workspace.windows) cuida(w); }
    Component.onDestruction: { for (const d of ligacoes) try { d(); } catch (e) {} encerra(); larga(); }
    property Connections escuta: Connections {
        target: KWin.Workspace
        function onWindowAdded(w) { raiz.cuida(w); }
        function onCursorPosChanged() { raiz.segue(); }
        // clicou em outra janela, trocou de area de trabalho ou mexeu nas telas: a pessoa foi fazer outra coisa
        function onWindowActivated(w) { if (raiz.oferta && w && raiz.oferta.postas.indexOf(w) < 0 && w.normalWindow) raiz.encerra(); }
        function onCurrentDesktopChanged() { raiz.encerra(); }
        function onScreensChanged() { raiz.encerra(); }
    }

    property Window escolha: Window {
        id: quadro
        title: "TuxTiles"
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
                        radius: Math.min(12, raiz.v.grade_r); color: sobre.containsMouse ? Qt.alpha(raiz.v.acesa, .25) : raiz.escuro ? "#1affffff" : "#1a000000"
                        border.width: 1; border.color: sobre.containsMouse ? raiz.v.acesa : "#33aab6c3"
                        Kirigami.Icon { id: icone; x: 9; y: 7; width: 18; height: 18; source: cartao.modelData ? cartao.modelData.icon : "" }
                        Text {
                            anchors { left: icone.right; leftMargin: 7; right: parent.right; rightMargin: 9; verticalCenter: icone.verticalCenter }
                            text: cartao.modelData ? cartao.modelData.caption : ""; textFormat: Text.PlainText
                            color: raiz.escuro ? "#eef2f6" : "#14181d"; font.pixelSize: 12; elide: Text.ElideRight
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
        title: "TuxTiles"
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
            readonly property real topo: 14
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
