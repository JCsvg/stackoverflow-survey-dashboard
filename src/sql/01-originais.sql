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
