-- MM-MOD-008 / PT-02 — ETAPA 5: prova complementar da DLR-02.
-- Mostra que, SEM o CHECK ck_attempt_account_type_learner, a FK composta
-- aceitaria uma tentativa de ADMINISTRADOR. Tudo ocorre dentro de uma
-- transação desfeita (ROLLBACK): nenhum dado nem restrição é alterado.
-- Resultado esperado: a linha "RESULTADO=ACEITA_SEM_CHECK".
BEGIN;
INSERT INTO account VALUES ('00000000-0000-4000-8000-00000000000b','admin@mm.dev','h','ADMINISTRATOR',NULL);
INSERT INTO challenge VALUES ('00000000-0000-4000-8000-0000000000c1','PUBLISHED');
INSERT INTO challenge_version (id, challenge_id, version_number, status)
  VALUES ('00000000-0000-4000-8000-0000000000d1','00000000-0000-4000-8000-0000000000c1',1,'CURRENT');
ALTER TABLE attempt DROP CONSTRAINT ck_attempt_account_type_learner;
INSERT INTO attempt VALUES (gen_random_uuid(),'00000000-0000-4000-8000-00000000000b','ADMINISTRATOR',
  '00000000-0000-4000-8000-0000000000d1', now());
SELECT 'RESULTADO=ACEITA_SEM_CHECK';
ROLLBACK;
