# MM-MOD-006 — Modelo Entidade-Relacionamento (MER conceitual)

| Campo | Valor |
|---|---|
| Identificador | MM-MOD-006 |
| Versão | 1.0 |
| Status | Elaborado — pendente de aprovação |
| Fase | Modelagem |
| Data | 19/11/2026 |
| Documentos de referência | MM-REQ-001 v1.0 (20/10/2026) · MM-MOD-001 v1.1 (18/11/2026, pendente de aprovação) · MM-MOD-002 v1.1 (18/11/2026) · MM-MOD-003 v1.0 (18/11/2026) · MM-MOD-004 v1.0 (18/11/2026, pendente de aprovação) · MM-MOD-005 v1.0 (18/11/2026, pendente de aprovação) |
| Localização | `docs/03-modelagem/modelo-entidade-relacionamento/` |
| Arquivos | `MM-MOD-006_MER_Conceitual.brM3` (editável, formato nativo do brModelo 3.2) · `MM-MOD-006_MER_Conceitual.xml` (o mesmo modelo no formato XML do brModelo) · `MM-MOD-006_MER_Conceitual.png` · `MM-MOD-006_MER_Conceitual.pdf` |

> Este documento não altera requisitos, casos de uso nem decisões anteriores. Lacunas aparecem como pendências (P22 a P24) e nenhuma regra de negócio foi inventada para preenchê-las. Marcadores: **[Fato]** (consta nos documentos), **[Inferência]** (decorre deles, mas não está escrito), **[Sugestão]** e **[Pendência]**.

---

## 1. Identificação e objetivo

O MER conceitual descreve **quais dados o MergeMentor precisa guardar** e **como esses dados se relacionam**, com identificadores, cardinalidades e restrições de integridade. Ele é a ponte entre o domínio (MM-MOD-005) e o futuro **modelo lógico** do PostgreSQL (MM-REQ-001 §14, item 4).

> **Conceito — diagrama de classes × MER.** O diagrama de classes (MM-MOD-005) descreve *conceitos com comportamento*: tem operações (`publish()`, `isComplete()`), atributos derivados (`/evaluationStatus`) e composições que falam de ciclo de vida. O MER descreve *apenas o que precisa ser armazenado*: não tem operações, não guarda o que pode ser calculado e expressa as regras por cardinalidades e restrições de integridade. Por isso o MER **não é uma cópia** do diagrama de classes: alguns elementos somem (operações, derivados), outros mudam de forma (a classe de associação `IssueResult` vira entidade associativa) e a herança continua conceitual — a forma de gravá-la em tabelas é decisão do modelo lógico.

## 2. Referências utilizadas

| Documento | Uso neste artefato |
|---|---|
| MM-REQ-001 v1.0 | RQ-01 a RQ-52, RN-01 a RN-14, RNF-01 a RNF-12 e parâmetros adiados (§10). |
| MM-MOD-001 v1.1 | Limite do sistema; D20 (sem acesso administrativo a tentativas); D28 (recuperação também para administradores). |
| MM-MOD-002 v1.1 | Casos de uso; DC-17 (desafio criado como não publicado), DC-23 (sem generalização de atores). |
| MM-MOD-003 v1.0 | Fluxos A4, A7, A8, AD2–AD8, V4; DT-03 a DT-06; pendências P2, P10, P12 a P15. |
| MM-MOD-004 v1.0 | DA-01 (envio e avaliação), DA-02 (versionamento e publicação), DA-04 (recuperação de senha). |
| MM-MOD-005 v1.0 | **Referência estrutural principal**: classes, R1–R12, RC-01 a RC-16, DCL-01 a DCL-11, P16 a P21. |

## 3. Escopo do modelo

**Incluído:** contas (aprendiz e administrador), solicitações de recuperação de senha e de exclusão de conta, desafios e versões, conteúdo avaliativo (problemas esperados, critérios, solução de referência), tentativas, observações, feedback e resultado por problema esperado.

**Excluído intencionalmente:**
- Elementos do modelo lógico e físico: tabelas, chaves estrangeiras, tipos de dados, índices, `CHECK`, sequências, estratégia de mapeamento da herança.
- Mecanismos adiados para a arquitetura (MM-REQ-001 §10): sessão/token (item 1), contador e restrição de falhas de login (item 2, P10), valor e formato do mecanismo de recuperação (item 3), chave de idempotência e controle de reprocessamento (item 4), esquema das regras de correspondência e exemplos de teste (item 6).
- Fora do MVP (MM-REQ-001 §3.2): rascunhos persistidos, nota, ranking, fila de revisão de observações, comparação entre tentativas.

## 4. Critérios de identificação das entidades

Um conceito do MM-MOD-005 virou **entidade** quando atendeu a todos os critérios:

1. **Precisa ser armazenado** por exigência de requisito (não basta existir no domínio).
2. **Tem identidade própria**: é preciso distinguir uma ocorrência de outra, mesmo com valores iguais (duas observações idênticas continuam sendo duas — RQ-33).
3. **Tem cardinalidade própria** em relação a outras entidades (não ocorre "exatamente uma vez" dentro de outra).
4. **Não é derivável** de outros dados armazenados.

Caso contrário, o conceito virou **atributo** (valor que descreve outra entidade), **relacionamento** (vínculo entre entidades) ou **não foi representado** (derivado, mecanismo técnico ou fora do escopo).

### 4.1 Etapa 1 — Análise dos conceitos do MM-MOD-005

