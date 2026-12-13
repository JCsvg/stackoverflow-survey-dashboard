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
