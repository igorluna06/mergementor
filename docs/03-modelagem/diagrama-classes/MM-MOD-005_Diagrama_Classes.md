# MM-MOD-005 — Diagrama de Classes (modelo conceitual do domínio)

| Campo | Valor |
|---|---|
| Identificador | MM-MOD-005 |
| Versão | 1.0 |
| Status | Elaborado — pendente de aprovação |
| Fase | Modelagem |
| Data | 18/11/2026 |
| Documentos de referência | MM-REQ-001 v1.0 (20/10/2026) · MM-MOD-001 v1.1 (18/11/2026, pendente de aprovação) · MM-MOD-002 v1.1 (18/11/2026) · MM-MOD-003 v1.0 (18/11/2026) · MM-MOD-004 v1.0 (18/11/2026, pendente de aprovação) |
| Localização | `docs/03-modelagem/diagrama-classes/` |
| Arquivos | `MM-MOD-005_Diagrama_Classes.drawio` (editável) · `MM-MOD-005_Diagrama_Classes.pdf` (vetorial) |

> Este documento não altera requisitos, casos de uso nem decisões anteriores. Lacunas aparecem como pendências (P16 a P21), e nenhum comportamento foi inventado para preenchê-las. Marcadores usados: **[Fato]** (consta nos documentos), **[Inferência]** (decorre deles, mas não está escrito), **[Sugestão]** e **[Pendência]**.

---

## 1. Objetivo

Representar a **estrutura conceitual do domínio** do MergeMentor: os conceitos que o sistema precisa conhecer, as informações que eles guardam, como se relacionam e quais regras de negócio limitam essas relações.

**Para que serve no projeto.** Os casos de uso (MM-MOD-002/003) e as atividades (MM-MOD-004) mostram o que acontece. O diagrama de classes mostra **sobre o que** essas ações operam. Ele será a base para o modelo entidade-relacionamento (MM-REQ-001 §14, item 4) e, depois, para o modelo de domínio da arquitetura. O modelo é conceitual: descreve o problema e não a solução técnica.

## 2. Referências utilizadas

| Documento | Uso neste artefato |
|---|---|
| MM-REQ-001 v1.0 | RQ-01 a RQ-52, RN-01 a RN-14, RNF-01 a RNF-12; parâmetros adiados (§10). |
| MM-MOD-001 v1.1 | Atores, limite do sistema e interações I1 a I15; D7, D26 e D28. |
| MM-MOD-002 v1.1 | Casos de uso e DC-01 a DC-35 (em especial DC-11, DC-12, DC-17, DC-23 e DC-24); S2 a S4. |
| MM-MOD-003 v1.0 | Fluxos, SC-01, DT-01 a DT-06, pendências P2, P10 e P12 a P15. |
| MM-MOD-004 v1.0 | DA-01 (envio e avaliação) e DA-02 (preparação, versionamento e publicação). |

## 3. Escopo da modelagem

**Incluído:** contas e seus tipos, recuperação de senha, solicitação de exclusão de conta, desafio e versões, conteúdo avaliativo (problemas esperados, critérios e solução de referência), tentativa, observações, feedback e resultado por problema esperado.

**Excluído intencionalmente:**
- Elementos técnicos (controllers, services, repositories, DTOs, componentes de interface), tabelas, chaves e tipos de Java ou PostgreSQL.
- Mecanismos adiados para a arquitetura (MM-REQ-001 §10): sessão e token, contador e restrição de falhas, idempotência, esquema das regras de correspondência e exemplos de teste.
- Funcionalidades fora do MVP (MM-REQ-001 §3.2): rascunhos persistidos, nota, ranking, fila de revisão de observações, comparação entre tentativas.

## 4. Critérios para identificação das classes

Um conceito vira classe quando atende **a todos** os critérios abaixo:

1. **Identidade própria:** precisamos distinguir uma ocorrência de outra (duas tentativas iguais continuam sendo tentativas diferentes).
2. **Informação persistente com base em requisito:** guarda dados que o sistema precisa lembrar.
3. **Regras de negócio próprias ou ciclo de vida:** por exemplo, imutabilidade, estados ou multiplicidades restritas.
4. **Pertence ao problema, não à solução:** existiria mesmo que a tecnologia mudasse.

O conceito **não** vira classe quando: é apenas um papel de quem usa o sistema (ator); é um valor que pode ser derivado de outros dados; é um mecanismo técnico adiado; ou está fora do escopo do MVP.

> **Conceito UML — ator × classe.** Um ator (Visitante, Aprendiz autenticado, Administrador) é um *papel externo* que interage com o sistema. Uma classe é um *conceito que o sistema guarda*. Por isso a DC-23 ("não há generalização entre atores nem ator abstrato Usuário") continua válida: ela trata dos atores. A conta, que é o que o sistema realmente registra, é modelada aqui (DCL-01).

## 5. Levantamento das classes

### 5.1 Classes confirmadas

