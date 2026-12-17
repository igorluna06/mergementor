# MM-MOD-007 — Modelo Lógico Relacional

| Campo | Valor |
|---|---|
| Identificador | MM-MOD-007 |
| Versão | 1.0 |
| Status | Elaborado. Modelo lógico validado pelo Igor em 24/11/2026 (Etapa B). Documento pendente de aprovação. |
| Fase | 3. Modelagem |
| Data | 24/11/2026 |
| Autor | Igor (com apoio do Claude como mentor) |
| Localização | `docs/03-modelagem/modelo-logico-relacional/` |
| Arquivos | `MM-MOD-007_Modelo_Logico_Relacional.brM3` (editável, brModelo 3.2 — referência) · `MM-MOD-007_Modelo_Logico_Relacional.png` (prévia exportada pelo brModelo) · `MM-MOD-007_Modelo_Logico_Relacional.md` · `MM-MOD-007_Modelo_Logico_Relacional.pdf` |
| Base principal | MM-MOD-006 v1.0 — **elaborado, pendente de aprovação** |

> Marcadores usados: **[Fato]** consta nos documentos ou no arquivo validado; **[Decisão]** decisão de modelagem aprovada pelo Igor nesta etapa (prefixo DLR); **[Pendência]** questão aberta, sem decisão. Nenhuma pendência foi resolvida por este documento.

## 1. Objetivo e escopo

Transformar o MER conceitual (MM-MOD-006) em um **modelo lógico relacional**: relações (tabelas), colunas, chaves primárias e estrangeiras, restrições de unicidade e obrigatoriedade e regras de integridade referencial, mantendo a rastreabilidade com os requisitos (MM-REQ-001) e com o modelo conceitual.

**Incluído:** 12 tabelas, 57 colunas, 12 PKs, 4 UNIQUE, 13 FKs (3 compostas), nulidade, domínios e regras condicionais (no Dicionário), ações de exclusão, cardinalidades das 13 ligações, normalização até a 3FN.

**Excluído (etapas posteriores):** tipos de dados físicos, scripts SQL, *migrations*, índices, sequências, restrições de verificação já escritas em SQL, entidades JPA e qualquer configuração do PostgreSQL. Onde uma regra precisa virar restrição no banco, este documento registra a **necessidade**, não a implementação.

## 2. Referências utilizadas

| Documento | Versão | Situação registrada | Uso |
|---|---|---|---|
| MM-REQ-001 — Especificação de Requisitos | 1.0 | Baseline (20/10/2026) | RQ, RN, RNF e parâmetros adiados (§10) |
| MM-MOD-001 — Diagrama de Contexto | 1.1 | Pendente de aprovação | D20, D28 |
| MM-MOD-002 — Diagrama de Casos de Uso | 1.1 | Conforme o próprio documento | Casos de uso, DC-17 |
| MM-MOD-003 — Descrições dos Casos de Uso | 1.0 | Conforme o próprio documento | DT-03 a DT-06; pendências P2, P10, P12 a P15 |
| MM-MOD-004 — Diagramas de Atividades | 1.0 | Pendente de aprovação | DA-01, DA-02, DA-04 |
| MM-MOD-005 — Diagrama de Classes | 1.0 | Pendente de aprovação | DCL-01 a DCL-11; P16 a P21 |
| **MM-MOD-006 — MER conceitual** | **1.0** | **Elaborado — pendente de aprovação** | **Referência estrutural principal**: E01–E13, R01–R12, RI-01 a RI-18, DER-01 a DER-15, P22 a P24 |

> [Pendência documental] Este modelo foi construído sobre o MM-MOD-006 ainda não aprovado formalmente, por decisão do Igor (20/11/2026). Se a aprovação do MER trouxer mudanças, o MM-MOD-007 deve ser revisado. O `docs/00-estado-do-projeto.md` (13/11/2026) está desatualizado e usa outra numeração de pendências; este documento usa a numeração global (MM-MOD-003 §4).

## 3. Regras de transformação do MER para o modelo relacional

| ID | Regra | Aplicação neste modelo |
|---|---|---|
| RT-01 | Entidade → tabela; identificador → PK | Todas as entidades |
| RT-02 | Atributo obrigatório → coluna `NOT NULL`; atributo (0,1) → coluna opcional | Todas as colunas (41 obrigatórias, 16 opcionais) |
| RT-03 | Relacionamento 1:N → FK no lado N; mínimo 1 do lado "1" → FK obrigatória | R02 a R09 |
| RT-04 | Relacionamento 1:(0,1) → FK com UNIQUE no lado opcional | R10 (DLR-05) |
| RT-05 | Relacionamento N:N (ou entidade associativa) → tabela associativa com PK composta pelas FKs | R11 (DLR-04), R12 |
| RT-06 | Generalização total e exclusiva → tabela única com coluna de tipo e restrições condicionais | R01 (DLR-01, DLR-02) |
| RT-07 | Entidade fraca → identificador próprio + UNIQUE sobre a identificação do MER (chave candidata) | Versão do desafio (DLR-03) |
| RT-08 | Enumeração fechada → coluna com domínio restrito (registrado no Dicionário) | 7 colunas: `conta.tipo`, `desafio.situacao`, `versao_desafio.situacao/dificuldade/categoria`, `resultado_problema.reconhecido`, `tipo_conta` (2 tabelas) |
| RT-09 | Atributo derivado → não vira coluna | Status pessoal e situação da avaliação (DER-06) |

Critério adotado para chaves (DLR-03 × DLR-04): **identificador artificial** quando a tabela representa uma "coisa" referenciada por outras tabelas; **chave composta** quando a tabela é a própria associação e é imutável.

## 4. Decisões de modelagem (DLR)

Todas aprovadas pelo Igor nesta conversa (20/11/2026; complementos de DLR-06 e DLR-08 em 24/11/2026).

