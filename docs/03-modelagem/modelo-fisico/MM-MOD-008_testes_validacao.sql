-- =============================================================================
-- MM-MOD-008 — Testes de validação do DDL (positivos e negativos)
-- Executar SOMENTE em um banco de testes descartável, APÓS
-- MM-MOD-008_Modelo_Fisico.sql:
--   psql -v ON_ERROR_STOP=1 -d <banco_de_testes> -f MM-MOD-008_testes_validacao.sql
--
-- Cada teste negativo executa um comando que DEVE ser rejeitado e confere o
-- SQLSTATE esperado. Se o banco aceitar o comando ou rejeitar por outro
-- motivo, o teste é registrado como FALHOU. Ao final, o script levanta erro
-- se houver qualquer falha. Tudo roda dentro de uma transação desfeita
-- (ROLLBACK): nenhum dado de teste permanece no banco.
--
-- SQLSTATE: 23514 check_violation | 23505 unique_violation
--           23503 foreign_key_violation | 23502 not_null_violation
--           22P02 invalid_text_representation | 22001 string_data_right_truncation
-- =============================================================================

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

-- -----------------------------------------------------------------------------
-- Dados válidos de base (UUIDs fixos apenas para legibilidade do teste)
-- L = aprendiz, A = administrador, C = desafio, V1/V2 = versões, I = problema,
-- T = tentativa, O1/O2 = observações, F = feedback
-- -----------------------------------------------------------------------------
SELECT pg_temp.expect_ok('P01', 'Aprendiz com display_name (DLR-02)',
 $q$INSERT INTO account VALUES ('00000000-0000-4000-8000-00000000000a','learner@mm.dev','$2a$10$hash','LEARNER','Igor')$q$);
SELECT pg_temp.expect_ok('P02', 'Administrador sem display_name (DLR-02)',
 $q$INSERT INTO account VALUES ('00000000-0000-4000-8000-00000000000b','admin@mm.dev','$2a$10$hash','ADMINISTRATOR',NULL)$q$);
SELECT pg_temp.expect_ok('P03', 'Desafio UNPUBLISHED',
 $q$INSERT INTO challenge VALUES ('00000000-0000-4000-8000-0000000000c1','UNPUBLISHED')$q$);
SELECT pg_temp.expect_ok('P04', 'Versão DRAFT com colunas opcionais nulas (RI-05 na aplicação)',
 $q$INSERT INTO challenge_version (id, challenge_id, version_number, status)
    VALUES ('00000000-0000-4000-8000-0000000000d1','00000000-0000-4000-8000-0000000000c1',1,'DRAFT')$q$);
SELECT pg_temp.expect_ok('P05', 'Publicação da versão 1 (DRAFT -> CURRENT; challenge -> PUBLISHED)',
 $q$UPDATE challenge_version SET status='CURRENT', title='Valida CPF', difficulty='BEGINNER',
        category='DATA_VALIDATION' WHERE id='00000000-0000-4000-8000-0000000000d1';
    UPDATE challenge SET status='PUBLISHED' WHERE id='00000000-0000-4000-8000-0000000000c1'$q$);
SELECT pg_temp.expect_ok('P06', 'Problema esperado e critério',
 $q$INSERT INTO expected_issue (id, challenge_version_id) VALUES
      ('00000000-0000-4000-8000-0000000000e1','00000000-0000-4000-8000-0000000000d1');
    INSERT INTO evaluation_criterion VALUES
      ('00000000-0000-4000-8000-0000000000f1','00000000-0000-4000-8000-0000000000e1','regra')$q$);
SELECT pg_temp.expect_ok('P07', 'Tentativa de aprendiz (FK composta + CHECK LEARNER)',
 $q$INSERT INTO attempt VALUES ('00000000-0000-4000-8000-000000000071','00000000-0000-4000-8000-00000000000a',
    'LEARNER','00000000-0000-4000-8000-0000000000d1', now())$q$);
SELECT pg_temp.expect_ok('P08', 'Observações com conteúdo duplicado são aceitas (RQ-33)',
 $q$INSERT INTO observation VALUES
   ('00000000-0000-4000-8000-000000000091','00000000-0000-4000-8000-000000000071','linha 10','desc','just'),
   ('00000000-0000-4000-8000-000000000092','00000000-0000-4000-8000-000000000071','linha 10','desc','just')$q$);