| # | Classe | Responsabilidade no domínio | Principais informações | Requisitos / casos de uso | Justificativa |
|---|---|---|---|---|---|
| 1 | `UserAccount` {abstract} | Conta que se autentica por e-mail e senha | e-mail, hash da senha | RQ-02, RQ-03, RNF-01, RN-14; A1, A3, AD1, V4; DT-03, DT-06 | Senha, recuperação, alteração de senha e invalidação de sessões valem para os dois tipos de conta (DT-03, DT-06). |
| 2 | `LearnerAccount` | Conta criada no cadastro público | nome de exibição | RQ-01, RQ-04, RN-02, RN-06; V3, A4, A7, A8 | Somente ela tem tentativas e solicitação de exclusão de conta. |
| 3 | `AdministratorAccount` | Conta com acesso à área administrativa | (nenhum atributo próprio especificado) | RQ-25, RN-02, RNF-03; AD1–AD8 | Distingue o privilégio administrativo. É criada por procedimento controlado (RQ-25; §10, item 7). |
| 4 | `PasswordRecoveryRequest` | Mecanismo temporário de recuperação emitido para uma conta | momento da solicitação e momento do uso | RQ-02, RN-14; V4; DT-06; P15 | Tem ciclo de vida (emitido → utilizado) e uma regra própria: **uso único**. |
| 5 | `AccountDeletionRequest` | Registro da solicitação de exclusão de conta | momento da solicitação | RQ-40; A4; DT-05; P2 | A pós-condição do A4 é "a solicitação foi registrada". |
| 6 | `Challenge` | Identidade lógica e estável do desafio, ciclo de vida no catálogo | status (não publicado, publicado, arquivado) | RQ-19, RQ-26, RQ-36, RQ-39, RN-07–RN-09; C1, AD2, AD6–AD8 | RQ-36 exige uma identidade estável entre versões. |
| 7 | `ChallengeVersion` | Conteúdo e conteúdo avaliativo de uma versão | número, status, título, descrição, dificuldade, categoria, contexto, enunciado, código, alterações, solução de referência e explicação | RQ-05–RQ-08, RQ-12, RQ-16–RQ-18, RQ-27, RQ-35–RQ-37, RQ-51; C2, AD2–AD6 | RQ-36: cada versão preserva seu próprio conteúdo e critérios. As tentativas apontam para ela. |
| 8 | `ExpectedIssue` | Problema que o aprendiz deve identificar | localização de referência, descrição, explicação educacional, comportamento esperado | RQ-11, RQ-16, RQ-17, RQ-29; SC-01, A8 | Tem identidade (é contado uma vez por tentativa), atributos próprios e critérios. |
| 9 | `EvaluationCriterion` | Critério estruturado usado para reconhecer um problema esperado | estrutura definida no projeto técnico | RQ-16, RQ-32, RN-05; SC-01, AD5 | O conceito existe nos requisitos; somente seu esquema foi adiado (§10, item 6). |
| 10 | `Attempt` | Envio confirmado de uma análise, imutável e vinculado à versão exata | data e hora do envio; situação da avaliação (derivada) | RQ-09, RQ-10, RQ-15, RQ-28, RQ-46, RQ-47, RN-06, RN-12; A7, A8 | Conceito central do domínio (RN-06). |
| 11 | `Observation` | Observação registrada pelo aprendiz em uma tentativa | localização textual, descrição, justificativa | RQ-13, RQ-30, RQ-31, RQ-33; A7 | Uma tentativa tem várias; cada uma pode ou não ser reconhecida (RQ-33). |
| 12 | `Feedback` | Resultado concluído da avaliação de uma tentativa | momento da conclusão | RQ-11, RQ-15, RQ-28, RQ-47; A7, A8 | Surge **depois** do envio e pode não existir (avaliação pendente). Ver DCL-04. |
| 13 | `IssueResult` (classe de associação) | Resultado de um problema esperado em um feedback | reconhecido ou não | RQ-11, RQ-15, RQ-29, RQ-33 | Registra "identificados e não identificados" e liga as observações que levaram ao reconhecimento. Ver DCL-05. |

**Enumerações** (valores fechados definidos nos requisitos ou nos modelos): `DifficultyLevel` (RQ-06), `ChallengeCategory` (RQ-07), `ChallengeStatus` (RN-08, RN-09, DC-17), `VersionStatus` (DC-17, RQ-36, RQ-37), `PersonalStatus` (RQ-05, RQ-50, RN-07) e `EvaluationStatus` (RQ-47).

### 5.2 Candidatas avaliadas e descartadas como classe própria

| Candidata | Decisão | Justificativa |
|---|---|---|
| `ReferenceSolution` (classe) | Atributos de `ChallengeVersion` | São só dois valores (solução e explicação), sem identidade nem ciclo de vida próprios, e existem exatamente uma vez por versão. A confidencialidade (RQ-27) é uma restrição de exposição, registrada em nota. |
| `EvaluationTestCase` (exemplos do AD5) | Não representada | RQ-34 exige apenas que o teste não gere tentativas. Se os exemplos serão guardados é decisão do projeto técnico: o "conjunto de testes positivos e negativos por desafio" está na MM-REQ-001 §10, item 6 [PARAM]. |
| Atributo `role` em vez de herança de contas | Alternativa à DCL-01 | Ver DCL-01. |
| Status de avaliação `FAILED` | Não representado | A falha técnica não pode aparecer como avaliação concluída (RQ-28), e a interface informa "pendente" (A7.FA-02). Nenhum requisito pede um terceiro estado visível. |

### 5.3 Conceitos que não precisam de representação própria