| ID | Decisão | Alternativas consideradas | Consequências |
|---|---|---|---|
| DLR-01 | Generalização Conta → Aprendiz/Administrador em **tabela única `conta`**, com `tipo` obrigatório (APRENDIZ, ADMINISTRADOR). | Tabela por subtipo com PK = FK; só tabelas dos subtipos. | Modelo mais simples; a recuperação de senha (D28) aponta para uma única tabela. Exige DLR-02 para restringir referências a aprendizes. |
| DLR-02 | `nome_exibicao` obrigatório para APRENDIZ e nulo para ADMINISTRADOR. `tentativa` e `solicitacao_exclusao_conta` referenciam `conta` por **FK composta** (`aprendiz_id`, `tipo_conta`) → UNIQUE (`id`, `tipo`), com `tipo_conta` de domínio fixo APRENDIZ. | Regra só na aplicação; voltar à alternativa B da DLR-01. | Integridade no próprio modelo relacional. Coluna redundante controlada (`tipo_conta`, ver §9). **O domínio fixo precisa ser imposto por restrição de verificação no modelo físico** — a FK composta, sozinha, não o garante. |
| DLR-03 | `versao_desafio` com `id` próprio e UNIQUE (`desafio_id`, `numero`). | PK composta (`desafio_id`, `numero`). | FKs de uma coluna em `tentativa` e `problema_esperado`; a identificação da entidade fraca continua garantida pela UNIQUE. |
| DLR-04 | `resultado_problema` com PK composta (`feedback_id`, `problema_esperado_id`). | `id` próprio + UNIQUE. | RQ-29 (cada problema conta no máximo uma vez por tentativa) garantido pela própria PK. `fundamentacao` referencia a PK inteira. |
| DLR-05 | `feedback` com `id` próprio e FK obrigatória `tentativa_id` com UNIQUE. | PK do feedback = FK para tentativa; FK na tentativa (descartada: alteraria a tentativa após o envio — RQ-09). | Relação 1:(0,1); avaliação pendente = ausência de linha. |
| DLR-06 | Tabelas e colunas em português, minúsculas com *underscore*; valores de domínio em maiúsculas, sem acentos e com *underscores* — incluindo as 5 categorias da RQ-07 e `SIM`/`NAO` para `reconhecido` (24/11/2026). | Nomes em inglês desde o modelo lógico. | Rastreabilidade com o MER; a correspondência com os nomes de código em inglês fica para o modelo físico. |
| DLR-07 | O tipo de uma conta é **imutável** após a criação. *Decisão originada de inferência técnica: não estava definida nos requisitos anteriores.* | Permitir mudança de tipo. | Necessária para a coerência das FKs compostas; regra da aplicação. |
| DLR-08 | Preservação histórica: exclusão **`RESTRICT`** nas FKs entre registros históricos (`desafio`, `versao_desafio`, `problema_esperado`, `criterio_avaliacao`, `tentativa`, `observacao`, `feedback`, `resultado_problema`, `fundamentacao`). As FKs que apontam para `conta` ficam **sem ação definida** (anonimização prevista — DT-05; P2 e P24 abertas). | Generalizar a recusa a todas as FKs. | 10 FKs com `RESTRICT`; 3 FKs sem ação, até a política de exclusão e retenção. |
| DLR-09 | No brModelo, `NOT NULL` no campo **Complemento**; domínios e regras condicionais no **Dicionário**; tipo de campo vazio. | Notações não suportadas pela ferramenta. | O desenho não mostra nulidade; a especificação completa está neste documento e no Dicionário do `.brM3`. |

## 5. Diagrama

![MM-MOD-007 — modelo lógico relacional (exportado pelo brModelo 3.2)](MM-MOD-007_Modelo_Logico_Relacional.png)

**Como ler o diagrama (notação do brModelo 3.2):**

- Chave preta ao lado da coluna: PK; chave verde: FK; chave dupla: coluna que é PK e FK; **U**: coluna que participa de uma UNIQUE.
- Faixa inferior de cada tabela: as restrições (IR) da tabela — PK, UNIQUE e FKs.
- Cardinalidades: o rótulo junto a uma tabela indica quantas linhas **dela** se associam a uma linha da tabela do outro lado (mesma leitura do MM-MOD-006).
- Setas: com a opção *Seta automática*, o brModelo desenha a ponta no lado de maior cardinalidade (o lado "n", isto é, a tabela que contém a FK). O sentido da referência é definido pela FK, não pela seta.
- Nulidade, domínios e regras condicionais não aparecem no desenho (DLR-09); estão nas seções 6 e 7.

## 6. Esquema relacional completo

Notação textual: `*coluna*` = PK; `#coluna` = FK; `coluna?` = opcional (sem `NOT NULL`).

```text
T01 conta(*id*, email, hash_senha, tipo, nome_exibicao?)
T02 solicitacao_recuperacao_senha(*id*, #conta_id, data_hora_solicitacao, data_hora_uso?)
T03 solicitacao_exclusao_conta(*id*, #aprendiz_id, #tipo_conta, data_hora_solicitacao)
T04 desafio(*id*, situacao)
T05 versao_desafio(*id*, #desafio_id, numero, situacao, titulo?, descricao?, dificuldade?, categoria?, contexto?, enunciado?, codigo_fonte?, alteracoes?, solucao_referencia?, explicacao_solucao?)
T06 problema_esperado(*id*, #versao_id, localizacao_referencia?, descricao?, explicacao_educacional?, comportamento_esperado?)
T07 criterio_avaliacao(*id*, #problema_esperado_id, definicao_regra)
T08 tentativa(*id*, #aprendiz_id, #tipo_conta, #versao_id, data_hora_envio)
T09 observacao(*id*, #tentativa_id, localizacao, descricao, justificativa)
T10 feedback(*id*, #tentativa_id, data_hora_conclusao)
T11 resultado_problema(*#feedback_id*, *#problema_esperado_id*, reconhecido)
T12 fundamentacao(*#feedback_id*, *#problema_esperado_id*, *#observacao_id*)
```

| Tabela | Colunas | Obrigatórias | PK | UNIQUE | FKs |
|---|---|---|---|---|---|
| T01 `conta` | 5 | 4 | (`id`) | (`email`); (`id`, `tipo`) | — |
| T02 `solicitacao_recuperacao_senha` | 4 | 3 | (`id`) | — | (`conta_id`) → conta |
| T03 `solicitacao_exclusao_conta` | 4 | 4 | (`id`) | — | (`aprendiz_id`, `tipo_conta`) → conta |
| T04 `desafio` | 2 | 2 | (`id`) | — | — |
| T05 `versao_desafio` | 14 | 4 | (`id`) | (`desafio_id`, `numero`) | (`desafio_id`) → desafio |
| T06 `problema_esperado` | 6 | 2 | (`id`) | — | (`versao_id`) → versao_desafio |
| T07 `criterio_avaliacao` | 3 | 3 | (`id`) | — | (`problema_esperado_id`) → problema_esperado |
| T08 `tentativa` | 5 | 5 | (`id`) | — | (`aprendiz_id`, `tipo_conta`) → conta; (`versao_id`) → versao_desafio |
| T09 `observacao` | 5 | 5 | (`id`) | — | (`tentativa_id`) → tentativa |
| T10 `feedback` | 3 | 3 | (`id`) | (`tentativa_id`) | (`tentativa_id`) → tentativa |
| T11 `resultado_problema` | 3 | 3 | (`feedback_id`, `problema_esperado_id`) | — | (`feedback_id`) → feedback; (`problema_esperado_id`) → problema_esperado |
| T12 `fundamentacao` | 3 | 3 | (`feedback_id`, `problema_esperado_id`, `observacao_id`) | — | (`feedback_id`, `problema_esperado_id`) → resultado_problema; (`observacao_id`) → observacao |
| **Total** | **57** | **41** | **12** | **4** | **13** |

## 7. Tabelas

Os textos das colunas *Domínio, regra e origem* e de *Finalidade* são os mesmos registrados no Dicionário do `.brM3`.

### T01 · `conta`

**Finalidade e origem (Dicionário da tabela no brModelo):** T01. Origem: E01 Conta, E02 Aprendiz, E03 Administrador; generalização R01 em tabela única (DLR-01). Exclusão: segue a anonimização prevista (DT-05) — P2 pendente.

**Origem no MER:** E01 Conta, E02 Aprendiz, E03 Administrador; generalização R01. **Requisitos:** RQ-01 a RQ-04, RQ-25, RN-01, RN-02, RN-06, RN-14, RNF-01 a RNF-03. **Casos de uso:** V3, V4, A1–A4, A7, A8, AD1.