SELECT pg_temp.expect_ok('P09', 'Feedback, resultado reconhecido (BOOLEAN) e fundamentação',
 $q$INSERT INTO feedback VALUES ('00000000-0000-4000-8000-0000000000b1','00000000-0000-4000-8000-000000000071', now());
    INSERT INTO issue_result VALUES ('00000000-0000-4000-8000-0000000000b1','00000000-0000-4000-8000-0000000000e1', TRUE);
    INSERT INTO justification VALUES ('00000000-0000-4000-8000-0000000000b1','00000000-0000-4000-8000-0000000000e1','00000000-0000-4000-8000-000000000091'),
                                     ('00000000-0000-4000-8000-0000000000b1','00000000-0000-4000-8000-0000000000e1','00000000-0000-4000-8000-000000000092')$q$);
SELECT pg_temp.expect_ok('P10', 'Recuperação de senha e solicitação de exclusão de aprendiz',
 $q$INSERT INTO password_recovery_request VALUES ('00000000-0000-4000-8000-000000000081','00000000-0000-4000-8000-00000000000b', now(), NULL);
    INSERT INTO account_deletion_request VALUES ('00000000-0000-4000-8000-000000000082','00000000-0000-4000-8000-00000000000a','LEARNER', now())$q$);
SELECT pg_temp.expect_ok('P11', 'Nova versão: DRAFT -> anterior SUPERSEDED -> nova CURRENT (ordem exigida pelo índice parcial)',
 $q$INSERT INTO challenge_version (id, challenge_id, version_number, status)
      VALUES ('00000000-0000-4000-8000-0000000000d2','00000000-0000-4000-8000-0000000000c1',2,'DRAFT');
    UPDATE challenge_version SET status='SUPERSEDED' WHERE id='00000000-0000-4000-8000-0000000000d1';
    UPDATE challenge_version SET status='CURRENT'    WHERE id='00000000-0000-4000-8000-0000000000d2'$q$);

-- -----------------------------------------------------------------------------
-- Testes negativos
-- -----------------------------------------------------------------------------
-- account
SELECT pg_temp.expect_error('N01','ck_account_account_type: valor fora do domínio',
 $q$INSERT INTO account VALUES (gen_random_uuid(),'x1@mm.dev','h','APRENDIZ','X')$q$, '23514');
SELECT pg_temp.expect_error('N02','ck_account_display_name_by_type: LEARNER sem display_name',
 $q$INSERT INTO account VALUES (gen_random_uuid(),'x2@mm.dev','h','LEARNER',NULL)$q$, '23514');
SELECT pg_temp.expect_error('N03','ck_account_display_name_by_type: ADMINISTRATOR com display_name',
 $q$INSERT INTO account VALUES (gen_random_uuid(),'x3@mm.dev','h','ADMINISTRATOR','Adm')$q$, '23514');
SELECT pg_temp.expect_error('N04','uq_account_email: e-mail repetido',
 $q$INSERT INTO account VALUES (gen_random_uuid(),'learner@mm.dev','h','LEARNER','Outro')$q$, '23505');
SELECT pg_temp.expect_error('N05','NOT NULL: email nulo',
 $q$INSERT INTO account VALUES (gen_random_uuid(),NULL,'h','LEARNER','X')$q$, '23502');
SELECT pg_temp.expect_error('N06','DF-04: sem DEFAULT para id (aplicação deve gerar o UUID)',
 $q$INSERT INTO account (email,password_hash,account_type,display_name) VALUES ('x6@mm.dev','h','LEARNER','X')$q$, '23502');
SELECT pg_temp.expect_error('N07','UUID: texto inválido',
 $q$INSERT INTO account VALUES ('nao-e-uuid','x7@mm.dev','h','LEARNER','X')$q$, '22P02');
SELECT pg_temp.expect_error('N08','VARCHAR(254): e-mail acima do limite',
 $q$INSERT INTO account VALUES (gen_random_uuid(), repeat('a',250)||'@mm.dev','h','LEARNER','X')$q$, '22001');

-- referências exclusivas a aprendizes (DLR-02)
SELECT pg_temp.expect_error('N09','ck_attempt_account_type_learner: par (admin, ADMINISTRATOR) EXISTE em account, mas é recusado pelo CHECK',
 $q$INSERT INTO attempt VALUES (gen_random_uuid(),'00000000-0000-4000-8000-00000000000b','ADMINISTRATOR','00000000-0000-4000-8000-0000000000d2', now())$q$, '23514');
