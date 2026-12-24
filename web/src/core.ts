// Regras do painel, sem DOM: leitura da base compacta, filtros, contagens, URL e SQL.
export type Meta = {
  n: number;
  paises: string[];
  modalidades: string[];
  areas: string[];
  linguagens: string[];
  bancos: string[];
};
export type Base = Meta & {
  salario: Uint32Array;
  area: Uint32Array;
  lingA: Uint32Array;
  lingB: Uint32Array;
  bancoA: Uint32Array;
  bancoB: Uint32Array;
  pais: Uint16Array;
  ano: Uint8Array;
  modalidade: Uint8Array;
  experiencia: Uint8Array;
};
export type Tipo = "linguagens" | "bancos";
export type Filtro = { ano?: number; area?: string; modalidade?: string; pais?: string; exp?: string };

export const ANOS = [2023, 2024, 2025];
export const FAIXAS: Record<string, [number, number]> = {
  "0 a 2": [0, 2],
  "3 a 5": [3, 5],
  "6 a 10": [6, 10],
  "11 a 20": [11, 20],
  "21 ou mais": [21, 254],
};
export const SALARIO_MIN = 1000;
export const SALARIO_MAX = 1_000_000;
export const AMOSTRA_MINIMA = 30;

export function decodificar(meta: Meta, buffer: ArrayBuffer): Base {
  const n = meta.n;
  if (buffer.byteLength !== n * 29) throw new Error("Base incompleta");
  let pos = 0;
  const u32 = () => new Uint32Array(buffer, (pos += n * 4) - n * 4, n);
  const salario = u32(), area = u32(), lingA = u32(), lingB = u32(), bancoA = u32(), bancoB = u32();
  const pais = new Uint16Array(buffer, pos, n);
  pos += n * 2;
  const u8 = () => new Uint8Array(buffer, (pos += n) - n, n);
  return { ...meta, salario, area, lingA, lingB, bancoA, bancoB, pais, ano: u8(), modalidade: u8(), experiencia: u8() };
}

/** Compila o filtro para índices, para o laço de 200 mil linhas não comparar texto. */
export function predicado(b: Base, f: Filtro): (i: number) => boolean {
  const ano = f.ano ? f.ano - 2000 : -1;
  const modalidade = f.modalidade ? b.modalidades.indexOf(f.modalidade) : -1;
  const pais = f.pais ? b.paises.indexOf(f.pais) : -1;
  const area = f.area ? (1 << b.areas.indexOf(f.area)) >>> 0 : 0;
  const faixa = f.exp ? FAIXAS[f.exp] : undefined;
  return (i) =>
    (ano < 0 || b.ano[i] === ano) &&
    (!f.modalidade || b.modalidade[i] === modalidade) &&
    (!f.pais || b.pais[i] === pais) &&
    (!area || (b.area[i] & area) !== 0) &&
    (!faixa || (b.experiencia[i] >= faixa[0] && b.experiencia[i] <= faixa[1]));
}

export function linhas(b: Base, f: Filtro): number[] {
  const ok = predicado(b, f);
  const r: number[] = [];
  for (let i = 0; i < b.n; i++) if (ok(i)) r.push(i);
  return r;
}

const colunas = (b: Base, tipo: Tipo) =>
  tipo === "linguagens" ? ([b.lingA, b.lingB] as const) : ([b.bancoA, b.bancoB] as const);

function somarBits(mascara: number, inicio: number, destino: number[]) {
  while (mascara) {
    const bit = mascara & -mascara;
    destino[inicio + 31 - Math.clz32(bit)]++;
    mascara ^= bit;
  }
}

export type Item = { nome: string; n: number };
export const ordenar = (nomes: string[], n: number[]): Item[] =>
  nomes.map((nome, i) => ({ nome, n: n[i] })).filter((x) => x.n > 0)
    .sort((a, z) => z.n - a.n || a.nome.localeCompare(z.nome));

/** Uso de cada tecnologia no recorte. `vazias` são respostas sem nenhuma marcada. */
export function contar(b: Base, rs: number[], tipo: Tipo) {
  const [a, c] = colunas(b, tipo);
  const n = new Array<number>(b[tipo].length).fill(0);
  let vazias = 0;
  for (const i of rs) {
    if (!a[i] && !c[i]) vazias++;
    somarBits(a[i], 0, n);
    somarBits(c[i], 32, n);
  }
  return { total: rs.length, vazias, itens: ordenar(b[tipo], n) };
}

export function contarModalidade(b: Base, rs: number[]): Item[] {
  const n = new Array<number>(b.modalidades.length).fill(0);
  for (const i of rs) n[b.modalidade[i]]++;
  return ordenar(b.modalidades, n);
}

