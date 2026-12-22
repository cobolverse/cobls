import { $, $$, esc, cobol, editor, json, loadWasm } from "./kit.js";

const [site, cobls] = await Promise.all([json("data/site.json"), loadWasm("cobls.wasm")]);
$("[data-commit]").textContent = site.commit.slice(0, 7);
$("[data-commit]").href = `https://github.com/cobolverse/cobls/commit/${site.commit}`;

// The hovers are Markdown: bold, code, a code block, and tables.
const inline = (s) => esc(s).replace(/`([^`]+)`/g, "<code>$1</code>").replace(/\*\*([^*]+)\*\*/g, "<b>$1</b>").replace(/\*([^*]+)\*/g, "<i>$1</i>");
function markdown(text) {
  return text.split(/(```[\s\S]*?```)/).map((part) => {
    if (part.startsWith("```")) return `<pre>${cobol(part.replace(/^```\w*\n|\n?```$/g, ""))}</pre>`;
    return part.split(/\n{2,}/).filter((p) => p.trim()).map((p) => {
      const rows = p.trim().split("\n");
      if (!/^\|[\s:|-]+\|$/.test(rows[1] ?? "")) return `<p>${inline(p.trim())}</p>`;
      const cells = (r, tag) => `<tr>${r.slice(1, -1).split("|").map((c) => `<${tag}>${inline(c.trim())}</${tag}>`).join("")}</tr>`;
      return `<div class="scroll"><table>${cells(rows[0], "th")}${rows.slice(2).map((r) => cells(r, "td")).join("")}</table></div>`;
    }).join("");
  }).join("");
}

let state = { items: [], words: [] }, current = -1, drawn = -1;
const up = (i) => { const line = []; for (; i !== null && i !== undefined; i = state.items[i].parent) line.push(i); return line; };

/** Every place an item's bytes are: one offset per occurrence, its own and its groups'. */
const places = (i) => up(i).reduce((at, a) => {
  const { occurs, size } = state.items[a];
  return occurs > 1 ? at.flatMap((o) => Array.from({ length: occurs }, (_, k) => o + k * size)) : at;
}, [state.items[i].offset]);

function drawRuler(record) {
  const total = state.items[record].size * state.items[record].occurs, lanes = [];
  state.items.forEach((it, i) => {
    if (!it.stored || it.group || it.record !== record || !it.size) return;
    const lane = up(i).filter((a) => state.items[a].redefines).length;
    (lanes[lane] ??= []).push(...places(i).map((at) =>
      `<button type="button" data-i="${i}" title="${esc(it.name)}" style="left:${(100 * at) / total}%;width:${(100 * it.size) / total}%">${esc(it.name)}</button>`));
  });
  const step = total > 400 ? 50 : 10;
  const ticks = Array.from({ length: Math.ceil(total / step) }, (_, k) => `<b style="left:${(100 * k * step) / total}%">${k * step}</b>`);
  const rule = $(".rule");
  rule.style.setProperty("--bytes", total);
  rule.innerHTML = `<div class="ticks">${ticks.join("")}</div>` + Array.from(lanes, (l) => `<div class="lane">${(l ?? []).join("")}</div>`).join("");
  drawn = record;
}

function select(i) {
  current = i;
  const it = state.items[i];
  if (!it) return;
  if (it.record !== undefined && it.record !== null && it.record !== drawn && state.items[it.record].size) drawRuler(it.record);
  $("#hover").innerHTML = markdown(it.hover);
  $$(".lane button").forEach((b) => {
    b.classList.toggle("on", Number(b.dataset.i) === i);
    b.classList.toggle("in", Number(b.dataset.i) !== i && up(Number(b.dataset.i)).includes(i));
  });
  src.mark((n) => (n === it.line ? "hit" : ""));
}

function analyse(text) {
  const name = state.items[current]?.name;
  state = cobls({ source: text, binarySize: $("#binary").value });
  $("#problems").innerHTML = state.diagnostics.map((d) => `<p class="bad">${esc(d)}</p>`).join("");
  drawn = -1;
  let i = state.items.findIndex((it) => it.name === name);
  if (i < 0) i = state.items.findIndex((it) => it.stored && !it.group);
  select(i);
}

const src = editor($("#src"), { label: "COBOL source", onChange: analyse });
$("#binary").onchange = () => analyse(src.text);
$("#ruler").addEventListener("click", (e) => { const b = e.target.closest("button"); if (b) { select(Number(b.dataset.i)); src.show(state.items[current].line); } });

const wordAt = (line, col) => state.words.find(([l, c, n]) => l === line && col >= c && col < c + n)?.[3];
const point = (item) => { if (item !== undefined && item !== current) select(item); };

const probe = document.createElement("span");
probe.textContent = "0".repeat(100);
probe.style.cssText = "position:absolute;visibility:hidden";
src.pre.parentElement.append(probe);
src.area.addEventListener("pointermove", (e) => {
  probe.style.font = getComputedStyle(src.area).font;
  const box = src.area.getBoundingClientRect(), style = getComputedStyle(src.area);
  point(wordAt(Math.floor((e.clientY - box.top - parseFloat(style.paddingTop)) / parseFloat(style.lineHeight)) + 1,
    Math.floor((e.clientX - box.left - parseFloat(style.paddingLeft)) / (probe.offsetWidth / 100)) + 1));
});
for (const event of ["keyup", "click"]) src.area.addEventListener(event, () => {
  const before = src.area.value.slice(0, src.area.selectionStart).split("\n");
  point(wordAt(before.length, before.at(-1).length + 1));
});

src.set(site.source);
select(state.items.findIndex((it) => it.name === "CUST-BALANCE"));