| Conceito (MM-MOD-005) | Representação no MER | Justificativa | Requisitos relacionados | Observações / pendências |
|---|---|---|---|---|
| `UserAccount` {abstract} | Entidade **Conta** (genérica) | Guarda o que é comum aos dois tipos: e-mail e hash da senha; é o alvo da recuperação de senha (DT-06). | RQ-02, RQ-03, RNF-01, RN-14 | E-mail único é [Inferência] — P14. |
| `LearnerAccount` | Entidade especializada **Aprendiz** | Tem atributo próprio (nome de exibição) e participa sozinha de tentativas e solicitações de exclusão. | RQ-01, RN-02, RN-06, RQ-40 | — |
| `AdministratorAccount` | Entidade especializada **Administrador** | Mantida para expressar a separação de privilégios (RN-02, RQ-25) e o caráter exclusivo da generalização. | RQ-25, RN-02, RNF-03 | Sem atributos próprios especificados (MM-MOD-005). |
| `Challenge` | Entidade **Desafio** | Identidade lógica estável entre versões (RQ-36) e situação no catálogo. | RQ-19, RQ-26, RQ-36, RQ-39, RN-08, RN-09 | — |
| `ChallengeVersion` | Entidade fraca **Versão do desafio** | Cada versão preserva seu conteúdo e critérios (RQ-36); a tentativa aponta para ela. | RQ-05 a RQ-08, RQ-12, RQ-16 a RQ-18, RQ-35 a RQ-37 | P16, P17, P18. |
| `ReferenceSolution` (candidata descartada no MM-MOD-005) | Atributos da Versão | Exatamente uma por versão, sem identidade própria. | RQ-12, RQ-16, RQ-17, RQ-27 | Confidencialidade é restrição de exposição (RC-13), não de armazenamento. |
| `ExpectedIssue` | Entidade **Problema esperado** | Tem identidade (é contado uma vez por tentativa — RQ-29) e se relaciona com critérios e resultados. | RQ-11, RQ-16, RQ-17, RQ-29 | — |
| `EvaluationCriterion` | Entidade **Critério de avaliação** | Um problema pode ter vários critérios (RQ-16); o grupo repetido não cabe em um atributo (1FN). | RQ-16, RQ-32, RN-05 | Estrutura interna é [PARAM] §10 item 6; P19. |
| `Attempt` | Entidade **Tentativa** | Conceito central (RN-06): envio confirmado, imutável, vinculado ao aprendiz e à versão exata. | RQ-09, RQ-10, RQ-15, RQ-46, RN-06, RN-12 | Vínculo com aprendiz depende da P2. |
| `Observation` | Entidade **Observação** | Várias por tentativa; duplicatas preservadas (RQ-33); participa do reconhecimento. | RQ-13, RQ-30, RQ-31, RQ-33 | Ordem das observações: P23. |
| `Feedback` | Entidade **Feedback** | Surge depois do envio e pode não existir (avaliação pendente — RQ-47); separado da tentativa para preservar a imutabilidade (DCL-04). | RQ-11, RQ-15, RQ-28, RQ-47 | — |
| `IssueResult` (classe de associação) | **Entidade associativa** "Resultado do problema" sobre o relacionamento **avalia** | Tem atributo (reconhecido) e precisa se relacionar com Observação; um relacionamento só pode participar de outro relacionamento se for transformado em entidade associativa. | RQ-11, RQ-15, RQ-29, RQ-33 | P20, P21. |
| `PasswordRecoveryRequest` | Entidade **Solicitação de recuperação de senha** | Várias por conta ao longo do tempo, com ciclo de vida (emitida → utilizada) e regra de uso único. | RQ-02, RN-14 | Valor do mecanismo é [PARAM] §10 item 3; P15, P22, P24. |
| `AccountDeletionRequest` | Entidade **Solicitação de exclusão de conta** | Registro exigido pela pós-condição do A4. | RQ-40 | P2. |
| `DifficultyLevel`, `ChallengeCategory`, `ChallengeStatus`, `VersionStatus` | **Atributos com domínio controlado** | Ver §4.2. | RQ-06, RQ-07, RN-08, RN-09, DC-17 | — |
| `PersonalStatus`, `EvaluationStatus` | **Não armazenados** (derivados) | RN-07 e RQ-47 os definem a partir de outros dados (existência de tentativa; existência de feedback). | RQ-05, RQ-47, RQ-50, RN-07 | — |
| `/hasAttempts`, `hasNewVersionFor()` | Não armazenados (consulta) | Deriváveis das tentativas e das versões. | RQ-18, RQ-51 | P17. |
| Sessão, contador de falhas, idempotência, exemplos de teste | Não representados | Mecanismos adiados (MM-REQ-001 §10; DCL-08). | RQ-03, RQ-34, RN-12, RNF-02 | P10. |
| Histórico de tentativas | Não é entidade | É o próprio conjunto de tentativas do aprendiz (relacionamento **realiza**). | RQ-15 | — |

### 4.2 Enumerações: atributo com domínio controlado ou entidade?

> **Conceito — domínio de um atributo.** O domínio é o conjunto de valores válidos de um atributo. Quando esse conjunto é pequeno, fechado e definido pelos requisitos, ele é uma **restrição do atributo**. Ele só vira **entidade** quando os valores têm dados próprios (por exemplo, uma descrição exibida) ou quando um usuário precisa cadastrá-los e mantê-los.

| Enumeração | Valores [Fato] | Decisão | Justificativa |
|---|---|---|---|
| Dificuldade | iniciante, intermediário, avançado (RQ-06) | Atributo da Versão com domínio controlado | Lista fechada no requisito; sem dados próprios; não há cadastro de dificuldades no MVP. |
| Categoria | 5 categorias (RQ-07) | Atributo da Versão com domínio controlado | Idem. Uma entidade Categoria seria útil se o administrador pudesse criar categorias — isso não existe no MVP. |
| Situação do desafio | não publicado, publicado, arquivado (RN-08, RN-09, DC-17) | Atributo do Desafio | Valor de ciclo de vida, sem dados próprios. |
| Situação da versão | rascunho, atual, substituída (DC-17, RQ-36, RQ-37) | Atributo da Versão | Idem. |
| Status pessoal | não iniciado, já analisado (RN-07) | **Não armazenado** | Derivado da existência de tentativa (DER-06). |
| Situação da avaliação | pendente, concluída (RQ-47) | **Não armazenado** | Derivada da existência de Feedback (DER-06). |

Como o domínio será garantido no banco (tipo enumerado, restrição de verificação ou tabela de referência) é decisão do **modelo lógico**.

## 5. Descrição das entidades

Convenções: **[id]** = identificador; **(0,1)** = atributo opcional (no brModelo, linha tracejada entre o atributo e a entidade; o identificador tem círculo preenchido); sem marca = obrigatório (1,1). Os nomes em inglês são apenas os identificadores de referência herdados do MM-MOD-005 — não são nomes de tabelas.

### 5.1 Contas e segurança

