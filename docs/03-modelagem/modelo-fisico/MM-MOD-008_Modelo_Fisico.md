# MM-MOD-008 — Modelo Físico do Banco de Dados

| Campo | Valor |
|---|---|
| Identificador | MM-MOD-008 |
| Versão | 1.0 |
| Status | Elaborado. DDL validado em PostgreSQL 16 (banco de testes isolado). **Documento pendente de aprovação.** |
| Fase | 3. Modelagem |
| Data | 24/11/2026 |
| Autor | Igor (com apoio do Claude como mentor) |
| Localização | `docs/03-modelagem/modelo-fisico/` |
| Arquivos | `MM-MOD-008_Modelo_Fisico.md` · `MM-MOD-008_Modelo_Fisico.pdf` · `MM-MOD-008_Modelo_Fisico.sql` (DDL) · `MM-MOD-008_testes_validacao.sql` · `MM-MOD-008_evidencias_validacao.txt` · `MM-MOD-008_Diagrama_Fisico.png` / `.svg` / `.dot` |
| Base principal | MM-MOD-007 v1.0 — Modelo Lógico Relacional (modelo validado em 24/11/2026; documento pendente de aprovação) |

> Marcadores usados: **[Fato]** consta nos documentos de origem ou foi verificado no banco de testes; **[Decisão]** decisão física já aprovada pelo Igor (DF-01 a DF-10); **[Proposta]** escolha técnica feita neste documento e que **depende de aprovação** (prefixo DFP); **[Pendência]** questão aberta, sem decisão. Nenhuma pendência foi resolvida por este documento.

## 1. Objetivo e escopo

Transformar o modelo lógico relacional **MM-MOD-007** em uma especificação física para **PostgreSQL**, preservando integralmente suas tabelas, colunas, chaves, nulidade, relacionamentos, regras e rastreabilidade, e aplicando as decisões físicas DF-01 a DF-10.

**Incluído:** nomes físicos em inglês, tipos de dados PostgreSQL, `NOT NULL`, PKs, UNIQUE, FKs com ações referenciais, `CHECK` para domínios e regras de uma única linha, unicidade condicional (RI-04), índices adicionais justificados, script DDL validado com testes negativos, diagrama físico.

**Excluído (etapas posteriores):** código Java, entidades JPA, repositórios, serviços, *controllers*, *migrations* de aplicação (Flyway/Liquibase), *triggers*, *views*, particionamento, parâmetros de servidor, papéis/permissões de banco, configuração de ambientes e decisões de arquitetura.

**Números do modelo físico [Fato — verificado no catálogo do PostgreSQL]:** 12 tabelas · 57 colunas (41 `NOT NULL`, 16 opcionais) · 12 PKs (2 compostas) · 4 UNIQUE · 13 FKs (3 compostas) · 8 CHECK · 1 índice único parcial · 6 índices adicionais · 0 ENUM · 0 DEFAULT. Os números de tabelas, colunas, nulidade, PKs, UNIQUE e FKs são idênticos aos do MM-MOD-007 (§6).

## 2. Referências utilizadas

| Documento | Versão | Situação registrada | Uso |
|---|---|---|---|
| **MM-MOD-007 — Modelo Lógico Relacional** | **1.0** | Modelo validado (24/11/2026); documento pendente de aprovação | **Fonte de verdade estrutural**: T01–T12, DLR-01 a DLR-09, §9 (IR), §10 (regras complementares), §13 (pendências) |
| MM-MOD-007 — Evidências do brModelo | — | Arquivo `MM-MOD-007_evidencias_brModelo.txt` | Conferência das colunas, nulidade e IR de cada tabela |
| MM-MOD-006 — MER conceitual | 1.0 | Elaborado — pendente de aprovação | Origem das entidades (E01–E13), relacionamentos (R01–R12) e RI-01 a RI-18 |
| MM-REQ-001 — Especificação de Requisitos | 1.0 | Baseline (20/10/2026) | RQ, RN, RNF; parâmetros adiados (§10) |
| Decisões físicas DF-01 a DF-10 | — | Aprovadas pelo Igor (solicitação de construção do MM-MOD-008) | §4 deste documento |
| `docs/00-estado-do-projeto.md` | 13/11/2026 | Desatualizado (registrado no MM-MOD-007 §2) | Apenas contexto; não usado como fonte |

## 3. Como ler este documento

- **Modelo lógico × físico.** O MM-MOD-007 responde *quais dados existem e como se relacionam*; o MM-MOD-008 responde *como isso é declarado em um SGBD específico* (PostgreSQL): tipos, nomes, restrições executáveis e índices. Por isso nenhuma tabela ou coluna foi criada ou removida — só traduzida.
- **Restrição física × regra da aplicação.** Uma regra vira restrição do banco quando o PostgreSQL consegue garanti-la **sempre e corretamente** olhando a própria linha (CHECK) ou um conjunto de linhas da mesma tabela com um mecanismo declarativo (UNIQUE, índice único parcial). Regras que dependem de outras tabelas, de agregações ou do fluxo (ex.: "tentativa só em versão atual de desafio publicado") continuam na aplicação (§10).
- Notação usada nos dicionários: **NN** = `NOT NULL`; **PK**, **FK**, **UQ** = participa da chave primária, estrangeira ou de uma UNIQUE.

## 4. Decisões físicas aprovadas

[Decisão] Consolidadas pelo Igor antes desta etapa. Não foram reabertas.

| ID | Decisão | Definição | Como foi aplicada |
|---|---|---|---|
| DF-01 | Nomenclatura | Inglês, minúsculas e `snake_case` | Tabelas, colunas, restrições, índices e valores de domínio (§5, §6) |
| DF-02 | Tabelas | Nomes no singular | 12 tabelas no singular |
| DF-03 | Identificadores | UUID | 10 identificadores artificiais e todas as 14 colunas de FK: `UUID` nativo (24 colunas `UUID`) |
| DF-04 | Geração | Aplicação Java | Nenhum `DEFAULT` nas colunas `id`; teste N06 comprova que o banco não gera o valor |
| DF-05 | Versão UUID | UUID v4 | Gerado por `UUID.randomUUID()` na aplicação. O tipo `UUID` do PostgreSQL aceita qualquer versão — a versão 4 é garantida pela aplicação (§10) |
| DF-06 | Datas | `TIMESTAMPTZ` (`Instant` no Java) | 5 colunas de instante |
| DF-07 | Booleanos e estados | `BOOLEAN` para binários; `VARCHAR` + `CHECK` para estados e domínios | `issue_result.recognized` → `BOOLEAN`; 7 colunas de domínio → `VARCHAR` + `CHECK` |
| DF-08 | Textos | `VARCHAR(n)` curtos; `TEXT` longos | 7 `VARCHAR(n)` de texto curto e 12 `TEXT` (tamanhos: DFP-02) |
| DF-09 | Decimais | `NUMERIC(p,s)` / `DOUBLE PRECISION` | **Não aplicável**: o MM-MOD-007 não possui atributos decimais |
| DF-10 | Exclusão | `RESTRICT` nas 10 FKs históricas; pendências nas 3 FKs de conta | 10 FKs `ON DELETE RESTRICT`; 3 FKs para `account` sem decisão (estado provisório: DFP-05) |

**Complementos obrigatórios aplicados:** tipo nativo `UUID`; sem `DEFAULT gen_random_uuid()`; PKs compostas preservadas sem identificadores adicionais; valores de domínio em inglês; sem `ENUM` nativo (verificado: 0 tipos `ENUM`); nenhum campo novo.

## 5. Critérios de transformação do lógico para o físico

| ID | Critério | Aplicação |
|---|---|---|
| CT-01 | Cada tabela lógica gera exatamente uma tabela física, com o nome traduzido (DF-01, DF-02) | 12 → 12 (§6.1) |
| CT-02 | Cada coluna lógica gera exatamente uma coluna física, na mesma ordem e com a mesma nulidade | 57 → 57; 41 `NOT NULL` → 41 |
| CT-03 | Identificador artificial e toda FK que o referencia → `UUID` | 24 colunas |
| CT-04 | Data/hora de um evento (`data_hora_*`) → `TIMESTAMPTZ`, com nome `<evento>_at` | 5 colunas |
| CT-05 | Domínio fechado de estados/categorias → `VARCHAR(n)` + `CHECK (coluna IN (...))`, valores em inglês, maiúsculas, `snake_case` | 7 colunas; correspondência em §6.3 |
| CT-06 | Domínio binário → `BOOLEAN` (DF-07) | `reconhecido` (SIM/NAO) → `recognized` (TRUE/FALSE) |
| CT-07 | Regra condicional da própria linha → `CHECK` | `ck_account_display_name_by_type` |
| CT-08 | Domínio fixo de coluna redundante controlada → `CHECK (account_type = 'LEARNER')` | `attempt`, `account_deletion_request` |
| CT-09 | Unicidade condicional sobre a própria tabela → índice único parcial | RI-04 (§8.5) |
| CT-10 | PK, UNIQUE e FK lógicas → restrições nomeadas com o mesmo conjunto e a mesma ordem de colunas | 12 PK, 4 UQ, 13 FK |
| CT-11 | Ação de exclusão definida no lógico → mesma ação; "não definida" → comportamento padrão do PostgreSQL (`NO ACTION`), registrado como provisório | DLR-08, DFP-05 |
| CT-12 | Ação de atualização "não definida" no lógico → `ON UPDATE NO ACTION`, explícita no script | 13 FKs (DFP-04) |
| CT-13 | Regra que depende de outras tabelas, agregação ou fluxo → **não** vira restrição física; é classificada em §10 | RI-05 a RI-12, RI-15 etc. |
| CT-14 | Nome das restrições: `pk_`, `uq_`, `fk_`, `ck_`, `ix_`, `ux_` + tabela + colunas/regra | DFP-01 |