| Conceito | Como está representado | Justificativa |
|---|---|---|
| Usuário (genérico) | `UserAccount` {abstract} | Não existe usuário sem conta no domínio. O Visitante não tem dados persistentes. |
| Visitante | Não representado | É um ator sem identidade persistente (MM-MOD-001, D6). |
| Aprendiz autenticado | `LearnerAccount` + sessão ativa | É um *estado* do titular da conta (DC-35, D26), não um conceito distinto. |
| Administrador (pessoa) | `AdministratorAccount` | O MVP tem papel único (RQ-25); não há gestão de administradores. |
| Sessão | Restrição em `UserAccount` | O mecanismo (armazenamento, duração, renovação e invalidação) está na MM-REQ-001 §10, item 1. A regra de produto, "alterar ou redefinir a senha invalida todas as sessões" (RN-14), fica registrada como restrição sem presumir o mecanismo. |
| Contador de falhas e restrição temporária de login | Não representado | A abrangência da restrição (por conta, por origem ou ambas) está aberta (P10), e os valores estão na §10, item 2. Modelar `failedLoginCount` na conta anteciparia a resposta da P10. |
| Histórico de tentativas | Associação `LearnerAccount` 1 — 0..* `Attempt` | O histórico é a própria coleção de tentativas. "Exibir só o feedback mais recente" (RQ-15) é uma consulta, não uma classe. |
| Status pessoal e "Nova versão disponível" | Operações de `Challenge` (valores derivados) | RN-07 define o status a partir da existência de tentativas. Guardá-lo duplicaria a informação e poderia gerar inconsistência. |
| Análise em andamento / rascunho | Não representado | RQ-20, RQ-21 e RN-13: não é persistida. |
| Avaliação (processo) | Não representada como classe | É o comportamento que produz o `Feedback`. Envolve `Attempt`, `ExpectedIssue` e `EvaluationCriterion` sem pertencer a nenhuma delas; no projeto técnico, tende a ser um serviço de domínio. |
| Catálogo | Não representado | É uma consulta sobre desafios publicados (C1), não um conceito com dados próprios. |
| Serviço de envio de e-mail | Não representado | É um sistema externo (MM-MOD-001, D12), fora do limite do domínio. |

## 6. Descrição das classes, atributos e operações

### 6.1 Tipos conceituais

Os tipos são conceituais, sem relação com tipos de Java ou PostgreSQL: `Text` (texto curto), `LongText` (texto extenso), `Email`, `Password` (valor informado, nunca armazenado), `PasswordHash`, `SourceCode`, `CodeChanges` (alterações apresentadas para análise), `DateTime`, `Integer`, `Boolean`.

**Convenções:** sem indicação, a multiplicidade do atributo é `[1]`; `[0..1]` indica opcional; `/` indica valor derivado; `{readOnly}` indica valor que não muda após ser definido. A visibilidade (`+`, `-`) foi omitida, porque é decisão de projeto.

### 6.2 Contas

**`UserAccount` {abstract}**

| Atributo | Tipo | Obrig. | Restrições e origem |
|---|---|---|---|
| `email` | Email | 1 | {unique} [Inferência]: login e recuperação são feitos por e-mail (RQ-02, RQ-03). O comportamento diante de e-mail repetido continua aberto (P14). |
| `passwordHash` | PasswordHash | 1 | Somente hash apropriado; nunca texto puro (RNF-01). |

| Operação | Justificativa |
|---|---|
| `changePassword(newPassword)` | Responsabilidade da conta. **Pós-condição:** todas as sessões da conta são invalidadas (RQ-03, RN-14; DT-03 para o administrador). Os dados exigidos e as regras da senha estão pendentes (P12). |

**`LearnerAccount`** — `displayName : Text` (RQ-01). Restrição: o cadastro público cria apenas `LearnerAccount` (RQ-01, RN-02).

**`AdministratorAccount`** — sem atributos próprios. Os dados da conta administrativa, além de e-mail e senha, não estão especificados (procedimento da §10, item 7).

**`PasswordRecoveryRequest`**

| Atributo | Tipo | Obrig. | Restrições |
|---|---|---|---|
| `requestedAt` | DateTime | 1 | {readOnly} |
| `usedAt` | DateTime | 0..1 | Preenchido no uso. Depois disso, a solicitação não pode ser usada de novo (RQ-02). |

Operação `redeem(newPassword)`: define a nova senha, marca a solicitação como utilizada e invalida todas as sessões da conta (RQ-02, RN-14). O caráter "difícil de adivinhar" e os limites de abuso são mecanismo (§10, item 3); a validade e o comportamento do mecanismo expirado estão na P15. A solicitação só existe para conta existente (V4.FE-01), e a resposta é neutra nos dois casos (RN-14, que é restrição de interface).

**`AccountDeletionRequest`** — `requestedAt : DateTime {readOnly}` (RQ-40, A4). Estado, prazos e tratamento estão pendentes (P2; DT-05).

### 6.3 Desafios e versionamento

**`Challenge`**

| Atributo | Tipo | Restrições |
|---|---|---|
| `status` | ChallengeStatus | `UNPUBLISHED` (criado e nunca publicado — DC-17), `PUBLISHED`, `ARCHIVED`. Somente `PUBLISHED` aparece no catálogo e aceita tentativas (RN-08, RN-09). |
| `/hasAttempts` | Boolean | Derivado: existe tentativa para alguma versão. Usado pela regra do RQ-18 (AD3, passo 4). |

| Operação | Regra que encapsula |
|---|---|
| `publish(version)` | Exige `version.isComplete()` (RQ-17). A versão passa a `CURRENT`, a anterior a `SUPERSEDED`, e o desafio a `PUBLISHED` (AD6; RQ-37, RQ-51, RN-08). |
| `archive()` | `PUBLISHED → ARCHIVED`; tentativas preservadas (RQ-19, RQ-26, RN-09; AD7). |
| `reactivate()` | `ARCHIVED → PUBLISHED` com a versão `CURRENT`, sem nova versão (RQ-39; AD8). |
| `createNewVersion()` | Cria versão `DRAFT` com o próximo número, preservando a anterior (RQ-18, RQ-35, RQ-36; AD4). |
| `acceptsSubmission(version)` | Verdadeiro somente se `status = PUBLISHED` e a versão é `CURRENT` (RQ-19, RQ-37, RQ-52, RN-09; A7, passo 4). |
| `personalStatusFor(learner)` | `ALREADY_ANALYZED` se o aprendiz enviou tentativa para qualquer versão; caso contrário, `NOT_STARTED` (RN-07, RQ-50). |
| `hasNewVersionFor(learner)` | Verdadeiro se o aprendiz já analisou e a versão `CURRENT` é posterior à versão da sua tentativa mais recente (RQ-51) [Inferência sobre o critério de comparação]. |