**E01 · Conta** (`UserAccount`) — Conta que se autentica por e-mail e senha. Entidade genérica de uma generalização total e exclusiva.
- Identificador: **código** [id].
- Atributos: e-mail; hash da senha.
- Obrigatoriedade: todos obrigatórios.
- Restrições: e-mail único entre as contas [Inferência — RQ-02, RQ-03; P14]; hash apropriado para senhas, nunca texto puro ou cifragem reversível (RNF-01, RC-01).

**E02 · Aprendiz** (`LearnerAccount`) — Conta criada pelo cadastro público. Herda o identificador da Conta.
- Atributo: nome de exibição (RQ-01), obrigatório.
- Restrição: o cadastro público cria apenas Aprendiz (RQ-01, RN-02, RC-04).

**E03 · Administrador** (`AdministratorAccount`) — Conta com acesso à área administrativa, criada por procedimento controlado (RQ-25; [PARAM] §10 item 7). Sem atributos próprios especificados.

**E04 · Solicitação de recuperação de senha** (`PasswordRecoveryRequest`) — Registro de cada solicitação de recuperação emitida para uma conta existente (V4.FE-01: sem conta, nada é registrado).
- Identificador: **código** [id].
- Atributos: data/hora da solicitação (obrigatório); data/hora do uso **(0,1)** — preenchido uma única vez, no uso.
- Restrições: uso único (RQ-02, RC-03). O valor do mecanismo enviado por e-mail, o prazo de validade e a convivência de várias solicitações ativas **não** são modelados ([PARAM] §10 item 3; P15; P22).

**E05 · Solicitação de exclusão de conta** (`AccountDeletionRequest`) — Registro da solicitação feita pelo aprendiz (A4).
- Identificador: **código** [id].
- Atributo: data/hora da solicitação (obrigatório).
- Restrições: situação, prazos, unicidade e tratamento posterior dependem da P2 (DT-05).

### 5.2 Desafios e conteúdo avaliativo

**E06 · Desafio** (`Challenge`) — Identidade lógica e estável do desafio e sua situação no catálogo.
- Identificador: **código** [id].
- Atributo: situação ∈ {não publicado, publicado, arquivado} (obrigatório).
- Restrições: só "publicado" aparece no catálogo e aceita tentativas (RN-08, RN-09, RC-05); não há exclusão permanente (RQ-26, DT-04).

**E07 · Versão do desafio** (`ChallengeVersion`) — **Entidade fraca**: conteúdo e conteúdo avaliativo de uma versão.
- Identificador: **Desafio + número** (número é identificador parcial, único dentro do desafio e crescente — RQ-36, RC-07 [Inferência sobre a numeração]).
- Atributos obrigatórios: número; situação ∈ {rascunho, atual, substituída}.
- Atributos **(0,1)** durante o rascunho, obrigatórios para publicar (RQ-17, DCL-09): título, descrição, dificuldade, categoria, contexto, código-fonte, solução de referência, explicação da solução.
- Atributos **(0,1)** sem obrigatoriedade definida para publicação: enunciado, alterações (RQ-08 × RQ-17 — P18).
- Restrições: ver RI-03 a RI-05 e RI-08 (§8).

> **Conceito — entidade fraca.** É a entidade cuja identificação depende de outra. "Versão 2" não identifica nada sozinha; "versão 2 do desafio X" identifica. No brModelo (notação de Heuser), a dependência é indicada pela **linha espessa** entre a Versão e o relacionamento **possui**, e o atributo **número** é marcado como identificador.

**E08 · Problema esperado** (`ExpectedIssue`) — Problema que o aprendiz deve identificar em uma versão.
- Identificador: **código** [id].
- Atributos **(0,1)** durante o rascunho: localização de referência, descrição, explicação educacional, comportamento esperado (RQ-16). Para publicar, ao menos um problema da versão deve ter os quatro preenchidos (RQ-17).

**E09 · Critério de avaliação** (`EvaluationCriterion`) — Regra estruturada usada para reconhecer um problema esperado (RQ-16, RQ-32, RN-05).
- Identificador: **código** [id].
- Atributo: definição da regra (obrigatório) [Inferência: um critério sem definição não tem sentido]. A **estrutura interna** dessa definição é [PARAM] §10 item 6 e será detalhada no projeto técnico — este modelo registra apenas que ela existe e a quem pertence.
- Restrição: não exposta antes do envio (RQ-27, RNF-04, RC-13).

### 5.3 Prática e avaliação

**E10 · Tentativa** (`Attempt`) — Envio confirmado de uma análise; imutável.
- Identificador: **código** [id].
- Atributo: data/hora do envio (obrigatório; RQ-15).
- Restrições: RI-07, RI-09 e RI-10 (§8). Não guarda a situação da avaliação (derivada) nem o desafio (obtido pela versão — DER-07).

**E11 · Observação** (`Observation`) — Observação registrada pelo aprendiz em uma tentativa.
- Identificador: **código** [id].
- Atributos obrigatórios: localização (texto livre — RQ-30), descrição, justificativa (RQ-13).
- Restrições: imutável (RQ-09); duplicatas preservadas (RQ-33); uma tentativa pode ter zero observações (RQ-45).

**E12 · Feedback** (`Feedback`) — Resultado concluído da avaliação de uma tentativa.
- Identificador: **código** [id].
- Atributo: data/hora da conclusão (obrigatório).
- Restrições: só existe quando a avaliação termina; uma falha técnica não cria Feedback (RQ-28, RQ-47); no máximo um por tentativa (RN-12).

**E13 · Resultado do problema** (`IssueResult`) — **Entidade associativa** formada pelo relacionamento **avalia** entre Feedback e Problema esperado.
- Identificador: o par **Feedback + Problema esperado** (implícito no relacionamento).
- Atributo: reconhecido ∈ {sim, não} (obrigatório).
- Restrições: RI-11 e RI-12 (§8).

> **Conceito — entidade associativa.** No MER, um relacionamento liga entidades; ele não pode, por si só, ligar-se a outro relacionamento. Como o resultado de cada problema precisa se ligar às **observações** que levaram ao reconhecimento, o relacionamento **avalia** é "promovido" a entidade associativa (o retângulo em volta do losango). É o equivalente conceitual da classe de associação do MM-MOD-005.

## 6. Atributos e identificadores

