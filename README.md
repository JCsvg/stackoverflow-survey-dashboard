# Gabarito dev, painel da pesquisa do Stack Overflow

[Abrir a demo](https://jcsvg.github.io/stackoverflow-survey-dashboard/)

Projeto de Banco de Dados II da UEL. O site reúne 203.812 respostas das pesquisas de 2023 a 2025, integradas em PostgreSQL, e faz todas as contas no navegador.

![Capítulo de tecnologia, com o ranking de linguagens em barras](imagens/readme/surveys-painel.webp)

<details>
<summary>Comparador de perfis</summary>

![Backend, Frontend, Mobile e FullStack lado a lado](imagens/readme/surveys-perfis.webp)

</details>

## O que dá para fazer

- Comparar até 4 áreas de atuação lado a lado.
- Ver a participação de linguagens e bancos de 2023 a 2025, com o ranking passando ano a ano.
- Explorar um mapa por respostas, salário mediano, trabalho remoto ou uso de uma linguagem.
- Descobrir o que aparece junto com cada tecnologia, com o lift em relação ao recorte.
- Marcar a própria stack e contar quantas pessoas se parecem com ela.
- Comparar salários por experiência, modalidade, área, país ou ano (P25, mediana e P75).
- Montar um painel próprio, reordenar os indicadores e compartilhar tudo pelo link.
- Abrir a consulta SQL de cada análise.

## Ferramentas usadas

| Ferramenta | Uso no projeto |
| --- | --- |
| PostgreSQL 18 e PL/pgSQL | Integração dos três anos de pesquisa, gatilhos e base do painel. |
| TypeScript, HTML, CSS e SVG | Filtros, contagens, percentis e gráficos no navegador, sem framework. |
| Node.js | Compactação da base (1,6 MB para 203.812 linhas) e testes. |
| Playwright e GitHub Actions | Teste do site em Chromium e publicação no Pages. |
| Docker Compose e mise | Inicialização do banco e etapas de carga. |

## Respostas por ano

| Ano | Respostas |
| --- | ---: |
| 2023 | 89.184 |
| 2024 | 65.437 |
| 2025 | 49.191 |

## Rodar e testar

Com Node.js 22 e Python 3, execute `npm ci` e `npm start` e acesse [localhost:8080](http://localhost:8080).

- `npm test` compila e roda 8 testes das regras (filtros, percentis, perfil, URL).
- `npm run test:tela` percorre o site em um Chromium sem janela, em 13 passos, inclusive com 360 px de largura. Use `CHROMIUM` para apontar outro executável e `URL_SITE` para testar o publicado.
- `node tests/sql.mjs` compara 75 resultados do site com o SQL exibido, rodando no PostgreSQL carregado. Use `PSQL` para apontar outro executável.

Na contagem geral cada resposta vale uma vez, mesmo que a pessoa marque várias áreas. Uma pessoa pode marcar várias linguagens, e o percentual usa todas as respostas filtradas como denominador, inclusive as que omitiram a pergunta (35,6% em 2025). A seção Evolução usa só quem marcou algo. Salários fora de US$ 1.000 a US$ 1.000.000 ficam de fora e grupos com menos de 30 não aparecem.

## Reproduzir a integração

Use Docker Compose, psql 18 e mise. Salve cada CSV em `dados/ANO/results.csv`, com ANO igual a 2023, 2024 e 2025. Copie `mise.local.toml.example` para `mise.local.toml`, configure a senha e execute `mise trust` e `mise run tudo` em um banco dedicado. A carga recria os esquemas original e integrado.

1. [run.sh](run.sh) reúne os módulos 00 a 06 de [src/sql](src/sql) em [entrega.sql](entrega.sql). O psql executa a carga inteira na mesma sessão.
2. O PostgreSQL integra 90% das linhas e cria os gatilhos. Os 10% finais entram pelo mesmo fluxo de inserção que as novas respostas.
3. A transação confere os totais, testa atualização e remoção com savepoint e executa duas consultas analíticas.
4. [painel.sql](src/sql/painel.sql) cria `painel.resposta`, uma linha por resposta, sobre a qual rodam as consultas exibidas no site. [gerar.mjs](scripts/gerar.mjs) compacta essa tabela em `web/dados`. Para refazer só esses arquivos, execute `mise exec -- ./run.sh export`. O contorno do mapa sai de `npm run mapa`.

## Créditos e licença dos dados

Os dados são do *Stack Overflow Developer Survey*, Stack Exchange Inc., publicados sob a
[Open Database License (ODbL) 1.0](https://opendatacommons.org/licenses/odbl/1-0/), com o conteúdo
de cada célula sob a [Database Contents License (DbCL) 1.0](https://opendatacommons.org/licenses/dbcl/1-0/).
Fonte: [StackExchange/Survey](https://github.com/StackExchange/Survey/tree/main/packages/archive).
Este repositório não redistribui os CSVs. A base derivada em `web/dados` traz ano, país, modalidade, experiência, salário, áreas, linguagens e bancos de cada resposta, sob a mesma ODbL 1.0.

O mapa usa Natural Earth (domínio público) pelo pacote world-atlas. As fontes Roboto, Roboto Slab e Courier Prime são distribuídas com as licenças em [web/fontes](web/fontes).