> **Conceito UML — por que essas operações ficam em `Challenge`.** Uma operação deve morar na classe que tem a informação e a responsabilidade pela regra (princípio do *especialista na informação*). Publicar, arquivar e reativar mudam o estado do desafio e coordenam suas versões. Por outro lado, "avaliar uma tentativa" não pertence a `Attempt` nem a `Challenge`, por isso não aparece em nenhuma entidade (§5.3).

**`ChallengeVersion`**

| Atributo | Tipo | Obrig. | Origem |
|---|---|---|---|
| `number` | Integer | 1 | {readOnly}; único por desafio; ordena as versões. Não é exibido ao aprendiz (RQ-36). [Inferência] |
| `status` | VersionStatus | 1 | `DRAFT`, `CURRENT`, `SUPERSEDED` (DC-17, RQ-36, RQ-37) |
| `title` | Text | 0..1 | RQ-05, RQ-17 |
| `description` | Text | 0..1 | RQ-05 ("descrição curta"), RQ-17, RQ-23 |
| `difficulty` | DifficultyLevel | 0..1 | RQ-06 |
| `category` | ChallengeCategory | 0..1 | RQ-07 |
| `context` | LongText | 0..1 | RQ-08, RQ-17 |
| `statement` | LongText | 0..1 | RQ-08 (enunciado) — ver P18 |
| `code` | SourceCode | 0..1 | RQ-08, RQ-17 |
| `changes` | CodeChanges | 0..1 | RQ-08 — ver P18 |
| `referenceSolution` | SourceCode | 0..1 | RQ-12, RQ-16, RQ-17, RQ-27 |
| `solutionExplanation` | LongText | 0..1 | RQ-12, RQ-16 ("explicação geral"), RQ-17 ("explicação da correção") |

Operação `isComplete() : Boolean` — verifica a lista do RQ-17. É uma regra da própria versão (AD6, passo 3).

> **Por que quase tudo é `[0..1]`.** Durante a preparação, a versão pode estar incompleta (DC-17: rascunho; AD6 valida a completude **somente** ao publicar). Se `title` fosse `[1]`, um rascunho sem título seria inválido no modelo, o que contradiz o fluxo AD2 → AD6. A obrigatoriedade passa a valer na publicação, pela restrição `{CURRENT ou SUPERSEDED ⇒ isComplete()}`.

> **Por que o conteúdo fica na versão, e não no desafio.** RQ-36 diz que cada versão preserva "seu próprio conteúdo e critérios", e o catálogo mostra título, descrição, dificuldade e categoria do que está publicado. Se o título ficasse em `Challenge`, uma correção editorial de título seria aplicada a todas as versões. Isso é aceitável, mas uma mudança de dificuldade alteraria retroativamente o que o aprendiz viu. Manter tudo na versão preserva com exatidão o que cada tentativa analisou (RNF-05).

**`ExpectedIssue`** — `referenceLocation : Text [0..1]`, `description : LongText [0..1]`, `educationalExplanation : LongText [0..1]`, `expectedBehavior : LongText [0..1]` (RQ-16). Ao publicar, deve haver ao menos um problema completo, com os quatro campos (RQ-17).

**`EvaluationCriterion`** — sem atributos neste modelo: o esquema concreto é parâmetro técnico (§10, item 6). A classe registra **onde** os critérios se encaixam (por problema esperado, RQ-16), sem decidir **como** são estruturados. Não é exposta antes do envio (RQ-27, RNF-04).

### 6.4 Prática e avaliação

**`Attempt`**

| Atributo | Tipo | Restrições |
|---|---|---|
| `submittedAt` | DateTime | {readOnly} (RQ-15) |
| `/evaluationStatus` | EvaluationStatus | Derivado: `COMPLETED` se existe `Feedback`; caso contrário, `PENDING` (RQ-47). |

Sem operações: a tentativa é imutável (RQ-09, RQ-46). Não há `edit()` nem `delete()` (RQ-14).

**`Observation`** — `location : Text`, `description : LongText`, `justification : LongText`, todos {readOnly} e obrigatórios (RQ-13; RQ-30: localização em texto livre). Uma tentativa vazia tem zero observações (RQ-13, RQ-45).

**`Feedback`** — `completedAt : DateTime {readOnly}`. Existe somente quando a avaliação termina (RQ-47). A falha técnica não cria `Feedback` (RQ-28: não pode parecer "concluída com zero problemas").

**`IssueResult`** (classe de associação `Feedback` × `ExpectedIssue`) — `recognized : Boolean {readOnly}`.

## 7. Relacionamentos e multiplicidades

> **Conceitos UML usados.**
> - **Associação:** ligação estrutural entre objetos de duas classes.
> - **Composição (◆):** a parte pertence a um único todo e não existe sem ele; o ciclo de vida da parte é controlado pelo todo.
> - **Agregação (◇):** "todo-parte" fraco, sem dependência de ciclo de vida. A UML 2 quase não define sua semântica, então **não foi usada**: nenhum caso exigia algo além de associação ou composição.
> - **Generalização (▷):** relação "é um tipo de"; a subclasse herda atributos, operações e associações.
> - **Classe de associação:** uma associação que também tem atributos. Por padrão, só existe **um** vínculo para cada par de objetos.
> - **Navegabilidade:** não foi especificada (modelo conceitual). Quando a direção importa para uma regra, ela é discutida no texto.

