import {
  AMOSTRA_MINIMA, ANOS, BLOCOS, FAIXAS, VISTAS, combinacoes, contar, contarExperiencia, contarModalidade,
  decodificar, deURL, grupos, inicial, linhas, paraURL, perfil, porPais, salarios, sqlCombinacoes,
  sqlContagem, sqlEvolucao, sqlExperiencia, sqlPerfil, sqlSalario, sqlTecnologias,
  type Base, type Dimensao, type Estado, type Filtro, type Item, type Meta, type Tipo,
} from "./core.js";

type Filho = Node | string;
function el<K extends keyof HTMLElementTagNameMap>(
  tag: K, props: Record<string, unknown> = {}, ...filhos: Filho[]
): HTMLElementTagNameMap[K] {
  const no = document.createElement(tag);
  for (const [k, v] of Object.entries(props)) {
    if (k.includes("-") || k === "role") no.setAttribute(k, String(v));
    else (no as unknown as Record<string, unknown>)[k] = v;
  }
  no.append(...filhos);
  return no;
}
function svg(tag: string, attrs: Record<string, string | number>, ...filhos: Filho[]): SVGElement {
  const no = document.createElementNS("http://www.w3.org/2000/svg", tag);
  for (const [k, v] of Object.entries(attrs)) no.setAttribute(k, String(v));
  no.append(...filhos);
  return no;
}
const $ = <T extends Element = HTMLElement>(s: string) => document.querySelector(s) as unknown as T;

const num = (n: number) => Math.round(n).toLocaleString("pt-BR");
const pct = (n: number, total: number) =>
  total && n > 0 && n / total < 0.001 ? "menos de 0,1%" : total ? (n / total).toLocaleString("pt-BR", { style: "percent", maximumFractionDigits: 1 }) : "0%";
const usd = (n: number) => "US$ " + num(n);
const rotulo = (v: string) =>
  ({ remoto: "Remoto", hibrido: "Híbrido", presencial: "Presencial" })[v] ?? v;
const TIPOS: Record<Tipo, string> = { linguagens: "linguagens", bancos: "bancos de dados" };

let base: Base;
let e: Estado = inicial();
let mapa: [string, string][] | undefined;
let timer: number | undefined;

/* ---------- peças ---------- */
function barras(itens: Item[], total: number, limite = 10): HTMLElement {
  const caixa = el("div", { className: "barras" });
  const maior = Math.max(1, ...itens.slice(0, limite).map((x) => x.n));
  for (const { nome, n } of itens.slice(0, limite)) {
    const cheio = el("i");
    cheio.style.width = (100 * n) / maior + "%";
    caixa.append(el("div", { className: "linha", title: `${num(n)} de ${num(total)} respostas` },
      el("span", {}, rotulo(nome)), el("span", { className: "barra", "aria-hidden": "true" }, cheio), el("b", {}, pct(n, total))));
  }
  if (!itens.length) caixa.append(el("p", { className: "alerta" }, "Nenhuma folha marcada neste recorte. Apague um filtro."));
  return caixa;
}
const nota = (t: string) => el("p", { className: "nota" }, t);
const pouca = (n: number) =>
  n > 0 && n < AMOSTRA_MINIMA ? [el("p", { className: "nota alerta" }, `Só ${num(n)} respostas. Com menos de ${AMOSTRA_MINIMA}, qualquer percentual oscila demais.`)] : [];