| Coluna | Obrigatória (`NOT NULL`) | PK | FK → | UNIQUE | Domínio, regra e origem (Dicionário) |
|---|---|---|---|---|---|
| `id` | Sim | Sim | — | (`id`, `tipo`) | Identificador artificial (DER-03). PK. Participa da UQ-2 (id, tipo). |
| `email` | Sim | — | — | (`email`) | Único (UQ-1). Unicidade inferida — P14. |
| `hash_senha` | Sim | — | — | — | Hash de senha; nunca texto puro ou cifragem reversível (RNF-01). |
| `tipo` | Sim | — | — | (`id`, `tipo`) | Domínio: APRENDIZ, ADMINISTRADOR. Imutável após a criação (DLR-07). Compõe a UQ-2 (id, tipo), destino das FKs compostas (DLR-02). |
| `nome_exibicao` | Não | — | — | — | Obrigatório se tipo = APRENDIZ; nulo se tipo = ADMINISTRADOR (DLR-02). Anonimização: pendente P2. |

- **PK:** (`id`).
- **UNIQUE:** (`email`) — UQ-1: e-mail único (regra de negócio inferida — P14).
- **UNIQUE:** (`id`, `tipo`) — UQ-2: chave candidata técnica (id, tipo), destino das FKs compostas que exigem conta APRENDIZ (DLR-02).
- **FK:** nenhuma.
- **Regras complementares (não expressas como IR no brModelo):**
  - **DLR-02 (condicional):** `nome_exibicao` obrigatório quando `tipo = APRENDIZ` e nulo quando `tipo = ADMINISTRADOR`. Não representável como IR no brModelo; candidata a restrição de verificação no modelo físico. Conflito possível com a anonimização: **P2**.
  - **RI-02 / DLR-01:** `tipo` só aceita APRENDIZ ou ADMINISTRADOR (domínio; restrição de verificação no modelo físico).
  - **DLR-07:** `tipo` é imutável após a criação (regra da aplicação). As FKs compostas impedem, na prática, mudar o tipo de uma conta já referenciada.
  - **RI-01 / P14:** a unicidade do e-mail é inferência ainda não formalizada.
  - **RI-16:** alteração ou redefinição de senha invalida as sessões (comportamento; sessão não é modelada — MM-REQ-001 §10 item 1).

### T02 · `solicitacao_recuperacao_senha`

**Finalidade e origem (Dicionário da tabela no brModelo):** T02. Origem: E04 e R02. Vale para os dois tipos de conta (D28). Uso único: RI-15. Validade/convivência: P15, P22. Retenção: P24.

**Origem no MER:** E04 Solicitação de recuperação de senha; R02. **Requisitos:** RQ-02, RN-14. **Casos de uso:** V4.

| Coluna | Obrigatória (`NOT NULL`) | PK | FK → | UNIQUE | Domínio, regra e origem (Dicionário) |
|---|---|---|---|---|---|
| `id` | Sim | Sim | — | — | Identificador artificial (DER-03). PK. |
| `conta_id` | Sim | — | conta.id | — | FK -> conta(id). R02. |
| `data_hora_solicitacao` | Sim | — | — | — | Data/hora da solicitação. |
| `data_hora_uso` | Não | — | — | — | Preenchido uma única vez, no uso (RI-15). |

- **PK:** (`id`).
- **UNIQUE:** nenhuma além da PK.
- **FK:** (`conta_id`) → `conta` (`id`) (IR referenciada: PK; exclusão: **não definida**). R02. Ação de exclusão não definida: depende da política de retenção (P24).
- **Regras complementares (não expressas como IR no brModelo):**
  - **RI-15:** solicitação já utilizada (`data_hora_uso` preenchida) não pode ser usada de novo (regra da aplicação).
  - **P15, P22:** validade e convivência de várias solicitações; podem acrescentar colunas (expiração/invalidação).
  - **P24:** retenção; ação de exclusão da FK para `conta` não definida.

### T03 · `solicitacao_exclusao_conta`

**Finalidade e origem (Dicionário da tabela no brModelo):** T03. Origem: E05 e R03. Só aprendiz solicita (A4). Situação, unicidade e retenção: P2/P24 pendentes.

**Origem no MER:** E05 Solicitação de exclusão de conta; R03. **Requisitos:** RQ-40, RNF-07. **Casos de uso:** A4.

| Coluna | Obrigatória (`NOT NULL`) | PK | FK → | UNIQUE | Domínio, regra e origem (Dicionário) |
|---|---|---|---|---|---|
| `id` | Sim | Sim | — | — | Identificador artificial (DER-03). PK. |
| `aprendiz_id` | Sim | — | conta.id | — | Parte da FK composta (aprendiz_id, tipo_conta) -> conta(id, tipo). R03. |
| `tipo_conta` | Sim | — | conta.tipo | — | Domínio fixo: APRENDIZ (DLR-02). Redundância controlada para a FK composta. |
| `data_hora_solicitacao` | Sim | — | — | — | Data/hora da solicitação. |

- **PK:** (`id`).
- **UNIQUE:** nenhuma além da PK.
- **FK:** (`aprendiz_id`, `tipo_conta`) → `conta` (`id`, `tipo`) (IR referenciada: UNIQUE; exclusão: **não definida**). R03. FK composta para a UQ-2 de conta: só conta APRENDIZ (DLR-02). Ação de exclusão não definida: P2/P24.
- **Regras complementares (não expressas como IR no brModelo):**
  - **Restrição de verificação obrigatória no modelo físico:** `tipo_conta = 'APRENDIZ'`. A FK composta, isoladamente, só garante que o par (`aprendiz_id`, `tipo_conta`) existe em `conta`; é o domínio fixo de `tipo_conta` que restringe a referência a contas de aprendiz (DLR-02).
  - **P2 / P24:** situação, unicidade e retenção da solicitação; ação de exclusão da FK para `conta` não definida.

### T04 · `desafio`

**Finalidade e origem (Dicionário da tabela no brModelo):** T04. Origem: E06 Desafio. Identidade estável entre versões (RQ-36). Sem exclusão permanente (RQ-26, DT-04); histórico preservado (DLR-08).

**Origem no MER:** E06 Desafio. **Requisitos:** RQ-19, RQ-26, RQ-36, RQ-39, RN-08, RN-09. **Casos de uso:** C1, AD2, AD6–AD8.

| Coluna | Obrigatória (`NOT NULL`) | PK | FK → | UNIQUE | Domínio, regra e origem (Dicionário) |
|---|---|---|---|---|---|
| `id` | Sim | Sim | — | — | Identificador artificial (DER-03). PK. |
| `situacao` | Sim | — | — | — | Domínio: NAO_PUBLICADO, PUBLICADO, ARQUIVADO (RN-08, RN-09, DC-17; RI-14). Coerência com as versões: RI-04, RI-06. |

- **PK:** (`id`).
- **UNIQUE:** nenhuma além da PK.
- **FK:** nenhuma.
- **Regras complementares (não expressas como IR no brModelo):**
  - **RI-14:** domínio de `situacao` (restrição de verificação no modelo físico).
  - **RI-04 / RI-06:** coerência entre a situação do desafio e a situação das versões (regra da aplicação).
  - **RI-13 / DLR-08:** sem exclusão permanente; FKs que apontam para esta tabela usam `RESTRICT`.
  - **R05 (mínimo 1):** todo desafio tem ao menos uma versão (criado com a primeira versão em rascunho — DC-17). A FK não garante o mínimo do lado N: regra da aplicação.

### T05 · `versao_desafio`

**Finalidade e origem (Dicionário da tabela no brModelo):** T05. Origem: E07 Versão do desafio (entidade fraca) e R05. Código próprio + UQ(desafio_id, numero) (DLR-03). Colunas opcionais no rascunho, exigidas para publicar (RQ-17, RI-05).

