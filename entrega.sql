-- 00-Cabecalho.sql

-- NOME: João Carlos dos Santos Correia

-- Dividi o trabalho em 7 módulos.sql para facilitar a criação e entendimento das partes,
-- por conta disso cada parte terá escrito NN-Modulo.sql. (é apenas uma questão de organização)
-- e depois utilizei cat para juntar tudo em entregas.sql;

--- PASSOS (MÓDULOS)
-- [01] Criação do Scheme e das Tabelas com os Dados Originais;
-- Análise das colunas das tabelas (ver o que elas têm em comum);


-- [02] Criação de Tabelas com integração de algumas colunas das Tabelas Originais;

-- [03] Funções para Normalização de Dados;
-- Listagem e agrupamento de atributos para algumas funções;


-- [04] Triggers


-- [05] Carregamento dos 10%
-- Inserções e chamadas de funções


-- [06] Consultas
-- ===============================================================================================================================
-- 01-originais.sql
-- ==================================================================
--          [01] Criação das Tabelas com os Dados Originais
-- ==================================================================
-- COMO EXECUTAR (psql):
--   1. Abrir o psql na pasta que tem a pasta dados/, com esta estrutura
--      (a mesma do repositório StackExchange/Survey, packages/archive):
--         dados/2023/results.csv
--         dados/2024/results.csv
--         dados/2025/results.csv
--   2. psql -d NOME_DO_BANCO -f entrega.sql
--
-- O \copy lê os CSVs na máquina onde o psql roda, então não precisa de permissão no servidor.
-- O script recria os schemas original (tabelas do CSV) e integrado (o resto), tudo numa transação só.
-- As tabelas originais usam os mesmos nomes de coluna do CSV (entre aspas), todas text.

\set ON_ERROR_STOP on
\pset pager off
\timing on

BEGIN;
SET LOCAL client_encoding = 'UTF8';

DROP SCHEMA IF EXISTS integrado CASCADE;
DROP SCHEMA IF EXISTS original CASCADE;
CREATE SCHEMA original;
CREATE SCHEMA integrado;

--- 2023: 84 colunas
-- entrada_2023 guarda o CSV inteiro. Agora entram só os 90%,
-- os 10% finais entram no módulo [05], para os triggers dispararem.
CREATE TABLE original.survey_2023 (
    "ResponseId" text PRIMARY KEY, "Q120" text, "MainBranch" text, "Age" text, "Employment" text,
    "RemoteWork" text, "CodingActivities" text, "EdLevel" text, "LearnCode" text,
    "LearnCodeOnline" text, "LearnCodeCoursesCert" text, "YearsCode" text, "YearsCodePro" text,
    "DevType" text, "OrgSize" text, "PurchaseInfluence" text, "TechList" text, "BuyNewTool" text,
    "Country" text, "Currency" text, "CompTotal" text, "LanguageHaveWorkedWith" text,
    "LanguageWantToWorkWith" text, "DatabaseHaveWorkedWith" text, "DatabaseWantToWorkWith" text,
    "PlatformHaveWorkedWith" text, "PlatformWantToWorkWith" text, "WebframeHaveWorkedWith" text,
    "WebframeWantToWorkWith" text, "MiscTechHaveWorkedWith" text, "MiscTechWantToWorkWith" text,
    "ToolsTechHaveWorkedWith" text, "ToolsTechWantToWorkWith" text,
    "NEWCollabToolsHaveWorkedWith" text, "NEWCollabToolsWantToWorkWith" text,
    "OpSysPersonal use" text, "OpSysProfessional use" text, "OfficeStackAsyncHaveWorkedWith" text,
    "OfficeStackAsyncWantToWorkWith" text, "OfficeStackSyncHaveWorkedWith" text,
    "OfficeStackSyncWantToWorkWith" text, "AISearchHaveWorkedWith" text,
    "AISearchWantToWorkWith" text, "AIDevHaveWorkedWith" text, "AIDevWantToWorkWith" text,
    "NEWSOSites" text, "SOVisitFreq" text, "SOAccount" text, "SOPartFreq" text, "SOComm" text,
    "SOAI" text, "AISelect" text, "AISent" text, "AIAcc" text, "AIBen" text,
    "AIToolInterested in Using" text, "AIToolCurrently Using" text,
    "AIToolNot interested in Using" text, "AINextVery different" text,
    "AINextNeither different nor similar" text, "AINextSomewhat similar" text,
    "AINextVery similar" text, "AINextSomewhat different" text, "TBranch" text, "ICorPM" text,
    "WorkExp" text, "Knowledge_1" text, "Knowledge_2" text, "Knowledge_3" text, "Knowledge_4" text,
    "Knowledge_5" text, "Knowledge_6" text, "Knowledge_7" text, "Knowledge_8" text,
    "Frequency_1" text, "Frequency_2" text, "Frequency_3" text, "TimeSearching" text,
    "TimeAnswering" text, "ProfessionalTech" text, "Industry" text, "SurveyLength" text,
    "SurveyEase" text, "ConvertedCompYearly" text
);
CREATE TEMP TABLE entrada_2023 (LIKE original.survey_2023) ON COMMIT DROP;
\echo 'Lendo dados/2023/results.csv'
\copy entrada_2023 FROM 'dados/2023/results.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