function sql(consulta: string) {
  const copiar = el("button", { type: "button", onclick: () => copiarTexto(consulta, copiar) }, "Copiar consulta");
  return el("details", { className: "sql" }, el("summary", {}, "Ver SQL"), el("pre", {}, consulta), copiar);
}
async function copiarTexto(t: string, botao: HTMLButtonElement) {
  const antes = botao.textContent;
  try {
    await navigator.clipboard.writeText(t);
    botao.textContent = "Copiado";
  } catch {
    botao.textContent = "Selecione e copie manualmente";
  }
  setTimeout(() => (botao.textContent = antes), 1600);
}
/** Cartão do gráfico: abas de público, consulta e link no alto. */
const PUBLICOS = ["Backend", "Frontend", "Mobile", "FullStack"];
function cartao(consulta: string, ...corpo: Filho[]) {
  const aba = (nome: string, area?: string) =>
    el("button", { type: "button", "aria-pressed": e.filtro.area === area, onclick: () => mudar({ filtro: { ...e.filtro, area } }) }, nome);
  const link = el("button", { type: "button", className: "link", onclick: () => copiarTexto(location.href, link) }, "Copiar link");
  return el("div", { className: "cartao" },
    el("div", { className: "abas", role: "group", "aria-label": "Público" }, aba("Todos"), ...PUBLICOS.map((a) => aba(a, a)), sql(consulta), link),
    el("div", { className: "corpo" }, ...corpo));
}
function secao(numero: string, titulo: string, ...conteudo: Filho[]) {
  return el("section", { id: "s" + numero.replace(".", "-") },
    el("h2", { className: "titulo" }, el("span", {}, titulo), el("i", { "aria-hidden": "true" }), el("span", {}, numero)),
    ...conteudo);
}
function seletor(rotuloCampo: string, valor: string, opcoes: [string, string][], mudar: (v: string) => void) {
  const s = el("select", { onchange: () => mudar(s.value) });
  for (const [v, t] of opcoes) s.add(new Option(t, v, false, v === valor));
  return el("label", { className: "campo" }, rotuloCampo, s);
}
function marcacoes(titulo: string, nomes: string[], marcadas: string[], mudar: (v: string[]) => void, maximo = Infinity) {
  const f = el("fieldset", { className: "opcoes" }, el("legend", {}, titulo));
  for (const nome of nomes) {
    const caixa = el("input", { type: "checkbox", checked: marcadas.includes(nome), value: nome, name: titulo });
    caixa.disabled = !caixa.checked && marcadas.length >= maximo;
    caixa.onchange = () => mudar(caixa.checked ? [...marcadas, nome] : marcadas.filter((x) => x !== nome));
    f.append(el("label", { className: "marcar" }, caixa, rotulo(nome)));
  }
  return f;
}
function tabela(cabecalho: string[], corpo: Filho[][]) {
  return el("div", { className: "rolagem" }, el("table", {},
    el("thead", {}, el("tr", {}, ...cabecalho.map((c) => el("th", { scope: "col" }, c)))),
    el("tbody", {}, ...corpo.map((l) => el("tr", {}, ...l.map((c) => el("td", {}, c)))))));
}
const escolhaTipo = () =>
  seletor("Tecnologia analisada", e.tipo, [["linguagens", "Linguagens"], ["bancos", "Bancos de dados"]], (v) =>
    mudar({ tipo: v as Tipo, tech: v === "bancos" ? "PostgreSQL" : "TypeScript" }));

/* ---------- blocos do painel ---------- */
const NOMES_BLOCOS: Record<(typeof BLOCOS)[number], string> = {
  linguagens: "Linguagens mais usadas",
  bancos: "Bancos de dados mais usados",
  modalidade: "Modalidade de trabalho",
  experiencia: "Anos programando",
  paises: "De onde responderam",
  salario: "Salário anual",
};
function corpoBloco(id: string, rs: number[]): Filho[] {
  const f = e.filtro;
  if (id === "linguagens" || id === "bancos") {
    const c = contar(base, rs, id);
    return [
      nota(`Percentual sobre ${num(c.total)} respostas. ${num(c.vazias)} não marcaram nenhuma opção e continuam no denominador.`),
      cartao(sqlTecnologias(f, id), barras(c.itens, c.total)),
    ];
  }
  if (id === "modalidade") {
    const itens = contarModalidade(base, rs);
    return [nota(`Sobre ${num(rs.length)} respostas, incluindo quem não informou.`), cartao(sqlContagem(f, "modalidade"), barras(itens, rs.length))];
  }
  if (id === "experiencia") {
    const c = contarExperiencia(base, rs);
    return [nota(`${num(c.vazias)} respostas sem essa informação ficam fora das faixas.`), cartao(sqlExperiencia(f), barras(c.itens, rs.length))];
  }
  if (id === "paises") {
    const itens = porPais(base, rs).map((l, k) => ({ nome: base.paises[k], n: l.length }))
      .filter((x) => x.n).sort((a, z) => z.n - a.n);
    return [nota(`${num(itens.length)} países ou "Não informado" no recorte. Os 10 maiores:`), cartao(sqlContagem(f, "pais"), barras(itens, rs.length))];
  }
  const s = salarios(base, rs);
  return [
    nota(`${num(s.n)} salários válidos. ${num(s.semDado)} respostas sem salário ou fora dos limites.`),
    cartao(sqlSalario(f), s.n < AMOSTRA_MINIMA
      ? el("p", { className: "alerta" }, "Amostra pequena demais para calcular salário.")
      : el("div", { className: "resultado" },
          ...([["25% ganham até", s.p25], ["Mediana", s.mediana], ["75% ganham até", s.p75]] as const).map(([t, v]) => el("div", {}, t, el("b", {}, usd(v)))))),
  ];
}
function vistaPainel(rs: number[]): Filho[] {
  const fora = BLOCOS.filter((b) => !e.blocos.includes(b));
  const mover = (i: number, d: number) => {
    const b = [...e.blocos];
    [b[i], b[i + d]] = [b[i + d], b[i]];
    mudar({ blocos: b });
  };
  const montar = el("fieldset", { className: "opcoes" }, el("legend", {}, "Monte o painel: escolha os indicadores e reordene. A montagem fica salva neste navegador e no link."),
    ...BLOCOS.map((id) => {
      const caixa = el("input", { type: "checkbox", checked: e.blocos.includes(id), value: id, name: "bloco" });
      caixa.onchange = () => mudar({ blocos: caixa.checked ? [...e.blocos, id] : e.blocos.filter((x) => x !== id) });
      return el("label", { className: "marcar" }, caixa, NOMES_BLOCOS[id]);
    }));
  const blocos = e.blocos.map((id, i) => {
    const nome = NOMES_BLOCOS[id as keyof typeof NOMES_BLOCOS];
    return el("section", { className: "bloco", "data-bloco": id },
      el("div", { className: "cabeca" }, el("h3", {}, nome),
        el("div", {},
          el("button", { type: "button", disabled: i === 0, "aria-label": `Subir ${nome}`, onclick: () => mover(i, -1) }, "Subir"),
          el("button", { type: "button", disabled: i === e.blocos.length - 1, "aria-label": `Descer ${nome}`, onclick: () => mover(i, 1) }, "Descer"))),
      ...pouca(rs.length), ...corpoBloco(id, rs));
  });
  return [montar, ...(blocos.length ? blocos : [nota(`Nenhum indicador no painel. Marque um dos ${fora.length} acima.`)])];
}

