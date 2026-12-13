-- 03-funcoes_carga.sql
-- ==================================================================
--              [03] Funções para Normalização de Dados
-- ==================================================================
-- Funções PL/pgSQL que levam os dados das tabelas originais para o esquema integrado,
-- padronizando os valores no caminho.

-- ==================================================================
--                             0. limpar
-- ==================================================================
-- descrição: tira os espaços das pontas e transforma 'NA' e texto vazio em NULL. Roda antes de
--            qualquer outra função, para elas nunca verem 'NA'.
-- entrada: um texto qualquer vindo do CSV (pode ser NULL).
-- saida: o texto limpo, ou NULL se não há resposta.
CREATE OR REPLACE FUNCTION integrado.limpar(p_texto text)
RETURNS text
AS $$
DECLARE
    v_aux text;
BEGIN
    v_aux := BTRIM(p_texto);
    IF v_aux IS NULL
    OR v_aux LIKE 'NA'
    OR v_aux = ''
    THEN
        RETURN NULL;
    END IF;
    RETURN v_aux;
END;
$$
LANGUAGE plpgsql;

-- ==================================================================
--                     1. padronizar_modalidade
-- ==================================================================
-- descrição: converte os textos de RemoteWork em remoto, hibrido ou presencial.
-- entrada: o texto de RemoteWork do CSV (já limpo, ou NULL).
-- saida: 'remoto', 'hibrido', 'presencial' ou NULL.
--          Tem que ser EXATAMENTE o nome que está em modalidade_trabalho.nome.
CREATE OR REPLACE FUNCTION integrado.padronizar_modalidade(p_texto text)
RETURNS text
AS $$
DECLARE

    v_retorno text;
BEGIN

    CASE p_texto
        WHEN 'Remote' THEN
            v_retorno := 'remoto';
        WHEN 'In-person' THEN
            v_retorno := 'presencial';
        ELSE
            v_retorno := NULL;
    END CASE;

    IF p_texto LIKE '%Hybrid%'
    OR p_texto LIKE '%flexible%'
    THEN
        v_retorno := 'hibrido';
    END IF;
    RETURN v_retorno;
END;
$$
LANGUAGE plpgsql;

-- ==================================================================
--                        2. padronizar_area
-- ==================================================================
-- descrição: agrupa os 49 tipos de dev do CSV em 18 áreas de atuação.
-- entrada: UM tipo de dev do CSV (um pedaço já separado por ';' e limpo).
-- saida: o nome da área (areas.nome). Tipo fora da lista: 'Outros'. NULL entra, NULL sai.
--
--                  |DEV|
--   FullStack        Developer, full-stack
--   Backend          Developer, back-end
--   Frontend         Developer, front-end
--   Mobile           Developer, mobile
--   Jogos            Developer, game or graphics
--   QA               Developer, QA or test
--   Desenvolvedor    Developer, desktop or enterprise applications |
--                    Developer, embedded applications or devices | Developer Experience |
--                    Developer Advocate | Architect, software or solutions

--                  |DADOS|
--   Ciencia de Dados Data scientist or machine learning specialist | Data scientist |
--                    Data engineer | Engineer, data | Data or business analyst
--   Inteligencia Artificial
--                    AI/ML engineer | Developer, AI | Developer, AI apps or physical AI
--   Banco de Dados   Database administrator | Database administrator or engineer

--               |INFRA E SEGURANCA|
--   DevOps           DevOps specialist | DevOps engineer or professional
--   Infraestrutura   Cloud infrastructure engineer | System administrator |
--                    Support engineer or analyst | Engineer, site reliability
--   Ciberseguranca   Security professional | Cybersecurity or InfoSec professional

