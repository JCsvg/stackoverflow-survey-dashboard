// Lê uma resposta por linha (JSON) e grava as colunas compactadas que o site carrega.
import { createInterface } from "node:readline";
import { gzipSync } from "node:zlib";
import { writeFileSync, mkdirSync } from "node:fs";

const dir = process.argv[2] ?? "web/dados";
const linhas = [];
for await (const l of createInterface({ input: process.stdin })) if (l) linhas.push(JSON.parse(l));
if (!linhas.length) throw new Error("Nenhuma resposta recebida");

const dicionario = (valores) => [...new Set(valores)].sort((a, b) => a.localeCompare(b, "en"));
const paises = dicionario(linhas.map((r) => r[1]));
const modalidades = dicionario(linhas.map((r) => r[2]));
const areas = dicionario(linhas.flatMap((r) => r[5]));
const linguagens = dicionario(linhas.flatMap((r) => r[6]));
const bancos = dicionario(linhas.flatMap((r) => r[7]));
if (areas.length > 32 || linguagens.length > 64 || bancos.length > 64 || paises.length > 65535)
  throw new Error("Dicionário maior que a máscara de bits");

const n = linhas.length;
const col = {
  salario: new Uint32Array(n), areas: new Uint32Array(n),
  lingA: new Uint32Array(n), lingB: new Uint32Array(n),
  bancoA: new Uint32Array(n), bancoB: new Uint32Array(n),
  pais: new Uint16Array(n), ano: new Uint8Array(n), modalidade: new Uint8Array(n), experiencia: new Uint8Array(n),
};
const mascara = (itens, dic, i, a, b) => {
  for (const item of itens) {
    const k = dic.indexOf(item);
    if (k < 32) a[i] |= 1 << k;
    else b[i] |= 1 << (k - 32);
  }
};
linhas.forEach(([ano, pais, modalidade, exp, salario, ar, ling, bd], i) => {
  col.ano[i] = ano - 2000;
  col.pais[i] = paises.indexOf(pais);
  col.modalidade[i] = modalidades.indexOf(modalidade);
  col.experiencia[i] = exp ?? 255;
  col.salario[i] = salario == null ? 0 : Math.max(1, Math.min(salario, 4294967295));
  mascara(ar, areas, i, col.areas, col.areas);
  mascara(ling, linguagens, i, col.lingA, col.lingB);
  mascara(bd, bancos, i, col.bancoA, col.bancoB);
});

mkdirSync(dir, { recursive: true });
const bytes = Buffer.concat(Object.values(col).map((c) => Buffer.from(c.buffer)));
writeFileSync(`${dir}/respostas.bin.gz`, gzipSync(bytes, { level: 9 }));
writeFileSync(`${dir}/meta.json`, JSON.stringify({ n, paises, modalidades, areas, linguagens, bancos }));
console.log(`${n} respostas, ${linguagens.length} linguagens, ${bancos.length} bancos, ${paises.length} países`);
