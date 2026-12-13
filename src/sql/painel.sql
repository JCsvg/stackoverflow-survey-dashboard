-- A linha sem área conta cada resposta uma vez, mesmo com várias ocupações.
WITH recortes AS (
    SELECT r.ano, r.response_id, COALESCE(m.nome, 'Não informado') modalidade, a.nome area
    FROM integrado.resposta r
    LEFT JOIN integrado.modalidade_trabalho m ON m.id = r.modalidade_id
    JOIN integrado.resposta_area ra USING (ano, response_id)
    JOIN integrado.areas a ON a.id = ra.area_id
    UNION ALL
    SELECT r.ano, r.response_id, COALESCE(m.nome, 'Não informado'), 'Todas'
    FROM integrado.resposta r
    LEFT JOIN integrado.modalidade_trabalho m ON m.id = r.modalidade_id
), contagens AS (
    SELECT ano, area, modalidade, l.nome linguagem,
           CASE WHEN grouping(l.nome) = 1 THEN count(DISTINCT response_id)
                ELSE count(*) END quantidade
    FROM recortes
    LEFT JOIN integrado.resposta_linguagem rl USING (ano, response_id)
    LEFT JOIN integrado.linguagem l ON l.id = rl.linguagem_id
    GROUP BY ano, area, modalidade, ROLLUP(l.nome)
    HAVING grouping(l.nome) = 1 OR l.nome IS NOT NULL
), grupos AS (
    SELECT ano, area, modalidade, max(quantidade) FILTER (WHERE linguagem IS NULL) respostas,
           COALESCE(json_object_agg(linguagem, quantidade ORDER BY linguagem)
                    FILTER (WHERE linguagem IS NOT NULL), '{}'::json) linguagens
    FROM contagens GROUP BY ano, area, modalidade
)
SELECT json_agg(grupos ORDER BY ano, area, modalidade) FROM grupos;