### 5.1 Tipos físicos adotados

| Tipo PostgreSQL | Quantidade | Uso |
|---|---|---|
| `UUID` | 24 | 10 identificadores artificiais + 14 colunas de FK (inclusive as das PKs compostas) |
| `VARCHAR(n)` | 14 | 7 domínios (`VARCHAR(20)` ou `VARCHAR(40)`) e 7 textos curtos (`email`, `password_hash`, `display_name`, `title`, `description` da versão, `reference_location`, `location`) |
| `TEXT` | 12 | Conteúdo longo: contexto, enunciado, código, alterações, solução, explicações, descrições, regra |
| `TIMESTAMPTZ` | 5 | Instantes de solicitação, uso, envio e conclusão |
| `INTEGER` | 1 | `challenge_version.version_number` |
| `BOOLEAN` | 1 | `issue_result.recognized` |

## 6. Correspondência lógico → físico

### 6.1 Tabelas

| Lógico (MM-MOD-007) | Físico (MM-MOD-008) | Origem no MER (MM-MOD-006) |
|---|---|---|
| T01 `conta` | `account` | E01, E02, E03; R01 |
| T02 `solicitacao_recuperacao_senha` | `password_recovery_request` | E04; R02 |
| T03 `solicitacao_exclusao_conta` | `account_deletion_request` | E05; R03 |
| T04 `desafio` | `challenge` | E06 |
| T05 `versao_desafio` | `challenge_version` | E07; R05 |
| T06 `problema_esperado` | `expected_issue` | E08; R07 |
| T07 `criterio_avaliacao` | `evaluation_criterion` | E09; R08 |
| T08 `tentativa` | `attempt` | E10; R04, R06 |
| T09 `observacao` | `observation` | E11; R09 |
| T10 `feedback` | `feedback` | E12; R10 |
| T11 `resultado_problema` | `issue_result` | E13; R11 |
| T12 `fundamentacao` | `justification` | R12 (ver DV-01) |

### 6.2 Colunas cujo nome não é tradução literal

As demais colunas são traduções diretas (ex.: `descricao` → `description`). As abaixo merecem atenção [Proposta DFP-06]:

| Tabela | Lógico | Físico | Motivo |
|---|---|---|---|
| `account` | `tipo` | `account_type` | Mesmo nome nas tabelas que a referenciam (FK composta com nomes iguais facilita leitura); evita a palavra genérica `type` |
| `account` | `hash_senha` | `password_hash` | Ordem natural em inglês |
| `account` | `nome_exibicao` | `display_name` | — |
| `attempt`, `account_deletion_request` | `aprendiz_id` | `learner_id` | "Aprendiz" = *learner* (mesmo termo do domínio `LEARNER`) |
| `attempt`, `account_deletion_request` | `tipo_conta` | `account_type` | Mesmo nome da coluna referenciada |
| `expected_issue`, `attempt` | `versao_id` | `challenge_version_id` | Nome completo da tabela referenciada (padrão `<tabela>_id`) |
| `challenge_version` | `numero` | `version_number` | `number` isolado é ambíguo |
| `challenge`, `challenge_version` | `situacao` | `status` | — |
| `challenge_version` | `enunciado` | `problem_statement` | Termo usual em plataformas de desafios |
| `challenge_version` | `alteracoes` | `changes` | Alterações exibidas para análise (o *diff*) |
| `challenge_version` | `solucao_referencia` / `explicacao_solucao` | `reference_solution` / `solution_explanation` | — |
| `expected_issue` | `localizacao_referencia` | `reference_location` | — |
| `issue_result`, `justification`, `evaluation_criterion` | `problema_esperado_id` | `expected_issue_id` | — |
| `issue_result` | `reconhecido` | `recognized` | — |
| todas | `data_hora_solicitacao`, `data_hora_uso`, `data_hora_envio`, `data_hora_conclusao` | `requested_at`, `used_at`, `submitted_at`, `completed_at` | Convenção `<evento>_at` para instantes |

### 6.3 Valores de domínio

[Decisão DF-01/DF-07] Valores em inglês. Significado preservado do MM-MOD-007.

| Coluna física | Valor lógico | Valor físico | Origem |
|---|---|---|---|
| `account.account_type`; `attempt.account_type`; `account_deletion_request.account_type` | APRENDIZ | `LEARNER` | DLR-01, DLR-02 |
| `account.account_type` | ADMINISTRADOR | `ADMINISTRATOR` | DLR-01 |
| `challenge.status` | NAO_PUBLICADO | `UNPUBLISHED` | RN-08, RN-09, DC-17, RI-14 |
| | PUBLICADO | `PUBLISHED` | |
| | ARQUIVADO | `ARCHIVED` | |
| `challenge_version.status` | RASCUNHO | `DRAFT` | DC-17, RQ-36, RQ-37, RI-14 |
| | ATUAL | `CURRENT` | |
| | SUBSTITUIDA | `SUPERSEDED` | |
| `challenge_version.difficulty` | INICIANTE | `BEGINNER` | RQ-06 |
| | INTERMEDIARIO | `INTERMEDIATE` | |
| | AVANCADO | `ADVANCED` | |
| `challenge_version.category` | LOGICA_E_CONDICOES | `LOGIC_AND_CONDITIONS` | RQ-07 |
| | VALIDACAO_DE_DADOS | `DATA_VALIDATION` | |
| | TRATAMENTO_DE_ERROS_E_EXCECOES | `ERROR_AND_EXCEPTION_HANDLING` | |
| | ORIENTACAO_A_OBJETOS | `OBJECT_ORIENTATION` | |
| | COLECOES_E_MANIPULACAO_DE_DADOS | `COLLECTIONS_AND_DATA_MANIPULATION` | |
| `issue_result.recognized` | SIM | `TRUE` | RQ-11, RQ-33 (DF-07; ver DV-02) |
| | NAO | `FALSE` | |

Os rótulos exibidos ao usuário (ex.: "Iniciante", "Tratamento de erros e exceções") são responsabilidade da interface; o banco guarda apenas o código.

## 7. Dicionário de dados físico

Coluna *Lógico* = nome no MM-MOD-007. Todas as tabelas estão no esquema padrão `public`.

### 7.1 T01 · `account`

**Finalidade:** conta que se autentica por e-mail e senha; aprendiz e administrador em tabela única (DLR-01). **Origem:** MM-MOD-007 T01 `conta`; MER E01, E02, E03, R01. **Requisitos:** RQ-01 a RQ-04, RQ-25, RN-01, RN-02, RN-06, RN-14, RNF-01 a RNF-03.

| Coluna | Lógico | Tipo | NN | Chave | Restrição / regra |
|---|---|---|---|---|---|
| `id` | `id` | `UUID` | Sim | PK, UQ2 | Gerado pela aplicação (UUID v4). Sem DEFAULT |
| `email` | `email` | `VARCHAR(254)` | Sim | UQ1 | Único (`uq_account_email`) — inferência **P14**. Comparação sensível a maiúsculas (LF-03) |
| `password_hash` | `hash_senha` | `VARCHAR(255)` | Sim | — | Hash, nunca texto puro (RNF-01). Algoritmo: arquitetura |
| `account_type` | `tipo` | `VARCHAR(20)` | Sim | UQ2 | `CHECK IN ('LEARNER','ADMINISTRATOR')`. Imutável (DLR-07 — aplicação) |
| `display_name` | `nome_exibicao` | `VARCHAR(50)` | Não | — | Obrigatório se `LEARNER`, nulo se `ADMINISTRATOR` (`ck_account_display_name_by_type`). Anonimização: **P2** |

- **PK:** `pk_account (id)`.
- **UNIQUE:** `uq_account_email (email)` — UQ-1 do lógico; `uq_account_id_account_type (id, account_type)` — UQ-2, chave candidata técnica, destino das FKs compostas (DLR-02).
- **CHECK:** `ck_account_account_type`; `ck_account_display_name_by_type`.
- **FK:** nenhuma.

### 7.2 T02 · `password_recovery_request`

**Finalidade:** solicitação de recuperação de senha, válida para os dois tipos de conta (D28). **Origem:** T02 `solicitacao_recuperacao_senha`; MER E04, R02. **Requisitos:** RQ-02, RN-14.

| Coluna | Lógico | Tipo | NN | Chave | Restrição / regra |
|---|---|---|---|---|---|
| `id` | `id` | `UUID` | Sim | PK | Gerado pela aplicação |
| `account_id` | `conta_id` | `UUID` | Sim | FK | → `account(id)` |
| `requested_at` | `data_hora_solicitacao` | `TIMESTAMPTZ` | Sim | — | Instante da solicitação |
| `used_at` | `data_hora_uso` | `TIMESTAMPTZ` | Não | — | Preenchido uma única vez, no uso (RI-15 — aplicação) |

