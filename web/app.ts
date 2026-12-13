type Group = {
  ano: number;
  area: string;
  modalidade: string;
  respostas: number;
  linguagens: Record<string, number>;
};
const select = (id: string) => document.getElementById(id) as HTMLSelectElement;
const year = select("year"),
  area = select("area"),
  mode = select("mode");
const format = (n: number) => n.toLocaleString("pt-BR");
const labels: Record<string, string> = {
  remoto: "Remoto",
  hibrido: "Híbrido",
  presencial: "Presencial",
};
const colors: Record<string, string> = {
  remoto: "#166c82",
  hibrido: "#ed7936",
  presencial: "#6656ae",
  "Não informado": "#96a6bc",
};
function add(parent: Element, tag: string, text = "") {
  const node = document.createElement(tag);
  node.textContent = text;
  parent.append(node);
  return node;
}
function init(data: Group[]) {
  for (const [field, values, initial] of [
    [year, data.map((r) => String(r.ano)), "Todos"],
    [area, data.map((r) => r.area).filter((v) => v !== "Todas"), "Todas"],
    [mode, data.map((r) => r.modalidade), "Todas"],
  ] as const) {
    field.add(new Option(initial, ""));
    for (const value of [...new Set(values)].sort())
      field.add(new Option(labels[value] ?? value, value));
  }
  function render() {
    const languages = new Map<string, number>(),
      modes = new Map<string, number>();
    let total = 0;
    for (const row of data) {
      if (
        row.area !== (area.value || "Todas") ||
        (year.value && +year.value !== row.ano) ||
        (mode.value && mode.value !== row.modalidade)
      )
        continue;
      total += row.respostas;
      modes.set(
        row.modalidade,
        (modes.get(row.modalidade) ?? 0) + row.respostas,
      );
      for (const [name, n] of Object.entries(row.linguagens))
        languages.set(name, (languages.get(name) ?? 0) + n);
    }
    const percent = (n: number) =>
      total
        ? (n / total).toLocaleString("pt-BR", {
            style: "percent",
            maximumFractionDigits: 1,
          })
        : "0%";
    const ranking = [...languages].sort((a, b) => b[1] - a[1]);
    const metrics = document.querySelector("section")!,
      rank = document.getElementById("rank")!,
      ring = document.getElementById("ring")!,
      legend = document.getElementById("legend")!;
    for (const target of [metrics, rank, ring, legend])
      target.replaceChildren();
    for (const [label, value] of [
      ["Respostas", format(total)],
      ["Linguagens citadas", format(languages.size)],
      ["Linguagem mais usada", ranking[0]?.[0] ?? "Sem dados"],
    ]) {
      add(add(metrics, "div", label), "b", value);
    }
    if (!ranking.length) rank.textContent = "Sem respostas para estes filtros.";
    for (const [name, n] of ranking.slice(0, 10)) {
      const row = add(rank, "div");
      row.className = "row";
      add(row, "span", name);
      const bar = add(row, "meter") as HTMLMeterElement;
      bar.max = total;
      bar.value = n;
      bar.setAttribute("aria-label", name);
      row.title = format(n) + " respostas";
      add(row, "b", percent(n));
    }
    let start = 0;
    const segments: string[] = [];
    for (const [name, n] of [...modes].sort((a, b) => b[1] - a[1])) {
      const end = start + (360 * n) / total;
      segments.push(colors[name] + " " + start + "deg " + end + "deg");
      start = end;
      const line = add(legend, "div");
      add(line, "i").style.background = colors[name];
      add(line, "span", labels[name] ?? name);
      add(line, "b", format(n) + " · " + percent(n));
    }
    ring.style.background = total
      ? "conic-gradient(" + segments.join(",") + ")"
      : "#eee";
    add(ring, "b", format(total));
  }
  const form = document.querySelector("form")!;
  form.onchange = render;
  form.onreset = () => requestAnimationFrame(render);
  render();
}
fetch("dados.json")
  .then((r) => r.json())
  .then(init)
  .catch(
    () =>
      (document.querySelector("p")!.textContent =
        "Falha ao carregar os dados."),
  );