**Origem no MER:** E07 Versão do desafio (entidade fraca); R05. **Requisitos:** RQ-05 a RQ-08, RQ-12, RQ-16 a RQ-18, RQ-23, RQ-27, RQ-35 a RQ-37, RQ-51, RQ-52, RN-10, RNF-04, RNF-05. **Casos de uso:** C1, C2, AD2–AD6, A7, A8.

| Coluna | Obrigatória (`NOT NULL`) | PK | FK → | UNIQUE | Domínio, regra e origem (Dicionário) |
|---|---|---|---|---|---|
| `id` | Sim | Sim | — | — | Identificador artificial (DLR-03). PK. |
| `desafio_id` | Sim | — | desafio.id | (`desafio_id`, `numero`) | FK -> desafio(id). R05, relação identificadora. Compõe a UQ (desafio_id, numero). |
| `numero` | Sim | — | — | (`desafio_id`, `numero`) | Identificador parcial da versão, único dentro do desafio (RI-03). Crescente: regra complementar. |
| `situacao` | Sim | — | — | — | Domínio: RASCUNHO, ATUAL, SUBSTITUIDA (DC-17, RQ-36, RQ-37; RI-14). No máximo uma ATUAL por desafio (RI-04, regra complementar). |
| `titulo` | Não | — | — | — | Opcional no rascunho; obrigatório para publicar (RQ-17, RI-05). |
| `descricao` | Não | — | — | — | Opcional no rascunho; obrigatório para publicar (RQ-17, RI-05). |
| `dificuldade` | Não | — | — | — | Domínio: INICIANTE, INTERMEDIARIO, AVANCADO (RQ-06). Obrigatório para publicar (RI-05). |
| `categoria` | Não | — | — | — | Domínio: LOGICA_E_CONDICOES, VALIDACAO_DE_DADOS, TRATAMENTO_DE_ERROS_E_EXCECOES, ORIENTACAO_A_OBJETOS, COLECOES_E_MANIPULACAO_DE_DADOS (RQ-07). Obrigatório para publicar (RI-05). |
| `contexto` | Não | — | — | — | Opcional no rascunho; obrigatório para publicar (RQ-17, RI-05). |
| `enunciado` | Não | — | — | — | Opcional; obrigatoriedade para publicar pendente (P18). |
| `codigo_fonte` | Não | — | — | — | Opcional no rascunho; obrigatório para publicar (RQ-17, RI-05). |
| `alteracoes` | Não | — | — | — | Opcional; obrigatoriedade para publicar pendente (P18). |
| `solucao_referencia` | Não | — | — | — | Opcional no rascunho; obrigatório para publicar (RQ-17). Não exposta antes do envio (RI-18). |
| `explicacao_solucao` | Não | — | — | — | Opcional no rascunho; obrigatório para publicar (RQ-17). Não exposta antes do envio (RI-18). |

- **PK:** (`id`).
- **UNIQUE:** (`desafio_id`, `numero`) — Identificação da entidade fraca preservada como chave candidata (DLR-03, RI-03).
- **FK:** (`desafio_id`) → `desafio` (`id`) (IR referenciada: PK; exclusão: **RESTRICT**). R05. Exclusão recusada: preservação histórica (DLR-08, RI-13).
- **Regras complementares (não expressas como IR no brModelo):**
  - **RI-03:** número crescente dentro do desafio (a unicidade é declarativa pela UNIQUE; o crescimento é regra da aplicação).
  - **RI-04:** no máximo uma versão ATUAL por desafio — unicidade condicional, não representável como IR no brModelo (candidata ao modelo físico).
  - **RI-05:** completude para publicar (colunas opcionais no rascunho). **P18:** `enunciado` e `alteracoes`.
  - **RI-08 / P16 / P17:** alteração semântica após a primeira tentativa; ciclo de vida das versões.
  - **RI-14:** domínios de `situacao`, `dificuldade` e `categoria`. **RI-18:** solução e explicação não expostas antes do envio.

### T06 · `problema_esperado`

**Finalidade e origem (Dicionário da tabela no brModelo):** T06. Origem: E08 Problema esperado e R07. Problemas pertencem à versão (RQ-18). Ordem: P23 pendente.

**Origem no MER:** E08 Problema esperado; R07. **Requisitos:** RQ-11, RQ-16, RQ-17, RQ-29. **Casos de uso:** AD2–AD4, A7, A8.

| Coluna | Obrigatória (`NOT NULL`) | PK | FK → | UNIQUE | Domínio, regra e origem (Dicionário) |
|---|---|---|---|---|---|
| `id` | Sim | Sim | — | — | Identificador artificial (DER-03). PK. |
| `versao_id` | Sim | — | versao_desafio.id | — | FK -> versao_desafio(id). R07. |
| `localizacao_referencia` | Não | — | — | — | Opcional no rascunho; completude para publicar (RQ-16, RQ-17). |
| `descricao` | Não | — | — | — | Opcional no rascunho; completude para publicar (RQ-16, RQ-17). |
| `explicacao_educacional` | Não | — | — | — | Opcional no rascunho; completude para publicar (RQ-16, RQ-17). |
| `comportamento_esperado` | Não | — | — | — | Opcional no rascunho; completude para publicar (RQ-16, RQ-17). |

- **PK:** (`id`).
- **UNIQUE:** nenhuma além da PK.
- **FK:** (`versao_id`) → `versao_desafio` (`id`) (IR referenciada: PK; exclusão: **RESTRICT**). R07. Exclusão recusada: preservação histórica (DLR-08, RI-13).
- **Regras complementares (não expressas como IR no brModelo):**
  - **RI-05:** ao menos um problema completo por versão publicada (regra da aplicação).
  - **P23:** eventual coluna de posição (ordem de exibição).

### T07 · `criterio_avaliacao`

**Finalidade e origem (Dicionário da tabela no brModelo):** T07. Origem: E09 Critério de avaliação e R08. Estrutura interna da regra: MM-REQ-001 §10 item 6. Mínimo por problema: P19 pendente.

**Origem no MER:** E09 Critério de avaliação; R08. **Requisitos:** RQ-16, RQ-27, RQ-32, RN-05. **Casos de uso:** AD2–AD5, A7.

| Coluna | Obrigatória (`NOT NULL`) | PK | FK → | UNIQUE | Domínio, regra e origem (Dicionário) |
|---|---|---|---|---|---|
| `id` | Sim | Sim | — | — | Identificador artificial (DER-03). PK. |
| `problema_esperado_id` | Sim | — | problema_esperado.id | — | FK -> problema_esperado(id). R08. |
| `definicao_regra` | Sim | — | — | — | Definição da regra de reconhecimento (RQ-16, RQ-32, RN-05). Não exposta antes do envio (RI-18). |

- **PK:** (`id`).
- **UNIQUE:** nenhuma além da PK.
- **FK:** (`problema_esperado_id`) → `problema_esperado` (`id`) (IR referenciada: PK; exclusão: **RESTRICT**). R08. Exclusão recusada: preservação histórica (DLR-08, RI-13).
- **Regras complementares (não expressas como IR no brModelo):**
  - **P19:** se a completude exige ≥ 1 critério por problema (mínimo do lado N não é garantido por FK).
  - **RI-18:** não exposto antes do envio. Estrutura interna da regra: MM-REQ-001 §10 item 6.

### T08 · `tentativa`

**Finalidade e origem (Dicionário da tabela no brModelo):** T08. Origem: E10 Tentativa, R04 e R06. Envio confirmado e imutável (RI-09). Sem desafio_id: o desafio é obtido pela versão (DER-07). Situação da avaliação derivada (DER-06).