--- 2024: 114 colunas
-- entrada_2024 guarda o CSV inteiro. Agora entram só os 90%,
-- os 10% finais entram no módulo [05], para os triggers dispararem.
CREATE TABLE original.survey_2024 (
    "ResponseId" text PRIMARY KEY, "MainBranch" text, "Age" text, "Employment" text,
    "RemoteWork" text, "Check" text, "CodingActivities" text, "EdLevel" text, "LearnCode" text,
    "LearnCodeOnline" text, "TechDoc" text, "YearsCode" text, "YearsCodePro" text, "DevType" text,
    "OrgSize" text, "PurchaseInfluence" text, "BuyNewTool" text, "BuildvsBuy" text,
    "TechEndorse" text, "Country" text, "Currency" text, "CompTotal" text,
    "LanguageHaveWorkedWith" text, "LanguageWantToWorkWith" text, "LanguageAdmired" text,
    "DatabaseHaveWorkedWith" text, "DatabaseWantToWorkWith" text, "DatabaseAdmired" text,
    "PlatformHaveWorkedWith" text, "PlatformWantToWorkWith" text, "PlatformAdmired" text,
    "WebframeHaveWorkedWith" text, "WebframeWantToWorkWith" text, "WebframeAdmired" text,
    "EmbeddedHaveWorkedWith" text, "EmbeddedWantToWorkWith" text, "EmbeddedAdmired" text,
    "MiscTechHaveWorkedWith" text, "MiscTechWantToWorkWith" text, "MiscTechAdmired" text,
    "ToolsTechHaveWorkedWith" text, "ToolsTechWantToWorkWith" text, "ToolsTechAdmired" text,
    "NEWCollabToolsHaveWorkedWith" text, "NEWCollabToolsWantToWorkWith" text,
    "NEWCollabToolsAdmired" text, "OpSysPersonal use" text, "OpSysProfessional use" text,
    "OfficeStackAsyncHaveWorkedWith" text, "OfficeStackAsyncWantToWorkWith" text,
    "OfficeStackAsyncAdmired" text, "OfficeStackSyncHaveWorkedWith" text,
    "OfficeStackSyncWantToWorkWith" text, "OfficeStackSyncAdmired" text,
    "AISearchDevHaveWorkedWith" text, "AISearchDevWantToWorkWith" text, "AISearchDevAdmired" text,
    "NEWSOSites" text, "SOVisitFreq" text, "SOAccount" text, "SOPartFreq" text, "SOHow" text,
    "SOComm" text, "AISelect" text, "AISent" text, "AIBen" text, "AIAcc" text, "AIComplex" text,
    "AIToolCurrently Using" text, "AIToolInterested in Using" text,
    "AIToolNot interested in Using" text, "AINextMuch more integrated" text,
    "AINextNo change" text, "AINextMore integrated" text, "AINextLess integrated" text,
    "AINextMuch less integrated" text, "AIThreat" text, "AIEthics" text, "AIChallenges" text,
    "TBranch" text, "ICorPM" text, "WorkExp" text, "Knowledge_1" text, "Knowledge_2" text,
    "Knowledge_3" text, "Knowledge_4" text, "Knowledge_5" text, "Knowledge_6" text,
    "Knowledge_7" text, "Knowledge_8" text, "Knowledge_9" text, "Frequency_1" text,
    "Frequency_2" text, "Frequency_3" text, "TimeSearching" text, "TimeAnswering" text,
    "Frustration" text, "ProfessionalTech" text, "ProfessionalCloud" text,
    "ProfessionalQuestion" text, "Industry" text, "JobSatPoints_1" text, "JobSatPoints_4" text,
    "JobSatPoints_5" text, "JobSatPoints_6" text, "JobSatPoints_7" text, "JobSatPoints_8" text,
    "JobSatPoints_9" text, "JobSatPoints_10" text, "JobSatPoints_11" text, "SurveyLength" text,
    "SurveyEase" text, "ConvertedCompYearly" text, "JobSat" text
);
CREATE TEMP TABLE entrada_2024 (LIKE original.survey_2024) ON COMMIT DROP;
\echo 'Lendo dados/2024/results.csv'
\copy entrada_2024 FROM 'dados/2024/results.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