| Entidade | Identificador | Atributos obrigatórios | Atributos opcionais (0,1) |
|---|---|---|---|
| Conta | código | e-mail, hash da senha | — |
| Aprendiz | (herdado de Conta) | nome de exibição | — |
| Administrador | (herdado de Conta) | — | — |
| Solicitação de recuperação de senha | código | data/hora da solicitação | data/hora do uso |
| Solicitação de exclusão de conta | código | data/hora da solicitação | — |
| Desafio | código | situação | — |
| Versão do desafio | Desafio + número | número, situação | título, descrição, dificuldade, categoria, contexto, enunciado, código-fonte, alterações, solução de referência, explicação da solução |
| Problema esperado | código | — | localização de referência, descrição, explicação educacional, comportamento esperado |
| Critério de avaliação | código | definição da regra | — |
| Tentativa | código | data/hora do envio | — |
| Observação | código | localização, descrição, justificativa | — |
| Feedback | código | data/hora da conclusão | — |
| Resultado do problema | Feedback + Problema esperado | reconhecido | — |

**Por que "código" (identificador artificial) na maior parte das entidades (DER-03).** Os requisitos não fornecem um atributo natural que identifique observações, tentativas, problemas ou solicitações (duas observações podem ter o mesmo texto). Na Conta, o e-mail seria candidato natural, mas ele pode ser anonimizado na exclusão de conta (DT-05) e sua unicidade ainda é inferência (P14); por isso o e-mail é **identificador alternativo** (único), não o principal. A única exceção é a Versão, para a qual os requisitos definem uma identificação natural dentro do desafio (o número).

## 7. Relacionamentos e cardinalidades

> **Como ler as cardinalidades no diagrama (notação de Heuser/brModelo).** O par (mín,máx) escrito **junto a uma entidade** diz quantas ocorrências **dela** se associam a **uma** ocorrência da entidade do outro lado. Exemplo em **realiza**: junto a Tentativa está (0,n) — um aprendiz realiza de 0 a n tentativas; junto a Aprendiz está (1,1) — cada tentativa é realizada por exatamente um aprendiz. A cardinalidade **mínima** indica a participação: 0 = opcional, 1 = obrigatória.

| ID | Relacionamento | Entidades | Cardinalidade (rótulo junto à entidade) | Participação | Justificativa | Origem no MM-MOD-005 |
|---|---|---|---|---|---|---|
| R01 | Generalização | Conta → Aprendiz, Administrador | Total e exclusiva | Toda conta é de exatamente um tipo | RN-02, RQ-25; DCL-01 | R1 |
| R02 | solicita recuperação | Conta — Solicitação de recuperação | Conta (1,1) · Solicitação (0,n) | Solicitação: obrigatória; Conta: opcional | Cada solicitação pertence a uma conta existente; uma conta pode ter várias ao longo do tempo (DT-06, D28: vale para os dois tipos). | R2 |
| R03 | solicita exclusão | Aprendiz — Solicitação de exclusão | Aprendiz (1,1) · Solicitação (0,n) | Solicitação: obrigatória; Aprendiz: opcional | Só o aprendiz solicita (A4); unicidade em aberto (P2), por isso máximo n. | R3 |
| R04 | realiza | Aprendiz — Tentativa | Aprendiz (1,1) · Tentativa (0,n) | Tentativa: obrigatória; Aprendiz: opcional | Cada tentativa tem exatamente um autor (RN-06); abrir desafio não cria tentativa (RQ-10). Mínimo 1 presume que a conta (ou um registro anonimizado) continua existindo — P2. | R4 |
| R05 | possui | Desafio — Versão | Desafio (1,1) · Versão (1,n) | Ambas obrigatórias | **Relacionamento identificador** da entidade fraca. Todo desafio nasce com a primeira versão em rascunho (DC-17, AD2). | R6 |
| R06 | analisa | Versão — Tentativa | Versão (1,1) · Tentativa (0,n) | Tentativa: obrigatória; Versão: opcional | **Ponto central do versionamento**: a tentativa aponta para a versão exata, não para o desafio (RQ-18, RQ-36, RN-06). Uma nova versão não altera tentativas antigas. | R5 |
| R07 | contém | Versão — Problema esperado | Versão (1,1) · Problema (0,n) | Problema: obrigatória; Versão: opcional | Problemas pertencem à versão (RQ-18). Zero durante o rascunho; ≥ 1 completo para publicar (RQ-17, RI-05). | R7 |
| R08 | define | Problema esperado — Critério | Problema (1,1) · Critério (0,n) | Critério: obrigatória; Problema: opcional | Critérios por problema esperado (RQ-16). Mínimo 0 porque o RQ-17 não exige critério para publicar (P19). | R8 |
| R09 | registra | Tentativa — Observação | Tentativa (1,1) · Observação (0,n) | Observação: obrigatória; Tentativa: opcional | Envio vazio confirmado é válido (RQ-45); observações não existem fora da tentativa (RQ-09). | R9 |
| R10 | produz | Tentativa — Feedback | Tentativa (1,1) · Feedback (0,1) | Feedback: obrigatória; Tentativa: opcional | 0 = avaliação pendente; máximo 1 porque o reprocessamento não duplica (RQ-28, RQ-47, RN-12). | R10 |
| R11 | avalia (entidade associativa **Resultado do problema**) | Feedback — Problema esperado | Feedback (0,n) · Problema (1,n) | Feedback: obrigatória; Problema: opcional | Cada feedback registra o resultado de todos os problemas da versão analisada (≥ 1, pois a versão publicada tem ao menos um — RQ-17); um problema aparece nos feedbacks de 0 a n tentativas. A identidade do par garante que **cada problema conta no máximo uma vez** por tentativa (RQ-29). | R11 |
| R12 | fundamenta | Resultado do problema — Observação | Resultado (0,n) · Observação (0,n) | Ambas opcionais | Quais observações levaram ao reconhecimento; várias podem apontar para o mesmo problema (RQ-29, RQ-33). Observação sem vínculo com resultado reconhecido é **não reconhecida**, sem ser rotulada como errada (RN-11). Máximo do lado Resultado: P20. | R12 |

### 7.1 Relacionamentos pedidos que não foram criados diretamente

