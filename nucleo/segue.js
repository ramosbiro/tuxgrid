/* O painel das bordas igual as janelas: do modo do TuxStyle saem a cor, a opacidade, a borda, a curva e o vidro; os cards ficam inteiros, nas duas cores dos icones. */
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