| # | Relacionamento | Tipo | Multiplicidade | Justificativa e restrições |
|---|---|---|---|---|
| R1 | `LearnerAccount`, `AdministratorAccount` → `UserAccount` | Generalização {complete, disjoint} | — | Toda conta é de um dos dois tipos, nunca de ambos (RN-02, RQ-25). DCL-01. |
| R2 | `PasswordRecoveryRequest` — `UserAccount` | Associação | 0..* — 1 | Aponta para a conta abstrata, porque atende os dois tipos (DT-06, D28). Várias solicitações ao longo do tempo; cada uma de uma conta. |
| R3 | `LearnerAccount` — `AccountDeletionRequest` | Associação | 1 — 0..* | Só o aprendiz solicita (A4). A unicidade da solicitação não é definida (P2). |
| R4 | `LearnerAccount` — `Attempt` ("submits") | Associação | 1 — 0..* | Cada tentativa tem exatamente um autor (RN-06). **Não é composição:** pela DT-05, o histórico educacional pode ser preservado separado dos dados pessoais, ou seja, a tentativa não morre com os dados da conta. Ver impacto na P2. |
| R5 | `Attempt` — `ChallengeVersion` ("analyzes") | Associação | 0..* — 1 {readOnly} | **Ponto central do versionamento:** a tentativa aponta para a **versão exata** (RQ-18, RQ-36, RN-06), e não para o desafio. Por isso as tentativas antigas continuam coerentes quando surge uma nova versão. Não é composição: a versão é compartilhada por muitas tentativas e existe antes delas. A direção relevante é tentativa → versão. |
| R6 | `Challenge` ◆— `ChallengeVersion` | Composição | 1 — 1..* {ordered} | A versão só existe dentro do seu desafio (identidade lógica estável, RQ-36) e é ordenada por `number`. 1..*: o AD2 já cria a primeira versão como rascunho (DC-17, "AD6 publica a primeira versão"). Restrições: no máximo uma `CURRENT`; se `PUBLISHED` ou `ARCHIVED`, exatamente uma `CURRENT`. A composição não implica exclusão: não há exclusão permanente (RQ-26, DT-04). |
| R7 | `ChallengeVersion` ◆— `ExpectedIssue` | Composição | 1 — 0..* | Os problemas pertencem à versão e mudam com ela (RQ-18). 0..* enquanto rascunho; ≥ 1 completo para publicar (RQ-17). Uma nova versão traz problemas próprios, mesmo que tenham conteúdo igual. |
| R8 | `ExpectedIssue` ◆— `EvaluationCriterion` | Composição | 1 — 0..* | RQ-16 define critérios **por** problema esperado. Ver P19 (o RQ-17 não exige critério para publicar). |
| R9 | `Attempt` ◆— `Observation` | Composição | 1 — 0..* | As observações não existem fora da tentativa e são imutáveis com ela (RQ-09). 0: envio vazio confirmado (RQ-45). Duplicatas são preservadas (RQ-33). |
| R10 | `Attempt` ◆— `Feedback` | Composição | 1 — 0..1 | 0 = avaliação pendente; no máximo 1, porque reprocessar não duplica (RQ-28, RQ-47, RN-12). DCL-04. |
| R11 | `Feedback` — `ExpectedIssue`, via `IssueResult` | Associação com classe de associação | 0..* — 1..* | Cada feedback avalia **todos** os problemas esperados da versão analisada, um vínculo por problema, com `recognized`. A unicidade da classe de associação garante que **cada problema é contado no máximo uma vez** (RQ-29). Os não identificados ficam registrados explicitamente (RQ-11, RQ-15). DCL-05. |
| R12 | `IssueResult` — `Observation` ("matchedObservations") | Associação | 0..* — 0..* | Indica quais observações levaram ao reconhecimento. Várias observações podem apontar para o mesmo problema (RQ-29, RQ-33). Uma observação sem vínculo com resultado reconhecido é **não reconhecida** (RQ-33), sem ser rotulada como errada (RN-11). Restrições: só da mesma tentativa; só quando `recognized = true`. Se uma observação pode corresponder a mais de um problema está pendente (P20). |

### 7.1 Por que o resultado da avaliação não fica dentro de `Attempt` ou `Observation`

Esta é a decisão que mais protege a imutabilidade (DCL-04):

- A **análise** (observações, data e hora, autor, versão) é fixada no envio e nunca muda (RQ-09, RQ-46).
- O **resultado** chega depois, de forma assíncrona (RQ-47; A7.FA-02), e pode falhar e ser reprocessado (RQ-28).

Se `recognized` fosse um atributo de `Observation`, a observação precisaria ser alterada depois do envio, o que fere o RQ-09. Ao separar `Feedback` e `IssueResult`, cada parte é escrita **uma única vez**: a análise no envio e o resultado na conclusão. O A8 consulta o `Feedback` da tentativa mais recente (RQ-15, RQ-42).

## 8. Restrições do domínio