| Relação pedida | Tratamento | Motivo |
|---|---|---|
| Versão — Critério de avaliação | **Sem relacionamento direto**; o vínculo é Versão → Problema → Critério | O RQ-16 define critérios **por problema esperado**. Um relacionamento direto seria redundante (derivável pelo caminho R07 + R08) e poderia ficar inconsistente com ele. |
| Tentativa — Desafio | **Sem relacionamento direto** | O desafio é obtido pela versão (R06 + R05). Guardá-lo também na tentativa criaria uma dependência transitiva (DER-07). |
| Usuário — sessões | Não modelado | Mecanismo de sessão é [PARAM] §10 item 1; a invalidação (RN-14) é restrição de comportamento (RI-16). |

### 7.2 Diferenças em relação ao diagrama de classes

| MM-MOD-005 | MER | Por quê |
|---|---|---|
| Composições (◆) R6–R10 | Relacionamentos com mínimo 1 do lado do "todo" | O MER não tem composição; a dependência de existência é expressa pela cardinalidade mínima (1,1) e, na Versão, pela entidade fraca. |
| `IssueResult` classe de associação | Entidade associativa sobre **avalia** | Mesmo significado; é a forma do MER de permitir o relacionamento **fundamenta**. |
| `/evaluationStatus`, `/hasAttempts` e operações | Removidos | Derivados e comportamento não são armazenados. |
| `{ordered}` nas versões | Atributo número | A ordem é dada pelo número, identificador parcial. |

## 8. Regras de integridade

Classificação: **estrutural** = expressa pelo próprio diagrama (identificador, cardinalidade); **complementar** = não cabe na notação do MER e é registrada em texto (e no diagrama, em anotação); **de comportamento** = garantida pela aplicação/arquitetura, registrada aqui porque restringe os dados.

| ID | Regra | Tipo | Origem |
|---|---|---|---|
| RI-01 | Toda entidade tem identificador único; o e-mail da Conta é identificador alternativo (único). | Estrutural (e-mail: complementar) | RQ-02, RQ-03; P14 |
| RI-02 | Toda Conta é Aprendiz ou Administrador, nunca ambos. | Estrutural (generalização t,e) | RN-02, RQ-25, DCL-01 |
| RI-03 | A Versão é identificada por Desafio + número; o número é único e crescente dentro do desafio. | Estrutural (entidade fraca) + complementar (crescente) | RQ-36, RC-07 |
| RI-04 | Cada desafio tem no máximo uma versão "atual"; desafio "publicado" ou "arquivado" tem exatamente uma. | Complementar | RQ-36, RQ-39, RC-07, DCL-03 |
| RI-05 | Versão "atual" ou "substituída" satisfaz a completude do RQ-17 (inclui ≥ 1 problema esperado completo). | Complementar | RQ-17, RC-08 (P18, P19) |
| RI-06 | Desafio "não publicado" só tem versões "rascunho"; só desafio "publicado" aparece no catálogo e aceita tentativas. | Complementar [Inferência para a 1ª parte, de DC-17 e AD6] | RN-08, RN-09, RC-05 |
| RI-07 | Uma tentativa só é registrada para a versão "atual" de um desafio "publicado", no momento do envio. | De comportamento | RQ-19, RQ-37, RQ-52, RC-06 |
| RI-08 | Após a primeira tentativa, a versão só aceita correção editorial; alteração semântica exige nova versão ou novo desafio. | De comportamento | RQ-18, RQ-35, RN-10, RC-09 (P17) |
| RI-09 | Tentativa, Observação, Feedback, Resultado do problema e o vínculo **fundamenta** não mudam depois de criados. | De comportamento | RQ-09, RQ-15, RQ-46, RNF-05, RC-10 |
| RI-10 | No máximo um Feedback por tentativa; falha de avaliação não cria Feedback nem apaga a tentativa; reprocessar não cria tentativa nem duplica resultados. | Estrutural (0,1) + de comportamento | RQ-28, RQ-47, RN-12, RC-16 |
| RI-11 | Um Feedback tem exatamente um Resultado para cada Problema esperado **da versão analisada pela sua tentativa** — e nenhum de outra versão. | Complementar (envolve três relacionamentos) | RQ-11, RQ-15, RQ-29, RC-11 |
| RI-12 | **fundamenta** só liga observações da mesma tentativa do feedback e só a resultados com reconhecido = sim. | Complementar | RQ-29, RQ-33, RC-12 |
| RI-13 | Integridade referencial e preservação histórica: Desafio, Versão, Tentativa e seus dependentes não são excluídos (nem pelo aprendiz, nem pela interface administrativa); uma versão referenciada por tentativas nunca é removida. | Complementar + de comportamento | RQ-14, RQ-26, DT-04, RC-15, RNF-05 |
| RI-14 | Situação do desafio, situação da versão, dificuldade e categoria só aceitam os valores dos seus domínios (§4.2). | Complementar (domínio) | RQ-06, RQ-07, DC-17 |
| RI-15 | Solicitação de recuperação já utilizada (data/hora do uso preenchida) não pode ser usada de novo. | Complementar | RQ-02, RC-03 |
| RI-16 | Alterar ou redefinir a senha invalida todas as sessões da conta; o hash nunca guarda a senha em texto puro. | De comportamento | RQ-02, RQ-03, RN-14, RNF-01, DT-03 |
| RI-17 | Testes de avaliação (AD5) não criam Tentativa. | De comportamento | RQ-34, RC-14 |
| RI-18 | Solução de referência, explicação e critérios não são expostos antes do envio. | De comportamento (exposição, não armazenamento) | RQ-12, RQ-27, RN-03, RNF-04, RC-13 |

As regras **complementares** são candidatas a restrições declarativas no modelo lógico (unicidade, verificação, chaves compostas) ou a regras da aplicação; essa escolha não pertence ao modelo conceitual.

## 9. Considerações de normalização

> **Conceito — normalização no nível conceitual.** As formas normais foram definidas para tabelas, mas a pergunta por trás delas vale aqui: *cada fato está guardado em um único lugar, junto do que ele realmente descreve?* No MER, isso é verificado pelas **dependências funcionais** (A → B: conhecido A, B fica determinado). A normalização formal será repetida no modelo lógico.

**1FN — valores atômicos, sem grupos repetidos.**
- Critérios de avaliação (vários por problema) e problemas esperados (vários por versão) seriam grupos repetidos se fossem atributos; por isso são entidades (R07, R08).
- Nenhum atributo multivalorado foi usado.
- "Localização" da observação é texto livre por requisito (RQ-30): é um valor atômico do ponto de vista do domínio, mesmo que contenha "linha 12, método X".
- "Código-fonte" e "alterações" são tratados como um valor cada. Se o projeto técnico decidir representar as alterações em partes (arquivos, trechos), isso será revisto. [Inferência]