--                  |OUTRAS|
--   IHC              Designer | UX, Research Ops or UI design professional
--   Gestao           Engineering manager | Project manager | Product manager |
--                    Senior Executive (C-Suite, VP, etc.) | Senior executive (C-suite, VP, etc.) |
--                    Founder, technology or otherwise
--   Pesquisa         Academic researcher | Research & Development role | Scientist |
--                    Applied scientist
--   Estudante        Student
--   Outros           Other (please specify): | Educator | Blockchain | Hardware Engineer |
--                    Retired | Marketing or sales professional | Financial analyst or engineer
CREATE OR REPLACE FUNCTION integrado.padronizar_area(p_texto text)
RETURNS text
AS $$
DECLARE
    v_tipo text;
    v_maiusculo text;
BEGIN
    IF p_texto IS NULL THEN
        RETURN NULL;
    END IF;
    v_maiusculo := UPPER(p_texto);

    CASE
        -- BANCo de Dados
        WHEN v_maiusculo LIKE '%DATABASE%' THEN
            v_tipo := 'Banco de Dados';

        -- IHC
        WHEN v_maiusculo LIKE '%DESIGNER%'
          OR p_texto LIKE '%UI%' THEN

            v_tipo := 'IHC';
        --- Pesquisa
        WHEN v_maiusculo LIKE '%ESEARCH%'
          OR v_maiusculo LIKE '%APPLIED%'
          OR p_texto LIKE '%Scientist%' THEN
            v_tipo := 'Pesquisa';

        WHEN v_maiusculo LIKE '%SCIENTIST%'
          OR v_maiusculo LIKE '%DATA%' THEN

            v_tipo := 'Ciencia de Dados';

        WHEN p_texto LIKE '%AI%' THEN
            v_tipo := 'Inteligencia Artificial';

        WHEN p_texto = 'Student' THEN
            v_tipo := 'Estudante';

        WHEN v_maiusculo LIKE '%EXECUTIVE%'
          OR v_maiusculo LIKE '%FOUNDER%'
          OR v_maiusculo LIKE '%MANAGER%' THEN
            v_tipo := 'Gestao';

        WHEN v_maiusculo LIKE '%SECURITY%' THEN
            v_tipo := 'Ciberseguranca';

        WHEN v_maiusculo LIKE '%DEVOPS%' THEN
            v_tipo := 'DevOps';

        WHEN v_maiusculo LIKE '%INFRASTRUCTURE%'
          OR v_maiusculo LIKE '%ADMINISTRATOR%'
          OR v_maiusculo LIKE '%SUPPORT%'
          OR v_maiusculo LIKE '%RELIABILITY%' THEN
            v_tipo := 'Infraestrutura';

        --- DEV
        WHEN v_maiusculo LIKE '%BACK-END%' THEN
            v_tipo := 'Backend';

        WHEN v_maiusculo LIKE '%FRONT-END%' THEN
            v_tipo := 'Frontend';

        WHEN v_maiusculo LIKE '%FULL-STACK%' THEN
            v_tipo := 'FullStack';

        WHEN v_maiusculo LIKE '%GAME%' THEN
            v_tipo := 'Jogos';

        WHEN p_texto LIKE '%QA%' THEN
            v_tipo := 'QA';

        WHEN v_maiusculo LIKE '%MOBILE%' THEN
            v_tipo := 'Mobile';

        WHEN v_maiusculo LIKE '%DEVELOPER%'
          OR v_maiusculo LIKE '%ARCHITECT%' THEN
            v_tipo := 'Desenvolvedor';

        --- Outros
        ELSE
            v_tipo := 'Outros';
        END CASE;

    RETURN v_tipo;

END;
$$
LANGUAGE plpgsql;