/* ---------- comparar perfis ---------- */
function vistaPerfis(): Filho[] {
  const filtro: Filtro = { ...e.filtro, area: undefined };
  const lados = e.perfis.map((area, k) => {
    const rs = linhas(base, { ...filtro, area });
    return { area, k, rs, c: contar(base, rs, e.tipo), s: salarios(base, rs), m: contarModalidade(base, rs) };
  });
  const escolha = [marcacoes("Perfis lado a lado (até 4)", base.areas, e.perfis, (perfis) => mudar({ perfis }), 4), escolhaTipo()];
  if (!lados.length) return [...escolha, nota("Marque ao menos um perfil.")];
  const media = new Map<string, number>();
  for (const l of lados) for (const x of l.c.itens) media.set(x.nome, (media.get(x.nome) ?? 0) + x.n / l.c.total);
  const topo = [...media].sort((a, b) => b[1] - a[1]).slice(0, 12).map(([n]) => n);
  const parte = (l: (typeof lados)[number], nome: string) => (l.c.itens.find((x) => x.nome === nome)?.n ?? 0) / (l.c.total || 1);
  const marca = (k: number) => el("i", { className: `marca p${k + 1}`, "aria-hidden": "true" });
  return [
    ...escolha,
    nota("O filtro de área não vale aqui, cada coluna é uma área. Os demais filtros valem para todas. Quem marcou duas áreas entra nas duas colunas."),
    tabela(["", ...lados.map((l) => l.area)], [
      ["Cor e forma", ...lados.map((l) => marca(l.k))],
      ["Respostas", ...lados.map((l) => num(l.rs.length))],
      ["Trabalho remoto", ...lados.map((l) => pct(l.m.find((x) => x.nome === "remoto")?.n ?? 0, l.rs.length))],
      ["Salários válidos", ...lados.map((l) => num(l.s.n))],
      ["Salário mediano", ...lados.map((l) => (l.s.n >= AMOSTRA_MINIMA ? usd(l.s.mediana) : "amostra pequena"))],
    ]),
    el("h3", {}, `Uso de ${TIPOS[e.tipo]}, em % de cada perfil`),
    tabela([e.tipo === "bancos" ? "Banco" : "Linguagem", "De 0 a 100%", ...lados.map((l) => l.area)], topo.map((nome) => [
      nome,
      el("div", { className: "trilho", "aria-hidden": "true" }, ...lados.map((l) => {
        const m = marca(l.k);
        m.style.left = parte(l, nome) * 100 + "%";
        return m;
      })),
      ...lados.map((l) => pct(parte(l, nome) * l.c.total, l.c.total)),
    ])),
    ...lados.map((l) => el("div", {}, el("h3", {}, l.area), sql(sqlTecnologias({ ...filtro, area: l.area }, e.tipo, 12)))),
  ];
}