--- 2025: 172 colunas
-- entrada_2025 guarda o CSV inteiro. Agora entram só os 90%,
-- os 10% finais entram no módulo [05], para os triggers dispararem.
CREATE TABLE original.survey_2025 (
    "ResponseId" text PRIMARY KEY, "MainBranch" text, "Age" text, "EdLevel" text,
    "Employment" text, "EmploymentAddl" text, "WorkExp" text, "LearnCodeChoose" text,
    "LearnCode" text, "LearnCodeAI" text, "AILearnHow" text, "YearsCode" text, "DevType" text,
    "OrgSize" text, "ICorPM" text, "RemoteWork" text, "PurchaseInfluence" text,
    "TechEndorseIntro" text, "TechEndorse_1" text, "TechEndorse_2" text, "TechEndorse_3" text,
    "TechEndorse_4" text, "TechEndorse_5" text, "TechEndorse_6" text, "TechEndorse_7" text,
    "TechEndorse_8" text, "TechEndorse_9" text, "TechEndorse_13" text, "TechEndorse_13_TEXT" text,
    "TechOppose_1" text, "TechOppose_2" text, "TechOppose_3" text, "TechOppose_5" text,
    "TechOppose_7" text, "TechOppose_9" text, "TechOppose_11" text, "TechOppose_13" text,
    "TechOppose_16" text, "TechOppose_15" text, "TechOppose_15_TEXT" text, "Industry" text,
    "JobSatPoints_1" text, "JobSatPoints_2" text, "JobSatPoints_3" text, "JobSatPoints_4" text,
    "JobSatPoints_5" text, "JobSatPoints_6" text, "JobSatPoints_7" text, "JobSatPoints_8" text,
    "JobSatPoints_9" text, "JobSatPoints_10" text, "JobSatPoints_11" text, "JobSatPoints_13" text,
    "JobSatPoints_14" text, "JobSatPoints_15" text, "JobSatPoints_16" text,
    "JobSatPoints_15_TEXT" text, "AIThreat" text, "NewRole" text, "ToolCountWork" text,
    "ToolCountPersonal" text, "Country" text, "Currency" text, "CompTotal" text,
    "LanguageChoice" text, "LanguageHaveWorkedWith" text, "LanguageWantToWorkWith" text,
    "LanguageAdmired" text, "LanguagesHaveEntry" text, "LanguagesWantEntry" text,
    "DatabaseChoice" text, "DatabaseHaveWorkedWith" text, "DatabaseWantToWorkWith" text,
    "DatabaseAdmired" text, "DatabaseHaveEntry" text, "DatabaseWantEntry" text,
    "PlatformChoice" text, "PlatformHaveWorkedWith" text, "PlatformWantToWorkWith" text,
    "PlatformAdmired" text, "PlatformHaveEntry" text, "PlatformWantEntry" text,
    "WebframeChoice" text, "WebframeHaveWorkedWith" text, "WebframeWantToWorkWith" text,
    "WebframeAdmired" text, "WebframeHaveEntry" text, "WebframeWantEntry" text,
    "DevEnvsChoice" text, "DevEnvsHaveWorkedWith" text, "DevEnvsWantToWorkWith" text,
    "DevEnvsAdmired" text, "DevEnvHaveEntry" text, "DevEnvWantEntry" text,
    "SOTagsHaveWorkedWith" text, "SOTagsWantToWorkWith" text, "SOTagsAdmired" text,
    "SOTagsHaveEntry" text, "SOTagsWant Entry" text, "OpSysPersonal use" text,
    "OpSysProfessional use" text, "OfficeStackAsyncHaveWorkedWith" text,
    "OfficeStackAsyncWantToWorkWith" text, "OfficeStackAsyncAdmired" text,
    "OfficeStackHaveEntry" text, "OfficeStackWantEntry" text, "CommPlatformHaveWorkedWith" text,
    "CommPlatformWantToWorkWith" text, "CommPlatformAdmired" text, "CommPlatformHaveEntr" text,
    "CommPlatformWantEntr" text, "AIModelsChoice" text, "AIModelsHaveWorkedWith" text,
    "AIModelsWantToWorkWith" text, "AIModelsAdmired" text, "AIModelsHaveEntry" text,
    "AIModelsWantEntry" text, "SOAccount" text, "SOVisitFreq" text, "SODuration" text,
    "SOPartFreq" text, "SO_Dev_Content" text, "SO_Actions_1" text, "SO_Actions_16" text,
    "SO_Actions_3" text, "SO_Actions_4" text, "SO_Actions_5" text, "SO_Actions_6" text,
    "SO_Actions_9" text, "SO_Actions_7" text, "SO_Actions_10" text, "SO_Actions_15" text,
    "SO_Actions_15_TEXT" text, "SOComm" text, "SOFriction" text, "AISelect" text, "AISent" text,
    "AIAcc" text, "AIComplex" text, "AIToolCurrently partially AI" text,
    "AIToolDon't plan to use AI for this task" text, "AIToolPlan to partially use AI" text,
    "AIToolPlan to mostly use AI" text, "AIToolCurrently mostly AI" text, "AIFrustration" text,
    "AIExplain" text, "AIAgents" text, "AIAgentChange" text, "AIAgent_Uses" text,
    "AgentUsesGeneral" text, "AIAgentImpactSomewhat agree" text, "AIAgentImpactNeutral" text,
    "AIAgentImpactSomewhat disagree" text, "AIAgentImpactStrongly agree" text,
    "AIAgentImpactStrongly disagree" text, "AIAgentChallengesNeutral" text,
    "AIAgentChallengesSomewhat disagree" text, "AIAgentChallengesStrongly agree" text,
    "AIAgentChallengesSomewhat agree" text, "AIAgentChallengesStrongly disagree" text,
    "AIAgentKnowledge" text, "AIAgentKnowWrite" text, "AIAgentOrchestration" text,
    "AIAgentOrchWrite" text, "AIAgentObserveSecure" text, "AIAgentObsWrite" text,
    "AIAgentExternal" text, "AIAgentExtWrite" text, "AIHuman" text, "AIOpen" text,
    "ConvertedCompYearly" text, "JobSat" text
);
CREATE TEMP TABLE entrada_2025 (LIKE original.survey_2025) ON COMMIT DROP;
\echo 'Lendo dados/2025/results.csv'
\copy entrada_2025 FROM 'dados/2025/results.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