- **PK:** `pk_password_recovery_request (id)`.
- **FK:** `fk_password_recovery_request_account (account_id) → account(id)` — `ON DELETE NO ACTION` **provisório** (P2/P24), `ON UPDATE NO ACTION`.
- **Índice:** `ix_password_recovery_request_account_id_requested_at` (IX-06).
- **Pendências:** P15 e P22 (validade, convivência e invalidação) podem acrescentar colunas; P24 (retenção). O valor do mecanismo enviado por e-mail (token) **não** é modelado (MM-REQ-001 §10 item 3).

### 7.3 T03 · `account_deletion_request`

**Finalidade:** solicitação de exclusão de conta, feita somente por aprendiz (A4). **Origem:** T03 `solicitacao_exclusao_conta`; MER E05, R03. **Requisitos:** RQ-40, RNF-07.

| Coluna | Lógico | Tipo | NN | Chave | Restrição / regra |
|---|---|---|---|---|---|
| `id` | `id` | `UUID` | Sim | PK | Gerado pela aplicação |
| `learner_id` | `aprendiz_id` | `UUID` | Sim | FK | Parte da FK composta → `account(id, account_type)` |
| `account_type` | `tipo_conta` | `VARCHAR(20)` | Sim | FK | `CHECK (account_type = 'LEARNER')` — redundância controlada (DLR-02) |
| `requested_at` | `data_hora_solicitacao` | `TIMESTAMPTZ` | Sim | — | Instante da solicitação |

- **PK:** `pk_account_deletion_request (id)`.
- **CHECK:** `ck_account_deletion_request_account_type_learner`.
- **FK:** `fk_account_deletion_request_account (learner_id, account_type) → account(id, account_type)` — `ON DELETE NO ACTION` **provisório** (P2/P24), `ON UPDATE NO ACTION`.
- **Pendências:** P2/P24 (situação, unicidade e retenção da solicitação).

### 7.4 T04 · `challenge`

**Finalidade:** identidade estável do desafio entre versões (RQ-36). **Origem:** T04 `desafio`; MER E06. **Requisitos:** RQ-19, RQ-26, RQ-36, RQ-39, RN-08, RN-09.

| Coluna | Lógico | Tipo | NN | Chave | Restrição / regra |
|---|---|---|---|---|---|
| `id` | `id` | `UUID` | Sim | PK | Gerado pela aplicação |
| `status` | `situacao` | `VARCHAR(20)` | Sim | — | `CHECK IN ('UNPUBLISHED','PUBLISHED','ARCHIVED')` (RI-14). Coerência com as versões: RI-04, RI-06 |

- **PK:** `pk_challenge (id)`. **CHECK:** `ck_challenge_status`. **FK:** nenhuma.
- Sem exclusão permanente (RQ-26, RI-13): as FKs que apontam para esta tabela usam `RESTRICT`.

### 7.5 T05 · `challenge_version`

**Finalidade:** conteúdo versionado do desafio (entidade fraca com identificador próprio — DLR-03). **Origem:** T05 `versao_desafio`; MER E07, R05. **Requisitos:** RQ-05 a RQ-08, RQ-12, RQ-16 a RQ-18, RQ-23, RQ-27, RQ-35 a RQ-37, RQ-51, RQ-52, RN-10, RNF-04, RNF-05.

| Coluna | Lógico | Tipo | NN | Chave | Restrição / regra |
|---|---|---|---|---|---|
| `id` | `id` | `UUID` | Sim | PK | Gerado pela aplicação |
| `challenge_id` | `desafio_id` | `UUID` | Sim | FK, UQ1 | → `challenge(id)` |
| `version_number` | `numero` | `INTEGER` | Sim | UQ1 | Único no desafio (RI-03). Crescente: aplicação |
| `status` | `situacao` | `VARCHAR(20)` | Sim | — | `CHECK IN ('DRAFT','CURRENT','SUPERSEDED')`; no máximo uma `CURRENT` por desafio (índice único parcial — RI-04) |
| `title` | `titulo` | `VARCHAR(150)` | Não | — | Obrigatório para publicar (RQ-17, RI-05 — aplicação) |
| `description` | `descricao` | `VARCHAR(500)` | Não | — | Descrição curta do catálogo (RQ-05); obrigatória para publicar (RI-05) |
| `difficulty` | `dificuldade` | `VARCHAR(20)` | Não | — | `CHECK IN ('BEGINNER','INTERMEDIATE','ADVANCED')`; nulo no rascunho |
| `category` | `categoria` | `VARCHAR(40)` | Não | — | `CHECK IN` 5 categorias (§6.3); nulo no rascunho |
| `context` | `contexto` | `TEXT` | Não | — | Obrigatório para publicar (RI-05) |
| `problem_statement` | `enunciado` | `TEXT` | Não | — | Obrigatoriedade para publicar: **P18** |
| `source_code` | `codigo_fonte` | `TEXT` | Não | — | Obrigatório para publicar (RI-05) |
| `changes` | `alteracoes` | `TEXT` | Não | — | Obrigatoriedade para publicar: **P18** |
| `reference_solution` | `solucao_referencia` | `TEXT` | Não | — | Obrigatório para publicar; não exposto antes do envio (RI-18) |
| `solution_explanation` | `explicacao_solucao` | `TEXT` | Não | — | Obrigatório para publicar; não exposto antes do envio (RI-18) |

- **PK:** `pk_challenge_version (id)`.
- **UNIQUE:** `uq_challenge_version_challenge_id_version_number (challenge_id, version_number)` — identificação da entidade fraca (DLR-03, RI-03).
- **Índice único parcial:** `ux_challenge_version_one_current_per_challenge (challenge_id) WHERE status = 'CURRENT'` — RI-04 (§8.5).
- **CHECK:** `ck_challenge_version_status`, `ck_challenge_version_difficulty`, `ck_challenge_version_category`. Em PostgreSQL, um `CHECK` com `NULL` é satisfeito: dificuldade e categoria continuam opcionais no rascunho.
- **FK:** `fk_challenge_version_challenge (challenge_id) → challenge(id)` — `ON DELETE RESTRICT` (DLR-08), `ON UPDATE NO ACTION`.

### 7.6 T06 · `expected_issue`

**Finalidade:** problema que a versão espera que o aprendiz identifique (RQ-18). **Origem:** T06 `problema_esperado`; MER E08, R07. **Requisitos:** RQ-11, RQ-16, RQ-17, RQ-29.

| Coluna | Lógico | Tipo | NN | Chave | Restrição / regra |
|---|---|---|---|---|---|
| `id` | `id` | `UUID` | Sim | PK | Gerado pela aplicação |
| `challenge_version_id` | `versao_id` | `UUID` | Sim | FK | → `challenge_version(id)` |
| `reference_location` | `localizacao_referencia` | `VARCHAR(255)` | Não | — | Completude para publicar (RQ-16, RQ-17) |
| `description` | `descricao` | `TEXT` | Não | — | Completude para publicar |
| `educational_explanation` | `explicacao_educacional` | `TEXT` | Não | — | Completude para publicar |
| `expected_behavior` | `comportamento_esperado` | `TEXT` | Não | — | Completude para publicar |

- **PK:** `pk_expected_issue (id)`.
- **FK:** `fk_expected_issue_challenge_version (challenge_version_id) → challenge_version(id)` — `ON DELETE RESTRICT`, `ON UPDATE NO ACTION`.
- **Índice:** `ix_expected_issue_challenge_version_id` (IX-03). **Pendência:** P23 (ordem).

### 7.7 T07 · `evaluation_criterion`

**Finalidade:** regra de reconhecimento de um problema esperado. **Origem:** T07 `criterio_avaliacao`; MER E09, R08. **Requisitos:** RQ-16, RQ-27, RQ-32, RN-05.

| Coluna | Lógico | Tipo | NN | Chave | Restrição / regra |
|---|---|---|---|---|---|
| `id` | `id` | `UUID` | Sim | PK | Gerado pela aplicação |
| `expected_issue_id` | `problema_esperado_id` | `UUID` | Sim | FK | → `expected_issue(id)` |
| `rule_definition` | `definicao_regra` | `TEXT` | Sim | — | Estrutura interna: MM-REQ-001 §10 item 6. Não exposta antes do envio (RI-18) |

- **PK:** `pk_evaluation_criterion (id)`.
- **FK:** `fk_evaluation_criterion_expected_issue (expected_issue_id) → expected_issue(id)` — `ON DELETE RESTRICT`, `ON UPDATE NO ACTION`.
- **Índice:** `ix_evaluation_criterion_expected_issue_id` (IX-04). **Pendência:** P19 (mínimo por problema).

### 7.8 T08 · `attempt`

**Finalidade:** envio confirmado e imutável de uma análise sobre uma versão exata (RI-09). **Origem:** T08 `tentativa`; MER E10, R04, R06. **Requisitos:** RQ-09, RQ-10, RQ-14, RQ-15, RQ-28, RQ-44, RQ-46, RQ-47, RN-06, RN-12.

