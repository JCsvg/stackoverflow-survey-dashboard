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
