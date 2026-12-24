import test from "node:test";
import assert from "node:assert/strict";
import { base, meta } from "./base.mjs";
import * as c from "../web/js/core.js";

// Amostra feita à mão: 4 respostas, 2 linguagens, 1 banco.
const mini = () => {
  const m = { n: 4, paises: ["Brazil", "Japan"], modalidades: ["presencial", "remoto"], areas: ["Backend", "Frontend"], linguagens: ["Go", "SQL"], bancos: ["Redis"] };
  const u32 = (v) => Buffer.from(Uint32Array.from(v).buffer);
  const u8 = (v) => Buffer.from(Uint8Array.from(v));
  const b = Buffer.concat([
    u32([10000, 0, 30000, 2000000]), u32([1, 2, 3, 0]),
    u32([1, 3, 2, 0]), u32([0, 0, 0, 0]), u32([1, 0, 0, 0]), u32([0, 0, 0, 0]),
    Buffer.from(Uint16Array.from([0, 0, 1, 1]).buffer),
    u8([23, 24, 25, 25]), u8([1, 1, 0, 0]), u8([1, 4, 30, 255]),
  ]);
  return c.decodificar(m, b.buffer.slice(b.byteOffset, b.byteOffset + b.length));
};

test("a base publicada tem as 203.812 respostas dos três anos", () => {
  assert.equal(meta.n, 203812);
  assert.deepEqual(c.ANOS.map((ano) => c.linhas(base, { ano }).length), [89184, 65437, 49191]);
});

test("base truncada é recusada", () => {
  assert.throws(() => c.decodificar(meta, new ArrayBuffer(10)), /incompleta/);
});

test("filtros combinam ano, área, país e experiência", () => {
  const b = mini();
  assert.deepEqual(c.linhas(b, {}), [0, 1, 2, 3]);
  assert.deepEqual(c.linhas(b, { area: "Backend" }), [0, 2]);
  assert.deepEqual(c.linhas(b, { area: "Frontend", pais: "Japan" }), [2]);
  assert.deepEqual(c.linhas(b, { modalidade: "remoto", exp: "3 a 5" }), [1]);
  assert.deepEqual(c.linhas(b, { exp: "21 ou mais" }), [2]);
  assert.deepEqual(c.linhas(b, { ano: 2025 }), [2, 3]);
});

test("salário ignora vazios e valores fora dos limites", () => {
  const b = mini();
  assert.deepEqual(c.salarios(b, [0, 1, 2, 3]), { n: 2, semDado: 2, p25: 15000, mediana: 20000, p75: 25000 });
  assert.equal(c.salarios(b, []).mediana, 0);
});

test("perfil: contém, igual e parecido por Jaccard", () => {
  const b = mini();
  const rs = c.linhas(b, {});
  // respostas: {Go,Redis}, {Go,SQL}, {SQL}, {}
  assert.deepEqual(c.perfil(b, rs, ["Go"], []), { base: 3, contem: 2, igual: 0, parecido: 2 });
  assert.deepEqual(c.perfil(b, rs, ["Go", "SQL"], []), { base: 3, contem: 1, igual: 1, parecido: 2 });
  assert.deepEqual(c.perfil(b, rs, [], []), { base: 0, contem: 0, igual: 0, parecido: 0 });
});

test("combinações calculam a base e o lift", () => {
  const b = mini();
  const r = c.combinacoes(b, [0, 1, 2, 3], "linguagens", "Go");
  assert.equal(r.base, 2);
  assert.deepEqual(r.itens, [{ nome: "SQL", n: 1, lift: 1 }]);
});

test("o estado vai e volta pela URL e descarta valores inválidos", () => {
  const e = c.inicial();
  Object.assign(e, { vista: "eu", tipo: "bancos", tech: "Redis", minhas: ["C#", "Bash/Shell (all shells)"], blocos: [], por: "pais" });
  e.filtro = { ano: 2024, pais: "Brazil", exp: "3 a 5", area: "Backend" };
  assert.deepEqual(c.deURL(c.paraURL(e), meta), e);
  assert.equal(c.paraURL(c.inicial()), "");
  const ruim = c.deURL("vista=x&ano=1999&pais=Narnia&blocos=salario|foo|salario&perfis=Backend|QA|Jogos|Mobile|IHC", meta);
  assert.equal(ruim.vista, "tecnologia");
  assert.equal(c.deURL("vista=evolucao", meta).vista, "tecnologia");
  assert.equal(c.deURL("vista=painel", meta).vista, "eu");
  assert.deepEqual(ruim.filtro, {});
  assert.deepEqual(ruim.blocos, ["salario"]);
  assert.equal(ruim.perfis.length, 4);
});

test("texto do SQL escapa apóstrofos", () => {
  assert.match(c.sqlContagem({ pais: "Côte d'Ivoire" }, "pais"), /pais = 'Côte d''Ivoire'/);
});