**2FN — nada depende de parte de um identificador composto.**
- Versão (Desafio + número): título, código-fonte etc. dependem da versão inteira, não só do desafio — é exatamente por isso que estão na Versão, e não no Desafio (DCL-02). A situação do catálogo depende só do Desafio e por isso está no Desafio.
- Resultado do problema (Feedback + Problema): "reconhecido" depende do par; a explicação educacional depende só do Problema e por isso **não** é copiada para o resultado (DCL-06).

**3FN — sem dependências transitivas.**
- Tentativa não guarda o desafio: Tentativa → Versão → Desafio (DER-07).
- Observação não guarda o aprendiz nem a versão: obtidos pela tentativa.
- Feedback não guarda quantidade de problemas reconhecidos: derivável dos resultados.
- Aprendiz não guarda status por desafio: derivável das tentativas (RN-07).

**Redundâncias examinadas e mantidas conscientemente.**
- **Situação do Desafio × situação das Versões (DER-14).** "Não publicado" poderia ser deduzido de "não existe versão atual", mas "arquivado" não pode ser deduzido das versões (no arquivamento a versão continua "atual" — DCL-03). Manter a situação no Desafio evita uma regra de derivação parcial; a coerência entre as duas é garantida por RI-04 e RI-06.
- **Situação "atual" × relacionamento "versão atual" (DER-13).** Representar a versão atual por um atributo **e** por um relacionamento seria redundante; escolheu-se apenas o atributo.

**Preservação histórica (verificação específica).**
- A tentativa aponta para a versão exata (R06) e nunca para o desafio; publicar nova versão cria nova ocorrência de Versão e muda a anterior para "substituída", sem tocar nas tentativas (RQ-36, RQ-51).
- Análise e resultado ficam em entidades diferentes (Tentativa/Observação × Feedback/Resultado): cada uma é escrita uma única vez — a análise no envio e o resultado na conclusão (DCL-04, RI-09).
- Problemas não reconhecidos ficam registrados explicitamente (Resultado com reconhecido = não), e observações não reconhecidas continuam armazenadas (RQ-11, RQ-33).
- **Risco registrado:** correções editoriais (RQ-18) alteram o texto da própria versão depois de existirem tentativas. Pela RQ-18 elas não mudam o sentido, então o feedback preservado continua válido (DCL-06) — mas o texto exato visto pelo aprendiz não fica guardado. Isso é coerente com os requisitos; se no futuro for necessário auditar o texto exato, será uma nova exigência, não uma correção deste modelo.

## 10. Rastreabilidade com requisitos

| Entidade / relacionamento | Requisitos e regras | Casos de uso | Atividades | MM-MOD-005 |
|---|---|---|---|---|
| Conta | RQ-02, RQ-03, RN-14, RNF-01, RNF-02 | A1, A3, AD1, V4 | DA-03, DA-04 | `UserAccount` |
| Aprendiz | RQ-01, RQ-04, RN-01, RN-02, RN-06 | V3, A1–A4, A7, A8 | DA-01, DA-03 | `LearnerAccount` |
| Administrador | RQ-25, RN-02, RNF-03 | AD1–AD8 | DA-02 | `AdministratorAccount` |
| Solicitação de recuperação de senha | RQ-02, RN-14 | V4 | DA-04 | `PasswordRecoveryRequest` |
| Solicitação de exclusão de conta | RQ-40, RNF-07 | A4 | — | `AccountDeletionRequest` |
| Desafio | RQ-19, RQ-26, RQ-36, RQ-39, RN-08, RN-09 | C1, AD2, AD6–AD8 | DA-01, DA-02 | `Challenge` |
| Versão do desafio | RQ-05–RQ-08, RQ-12, RQ-16–RQ-18, RQ-23, RQ-27, RQ-35–RQ-37, RQ-51, RQ-52, RN-10, RNF-04, RNF-05 | C1, C2, AD2–AD6, A7, A8 | DA-01, DA-02 | `ChallengeVersion` |
| Problema esperado | RQ-11, RQ-16, RQ-17, RQ-29 | AD2–AD4 (SC-01), A7, A8 | DA-02 | `ExpectedIssue` |
| Critério de avaliação | RQ-16, RQ-27, RQ-32, RN-05 | AD2–AD5 (SC-01), A7 | DA-01, DA-02 | `EvaluationCriterion` |
| Tentativa | RQ-09, RQ-10, RQ-14, RQ-15, RQ-28, RQ-44, RQ-46, RQ-47, RN-06, RN-12 | A7, A8 | DA-01 | `Attempt` |
| Observação | RQ-13, RQ-30, RQ-31, RQ-33, RQ-45 | A7, A8 | DA-01 | `Observation` |
| Feedback | RQ-11, RQ-15, RQ-28, RQ-42, RQ-47, RN-03, RN-04 | A7, A8 | DA-01 | `Feedback` |
| Resultado do problema (avalia) | RQ-11, RQ-15, RQ-29, RQ-31, RQ-33, RN-11 | A7, A8 | DA-01 | `IssueResult` |
| fundamenta | RQ-29, RQ-33, RN-11 | A7, A8 | DA-01 | R12 |

**Requisitos sem elemento de dados (verificação de completude).** RQ-20, RQ-21, RQ-22, RQ-43, RQ-49, RN-13 (texto não enviado não é persistido); RQ-24 (paginação); RQ-38 (comportamento de interface); RQ-41 (fora do MVP); RQ-48 (ausência intencional de vínculo Administrador–Tentativa, D20); RNF-06 a RNF-12 (qualidades técnicas). RQ-05, RQ-50 e RQ-51 são atendidos por **consulta** sobre tentativas e versões (DER-06).

## 11. Decisões e pendências

### 11.1 Decisões de modelagem

Prefixo **DER**, para não colidir com D (MM-MOD-001), DC (MM-MOD-002), DT (MM-MOD-003), DM (MM-MOD-004) e DCL (MM-MOD-005). Todas são **propostas pendentes da sua aprovação**.

