# Stack Overflow Survey Dashboard

Projeto de Banco de Dados II da UEL. O painel reúne 203.812 respostas das pesquisas de 2023 a 2025. Os filtros mostram como o uso de linguagens e as modalidades de trabalho variam por ano e área de atuação.

![Linguagens e modalidades de trabalho nos três anos da pesquisa](imagens/readme/surveys-painel.webp)

<details>
<summary>Ver as 6.453 respostas da área de Backend em 2025</summary>

![Ver as 6.453 respostas da área de Backend em 2025](imagens/readme/pesquisa.webp)

</details>

## Ferramentas usadas

| Ferramenta | Uso no projeto |
| --- | --- |
| PostgreSQL 18 e PL/pgSQL | Integração dos três anos de pesquisa, gatilhos e consultas analíticas. |
| TypeScript, HTML e CSS | Filtros, gráficos e totais calculados no navegador. |
| Docker Compose e mise | Inicialização do banco e execução das etapas de carga. |

## Respostas por ano

| Ano | Respostas |
| --- | ---: |
| 2023 | 89.184 |
| 2024 | 65.437 |
| 2025 | 49.191 |

## Abrir o painel

Com Node.js 22 e Python 3, execute `npm ci` e `npm start`. Acesse [localhost:8080](http://localhost:8080). O TypeScript lê [os totais agregados](web/dados.json) e processa os filtros no navegador.

Cada resposta conta uma vez no recorte geral, mesmo que a pessoa indique várias ocupações. Uma pessoa pode marcar várias linguagens. O percentual de cada linguagem usa todas as respostas filtradas como denominador, inclusive as que omitiram linguagens. Os percentuais podem somar mais de 100%.

## Reproduzir a integração

Use Docker Compose, psql 18 e mise. Salve cada CSV em `dados/ANO/results.csv`, com ANO igual a 2023, 2024 e 2025. Copie `mise.local.toml.example` para `mise.local.toml`, configure a senha e execute `mise trust` e `mise run tudo` em um banco dedicado. A carga recria os esquemas original e integrado.

1. [run.sh](run.sh) reúne os módulos 00 a 06 de [src/sql](src/sql) em [entrega.sql](entrega.sql). O psql executa a carga inteira na mesma sessão.
2. O PostgreSQL integra 90% das linhas e cria os gatilhos. Os 10% finais entram pelo mesmo fluxo de inserção que as novas respostas.
3. A transação confere os totais, testa atualização e remoção com savepoint e executa duas consultas analíticas.
4. [painel.sql](src/sql/painel.sql) agrega os dados por modalidade, ano e área. Para atualizar só o JSON após mudanças no banco, execute `mise exec -- ./run.sh export`.

## Créditos e licença dos dados

Os dados são do *Stack Overflow Developer Survey*, Stack Exchange Inc., publicados sob a
[Open Database License (ODbL) 1.0](https://opendatacommons.org/licenses/odbl/1-0/), com o conteúdo
de cada célula sob a [Database Contents License (DbCL) 1.0](https://opendatacommons.org/licenses/dbcl/1-0/).
Fonte: [StackExchange/Survey](https://github.com/StackExchange/Survey/tree/main/packages/archive).
Este repositório não redistribui os CSVs.