/* ---------- evolução ---------- */
function vistaEvolucao(): Filho[] {
  const filtro: Filtro = { ...e.filtro, ano: undefined };
  const porAno = ANOS.map((ano) => contar(base, linhas(base, { ...filtro, ano }), e.tipo));
  // denominador: só quem marcou algo, porque em 2025 muito mais gente pulou a pergunta
  const responderam = porAno.map((c) => c.total - c.vazias);
  const parte = (k: number, nome: string) => (porAno[k].itens.find((x) => x.nome === nome)?.n ?? 0) / (responderam[k] || 1);
  const nomes = [...porAno[2].itens].slice(0, 8).map((x) => x.nome);
  const teto = Math.max(0.1, ...nomes.flatMap((n) => [0, 1, 2].map((k) => parte(k, n))));
  const X = (k: number) => 46 + k * 130, Y = (v: number) => 150 - (v / teto) * 130;
  const minis = nomes.map((nome) => {
    const v = [0, 1, 2].map((k) => parte(k, nome));
    const g = svg("svg", { viewBox: "0 0 350 180", role: "img", "aria-label": `${nome}: ${v.map((x, k) => `${ANOS[k]} ${pct(x, 1)}`).join(", ")}` });
    for (const t of [0, teto / 2, teto]) g.append(svg("line", { class: "grade", x1: 40, x2: 340, y1: Y(t), y2: Y(t) }), svg("text", { x: 0, y: Y(t) + 4 }, Math.round(t * 100) + "%"));
    g.append(svg("path", { class: "serie", pathLength: 1, d: v.map((x, k) => `${k ? "L" : "M"}${X(k)} ${Y(x)}`).join("") }));
    v.forEach((x, k) => g.append(
      svg("circle", { class: "ponto", cx: X(k), cy: Y(x), r: 5 }, svg("title", {}, `${ANOS[k]}: ${pct(x, 1)}`)),
      svg("text", { x: X(k), y: Y(x) - 9, "text-anchor": "middle" }, pct(x, 1)),
      svg("text", { x: X(k), y: 172, "text-anchor": "middle" }, String(ANOS[k]))));
    const delta = (v[2] - v[0]) * 100;
    return el("figure", { className: "p1", style: "margin:0" },
      el("figcaption", {}, el("h3", {}, `${nome}: ${delta >= 0 ? "+" : ""}${delta.toLocaleString("pt-BR", { maximumFractionDigits: 1 })} pontos desde 2023`)), g as unknown as Node);
  });

  // corrida: o mesmo ranking avançando de ano em ano
  const quadro = el("div");
  const titulo = el("h3", {});
  const fixos = [...porAno[2].itens].slice(0, 12).map((x) => x.nome);
  const desenhar = (k: number) => {
    titulo.textContent = `Ranking de ${ANOS[k]}`;
    const itens = fixos.map((nome) => ({ nome, n: parte(k, nome) * responderam[k] })).sort((a, b) => b.n - a.n);
    quadro.replaceChildren(barras(itens, responderam[k], 12));
  };
  const tocar = el("button", { type: "button", onclick: () => {
    clearInterval(timer);
    let k = 0;
    desenhar(k);
    timer = window.setInterval(() => {
      desenhar(++k);
      if (k === 2) clearInterval(timer);
    }, 1300);
  } }, "Passar os três anos");
  desenhar(2);
  return [
    escolhaTipo(),
    nota(`Participação em cada ano entre quem marcou ao menos uma opção de ${TIPOS[e.tipo]}. O filtro de ano não vale aqui. Uma opção que não existia no questionário de um ano aparece como 0%.`),
    tabela(["Ano", "Respostas", "Marcaram algo", "Pularam a pergunta"], ANOS.map((ano, k) => [
      String(ano), num(porAno[k].total), num(responderam[k]), pct(porAno[k].vazias, porAno[k].total),
    ])),
    el("div", { className: "graficos" }, ...minis),
    el("div", { className: "cabeca" }, titulo, el("div", {}, tocar)), quadro,
    sql(sqlEvolucao(filtro, e.tipo, nomes)),
  ];
}