--- Corte de 90%
-- Por registro (campo de texto pode ter quebra de linha), na ordem do arquivo.
CREATE TABLE original.carga (
    ano           integer PRIMARY KEY CHECK (ano IN (2023, 2024, 2025)),
    total_arquivo bigint  NOT NULL CHECK (total_arquivo > 0),
    corte_90      bigint  NOT NULL,
    CHECK (corte_90 = floor(total_arquivo * 0.9))
);
INSERT INTO original.carga SELECT 2023, count(*), floor(count(*) * 0.9)::bigint FROM entrada_2023;
INSERT INTO original.carga SELECT 2024, count(*), floor(count(*) * 0.9)::bigint FROM entrada_2024;
INSERT INTO original.carga SELECT 2025, count(*), floor(count(*) * 0.9)::bigint FROM entrada_2025;

\echo 'Carregando os primeiros 90% nas tabelas originais'
INSERT INTO original.survey_2023
SELECT * FROM entrada_2023 ORDER BY ctid
LIMIT (SELECT corte_90 FROM original.carga WHERE ano = 2023);

INSERT INTO original.survey_2024
SELECT * FROM entrada_2024 ORDER BY ctid
LIMIT (SELECT corte_90 FROM original.carga WHERE ano = 2024);

INSERT INTO original.survey_2025
SELECT * FROM entrada_2025 ORDER BY ctid
LIMIT (SELECT corte_90 FROM original.carga WHERE ano = 2025);