| Coluna | Lógico | Tipo | NN | Chave | Restrição / regra |
|---|---|---|---|---|---|
| `id` | `id` | `UUID` | Sim | PK | Gerado pela aplicação |
| `learner_id` | `aprendiz_id` | `UUID` | Sim | FK | Parte da FK composta → `account(id, account_type)` |
| `account_type` | `tipo_conta` | `VARCHAR(20)` | Sim | FK | `CHECK (account_type = 'LEARNER')` (DLR-02) |
| `challenge_version_id` | `versao_id` | `UUID` | Sim | FK | → `challenge_version(id)`; só versão `CURRENT` de desafio `PUBLISHED` (RI-07 — aplicação) |
| `submitted_at` | `data_hora_envio` | `TIMESTAMPTZ` | Sim | — | Instante do envio (RQ-15) |

- **PK:** `pk_attempt (id)`.
- **CHECK:** `ck_attempt_account_type_learner`.
- **FK:** `fk_attempt_account (learner_id, account_type) → account(id, account_type)` — `ON DELETE NO ACTION` **provisório** (P2/P24); `fk_attempt_challenge_version (challenge_version_id) → challenge_version(id)` — `ON DELETE RESTRICT`. Ambas `ON UPDATE NO ACTION`.
- **Índices:** `ix_attempt_learner_id_submitted_at` (IX-01); `ix_attempt_challenge_version_id` (IX-02).
- A situação da avaliação é derivada da existência de `feedback` (DER-06): não há coluna de status.

### 7.9 T09 · `observation`

**Finalidade:** observação registrada pelo aprendiz em uma tentativa. **Origem:** T09 `observacao`; MER E11, R09. **Requisitos:** RQ-13, RQ-30, RQ-31, RQ-33, RQ-45.

| Coluna | Lógico | Tipo | NN | Chave | Restrição / regra |
|---|---|---|---|---|---|
| `id` | `id` | `UUID` | Sim | PK | Gerado pela aplicação |
| `attempt_id` | `tentativa_id` | `UUID` | Sim | FK | → `attempt(id)` |
| `location` | `localizacao` | `VARCHAR(255)` | Sim | — | Texto livre (RQ-30) |
| `description` | `descricao` | `TEXT` | Sim | — | RQ-13 |
| `justification` | `justificativa` | `TEXT` | Sim | — | RQ-13 (ver DV-01) |

- **PK:** `pk_observation (id)`. Sem UNIQUE de conteúdo: duplicatas preservadas (RQ-33; teste P08).
- **FK:** `fk_observation_attempt (attempt_id) → attempt(id)` — `ON DELETE RESTRICT`, `ON UPDATE NO ACTION`.
- **Índice:** `ix_observation_attempt_id` (IX-05). **Pendência:** P23 (ordem).

### 7.10 T10 · `feedback`

**Finalidade:** resultado de uma avaliação concluída; ausência de linha = avaliação pendente (RQ-47). **Origem:** T10 `feedback`; MER E12, R10. **Requisitos:** RQ-11, RQ-15, RQ-28, RQ-42, RQ-47, RN-03, RN-04.

| Coluna | Lógico | Tipo | NN | Chave | Restrição / regra |
|---|---|---|---|---|---|
| `id` | `id` | `UUID` | Sim | PK | Gerado pela aplicação |
| `attempt_id` | `tentativa_id` | `UUID` | Sim | FK, UQ1 | → `attempt(id)`; no máximo um feedback por tentativa |
| `completed_at` | `data_hora_conclusao` | `TIMESTAMPTZ` | Sim | — | Instante da conclusão |

- **PK:** `pk_feedback (id)`.
- **UNIQUE:** `uq_feedback_attempt_id (attempt_id)` — relação 1:(0,1) (DLR-05, RN-12, RI-10).
- **FK:** `fk_feedback_attempt (attempt_id) → attempt(id)` — `ON DELETE RESTRICT`, `ON UPDATE NO ACTION`.

### 7.11 T11 · `issue_result`

**Finalidade:** resultado de cada problema esperado em um feedback (entidade associativa). **Origem:** T11 `resultado_problema`; MER E13, R11. **Requisitos:** RQ-11, RQ-15, RQ-29, RQ-31, RQ-33, RN-11.

| Coluna | Lógico | Tipo | NN | Chave | Restrição / regra |
|---|---|---|---|---|---|
| `feedback_id` | `feedback_id` | `UUID` | Sim | PK, FK | → `feedback(id)` |
| `expected_issue_id` | `problema_esperado_id` | `UUID` | Sim | PK, FK | → `expected_issue(id)` |
| `recognized` | `reconhecido` | `BOOLEAN` | Sim | — | `TRUE` = SIM, `FALSE` = NAO. Não reconhecidos ficam registrados (RQ-11, RQ-33) |

- **PK:** `pk_issue_result (feedback_id, expected_issue_id)` — garante RQ-29 (DLR-04).
- **FK:** `fk_issue_result_feedback (feedback_id) → feedback(id)`; `fk_issue_result_expected_issue (expected_issue_id) → expected_issue(id)` — ambas `ON DELETE RESTRICT`, `ON UPDATE NO ACTION`.
- **Pendência:** P21 (possível coluna de orientação sobre a justificativa).

### 7.12 T12 · `justification`

**Finalidade:** liga um resultado reconhecido às observações que o fundamentam (N:N). **Origem:** T12 `fundamentacao`; MER R12. **Requisitos:** RQ-29, RQ-33, RN-11.

| Coluna | Lógico | Tipo | NN | Chave | Restrição / regra |
|---|---|---|---|---|---|
| `feedback_id` | `feedback_id` | `UUID` | Sim | PK, FK | Parte da FK composta → `issue_result(feedback_id, expected_issue_id)` |
| `expected_issue_id` | `problema_esperado_id` | `UUID` | Sim | PK, FK | Parte da FK composta → `issue_result` |
| `observation_id` | `observacao_id` | `UUID` | Sim | PK, FK | → `observation(id)` |

- **PK:** `pk_justification (feedback_id, expected_issue_id, observation_id)`.
- **FK:** `fk_justification_issue_result (feedback_id, expected_issue_id) → issue_result(feedback_id, expected_issue_id)`; `fk_justification_observation (observation_id) → observation(id)` — ambas `ON DELETE RESTRICT`, `ON UPDATE NO ACTION`.
- **Pendência:** P20 — se uma observação puder fundamentar no máximo um problema, acrescentar `UNIQUE (observation_id)`. **Não aplicada**; hoje a mesma observação pode fundamentar vários problemas.

## 8. Restrições consolidadas

### 8.1 Chaves primárias (12)

| Tabela | Restrição | Colunas | Tipo |
|---|---|---|---|
| `account` | `pk_account` | `id` | simples |
| `password_recovery_request` | `pk_password_recovery_request` | `id` | simples |
| `account_deletion_request` | `pk_account_deletion_request` | `id` | simples |
| `challenge` | `pk_challenge` | `id` | simples |
| `challenge_version` | `pk_challenge_version` | `id` | simples |
| `expected_issue` | `pk_expected_issue` | `id` | simples |
| `evaluation_criterion` | `pk_evaluation_criterion` | `id` | simples |
| `attempt` | `pk_attempt` | `id` | simples |
| `observation` | `pk_observation` | `id` | simples |
| `feedback` | `pk_feedback` | `id` | simples |
| `issue_result` | `pk_issue_result` | `feedback_id, expected_issue_id` | **composta** (DLR-04) |
| `justification` | `pk_justification` | `feedback_id, expected_issue_id, observation_id` | **composta** (R12) |

### 8.2 UNIQUE (4)

| Tabela | Restrição | Colunas | Origem |
|---|---|---|---|
| `account` | `uq_account_email` | `email` | UQ-1, RI-01 — inferência **P14** |
| `account` | `uq_account_id_account_type` | `id, account_type` | UQ-2, DLR-02 (destino das FKs compostas) |
| `challenge_version` | `uq_challenge_version_challenge_id_version_number` | `challenge_id, version_number` | DLR-03, RI-03 |
| `feedback` | `uq_feedback_attempt_id` | `attempt_id` | DLR-05, RN-12, RI-10 |

Observação: `uq_account_id_account_type` é tecnicamente "redundante" em unicidade (o `id` já é único), mas é **obrigatória**: o PostgreSQL só aceita uma FK que referencie colunas cobertas por PK ou UNIQUE.

### 8.3 CHECK (8)

| Tabela | Restrição | Expressão | Origem |
|---|---|---|---|
| `account` | `ck_account_account_type` | `account_type IN ('LEARNER','ADMINISTRATOR')` | RI-02, DLR-01, RT-08 |
| `account` | `ck_account_display_name_by_type` | `(LEARNER AND display_name IS NOT NULL) OR (ADMINISTRATOR AND display_name IS NULL)` | DLR-02 (condicional); sujeita a P2 |
| `account_deletion_request` | `ck_account_deletion_request_account_type_learner` | `account_type = 'LEARNER'` | DLR-02 (domínio fixo) |
| `attempt` | `ck_attempt_account_type_learner` | `account_type = 'LEARNER'` | DLR-02 (domínio fixo) |
| `challenge` | `ck_challenge_status` | `status IN ('UNPUBLISHED','PUBLISHED','ARCHIVED')` | RI-14 |
| `challenge_version` | `ck_challenge_version_status` | `status IN ('DRAFT','CURRENT','SUPERSEDED')` | RI-14 |
| `challenge_version` | `ck_challenge_version_difficulty` | `difficulty IN ('BEGINNER','INTERMEDIATE','ADVANCED')` | RQ-06, RI-14 |
| `challenge_version` | `ck_challenge_version_category` | `category IN (5 valores — §6.3)` | RQ-07, RI-14 |