export function contarExperiencia(b: Base, rs: number[]) {
  const faixas = Object.entries(FAIXAS);
  const n = faixas.map(() => 0);
  let vazias = 0;
  for (const i of rs) {
    const k = faixas.findIndex(([, [de, ate]]) => b.experiencia[i] >= de && b.experiencia[i] <= ate);
    if (k < 0) vazias++;
    else n[k]++;
  }
  return { vazias, itens: faixas.map(([nome], k) => ({ nome, n: n[k] })) };
}

/** Percentil com interpolação linear, igual ao percentile_cont do PostgreSQL. */
export function percentil(ordenado: ArrayLike<number>, p: number): number {
  const h = (ordenado.length - 1) * p;
  const lo = Math.floor(h);
  const hi = Math.ceil(h);
  return ordenado[lo] + (ordenado[hi] - ordenado[lo]) * (h - lo);
}

export type Salario = { n: number; semDado: number; p25: number; mediana: number; p75: number };
export function salarios(b: Base, rs: number[]): Salario {
  const v: number[] = [];
  for (const i of rs) {
    const s = b.salario[i];
    if (s >= SALARIO_MIN && s <= SALARIO_MAX) v.push(s);
  }
  const s = Float64Array.from(v).sort();
  const q = (p: number) => (s.length ? percentil(s, p) : 0);
  return { n: s.length, semDado: rs.length - s.length, p25: q(0.25), mediana: q(0.5), p75: q(0.75) };
}

export type Dimensao = "experiencia" | "modalidade" | "area" | "pais" | "ano";
export function grupos(b: Base, d: Dimensao): { nome: string; filtro: Filtro }[] {
  if (d === "experiencia") return Object.keys(FAIXAS).map((exp) => ({ nome: exp, filtro: { exp } }));
  if (d === "modalidade") return b.modalidades.map((modalidade) => ({ nome: modalidade, filtro: { modalidade } }));
  if (d === "area") return b.areas.map((area) => ({ nome: area, filtro: { area } }));
  if (d === "pais") return b.paises.filter((p) => p !== "Não informado").map((pais) => ({ nome: pais, filtro: { pais } }));
  return ANOS.map((ano) => ({ nome: String(ano), filtro: { ano } }));
}

/** Agrupa as linhas de um recorte por país em uma passada só. */
export function porPais(b: Base, rs: number[]): number[][] {
  const g: number[][] = b.paises.map(() => []);
  for (const i of rs) g[b.pais[i]].push(i);
  return g;
}

export function mascara(b: Base, tipo: Tipo, nomes: string[]): [number, number] {
  let a = 0, c = 0;
  for (const nome of nomes) {
    const k = b[tipo].indexOf(nome);
    if (k < 0) continue;
    if (k < 32) a |= 1 << k;
    else c |= 1 << (k - 32);
  }
  return [a >>> 0, c >>> 0];
}

const bits = (x: number) => {
  x -= (x >>> 1) & 0x55555555;
  x = (x & 0x33333333) + ((x >>> 2) & 0x33333333);
  return Math.imul((x + (x >>> 4)) & 0x0f0f0f0f, 0x01010101) >>> 24;
};

/** Entre quem usa `tech`, quantos usam cada outra, e o lift sobre o recorte todo. */
export function combinacoes(b: Base, rs: number[], tipo: Tipo, tech: string) {
  const [a, c] = colunas(b, tipo);
  const [ma, mc] = mascara(b, tipo, [tech]);
  const usam = rs.filter((i) => (a[i] & ma) !== 0 || (c[i] & mc) !== 0);
  const geral = new Map(contar(b, rs, tipo).itens.map((x) => [x.nome, x.n]));
  const itens = contar(b, usam, tipo).itens.filter((x) => x.nome !== tech)
    .map((x) => ({ ...x, lift: x.n / usam.length / (geral.get(x.nome)! / rs.length) }));
  return { base: usam.length, total: rs.length, itens };
}

export type Perfil = { base: number; contem: number; igual: number; parecido: number };
/**
 * Compara a stack informada com cada resposta do recorte que marcou alguma tecnologia.
 * contem: usa tudo o que foi informado. igual: exatamente o mesmo conjunto.
 * parecido: índice de Jaccard (interseção sobre união) de pelo menos 0,5.
 */
export function perfil(b: Base, rs: number[], ling: string[], bancos: string[]): Perfil {
  const [la, lb] = mascara(b, "linguagens", ling);
  const [ba, bb] = mascara(b, "bancos", bancos);
  const meus = bits(la) + bits(lb) + bits(ba) + bits(bb);
  const r = { base: 0, contem: 0, igual: 0, parecido: 0 };
  if (!meus) return r;
  for (const i of rs) {
    const x = b.lingA[i], y = b.lingB[i], z = b.bancoA[i], w = b.bancoB[i];
    if (!(x | y | z | w)) continue;
    r.base++;
    const comum = bits(x & la) + bits(y & lb) + bits(z & ba) + bits(w & bb);
    const deles = bits(x) + bits(y) + bits(z) + bits(w);
    const uniao = meus + deles - comum;
    if (comum === meus) r.contem++;
    if (comum === meus && deles === meus) r.igual++;
    if (comum * 2 >= uniao) r.parecido++;
  }
  return r;
}

