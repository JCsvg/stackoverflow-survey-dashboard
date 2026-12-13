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
