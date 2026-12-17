-- MM-MOD-008 / PT-02 — Resumo numérico para comparação automática.
-- Somente leitura. Saída: uma linha "chave=valor" por métrica (psql -At).
-- Valores esperados: MM-MOD-008 §1 e §16.3 (validação em PostgreSQL 16).
SELECT 'tabelas=' || count(*) FROM pg_class
 WHERE relnamespace = 'public'::regnamespace AND relkind = 'r';
SELECT 'colunas=' || count(*) FROM information_schema.columns WHERE table_schema = 'public';
SELECT 'colunas_not_null=' || count(*) FROM information_schema.columns
 WHERE table_schema = 'public' AND is_nullable = 'NO';
SELECT 'colunas_uuid=' || count(*) FROM information_schema.columns
 WHERE table_schema = 'public' AND data_type = 'uuid';
SELECT 'colunas_varchar=' || count(*) FROM information_schema.columns
 WHERE table_schema = 'public' AND data_type = 'character varying';
SELECT 'colunas_text=' || count(*) FROM information_schema.columns
 WHERE table_schema = 'public' AND data_type = 'text';
SELECT 'colunas_timestamptz=' || count(*) FROM information_schema.columns
 WHERE table_schema = 'public' AND data_type = 'timestamp with time zone';
SELECT 'colunas_boolean=' || count(*) FROM information_schema.columns
 WHERE table_schema = 'public' AND data_type = 'boolean';
SELECT 'colunas_integer=' || count(*) FROM information_schema.columns
 WHERE table_schema = 'public' AND data_type = 'integer';
SELECT 'primary_keys=' || count(*) FROM pg_constraint
 WHERE connamespace = 'public'::regnamespace AND contype = 'p';
SELECT 'primary_keys_compostas=' || count(*) FROM pg_constraint
 WHERE connamespace = 'public'::regnamespace AND contype = 'p' AND array_length(conkey, 1) > 1;
SELECT 'unique=' || count(*) FROM pg_constraint
 WHERE connamespace = 'public'::regnamespace AND contype = 'u';
SELECT 'foreign_keys=' || count(*) FROM pg_constraint
 WHERE connamespace = 'public'::regnamespace AND contype = 'f';
SELECT 'foreign_keys_compostas=' || count(*) FROM pg_constraint
 WHERE connamespace = 'public'::regnamespace AND contype = 'f' AND array_length(conkey, 1) > 1;
SELECT 'check=' || count(*) FROM pg_constraint
 WHERE connamespace = 'public'::regnamespace AND contype = 'c';
SELECT 'on_delete_restrict=' || count(*) FROM pg_constraint
 WHERE connamespace = 'public'::regnamespace AND contype = 'f' AND confdeltype = 'r';
SELECT 'on_delete_no_action=' || count(*) FROM pg_constraint
 WHERE connamespace = 'public'::regnamespace AND contype = 'f' AND confdeltype = 'a';
SELECT 'on_delete_cascade_ou_set=' || count(*) FROM pg_constraint
 WHERE connamespace = 'public'::regnamespace AND contype = 'f' AND confdeltype IN ('c', 'n', 'd');
SELECT 'on_update_no_action=' || count(*) FROM pg_constraint
 WHERE connamespace = 'public'::regnamespace AND contype = 'f' AND confupdtype = 'a';
SELECT 'fk_tipos_incompativeis=' || count(*)
FROM pg_constraint c
CROSS JOIN LATERAL unnest(c.conkey, c.confkey) AS k(col, refcol)
JOIN pg_attribute a ON a.attrelid = c.conrelid  AND a.attnum = k.col
JOIN pg_attribute r ON r.attrelid = c.confrelid AND r.attnum = k.refcol
WHERE c.contype = 'f' AND c.connamespace = 'public'::regnamespace
  AND format_type(a.atttypid, a.atttypmod) <> format_type(r.atttypid, r.atttypmod);
SELECT 'indices_total=' || count(*) FROM pg_indexes WHERE schemaname = 'public';
SELECT 'indices_adicionais=' || count(*) FROM pg_indexes
 WHERE schemaname = 'public' AND (indexname LIKE 'ix\_%' OR indexname LIKE 'ux\_%');
SELECT 'tipos_enum=' || count(*) FROM pg_type
 WHERE typtype = 'e' AND typnamespace = 'public'::regnamespace;
SELECT 'colunas_com_default=' || count(*) FROM pg_attrdef d
 JOIN pg_class c ON c.oid = d.adrelid WHERE c.relnamespace = 'public'::regnamespace;