/* ---------- mapa ---------- */
const NO_MAPA: Record<string, string> = {
  "United Kingdom of Great Britain and Northern Ireland": "United Kingdom", "Russian Federation": "Russia",
  "Iran, Islamic Republic of...": "Iran", "Viet Nam": "Vietnam", "Czech Republic": "Czechia",
  "Republic of Korea": "South Korea", "Democratic People's Republic of Korea": "North Korea",
  "Venezuela, Bolivarian Republic of...": "Venezuela", "Syrian Arab Republic": "Syria",
  "United Republic of Tanzania": "Tanzania", "Bosnia and Herzegovina": "Bosnia and Herz.",
  "Dominican Republic": "Dominican Rep.", "Republic of Moldova": "Moldova", "Republic of North Macedonia": "Macedonia",
  "The former Yugoslav Republic of Macedonia": "Macedonia", "Lao People's Democratic Republic": "Laos",
  "Libyan Arab Jamahiriya": "Libya", "Côte d'Ivoire": "Côte d'Ivoire", "Democratic Republic of the Congo": "Dem. Rep. Congo",
  "Congo, Republic of the...": "Congo", "Central African Republic": "Central African Rep.",
};
const RAMPA = ["#cfe3f8", "#9cc6f0", "#63a4e4", "#1b75d0", "#0d4a8a"];
function vistaMapa(): Filho[] {
  const filtro: Filtro = { ...e.filtro, pais: undefined };
  const grupo = porPais(base, linhas(base, filtro));
  const tech = base.linguagens.indexOf(e.metrica);
  const medir = (rs: number[]): number | undefined => {
    if (e.metrica === "respostas") return rs.length || undefined;
    if (rs.length < AMOSTRA_MINIMA) return undefined;
    if (e.metrica === "salario") { const s = salarios(base, rs); return s.n >= AMOSTRA_MINIMA ? s.mediana : undefined; }
    if (e.metrica === "remoto") return (contarModalidade(base, rs).find((x) => x.nome === "remoto")?.n ?? 0) / rs.length;
    return tech < 0 ? undefined : (contar(base, rs, "linguagens").itens.find((x) => x.nome === e.metrica)?.n ?? 0) / rs.length;
  };
  const formato = (v: number) => (e.metrica === "respostas" ? num(v) : e.metrica === "salario" ? usd(v) : pct(v, 1));
  const valores = grupo.map((rs, k) => ({ nome: base.paises[k], n: rs.length, v: medir(rs) }))
    .filter((x) => x.nome !== "Não informado" && x.n).sort((a, z) => (z.v ?? -1) - (a.v ?? -1));
  const com = valores.filter((x) => x.v !== undefined).map((x) => x.v!).sort((a, b) => a - b);
  const cortes = [0.2, 0.4, 0.6, 0.8].map((q) => com[Math.floor(q * (com.length - 1))] ?? 0);
  const cor = (v: number) => RAMPA[cortes.filter((c) => v > c).length];
  const porNome = new Map(valores.map((x) => [NO_MAPA[x.nome] ?? x.nome, x]));
  const escolher = (pais?: string) => mudar({ filtro: { ...e.filtro, pais } });
  const g = svg("svg", { viewBox: "0 0 960 470", class: "mapa", role: "group", "aria-label": "Mapa-múndi por país. A mesma informação está na tabela abaixo." });
  for (const [nome, d] of mapa ?? []) {
    const x = porNome.get(nome);
    const p = svg("path", { d }, svg("title", {}, x ? `${x.nome}: ${x.v === undefined ? "amostra pequena" : formato(x.v)} (${num(x.n)} respostas)` : `${nome}: sem respostas`));
    if (x) {
      p.setAttribute("data-pais", x.nome);
      if (x.v !== undefined) p.style.fill = cor(x.v);
      if (e.filtro.pais === x.nome) p.classList.add("escolhido");
      p.addEventListener("click", () => escolher(x.nome));
    }
    g.append(p);
  }
  const limites = com.length ? [com[0], ...cortes, com[com.length - 1]] : [];
  const detalhe: Filho[] = [];
  if (e.filtro.pais) {
    const rs = grupo[base.paises.indexOf(e.filtro.pais)];
    const s = salarios(base, rs);
    detalhe.push(el("section", { id: "pais" },
      el("div", { className: "cabeca" }, el("h2", {}, e.filtro.pais), el("div", {}, el("button", { type: "button", onclick: () => escolher(undefined) }, "Voltar ao mundo"))),
      nota(`${num(rs.length)} respostas. ${s.n >= AMOSTRA_MINIMA ? `Salário mediano de ${usd(s.mediana)} em ${num(s.n)} salários válidos.` : "Poucos salários para calcular a mediana."}`),
      ...pouca(rs.length),
      el("h3", {}, "Linguagens"), barras(contar(base, rs, "linguagens").itens, rs.length, 8),
      el("h3", {}, "Modalidade"), barras(contarModalidade(base, rs), rs.length),
      sql(sqlTecnologias({ ...filtro, pais: e.filtro.pais }, "linguagens", 8))));
  }
  return [
        seletor("Pintar o mapa por", e.metrica, [["respostas", "Número de respostas"], ["salario", "Salário mediano"], ["remoto", "% em trabalho remoto"],
      ...base.linguagens.map((l): [string, string] => [l, `% que usa ${l}`])], (metrica) => mudar({ metrica })),
    nota(`Clique em um país, ou use o filtro "País". Fora a contagem, só entram países com pelo menos ${AMOSTRA_MINIMA} respostas. Países pequenos demais para o contorno 1:110m aparecem só na tabela.`),
    g as unknown as Node,
    el("div", { className: "escala" }, ...(limites.length ? RAMPA.flatMap((c, i) => {
      const s = el("i"); s.style.background = c;
      return [s, el("span", {}, `${formato(limites[i])} a ${formato(limites[i + 1])}`)];
    }) : [el("span", {}, "Nenhum país com amostra suficiente.")])),
    ...detalhe,
    el("h3", {}, "Países, do maior para o menor"),
    tabela(["País", "Valor", "Respostas"], valores.slice(0, 25).map((x) => [
      el("button", { type: "button", onclick: () => escolher(x.nome) }, x.nome), x.v === undefined ? "amostra pequena" : formato(x.v), num(x.n),
    ])),
    sql(sqlContagem(filtro, "pais")),
  ];
}

