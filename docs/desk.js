// TuxGrid in the page: the same fourteen layouts and the same gesture as the KWin script
const LAYOUTS = [
  {id: "2-colunas", c: [[0,0,0.5,1],[0.5,0,0.5,1]], en: "Two columns", pt: "Duas colunas"},
  {id: "2-colunas-larga", c: [[0,0,0.666667,1],[0.666667,0,0.333333,1]], en: "Two thirds and one", pt: "Dois terços e um"},
  {id: "2-colunas-larga-direita", c: [[0,0,0.333333,1],[0.333333,0,0.666667,1]], en: "One third and two", pt: "Um terço e dois"},
  {id: "1-mais-2", c: [[0,0,0.5,1],[0.5,0,0.5,0.5],[0.5,0.5,0.5,0.5]], en: "One and two", pt: "Uma e duas"},
  {id: "2-mais-1", c: [[0,0,0.5,0.5],[0,0.5,0.5,0.5],[0.5,0,0.5,1]], en: "Two and one", pt: "Duas e uma"},
  {id: "2-em-cima", c: [[0,0,0.5,0.5],[0.5,0,0.5,0.5],[0,0.5,1,0.5]], en: "Two over one", pt: "Duas sobre uma"},
  {id: "2-embaixo", c: [[0,0,1,0.5],[0,0.5,0.5,0.5],[0.5,0.5,0.5,0.5]], en: "One over two", pt: "Uma sobre duas"},
  {id: "4-partes", c: [[0,0,0.5,0.5],[0.5,0,0.5,0.5],[0,0.5,0.5,0.5],[0.5,0.5,0.5,0.5]], en: "Quarters", pt: "Quatro partes"},
  {id: "3-colunas", c: [[0,0,0.333333,1],[0.333333,0,0.333334,1],[0.666667,0,0.333333,1]], en: "Three columns", pt: "Três colunas"},
  {id: "3-colunas-centro", c: [[0,0,0.25,1],[0.25,0,0.5,1],[0.75,0,0.25,1]], en: "Wide center", pt: "Centro largo"},
  {id: "3-colunas-lados", c: [[0,0,0.375,1],[0.375,0,0.25,1],[0.625,0,0.375,1]], en: "Narrow center", pt: "Centro estreito"},
  {id: "2-linhas", c: [[0,0,1,0.5],[0,0.5,1,0.5]], en: "Two rows", pt: "Duas linhas"},
  {id: "3-linhas", c: [[0,0,1,0.333333],[0,0.333333,1,0.333334],[0,0.666667,1,0.333333]], en: "Three rows", pt: "Três linhas"},
  {id: "6-partes", c: [[0,0,0.333333,0.5],[0.333333,0,0.333334,0.5],[0.666667,0,0.333333,0.5],[0,0.5,0.333333,0.5],[0.333333,0.5,0.333334,0.5],[0.666667,0.5,0.333333,0.5]], en: "Six parts", pt: "Seis partes"},
];
const desk = document.getElementById("desk"), panel = desk.querySelector(".panel"), line = desk.querySelector(".line"), ghost = desk.querySelector(".ghost");
const AREA = {x: 0, y: 0, w: 1, h: .935};   // above the taskbar, as fractions of the desk
const GAP = .006;
let lang = "en";

function drawLayout(into, d, buttons) {
  const box = document.createElement("div");
  box.className = "lay";
  LAYOUTS[d].c.forEach((r, c) => {
    const cell = document.createElement(buttons ? "button" : "i");
    cell.className = "cell";
    cell.dataset.d = d; cell.dataset.c = c;
    Object.assign(cell.style, {left: `calc(${r[0] * 100}% + 2px)`, top: `calc(${r[1] * 100}% + 2px)`, width: `calc(${r[2] * 100}% - 4px)`, height: `calc(${r[3] * 100}% - 4px)`});
    if (buttons) { cell.type = "button"; cell.style.border = "0"; cell.style.padding = "0"; }
    box.append(cell);
  });
  into.append(box);
  return box;
}
LAYOUTS.forEach((_, d) => drawLayout(panel, d, false));

const picks = document.getElementById("picks");
LAYOUTS.forEach((l, d) => {
  const card = document.createElement("div");
  card.className = "pick";
  drawLayout(card, d, true);
  const name = document.createElement("span");
  name.dataset.en = l.en; name.dataset.pt = l.pt; name.textContent = l.en;
  card.append(name);
  picks.append(card);
});

// a place in the desk, in percent
function place(d, c) {
  const r = LAYOUTS[d].c[c];
  const x = AREA.x + r[0] * AREA.w, y = AREA.y + r[1] * AREA.h;
  return {left: (x + GAP) * 100, top: (y + GAP) * 100, width: (r[2] * AREA.w - 2 * GAP) * 100, height: (r[3] * AREA.h - 2 * GAP) * 100};
}
function put(win, p) { for (const k in p) win.style[k] = p[k] + "%"; }
function now(win) { return {left: parseFloat(win.style.left), top: parseFloat(win.style.top), width: parseFloat(win.style.width), height: parseFloat(win.style.height)}; }
function raise(win) { desk.querySelectorAll(".win").forEach(w => w.style.zIndex = w === win ? 2 : 1); }

let drag = null;
desk.querySelectorAll(".win").forEach(win => {
  const bar = win.querySelector(".bar");
  win.addEventListener("pointerdown", () => raise(win));
  bar.addEventListener("pointerdown", e => {
    e.preventDefault();
    const b = desk.getBoundingClientRect(), p = now(win);
    drag = {win, id: e.pointerId, dx: (e.clientX - b.left) / b.width * 100 - p.left, dy: (e.clientY - b.top) / b.height * 100 - p.top, open: false, d: -1, c: -1};
    raise(win);
    win.classList.add("drag");
    line.classList.add("on");
  });
});

