"use strict";
/* A pagina do programa: de um lado o painel como ele aparece ao arrastar uma janela, do outro o que se pode mudar nele. */
const $ = id => document.getElementById(id);
const E = { v: null, padrao: {}, divisoes: [], textos: {}, guia: "modelos", parte: {}, sobre: [0, 0] };
const t = chave => E.textos[chave] || chave;
const pede = window.demo || (o => window.webkit.messageHandlers.app.postMessage(JSON.stringify(o)));
const faz = (tipo, com = {}, ...dentro) => { const e = Object.assign(document.createElement(tipo), com); e.append(...dentro.filter(Boolean)); return e; };
const desenho = d => { const e = document.createElement("template"); e.innerHTML = `<svg viewBox="0 0 24 24">${d}</svg>`; return e.content.firstChild; };
const DESENHOS = {
  amor: '<path d="M19.500 12.572 12 20l-7.500-7.428A5 5 0 1 1 12 6.006a5 5 0 1 1 7.500 6.572"/>',
  modelos: '<rect x="3" y="4" width="8" height="16" rx="2"/><rect x="14" y="4" width="7" height="7" rx="2"/><rect x="14" y="14" width="7" height="6" rx="2"/>', painel: '<rect x="3" y="4" width="18" height="16" rx="3"/><path d="M7 8h10"/>',
  cards: '<rect x="3" y="6" width="18" height="12" rx="3"/><rect x="6" y="9" width="5" height="6" rx="1"/><rect x="13" y="9" width="5" height="6" rx="1"/>', destino: '<rect x="3" y="4" width="18" height="16" rx="3" stroke-dasharray="3 3"/><path d="M12 8v7m-3-3 3 3 3-3"/>',
  completar: '<rect x="3" y="4" width="7" height="16" rx="2"/><path d="M17.5 9v6M14.5 12h6"/>', desfaz: '<path d="M8 5 4 9l4 4M4 9h10a5 5 0 0 1 0 10h-3"/>', refaz: '<path d="m16 5 4 4-4 4M20 9H10a5 5 0 0 0 0 10h3"/>' };
const ACOES = { lados: '<rect class="a" x="1" y="4" width="10" height="16" rx="2"/><rect class="b" x="13" y="4" width="10" height="16" rx="2"/><path d="M6 10h12m-2-2 2 2-2 2M18 14H6m2 2-2-2 2-2"/>', meio: '<rect class="b" x="1" y="4" width="10" height="16" rx="2"/><rect class="b" x="13" y="4" width="10" height="16" rx="2"/><path class="c" d="M12 2v20"/>', girar: '<rect class="b" x="1" y="4" width="22" height="7" rx="2"/><rect class="b" x="1" y="13" width="22" height="7" rx="2"/><path d="M16 9.500A5 5 0 1 0 17 13M17 6.500V10H13.500"/>' };
const CORES = ["#3daee9", "#a855f7", "#ec4899", "#ef4444", "#f97316", "#eab308", "#22c55e", "#14b8a6", "#0a0a0a", "#15181d", "#353c45", "#7d8a98", "#c9d3dd", "#ffffff"];