/* ---------- combinações ---------- */
function vistaCombinacoes(rs: number[]): Filho[] {
  const nomes = base[e.tipo];
  const tech = nomes.includes(e.tech) ? e.tech : nomes[0];
  const c = combinacoes(base, rs, e.tipo, tech);
  return [
    escolhaTipo(),
    seletor("Partindo de", tech, nomes.map((n): [string, string] => [n, n]), (v) => mudar({ tech: v })),
    nota(`${num(c.base)} das ${num(c.total)} respostas do recorte marcaram ${tech}. A lista mostra o que mais aparece com essa opção.`),
    ...pouca(c.base),
    tabela([e.tipo === "bancos" ? "Banco" : "Linguagem", `Entre quem usa ${tech}`, "Respostas", "Lift"],
      c.itens.slice(0, 12).map((x) => [x.nome, pct(x.n, c.base), num(x.n), x.lift.toLocaleString("pt-BR", { minimumFractionDigits: 2, maximumFractionDigits: 2 })])),
    nota("Lift compara com o recorte inteiro. 1,00 é o mesmo uso de todo mundo, 2,00 é o dobro. Coocorrência não diz que uma coisa leva à outra."),
    sql(sqlCombinacoes(e.filtro, e.tipo, tech)),
  ];
}

/* ---------- meu perfil ---------- */
function vistaEu(rs: number[]): Filho[] {
  const geral = linhas(base, {});
  const ordem = (t: Tipo) => contar(base, geral, t).itens.map((x) => x.nome);
  const r = perfil(base, rs, e.minhas, e.meusBancos);
  const n = e.minhas.length + e.meusBancos.length;
  const resultado: Filho[] = n ? [
    el("div", { className: "resultado", role: "status" },
      ...([["usam tudo o que você marcou", r.contem], ["marcaram exatamente a sua stack", r.igual], ["têm stack parecida com a sua", r.parecido]] as const)
        .map(([t, v]) => el("div", {}, el("b", {}, num(v)), `${t} (${pct(v, r.base)})`))),
    nota(`Base: ${num(r.base)} respostas do recorte que marcaram alguma linguagem ou banco. Parecida quer dizer índice de Jaccard de pelo menos 0,5: o que vocês têm em comum é metade ou mais de tudo o que os dois marcaram. Sua escolha não sai do navegador, a não ser que você copie o link.`),
    sql(sqlPerfil(e.filtro, e.minhas, e.meusBancos)),
  ] : [nota("Marque pelo menos uma linguagem ou um banco para ver quantas pessoas se parecem com você.")];
  return [
    ...resultado,
    marcacoes("Linguagens que você usa", ordem("linguagens"), e.minhas, (minhas) => mudar({ minhas })),
    marcacoes("Bancos que você usa", ordem("bancos"), e.meusBancos, (meusBancos) => mudar({ meusBancos })),
  ];
}