-- ==================================================================
--                      3. padronizar_linguagem
-- ==================================================================
-- descrição: troca Cobol/COBOL por COBOL; as demais linguagens saem iguais.
-- entrada: UMA linguagem (um pedaço já separado por ';' e limpo).
-- saida: o nome padronizado, ou o próprio nome se não há troca.
--
--              |LINGUAGENS|
--     Ada, Apex*, APL*, Assembly, Bash/Shell (all shells), C, C#, C++, Clojure*, COBOL, Crystal*,
--     Dart, Delphi, Elixir, Erlang, F#, Flow*, Fortran, GDScript, Gleam*, Go, Groovy, Haskell*,
--     HTML/CSS, Java, JavaScript, Julia*, Kotlin, Lisp, Lua, MATLAB, MicroPython*, Mojo*, Nim*,
--     Objective-C*, OCaml, Perl, PHP, PowerShell, Prolog, Python, R, Raku*, Ruby, Rust, SAS*,
--     Scala, Solidity*, SQL, Swift, TypeScript, VBA, Visual Basic (.Net), Zephyr*, Zig
CREATE OR REPLACE FUNCTION integrado.padronizar_linguagem(p_texto text)
RETURNS text
AS $$
DECLARE
    v_linguagem text;
BEGIN
    IF p_texto IS NULL THEN
        RETURN NULL;
    END IF;

    CASE
        WHEN UPPER(p_texto) = 'COBOL' THEN
            v_linguagem := 'COBOL';

        ELSE
            v_linguagem := p_texto;
    END CASE;

    RETURN v_linguagem;

END;
$$
LANGUAGE plpgsql;

-- ==================================================================
--                            4. id_area
-- ==================================================================
-- descrição: devolve o id de uma área, criando-a se ainda não existe.
--            A tabela areas começa vazia: na primeira vez que um nome
--            aparece ele é inserido, nas outras só se busca o id.
-- entrada: o nome da área JÁ padronizado.
-- saida: o id (integer) da linha em areas.
CREATE OR REPLACE FUNCTION integrado.id_area(p_nome text)
RETURNS integer
AS $$
DECLARE
    v_id integer;
BEGIN
    IF p_nome IS NULL THEN
        RETURN NULL;
    END IF;

    -- 1. já existe?
    SELECT id INTO v_id
    FROM integrado.areas
    WHERE nome = p_nome;

    -- 2. não existe: cria e pega o id novo
    IF v_id IS NULL THEN
        INSERT INTO integrado.areas (nome)
        VALUES (p_nome)
        RETURNING id INTO v_id;
    END IF;

    RETURN v_id;

END;
$$
LANGUAGE plpgsql;

-- ==================================================================
--                          5. id_linguagem
-- ==================================================================
-- descrição: devolve o id de uma linguagem, criando-a se ainda não
--            existe. A tabela linguagem começa vazia: na primeira
--            vez que um nome aparece ele é inserido, nas outras só
--            se busca o id.
-- entrada: o nome da linguagem JÁ padronizado.
-- saida: o id (integer) da linha em linguagem.
CREATE OR REPLACE FUNCTION integrado.id_linguagem(p_nome text)
RETURNS integer
AS $$
DECLARE
    v_id integer;
BEGIN
    IF p_nome IS NULL THEN
        RETURN NULL;
    END IF;

    SELECT id INTO v_id
    FROM integrado.linguagem
    WHERE nome = p_nome;

    IF v_id IS NULL THEN
        INSERT INTO integrado.linguagem (nome)
        VALUES (p_nome)
        RETURNING id INTO v_id;
    END IF;

    RETURN v_id;

END;
$$
LANGUAGE plpgsql;

-- ==================================================================
--                       6. integrar_resposta
-- ==================================================================
-- descrição: grava uma resposta (uma pessoa de um ano) e suas
--            ligações no esquema integrado. Processa UMA linha por
--            vez de propósito: os triggers do item 4 chamam esta
--            mesma função.
-- entrada: os 5 valores crus de uma linha da tabela original (todos text):
--          p_ano        2023, 2024 ou 2025
--          p_responseid o responseid (texto, ex.: '7')
--          p_remotework o texto de RemoteWork
--          p_devtype    o texto de DevType, com vários valores separados por ';'
--          p_languages  o texto de LanguageHaveWorkedWith, idem
-- saida: Void.
CREATE OR REPLACE FUNCTION integrado.integrar_resposta(
    p_ano        integer,
    p_responseid text,
    p_remotework text,
    p_devtype    text,
    p_languages  text
)
RETURNS void
AS $$
DECLARE
    v_response_id   integer;
    v_modalidade_id integer;
    v_item          text;
    v_nome          text;