-- ===============================================================================================================================
-- 02-integracao.sql
-- ==================================================================
--         [02] Criação de Tabelas com integração de algumas
--                   colunas das Tabelas Originais
-- ==================================================================
-- Item 2: esquema integrado e normalizado. Uma tabela de respostas para os 3 anos,
-- mais tabelas de domínio (sem texto repetido) e tabelas de ligação (1FN) para os
-- campos com vários valores separados por ';' (área de atuação e linguagens).
--
--   ano ─1──N─ resposta ─N──1─ modalidade_trabalho
--                 ├─1──N─ resposta_area ─N──1─ areas
--                 └─1──N─ resposta_linguagem ─N──1─ linguagem
--
-- A chave de resposta é (ano, response_id): o response_id recomeça em 1 a cada ano.
-- Tudo no schema integrado.

-- ---------------------------------------------------------------------
-- Tabelas de domínio
-- ---------------------------------------------------------------------
CREATE TABLE integrado.ano (
    ano smallint PRIMARY KEY
);
INSERT INTO integrado.ano (ano) VALUES (2023), (2024), (2025);

CREATE TABLE integrado.modalidade_trabalho (
    id   integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome text NOT NULL UNIQUE
);
INSERT INTO integrado.modalidade_trabalho (nome) VALUES ('remoto'), ('hibrido'), ('presencial');

CREATE TABLE integrado.areas (
    id   integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome text NOT NULL UNIQUE
);

CREATE TABLE integrado.linguagem (
    id   integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome text NOT NULL UNIQUE
);

-- ---------------------------------------------------------------------
-- Respostas
-- ---------------------------------------------------------------------
CREATE TABLE integrado.resposta (
    ano           smallint NOT NULL REFERENCES integrado.ano (ano),
    response_id   integer  NOT NULL,
    modalidade_id integer REFERENCES integrado.modalidade_trabalho (id),
    PRIMARY KEY (ano, response_id)
);

-- ---------------------------------------------------------------------
-- Tabelas de ligação
-- ---------------------------------------------------------------------
CREATE TABLE integrado.resposta_area (
    ano         smallint NOT NULL,
    response_id integer  NOT NULL,
    area_id     integer  NOT NULL REFERENCES integrado.areas (id),
    PRIMARY KEY (ano, response_id, area_id),
    FOREIGN KEY (ano, response_id) REFERENCES integrado.resposta (ano, response_id) ON DELETE CASCADE
);

CREATE TABLE integrado.resposta_linguagem (
    ano          smallint NOT NULL,
    response_id  integer  NOT NULL,
    linguagem_id integer  NOT NULL REFERENCES integrado.linguagem (id),
    PRIMARY KEY (ano, response_id, linguagem_id),
    FOREIGN KEY (ano, response_id) REFERENCES integrado.resposta (ano, response_id) ON DELETE CASCADE
);
-- ===============================================================================================================================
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
-- 04-triggers.sql
-- ==================================================================
--                           [04] Triggers
-- ==================================================================
-- Um trigger por tabela original. A cada INSERT, UPDATE ou DELETE ele chama a função abaixo,
-- que reaproveita integrado.integrar_resposta (módulo [03]).
-- Os triggers só são criados depois da carga dos 90%, então só disparam nos 10% finais.

-- ==================================================================
--                        8. trg_sincronizar
-- ==================================================================
-- descrição: função dos triggers das tabelas originais. Mantém a integrada em dia
--            quando uma linha é inserida, alterada ou apagada.
-- entrada: TG_ARGV[0] é o ano da tabela (2023, 2024 ou 2025); NEW e OLD são a linha.
CREATE OR REPLACE FUNCTION integrado.trg_sincronizar()
RETURNS trigger
AS $$
DECLARE
    v_ano integer := TG_ARGV[0]::integer;
BEGIN
    IF TG_OP IN ('UPDATE', 'DELETE') THEN
        DELETE FROM integrado.resposta
        WHERE ano = v_ano
          AND response_id = OLD."ResponseId"::integer;
    END IF;

    IF TG_OP IN ('INSERT', 'UPDATE') THEN
        PERFORM integrado.integrar_resposta(
            v_ano,
            NEW."ResponseId",
            NEW."RemoteWork",
            NEW."DevType",
            NEW."LanguageHaveWorkedWith");
    END IF;

    RETURN NULL;