/* ---------- Estado na URL ---------- */
export const VISTAS = ["perfil", "tecnologia", "trabalho", "salarios", "mapa", "eu", "metodo"] as const;
// links antigos continuam abrindo o capítulo que hoje tem aquele conteúdo
const VISTAS_ANTIGAS: Record<string, (typeof VISTAS)[number]> = { painel: "eu", perfis: "perfil", evolucao: "tecnologia", combinacoes: "tecnologia" };
export const BLOCOS = ["linguagens", "bancos", "modalidade", "experiencia", "paises", "salario"] as const;
export type Estado = {
  vista: (typeof VISTAS)[number];
  filtro: Filtro;
  blocos: string[];
  perfis: string[];
  tipo: Tipo;
  tech: string;
  minhas: string[];
  meusBancos: string[];
  metrica: string;
  por: Dimensao;
};
export const inicial = (): Estado => ({
  vista: "tecnologia",
  filtro: {},
  blocos: ["linguagens", "modalidade", "bancos"],
  perfis: ["Backend", "Frontend", "Mobile", "FullStack"],
  tipo: "linguagens",
  tech: "TypeScript",
  minhas: [],
  meusBancos: [],
  metrica: "respostas",
  por: "experiencia",
});

const LISTAS = ["blocos", "perfis", "minhas", "meusBancos"] as const;
const TEXTOS = ["tech", "metrica"] as const;

export function paraURL(e: Estado): string {
  const p = new URLSearchParams();
  const d = inicial();
  if (e.vista !== d.vista) p.set("vista", e.vista);
  for (const [k, v] of Object.entries(e.filtro)) if (v) p.set(k, String(v));
  for (const k of LISTAS) if (e[k].join("|") !== d[k].join("|")) p.set(k, e[k].join("|"));
  for (const k of TEXTOS) if (e[k] !== d[k]) p.set(k, e[k]);
  if (e.tipo !== d.tipo) p.set("tipo", e.tipo);
  if (e.por !== d.por) p.set("por", e.por);
  return p.toString();
}

/** Valores desconhecidos na URL são descartados, o resto do estado continua valendo. */
export function deURL(texto: string, meta: Meta): Estado {
  const p = new URLSearchParams(texto);
  const e = inicial();
  const um = <T extends string>(k: string, validos: readonly T[], padrao: T): T =>
    validos.includes(p.get(k) as T) ? (p.get(k) as T) : padrao;
  e.vista = um("vista", VISTAS, VISTAS_ANTIGAS[p.get("vista") ?? ""] ?? e.vista);
  e.tipo = um("tipo", ["linguagens", "bancos"] as const, e.tipo);
  e.por = um("por", ["experiencia", "modalidade", "area", "pais", "ano"] as const, e.por);
  const ano = Number(p.get("ano"));
  if (ANOS.includes(ano)) e.filtro.ano = ano;
  const campos = { area: meta.areas, modalidade: meta.modalidades, pais: meta.paises, exp: Object.keys(FAIXAS) };
  for (const [k, validos] of Object.entries(campos) as [keyof typeof campos, string[]][]) {
    const v = p.get(k);
    if (v && validos.includes(v)) e.filtro[k] = v;
  }
  const listas = { blocos: [...BLOCOS], perfis: meta.areas, minhas: meta.linguagens, meusBancos: meta.bancos };
  for (const k of LISTAS)
    if (p.has(k)) e[k] = [...new Set(p.get(k)!.split("|"))].filter((v) => (listas[k] as string[]).includes(v));
  if (e.perfis.length > 4) e.perfis.length = 4;
  e.tech = um("tech", [...meta.linguagens, ...meta.bancos], e.tech);
  e.metrica = um("metrica", ["respostas", "salario", "remoto", ...meta.linguagens], e.metrica);
  return e;
}

