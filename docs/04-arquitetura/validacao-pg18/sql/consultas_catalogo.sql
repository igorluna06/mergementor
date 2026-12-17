-- MM-MOD-008 / PT-02 — Consultas de catálogo (ETAPA 3)
-- Cópia literal do apêndice de MM-MOD-008_evidencias_validacao.txt
-- (mesmas consultas usadas na validação em PostgreSQL 16). Somente leitura.
\echo '== 1. Tabelas e quantidade de colunas'
SELECT c.relname AS tabela, count(a.attnum) AS colunas,
       count(a.attnum) FILTER (WHERE a.attnotnull) AS not_null
FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
JOIN pg_attribute a ON a.attrelid=c.oid AND a.attnum>0 AND NOT a.attisdropped
WHERE n.nspname='public' AND c.relkind='r' GROUP BY c.relname ORDER BY c.relname;
SELECT count(DISTINCT table_name) AS total_tabelas, count(*) AS total_colunas,
       count(*) FILTER (WHERE is_nullable='NO') AS total_not_null,
       count(*) FILTER (WHERE column_default IS NOT NULL) AS colunas_com_default
FROM information_schema.columns WHERE table_schema='public';
\echo '== 2. Colunas, tipos e nulidade'
SELECT table_name AS tabela, column_name AS coluna,
       CASE WHEN data_type='character varying' THEN 'varchar('||character_maximum_length||')'
            WHEN data_type='timestamp with time zone' THEN 'timestamptz' ELSE data_type END AS tipo,
       CASE is_nullable WHEN 'NO' THEN 'NOT NULL' ELSE 'NULL' END AS nulidade
FROM information_schema.columns WHERE table_schema='public' ORDER BY table_name, ordinal_position;
\echo '== 3. Tipos utilizados'
SELECT data_type, count(*) FROM information_schema.columns WHERE table_schema='public' GROUP BY 1 ORDER BY 2 DESC;
\echo '== 4. Restrições por tipo'
SELECT CASE contype WHEN 'p' THEN 'PRIMARY KEY' WHEN 'u' THEN 'UNIQUE' WHEN 'f' THEN 'FOREIGN KEY' WHEN 'c' THEN 'CHECK' END AS tipo, count(*)
FROM pg_constraint WHERE connamespace='public'::regnamespace GROUP BY 1 ORDER BY 1;
SELECT conrelid::regclass AS tabela, conname AS restricao, pg_get_constraintdef(oid) AS definicao
FROM pg_constraint WHERE connamespace='public'::regnamespace AND contype IN ('p','u','c')
ORDER BY conrelid::regclass::text, contype, conname;
\echo '== 5. FKs, colunas e ações referenciais'
SELECT conrelid::regclass AS tabela, conname AS fk,
       pg_get_constraintdef(oid) AS definicao,
       CASE confdeltype WHEN 'r' THEN 'RESTRICT' WHEN 'a' THEN 'NO ACTION' WHEN 'c' THEN 'CASCADE' WHEN 'n' THEN 'SET NULL' WHEN 'd' THEN 'SET DEFAULT' END AS on_delete,
       CASE confupdtype WHEN 'r' THEN 'RESTRICT' WHEN 'a' THEN 'NO ACTION' WHEN 'c' THEN 'CASCADE' END AS on_update,
       array_length(conkey,1) AS n_colunas
FROM pg_constraint WHERE contype='f' AND connamespace='public'::regnamespace ORDER BY 1,2;
SELECT CASE confdeltype WHEN 'r' THEN 'RESTRICT' WHEN 'a' THEN 'NO ACTION' ELSE confdeltype::text END AS on_delete, count(*),
       count(*) FILTER (WHERE array_length(conkey,1)>1) AS compostas
FROM pg_constraint WHERE contype='f' AND connamespace='public'::regnamespace GROUP BY 1;
\echo '== 6. Compatibilidade de tipos FK x referência'
SELECT c.conrelid::regclass AS tabela, c.conname, a.attname AS coluna, format_type(a.atttypid,a.atttypmod) AS tipo,
       r.attname AS ref_coluna, format_type(r.atttypid,r.atttypmod) AS tipo_ref,
       (format_type(a.atttypid,a.atttypmod)=format_type(r.atttypid,r.atttypmod)) AS compativel
FROM pg_constraint c
CROSS JOIN LATERAL unnest(c.conkey, c.confkey) AS k(col, refcol)
JOIN pg_attribute a ON a.attrelid=c.conrelid AND a.attnum=k.col
JOIN pg_attribute r ON r.attrelid=c.confrelid AND r.attnum=k.refcol
WHERE c.contype='f' AND c.connamespace='public'::regnamespace ORDER BY 1,2;
\echo '== 7. Índices (automáticos e adicionais)'
SELECT tablename AS tabela, indexname AS indice, indexdef AS definicao FROM pg_indexes WHERE schemaname='public' ORDER BY tablename, indexname;
SELECT count(*) AS total_indices,
       count(*) FILTER (WHERE indexname LIKE 'ix\_%' OR indexname LIKE 'ux\_%') AS adicionais
FROM pg_indexes WHERE schemaname='public';
\echo '== 8. Tipos ENUM e defaults (devem ser zero)'
SELECT count(*) AS enums FROM pg_type WHERE typtype='e' AND typnamespace='public'::regnamespace;
SELECT count(*) AS defaults FROM pg_attrdef d JOIN pg_class c ON c.oid=d.adrelid WHERE c.relnamespace='public'::regnamespace;