| ID | Restrição | Origem |
|---|---|---|
| RC-01 | `passwordHash` nunca guarda a senha em texto puro ou cifragem reversível. | RNF-01 |
| RC-02 | `changePassword()` e `redeem()` invalidam todas as sessões da conta. | RQ-02, RQ-03, RN-14, DT-03 |
| RC-03 | Uma `PasswordRecoveryRequest` utilizada (`usedAt` definido) não pode ser usada de novo. | RQ-02 |
| RC-04 | O cadastro público cria somente `LearnerAccount`. | RQ-01, RN-02 |
| RC-05 | Somente `Challenge.status = PUBLISHED` aparece no catálogo e aceita tentativas. | RN-08, RN-09, RQ-19 |
| RC-06 | Uma tentativa só pode ser registrada para a versão `CURRENT` de um desafio `PUBLISHED` (`acceptsSubmission`). | RQ-19, RQ-37, RQ-52 |
| RC-07 | Cada desafio tem no máximo uma versão `CURRENT`; `number` é único e crescente por desafio. | RQ-36 [Inferência sobre a numeração] |
| RC-08 | Uma versão `CURRENT` ou `SUPERSEDED` satisfaz `isComplete()`. | RQ-17 |
| RC-09 | Após a primeira tentativa, a versão só aceita correções editoriais. Alterações semânticas exigem nova versão ou novo desafio, e a classificação é do administrador. | RQ-18, RQ-35, RN-10, DC-11 (P17) |
| RC-10 | `Attempt`, suas `Observation`s, `Feedback` e `IssueResult` não mudam depois de criados. | RQ-09, RQ-15, RQ-46, RNF-05 |
| RC-11 | Um `Feedback` tem exatamente um `IssueResult` para cada `ExpectedIssue` da versão analisada pela sua tentativa. | RQ-11, RQ-15, RQ-29 |
| RC-12 | `matchedObservations` pertencem à mesma tentativa do feedback e só existem em `IssueResult` com `recognized = true`. | RQ-29, RQ-33 |
| RC-13 | Solução de referência, explicação e critérios não são expostos antes do envio de uma tentativa correspondente. | RQ-12, RQ-27, RN-03, RNF-04 |
| RC-14 | Testes de avaliação (AD5) não criam `Attempt`. | RQ-34 |
| RC-15 | Não há exclusão permanente de `Challenge`; nem o aprendiz nem a interface excluem `Attempt`. | RQ-14, RQ-26, DT-04 |
| RC-16 | Uma tentativa confirmada repetida não cria nova `Attempt`. | RN-12 (mecanismo: §10, item 4) |

RC-13 e RC-16 são regras de comportamento do sistema. Aparecem aqui porque restringem o uso das classes, mas sua garantia é responsabilidade da arquitetura.

## 9. Rastreabilidade

### 9.1 Classe → requisitos → casos de uso

| Classe | Requisitos e regras | Casos de uso | Diagramas de atividades |
|---|---|---|---|
| `UserAccount` | RQ-02, RQ-03, RN-14, RNF-01, RNF-02 | A1, A3, AD1, V4 | DA-03, DA-04 |
| `LearnerAccount` | RQ-01, RQ-04, RN-01, RN-02, RN-06 | V3, A1–A4, A7, A8, C1 | DA-01, DA-03 |
| `AdministratorAccount` | RQ-25, RN-02, RNF-03 | AD1–AD8 | DA-02 |
| `PasswordRecoveryRequest` | RQ-02, RN-14 | V4 | DA-04 |
| `AccountDeletionRequest` | RQ-40 | A4 | — |
| `Challenge` | RQ-05, RQ-19, RQ-26, RQ-36, RQ-39, RQ-50, RQ-51, RN-07–RN-09 | C1, AD2, AD6, AD7, AD8 | DA-01, DA-02 |
| `ChallengeVersion` | RQ-05–RQ-08, RQ-12, RQ-16–RQ-18, RQ-23, RQ-27, RQ-35–RQ-37, RQ-52, RN-10, RNF-04, RNF-05 | C1, C2, AD2–AD6, A7, A8 | DA-01, DA-02 |
| `ExpectedIssue` | RQ-11, RQ-16, RQ-17, RQ-29 | AD2–AD4 (SC-01), A7, A8 | DA-02 |
| `EvaluationCriterion` | RQ-16, RQ-27, RQ-32, RQ-34, RN-05 | AD2–AD5 (SC-01), A7 | DA-01, DA-02 |
| `Attempt` | RQ-09, RQ-10, RQ-14, RQ-15, RQ-28, RQ-44, RQ-46, RQ-47, RN-06, RN-12 | A7, A8 | DA-01 |
| `Observation` | RQ-13, RQ-30, RQ-31, RQ-33, RQ-45 | A7, A8 | DA-01 |
| `Feedback` | RQ-11, RQ-15, RQ-28, RQ-41, RQ-42, RQ-47, RN-03, RN-04 | A7, A8 | DA-01 |
| `IssueResult` | RQ-11, RQ-15, RQ-29, RQ-31, RQ-33, RN-11 | A7, A8 | DA-01 |

### 9.2 Requisitos sem classe correspondente (verificação de completude)

| Requisitos | Motivo |
|---|---|
| RQ-20, RQ-21, RQ-22, RQ-43, RQ-49, RN-13 | Texto não enviado não é persistido; comportamento de interface. |
| RQ-24 | Paginação (consulta). |
| RQ-38 | Comportamento de interface sobre o estado `ARCHIVED` (já representado). |
| RQ-48 | Ausência intencional: não há associação de `AdministratorAccount` com `Attempt` (MM-MOD-001, D20). |
| RNF-06 a RNF-12 | Qualidades técnicas, sem impacto estrutural no domínio. |

Todos os casos de uso do MM-MOD-002 têm ao menos uma classe associada.

## 10. Decisões de modelagem

Prefixo **DCL** (diagrama de classes), para não colidir com DC (MM-MOD-002), D (MM-MOD-001), DT (MM-MOD-003) e DM (MM-MOD-004). Todas são **propostas pendentes da sua aprovação**.