SELECT pg_temp.expect_error('N10','fk_attempt_account: id de administrador com account_type LEARNER',
 $q$INSERT INTO attempt VALUES (gen_random_uuid(),'00000000-0000-4000-8000-00000000000b','LEARNER','00000000-0000-4000-8000-0000000000d2', now())$q$, '23503');
SELECT pg_temp.expect_error('N11','ck_account_deletion_request_account_type_learner: administrador',
 $q$INSERT INTO account_deletion_request VALUES (gen_random_uuid(),'00000000-0000-4000-8000-00000000000b','ADMINISTRATOR', now())$q$, '23514');
SELECT pg_temp.expect_error('N12','fk_account_deletion_request_account: id de administrador com LEARNER',
 $q$INSERT INTO account_deletion_request VALUES (gen_random_uuid(),'00000000-0000-4000-8000-00000000000b','LEARNER', now())$q$, '23503');
SELECT pg_temp.expect_error('N13','DLR-07 (efeito): mudar o tipo de conta já referenciada é bloqueado pela FK composta',
 $q$UPDATE account SET account_type='ADMINISTRATOR', display_name=NULL WHERE id='00000000-0000-4000-8000-00000000000a'$q$, '23503');

-- challenge / challenge_version
SELECT pg_temp.expect_error('N14','ck_challenge_status: valor em português',
 $q$INSERT INTO challenge VALUES (gen_random_uuid(),'PUBLICADO')$q$, '23514');
SELECT pg_temp.expect_error('N15','ck_challenge_version_status: valor fora do domínio',
 $q$INSERT INTO challenge_version (id,challenge_id,version_number,status) VALUES (gen_random_uuid(),'00000000-0000-4000-8000-0000000000c1',9,'PUBLISHED')$q$, '23514');
SELECT pg_temp.expect_error('N16','ck_challenge_version_difficulty: valor fora do domínio',
 $q$INSERT INTO challenge_version (id,challenge_id,version_number,status,difficulty) VALUES (gen_random_uuid(),'00000000-0000-4000-8000-0000000000c1',9,'DRAFT','EASY')$q$, '23514');
SELECT pg_temp.expect_error('N17','ck_challenge_version_category: valor lógico em português',
 $q$INSERT INTO challenge_version (id,challenge_id,version_number,status,category) VALUES (gen_random_uuid(),'00000000-0000-4000-8000-0000000000c1',9,'DRAFT','VALIDACAO_DE_DADOS')$q$, '23514');
SELECT pg_temp.expect_error('N18','uq_challenge_version_challenge_id_version_number: número repetido no desafio',
 $q$INSERT INTO challenge_version (id,challenge_id,version_number,status) VALUES (gen_random_uuid(),'00000000-0000-4000-8000-0000000000c1',1,'DRAFT')$q$, '23505');
SELECT pg_temp.expect_error('N19','ux_challenge_version_one_current_per_challenge: segunda versão CURRENT (RI-04)',
 $q$UPDATE challenge_version SET status='CURRENT' WHERE id='00000000-0000-4000-8000-0000000000d1'$q$, '23505');
SELECT pg_temp.expect_error('N20','fk_challenge_version_challenge: desafio inexistente',
 $q$INSERT INTO challenge_version (id,challenge_id,version_number,status) VALUES (gen_random_uuid(),gen_random_uuid(),1,'DRAFT')$q$, '23503');

-- attempt / feedback / issue_result / justification
SELECT pg_temp.expect_error('N21','fk_attempt_challenge_version: versão inexistente',
 $q$INSERT INTO attempt VALUES (gen_random_uuid(),'00000000-0000-4000-8000-00000000000a','LEARNER',gen_random_uuid(), now())$q$, '23503');
SELECT pg_temp.expect_error('N22','NOT NULL: submitted_at nulo',
 $q$INSERT INTO attempt VALUES (gen_random_uuid(),'00000000-0000-4000-8000-00000000000a','LEARNER','00000000-0000-4000-8000-0000000000d2', NULL)$q$, '23502');
SELECT pg_temp.expect_error('N23','uq_feedback_attempt_id: segundo feedback para a mesma tentativa',
 $q$INSERT INTO feedback VALUES (gen_random_uuid(),'00000000-0000-4000-8000-000000000071', now())$q$, '23505');
SELECT pg_temp.expect_error('N24','pk_issue_result: mesmo problema duas vezes no feedback (RQ-29)',
 $q$INSERT INTO issue_result VALUES ('00000000-0000-4000-8000-0000000000b1','00000000-0000-4000-8000-0000000000e1', FALSE)$q$, '23505');