END;
$$
LANGUAGE plpgsql;

CREATE TRIGGER sincronizar_2023
AFTER INSERT OR UPDATE OR DELETE ON original.survey_2023
FOR EACH ROW EXECUTE FUNCTION integrado.trg_sincronizar(2023);

CREATE TRIGGER sincronizar_2024
AFTER INSERT OR UPDATE OR DELETE ON original.survey_2024
FOR EACH ROW EXECUTE FUNCTION integrado.trg_sincronizar(2024);

CREATE TRIGGER sincronizar_2025
AFTER INSERT OR UPDATE OR DELETE ON original.survey_2025
FOR EACH ROW EXECUTE FUNCTION integrado.trg_sincronizar(2025);
-- ===============================================================================================================================
-- 05-carga_10ct.sql
-- ==================================================================
--                    [05] Carga dos 10% Restantes
-- ==================================================================
\echo 'Carregando os 10% finais: os triggers integram cada linha'
INSERT INTO original.survey_2023
SELECT * FROM entrada_2023 ORDER BY ctid
OFFSET (SELECT corte_90 FROM original.carga WHERE ano = 2023);

INSERT INTO original.survey_2024
SELECT * FROM entrada_2024 ORDER BY ctid
OFFSET (SELECT corte_90 FROM original.carga WHERE ano = 2024);

INSERT INTO original.survey_2025
SELECT * FROM entrada_2025 ORDER BY ctid
OFFSET (SELECT corte_90 FROM original.carga WHERE ano = 2025);

\echo 'Conferindo as contagens depois dos 10% finais (100% do arquivo)'
WITH originais AS (
    SELECT 2023 AS ano, count(*) AS n FROM original.survey_2023
    UNION ALL SELECT 2024, count(*) FROM original.survey_2024
    UNION ALL SELECT 2025, count(*) FROM original.survey_2025
), integradas AS (
    SELECT ano, count(*) AS n FROM integrado.resposta GROUP BY ano
)
SELECT c.ano,
       c.total_arquivo AS esperado,
       o.n AS originais,
       coalesce(i.n, 0) AS integradas,
       (c.total_arquivo = o.n AND c.total_arquivo = coalesce(i.n, 0)) AS confere
FROM original.carga c
JOIN originais o USING (ano)
LEFT JOIN integradas i USING (ano)
ORDER BY c.ano;

\echo 'Amostra dos 10% finais: o que veio do CSV e como ficou integrado (5 por ano)'
WITH amostra AS (
    (SELECT 2023 AS ano, "ResponseId" AS id, "RemoteWork" AS remoto, "DevType" AS dev,
            "LanguageHaveWorkedWith" AS lang
     FROM entrada_2023 ORDER BY ctid
     OFFSET (SELECT corte_90 FROM original.carga WHERE ano = 2023) LIMIT 5)
    UNION ALL
    (SELECT 2024 AS ano, "ResponseId" AS id, "RemoteWork" AS remoto, "DevType" AS dev,
            "LanguageHaveWorkedWith" AS lang
     FROM entrada_2024 ORDER BY ctid
     OFFSET (SELECT corte_90 FROM original.carga WHERE ano = 2024) LIMIT 5)
    UNION ALL
    (SELECT 2025 AS ano, "ResponseId" AS id, "RemoteWork" AS remoto, "DevType" AS dev,
            "LanguageHaveWorkedWith" AS lang
     FROM entrada_2025 ORDER BY ctid
     OFFSET (SELECT corte_90 FROM original.carga WHERE ano = 2025) LIMIT 5)
)
SELECT a.ano, a.id,
       a.remoto, m.nome AS modalidade,
       a.dev,
       (SELECT string_agg(ar.nome, '; ' ORDER BY ar.nome)
          FROM integrado.resposta_area ra
          JOIN integrado.areas ar ON ar.id = ra.area_id
         WHERE ra.ano = r.ano AND ra.response_id = r.response_id) AS areas,
       a.lang,
       (SELECT string_agg(l.nome, '; ' ORDER BY l.nome)
          FROM integrado.resposta_linguagem rl
          JOIN integrado.linguagem l ON l.id = rl.linguagem_id
         WHERE rl.ano = r.ano AND rl.response_id = r.response_id) AS linguagens