**Origem no MER:** E10 Tentativa; R04, R06. **Requisitos:** RQ-09, RQ-10, RQ-14, RQ-15, RQ-28, RQ-44, RQ-46, RQ-47, RN-06, RN-12. **Casos de uso:** A7, A8.

| Coluna | Obrigatória (`NOT NULL`) | PK | FK → | UNIQUE | Domínio, regra e origem (Dicionário) |
|---|---|---|---|---|---|
| `id` | Sim | Sim | — | — | Identificador artificial (DER-03). PK. |
| `aprendiz_id` | Sim | — | conta.id | — | Parte da FK composta (aprendiz_id, tipo_conta) -> conta(id, tipo). R04 (RN-06). Obrigatória: P2. |
| `tipo_conta` | Sim | — | conta.tipo | — | Domínio fixo: APRENDIZ (DLR-02). Redundância controlada para a FK composta. |
| `versao_id` | Sim | — | versao_desafio.id | — | FK -> versao_desafio(id). R06: versão exata analisada (RQ-18, RQ-36). Só versão ATUAL de desafio PUBLICADO (RI-07). |
| `data_hora_envio` | Sim | — | — | — | Data/hora do envio (RQ-15). |

- **PK:** (`id`).
- **UNIQUE:** nenhuma além da PK.
- **FK:** (`aprendiz_id`, `tipo_conta`) → `conta` (`id`, `tipo`) (IR referenciada: UNIQUE; exclusão: **não definida**). R04. FK composta para a UQ-2 de conta: só conta APRENDIZ (DLR-02). Conta segue anonimização (DT-05); P2 pendente.
- **FK:** (`versao_id`) → `versao_desafio` (`id`) (IR referenciada: PK; exclusão: **RESTRICT**). R06. Exclusão recusada: preservação histórica (DLR-08, RI-13).
- **Regras complementares (não expressas como IR no brModelo):**
  - **Restrição de verificação obrigatória no modelo físico:** `tipo_conta = 'APRENDIZ'` — a FK composta, sozinha, não garante essa condição (DLR-02).
  - **RI-07:** só para a versão ATUAL de desafio PUBLICADO, no momento do envio (regra da aplicação).
  - **RI-09:** imutável após o envio. **DER-06:** a situação da avaliação é derivada (existência de `feedback`).
  - **P2:** a FK obrigatória presume que a conta (anonimizada) continua existindo.

### T09 · `observacao`

**Finalidade e origem (Dicionário da tabela no brModelo):** T09. Origem: E11 Observação e R09. Imutável (RQ-09); duplicatas preservadas (RQ-33); tentativa pode ter zero (RQ-45). Ordem: P23.

**Origem no MER:** E11 Observação; R09. **Requisitos:** RQ-13, RQ-30, RQ-31, RQ-33, RQ-45. **Casos de uso:** A7, A8.

| Coluna | Obrigatória (`NOT NULL`) | PK | FK → | UNIQUE | Domínio, regra e origem (Dicionário) |
|---|---|---|---|---|---|
| `id` | Sim | Sim | — | — | Identificador artificial (DER-03). PK. |
| `tentativa_id` | Sim | — | tentativa.id | — | FK -> tentativa(id). R09. |
| `localizacao` | Sim | — | — | — | Texto livre (RQ-30). |
| `descricao` | Sim | — | — | — | Descrição da observação (RQ-13). |
| `justificativa` | Sim | — | — | — | Justificativa da observação (RQ-13). |

- **PK:** (`id`).
- **UNIQUE:** nenhuma além da PK.
- **FK:** (`tentativa_id`) → `tentativa` (`id`) (IR referenciada: PK; exclusão: **RESTRICT**). R09. Exclusão recusada: preservação histórica (DLR-08, RI-13).
- **Regras complementares (não expressas como IR no brModelo):**
  - **RQ-33:** observações duplicadas são preservadas — por isso não há UNIQUE sobre o conteúdo.
  - **RI-09:** imutável. **P23:** ordem de registro.

### T10 · `feedback`

**Finalidade e origem (Dicionário da tabela no brModelo):** T10. Origem: E12 Feedback e R10. Só existe com avaliação concluída; ausência = pendente (RQ-47). Máximo um por tentativa (RN-12, RI-10).

**Origem no MER:** E12 Feedback; R10. **Requisitos:** RQ-11, RQ-15, RQ-28, RQ-42, RQ-47, RN-03, RN-04. **Casos de uso:** A7, A8.

| Coluna | Obrigatória (`NOT NULL`) | PK | FK → | UNIQUE | Domínio, regra e origem (Dicionário) |
|---|---|---|---|---|---|
| `id` | Sim | Sim | — | — | Identificador artificial (DLR-05). PK. |
| `tentativa_id` | Sim | — | tentativa.id | (`tentativa_id`) | FK -> tentativa(id) com UNIQUE: no máximo um feedback por tentativa (DLR-05, RN-12). |
| `data_hora_conclusao` | Sim | — | — | — | Data/hora da conclusão da avaliação. |

- **PK:** (`id`).
- **UNIQUE:** (`tentativa_id`) — Torna a relação 1:(0,1) com tentativa (DLR-05, RI-10).
- **FK:** (`tentativa_id`) → `tentativa` (`id`) (IR referenciada: PK; exclusão: **RESTRICT**). R10. Exclusão recusada: preservação histórica (DLR-08, RI-13).
- **Regras complementares (não expressas como IR no brModelo):**
  - **RI-10:** a UNIQUE em `tentativa_id` garante no máximo um feedback; falha técnica não cria feedback e o reprocessamento não duplica (regra da aplicação).
  - **RI-09:** imutável após criado.

### T11 · `resultado_problema`

**Finalidade e origem (Dicionário da tabela no brModelo):** T11. Origem: E13 (entidade associativa) e R11. PK composta garante que cada problema conta no máximo uma vez por tentativa (DLR-04, RQ-29). RI-11 complementar.

**Origem no MER:** E13 Resultado do problema (entidade associativa sobre R11 avalia). **Requisitos:** RQ-11, RQ-15, RQ-29, RQ-31, RQ-33, RN-11. **Casos de uso:** A7, A8.

| Coluna | Obrigatória (`NOT NULL`) | PK | FK → | UNIQUE | Domínio, regra e origem (Dicionário) |
|---|---|---|---|---|---|
| `feedback_id` | Sim | Sim | feedback.id | — | PK (1ª parte) e FK -> feedback(id). R11. |
| `problema_esperado_id` | Sim | Sim | problema_esperado.id | — | PK (2ª parte) e FK -> problema_esperado(id). R11. |
| `reconhecido` | Sim | — | — | — | Domínio: SIM, NAO. Problemas não reconhecidos ficam registrados (RQ-11, RQ-33). |

- **PK:** (`feedback_id`, `problema_esperado_id`) — composta.
- **UNIQUE:** nenhuma além da PK.
- **FK:** (`feedback_id`) → `feedback` (`id`) (IR referenciada: PK; exclusão: **RESTRICT**). R11 (lado feedback). Exclusão recusada (DLR-08).
- **FK:** (`problema_esperado_id`) → `problema_esperado` (`id`) (IR referenciada: PK; exclusão: **RESTRICT**). R11 (lado problema). Exclusão recusada (DLR-08).
- **Regras complementares (não expressas como IR no brModelo):**
  - **RI-11:** um resultado para cada problema esperado da versão analisada pela tentativa do feedback, e nenhum de outra versão (envolve quatro tabelas; regra da aplicação).
  - **R11 (mínimo 1):** todo feedback tem ao menos um resultado — mínimo do lado N não garantido por FK.
  - **RI-09:** imutável. **P21:** possível orientação sobre justificativa.