/* ---------- salários ---------- */
const DIMENSOES: [Dimensao, string][] = [["experiencia", "Anos programando"], ["modalidade", "Modalidade"], ["area", "Área"], ["pais", "País"], ["ano", "Ano"]];
function vistaSalarios(rs: number[]): Filho[] {
  const campo = { experiencia: "exp", modalidade: "modalidade", area: "area", pais: "pais", ano: "ano" }[e.por] as keyof Filtro;
  const filtro: Filtro = { ...e.filtro, [campo]: undefined };
  const universo = linhas(base, filtro);
  const porP = e.por === "pais" ? porPais(base, universo) : undefined;
  let dados = grupos(base, e.por).map((g) => {
    const sel = porP ? porP[base.paises.indexOf(g.nome)] : linhas(base, { ...filtro, ...g.filtro });
    return { ...g, respostas: sel.length, s: salarios(base, sel) };
  });
  const escondidos = dados.filter((d) => d.s.n < AMOSTRA_MINIMA).length;
  dados = dados.filter((d) => d.s.n >= AMOSTRA_MINIMA);
  if (e.por !== "experiencia" && e.por !== "ano") dados.sort((a, z) => z.s.mediana - a.s.mediana);
  if (e.por === "pais") dados = dados.slice(0, 20);
  const teto = Math.max(1, ...dados.map((d) => d.s.p75));
  const todos = salarios(base, rs);
  return [
        seletor("Comparar por", e.por, DIMENSOES, (v) => mudar({ por: v as Dimensao })),
    nota(`No recorte atual: ${todos.n >= AMOSTRA_MINIMA ? `mediana de ${usd(todos.mediana)} em ${num(todos.n)} salários` : "poucos salários para uma mediana"}. O filtro da dimensão comparada é ignorado. Comparar países em dólar não considera custo de vida.`),
    nota(`A barra vai do 25º ao 75º percentil e o ponto marca a mediana. ${escondidos} grupo(s) com menos de ${AMOSTRA_MINIMA} salários ficaram de fora.${e.por === "pais" ? " Aparecem os 20 países de maior mediana." : ""}`),
    tabela([DIMENSOES.find((d) => d[0] === e.por)![1], `De 0 a ${usd(teto)}`, "P25", "Mediana", "P75", "Salários", "Sem salário"], dados.map((d) => {
      const i = el("i"); i.style.left = (100 * d.s.p25) / teto + "%"; i.style.width = (100 * (d.s.p75 - d.s.p25)) / teto + "%";
      const b = el("b"); b.style.left = (100 * d.s.mediana) / teto + "%";
      return [rotulo(d.nome), el("div", { className: "intervalo", "aria-hidden": "true" }, i, b), num(d.s.p25), num(d.s.mediana), num(d.s.p75), num(d.s.n), num(d.s.semDado)];
    })),
    sql(sqlSalario(e.filtro)),
  ];
}

/* ---------- estado e desenho ---------- */
const NOMES_VISTAS: Record<(typeof VISTAS)[number], string> = {
  perfil: "Perfil", tecnologia: "Tecnologia", trabalho: "Trabalho", salarios: "Salários",
  mapa: "Mapa", eu: "Minha stack", metodo: "Método",
};
type Secao = [string, (rs: number[]) => Filho[]];
const CAPITULOS: Record<(typeof VISTAS)[number], Secao[]> = {
  perfil: [
    ["Anos programando", (rs) => [...pouca(rs.length), ...corpoBloco("experiencia", rs)]],
    ["De onde responderam", (rs) => corpoBloco("paises", rs)],
    ["Comparar perfis", vistaPerfis],
  ],
  tecnologia: [
    ["Tecnologias mais usadas", (rs) => [
      ...pouca(rs.length), el("h3", {}, "Linguagens mais usadas"), ...corpoBloco("linguagens", rs),
      el("h3", {}, "Bancos de dados mais usados"), ...corpoBloco("bancos", rs),
    ]],
    ["O que aparece junto", vistaCombinacoes],
    ["Evolução por ano", vistaEvolucao],
  ],
  trabalho: [["Modalidade de trabalho", (rs) => [...pouca(rs.length), ...corpoBloco("modalidade", rs)]]],
  salarios: [
    ["Salário anual", (rs) => corpoBloco("salario", rs)],
    ["Comparação salarial", vistaSalarios],
  ],
  mapa: [["Respostas pelo mundo", vistaMapa]],
  eu: [["Preencha o seu cartão", vistaEu], ["Monte o seu painel", vistaPainel]],
  metodo: [["Como ler estes números", () => [($("#metodo") as HTMLTemplateElement).content.cloneNode(true)]]],
};
const CHAVE = "gabarito-dev:blocos";

function mudar(parte: Partial<Estado>) {
  e = { ...e, ...parte };
  if (parte.blocos) try { localStorage.setItem(CHAVE, e.blocos.join("|")); } catch { /* sem armazenamento, o link ainda guarda */ }
  const q = paraURL(e);
  history.replaceState(null, "", q ? "#" + q : location.pathname + location.search);
  desenhar();
}