function lit(d, c) {
  panel.querySelectorAll(".cell").forEach(el => el.classList.toggle("lit", +el.dataset.d === d && +el.dataset.c === c));
  if (c >= 0) { put(ghost, place(d, c)); ghost.classList.add("on"); } else ghost.classList.remove("on");
}

window.addEventListener("pointermove", e => {
  if (!drag || e.pointerId !== drag.id) return;
  const b = desk.getBoundingClientRect(), x = (e.clientX - b.left) / b.width * 100, y = (e.clientY - b.top) / b.height * 100;
  const pb = panel.getBoundingClientRect(), py = (pb.bottom - b.top) / b.height * 100, half = pb.width / b.width * 50;
  const slack = drag.open ? 6 : 0;
  drag.open = y < (drag.open ? py : 14) + slack && Math.abs(x - 50) < half + 3 + slack;
  panel.classList.toggle("open", drag.open);
  line.classList.toggle("open", drag.open);
  const win = drag.win;
  if (drag.snapped && !drag.open) {          // pulled out of its place: the old size comes back, under the finger
    const p = now(win), part = drag.dx / p.width;
    win.style.width = drag.snapped.width + "%"; win.style.height = drag.snapped.height + "%";
    drag.dx = part * drag.snapped.width; drag.dy = Math.min(drag.dy, 4);
    delete win.dataset.before; drag.snapped = null;
  }
  win.style.left = x - drag.dx + "%"; win.style.top = Math.max(-2, y - drag.dy) + "%";
  win.style.setProperty("--ox", drag.dx / now(win).width * 100 + "%");
  win.style.setProperty("--oy", drag.dy / now(win).height * 100 + "%");
  win.classList.toggle("mini", drag.open);
  drag.d = drag.c = -1;
  if (drag.open) {
    win.style.pointerEvents = "none";
    const el = document.elementFromPoint(e.clientX, e.clientY);
    win.style.pointerEvents = "";
    if (el && el.classList.contains("cell") && panel.contains(el)) { drag.d = +el.dataset.d; drag.c = +el.dataset.c; }
  }
  lit(drag.d, drag.c);
}, {passive: true});

function snap(win, d, c) {
  if (!win.dataset.before) win.dataset.before = JSON.stringify(now(win));
  put(win, place(d, c));
}

function end(e) {
  if (!drag || e.pointerId !== drag.id) return;
  const {win, d, c} = drag;
  win.classList.remove("drag", "mini");
  panel.classList.remove("open"); line.classList.remove("on", "open");
  lit(-1, -1);
  if (c >= 0) snap(win, d, c);
  drag = null;
}
window.addEventListener("pointerup", end);
window.addEventListener("pointercancel", end);

// remember the size before snapping, so pulling a window out gives it back
desk.addEventListener("pointerdown", () => {
  if (drag && drag.win.dataset.before) drag.snapped = JSON.parse(drag.win.dataset.before);
});

// the cards below also snap: the window on top goes to the place touched
picks.addEventListener("click", e => {
  const cell = e.target.closest(".cell");
  if (!cell) return;
  const top = [...desk.querySelectorAll(".win")].sort((a, b) => (b.style.zIndex || 0) - (a.style.zIndex || 0))[0];
  snap(top, +cell.dataset.d, +cell.dataset.c);
  if (desk.getBoundingClientRect().bottom < 0) desk.scrollIntoView({behavior: "smooth", block: "center"});
});
picks.querySelectorAll(".cell").forEach(cell => {
  const l = LAYOUTS[cell.dataset.d];
  cell.setAttribute("aria-label", `${l.en}, ${+cell.dataset.c + 1}`);
});

// English and Portuguese, from the attributes of each element
const button = document.querySelector(".lang");
document.querySelectorAll("[data-pt]").forEach(el => { el.dataset.en ??= el.innerHTML; });
function speak(to) {
  lang = to;
  document.documentElement.lang = to === "pt" ? "pt-BR" : "en";
  document.querySelectorAll("[data-pt]").forEach(el => {
    el.innerHTML = to === "pt" ? el.dataset.pt : el.dataset.en;
  });
  document.querySelectorAll("[data-pt-alt]").forEach(el => {
    el.dataset.enAlt ??= el.alt;
    el.alt = to === "pt" ? el.dataset.ptAlt : el.dataset.enAlt;
  });
  desk.dataset.enLabel ??= desk.getAttribute("aria-label");
  desk.setAttribute("aria-label", to === "pt" ? desk.dataset.ptLabel : desk.dataset.enLabel);
  button.textContent = to === "pt" ? "EN" : "PT";
  button.setAttribute("aria-label", to === "pt" ? "English" : "Português");
}
button.addEventListener("click", () => { speak(lang === "pt" ? "en" : "pt"); try { localStorage.lang = lang; } catch (_) {} });
let first = "en";
try { first = localStorage.lang || (navigator.language.startsWith("pt") ? "pt" : "en"); } catch (_) {}
if (first === "pt") speak("pt");
// the other languages, with the flags; without them the button above goes on
import("/idiomas/vida.js?v=2").then(m => m.page(button, new URL("textos.js?v=2", document.baseURI).href, (k, say) => { speak(k === "pt" ? "pt" : "en"); document.title = say("TuxGrid: snap layouts for KDE Plasma"); },
  { cards: ".steps li, .pick, .gift", leads: "section h2", texts: "h2, h3, p:not(:has(a, button)), .steps span" })).catch(() => {});