| ID | Decisão | Alternativa considerada | Consequência |
|---|---|---|---|
| DER-01 | MER conceitual na notação de Chen adaptada por Heuser (a do brModelo), sem chaves estrangeiras, tipos ou tabelas. | Já desenhar o modelo lógico. | Mantém a separação entre fases; o lógico será derivado deste. |
| DER-02 | A generalização Conta → Aprendiz/Administrador (total e exclusiva) é mantida no conceitual; **a forma de gravá-la** (uma tabela, uma por subtipo etc.) fica para o modelo lógico. | Resolver a herança já aqui com um atributo "tipo". | Fiel à DCL-01. Ver divergência nº 1 (§12). |
| DER-03 | Identificador artificial "código" onde não há identificador natural; e-mail como identificador alternativo da Conta. | E-mail como identificador principal. | O identificador não muda se o e-mail for anonimizado (DT-05) ou se a P14 mudar a regra de unicidade. |
| DER-04 | Versão do desafio como entidade fraca (Desafio + número). | Versão com "código" próprio e regra textual "número único por desafio". | A unicidade do número por desafio fica expressa na estrutura (RI-03). |
| DER-05 | Enumerações fechadas como atributos com domínio controlado. | Entidades Dificuldade, Categoria, Situação. | Modelo mais simples; se o MVP passar a permitir cadastro de categorias, Categoria vira entidade. |
| DER-06 | Status pessoal, "Nova versão disponível", situação da avaliação e "possui tentativas" não são armazenados. | Atributos guardados. | Evita inconsistência com RN-07 e RQ-47 (DCL-07). Desempenho das consultas é tema da arquitetura. |
| DER-07 | Tentativa ligada apenas à Versão. | Ligar também ao Desafio. | Sem dependência transitiva; o versionamento fica com um só caminho. |
| DER-08 | Feedback como entidade separada, com Tentativa (1,1) — Feedback (0,1). | Fundir o Feedback na Tentativa com atributos opcionais. | A tentativa não é alterada depois do envio (RQ-09); "pendente" = ausência de Feedback. |
| DER-09 | Resultado do problema como entidade associativa sobre **avalia**, com o relacionamento **fundamenta** para Observação. | Entidade comum com dois relacionamentos; atributo "reconhecido" na Observação. | RQ-29 garantido pela identidade do par; observações não são alteradas. |
| DER-10 | Critério de avaliação como entidade com "definição da regra", sem estrutura interna. | Atributo multivalorado do problema. | Respeita a 1FN e o [PARAM] §10 item 6. |
| DER-11 | Solução de referência e explicação como atributos da Versão. | Entidade própria. | Coerente com o MM-MOD-005 §5.2. |
| DER-12 | Não modelar sessão, contador de falhas, valor do mecanismo de recuperação, chave de idempotência e exemplos de teste. | Entidades Sessão, Tentativa de login, Token, Caso de teste. | Respeita a MM-REQ-001 §10 e a P10; regras ficam como RI de comportamento. |
| DER-13 | Versão atual representada pela situação da versão, sem relacionamento "versão atual". | Relacionamento Desafio —(0,1)— Versão atual. | Evita redundância; RI-04 garante a unicidade. |
| DER-14 | Situação do Desafio armazenada, apesar de "não publicado" ser parcialmente derivável. | Derivar a situação das versões. | "Arquivado" não é derivável (DCL-03); coerência por RI-04/RI-06. |
| DER-15 | No brModelo: atributos opcionais com a linha tracejada da ferramenta; entidade fraca com linha espessa; regras complementares em anotações de texto. | Notações não suportadas pela ferramenta. | Não distorce a notação; o texto completo das regras está na §8. |

### 11.2 Novas pendências

Numeração global, contínua após a P21 (MM-MOD-005 §11). P1–P21 e os parâmetros da MM-REQ-001 §10 foram verificados antes de numerar.

| ID | Descrição | Afeta | Impacto no modelo |
|---|---|---|---|
| P22 | Uma nova solicitação de recuperação invalida as anteriores ainda não utilizadas, ou várias podem estar válidas ao mesmo tempo? A MM-REQ-001 exige uso único (RQ-02), mas não trata da convivência. | V4, DA-04 | Pode exigir um atributo de situação/invalidação em Solicitação de recuperação, ou apenas uma regra de comportamento. Relaciona-se com P15 e [PARAM] §10 item 3. |
| P23 | A ordem em que o aprendiz registrou as observações (e a ordem de exibição dos problemas esperados no feedback) precisa ser preservada? A RQ-15 exige preservar "a análise", sem falar em ordem. | A7, A8 | Possível atributo "posição" em Observação e/ou Problema esperado. |
| P24 | Por quanto tempo as solicitações de recuperação de senha (e seus registros de data/hora) devem ser mantidas, considerando a minimização de dados (RNF-07)? | V4 | Política de retenção de E04; relaciona-se com P2 e com o [PARAM] §10 item 8. |

### 11.3 Pendências existentes com impacto neste modelo

| ID | Impacto |
|---|---|
| P2 | R04 com mínimo 1 do lado Aprendiz presume que a conta, ou um registro anonimizado, continua existindo após a exclusão (DT-05). Se a política apagar a conta, a cardinalidade passa a (0,1). Define também se e-mail e nome de exibição são anonimizados e se a Solicitação de exclusão tem situação e é única. |
| P10 | Contador de falhas e restrição temporária não modelados até se definir a abrangência. |
| P14 | Unicidade do e-mail (RI-01) é inferência. |
| P15 | Validade da Solicitação de recuperação (possível atributo de expiração). |
| P16 | Quantas versões "rascunho" podem coexistir; versões de desafio arquivado; arquivamento de desafio não publicado — restrições adicionais sobre as situações (RI-04, RI-06). |
| P17 | Se a regra "após a primeira tentativa" vale por desafio ou por versão (RI-08); não altera a estrutura. |
| P18 | Se enunciado e alterações entram na completude (RI-05); hoje opcionais. |
| P19 | Se a completude exige ≥ 1 critério por problema; hoje R08 tem mínimo 0. |
| P20 | Máximo do lado Resultado em **fundamenta** (hoje n; poderia ser 1). |
| P21 | Possível atributo de orientação sobre justificativa no Resultado do problema (RQ-31). |
| [PARAM] §10 | Itens 1, 2, 3, 4, 6, 7 e 8: sessão, restrição de login, mecanismo de recuperação, idempotência e reprocessamento, estrutura dos critérios e exemplos de teste, criação do administrador, retenção. |