| ID | Decisão | Alternativa considerada | Consequência |
|---|---|---|---|
| DCL-01 | Contas modeladas por generalização: `UserAccount` {abstract} → `LearnerAccount` / `AdministratorAccount`, {complete, disjoint}. Não reabre a DC-23, que trata de atores. | Uma classe `UserAccount` com atributo `role`. É mais simples, mas exige uma restrição textual "só contas LEARNER têm tentativas" e deixa `displayName` sem sentido para o administrador. | A estrutura garante que tentativas e solicitações de exclusão pertencem apenas ao aprendiz. A forma de persistir a herança fica para o MER. |
| DCL-02 | `Challenge` guarda a identidade e o status no catálogo; `ChallengeVersion` guarda todo o conteúdo e o conteúdo avaliativo. | Título, categoria e dificuldade em `Challenge`. | O que cada tentativa analisou fica preservado com exatidão (RQ-36, RNF-05). Correções editoriais são feitas na própria versão. |
| DCL-03 | Dois estados separados: `ChallengeStatus` (catálogo) e `VersionStatus` (linhagem de versões). | Um único status combinado. | Ao arquivar, a versão continua `CURRENT`, que é a "versão válida atual" usada na reativação (RQ-39). |
| DCL-04 | O resultado da avaliação é a classe `Feedback`, composta por `Attempt` com multiplicidade 0..1, separada da análise. | Atributos de resultado em `Attempt` ou `Observation`. | A imutabilidade (RQ-09) é respeitada, e "pendente" (RQ-47) é ausência de `Feedback`. |
| DCL-05 | `IssueResult` como classe de associação entre `Feedback` e `ExpectedIssue`, ligada às observações reconhecidas. | Duas associações (`recognizedIssues`, `missedIssues`) e um atributo `recognized` em `Observation`. | RQ-29 é garantido pela estrutura; RQ-11, RQ-15 e RQ-33 ficam rastreáveis. |
| DCL-06 | O feedback referencia o conteúdo educacional dos `ExpectedIssue`s da versão analisada, em vez de copiá-lo. | Copiar as explicações para o feedback. | Por RQ-18, a versão só muda de forma editorial após a primeira tentativa, então o significado do feedback preservado não muda [Inferência]. |
| DCL-07 | Status pessoal e "Nova versão disponível" são derivados, por operações de `Challenge`. | Atributo guardado por aprendiz. | Evita inconsistência com RN-07. O desempenho da consulta é tema da arquitetura. |
| DCL-08 | Sessão, contador de falhas, idempotência, esquema de critérios e exemplos de teste não são classes. | Modelar `Session`, `LoginAttempt` e `EvaluationTestCase`. | Respeita a MM-REQ-001 §10 e a P10. As regras de produto aparecem como restrições (RC-02, RC-14, RC-16). |
| DCL-09 | Atributos de conteúdo de `ChallengeVersion` e `ExpectedIssue` são `[0..1]`; a obrigatoriedade vale na publicação (RC-08). | Atributos `[1]`. | Rascunhos incompletos são válidos, como no fluxo AD2 → AD6 (DC-17). |
| DCL-10 | Agregação não é usada, e a navegabilidade não é especificada. | — | Notação mais simples e sem antecipar decisões de projeto. |
| DCL-11 | Uma única visão, sem fragmentação. | Visões separadas para contas, desafios e prática. | As 13 classes e 6 enumerações cabem legíveis em uma página e mantêm as associações entre os grupos visíveis. |

## 11. Pendências

Numeração global, contínua após a P15 (MM-MOD-003 §4). Antes de numerar, foram verificadas as pendências P1–P15 e os parâmetros da MM-REQ-001 §10, conforme a regra do MM-MOD-003 §2.3.

### 11.1 Novas pendências

| ID | Descrição | Afeta | Impacto no modelo |
|---|---|---|---|
| P16 | Ciclo de vida não especificado: (a) quantas versões `DRAFT` podem coexistir por desafio; (b) se é possível criar ou publicar nova versão de desafio `ARCHIVED`; (c) se um desafio `UNPUBLISHED` pode ser arquivado (o AD7 exige `PUBLISHED`). | AD4, AD6, AD7, AD8 | Restrições adicionais sobre `VersionStatus` e `ChallengeStatus`; o modelo atual não as impõe. |
| P17 | Alcance da regra "após a primeira tentativa" (RQ-18): o AD3, passo 4, verifica tentativas **do desafio**. Uma versão nova `CURRENT` sem tentativas pode receber alteração semântica, ou já está bloqueada por tentativas de versões anteriores? | AD3, AD4 | Define se `/hasAttempts` fica em `Challenge` (como está) ou em `ChallengeVersion`. |
| P18 | O RQ-08 exige enunciado e alterações na página do desafio, mas a lista de completude do RQ-17 não os inclui. | AD6, C2 | Define se `statement` e `changes` entram em `isComplete()`. |
| P19 | O RQ-17 não exige critério de avaliação para considerar um problema esperado completo. Um desafio poderia ser publicado com um problema que a avaliação nunca reconhece. | AD6, AD5, A7 | Define se `isComplete()` exige ≥ 1 `EvaluationCriterion` por problema. |
| P20 | Uma mesma observação pode ser reconhecida como correspondente a mais de um problema esperado? | A7, A8 | Multiplicidade do lado `IssueResult` na R12 (hoje 0..*; poderia ser 0..1). |
| P21 | Origem e estrutura da orientação sobre justificativa incompleta (RQ-31): texto fixo do problema esperado, regra configurada ou outro meio. | A7, A8 | Possível atributo de orientação em `IssueResult`. |

### 11.2 Pendências existentes com impacto neste modelo

| ID | Impacto adicional registrado |
|---|---|
| P2 | A multiplicidade `Attempt` → `LearnerAccount` = 1 presume que a conta, ou um registro anonimizado dela, continua existindo após a exclusão. Se a política apagar a conta, a multiplicidade passa a 0..1. Também define se `email` e `displayName` são anonimizados e se a `AccountDeletionRequest` tem estado ou é única. |
| P10 | O contador de falhas e a restrição temporária não foram modelados até se definir a abrangência. |
| P12 | Os parâmetros de `changePassword()` e `redeem()` dependem dos dados exigidos e das regras de senha. |
| P13 | Não afeta a estrutura: os estados `UNPUBLISHED` e `ARCHIVED` já existem; falta definir o comportamento no acesso direto. |
| P14 | `email {unique}` é inferência; o comportamento diante de duplicidade continua aberto. |
| P15 | A validade de `PasswordRecoveryRequest` (possível atributo de expiração) depende da P15. |
| [PARAM] §10, itens 1, 2, 4, 6 e 7 | Sessão, restrição de login, idempotência, esquema de `EvaluationCriterion` e exemplos de teste, e criação do administrador. |