### T12 · `fundamentacao`

**Finalidade e origem (Dicionário da tabela no brModelo):** T12. Origem: R12 fundamenta (N:N). Liga o resultado reconhecido às observações que o fundamentam. RI-12 complementar. Máximo por observação: P20.

**Origem no MER:** R12 fundamenta (relacionamento N:N). **Requisitos:** RQ-29, RQ-33, RN-11. **Casos de uso:** A7, A8.

| Coluna | Obrigatória (`NOT NULL`) | PK | FK → | UNIQUE | Domínio, regra e origem (Dicionário) |
|---|---|---|---|---|---|
| `feedback_id` | Sim | Sim | resultado_problema.feedback_id | — | PK e parte da FK composta -> resultado_problema(feedback_id, problema_esperado_id). |
| `problema_esperado_id` | Sim | Sim | resultado_problema.problema_esperado_id | — | PK e parte da FK composta -> resultado_problema(feedback_id, problema_esperado_id). |
| `observacao_id` | Sim | Sim | observacao.id | — | PK e FK -> observacao(id). Se P20 definir máximo 1, acrescentar UNIQUE(observacao_id). |

- **PK:** (`feedback_id`, `problema_esperado_id`, `observacao_id`) — composta.
- **UNIQUE:** nenhuma além da PK.
- **FK:** (`feedback_id`, `problema_esperado_id`) → `resultado_problema` (`feedback_id`, `problema_esperado_id`) (IR referenciada: PK; exclusão: **RESTRICT**). R12. FK composta para a PK inteira de resultado_problema. Exclusão recusada (DLR-08).
- **FK:** (`observacao_id`) → `observacao` (`id`) (IR referenciada: PK; exclusão: **RESTRICT**). R12. Exclusão recusada (DLR-08).
- **Regras complementares (não expressas como IR no brModelo):**
  - **RI-12:** só liga observações da mesma tentativa do feedback e só a resultados com `reconhecido = SIM` (regra da aplicação).
  - **P20:** se uma observação puder fundamentar no máximo um problema, acrescentar UNIQUE(`observacao_id`) — sem mudar a estrutura.
  - **RI-09:** imutável.

## 8. Relacionamentos e cardinalidades

Cada ligação foi comparada com o relacionamento correspondente do MM-MOD-006 (cardinalidades extraídas do XML do MER). Rótulo junto a uma tabela = quantas linhas dela se associam a uma linha da outra.

| # | Tabela com FK (rótulo) | Tabela referenciada (rótulo) | MER | Cardinalidades no MER | Confere |
|---|---|---|---|---|---|
| L01 | `versao_desafio` (1,n) | `desafio` (1,1) | R05 possui (identificador) | Desafio (1,1) · Versão (1,n) | Sim |
| L02 | `problema_esperado` (0,n) | `versao_desafio` (1,1) | R07 contém | Versão (1,1) · Problema (0,n) | Sim |
| L03 | `criterio_avaliacao` (0,n) | `problema_esperado` (1,1) | R08 define | Problema (1,1) · Critério (0,n) | Sim |
| L04 | `solicitacao_recuperacao_senha` (0,n) | `conta` (1,1) | R02 solicita recuperação | Conta (1,1) · Solicitação (0,n) | Sim |
| L05 | `solicitacao_exclusao_conta` (0,n) | `conta` (1,1) | R03 solicita exclusão | Aprendiz (1,1) · Solicitação (0,n) | Sim |
| L06 | `tentativa` (0,n) | `conta` (1,1) | R04 realiza | Aprendiz (1,1) · Tentativa (0,n) | Sim |
| L07 | `tentativa` (0,n) | `versao_desafio` (1,1) | R06 analisa | Versão (1,1) · Tentativa (0,n) | Sim |
| L08 | `observacao` (0,n) | `tentativa` (1,1) | R09 registra | Tentativa (1,1) · Observação (0,n) | Sim |
| L09 | `feedback` (0,1) | `tentativa` (1,1) | R10 produz | Tentativa (1,1) · Feedback (0,1) | Sim |
| L10 | `resultado_problema` (1,n) | `feedback` (1,1) | R11 avalia (lado Problema) | Problema (1,n) por feedback | Sim |
| L11 | `resultado_problema` (0,n) | `problema_esperado` (1,1) | R11 avalia (lado Feedback) | Feedback (0,n) por problema | Sim |
| L12 | `fundamentacao` (0,n) | `resultado_problema` (1,1) | R12 fundamenta (lado Observação) | Observação (0,n) por resultado | Sim |
| L13 | `fundamentacao` (0,n) | `observacao` (1,1) | R12 fundamenta (lado Resultado) | Resultado (0,n) por observação | Sim |

- **R01 (generalização)** não gera ligação: virou a coluna `conta.tipo` (DLR-01).
- **Mínimos de 1 no lado N** (todo desafio tem ≥ 1 versão; todo feedback tem ≥ 1 resultado) não são garantidos por FK; permanecem como regras complementares (§10).
- **R11** (N:N com atributo) tornou-se `resultado_problema` com duas FKs; **R12** (N:N) tornou-se `fundamentacao`, cuja FK composta referencia a PK inteira de `resultado_problema`.

## 9. Restrições de integridade referencial

| FK | Colunas → referência | IR referenciada | Ação na exclusão | Justificativa |
|---|---|---|---|---|
| `solicitacao_recuperacao_senha` | (`conta_id`) → `conta` (`id`) | PK | não definida | DLR-08: conta segue a anonimização prevista (DT-05); **P2/P24** abertas |
| `solicitacao_exclusao_conta` | (`aprendiz_id`, `tipo_conta`) → `conta` (`id`, `tipo`) | UNIQUE | não definida | DLR-08: conta segue a anonimização prevista (DT-05); **P2/P24** abertas |
| `versao_desafio` | (`desafio_id`) → `desafio` (`id`) | PK | RESTRICT | DLR-08: preservação histórica (RI-13) |
| `problema_esperado` | (`versao_id`) → `versao_desafio` (`id`) | PK | RESTRICT | DLR-08: preservação histórica (RI-13) |
| `criterio_avaliacao` | (`problema_esperado_id`) → `problema_esperado` (`id`) | PK | RESTRICT | DLR-08: preservação histórica (RI-13) |
| `tentativa` | (`aprendiz_id`, `tipo_conta`) → `conta` (`id`, `tipo`) | UNIQUE | não definida | DLR-08: conta segue a anonimização prevista (DT-05); **P2/P24** abertas |
| `tentativa` | (`versao_id`) → `versao_desafio` (`id`) | PK | RESTRICT | DLR-08: preservação histórica (RI-13) |
| `observacao` | (`tentativa_id`) → `tentativa` (`id`) | PK | RESTRICT | DLR-08: preservação histórica (RI-13) |
| `feedback` | (`tentativa_id`) → `tentativa` (`id`) | PK | RESTRICT | DLR-08: preservação histórica (RI-13) |
| `resultado_problema` | (`feedback_id`) → `feedback` (`id`) | PK | RESTRICT | DLR-08: preservação histórica (RI-13) |
| `resultado_problema` | (`problema_esperado_id`) → `problema_esperado` (`id`) | PK | RESTRICT | DLR-08: preservação histórica (RI-13) |
| `fundamentacao` | (`feedback_id`, `problema_esperado_id`) → `resultado_problema` (`feedback_id`, `problema_esperado_id`) | PK | RESTRICT | DLR-08: preservação histórica (RI-13) |
| `fundamentacao` | (`observacao_id`) → `observacao` (`id`) | PK | RESTRICT | DLR-08: preservação histórica (RI-13) |