FROM amostra a
JOIN integrado.resposta r ON r.ano = a.ano AND r.response_id = a.id::integer
LEFT JOIN integrado.modalidade_trabalho m ON m.id = r.modalidade_id
ORDER BY a.ano, a.id::integer;

--- Triggers de UPDATE e DELETE
\echo 'Teste dos triggers de UPDATE e DELETE (desfeito ao final)'
SAVEPOINT teste_triggers;

UPDATE original.survey_2025
SET "RemoteWork" = 'Remote', "DevType" = 'Student', "LanguageHaveWorkedWith" = 'Python'
WHERE "ResponseId" = '1';

SELECT 'depois do UPDATE' AS momento, m.nome AS modalidade,
       (SELECT string_agg(ar.nome, '; ') FROM integrado.resposta_area ra
          JOIN integrado.areas ar ON ar.id = ra.area_id
         WHERE ra.ano = r.ano AND ra.response_id = r.response_id) AS areas,
       (SELECT string_agg(l.nome, '; ') FROM integrado.resposta_linguagem rl
          JOIN integrado.linguagem l ON l.id = rl.linguagem_id
         WHERE rl.ano = r.ano AND rl.response_id = r.response_id) AS linguagens
FROM integrado.resposta r
LEFT JOIN integrado.modalidade_trabalho m ON m.id = r.modalidade_id
WHERE r.ano = 2025 AND r.response_id = 1;

DELETE FROM original.survey_2025 WHERE "ResponseId" = '1';

SELECT 'depois do DELETE' AS momento, count(*) AS linhas_na_integrada
FROM integrado.resposta WHERE ano = 2025 AND response_id = 1;

ROLLBACK TO SAVEPOINT teste_triggers;
-- ===============================================================================================================================
-- 06-consultas.sql
-- ==================================================================
--                           [06] Consultas
-- ==================================================================

--- Consulta 1: % de trabalho remoto por área e ano
\echo 'Consulta 1: percentual de trabalho remoto por área de atuação e ano'
SELECT r.ano,
       a.nome AS area,
       count(*) AS respondentes,
       count(*) FILTER (WHERE m.nome = 'remoto') AS remoto,
       round(100.0 * count(*) FILTER (WHERE m.nome = 'remoto') / count(*), 1) AS pct_remoto
FROM integrado.resposta r
JOIN integrado.modalidade_trabalho m ON m.id = r.modalidade_id
JOIN integrado.resposta_area ra ON ra.ano = r.ano AND ra.response_id = r.response_id
JOIN integrado.areas a ON a.id = ra.area_id
WHERE a.nome <> 'Outros'
GROUP BY r.ano, a.nome
HAVING count(*) >= 100
ORDER BY r.ano, pct_remoto DESC, a.nome;

--- Consulta 2: top 5 linguagens por modalidade de trabalho e ano
\echo 'Consulta 2: as 5 linguagens mais usadas por modalidade de trabalho e ano'
WITH totais AS (
    SELECT r.ano, r.modalidade_id, count(*) AS pessoas
    FROM integrado.resposta r
    WHERE r.modalidade_id IS NOT NULL
      AND EXISTS (SELECT 1 FROM integrado.resposta_linguagem rl
                  WHERE rl.ano = r.ano AND rl.response_id = r.response_id)
    GROUP BY r.ano, r.modalidade_id
), contagem AS (
    SELECT r.ano,
           m.nome AS modalidade,
           l.nome AS linguagem,
           count(*) AS usuarios,
           t.pessoas,
           row_number() OVER (PARTITION BY r.ano, m.id ORDER BY count(*) DESC, l.nome) AS posicao
    FROM integrado.resposta r
    JOIN integrado.modalidade_trabalho m ON m.id = r.modalidade_id
    JOIN integrado.resposta_linguagem rl ON rl.ano = r.ano AND rl.response_id = r.response_id
    JOIN integrado.linguagem l ON l.id = rl.linguagem_id
    JOIN totais t ON t.ano = r.ano AND t.modalidade_id = r.modalidade_id
    GROUP BY r.ano, m.id, m.nome, l.nome, t.pessoas
)
SELECT ano, modalidade, posicao, linguagem, usuarios,
       round(100.0 * usuarios / pessoas, 1) AS pct_das_pessoas
FROM contagem
WHERE posicao <= 5
ORDER BY ano, modalidade, posicao;

COMMIT;
\echo 'SUCESSO: script concluído.'