O domínio binário `reconhecido` não precisa de CHECK: o tipo `BOOLEAN` já restringe os valores (teste N25).

### 8.4 Referências exclusivas a aprendizes (DLR-02)

A FK composta `(learner_id, account_type) → account(id, account_type)` garante apenas que **o par existe** em `account`. Como um administrador também tem um par válido (`<id_admin>`, `'ADMINISTRATOR'`), a FK sozinha **aceitaria** uma tentativa de administrador. Por isso cada tabela tem também `CHECK (account_type = 'LEARNER')`. Juntas, as duas restrições garantem: "a conta existe **e** é de aprendiz".

[Fato] Isso foi demonstrado no banco de testes: com o CHECK, a inserção é recusada (N09, `23514`); removendo o CHECK dentro de uma transação desfeita, a mesma inserção é **aceita** (evidências, etapa 5).

Efeito adicional verificado: como as FKs referenciam `account_type`, o banco também impede mudar o tipo de uma conta que já tenha tentativas ou solicitações (N13). Isso reforça a DLR-07, mas não a substitui: uma conta sem referências ainda poderia ter o tipo alterado, então a imutabilidade continua sendo regra da aplicação.

### 8.5 Unicidade condicional — no máximo uma versão `CURRENT` por desafio (RI-04)

**Implementação:** `CREATE UNIQUE INDEX ux_challenge_version_one_current_per_challenge ON challenge_version (challenge_id) WHERE status = 'CURRENT';`

**Avaliação de viabilidade** (exigida pela solicitação, pois a regra envolve várias linhas):

- A regra compara linhas **da mesma tabela** e só exige unicidade de `challenge_id` entre as linhas `CURRENT`. Um índice único parcial garante isso de forma declarativa, inclusive sob concorrência — algo que um `CHECK` (que só enxerga a própria linha) ou uma verificação na aplicação (sujeita a condição de corrida) não garantem.
- **Consequência para a aplicação:** índices únicos não podem ser adiados (*deferrable*). Ao publicar uma nova versão, a aplicação deve, na mesma transação, **primeiro** marcar a versão atual como `SUPERSEDED` e **depois** promover a nova a `CURRENT` (teste P11). A ordem inversa é recusada (N19).
- **O que este índice não garante:** que um desafio `PUBLISHED` tenha exatamente uma `CURRENT` (mínimo — RI-06, envolve `challenge`), nem regras do ciclo de vida ainda abertas (P16). Classificadas em §10.
- [Proposta DFP-03] O MM-MOD-007 §10 deixou RI-04 como "Modelo físico ou aplicação". Este documento escolhe o modelo físico; a decisão precisa de confirmação.

### 8.6 Chaves estrangeiras e ações referenciais (13)

| # | Tabela | Restrição | Colunas → referência | Ref. | ON DELETE | ON UPDATE | Origem |
|---|---|---|---|---|---|---|---|
| L04 | `password_recovery_request` | `fk_password_recovery_request_account` | `account_id` → `account(id)` | PK | `NO ACTION`* | `NO ACTION` | R02 |
| L05 | `account_deletion_request` | `fk_account_deletion_request_account` | `learner_id, account_type` → `account(id, account_type)` | UQ | `NO ACTION`* | `NO ACTION` | R03 |
| L06 | `attempt` | `fk_attempt_account` | `learner_id, account_type` → `account(id, account_type)` | UQ | `NO ACTION`* | `NO ACTION` | R04 |
| L01 | `challenge_version` | `fk_challenge_version_challenge` | `challenge_id` → `challenge(id)` | PK | `RESTRICT` | `NO ACTION` | R05 |
| L02 | `expected_issue` | `fk_expected_issue_challenge_version` | `challenge_version_id` → `challenge_version(id)` | PK | `RESTRICT` | `NO ACTION` | R07 |
| L03 | `evaluation_criterion` | `fk_evaluation_criterion_expected_issue` | `expected_issue_id` → `expected_issue(id)` | PK | `RESTRICT` | `NO ACTION` | R08 |
| L07 | `attempt` | `fk_attempt_challenge_version` | `challenge_version_id` → `challenge_version(id)` | PK | `RESTRICT` | `NO ACTION` | R06 |
| L08 | `observation` | `fk_observation_attempt` | `attempt_id` → `attempt(id)` | PK | `RESTRICT` | `NO ACTION` | R09 |
| L09 | `feedback` | `fk_feedback_attempt` | `attempt_id` → `attempt(id)` | PK | `RESTRICT` | `NO ACTION` | R10 |
| L10 | `issue_result` | `fk_issue_result_feedback` | `feedback_id` → `feedback(id)` | PK | `RESTRICT` | `NO ACTION` | R11 |
| L11 | `issue_result` | `fk_issue_result_expected_issue` | `expected_issue_id` → `expected_issue(id)` | PK | `RESTRICT` | `NO ACTION` | R11 |
| L12 | `justification` | `fk_justification_issue_result` | `feedback_id, expected_issue_id` → `issue_result(...)` | PK | `RESTRICT` | `NO ACTION` | R12 |
| L13 | `justification` | `fk_justification_observation` | `observation_id` → `observation(id)` | PK | `RESTRICT` | `NO ACTION` | R12 |

\* **Estado provisório, não decisão.** As três FKs que referenciam `account` não têm ação definida (DLR-08, DF-10; P2 e P24). Como o PostgreSQL exige algum comportamento, o script declara explicitamente `NO ACTION`, que é o padrão do banco e o mais conservador: **recusa** a exclusão de uma conta referenciada, sem apagar nem anular dados (N37, N38). Mudar depois é um `ALTER TABLE ... DROP/ADD CONSTRAINT`, sem alterar colunas [Proposta DFP-05].

**`RESTRICT` × `NO ACTION`.** Ambos recusam a exclusão de uma linha referenciada. A diferença é o momento: `RESTRICT` verifica imediatamente; `NO ACTION` verifica ao fim do comando (e poderia ser adiado se a FK fosse *deferrable*, o que não é o caso). DLR-08 pediu `RESTRICT` para as históricas, e assim foi feito.

**`ON UPDATE NO ACTION`** [Proposta DFP-04] em todas as FKs: o MM-MOD-007 não definiu ação de atualização porque as chaves são artificiais e estáveis. `NO ACTION` recusa qualquer alteração de chave referenciada que deixe órfãos — nenhuma propagação em cascata.

**Nenhuma FK usa `CASCADE` ou `SET NULL`** [Fato — verificado no catálogo].

## 9. Índices

**Regra do PostgreSQL:** PK e UNIQUE criam índices automaticamente (16 índices: 12 de PK + 4 de UNIQUE). **FKs não criam índices** — a coluna de FK fica sem índice a menos que seja a primeira coluna de uma PK/UNIQUE. Sem índice, consultas "filhos de um pai" e a própria verificação da FK ao excluir o pai fazem varredura da tabela inteira.

### 9.1 Índices adicionais criados (6 + 1 único parcial)

| ID | Índice | Colunas | Consulta / caso de uso atendido |
|---|---|---|---|
| IX-01 | `ix_attempt_learner_id_submitted_at` | `attempt (learner_id, submitted_at DESC)` | Histórico do aprendiz e feedback mais recente por desafio (RQ-15); status pessoal "Já analisado" e indicador "Nova versão disponível" no catálogo (RQ-05, RQ-50, RQ-51) — A8, C1. Também cobre a verificação da FK composta (`learner_id` é a coluna inicial) |
| IX-02 | `ix_attempt_challenge_version_id` | `attempt (challenge_version_id)` | Tentativas por versão: saber se uma versão já recebeu tentativa (RI-08, P17) e verificação do `RESTRICT` ao excluir versão |
| IX-03 | `ix_expected_issue_challenge_version_id` | `expected_issue (challenge_version_id)` | Carregar os problemas de uma versão para avaliar (A7), exibir feedback (A8) e conferir completude na publicação (AD3–AD6) |
| IX-04 | `ix_evaluation_criterion_expected_issue_id` | `evaluation_criterion (expected_issue_id)` | Carregar os critérios de cada problema no motor de avaliação (A7, RQ-32) |
| IX-05 | `ix_observation_attempt_id` | `observation (attempt_id)` | Carregar as observações de uma tentativa para avaliar e exibir o feedback (A7, A8) |
| IX-06 | `ix_password_recovery_request_account_id_requested_at` | `password_recovery_request (account_id, requested_at DESC)` | Solicitações recentes de uma conta, base para limitar abusos (RQ-02; MM-REQ-001 §10) e para invalidar/consultar solicitações (P15, P22) |
| — | `ux_challenge_version_one_current_per_challenge` | `challenge_version (challenge_id) WHERE status = 'CURRENT'` | Integridade RI-04 (§8.5). Benefício secundário: localiza diretamente a versão atual de cada desafio no catálogo (C1) |

Total no banco: 23 índices (16 automáticos + 7 adicionais) [Fato].

### 9.2 Índices avaliados e **não** criados