SELECT pg_temp.expect_error('N25','BOOLEAN: recognized com valor lógico SIM',
 $q$INSERT INTO issue_result VALUES ('00000000-0000-4000-8000-0000000000b1',gen_random_uuid(),'SIM')$q$, '22P02');
SELECT pg_temp.expect_error('N26','NOT NULL: recognized nulo',
 $q$INSERT INTO issue_result VALUES ('00000000-0000-4000-8000-0000000000b1','00000000-0000-4000-8000-0000000000e1', NULL)$q$, '23502');
SELECT pg_temp.expect_error('N27','fk_justification_issue_result: par (feedback, problema) sem resultado',
 $q$INSERT INTO justification VALUES ('00000000-0000-4000-8000-0000000000b1',gen_random_uuid(),'00000000-0000-4000-8000-000000000091')$q$, '23503');
SELECT pg_temp.expect_error('N28','pk_justification: mesma ligação repetida',
 $q$INSERT INTO justification VALUES ('00000000-0000-4000-8000-0000000000b1','00000000-0000-4000-8000-0000000000e1','00000000-0000-4000-8000-000000000091')$q$, '23505');
SELECT pg_temp.expect_error('N29','fk_justification_observation: observação inexistente',
 $q$INSERT INTO justification VALUES ('00000000-0000-4000-8000-0000000000b1','00000000-0000-4000-8000-0000000000e1',gen_random_uuid())$q$, '23503');

-- exclusões (DLR-08 RESTRICT e NO ACTION provisório)
SELECT pg_temp.expect_error('N30','RESTRICT: excluir desafio com versões',
 $q$DELETE FROM challenge WHERE id='00000000-0000-4000-8000-0000000000c1'$q$, '23503');
SELECT pg_temp.expect_error('N31','RESTRICT: excluir versão com problemas/tentativas',
 $q$DELETE FROM challenge_version WHERE id='00000000-0000-4000-8000-0000000000d1'$q$, '23503');
SELECT pg_temp.expect_error('N32','RESTRICT: excluir problema com critério/resultado',
 $q$DELETE FROM expected_issue WHERE id='00000000-0000-4000-8000-0000000000e1'$q$, '23503');
SELECT pg_temp.expect_error('N33','RESTRICT: excluir tentativa com observações/feedback',
 $q$DELETE FROM attempt WHERE id='00000000-0000-4000-8000-000000000071'$q$, '23503');
SELECT pg_temp.expect_error('N34','RESTRICT: excluir observação usada em fundamentação',
 $q$DELETE FROM observation WHERE id='00000000-0000-4000-8000-000000000091'$q$, '23503');
SELECT pg_temp.expect_error('N35','RESTRICT: excluir feedback com resultados',
 $q$DELETE FROM feedback WHERE id='00000000-0000-4000-8000-0000000000b1'$q$, '23503');
SELECT pg_temp.expect_error('N36','RESTRICT: excluir resultado com fundamentação',
 $q$DELETE FROM issue_result WHERE feedback_id='00000000-0000-4000-8000-0000000000b1'$q$, '23503');
SELECT pg_temp.expect_error('N37','NO ACTION provisório (P2/P24): excluir aprendiz com tentativas/solicitações',
 $q$DELETE FROM account WHERE id='00000000-0000-4000-8000-00000000000a'$q$, '23503');
SELECT pg_temp.expect_error('N38','NO ACTION provisório (P24): excluir conta com solicitação de recuperação',
 $q$DELETE FROM account WHERE id='00000000-0000-4000-8000-00000000000b'$q$, '23503');

-- -----------------------------------------------------------------------------
-- Relatório
-- -----------------------------------------------------------------------------
SELECT test_id, kind, rule, expected, obtained,
       CASE WHEN passed THEN 'PASSOU' ELSE 'FALHOU' END AS resultado
FROM test_log ORDER BY seq;

SELECT kind, count(*) AS total, count(*) FILTER (WHERE passed) AS passou,
       count(*) FILTER (WHERE NOT passed) AS falhou
FROM test_log GROUP BY kind ORDER BY kind;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM test_log WHERE NOT passed) THEN
        RAISE EXCEPTION 'Há testes com resultado FALHOU — ver relatório acima.';
    END IF;
    RAISE NOTICE 'Todos os testes passaram.';
END $$;

ROLLBACK;
