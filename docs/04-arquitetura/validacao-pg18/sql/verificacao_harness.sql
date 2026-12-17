-- MM-MOD-008 / PT-02 — ETAPA 6: verificação do próprio mecanismo de teste.
-- As funções abaixo são cópia literal das usadas em MM-MOD-008_testes_validacao.sql.
-- S01: um comando VÁLIDO passado como 'deve falhar' precisa ser marcado como falha.
-- S02: um erro com SQLSTATE diferente do esperado precisa ser marcado como falha.
-- Resultado esperado: "S01=false;ACEITO" e "S02=false;23514". Transação desfeita (ROLLBACK).
BEGIN;

CREATE TEMP TABLE test_log (
    seq       SERIAL,
    test_id   TEXT,
    kind      TEXT,
    rule      TEXT,
    expected  TEXT,
    obtained  TEXT,
    passed    BOOLEAN
) ON COMMIT DROP;

-- Executa um comando que deve FALHAR com o SQLSTATE informado.
CREATE FUNCTION pg_temp.expect_error(p_id TEXT, p_rule TEXT, p_sql TEXT, p_state TEXT)
RETURNS VOID LANGUAGE plpgsql AS $$
DECLARE v_state TEXT;
BEGIN
    BEGIN
        EXECUTE p_sql;
        v_state := 'ACEITO';
        RAISE EXCEPTION USING ERRCODE = 'P0001', MESSAGE = '__accepted__';
    EXCEPTION WHEN OTHERS THEN
        IF SQLERRM <> '__accepted__' THEN v_state := SQLSTATE; END IF;
    END;
    INSERT INTO test_log (test_id, kind, rule, expected, obtained, passed)
    VALUES (p_id, 'negativo', p_rule, p_state, v_state, v_state = p_state);
END $$;

-- Executa um comando que deve ser ACEITO.
CREATE FUNCTION pg_temp.expect_ok(p_id TEXT, p_rule TEXT, p_sql TEXT)
RETURNS VOID LANGUAGE plpgsql AS $$
DECLARE v_state TEXT := 'OK';
BEGIN
    BEGIN
        EXECUTE p_sql;
    EXCEPTION WHEN OTHERS THEN
        v_state := SQLSTATE || ' ' || SQLERRM;
    END;
    INSERT INTO test_log (test_id, kind, rule, expected, obtained, passed)
    VALUES (p_id, 'positivo', p_rule, 'OK', v_state, v_state = 'OK');
END $$;

SELECT pg_temp.expect_error('S01','comando válido deveria FALHAR no harness',
 $q$INSERT INTO challenge VALUES (gen_random_uuid(),'ARCHIVED')$q$, '23514');
SELECT pg_temp.expect_error('S02','erro diferente do esperado',
 $q$INSERT INTO challenge VALUES (gen_random_uuid(),'X')$q$, '23505');
SELECT test_id || '=' || passed::text || ';' || obtained FROM test_log ORDER BY seq;
ROLLBACK;