Resumo: 10 FKs com `RESTRICT`; 3 FKs sem ação definida (todas referenciam `conta`). Nenhuma FK propaga exclusão em cascata. Ação de atualização: não definida em nenhuma FK (as chaves referenciadas são artificiais e estáveis; `conta.tipo` é imutável — DLR-07).

**FKs compostas:** `tentativa` e `solicitacao_exclusao_conta` → `conta` (`id`, `tipo`) pela UNIQUE (`id`, `tipo`); `fundamentacao` → `resultado_problema` (`feedback_id`, `problema_esperado_id`) pela PK composta.

## 10. Regras complementares (aplicação ou modelo físico)

Regras que restringem os dados, mas não cabem nas IR do brModelo (PK, UNIQUE, FK). Coluna *Onde* indica onde a regra deverá ser garantida em etapas posteriores — sem decidir a implementação.

| Regra | Descrição | Tabelas | Onde |
|---|---|---|---|
| DLR-02 (verificação) | **`tipo_conta = 'APRENDIZ'`** — obrigatória para que as FKs compostas só aceitem contas de aprendiz; a FK composta, isoladamente, não garante essa condição | `tentativa`, `solicitacao_exclusao_conta` | **Restrição CHECK no modelo físico** |
| DLR-02 (condicional) | `nome_exibicao` obrigatório se APRENDIZ, nulo se ADMINISTRADOR | `conta` | Verificação no modelo físico (sujeita à P2) |
| RI-14 / RT-08 | Domínios: `tipo`, `situacao` (desafio e versão), `dificuldade`, `categoria`, `reconhecido` | várias | Verificação no modelo físico |
| DLR-07 | `conta.tipo` imutável | `conta` | Aplicação |
| RI-03 | Número da versão crescente no desafio | `versao_desafio` | Aplicação |
| RI-04 | No máximo uma versão ATUAL por desafio (unicidade condicional) | `versao_desafio` | Modelo físico ou aplicação |
| RI-05 | Completude para publicar (inclui ≥ 1 problema completo) | `versao_desafio`, `problema_esperado` | Aplicação (P18, P19) |
| RI-06 | Coerência entre situação do desafio e das versões | `desafio`, `versao_desafio` | Aplicação (P16) |
| RI-07 | Tentativa só para versão ATUAL de desafio PUBLICADO | `tentativa` | Aplicação |
| RI-08 | Alteração semântica após a primeira tentativa exige nova versão | `versao_desafio` | Aplicação (P17) |
| RI-09 | Imutabilidade de tentativa, observação, feedback, resultado e fundamentação | 5 tabelas | Aplicação |
| RI-10 | Falha de avaliação não cria feedback; reprocessamento não duplica | `feedback` | Aplicação (UNIQUE já garante o máximo de 1) |
| RI-11 | Resultados exatamente dos problemas da versão analisada | `resultado_problema` | Aplicação |
| RI-12 | Fundamentação só com observações da mesma tentativa e resultados reconhecidos | `fundamentacao` | Aplicação |
| RI-13 | Sem exclusão de registros históricos | históricas | `RESTRICT` (DLR-08) + aplicação |
| RI-15 | Uso único da solicitação de recuperação | `solicitacao_recuperacao_senha` | Aplicação |
| RI-16 a RI-18 | Sessões, testes de avaliação e não exposição de solução/critérios | — | Comportamento (aplicação) |
| Mínimos (1,n) | ≥ 1 versão por desafio; ≥ 1 resultado por feedback | `versao_desafio`, `resultado_problema` | Aplicação |

## 11. Normalização

**1FN — valores atômicos e sem grupos repetidos.** Atendida. Problemas esperados, critérios, observações e resultados são tabelas próprias (não listas em colunas). `localizacao` é texto livre por requisito (RQ-30); `codigo_fonte` e `alteracoes` são tratados como um valor cada (como no MM-MOD-006 §9).

**2FN — nenhuma dependência de parte de uma chave composta.** Atendida. Em `resultado_problema`, `reconhecido` depende do par (`feedback_id`, `problema_esperado_id`); a explicação educacional depende só do problema e por isso não foi copiada. `fundamentacao` não tem colunas além da chave. As demais tabelas têm PK simples.

**3FN — sem dependências transitivas.** Atendida, com uma exceção consciente:

- `tentativa` não guarda o desafio (obtido pela versão — DER-07); `observacao` não guarda aprendiz nem versão; `feedback` não guarda contagens; nenhuma tabela guarda status derivados (DER-06).
- **Desnormalização controlada (DLR-02):** em `tentativa` e `solicitacao_exclusao_conta`, `id → aprendiz_id → tipo_conta` é uma dependência transitiva. É aceita porque `tipo_conta` tem valor constante (APRENDIZ, a ser imposto por CHECK no modelo físico) e a FK composta impede divergência com `conta`; não há anomalia de atualização.
- **Redundância examinada e mantida (herdada do MER, DER-14):** `desafio.situacao` × situação das versões, coerência por RI-04 e RI-06.

## 12. Rastreabilidade

Base conceitual: **MM-MOD-006 v1.0 — elaborado, pendente de aprovação**.

| Tabela | Elemento do MM-MOD-006 | Requisitos e regras | Casos de uso |
|---|---|---|---|
| T01 `conta` | E01 Conta, E02 Aprendiz, E03 Administrador; generalização R01 | RQ-01 a RQ-04, RQ-25, RN-01, RN-02, RN-06, RN-14, RNF-01 a RNF-03 | V3, V4, A1–A4, A7, A8, AD1 |
| T02 `solicitacao_recuperacao_senha` | E04 Solicitação de recuperação de senha; R02 | RQ-02, RN-14 | V4 |
| T03 `solicitacao_exclusao_conta` | E05 Solicitação de exclusão de conta; R03 | RQ-40, RNF-07 | A4 |
| T04 `desafio` | E06 Desafio | RQ-19, RQ-26, RQ-36, RQ-39, RN-08, RN-09 | C1, AD2, AD6–AD8 |
| T05 `versao_desafio` | E07 Versão do desafio (entidade fraca); R05 | RQ-05 a RQ-08, RQ-12, RQ-16 a RQ-18, RQ-23, RQ-27, RQ-35 a RQ-37, RQ-51, RQ-52, RN-10, RNF-04, RNF-05 | C1, C2, AD2–AD6, A7, A8 |
| T06 `problema_esperado` | E08 Problema esperado; R07 | RQ-11, RQ-16, RQ-17, RQ-29 | AD2–AD4, A7, A8 |
| T07 `criterio_avaliacao` | E09 Critério de avaliação; R08 | RQ-16, RQ-27, RQ-32, RN-05 | AD2–AD5, A7 |
| T08 `tentativa` | E10 Tentativa; R04, R06 | RQ-09, RQ-10, RQ-14, RQ-15, RQ-28, RQ-44, RQ-46, RQ-47, RN-06, RN-12 | A7, A8 |
| T09 `observacao` | E11 Observação; R09 | RQ-13, RQ-30, RQ-31, RQ-33, RQ-45 | A7, A8 |
| T10 `feedback` | E12 Feedback; R10 | RQ-11, RQ-15, RQ-28, RQ-42, RQ-47, RN-03, RN-04 | A7, A8 |
| T11 `resultado_problema` | E13 Resultado do problema (entidade associativa sobre R11 avalia) | RQ-11, RQ-15, RQ-29, RQ-31, RQ-33, RN-11 | A7, A8 |
| T12 `fundamentacao` | R12 fundamenta (relacionamento N:N) | RQ-29, RQ-33, RN-11 | A7, A8 |

