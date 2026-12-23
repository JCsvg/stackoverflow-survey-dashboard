// Confere cada consulta exibida no site contra o PostgreSQL carregado.
// Uso: PSQL=psql node tests/sql.mjs (depois de ./run.sh export)
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { base } from "./base.mjs";
import * as c from "../web/js/core.js";

const rodar = (consulta) =>
  JSON.parse(execFileSync(process.env.PSQL ?? "psql", ["-XAtq", "-v", "ON_ERROR_STOP=1", "-c",
    `SELECT coalesce(json_agg(t), '[]') FROM (${consulta.replace(/;\s*$/, "")}) t`], { encoding: "utf8", maxBuffer: 1e8 }));
const mapa = (linhas, k, v) => Object.fromEntries(linhas.map((l) => [l[k], Number(l[v])]));
const doJS = (itens) => Object.fromEntries(itens.map((x) => [x.nome, x.n]));

const filtros = [
  {},
  { ano: 2025, area: "Backend" },
  { pais: "Brazil", exp: "3 a 5" },
  { modalidade: "remoto", area: "FullStack", ano: 2023 },
  { pais: "Côte d'Ivoire" },
];
let n = 0;
const igual = (a, b, msg) => { assert.deepEqual(a, b, msg); n++; };
for (const f of filtros) {
  const rs = c.linhas(base, f);
  const rot = JSON.stringify(f);
  for (const tipo of ["linguagens", "bancos"]) {
    igual(mapa(rodar(c.sqlTecnologias(f, tipo, 100)), "tecnologia", "usuarios"), doJS(c.contar(base, rs, tipo).itens), rot + tipo);
    const tech = tipo === "bancos" ? "PostgreSQL" : "TypeScript";
    igual(mapa(rodar(c.sqlCombinacoes(f, tipo, tech)), "tecnologia", "juntas"), doJS(c.combinacoes(base, rs, tipo, tech).itens.slice(0, 12)), rot + "comb");
  }
  igual(mapa(rodar(c.sqlContagem(f, "modalidade")), "modalidade", "respostas"), doJS(c.contarModalidade(base, rs)), rot);
  igual(mapa(rodar(c.sqlContagem(f, "pais")), "pais", "respostas"),
    doJS(c.porPais(base, rs).map((l, k) => ({ nome: base.paises[k], n: l.length })).filter((x) => x.n)), rot);
  const exp = mapa(rodar(c.sqlExperiencia(f)).filter((l) => l.faixa), "faixa", "respostas");
  igual(exp, doJS(c.contarExperiencia(base, rs).itens.filter((x) => x.n)), rot);
  const [s] = rodar(c.sqlSalario(f));
  const js = c.salarios(base, rs);
  igual([s.n, s.p25 ?? 0, s.mediana ?? 0, s.p75 ?? 0], [js.n, js.p25, js.mediana, js.p75], rot + "salário");
  const stack = [["TypeScript", "JavaScript", "SQL"], ["PostgreSQL"]];
  igual(rodar(c.sqlPerfil(f, ...stack))[0], c.perfil(base, rs, ...stack), rot + "perfil");

  const nomes = ["Python", "TypeScript"];
  const semAno = { ...f, ano: undefined };
  for (const l of rodar(c.sqlEvolucao(f, "linguagens", nomes))) {
    const r = c.contar(base, c.linhas(base, { ...semAno, ano: l.ano }), "linguagens");
    const js2 = (100 * r.itens.find((x) => x.nome === l.tecnologia).n) / (r.total - r.vazias);
    assert.ok(Math.abs(Number(l.percentual) - js2) <= 0.05 + 1e-9, rot + l.tecnologia);
    n++;
  }
}
console.log(`${n} comparações entre o SQL exibido e o painel, todas iguais`);