function desenhar() {
  clearInterval(timer);
  // guarda o foco para quem navega por teclado continuar no mesmo controle
  const ativo = document.activeElement as HTMLInputElement | null;
  const folha = $("#folha");
  const identificar = (c: Element) => c.getAttribute("aria-label") ?? c.closest("label")?.firstChild?.textContent ?? c.textContent;
  const chave = ativo && folha.contains(ativo)
    ? { tag: ativo.tagName, nome: ativo.name, valor: ativo.value, rotulo: identificar(ativo), secao: ativo.closest("section[id]")?.id }
    : undefined;
  const rs = linhas(base, e.filtro);
  $("#total").textContent = num(rs.length);

  for (const s of document.querySelectorAll<HTMLSelectElement>("#filtros select"))
    s.value = String(e.filtro[s.name as keyof Filtro] ?? "");
  for (const b of document.querySelectorAll<HTMLButtonElement>("#cadernos button")) {
    if (b.dataset.vista === e.vista) b.setAttribute("aria-current", "page");
    else b.removeAttribute("aria-current");
  }
  const capitulo = VISTAS.indexOf(e.vista) + 1;
  $("#titulo-nome").textContent = NOMES_VISTAS[e.vista];
  $("#titulo-numero").textContent = String(capitulo);
  const secoes = CAPITULOS[e.vista];
  $("#sumario").replaceChildren(...secoes.map(([nome], k) => el("li", {}, el("button", {
    type: "button", onclick: () => $(`#s${capitulo}-${k + 1}`).scrollIntoView({ behavior: "smooth" }),
  }, `${capitulo}.${k + 1} ${nome}`))));
  const rolagem = scrollY;
  folha.replaceChildren(...secoes.map(([nome, fazer], k) => secao(`${capitulo}.${k + 1}`, nome, ...fazer(rs))));
  scrollTo(0, rolagem);
  if (chave) {
    const raiz = (chave.secao && folha.querySelector("#" + chave.secao)) || folha;
    const alvo = [...raiz.querySelectorAll<HTMLInputElement>(chave.tag)].find((c) =>
      chave.tag === "INPUT" ? c.name === chave.nome && c.value === chave.valor : identificar(c) === chave.rotulo);
    alvo?.focus({ preventScroll: true });
  }
}

async function baixar(url: string) {
  const r = await fetch(url);
  if (!r.ok) throw new Error(`${url}: ${r.status}`);
  return r;
}
async function iniciar() {
  const [meta, pacote, contornos] = await Promise.all([
    baixar("dados/meta.json").then((r) => r.json() as Promise<Meta>),
    baixar("dados/respostas.bin.gz").then((r) => r.arrayBuffer()),
    baixar("dados/mapa.json").then((r) => r.json() as Promise<[string, string][]>),
  ]);
  mapa = contornos;
  // alguns servidores já entregam o .gz descompactado
  const b = new Uint8Array(pacote, 0, 2);
  const bruto = b[0] === 0x1f && b[1] === 0x8b
    ? await new Response(new Blob([pacote]).stream().pipeThrough(new DecompressionStream("gzip"))).arrayBuffer()
    : pacote;
  base = decodificar(meta, bruto);

  const form = $<HTMLFormElement>("#filtros");
  const opcoes: Record<string, [string, string][]> = {
    ano: ANOS.map((a) => [String(a), String(a)]),
    area: base.areas.map((a) => [a, a]),
    modalidade: base.modalidades.map((m) => [m, rotulo(m)]),
    pais: base.paises.map((p) => [p, p]),
    exp: Object.keys(FAIXAS).map((f) => [f, f + " anos"]),
  };
  for (const s of form.querySelectorAll("select")) {
    s.add(new Option(s.name === "area" || s.name === "modalidade" ? "Todas" : "Todos", ""));
    for (const [v, t] of opcoes[s.name]) s.add(new Option(t, v));
  }
  form.onchange = () => {
    const d = Object.fromEntries(new FormData(form)) as Record<string, string>;
    const f: Filtro = { ...e.filtro };
    for (const s of form.querySelectorAll("select")) {
      if (s.disabled) continue;
      (f as Record<string, unknown>)[s.name] = d[s.name] ? (s.name === "ano" ? Number(d[s.name]) : d[s.name]) : undefined;
    }
    mudar({ filtro: f });
  };
  $("#limpar").onclick = () => mudar({ filtro: {} });
  $("#tema").onclick = () => {
    const raiz = document.documentElement;
    raiz.dataset.t = raiz.dataset.t === "dark" ? "light" : "dark";
    try { localStorage.setItem("gabarito-dev:tema", raiz.dataset.t); } catch { /* segue o tema do sistema */ }
  };
  $("#cadernos").append(...VISTAS.map((v) =>
    el("button", { type: "button", "data-vista": v, onclick: () => { mudar({ vista: v }); scrollTo(0, 0); } }, NOMES_VISTAS[v])));

  const ler = () => {
    e = deURL(location.hash.slice(1), base);
    if (!new URLSearchParams(location.hash.slice(1)).has("blocos")) {
      try {
        const salvo = localStorage.getItem(CHAVE);
        if (salvo !== null) e.blocos = salvo.split("|").filter((x) => (BLOCOS as readonly string[]).includes(x));
      } catch { /* armazenamento bloqueado */ }
    }
    desenhar();
  };
  addEventListener("hashchange", ler);
  $("#estado").textContent = "";
  ler();
}
iniciar().catch((erro) => {
  console.error(erro);
  $("#estado").textContent = "Não foi possível ler a base de respostas. Recarregue a página.";
});