/* ---------- SQL equivalente, sobre painel.resposta (src/sql/painel.sql) ---------- */
export const texto = (v: string) => "'" + v.replace(/'/g, "''") + "'";
const vetor = (vs: string[]) => `ARRAY[${vs.map(texto).join(", ")}]::text[]`;

export function onde(f: Filtro, extra: string[] = []): string {
  const c = [...extra];
  if (f.ano) c.push(`ano = ${f.ano}`);
  if (f.area) c.push(`areas @> ${vetor([f.area])}`);
  if (f.modalidade) c.push(`modalidade = ${texto(f.modalidade)}`);
  if (f.pais) c.push(`pais = ${texto(f.pais)}`);
  if (f.exp) {
    const [de, ate] = FAIXAS[f.exp];
    c.push(`experiencia BETWEEN ${de} AND ${ate}`);
  }
  return c.length ? "WHERE " + c.join("\n  AND ") : "";
}
const juntar = (...partes: string[]) => partes.filter(Boolean).join("\n") + ";";

export const sqlTecnologias = (f: Filtro, tipo: Tipo, limite = 10) =>
  juntar(
    "SELECT tecnologia, count(*) AS usuarios",
    `FROM painel.resposta, unnest(${tipo}) AS tecnologia`,
    onde(f),
    "GROUP BY tecnologia",
    "ORDER BY usuarios DESC, tecnologia",
    `LIMIT ${limite}`,
  );

export const sqlContagem = (f: Filtro, coluna: "modalidade" | "pais") =>
  juntar(`SELECT ${coluna}, count(*) AS respostas`, "FROM painel.resposta", onde(f), `GROUP BY ${coluna}`, "ORDER BY respostas DESC");

export const sqlExperiencia = (f: Filtro) =>
  juntar(
    "SELECT CASE",
    ...Object.entries(FAIXAS).map(([nome, [de, ate]]) => `         WHEN experiencia BETWEEN ${de} AND ${ate} THEN ${texto(nome)}`),
    "       END AS faixa, count(*) AS respostas",
    "FROM painel.resposta",
    onde(f),
    "GROUP BY faixa",
    "ORDER BY min(experiencia)",
  );

export const sqlSalario = (f: Filtro) =>
  juntar(
    "SELECT count(*) AS n,",
    "       percentile_cont(0.25) WITHIN GROUP (ORDER BY salario_usd) AS p25,",
    "       percentile_cont(0.50) WITHIN GROUP (ORDER BY salario_usd) AS mediana,",
    "       percentile_cont(0.75) WITHIN GROUP (ORDER BY salario_usd) AS p75",
    "FROM painel.resposta",
    onde(f, [`salario_usd BETWEEN ${SALARIO_MIN} AND ${SALARIO_MAX}`]),
  );

export const sqlEvolucao = (f: Filtro, tipo: Tipo, nomes: string[]) =>
  juntar(
    "SELECT ano, tecnologia,",
    "       round(100.0 * count(*) / total, 1) AS percentual",
    "FROM (SELECT *, count(*) OVER (PARTITION BY ano) AS total",
    "      FROM painel.resposta",
    "      " + onde({ ...f, ano: undefined }, [`cardinality(${tipo}) > 0`]).replace(/\n/g, "\n      ") + ") AS r,",
    `     unnest(${tipo}) AS tecnologia`,
    `WHERE tecnologia = ANY (${vetor(nomes)})`,
    "GROUP BY ano, tecnologia, total",
    "ORDER BY tecnologia, ano",
  );

export const sqlCombinacoes = (f: Filtro, tipo: Tipo, tech: string) =>
  juntar(
    "SELECT tecnologia, count(*) AS juntas",
    `FROM painel.resposta, unnest(${tipo}) AS tecnologia`,
    onde(f, [`${tipo} @> ${vetor([tech])}`]),
    `GROUP BY tecnologia HAVING tecnologia <> ${texto(tech)}`,
    "ORDER BY juntas DESC, tecnologia",
    "LIMIT 12",
  );

export const sqlPerfil = (f: Filtro, ling: string[], bancos: string[]) => {
  const minhas = vetor([...ling.map((x) => "l:" + x), ...bancos.map((x) => "b:" + x)]);
  return juntar(
    "WITH stack AS (",
    "  SELECT ARRAY(SELECT 'l:' || x FROM unnest(linguagens) x)",
    "      || ARRAY(SELECT 'b:' || x FROM unnest(bancos) x) AS tudo",
    "  FROM painel.resposta",
    "  " + onde(f).replace(/\n/g, "\n  "),
    "), medida AS (",
    "  SELECT cardinality(tudo) AS deles,",
    `         (SELECT count(*) FROM unnest(tudo) x WHERE x = ANY (${minhas})) AS comum`,
    "  FROM stack WHERE cardinality(tudo) > 0",
    ")",
    "SELECT count(*) AS base,",
    `       count(*) FILTER (WHERE comum = ${ling.length + bancos.length}) AS contem,`,
    `       count(*) FILTER (WHERE comum = ${ling.length + bancos.length} AND deles = comum) AS igual,`,
    `       count(*) FILTER (WHERE comum * 2 >= deles + ${ling.length + bancos.length} - comum) AS parecido`,
    "FROM medida",
  );
};