## 12. Revisão de consistência

| # | Critério | Resultado |
|---|---|---|
| 1 | Requisitos e regras de negócio | Atende. Cada atributo e associação cita a origem (§6, §7, §9). Requisitos sem classe estão justificados (§9.2). Duas lacunas internas da MM-REQ-001 foram registradas (P18, P19). |
| 2 | Casos de uso | Atende. Os 18 casos de uso têm classes associadas; pré e pós-condições do A7, A8, AD2–AD8 e V4 são satisfeitas pelos estados e operações. |
| 3 | Diagramas de atividades | Atende. As decisões do DA-01 ("aceita tentativas?", "versão atual?", "avaliação concluída?") correspondem a `acceptsSubmission()` e a `/evaluationStatus`. As do DA-02 ("existe tentativa?", completude) correspondem a `/hasAttempts` e `isComplete()`. |
| 4 | Relacionamentos e multiplicidades | Atende, com P16 e P20 registradas. |
| 5 | Versionamento | Atende: identidade em `Challenge`, conteúdo por versão, tentativa → versão exata, uma `CURRENT`, versões anteriores preservadas. Alcance da regra: P17. |
| 6 | Histórico das tentativas | Atende: composições imutáveis, `Feedback` 0..1, sem exclusão (RC-10, RC-15). Dependência da P2 registrada. |
| 7 | Separação de responsabilidades | Atende: a avaliação não está em nenhuma entidade; mecanismos técnicos ficam fora (DCL-08). |
| 8 | Classes ou atributos sem justificativa | Nenhum. As inferências estão marcadas (`email {unique}`, `number`, critério de "nova versão", DCL-06). |
| 9 | Regras contraditórias | Nenhuma encontrada no modelo. As divergências entre documentos estão na §13. |

## 13. Divergências com os documentos anteriores

Nenhum documento anterior foi alterado.

| # | Documento | Divergência | Tratamento |
|---|---|---|---|
| 1 | MM-REQ-001, RQ-08 × RQ-17 | O enunciado e as alterações são exigidos na página, mas não na completude. | P18 |
| 2 | MM-REQ-001, RQ-16 × RQ-17 | Os critérios fazem parte do problema esperado (RQ-16), mas não da completude (RQ-17). | P19 |
| 3 | MM-REQ-001, RQ-16 × RQ-17 | "Explicação geral" (RQ-16) e "explicação da correção" (RQ-17). | Tratadas como o mesmo atributo, `solutionExplanation` [Inferência]. |
| 4 | MM-REQ-001, RQ-05 × RQ-17 | "Descrição curta" (RQ-05) e "descrição" (RQ-17). | Tratadas como o mesmo atributo, `description` [Inferência]. |
| 5 | MM-REQ-001 RQ-18 × MM-MOD-003 AD3, passo 4 | Regra por desafio ou por versão. | P17 |
| 6 | MM-MOD-002, DC-23 | Proíbe generalização entre atores e ator "Usuário". | Não é conflito: a generalização é de contas, não de atores (§4, DCL-01). |
| 7 | `docs/00-estado-do-projeto.md` | Desatualizado (13/11/2026): não registra MM-MOD-003, MM-MOD-004, DT-01 a DT-06 nem P7 a P15. | Atualização proposta ao Igor, não aplicada. |
| 8 | Pedido de localização | O caminho solicitado era `docs/03-modelagem/`; os modelos anteriores usam subpastas, e já existia `diagrama-classes/` vazia. | Arquivos salvos em `docs/03-modelagem/diagrama-classes/`, como no MM-MOD-004. |
| 9 | MM-MOD-001 v1.1 e MM-MOD-004 v1.0 | Ainda pendentes de aprovação. | Usados como versões mais recentes; uma mudança na aprovação exige revisar este documento. |

## 14. Arquivos e limitações

- `MM-MOD-005_Diagrama_Classes.drawio` — fonte editável, com classes no formato UML nativo do draw.io (compartimentos de nome, atributos e operações). Os rótulos de multiplicidade estão presos às associações e acompanham as linhas ao mover as classes.
- `MM-MOD-005_Diagrama_Classes.pdf` — uma página vetorial, com texto pesquisável, legível em preto e branco.
- O PDF foi gerado pelo motor de renderização do próprio draw.io (viewer) em navegador sem interface; o arquivo não foi aberto no aplicativo de desktop.
- A ligação entre `IssueResult` e a associação `Feedback`–`ExpectedIssue` é uma linha tracejada posicionada no ponto médio da associação. Ao mover essas classes no editor, reposicione essa linha manualmente.

## 15. Próximo passo sugerido

1. Validar as decisões DCL-01 a DCL-11 e decidir as pendências P16 a P21, ou mantê-las abertas.
2. Aprovar o MM-MOD-005 e atualizar o `00-estado-do-projeto.md`.
3. Só então iniciar o modelo entidade-relacionamento (MM-REQ-001 §14, item 4). Ele dependerá da P2 (anonimização) e da forma de persistir a herança da DCL-01.

## 16. Histórico de versões

| Versão | Data | Descrição | Status |
|---|---|---|---|
| 1.0 | 18/11/2026 | Levantamento das classes; diagrama com 13 classes (incluindo 1 classe de associação) e 6 enumerações em uma única visão; relacionamentos R1–R12; restrições RC-01 a RC-16; decisões DCL-01 a DCL-11; pendências P16 a P21; revisão de consistência e divergências. | Pendente de aprovação |