## 12. Revisão final e divergências

### 12.1 Revisão de consistência (Etapa 6)

| # | Critério | Resultado |
|---|---|---|
| 1 | Compatibilidade com o MM-REQ-001 | Atende. Cada entidade, atributo e relacionamento cita a origem; requisitos sem elemento de dados estão justificados (§10). |
| 2 | Compatibilidade com o MM-MOD-005 | Atende. As 13 classes estão representadas (12 entidades + 1 associativa); R1–R12 correspondem a R01–R12 (§7, coluna de origem); RC-01 a RC-16 estão em RI-01 a RI-18. Diferenças de notação explicadas na §7.2. |
| 3 | Casos de uso | Atende. A4 (registro da solicitação), A7 (tentativa, observações, avaliação pendente), A8 (feedback mais recente, por consulta), AD2–AD8 (situações e versões) e V4 (solicitação e uso único) têm os dados necessários. |
| 4 | Diagramas de atividades | Atende. As decisões do DA-01 ("aceita tentativas?", "versão atual?", "avaliação concluída?") usam a situação do desafio, a situação da versão e a existência de Feedback; as do DA-02 ("existe tentativa?", completude) usam R06 e RI-05; o DA-04 usa E04. |
| 5 | Preservação do histórico de tentativas | Atende: R06 para a versão exata, RI-09, RI-10, RI-13; risco editorial registrado (§9). |
| 6 | Integridade do versionamento | Atende: entidade fraca (RI-03), uma versão atual (RI-04), completude (RI-05), regra semântica (RI-08). |
| 7 | Coerência das cardinalidades | Atende; conferidas uma a uma contra o MM-MOD-005 e reabertas no próprio brModelo (22 cardinalidades no arquivo). |
| 8 | Entidades desnecessárias | Nenhuma. Administrador não tem atributos, mas é necessário para a generalização exclusiva (DER-02). |
| 9 | Redundâncias relevantes | Nenhuma não justificada; DER-13 e DER-14 explicam as examinadas. |
| 10 | Rastreabilidade | Atende (§10). |

### 12.2 Divergências com documentos anteriores e com o pedido

Nenhum documento anterior foi alterado.

| # | Documento | Divergência | Tratamento |
|---|---|---|---|
| 1 | MM-MOD-005, DCL-01 e §15 | Afirma que "a forma de persistir a herança fica para o MER". Persistir (mapear para tabelas) é decisão do **modelo lógico**; o MER conceitual apenas mantém a generalização. | DER-02: decisão adiada para o modelo lógico. Sugere-se ajustar o texto do MM-MOD-005 ao aprová-lo. |
| 2 | Pedido do MM-MOD-006 (Etapa 3) | Pede analisar "Versão e critérios de avaliação"; no MM-MOD-005 e no RQ-16 os critérios pertencem ao problema esperado. | Sem relacionamento direto (§7.1). |
| 3 | Pedido do MM-MOD-006 (§4) | Lista as enumerações `DifficultyLevel`, `ChallengeStatus`, `EvaluationStatus`; o MM-MOD-005 tem também `ChallengeCategory`, `VersionStatus` e `PersonalStatus`. | As seis foram analisadas (§4.2). |
| 4 | `docs/00-estado-do-projeto.md` (13/11/2026) | Desatualizado (não registra MM-MOD-003 a MM-MOD-005) **e usa uma numeração de pendências diferente da global**: lá P2 = "descrições dos casos de uso", P3 = "política de retenção", P4 = "parâmetros técnicos"; na numeração global (MM-MOD-003 §4) P2 = exclusão de conta, P3 = segurança administrativa, P4 = exclusão de desafios. | Proposta de atualização ao Igor, não aplicada. Este documento usa a numeração global. |
| 5 | MM-MOD-001 v1.1, MM-MOD-004 v1.0 e MM-MOD-005 v1.0 | Ainda pendentes de aprovação. | Usados como versões mais recentes; mudanças na aprovação exigem revisar este documento. |
| 6 | Pedido do MM-MOD-006 (§7) | Caminho pedido: `docs/03-modelagem/MM-MOD-006_...md`; os modelos anteriores usam subpastas por artefato (precedente do MM-MOD-005, divergência nº 8). | Arquivos salvos em `docs/03-modelagem/modelo-entidade-relacionamento/`, mantendo o padrão. |

### 12.3 Arquivos e limitações

- **`MM-MOD-006_MER_Conceitual.brM3`** — arquivo nativo do brModelo 3.2. Foi gerado pelo **próprio código do brModelo 3.2** (o `brModelo.jar` do repositório oficial), que carregou o modelo, salvou o `.brM3` e o reabriu para conferência: 12 entidades, 1 entidade associativa, 1 especialização reconhecida como **total e exclusiva** com Conta como pai, 10 relacionamentos, 39 atributos e 22 cardinalidades. O arquivo não foi aberto na interface gráfica do brModelo no Windows.
- **`MM-MOD-006_MER_Conceitual.xml`** — o mesmo modelo no formato XML do brModelo (também abre pelo menu *Abrir*). A linha espessa da entidade fraca é preservada nos dois formatos.
- **`.png` e `.pdf`** — renderizados pelo motor de desenho do brModelo em alta resolução; o PDF contém a imagem (não é vetorial), pois o ambiente de geração não tinha conversor vetorial disponível.
- Os atributos usam largura fixa (*Autosize* desligado) para que as linhas fiquem presas ao círculo em qualquer sistema. Se você religar o *Autosize* de um atributo com texto à esquerda, reposicione a linha dele.
- Limitações da notação, tratadas por anotação e pela §8: o brModelo não expressa restrições entre relacionamentos (RI-11, RI-12), unicidade de atributo não identificador (e-mail) nem atributos derivados.

## 13. Histórico de versões

| Versão | Data | Descrição | Status |
|---|---|---|---|
| 1.0 | 19/11/2026 | Análise dos conceitos do MM-MOD-005; 12 entidades e 1 entidade associativa; relacionamentos R01–R12; regras de integridade RI-01 a RI-18; normalização; rastreabilidade; decisões DER-01 a DER-15; pendências P22 a P24; diagrama no brModelo (`.brM3`, `.xml`, `.png`, `.pdf`). | Pendente de aprovação |
