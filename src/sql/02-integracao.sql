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