| Candidato | Motivo para não criar agora |
|---|---|
| `challenge_version (difficulty, category)` | O catálogo filtra apenas versões `CURRENT` de desafios publicados — um conjunto pequeno no MVP. Domínios com 3 e 5 valores têm baixa seletividade; o planejador tende a não usar o índice. Reavaliar com volume real (MM-REQ-001 §10: metas de desempenho adiadas) |
| `challenge (status)` | 3 valores; tabela pequena; a consulta do catálogo parte das versões `CURRENT` (já indexadas pelo índice parcial) |
| Busca textual em `title`/`description` (RQ-23) | `ILIKE '%termo%'` não usa índice B-tree. Exigiria extensão (`pg_trgm`) ou busca *full-text* — decisão de arquitetura, não do modelo físico |
| `feedback (attempt_id)` | Já coberto por `uq_feedback_attempt_id` |
| `challenge_version (challenge_id)` | Já coberto pela UNIQUE `(challenge_id, version_number)` (coluna inicial) |
| `issue_result (feedback_id)`, `justification (feedback_id, expected_issue_id)` | Já cobertos pelas PKs compostas (colunas iniciais) |
| `issue_result (expected_issue_id)` | Só serviria à verificação do `RESTRICT` ao excluir problema esperado — operação que não deve ocorrer (RI-13). Nenhuma consulta de caso de uso parte do problema para os resultados no MVP |
| `justification (observation_id)` | Idem: só verificação de `RESTRICT` (exclusão de observação é proibida — RI-09/RI-13). Se P20 criar `UNIQUE (observation_id)`, o índice surge automaticamente |
| `account_deletion_request (learner_id)` | Volume muito baixo; consultas dependem de P2/P24 (situação e unicidade ainda indefinidas) |
| `account (email)` | Já coberto por `uq_account_email` (login e recuperação por e-mail) |

## 10. Regras complementares e responsabilidades da aplicação

Classificação final de cada regra do MM-MOD-007 §10 e do MER.

| Regra | Descrição | Classificação no MM-MOD-008 | Mecanismo |
|---|---|---|---|
| RI-01 / P14 | E-mail único | **Restrição física** | `uq_account_email` (sensível a maiúsculas — LF-03) |
| RI-02 / RT-08 | Domínio do tipo de conta | **Restrição física** | `ck_account_account_type` |
| DLR-02 (condicional) | `display_name` × tipo | **Restrição física** | `ck_account_display_name_by_type` |
| DLR-02 (domínio fixo) | Referências só a aprendizes | **Restrição física** | FK composta + `ck_*_account_type_learner` (§8.4) |
| DLR-07 | Tipo de conta imutável | **Aplicação** (reforço parcial do banco) | FK composta bloqueia mudança em conta referenciada (N13) |
| RI-03 (unicidade) | Número único no desafio | **Restrição física** | `uq_challenge_version_challenge_id_version_number` |
| RI-03 (crescente) | Número crescente | **Aplicação** | Depende de outras linhas e da ordem de criação |
| RI-04 | No máximo uma `CURRENT` por desafio | **Restrição física** (DFP-03) | Índice único parcial (§8.5) |
| RI-05 | Completude para publicar (inclui ≥ 1 problema completo) | **Aplicação** | Envolve outras tabelas; parte de linha única avaliada como DFP-10 (não aplicada) |
| RI-06 | Coerência situação do desafio × versões | **Aplicação** | Envolve duas tabelas (P16) |
| RI-07 | Tentativa só em versão `CURRENT` de desafio `PUBLISHED` | **Aplicação** | Envolve três tabelas e o instante do envio |
| RI-08 | Alteração semântica após a primeira tentativa → nova versão | **Aplicação** | Fluxo (P17); IX-02 apoia a consulta |
| RI-09 | Imutabilidade de tentativa, observação, feedback, resultado e fundamentação | **Aplicação** | O banco impede exclusão (RESTRICT), mas não `UPDATE`. *Triggers* ou permissões ficam para a arquitetura (LF-07) |
| RI-10 | Máximo um feedback; falha não cria; reprocessamento não duplica | **Física + aplicação** | `uq_feedback_attempt_id` garante o máximo; o resto é fluxo |
| RI-11 | Resultados exatamente dos problemas da versão analisada | **Aplicação** | Envolve quatro tabelas |
| RI-12 | Fundamentação só com observações da mesma tentativa e resultados reconhecidos | **Aplicação** | Envolve várias tabelas |
| RI-13 | Sem exclusão de registros históricos | **Física + aplicação** | 10 FKs `RESTRICT`; a aplicação não oferece exclusão |
| RI-14 | Domínios de situação, dificuldade, categoria | **Restrição física** | 4 CHECK |
| RI-15 | Uso único da solicitação de recuperação | **Aplicação** | Fluxo (P15, P22) |
| RI-16 a RI-18 | Sessões, testes de avaliação, não exposição de solução/critérios | **Aplicação** | Comportamento |
| Mínimos (1,n) | ≥ 1 versão por desafio; ≥ 1 resultado por feedback | **Aplicação** | FK não garante o mínimo do lado N |
| DF-05 | UUID na versão 4 | **Aplicação** | `UUID.randomUUID()`; o tipo `UUID` não verifica a versão |
| RQ-29 | Problema contado no máximo uma vez | **Restrição física** | `pk_issue_result` |
| RQ-33 | Observações duplicadas preservadas | **Restrição física (ausência deliberada)** | Nenhuma UNIQUE de conteúdo em `observation` |

## 11. Limitações físicas decorrentes de pendências

Para cada pendência que impede uma decisão física: limitação · decisão pendente · impacto no banco · alternativa técnica futura.

| ID | Pendência | Limitação atual | Impacto no banco | Alternativa técnica a considerar depois |
|---|---|---|---|---|
| LF-01 | **P2, P24** — exclusão, anonimização e retenção | Ação `ON DELETE` das 3 FKs para `account` indefinida | `NO ACTION` provisório: excluir conta referenciada é recusado. Anonimizar `display_name` para nulo violaria `ck_account_display_name_by_type`; anonimizar `email` exige valor único | Manter a conta e anonimizar valores (pseudônimo único no e-mail, nome genérico) **ou** permitir `learner_id` nulo com `SET NULL` (alteraria a obrigatoriedade lógica) **ou** coluna de marcação de anonimização + ajuste do CHECK. Qualquer opção exige revisar MM-MOD-007 |
| LF-02 | **P2** — situação/unicidade da solicitação de exclusão | Sem coluna de situação e sem UNIQUE | Um aprendiz pode ter várias solicitações | Coluna `status` + CHECK; índice único parcial por aprendiz para solicitações abertas |
| LF-03 | **P14** — unicidade do e-mail | UNIQUE implementada como no lógico, porém **sensível a maiúsculas/minúsculas** no PostgreSQL: `Igor@x.com` e `igor@x.com` seriam contas diferentes | Risco de contas duplicadas se a aplicação não normalizar | Normalizar o e-mail na aplicação (minúsculas) **ou** índice único em `lower(email)` **ou** extensão `citext`. Decidir junto com a formalização da P14 |
| LF-04 | **P15, P22** — validade e convivência das solicitações de recuperação | Sem expiração, sem invalidação e sem o valor do mecanismo (token) | Validade e "uso único" ficam só na aplicação | Colunas `expires_at` (`TIMESTAMPTZ`), `invalidated_at` e hash do token com UNIQUE; índice parcial para solicitações ativas |
| LF-05 | **P16, P17** — ciclo de vida das versões | Rascunhos simultâneos, versões de desafio arquivado e "após a primeira tentativa" indefinidos | Só RI-04 é garantida no banco | Índice único parcial para um único `DRAFT` por desafio (se P16 decidir assim); CHECKs adicionais de transição ficam na aplicação |
| LF-06 | **P18** — `problem_statement` e `changes` | Opcionais | Nenhuma CHECK de completude pode incluí-los | Incluir nas regras de completude (DFP-10) após a decisão |
| LF-07 | **RI-09** (sem pendência numerada) — imutabilidade | O banco impede exclusão, não `UPDATE` | Uma alteração indevida por código ou acesso direto seria aceita | Na arquitetura: permissões de banco (`REVOKE UPDATE`) ou *trigger* de bloqueio |
| LF-08 | **P19** — mínimo de critérios por problema | (0,n) | Problema sem critério é aceito | Verificação na publicação (aplicação) |
| LF-09 | **P20** — observação × vários problemas | Sem UNIQUE em `observation_id` | Uma observação pode fundamentar vários problemas | `ALTER TABLE justification ADD CONSTRAINT uq_justification_observation_id UNIQUE (observation_id)` — sem mudar colunas |
| LF-10 | **P21** — orientação sobre justificativa | Sem coluna | — | Possível coluna `TEXT` em `issue_result` |
| LF-11 | **P23** — ordenação | Sem coluna de posição | Ordem só por critério implícito (ex.: inserção) — não garantida em SQL | Coluna `position INTEGER` + UNIQUE `(challenge_version_id, position)` / `(attempt_id, position)` |
| LF-12 | MM-REQ-001 §10 — parâmetros adiados | Sessões, contador de falhas de login (P10), idempotência do envio (RQ-44), estrutura dos critérios | Nada modelado | Tratar na arquitetura; podem gerar tabelas novas |

## 12. Divergências e observações encontradas

