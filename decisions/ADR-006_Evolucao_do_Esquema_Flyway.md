# ADR-006 — Criação e evolução do esquema do banco

| Campo | Valor |
|---|---|
| Identificador | ADR-006 (decisão AD-06 do MM-MOD-009) |
| Status | **Aprovada** |
| Data | 20/12/2026 |
| Decisor | Igor |
| Documento relacionado | `docs/04-arquitetura/MM-MOD-009_Arquitetura_do_Sistema.md` |
| Fase | 4. Arquitetura e projeto técnico (registrada durante a fase 6) |

## 1. Contexto

Era preciso definir como o esquema do banco é criado em cada ambiente e como evolui ao longo do projeto. As forças identificadas foram:

- **[Fato]** O esquema já está especificado e validado em SQL no MM-MOD-008: 12 tabelas, 8 `CHECK` (DF-07: `VARCHAR` + `CHECK` em vez de `ENUM`), 1 índice único parcial (RI-04), FKs compostas (DLR-02), `RESTRICT` nas FKs históricas (DLR-08) e restrições com nomes padronizados (DFP-01). Esses detalhes precisam chegar ao banco exatamente como foram modelados.
- **[Fato]** O RNF-10 exige que as regras possam ser alteradas sem modificações manuais *ad hoc* no banco. O RNF-05 exige integridade histórica.
- **[Fato]** A ADR-004 define PostgreSQL 18 como único banco e exige as mesmas versões em desenvolvimento, testes e produção. O Spring Boot 4.2 gerencia o Flyway 12.11, que lista o PostgreSQL 18 como verificado (exige o módulo `flyway-database-postgresql`).
- **[Fato]** O CI e os testes com Testcontainers sobem um banco **vazio** a cada execução. O esquema precisa ser criado sem intervenção humana.
- **[Fato]** Na entrega 1 não há área administrativa (AD2–AD8 adiados). Os desafios precisam entrar no banco por carga de dados (*seed*).
- **[Fato]** O Flyway foi adotado na implementação do esqueleto em 17/12/2026, antes desta ADR. Esta ADR formaliza a decisão e registra as alternativas e as consequências.

## 2. Alternativas consideradas

| Alternativa | Resumo | Avaliação |
|---|---|---|
| A. Hibernate gera o esquema (`ddl-auto: create`/`update`) | As tabelas são criadas a partir das entidades JPA | **Descartada.** O esquema passaria a seguir o código, e não o modelo: os `CHECK`, o índice parcial da RI-04 e os nomes das restrições não seriam reproduzidos. O `update` não remove nem altera estruturas com segurança e não deixa histórico |
| B. Scripts SQL executados manualmente | Um `.sql` rodado à mão em cada banco | **Descartada.** Não roda no CI nem nos testes, depende de memória e não registra o que já foi aplicado em cada ambiente. Contraria o RNF-10 |
| C. Liquibase | Migrações versionadas em *changelogs* (XML, YAML ou SQL), com *rollback* e independência de banco | Ferramenta capaz, mas **desproporcional**: a independência de banco não tem uso com um único PostgreSQL (ADR-004), o esquema já existe em SQL e o formato de *changelog* acrescenta algo a aprender sem resolver problema do projeto |
| **D. Flyway (escolhida)** | Migrações versionadas em arquivos SQL puros, aplicadas em ordem e registradas no banco | — |

## 3. Decisão

1. O esquema é criado e evoluído **exclusivamente pelo Flyway**, com migrações em `backend/src/main/resources/db/migration`, nomeadas `V<n>__<descricao>.sql`.
2. A **V1** (`V1__create_initial_schema.sql`) é o DDL do MM-MOD-008, sem `BEGIN`/`COMMIT`, porque o Flyway já executa cada migração em uma transação própria no PostgreSQL.
3. **Uma migração aplicada nunca é editada.** Toda mudança de esquema ou de dados entra em uma nova migração. O Flyway verifica o *checksum* de cada arquivo aplicado.
4. O Hibernate usa **`ddl-auto: validate`** em todos os ambientes: ele confere as entidades contra o banco, mas nunca altera o esquema.
5. **Carga dos desafios (*seed*):**
   - feita por migrações versionadas, a partir de `V2__seed_initial_challenges.sql`;
   - identificadores UUID **fixos e literais** no script, os mesmos em todos os ambientes;
   - textos longos e código com *dollar quoting* do PostgreSQL (`$$...$$`);
   - correções de conteúdo por nova migração;
   - critérios de avaliação em migração posterior, junto com a definição do formato da regra (AD-16).
6. Uma migração que altere a **estrutura** definida no MM-MOD-008 exige análise de impacto e aprovação do Igor (ADR-001, condição 5), e a alteração é refletida nos documentos de modelagem.

## 4. Consequências

**Positivas**
- O banco é reproduzível em qualquer ambiente (desenvolvimento, CI, testes e produção) a partir do repositório.
- O histórico do esquema fica no Git e na tabela `flyway_schema_history` de cada banco.
- O banco criado é idêntico ao MM-MOD-008, inclusive nas restrições que o Hibernate não geraria.
- O `validate` detecta entidades JPA divergentes do esquema já no build.
- Os desafios existem em todos os bancos sem passo manual, inclusive nos testes.

**Negativas e cuidados**
- **Correções de conteúdo acumulam migrações**, já que nenhuma migração aplicada pode ser editada. A área administrativa de entregas futuras resolve isso para o conteúdo dos desafios.
- **Sem *rollback* automático:** um erro é corrigido com uma nova migração ("para frente").
- **As migrações usam SQL específico do PostgreSQL**, o que é aceitável pela ADR-004.
- **Os dados do seed ficam em todos os bancos, inclusive no de produção.** Isso é intencional, porque os desafios são conteúdo do produto e não dados de teste. Dados exclusivos de teste não entram em migrações.
- **Os UUIDs fixos do seed** não são gerados pela aplicação. Isso não conflita com a DF-04, que trata dos identificadores criados pelo sistema em funcionamento (a confirmar na AD-08).

**Gatilhos para revisar esta decisão:** necessidade de suportar outro banco, exigência de *rollback* automatizado ou volume de correções de conteúdo que torne o seed por migração impraticável antes da área administrativa.

## 5. Decisões e documentos afetados

- **Decisões influenciadas:** AD-05 (acesso a dados, com `validate`), AD-08 (UUID dos dados de seed), AD-16 (formato do critério, que condiciona a migração dos critérios), AD-22 (testes das migrações com Testcontainers), AD-23 (ambientes).
- **Pendência relacionada:** PT-02. O script roda no PostgreSQL 18 como V1; a reexecução dos 49 testes de validação continua pendente.
- **Documentos anteriores alterados:** nenhum. No MM-MOD-009, a AD-06 passa a "Aprovada" no índice.

## 6. Rastreabilidade

RNF-05, RNF-10, RNF-11; DF-01 a DF-10, DFP-01, RI-04, DLR-02, DLR-08 (MM-MOD-007/008); ADR-001 (condição 5); ADR-004.

## 7. Histórico

| Data | Alteração |
|---|---|
| 17/12/2026 | Flyway adotado na implementação do esqueleto (V1 e `ddl-auto: validate`). |
| 20/12/2026 | Alternativas analisadas (incluindo a confirmação de que o Liquibase também atenderia às decisões anteriores, mas sem vantagem); decisão aprovada pelo Igor com as definições 1 a 6. |
