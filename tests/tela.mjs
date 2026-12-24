// Percorre o site em um Chromium sem janela. CHROMIUM aponta o executável, URL testa o publicado.
import assert from "node:assert/strict";
import { createServer } from "node:http";
import { readFile } from "node:fs/promises";
import { extname, join } from "node:path";
import { chromium } from "playwright-core";

let servidor;
let url = process.env.URL_SITE;
if (!url) {
  const tipos = { ".html": "text/html", ".js": "text/javascript", ".css": "text/css", ".json": "application/json", ".woff2": "font/woff2" };
  servidor = createServer(async (req, res) => {
    const caminho = new URL(req.url, "http://x").pathname;
    try {
      const corpo = await readFile(join("web", caminho === "/" ? "index.html" : caminho));
      res.writeHead(200, { "content-type": tipos[extname(caminho) || ".html"] ?? "application/octet-stream" }).end(corpo);
    } catch {
      res.writeHead(404).end();
    }
  });
  await new Promise((ok) => servidor.listen(0, "127.0.0.1", ok));
  url = `http://127.0.0.1:${servidor.address().port}/`;
}
const navegador = await chromium.launch({ executablePath: process.env.CHROMIUM ?? "/usr/bin/chromium" });
const fotos = process.env.FOTOS;
let passos = 0;
const erros = [];
try {
  const contexto = await navegador.newContext({ viewport: { width: 1280, height: 1000 }, permissions: ["clipboard-read", "clipboard-write"] });
  const p = await contexto.newPage();
  p.on("pageerror", (e) => erros.push(e.message));
  p.on("console", (m) => m.type() === "error" && erros.push(m.text()));
  const passo = async (nome, fn) => { await fn(); passos++; console.log("ok", nome); };
  const caderno = (nome) => p.getByRole("button", { name: nome, exact: true }).click();
  const total = () => p.locator("#total").textContent();

  await p.goto(url);
  await p.locator(".linha").first().waitFor();
  await passo("carrega as 203.812 respostas", async () => assert.equal(await total(), "203.812"));
  if (fotos) await p.screenshot({ path: `${fotos}/surveys-depois.png` });

  await passo("filtros mudam o total e a URL", async () => {
    await p.selectOption("select[name=ano]", "2025");
    await p.selectOption("select[name=area]", "Backend");
    assert.notEqual(await total(), "203.812");
    assert.match(p.url(), /ano=2025&area=Backend/);
  });
  await passo("abas do cartão filtram a área", async () => {
    await p.locator(".abas").first().getByRole("button", { name: "Mobile" }).click();
    assert.match(p.url(), /area=Mobile/);
    await p.locator(".abas").first().getByRole("button", { name: "Todos" }).click();
  });
  await passo("construtor adiciona, reordena e persiste o painel", async () => {
    await caderno("Minha stack");
    await p.getByRole("checkbox", { name: "Salário anual" }).check();
    await p.getByRole("button", { name: "Subir Salário anual" }).click();
    const ordem = await p.locator("[data-bloco]").evaluateAll((n) => n.map((x) => x.dataset.bloco));
    assert.deepEqual(ordem, ["linguagens", "modalidade", "salario", "bancos"]);
    await p.goto(url + "#vista=eu");
    await p.reload();
    await p.locator("[data-bloco]").first().waitFor();
    assert.deepEqual(await p.locator("[data-bloco]").evaluateAll((n) => n.map((x) => x.dataset.bloco)), ordem);
  });
  await passo("SQL reflete o filtro e o link copiado restaura", async () => {
    await p.selectOption("select[name=pais]", "Brazil");
    await p.locator("details.sql summary").first().click();
    assert.match(await p.locator("details.sql pre").first().textContent(), /pais = 'Brazil'/);
    await p.getByRole("button", { name: "Copiar link" }).first().click();
    const link = await p.evaluate(() => navigator.clipboard.readText());
    const antes = await total();
    const outra = await contexto.newPage();
    await outra.goto(link);
    await outra.locator("[data-bloco]").first().waitFor();
    assert.equal(await outra.locator("#total").textContent(), antes);
    await outra.close();
    await p.getByRole("button", { name: "Apagar filtros" }).click();
  });
  const foto = async (nome) => fotos && p.screenshot({ path: `${fotos}/surveys-${nome}.png`, fullPage: true });
  await passo("comparador mostra 4 perfis", async () => {
    await caderno("Perfil");
    assert.equal(await p.locator("#s1-3 table").first().locator("thead th").count(), 5);
    await foto("perfis");
  });
  await passo("evolução desenha 8 gráficos e anima o ranking", async () => {
    await caderno("Tecnologia");
    assert.equal(await p.locator("#folha svg").count(), 8);
    await p.getByRole("button", { name: "Passar os três anos" }).click();
    await p.getByRole("heading", { name: "Ranking de 2023" }).waitFor();
    await p.getByRole("heading", { name: "Ranking de 2025" }).waitFor();
    await foto("evolucao");
  });
  await passo("mapa abre o país clicado e troca a métrica", async () => {
    await caderno("Mapa");
    await p.locator('path[data-pais="Brazil"]').click();
    await p.locator("#pais h2", { hasText: "Brazil" }).waitFor();
    await p.getByRole("button", { name: "Voltar ao mundo" }).click();
    await p.getByLabel("Pintar o mapa por").selectOption("salario");
    assert.match(await p.locator(".escala").textContent(), /US\$/);
    await foto("mapa");
  });
  await passo("combinações partem da tecnologia escolhida", async () => {
    await caderno("Tecnologia");
    await p.getByLabel("Partindo de").selectOption("Rust");
    assert.match(await p.locator("#s2-2 table thead").textContent(), /Rust/);
    await foto("combinacoes");
  });
  await passo("meu cartão conta perfis semelhantes", async () => {
    await caderno("Minha stack");
    await p.getByRole("checkbox", { name: "TypeScript", exact: true }).check();
    await p.getByRole("checkbox", { name: "PostgreSQL", exact: true }).check();
    assert.match(await p.locator("#s6-1 .resultado").textContent(), /usam tudo/);
    assert.equal(await p.evaluate(() => document.activeElement.value), "PostgreSQL", "o foco continua na marcação");
    await foto("cartao");
  });
  await passo("salários por modalidade e por país", async () => {
    await caderno("Salários");
    await p.getByLabel("Comparar por").selectOption("modalidade");
    assert.ok((await p.locator("#s4-2 tbody tr").count()) >= 3);
    await p.getByLabel("Comparar por").selectOption("pais");
    assert.equal(await p.locator("#s4-2 tbody tr").count(), 20);
    await foto("salarios");
  });
  await passo("recorte vazio avisa em vez de quebrar", async () => {
    await p.goto(url + "#pais=Palau&ano=2025&area=IHC&exp=0+a+2");
    await p.getByText("Nenhuma folha marcada").first().waitFor();
  });
  await passo("celular de 360 px não rola para o lado", async () => {
    await p.setViewportSize({ width: 360, height: 780 });
    for (const vista of ["perfil", "tecnologia", "trabalho", "salarios", "mapa", "eu", "metodo"]) {
      await p.goto(`${url}#vista=${vista}&minhas=Python`);
      await p.locator("#folha h2").first().waitFor();
      const largura = await p.evaluate(() => document.documentElement.scrollWidth);
      assert.ok(largura <= 360, `${vista}: ${largura}px`);
      if (vista === "tecnologia" && fotos) await p.screenshot({ path: `${fotos}/surveys-celular.png` });
    }
  });
  assert.deepEqual(erros, []);
  console.log(`${passos} passos, sem erros no console`);
} finally {
  await navegador.close();
  servidor?.close();
}