Nenhuma divergência impede a transformação. Nenhuma alteração foi feita no MM-MOD-007.

| ID | Tipo | Descrição | Impacto | Encaminhamento |
|---|---|---|---|---|
| DV-01 | Nomenclatura | A tabela `fundamentacao` recebeu o nome indicado `justification`, que **coincide** com a coluna `observation.justification` (de `justificativa`). São conceitos distintos: a coluna é o texto do aprendiz; a tabela é a ligação resultado ↔ observação. P21 também fala em "justificativa" | Nenhum erro técnico, mas risco de confusão em consultas, entidades JPA e conversas | **Decisão do Igor:** manter `justification` ou renomear a tabela (ex.: `supporting_observation`, `issue_result_observation`). Renomear agora custa só o script e este documento |
| DV-02 | Tradução de domínio | DLR-06 definiu `SIM`/`NAO` como valores lógicos de `reconhecido`; DF-07 manda `BOOLEAN` para binários | Fisicamente vira `BOOLEAN` (`TRUE`/`FALSE`), sem CHECK. Significado preservado | Correspondência registrada em §6.3. Sem alteração do MM-MOD-007 |
| DV-03 | Lacuna do lógico | MM-MOD-007 deixou ações de exclusão (3 FKs) e de atualização (13 FKs) "não definidas"; o SGBD sempre aplica alguma | Declarado `NO ACTION` (padrão) | DFP-04, DFP-05 |
| DV-04 | Lacuna do lógico | O MM-MOD-007 não define tamanhos de texto (DLR-09: "tipo de campo vazio") e o MM-REQ-001 não define limites | Tamanhos de `VARCHAR(n)` escolhidos aqui | DFP-02 |
| DV-05 | Documental | MM-MOD-007 (documento) e MM-MOD-006 estão pendentes de aprovação; `docs/00-estado-do-projeto.md` (13/11/2026) desatualizado | Se a aprovação mudar algo, o MM-MOD-008 deve ser revisado | Manter registrado; atualizar o estado do projeto somente com aprovação do Igor |
| DV-06 | Sem divergência | Conferência coluna a coluna entre o MM-MOD-007 §6–§7, as evidências do brModelo e o catálogo do PostgreSQL: mesmas 57 colunas, mesma nulidade, mesmas chaves | — | — |

## 13. Decisões adicionais que exigem aprovação

Escolhas técnicas que o MM-MOD-008 precisou fazer para gerar um DDL executável, mas que **não** estavam cobertas por DF-01 a DF-10. Estão aplicadas no script (exceto as marcadas como "não aplicada") e podem ser trocadas sem reestruturar o modelo.

| ID | Proposta | Situação | Alternativas |
|---|---|---|---|
| DFP-01 | Convenção de nomes das restrições: `pk_`, `uq_`, `fk_`, `ck_`, `ix_`, `ux_` | Aplicada | Nomes gerados pelo PostgreSQL (menos legíveis nas mensagens de erro) |
| DFP-02 | Tamanhos: `email VARCHAR(254)` (limite prático de endereço, RFC 5321); `password_hash VARCHAR(255)` (folga para bcrypt/Argon2 — algoritmo na arquitetura); `display_name VARCHAR(50)`; `title VARCHAR(150)`; `description VARCHAR(500)` (descrição curta do catálogo); `reference_location` e `location VARCHAR(255)`; domínios `VARCHAR(20)` (categoria `VARCHAR(40)`) | Aplicada | Outros limites; ou `TEXT` + `CHECK (char_length(...) <= n)`. **A aplicação deve validar os mesmos limites** para dar mensagem amigável em vez de erro do banco |
| DFP-03 | RI-04 no banco por índice único parcial | Aplicada | Somente na aplicação (sem proteção contra concorrência) |
| DFP-04 | `ON UPDATE NO ACTION` explícito em todas as FKs | Aplicada | `ON UPDATE RESTRICT` (efeito prático igual, pois as chaves não mudam) |
| DFP-05 | `ON DELETE NO ACTION` **provisório** nas 3 FKs para `account` até P2/P24 | Aplicada | Omitir a cláusula (mesmo efeito, menos explícito) |
| DFP-06 | Traduções de nomes de colunas da §6.2 (`learner_id`, `account_type`, `challenge_version_id`, `problem_statement`, `changes`, `*_at` etc.) | Aplicada | Traduções literais (`learner_id` → `apprentice_id`, `versao_id` → `version_id`) |
| DFP-07 | `version_number INTEGER` | Aplicada | `SMALLINT` (economia irrelevante) |
| DFP-08 | `CHECK (version_number > 0)` | **Não aplicada** — o lógico não define o valor inicial | Aplicar se o Igor confirmar que a numeração começa em 1 |
| DFP-09 | `CHECK` contra textos em branco (`btrim(col) <> ''`) em colunas obrigatórias (`email`, `display_name`, `location`, `description`, `justification`, `rule_definition`) | **Não aplicada** — não consta do lógico | Validação só na aplicação |
| DFP-10 | `CHECK` de completude de linha única: versões `CURRENT`/`SUPERSEDED` com título, descrição, dificuldade, categoria, contexto, código, solução e explicação preenchidos (parte de RI-05) | **Não aplicada** — depende de P16 (uma `SUPERSEDED` sempre foi publicada?) e P18 | Manter tudo na aplicação, como no MM-MOD-007 §10 |
| DFP-11 | Decisão sobre DV-01 (nome da tabela `justification`) | Pendente | Ver DV-01 |
| DFP-12 | Decisão sobre LF-03 (e-mail sem distinção de maiúsculas) | Pendente — vinculada à P14 | Ver LF-03 |

## 14. Rastreabilidade

| Tabela física | MM-MOD-007 | MM-MOD-006 | Requisitos e regras (MM-REQ-001) | Casos de uso |
|---|---|---|---|---|
| `account` | T01 `conta` | E01, E02, E03; R01 | RQ-01 a RQ-04, RQ-25, RN-01, RN-02, RN-06, RN-14, RNF-01 a RNF-03 | V3, V4, A1–A4, A7, A8, AD1 |
| `password_recovery_request` | T02 | E04; R02 | RQ-02, RN-14 | V4 |
| `account_deletion_request` | T03 | E05; R03 | RQ-40, RNF-07 | A4 |
| `challenge` | T04 | E06 | RQ-19, RQ-26, RQ-36, RQ-39, RN-08, RN-09 | C1, AD2, AD6–AD8 |
| `challenge_version` | T05 | E07; R05 | RQ-05 a RQ-08, RQ-12, RQ-16 a RQ-18, RQ-23, RQ-27, RQ-35 a RQ-37, RQ-51, RQ-52, RN-10, RNF-04, RNF-05 | C1, C2, AD2–AD6, A7, A8 |
| `expected_issue` | T06 | E08; R07 | RQ-11, RQ-16, RQ-17, RQ-29 | AD2–AD4, A7, A8 |
| `evaluation_criterion` | T07 | E09; R08 | RQ-16, RQ-27, RQ-32, RN-05 | AD2–AD5, A7 |
| `attempt` | T08 | E10; R04, R06 | RQ-09, RQ-10, RQ-14, RQ-15, RQ-28, RQ-44, RQ-46, RQ-47, RN-06, RN-12 | A7, A8 |
| `observation` | T09 | E11; R09 | RQ-13, RQ-30, RQ-31, RQ-33, RQ-45 | A7, A8 |
| `feedback` | T10 | E12; R10 | RQ-11, RQ-15, RQ-28, RQ-42, RQ-47, RN-03, RN-04 | A7, A8 |
| `issue_result` | T11 | E13; R11 | RQ-11, RQ-15, RQ-29, RQ-31, RQ-33, RN-11 | A7, A8 |
| `justification` | T12 | R12 | RQ-29, RQ-33, RN-11 | A7, A8 |

**Rastreabilidade das restrições:** cada restrição do script traz, em comentário, a regra de origem (DLR, RI, RQ). As decisões DLR-01 a DLR-08 estão refletidas em: DLR-01 → `account` + `ck_account_account_type`; DLR-02 → UQ-2, FKs compostas, 2 CHECK de domínio fixo e CHECK condicional; DLR-03 → `pk_challenge_version` + UNIQUE; DLR-04 → `pk_issue_result`; DLR-05 → `uq_feedback_attempt_id`; DLR-06 → traduzida pela §6 (nomes em inglês substituem os do lógico no banco); DLR-07 → aplicação (§10); DLR-08 → 10 `RESTRICT` + 3 provisórias. DLR-09 é notação do brModelo, sem efeito físico.

**Cobertura:** 12 de 12 tabelas, 57 de 57 colunas, 12 de 12 PKs, 4 de 4 UNIQUE, 13 de 13 FKs (13 ligações L01–L13 do MM-MOD-007 §8). Nenhum elemento sem origem no MM-MOD-007 foi criado; os únicos objetos novos são os índices (§9), que não alteram o esquema lógico.

## 15. Pendências preservadas

Nenhuma resolvida por este documento. Impacto físico detalhado em §11.