// ---- cores
const rgb = c => [1, 3, 5].map(i => parseInt(c.slice(i, i + 2), 16));
const hexa = v => "#" + v.map(x => Math.max(0, Math.min(255, Math.round(x))).toString(16).padStart(2, "0")).join("");
const com = (cor, parte) => `rgb(${rgb(cor).join(" ")} / ${parte}%)`;
const clara = c => { const [r, g, b] = rgb(c); return .299 * r + .587 * g + .114 * b > 140; };
function hsv([r, g, b]) { const v = Math.max(r, g, b), d = v - Math.min(r, g, b), h = !d ? 0 : v === r ? ((g - b) / d + 6) % 6 : v === g ? (b - r) / d + 2 : (r - g) / d + 4; return [h * 60, v ? d / v : 0, v / 255]; }
function deHsv(h, s, v) { return [5, 3, 1].map(n => { const k = (n + h / 60) % 6; return 255 * (v - v * s * Math.max(0, Math.min(k, 4 - k, 1))); }); }
let escolhendo = null;
function escolhe(botao, cor, diz) {
  const caixa = $("cores"); let [h, s, v] = hsv(rgb(cor));
  const campo = faz("div", { id: "campo" }, faz("i")), matiz = faz("input", { type: "range", min: 0, max: 359, ariaLabel: t("cor") }), escrita = faz("input", { type: "text", maxLength: 7, spellcheck: false, ariaLabel: "Hex" });
  const mostra = (fala = true) => { const agora = hexa(deHsv(h, s, v)); caixa.style.setProperty("--matiz", hexa(deHsv(h, 1, 1))); campo.firstChild.style.cssText = `left:${s * 100}%;top:${(1 - v) * 100}%;background:${agora}`; matiz.value = h; if (document.activeElement !== escrita) escrita.value = agora; if (fala) diz(agora); };
  const em = e => { const r = campo.getBoundingClientRect(); s = Math.max(0, Math.min(1, (e.clientX - r.left) / r.width)); v = 1 - Math.max(0, Math.min(1, (e.clientY - r.top) / r.height)); mostra(); };
  campo.onpointerdown = e => { campo.setPointerCapture(e.pointerId); em(e); campo.onpointermove = em; }; campo.onpointerup = campo.onpointercancel = () => { campo.onpointermove = null; };
  matiz.oninput = () => { h = +matiz.value; if (s < .05) s = .8; if (v < .1) v = .9; mostra(); };
  escrita.oninput = () => { if (/^#?[0-9a-f]{6}$/i.test(escrita.value)) { [h, s, v] = hsv(rgb("#" + escrita.value.replace("#", "").toLowerCase())); mostra(); } };
  caixa.replaceChildren(campo, matiz, escrita); mostra(false); caixa.hidden = false; escolhendo = botao;
  const r = botao.getBoundingClientRect();
  caixa.style.left = Math.max(8, Math.min(innerWidth - 270, r.left - 275)) + "px"; caixa.style.top = Math.max(8, Math.min(innerHeight - caixa.offsetHeight - 8, r.top - 60)) + "px";
}
function fechaCores() { if (!escolhendo) return; escolhendo = null; $("cores").hidden = true; controles(); }
addEventListener("pointerdown", e => { if (escolhendo && !$("cores").contains(e.target) && !escolhendo.contains(e.target)) setTimeout(fechaCores); });
addEventListener("keydown", e => { if (e.key === "Escape") fechaCores(); if (e.ctrlKey && !e.target.matches("[type=text]") && /^[zy]$/i.test(e.key)) { e.preventDefault(); volta(...(e.key.toLowerCase() === "z" && !e.shiftKey ? [antes, depois] : [depois, antes])); } });

// ---- mudar, desfazer
const antes = [], depois = []; let ultima = 0;
function guarda() { const agora = JSON.stringify(E.v); if (antes.at(-1) !== agora && Date.now() - ultima > 700) { antes.push(agora); if (antes.length > 80) antes.shift(); } ultima = Date.now(); depois.length = 0; }
function muda(o, refazLado = true) { guarda(); Object.assign(E.v, o); valeu(); if (refazLado) controles(); }
function valeu() { previa(); botoes(); pede({ faz: "grava", v: E.v }); }
function volta(de, para) { if (!de.length) return; fechaCores(); para.push(JSON.stringify(E.v)); E.v = JSON.parse(de.pop()); ultima = 0; valeu(); controles(); }
function botoes() { $("desfaz").disabled = !antes.length; $("refaz").disabled = !depois.length; $("tudo").disabled = JSON.stringify(E.v) === JSON.stringify(E.padrao); }

// ---- o lado
const cartao = (nome, ...dentro) => faz("div", { className: "cartao" }, nome && faz("div", { className: "topo" }, faz("h2", { textContent: nome })), ...dentro);
function cor(campo, nome) {
  const agora = E.v[campo], lista = CORES.includes(agora) ? CORES : [agora, ...CORES], linha = faz("div", { className: "tintas" });
  for (const c of lista.slice(0, 15)) { const b = faz("button", { title: c, ariaLabel: c, style: `background:${c}`, onclick: () => muda({ [campo]: c }) }); b.ariaPressed = c === agora; linha.append(b); }
  const mais = faz("button", { className: "mais", title: t("outra_cor"), ariaLabel: t("outra_cor") });
  mais.onclick = () => escolhendo ? fechaCores() : escolhe(mais, E.v[campo], c => { linha.querySelectorAll("[aria-pressed=true]").forEach(b => { b.ariaPressed = false; }); muda({ [campo]: c }, false); });
  linha.append(mais);
  return cartao(nome, linha);
}
function barra(campo, nome, menor, maior, sinal) {
  const diz = faz("output", { textContent: E.v[campo] + sinal }), b = faz("input", { type: "range", min: menor, max: maior, value: E.v[campo], ariaLabel: nome });
  b.oninput = () => { diz.textContent = b.value + sinal; muda({ [campo]: +b.value }, false); }; b.onchange = () => controles();
  const era = E.v[campo] !== E.padrao[campo] && faz("button", { textContent: t("restaurar"), onclick: () => muda({ [campo]: E.padrao[campo] }) });
  return faz("div", { className: "cartao" }, faz("div", { className: "topo" }, faz("h2", { textContent: nome }), diz, era), b);
}
const antesDe = (junto, nome, resto) => junto ? `${t(nome)}: ${t(resto).toLowerCase()}` : t(resto);
const fundo = (k, vidro, junto) => [cor(k, junto ? t("fundo") : t("cor")), barra(k + "_o", antesDe(junto, "fundo", "opacidade"), 0, 100, "%"), vidro && barra(k + "_v", t("vidro"), 0, 100, "%")];
const borda = (k, junto) => [cor(k + "_b", junto ? t("borda") : t("cor")), barra(k + "_bo", antesDe(junto, "borda", "opacidade"), 0, 100, "%"), k !== "acesa" && barra(k + "_l", antesDe(junto, "borda", "espessura"), 0, 6, " px"), k !== "acesa" && barra(k + "_r", t("curva"), 0, 28, " px")];
const tudo = (k, vidro) => [[t("fundo"), () => fundo(k, vidro)], [t("borda"), () => borda(k)]], junto = k => () => [...fundo(k, false, true), ...borda(k, true)];
/* guia: [nome da parte, o que ela mostra] */
const GUIAS = {
  modelos: () => [["", () => [modelos(), apoio()]]],
  painel: () => [...tudo("painel", true), [t("tamanho"), () => [barra("tamanho", t("tamanho"), 56, 130, " px")]], [t("linha"), () => [cor("risco", t("cor")), barra("risco_o", t("opacidade"), 0, 100, "%")]]],
  cards: () => [[t("cards"), junto("card")], [t("interno"), junto("celula")], [t("selecionado"), junto("acesa")]],
  destino: () => tudo("alvo", true),
  completar: () => segue() ? [["", () => [chave()]]] : [[t("fundo"), () => [E.modo && chave(), ...fundo("grade", true)]], [t("borda"), () => borda("grade")], [t("cards"), () => [cor("acao", t("fundo")), cor("acao_b", t("detalhes")), barra("acao_l", antesDe(true, "borda", "espessura"), 0, 6, " px")]]] };
const segue = () => !!(E.modo && E.v.segue), vista = () => segue() ? { ...E.v, ...doModo(E.modo, E.papel) } : E.v;
/* ligada, o painel segue as janelas; desligada, comeca de como ele esta agora */
function chave() {
  const c = faz("input", { type: "checkbox", checked: segue() }), rotulo = faz("label", { className: "topo chave" }, faz("h2", { textContent: t("igual") }), c, faz("i")); c.setAttribute("role", "switch");
  c.onchange = () => muda(c.checked ? { segue: 1 } : { ...doModo(E.modo, E.papel), segue: 0 });
  return faz("div", { className: "cartao" }, rotulo, faz("p", { className: "nota", textContent: t("igual_nota") }));
}
const celulas = (d, dentro) => d.celulas.map(([x, y, l, a]) => faz("i", { style: `left:calc(${x * 100}% + ${dentro}px);top:calc(${y * 100}% + ${dentro}px);width:calc(${l * 100}% - ${2 * dentro}px);height:calc(${a * 100}% - ${2 * dentro}px)` }));
const apoiar = () => pede({ faz: "apoio" });
const apoio = () => faz("div", { className: "cartao amor" }, desenho(DESENHOS.amor), faz("div", {}, faz("h2", { textContent: t("apoio") }), faz("p", { className: "nota", textContent: t("apoio_nota") })), faz("button", { textContent: t("apoiar"), onclick: apoiar }));
/* perguntado uma vez so, depois de semanas de uso */
function convida() {
  const caixa = $("convite"), fecha = () => { caixa.hidden = true; }, nao = faz("button", { textContent: t("nao_obrigado"), onclick: fecha });
  caixa.replaceChildren(faz("div", { className: "amor" }, desenho(DESENHOS.amor), faz("h2", { textContent: t("apoio_pergunta") }), faz("p", { className: "nota", textContent: t("apoio_nota") }), faz("div", { className: "respostas" }, nao, faz("button", { textContent: t("apoiar"), onclick: () => { apoiar(); fecha(); } }))));
  caixa.hidden = false; nao.focus();
}
function modelos() {
  const caixa = faz("div", { className: "modelos" });
  E.divisoes.forEach(d => { const fora = E.v.fora.includes(d.id), b = faz("button", { ariaLabel: d.id }, faz("span", {}, ...celulas(d, 1.5))); b.ariaPressed = !fora; b.disabled = !fora && E.v.fora.length === E.divisoes.length - 1; b.onclick = () => muda({ fora: fora ? E.v.fora.filter(i => i !== d.id) : [...E.v.fora, d.id] }); caixa.append(b); });
  return caixa;
}
function controles() {
  const nomes = Object.keys(GUIAS), partes = GUIAS[E.guia](), qual = Math.min(E.parte[E.guia] || 0, partes.length - 1), alto = $("controles").scrollTop;
  $("guias").replaceChildren(...nomes.map(n => { const b = faz("button", { onclick: () => { fechaCores(); E.guia = n; controles(); previa(); $("controles").scrollTop = 0; } }, desenho(DESENHOS[n]), faz("span", { textContent: t(n) })); b.role = "tab"; b.ariaSelected = n === E.guia; return b; }));
  $("folha").className = E.guia === nomes[0] ? "primeira" : E.guia === nomes.at(-1) ? "ultima" : "";
  $("partes").hidden = partes.length < 2;
  $("partes").replaceChildren(...partes.map(([nome], i) => { const b = faz("button", { textContent: nome, onclick: () => { fechaCores(); E.parte[E.guia] = i; controles(); $("controles").scrollTop = 0; } }); b.ariaPressed = i === qual; return b; }));
  $("controles").replaceChildren(...partes[qual][1]().filter(Boolean)); $("controles").scrollTop = alto;
}

// ---- a previa, desenhada como o tuxgrid.qml desenha
const veste = (e, k) => { const v = vista(); e.style.background = com(v[k], v[k + "_o"]); e.style.border = `${v[k + "_l"]}px solid ${com(v[k + "_b"], v[k + "_bo"])}`; e.style.borderRadius = v[k + "_r"] + "px"; const desfoque = v[k + "_v"] ? `blur(${(1 + v[k + "_v"] * .14).toFixed(1)}px)` : "none"; e.style.webkitBackdropFilter = e.style.backdropFilter = desfoque; };
function previa() {
  const v = E.v, tela = $("tela");
  if (!tela.firstChild) {
    const texto = "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. ".repeat(14);
    tela.append(faz("div", { className: "janela", style: "left:4%;top:3%;width:58%;height:76%", textContent: texto }), faz("div", { className: "janela escura", style: "left:46%;top:16%;width:50%;height:74%", textContent: texto }), faz("div", { id: "alvo" }), faz("div", { id: "grade" }, ...["lados", "meio", "girar"].map(n => faz("b", {}, desenho(ACOES[n])))), faz("div", { id: "risco" }), faz("div", { id: "painel" }));
    new ResizeObserver(() => previa()).observe(tela);
  }
  let d = E.divisoes.filter(m => !v.fora.includes(m.id)); const larga = tela.clientWidth;
  // na tela de verdade o painel ocupa ate 94% da largura; aqui, a mesma parte
  const cada = Math.min(v.tamanho, (1536 * .94 - 12) / d.length - 10), cabem = Math.max(3, Math.floor((larga * .96 - 14) / (cada + 10)));
  if (E.guia !== "modelos") d = d.slice(0, cabem);  // para mexer nos detalhes, do tamanho de verdade: os que couberem
  if (E.sobre[0] >= d.length) E.sobre = [0, 0];
  const escala = Math.min(1, larga * .96 / (d.length * (cada + 10) + 14));
  const painel = $("painel"); veste(painel, "painel"); painel.style.zoom = escala;
  for (const [nome, valor] of [["--cf", com(v.card, v.card_o)], ["--cb", com(v.card_b, v.card_bo)], ["--cl", v.card_l + "px"], ["--cr", v.card_r + "px"], ["--if", com(v.celula, v.celula_o)], ["--ib", com(v.celula_b, v.celula_bo)], ["--il", v.celula_l + "px"], ["--ir", v.celula_r + "px"], ["--sf", com(v.acesa, v.acesa_o)], ["--sb", com(v.acesa_b, v.acesa_bo)]]) painel.style.setProperty(nome, valor);
  painel.replaceChildren(...d.map((m, i) => { const e = faz("div", { className: "modelo", style: `width:${cada}px;height:${Math.round(cada * .64)}px` }, ...celulas(m, 1)); [...e.children].forEach((c, j) => { c.classList.toggle("acesa", E.sobre[0] === i && E.sobre[1] === j); c.onpointerenter = c.onclick = () => { E.sobre = [i, j]; painel.querySelectorAll(".acesa").forEach(x => x.classList.remove("acesa")); c.classList.add("acesa"); aponta(d); }; }); return e; }));
  const risco = $("risco"); risco.style.background = com(v.risco, v.risco_o); risco.style.width = "40%"; risco.hidden = !(E.guia === "painel" && (E.parte.painel || 0) === 3); painel.style.top = risco.hidden ? "14px" : "22px";
  veste($("alvo"), "alvo"); aponta(d);
}
function aponta(d) {
  const [x, y, l, a] = d[E.sobre[0]].celulas[E.sobre[1]] || [0, 0, 1, 1], alvo = $("alvo"), grade = $("grade"), onde = `left:calc(${x * 100}% + 6px);top:calc(${y * 100}% + 6px);width:calc(${l * 100}% - 12px);height:calc(${a * 100}% - 12px)`;
  for (const p of onde.split(";")) { const i = p.indexOf(":"); alvo.style.setProperty(p.slice(0, i), p.slice(i + 1)); }
  $("painel").hidden = E.guia === "completar"; grade.hidden = !$("painel").hidden; veste(grade, "grade"); for (const [nome, valor] of [["--af", vista().acao], ["--ab", vista().acao_b], ["--al", vista().acao_l + "px"], ["--at", clara(vista().acao) ? "#14181d" : "#eef2f6"], ["--ar", Math.max(4, vista().grade_r - 6) + "px"]]) grade.style.setProperty(nome, valor);
  grade.style.left = "50%"; grade.style.top = "50%"; grade.style.translate = "-50% -50%";
}

window.recebe = o => {
  Object.assign(E, o); document.documentElement.lang = E.textos._; document.documentElement.dir = E.textos._ === "ar" ? "rtl" : "ltr";
  document.querySelector("h1").textContent = E.nome; $("versao").textContent = E.versao; $("dica").textContent = t("dica"); $("tudo").textContent = t("restaurar");
  $("chave").firstElementChild.textContent = t("ligado"); const c = $("chave").querySelector("input"); c.checked = E.ligado; c.onchange = () => pede({ faz: "liga", sim: c.checked });
  for (const [id, nome, ...onde] of [["desfaz", "desfazer", antes, depois], ["refaz", "refazer", depois, antes]]) { $(id).replaceChildren(desenho(DESENHOS[id])); $(id).title = $(id).ariaLabel = t(nome); $(id).onclick = () => volta(...onde); }
  $("tudo").onclick = () => { ultima = 0; muda(JSON.parse(JSON.stringify(E.padrao))); };
  $("amor").replaceChildren(desenho(DESENHOS.amor)); $("amor").title = $("amor").ariaLabel = t("apoio"); $("amor").onclick = apoiar;
  controles(); previa(); botoes(); if (o.convite) convida();
};
pede({ faz: "comeca" });
