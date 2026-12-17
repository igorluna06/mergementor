-- MM-MOD-008 / PT-02 — ETAPA 7: confirma que os testes não deixaram dados.
-- Resultado esperado: "linhas_remanescentes=0".
SELECT 'linhas_remanescentes=' || (
  (SELECT count(*) FROM account) + (SELECT count(*) FROM password_recovery_request) +
  (SELECT count(*) FROM account_deletion_request) + (SELECT count(*) FROM challenge) +
  (SELECT count(*) FROM challenge_version) + (SELECT count(*) FROM expected_issue) +
  (SELECT count(*) FROM evaluation_criterion) + (SELECT count(*) FROM attempt) +
  (SELECT count(*) FROM observation) + (SELECT count(*) FROM feedback) +
  (SELECT count(*) FROM issue_result) + (SELECT count(*) FROM justification));