| ID | Questão | Onde afeta o modelo físico |
|---|---|---|
| P2 | Exclusão, anonimização e retenção | 3 FKs para `account` (provisórias); `ck_account_display_name_by_type`; `email` único; `account_deletion_request` (LF-01, LF-02) |
| P10 | Restrição temporária de login | Nada modelado (LF-12) |
| P12 | Regras de validação de senha | Sem impacto (só o hash é armazenado) |
| P14 | Unicidade do e-mail | `uq_account_email`; sensibilidade a maiúsculas (LF-03) |
| P15 | Validade da recuperação | Possíveis colunas em `password_recovery_request` (LF-04) |
| P16 | Ciclo de vida das versões | Restrições além da RI-04 (LF-05); DFP-10 |
| P17 | "Após a primeira tentativa" | Regra RI-08 (aplicação); IX-02 apoia |
| P18 | `problem_statement` e `changes` para publicar | Completude (LF-06) |
| P19 | Mínimo de critérios por problema | Aplicação (LF-08) |
| P20 | Observação em vários problemas | Possível `UNIQUE (observation_id)` (LF-09) |
| P21 | Orientação sobre justificativa | Possível coluna em `issue_result` (LF-10) |
| P22 | Várias solicitações de recuperação ativas | Possível situação/invalidação (LF-04) |
| P23 | Ordenação | Possível coluna de posição (LF-11) |
| P24 | Retenção das solicitações | Ações das FKs para `account` (LF-01) |
| MM-REQ-001 §10 | Parâmetros adiados | Fora do modelo físico (LF-12) |
| Documental | Aprovações pendentes (MM-MOD-006, MM-MOD-007 e outros); estado do projeto desatualizado | DV-05 |

## 16. Validação técnica

### 16.1 Ambiente

[Fato] Validação executada em 24/11/2026 em **PostgreSQL 16.15**, em um *cluster* temporário criado apenas para este teste, no ambiente de trabalho do Claude (não no computador do Igor), com um banco descartável (`mm008_test`). **Nenhum banco existente foi alterado.** Saída completa em `MM-MOD-008_evidencias_validacao.txt`.

- Script validado: `MM-MOD-008_Modelo_Fisico.sql` — SHA-256 `d5fb8890cf2ac3a91b8a242715e9bfcd13cd9b5d033fec60c521a3cdb77ad5a5`.
- Testes: `MM-MOD-008_testes_validacao.sql` — SHA-256 `60c8c798a3917541dec0d35661a8ed707cb3c95a4ff53af02a0fc58c4c9950ee`.

### 16.2 Etapas executadas

1. **DDL em banco vazio** com `psql -v ON_ERROR_STOP=1`: 12 `CREATE TABLE`, 7 `CREATE INDEX`, `COMMIT`; código de saída 0.
2. **Reexecução no mesmo banco**: falhou no primeiro `CREATE TABLE` (`relation "account" already exists`), código 3, transação desfeita — comprova que o script **não oculta erros de estrutura** e é destinado à criação inicial.
3. **Conferência pelo catálogo** (`pg_constraint`, `pg_attribute`, `information_schema`, `pg_indexes`).
4. **Testes positivos e negativos**: 11 positivos e 38 negativos; cada negativo confere o **SQLSTATE** esperado. Executados dentro de uma transação desfeita.
5. **Prova complementar da DLR-02**: sem o CHECK, a FK composta aceita um administrador.
6. **Verificação do próprio teste**: o mecanismo marca como FALHOU um comando aceito indevidamente e um erro com SQLSTATE diferente do esperado.

### 16.3 Critérios e resultados

| # | Critério | Resultado |
|---|---|---|
| 1 | Criação das 12 tabelas | Atende — 12 tabelas |
| 2 | Existência de todas as colunas | Atende — 57 colunas, mesma ordem do lógico |
| 3 | Tipos de dados | Atende — 24 `UUID`, 14 `VARCHAR`, 12 `TEXT`, 5 `TIMESTAMPTZ`, 1 `BOOLEAN`, 1 `INTEGER` |
| 4 | `NOT NULL` | Atende — 41 `NOT NULL`, 16 opcionais (igual ao MM-MOD-007) |
| 5 | PKs simples e compostas | Atende — 12 PKs (2 compostas) |
| 6 | UNIQUE | Atende — 4 UNIQUE + 1 índice único parcial |
| 7 | FKs simples e compostas | Atende — 13 FKs (3 compostas) |
| 8 | CHECK | Atende — 8 CHECK |
| 9 | Ações referenciais | Atende — 10 `ON DELETE RESTRICT`, 3 `NO ACTION` provisórias; 13 `ON UPDATE NO ACTION`; 0 `CASCADE`/`SET NULL` |
| 10 | Índices | Atende — 23 (16 automáticos + 7 adicionais), sem duplicatas |
| 11 | Ordem de dependências | Atende — criação em ordem válida sem `ALTER TABLE` posterior |
| 12 | Compatibilidade das referências UUID | Atende — 16 pares coluna-FK × coluna-referenciada, todos com tipo idêntico |
| 13 | Sem ENUM e sem DEFAULT | Atende — 0 e 0 |
| 14 | Testes negativos | Atende — 38/38 recusados com o SQLSTATE esperado |
| 15 | Testes positivos | Atende — 11/11 aceitos |
| 16 | Sem alterações do esquema lógico | Atende — DV-06 |

### 16.4 Testes negativos executados (resumo)

| Grupo | Testes | Restrições comprovadas |
|---|---|---|
| Conta | N01–N08 | Domínio do tipo; `display_name` condicional (2 casos); e-mail único; `NOT NULL`; ausência de DEFAULT no `id`; UUID inválido; limite do `VARCHAR(254)` |
| Referências a aprendiz | N09–N13 | CHECK `LEARNER` em `attempt` e `account_deletion_request`; FK composta recusa administrador com tipo falso; mudança de tipo de conta referenciada bloqueada |
| Desafio e versão | N14–N20 | Domínios de situação (2), dificuldade e categoria (inclusive valor lógico em português); UNIQUE de versão; RI-04; FK |
| Tentativa e avaliação | N21–N29 | FK de versão; `NOT NULL` de data; um feedback por tentativa; PK de `issue_result` (RQ-29); `BOOLEAN` recusa `'SIM'`; `NOT NULL`; FK composta e PK de `justification`; FK de observação |
| Exclusões | N30–N38 | 7 `RESTRICT` históricos e 2 `NO ACTION` provisórios para `account` |

### 16.5 O que **não** foi validado

- Execução no computador do Igor ou na versão do PostgreSQL que será usada no projeto (definição de arquitetura). O script usa apenas recursos padrão disponíveis em versões suportadas do PostgreSQL.
- Desempenho dos índices com volume real (sem dados representativos; metas adiadas — MM-REQ-001 §10).
- Regras classificadas como responsabilidade da aplicação (§10).

## 17. Diagrama físico

![MM-MOD-008 — diagrama físico gerado a partir do catálogo do PostgreSQL](MM-MOD-008_Diagrama_Fisico.png)

**Como foi gerado:** o diagrama é produzido por um script a partir do **catálogo do banco de testes** depois da execução do DDL validado (Graphviz). Assim, tabelas, colunas, tipos, nulidade e restrições mostrados são exatamente os que o PostgreSQL criou. Arquivos: `.png` (prévia), `.svg` (ampliável sem perda) e `.dot` (fonte). No PDF, o mesmo grafo é impresso em disposição vertical (Graphviz `rankdir=TB`), para caber em uma página; o conteúdo é idêntico.

**Como ler:** cabeçalho marrom = contas; verde = tentativa e avaliação; azul = conteúdo dos desafios. Cada linha mostra coluna, tipo, `NN` e marcadores `PK`, `FK`, `UQn`. O rodapé de cada tabela lista UNIQUE, CHECK e índices. Cada linha de ligação traz o nome da FK, as colunas, a ação `ON DELETE` e a cardinalidade (lado referenciado : lado da FK), igual ao MM-MOD-007 §8.

**Limitações:** (1) nas FKs compostas, a linha parte da **primeira** coluna da chave — as demais colunas estão escritas no rótulo e marcadas como `FK` na tabela; (2) o diagrama não mostra as expressões dos CHECK nem a condição do índice parcial (estão em §8 e no script); (3) não substitui o diagrama lógico aprovado (MM-MOD-007), que continua sendo a referência conceitual-relacional; o diagrama físico é uma **visão de implementação** do mesmo modelo.

## 18. Critérios de aceitação do MM-MOD-008

O documento pode ser aprovado quando o Igor confirmar:

1. Que a correspondência de nomes (§6) e de domínios (§6.3) está correta.
2. As propostas DFP-01 a DFP-07 (aplicadas) — ou indicar alterações.
3. A decisão de DV-01 (nome da tabela `justification`).
4. Que as propostas não aplicadas (DFP-08 a DFP-10) devem continuar fora do script.
5. Que as limitações de §11 estão corretamente vinculadas às pendências.

## 19. Histórico de versões

| Versão | Data | Descrição | Status |
|---|---|---|---|
| 1.0 | 24/11/2026 | Transformação do MM-MOD-007 v1.0 em modelo físico PostgreSQL: 12 tabelas, 57 colunas, DF-01 a DF-10 aplicadas, 8 CHECK, RI-04 por índice único parcial, 6 índices adicionais, DDL validado em PostgreSQL 16 com 11 testes positivos e 38 negativos, diagrama físico gerado do catálogo, pendências e propostas registradas. | Elaborado — pendente de aprovação |
