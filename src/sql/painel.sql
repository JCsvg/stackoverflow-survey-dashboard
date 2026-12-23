-- Base do painel: uma linha por resposta, montada a partir do esquema integrado (área,
-- modalidade e linguagem já padronizados) e das colunas originais de país, anos programando,
-- salário e bancos de dados. As consultas exibidas no site rodam sobre painel.resposta.
BEGIN;
DROP SCHEMA IF EXISTS painel CASCADE;
CREATE SCHEMA painel;

CREATE TABLE painel.resposta AS
WITH o AS (
    SELECT 2023 AS ano, "ResponseId"::int AS response_id, "Country" AS pais, "YearsCode" AS anos,
           "ConvertedCompYearly" AS salario, "DatabaseHaveWorkedWith" AS bancos FROM original.survey_2023
    UNION ALL
    SELECT 2024, "ResponseId"::int, "Country", "YearsCode", "ConvertedCompYearly", "DatabaseHaveWorkedWith" FROM original.survey_2024
    UNION ALL
    SELECT 2025, "ResponseId"::int, "Country", "YearsCode", "ConvertedCompYearly", "DatabaseHaveWorkedWith" FROM original.survey_2025
), a AS (
    SELECT ra.ano, ra.response_id, array_agg(x.nome ORDER BY x.nome) AS areas
    FROM integrado.resposta_area ra JOIN integrado.areas x ON x.id = ra.area_id
    GROUP BY ra.ano, ra.response_id
), l AS (
    SELECT rl.ano, rl.response_id, array_agg(x.nome ORDER BY x.nome) AS linguagens
    FROM integrado.resposta_linguagem rl JOIN integrado.linguagem x ON x.id = rl.linguagem_id
    GROUP BY rl.ano, rl.response_id
)
SELECT r.ano::int AS ano,
       r.response_id,
       coalesce(m.nome, 'Não informado') AS modalidade,
       -- o mesmo país muda de nome entre os questionários
       CASE integrado.limpar(o.pais)
            WHEN 'South Korea' THEN 'Republic of Korea'
            WHEN 'North Korea' THEN 'Democratic People''s Republic of Korea'
            WHEN 'Moldova' THEN 'Republic of Moldova'
            WHEN 'The former Yugoslav Republic of Macedonia' THEN 'Republic of North Macedonia'
            ELSE coalesce(integrado.limpar(o.pais), 'Não informado')
       END AS pais,
       CASE integrado.limpar(o.anos)
            WHEN 'Less than 1 year' THEN 0
            WHEN 'More than 50 years' THEN 51
            ELSE integrado.limpar(o.anos)::int
       END AS experiencia,
       round(integrado.limpar(o.salario)::numeric)::bigint AS salario_usd,
       coalesce(a.areas, '{}') AS areas,
       coalesce(l.linguagens, '{}') AS linguagens,
       coalesce(string_to_array(integrado.limpar(o.bancos), ';'), '{}') AS bancos
FROM integrado.resposta r
JOIN o ON o.ano = r.ano AND o.response_id = r.response_id
LEFT JOIN integrado.modalidade_trabalho m ON m.id = r.modalidade_id
LEFT JOIN a ON a.ano = r.ano AND a.response_id = r.response_id
LEFT JOIN l ON l.ano = r.ano AND l.response_id = r.response_id;

ALTER TABLE painel.resposta ADD PRIMARY KEY (ano, response_id);
COMMIT;