**Cobertura do MER:** as 13 entidades (12 + 1 associativa) estão representadas (Conta, Aprendiz e Administrador unificadas em `conta`); R01 a R12 estão representados (R01 pela coluna `tipo`; R02–R12 pelas 13 ligações); RI-01 a RI-18 estão em IR declarativas (§6–§9) ou em regras complementares (§10). Nenhum elemento sem origem no MER foi criado, exceto `tipo_conta` (DLR-02), que é decorrência da decisão de integridade.

**Requisitos sem elemento de dados** (mesma relação do MM-MOD-006 §10): RQ-20, RQ-21, RQ-22, RQ-24, RQ-38, RQ-41, RQ-43, RQ-48, RQ-49, RN-13 e RNF-06 a RNF-12. RQ-05, RQ-50 e RQ-51 são atendidos por consulta.

## 13. Pendências e limitações

### 13.1 Pendências (nenhuma resolvida por este documento)

| ID | Questão | Impacto no modelo lógico |
|---|---|---|
| P2 | Política detalhada de exclusão, anonimização e retenção (parcialmente definida pela DT-05) | Ação de exclusão das 3 FKs para `conta`; nulidade de `nome_exibicao`/`email` na anonimização; situação e unicidade de `solicitacao_exclusao_conta`; FK obrigatória em `tentativa`. |
| P10 | Abrangência da restrição temporária de login | Contador de falhas não modelado. |
| P12 | Regras de validação de senha | Sem impacto estrutural. |
| P14 | Unicidade do e-mail (hoje inferência) | UNIQUE (`email`) pode mudar de natureza. |
| P15 | Validade do mecanismo de recuperação | Possível coluna de expiração em `solicitacao_recuperacao_senha`. |
| P16 | Ciclo de vida das versões (rascunhos simultâneos, desafio arquivado) | Restrições adicionais sobre `situacao` (RI-04, RI-06). |
| P17 | Alcance de "após a primeira tentativa" | Regra RI-08; sem impacto estrutural. |
| P18 | Obrigatoriedade de `enunciado` e `alteracoes` para publicar | Hoje opcionais. |
| P19 | Mínimo de critérios por problema | Hoje (0,n). |
| P20 | Observação pode fundamentar mais de um problema? | Possível UNIQUE (`observacao_id`) em `fundamentacao`. |
| P21 | Orientação sobre justificativa no resultado | Possível coluna em `resultado_problema`. |
| P22 | Convivência de várias solicitações de recuperação ativas | Possível coluna de situação/invalidação. |
| P23 | Ordem das observações e dos problemas | Possível coluna de posição. |
| P24 | Retenção das solicitações de recuperação (e de exclusão) | Ação de exclusão das FKs para `conta`. |
| MM-REQ-001 §10 | Parâmetros adiados (sessão, idempotência, estrutura dos critérios, criação do administrador) | Fora do modelo lógico. |
| Documental | MM-MOD-006, MM-MOD-001 v1.1, MM-MOD-004 e MM-MOD-005 pendentes de aprovação; `00-estado-do-projeto.md` desatualizado | Revisar este documento se houver mudanças na aprovação. |

### 13.2 Limitações e comportamentos observados da ferramenta (brModelo 3.2)

- **Mensagem "PK é sempre ÚNICO" em `conta` (comportamento observado, não erro do arquivo atual).** Durante a construção, a IR de PK de `conta` chegou a ser exibida como não validada. A causa é a marcação "Único" do **campo** `id`, que o editor de campos do brModelo liga automaticamente porque `id` participa da UNIQUE composta (`id`, `tipo`); com ela ligada, a regra de validação da PK acusa conflito. O DDL gerado foi idêntico com e sem a marcação (`id NOT NULL PRIMARY KEY` e `UNIQUE (id, tipo)` como restrições distintas). No arquivo atual a marcação está desligada e a validação apresenta **zero IR inválidas**. Cuidado: desmarcar "Único" em `id` pelo editor remove `id` da UNIQUE (`id`, `tipo`) — não fazer.
- **Arquivo XML lógico.** Ao abrir um `.xml` lógico (inclusive exportado pelo brModelo), algumas FKs aparecem como não validadas, em quantidade variável, por causa da ordem de carregamento. Por isso o `.xml` complementar não é mantido; o `.brM3` é a referência.
- **Notação.** O brModelo não representa nulidade, domínios, verificações condicionais nem unicidade condicional (RI-04) como IR — registrados no Dicionário (DLR-09) e neste documento.
- **Disposição.** As ligações usam encaixes fixos (opção *Inteligente* desligada) para evitar cruzamentos e sobreposição de rótulos; ao mover tabelas no brModelo, pode ser necessário reajustar as linhas manualmente.

## 14. Critérios de validação e resultado

Validação executada em 24/11/2026 abrindo o `.brM3` com o próprio brModelo 3.2 (estado gravado e nova validação de cada IR, DDL de cada tabela e cardinalidades). Relatório aprovado pelo Igor (Etapa B).

| # | Critério | Resultado |
|---|---|---|
| 1 | 12 tabelas, correspondentes ao esquema aprovado | Atende (12 tabelas) |
| 2 | PKs simples e compostas | Atende (12 PKs; 2 compostas) |
| 3 | UNIQUE simples e compostas, distintas entre si | Atende (4 UNIQUE; `conta` tem (`email`) e (`id`, `tipo`) separadas) |
| 4 | FKs, inclusive compostas, referenciando as chaves corretas | Atende (13 FKs; 3 compostas — §9) |
| 5 | Obrigatoriedade das colunas | Atende (41 obrigatórias, 16 opcionais) |
| 6 | IR validadas pelo brModelo | Atende (29 de 29 validadas; 0 inválidas) |
| 7 | Cardinalidades × MM-MOD-006 | Atende (13 de 13 — §8) |
| 8 | DLR-01 a DLR-09 refletidas no modelo | Atende (§4) |
| 9 | Regras condicionais e domínios registrados | Atende (Dicionário + §10) |
| 10 | Rastreabilidade com MM-REQ-001 e MM-MOD-006 | Atende (§12; MER pendente de aprovação) |
| 11 | Pendências preservadas, sem decisões não aprovadas | Atende (§13.1) |
| 12 | Desenho sem cruzamentos desnecessários nem sobreposição de rótulos | Atende (conferido por coordenadas: 0 sobreposições) |

**Arquivo validado:** `MM-MOD-007_Modelo_Logico_Relacional.brM3` — SHA-256 `f80b0bee30de0b4aa42c5291ab530a5046e771dd97b430a70b8edaaca383dc37`.

## 15. Histórico de versões

| Versão | Data | Descrição | Status |
|---|---|---|---|
| 1.0 | 24/11/2026 | Transformação do MM-MOD-006 em 12 tabelas; DLR-01 a DLR-09; construção no brModelo 3.2; validação (Etapa B) com evidências do brModelo; ajuste da disposição visual; regras complementares, normalização, rastreabilidade e pendências. | Modelo validado; documento pendente de aprovação |