BEGIN
    v_response_id := p_responseid::integer;

    SELECT id INTO v_modalidade_id
    FROM integrado.modalidade_trabalho
    WHERE nome = integrado.padronizar_modalidade(integrado.limpar(p_remotework));

    DELETE FROM integrado.resposta
    WHERE ano = p_ano
      AND response_id = v_response_id;

    INSERT INTO integrado.resposta (ano, response_id, modalidade_id)
    VALUES (p_ano, v_response_id, v_modalidade_id);

    FOR v_item IN SELECT regexp_split_to_table(coalesce(p_devtype, ''), ';') LOOP
        v_nome := integrado.limpar(v_item);
        CONTINUE WHEN v_nome IS NULL;

        INSERT INTO integrado.resposta_area (ano, response_id, area_id)
        VALUES (p_ano, v_response_id, integrado.id_area(integrado.padronizar_area(v_nome)))
        ON CONFLICT DO NOTHING;
    END LOOP;

    -- 4. linguagens: igual às áreas
    FOR v_item IN SELECT regexp_split_to_table(coalesce(p_languages, ''), ';') LOOP
        v_nome := integrado.limpar(v_item);
        CONTINUE WHEN v_nome IS NULL;

        INSERT INTO integrado.resposta_linguagem (ano, response_id, linguagem_id)
        VALUES (p_ano, v_response_id, integrado.id_linguagem(integrado.padronizar_linguagem(v_nome)))
        ON CONFLICT DO NOTHING;
    END LOOP;

END;
$$
LANGUAGE plpgsql;

-- ==================================================================
--                       7. carregar_integrada
-- ==================================================================
-- descrição: integra todas as linhas dos 3 anos, chamando
--            integrar_resposta uma a uma.
-- entrada: nenhuma.
-- saida: Void.
CREATE OR REPLACE FUNCTION integrado.carregar_integrada()
RETURNS void
AS $$
DECLARE
    v_ano   integer;
    v_linha record;
    v_n     bigint;
BEGIN
    FOR v_ano IN SELECT ano FROM integrado.ano ORDER BY ano LOOP
        v_n := 0;

        FOR v_linha IN EXECUTE format(
            'SELECT "ResponseId", "RemoteWork", "DevType", "LanguageHaveWorkedWith"
             FROM original.survey_%s ORDER BY ctid', v_ano)
        LOOP
            PERFORM integrado.integrar_resposta(
                v_ano,
                v_linha."ResponseId",
                v_linha."RemoteWork",
                v_linha."DevType",
                v_linha."LanguageHaveWorkedWith");
            v_n := v_n + 1;
        END LOOP;

        RAISE NOTICE '%: % respostas integradas', v_ano, v_n;
    END LOOP;
END;
$$
LANGUAGE plpgsql;

\echo 'Integrando os primeiros 90% pela função integrado.carregar_integrada()'
SELECT integrado.carregar_integrada();

\echo 'Conferindo as contagens antes dos 10% finais (90%)'
WITH originais AS (
    SELECT 2023 AS ano, count(*) AS n FROM original.survey_2023
    UNION ALL SELECT 2024, count(*) FROM original.survey_2024
    UNION ALL SELECT 2025, count(*) FROM original.survey_2025
), integradas AS (
    SELECT ano, count(*) AS n FROM integrado.resposta GROUP BY ano
)
SELECT c.ano,
       c.corte_90 AS esperado,
       o.n AS originais,
       coalesce(i.n, 0) AS integradas,
       (c.corte_90 = o.n AND c.corte_90 = coalesce(i.n, 0)) AS confere
FROM original.carga c
JOIN originais o USING (ano)
LEFT JOIN integradas i USING (ano)
ORDER BY c.ano;
-- ===============================================================================================================================
