# MM-MOD-003 — Descrições Textuais dos Casos de Uso

| Campo | Valor |
|---|---|
| Identificador | MM-MOD-003 |
| Versão | 1.0 |
| Status | **Consolidado — 18 casos de uso descritos e seção comum SC-01 elaborada. Pendências remanescentes: P2 e P10 (parciais), P11 a P15 e parâmetros técnicos da MM-REQ-001 §10 (ver §4); divergências com documentos de referência na §6.** |
| Fase | Modelagem |
| Data | 18/11/2026 |
| Documentos de referência | MM-REQ-001 v1.0 (20/10/2026) · MM-MOD-001 v1.1 (18/11/2026, pendente de aprovação) · MM-MOD-002 v1.1 (18/11/2026) |
| Localização sugerida | `docs/03-modelagem/MM-MOD-003_Descricoes_Casos_de_Uso.md` |

> Este documento não altera requisitos (MM-REQ-001) nem decisões dos modelos aprovados (MM-MOD-001, MM-MOD-002). Lacunas são registradas como pendências, sem soluções inventadas.

---

## 1. Objetivo

Detalhar, em texto, o comportamento dos 18 casos de uso do MM-MOD-002: pré e pós-condições, fluxo principal, fluxos alternativos e de exceção, com rastreabilidade de cada passo até os requisitos.

## 2. Padrão de especificação

### 2.1 Modelo

```markdown
### <ID> · <Nome idêntico ao MM-MOD-002>

| Campo | Conteúdo |
|---|---|
| Objetivo | <copiado do MM-MOD-002 §8> |
| Ator(es) primário(s) | <MM-MOD-002 §5> |
| Ator secundário | <somente V4; demais: "—"> |
| Requisitos relacionados | <copiados do MM-MOD-002 §8> |
| Interações (MM-MOD-001) | <copiadas do MM-MOD-002 §8> |
| Decisões e pendências | <DC-xx, P-x, S-x pertinentes> |
| Pré-condições | <...> |
| Pós-condições de sucesso | <...> |
| Garantias mínimas | <opcional> |

**Variações por ator** (somente C1 e C2)

**Fluxo principal**
1. O ator ... [RQ-xx]
2. O sistema ... [RN-xx]

**Fluxos alternativos**
- **<ID>.FA-01 — <nome>** (origem: passo N) ... Retorna ao passo M | Encerra.

**Fluxos de exceção**
- **<ID>.FE-01 — <nome>** (origem: passo N) ... Encerra | Retorna ao passo M.

**Relações de sequência** (texto, sem semântica UML)

**Pendências e parâmetros**
```

### 2.2 Finalidade dos campos

| Campo | Finalidade | Regra |
|---|---|---|
| Objetivo, Atores, Requisitos relacionados, Interações | Ancorar a descrição ao modelo aprovado | **Copiados** do MM-MOD-002 §5 e §8. Divergência = inconsistência a registrar, nunca edição silenciosa |
| Decisões e pendências | Indicar decisões (DC), pendências (P) e sugestões (S) que restringem o caso | MM-MOD-002 §10–§11 e pendências deste documento |
| Pré-condições | O que é verdadeiro antes do início; não é verificado novamente no fluxo | Deve ter base em requisito ou decisão |
| Pós-condições de sucesso | Estado verificável **ao final do fluxo principal** (e dos FAs que alcançam o objetivo) | Base para resultados esperados de testes. Não valem para fluxos de exceção |
| Garantias mínimas | O que permanece verdadeiro mesmo se o caso falhar | **Opcional.** Usar somente quando houver base em requisito; se indefinido, referenciar a pendência |
| Variações por ator | Diferenças de comportamento entre atores de um caso compartilhado | Somente C1 e C2 (DC-20, DC-21) |
| Fluxo principal | Caminho mais comum até o objetivo | Passos numerados, alternando ator e sistema; descrição essencial, sem detalhes de interface |
| Fluxos alternativos (FA) | Outro caminho que **alcança** o objetivo | Ver §2.4 |
| Fluxos de exceção (FE) | Caminho em que o objetivo **não é alcançado** nesta execução | Ver §2.4 |
| Relações de sequência | Dependências temporais com outros casos de uso | Texto apenas; o modelo não usa «include», «extend» nem generalização (DC-28) |
| Pendências e parâmetros | Lacunas e valores técnicos adiados | Ver §2.3 |

### 2.3 Marcadores de origem

Todo passo, fluxo ou condição deve ter ao menos um marcador. Um passo sem marcador possível foi inventado.

| Marcador | Significado |
|---|---|
| `[RQ-xx]` / `[RN-xx]` / `[RNF-xx]` | Comportamento especificado na MM-REQ-001 |
| `[RQ-xx — <comportamento>]` | Refinamento: indica **qual trecho** de um requisito sustenta o passo (§2.5) |
| `[P-x]` | Depende de pendência aberta |
| `[PARAM]` | Regra decidida, valor ou mecanismo técnico adiado para a arquitetura (MM-REQ-001 §10) |
| `[S-x]` | Sustentado apenas por sugestão para revisão futura da MM-REQ-001 |
| `[A DECIDIR]` | Lacuna nova identificada durante a descrição; deve ser convertida em pendência numerada (P7 em diante) após validação |
| `[DT-xx]` | Decisão de especificação aprovada durante a elaboração de um caso de uso, sem requisito específico na MM-REQ-001 que a sustente. Registrada na §5 deste documento com identificador estável e sequencial (DT-01 em diante). Não cria requisito nem altera a MM-REQ-001 |

**Verificação antes de numerar uma nova pendência.** Antes de converter um `[A DECIDIR]` em pendência com novo ID, verificar se a lacuna já está coberta por:

1. pendências do MM-MOD-002 (P1–P6);
2. pendências já registradas neste documento (P7 em diante);
3. parâmetros técnicos da MM-REQ-001 §10 — nesse caso, usar `[PARAM]`, e não uma pendência.

Se a lacuna já estiver coberta, referenciar o ID existente, sem criar um novo. Se a lacuna afetar um caso de uso que a pendência original não lista, registrar esse impacto adicional na seção de pendências deste documento, sem alterar os documentos anteriores. Um novo ID só é atribuído quando nenhuma das três fontes cobre a lacuna, preservando a numeração global sem duplicidades.

### 2.4 Classificação dos fluxos

Critério: **o ator alcança o objetivo do caso de uso, conforme definido no MM-MOD-002 §8?**

| Tipo | Objetivo alcançado? |
|---|---|
| Principal | Sim, pelo caminho mais comum |
| Alternativo | Sim, por outro caminho |
| Exceção | Não, nesta execução (mesmo que retorne a um passo anterior) |

Decisões de classificação já aprovadas (A7, objetivo DC-25):

- **Avaliação pendente após o recebimento da tentativa → fluxo alternativo.** A tentativa foi registrada e submetida; a disponibilidade do feedback pertence ao processamento posterior e ao A8.
- **Abandono sem envio → fluxo de exceção, identificado como cancelamento voluntário** do aprendiz, sem caracterização como falha técnica.

### 2.5 Notação de comportamento particular de um requisito

Quando um requisito contém vários comportamentos ou sustenta mais de um caso de uso, o marcador pode indicar o trecho aplicado:

- `[RQ-03 — login]`
- `[RQ-03 — logout]`
- `[RQ-03 — alteração de senha]`
- `[RQ-03 — bloqueio por falhas]`

Regras:

1. É **apenas um refinamento da rastreabilidade**: não cria requisitos nem identificadores novos.
2. O rótulo descreve um comportamento **presente no texto do requisito**, usando termos do próprio requisito.
3. Para a verificação de completude (§2.6), `[RQ-03 — logout]` conta como ocorrência de RQ-03.

### 2.6 Rastreabilidade

1. **Caso de uso → requisitos e interações:** campos copiados do MM-MOD-002 §8 (fonte da verdade, sem matriz duplicada).
2. **Requisito → passo, fluxo ou condição:** pelos marcadores inline. Cada fluxo tem ID estável (`<ID>.FA-nn`, `<ID>.FE-nn`) para ser citado nos casos de teste.
3. **Verificação de completude por caso de uso:**
   - todo ID em "Requisitos relacionados" aparece em ao menos um passo, fluxo ou condição;
   - nenhum marcador cita RQ/RN fora dessa lista — se necessário, registrar inconsistência com o MM-MOD-002.

### 2.7 Seção comum

**SC-01 — Configuração do conteúdo avaliativo:** problemas esperados, critérios e solução de referência, referenciada por AD2, AD3 e AD4 (MM-MOD-002 §11.2, DC-12, DC-27). É reaproveitamento textual, não relacionamento «include». O conteúdo está na §3, antes do AD2.

---

## 3. Descrições dos casos de uso

Os 18 casos de uso seguem a ordem do MM-MOD-002 §8: C1, C2, V3, V4, A1, A2, A3, A4, A7, A8 e AD1 a AD8. A seção comum SC-01 é apresentada antes do AD2.

### C1 · Consultar catálogo de desafios — Consolidado

| Campo | Conteúdo |
|---|---|
| Objetivo | Encontrar desafios de interesse, com filtros por dificuldade e categoria, busca textual e paginação. Variação: para o Aprendiz autenticado, o catálogo apresenta também o status pessoal e o indicador “Nova versão disponível”. |
| Ator(es) primário(s) | Visitante, Aprendiz autenticado (iniciação independente — R-01) |
| Ator secundário | — |
| Requisitos relacionados | RQ-05, RQ-06, RQ-07, RQ-23, RQ-24, RQ-50, RQ-51, RN-07, RN-08 |
| Interações (MM-MOD-001) | I1, I2, I6, I8 |
| Decisões e pendências | DC-03 · DC-20 · R-01 |
| Pré-condições | Nenhuma. O catálogo é público (MM-MOD-002 §7). |
| Pós-condições de sucesso | 1. O ator visualiza os desafios publicados que atendem à consulta, com título, descrição curta, dificuldade e categoria principal [RQ-05] [RQ-06] [RQ-07] [RN-08].<br>2. Consultar o catálogo não altera o status pessoal de nenhum desafio [RQ-50]. |

**Variações por ator**

- **Visitante:** o catálogo não apresenta status pessoal (MM-MOD-001, I2).
- **Aprendiz autenticado:** cada desafio apresenta também o status pessoal, somente "Não iniciado" ou "Já analisado" [RQ-05] [RQ-50] [RN-07]. Quando houver nova versão de um desafio já analisado, o status "Já analisado" é mantido e o indicador complementar "Nova versão disponível" é exibido, sem criar um terceiro status [RQ-05] [RQ-51] [RN-07] (DC-20).

**Fluxo principal**

1. O ator solicita a consulta ao catálogo [RQ-05].
2. O sistema apresenta somente os desafios publicados disponíveis para prática [RQ-05] [RN-08].
3. Para cada desafio, o sistema exibe título, descrição curta, dificuldade (iniciante, intermediário ou avançado) e categoria principal [RQ-05] [RQ-06] [RQ-07], aplicando a variação por ator.
4. O sistema apresenta os resultados de forma paginada [RQ-24].

**Fluxos alternativos**

- **C1.FA-01 — Filtrar e buscar** (origem: passo 1 ou 4)
  1. O ator combina filtros por dificuldade e por categoria com busca textual por título e descrição [RQ-23].
  2. O sistema apresenta os resultados correspondentes, paginados, mantendo os filtros e a busca aplicados [RQ-24].

  Retorna ao passo 3.

- **C1.FA-02 — Navegar entre páginas** (origem: passo 4)
  1. O ator solicita outra página de resultados [RQ-24].
  2. O sistema apresenta a página solicitada, mantendo os filtros e a busca aplicados [RQ-24].

  Retorna ao passo 3.

**Fluxos de exceção**

- **C1.FE-01 — Nenhum resultado** (origem: passo 2 ou C1.FA-01)
  1. O sistema informa que não há resultados para a consulta [RQ-24].

  Retorna ao passo 1.

**Relações de sequência**

- A partir do catálogo, o ator pode visualizar um desafio no C2; o C2 também pode ser iniciado diretamente (MM-MOD-002 §9.2, DC-28).
- O status pessoal passa a "Já analisado" após o envio de ao menos uma tentativa no A7 [RQ-50].

**Pendências e parâmetros**

- [PARAM] Tamanho da página do catálogo — MM-REQ-001 §10, item 5.

### C2 · Visualizar desafio — Consolidado

| Campo | Conteúdo |
|---|---|
| Objetivo | Examinar contexto, enunciado, código e alterações de um desafio, sem acesso à solução de referência nem aos critérios. Abrir um desafio não cria tentativa. |
| Ator(es) primário(s) | Visitante, Aprendiz autenticado (iniciação independente — R-01) |
| Ator secundário | — |
| Requisitos relacionados | RQ-08, RQ-10, RQ-27, RQ-36, RN-03 |
| Interações (MM-MOD-001) | I1, I2, I6, I8 |
| Decisões e pendências | DC-21 · DC-28 · R-01 · P13 |
| Pré-condições | O ator selecionou um desafio no catálogo (C1) ou o acessou diretamente (MM-MOD-002 §9.2, DC-28). |
| Pós-condições de sucesso | 1. O ator visualiza contexto, enunciado, código e alterações do desafio [RQ-08].<br>2. Nenhuma tentativa é criada [RQ-10].<br>3. Solução de referência e critérios internos de avaliação não foram expostos [RQ-27] [RN-03]. |
| Garantias mínimas | Em nenhuma situação a solução de referência ou os critérios internos são enviados ao cliente antes do envio de uma tentativa correspondente [RQ-27] [RN-03]. |

**Variações por ator**

- **Visitante:** visualiza o conteúdo do desafio, mas não envia análises (MM-MOD-002 §7).
- **Aprendiz autenticado:** a partir do desafio, pode iniciar explicitamente uma nova análise (A7) ou consultar o feedback disponível (A8); abrir o desafio, por si só, não cria tentativa [RQ-10].

**Fluxo principal**

1. O ator solicita a visualização de um desafio [RQ-08].
2. O sistema apresenta contexto, enunciado, código e alterações necessárias à análise [RQ-08].
3. O sistema não envia ao cliente a solução de referência nem os critérios internos de avaliação [RQ-27] [RN-03].
4. O sistema apresenta o desafio sem expor identificadores técnicos de versão [RQ-36].

**Fluxos alternativos**

- Nenhum especificado na MM-REQ-001.

**Fluxos de exceção**

- Acesso direto a desafio inexistente, não publicado ou arquivado: comportamento não especificado [P13]. O fluxo será descrito e identificado após a resolução da P13.

**Relações de sequência**

- Pode ser iniciado a partir do C1 ou diretamente (MM-MOD-002 §9.2, DC-28).
- Visualizar o desafio é pré-condição do A7, não trecho obrigatório dele (MM-MOD-002 §9.2, DC-28).

**Pendências e parâmetros**

- [P13] Comportamento no acesso direto a desafio inexistente, não publicado ou arquivado (ver §4).

### V3 · Criar conta de aprendiz — Consolidado

| Campo | Conteúdo |
|---|---|
| Objetivo | Obter uma conta de aprendiz para poder enviar análises; nunca concede privilégios administrativos. |
| Ator primário | Visitante |
| Ator secundário | — |
| Requisitos relacionados | RQ-01, RQ-04, RN-02 |
| Interações (MM-MOD-001) | I3 |
| Decisões e pendências | DC-28 · DC-35 · P12 · P14 |
| Pré-condições | Nenhuma. O cadastro é público [RQ-01]. |
| Pós-condições de sucesso | 1. Existe uma conta de aprendiz com nome de exibição, e-mail e senha [RQ-01].<br>2. A conta não possui privilégios administrativos [RQ-01] [RN-02].<br>3. O acesso é concedido sem confirmação de e-mail [RQ-01]; a sessão é iniciada sem verificação de credenciais, e a pessoa passa a atuar como Aprendiz autenticado (MM-MOD-002 §9.2, DC-28; DC-35).<br>4. O aprendiz está no catálogo, sem página de boas-vindas [RQ-04]. |
| Garantias mínimas | O cadastro público nunca cria conta com privilégios administrativos [RQ-01] [RN-02]. |

**Fluxo principal**

1. O Visitante informa nome de exibição, e-mail e senha e solicita o cadastro [RQ-01].
2. O sistema valida os dados informados [RQ-01] [P12].
3. O sistema cria a conta de aprendiz, sem privilégios administrativos [RQ-01] [RN-02].
4. O sistema concede acesso sem exigir confirmação de e-mail [RQ-01].
5. O sistema encaminha o aprendiz diretamente ao catálogo [RQ-04].

**Fluxos alternativos**

- Nenhum especificado na MM-REQ-001.

**Fluxos de exceção**

- **V3.FE-01 — Dados inválidos** (origem: passo 2)
  1. O sistema não cria a conta e informa que os dados precisam ser corrigidos [RQ-01] [P12].

  Retorna ao passo 1.

- E-mail já cadastrado: comportamento não especificado [P14]. O fluxo será descrito e identificado após a resolução da P14.

**Relações de sequência**

- A sessão iniciada ao final deste caso de uso não passa pelo A1; o A1 não é etapa obrigatória após o V3 (MM-MOD-002 §9.2, DC-28).
- A sessão pode ser encerrada no A2.

**Pendências e parâmetros**

- [P12] Regras de validação de senha (ver §4).
- [P14] Comportamento do cadastro com e-mail já cadastrado (ver §4).

### V4 · Recuperar senha — Consolidado

| Campo | Conteúdo |
|---|---|
| Objetivo | Recuperar o acesso à conta quando esqueceu a senha, da solicitação das instruções à definição da nova senha, com resposta sempre neutra. |
| Ator primário | Visitante |
| Ator secundário | Serviço de envio de e-mail |
| Requisitos relacionados | RQ-02, RN-14 |
| Interações (MM-MOD-001) | I4, I14 |
| Decisões e pendências | DC-02 · DC-15 · DT-06 · P1 (resolvida) · P12 · P15 |
| Pré-condições | Nenhuma. A solicitação é feita sem sessão autenticada [RQ-02]. |
| Pós-condições de sucesso | 1. A senha da conta associada ao e-mail foi redefinida [RQ-02].<br>2. Todas as sessões da conta foram invalidadas [RQ-02] [RN-14].<br>3. O mecanismo temporário utilizado não pode ser reutilizado [RQ-02]. |
| Garantias mínimas | A resposta visível à solicitação é sempre neutra e não revela se a conta existe [RQ-02] [RN-14]. |

**Fluxo principal**

1. O Visitante informa um e-mail e solicita a recuperação de senha [RQ-02].
2. O sistema apresenta a resposta: "Se houver uma conta associada a esse e-mail, enviaremos as instruções para recuperar sua senha." [RQ-02] [RN-14].
3. Havendo conta associada ao e-mail, de aprendiz ou administrativa [DT-06], o sistema gera um mecanismo temporário, de uso único e difícil de adivinhar, e aciona o Serviço de envio de e-mail com as instruções [RQ-02].
4. O Visitante utiliza o mecanismo recebido e define uma nova senha [RQ-02] [P12].
5. O sistema redefine a senha e invalida todas as sessões da conta [RQ-02] [RN-14].

**Fluxos alternativos**

- Nenhum especificado na MM-REQ-001.

**Fluxos de exceção**

- **V4.FE-01 — E-mail sem conta associada** (origem: passo 3)
  1. O sistema não envia instruções, mantendo a mesma resposta neutra do passo 2 [RQ-02] [RN-14].

  Encerra o caso de uso sem redefinição.

- **V4.FE-02 — Limite de solicitações** (origem: passo 1)
  1. O sistema limita o abuso do fluxo sem criar diferenças evidentes que permitam enumerar contas [RQ-02] [RN-14].

  Encerra o caso de uso sem redefinição.

- **V4.FE-03 — Indisponibilidade do Serviço de envio de e-mail** (origem: passo 3)
  1. A indisponibilidade é tratada internamente pelo MergeMentor, mantendo a resposta neutra ao Visitante [RN-14] (MM-MOD-002 §11.2; MM-MOD-001 D14).

  Encerra o caso de uso sem redefinição nesta execução.

- Mecanismo de recuperação inválido, expirado ou já utilizado: comportamento não especificado [P15]. O fluxo será descrito e identificado após a resolução da P15.

**Relações de sequência**

- Após a redefinição, o acesso às funcionalidades pessoais exige nova autenticação pelo A1 (contas de aprendiz) ou pelo AD1 (conta administrativa).

**Pendências e parâmetros**

- [PARAM] Limites e intervalos de solicitações por e-mail e origem, com proteção contra abuso — MM-REQ-001 §10, item 3.
- [P12] Regras de validação de senha (ver §4).
- [P15] Mecanismo de recuperação inválido, expirado ou já utilizado (ver §4).

### A1 · Autenticar-se — Aprovado e consolidado

| Campo | Conteúdo |
|---|---|
| Objetivo | Acessar as funcionalidades pessoais com e-mail e senha. |
| Ator primário | Visitante (DC-35) |
| Ator secundário | — |
| Requisitos relacionados | RQ-03, RN-01, RNF-02 |
| Interações (MM-MOD-001) | I15 (MM-MOD-001 v1.1, D26). O MM-MOD-002 v1.1 ainda registra I5 (ver §6). |
| Decisões e pendências | DC-04 · DC-22 · DC-28 · DC-35 · DT-01 · P8 (resolvida no MM-MOD-001 v1.1) · P9 (resolvida nesta descrição) · P10 (parcialmente definida) · P11 |
| Pré-condições | Existe uma conta de aprendiz previamente cadastrada no MergeMentor, apta à autenticação (MM-MOD-002 §7; DC-35). |
| Pós-condições de sucesso | 1. O usuário é autenticado com sucesso [RQ-03 — login].<br>2. Uma sessão autenticada é estabelecida [RQ-03 — sessão persistente].<br>3. O usuário passa a atuar como Aprendiz autenticado e pode acessar as funcionalidades protegidas [RN-01] (DC-35).<br>4. O contador de tentativas malsucedidas consecutivas do usuário é zerado, exclusivamente em decorrência desta autenticação bem-sucedida; tentativas malsucedidas (A1.FE-01, A1.FE-02) e falhas técnicas (A1.FE-03) não zeram o contador [RQ-03 — bloqueio por falhas]. |
| Garantias mínimas | Em caso de falha: nenhuma sessão autenticada é estabelecida e o usuário não obtém acesso às funcionalidades protegidas [RQ-03 — login] [RN-01]. |

**Fluxo principal**

1. O Visitante informa e-mail e senha e solicita a autenticação [RQ-03 — login].
2. O sistema valida as credenciais fornecidas [RQ-03 — login].
3. O sistema estabelece uma sessão autenticada para o usuário [RQ-03 — sessão persistente].
4. O sistema confirma a autenticação e permite o acesso às funcionalidades protegidas [RN-01].

**Fluxos alternativos**

- Nenhum especificado na MM-REQ-001.

**Fluxos de exceção**

- **A1.FE-01 — Credenciais inválidas** (origem: passo 2)
  1. O sistema identifica que as credenciais são inválidas [RQ-03 — login].
  2. O sistema apresenta uma mensagem neutra, sem revelar se o e-mail está cadastrado ou se a senha está incorreta [RNF-02].
  3. O sistema registra a tentativa malsucedida para controle de falhas consecutivas [RQ-03 — bloqueio por falhas].
  4. Se o número configurado de falhas consecutivas for atingido, o sistema aplica restrição temporária proporcional, com proteção contra abuso da própria restrição [RQ-03 — bloqueio por falhas] [RNF-02].
  5. A tentativa é encerrada sem autenticação e nenhuma sessão é estabelecida; o Visitante pode iniciar uma nova tentativa, informando novamente suas credenciais [RQ-03 — bloqueio por falhas].

  Retorna ao passo 1 do fluxo principal. A tentativa com e-mail não cadastrado segue exatamente o mesmo comportamento, sem revelar a inexistência da conta [RNF-02].

- **A1.FE-02 — Restrição temporária ativa** (origem: passo 2)
  1. O sistema identifica que existe uma restrição temporária ativa para a autenticação [RQ-03 — bloqueio por falhas].
  2. O sistema impede a conclusão da autenticação [RQ-03 — bloqueio por falhas] [RNF-02].
  3. O sistema apresenta a mesma mensagem neutra utilizada em A1.FE-01 [RNF-02].

  Encerra o caso de uso sem autenticação: nenhuma sessão autenticada é estabelecida e o usuário não obtém acesso às funcionalidades protegidas. Após o término do período de restrição, novas tentativas são permitidas, sem necessidade de recuperação ou redefinição de senha [RQ-03 — bloqueio por falhas].

- **A1.FE-03 — Indisponibilidade ou falha interna** (origem: passos 2 e 3)
  1. O sistema identifica que não foi possível concluir a autenticação devido à indisponibilidade do serviço ou a uma falha interna [DT-01].
  2. O sistema informa que não foi possível concluir a operação, sem expor detalhes técnicos [DT-01].
  3. O sistema garante que nenhuma sessão autenticada seja estabelecida [RQ-03 — login] [RN-01].

  Encerra o caso de uso sem autenticação: o Visitante permanece sem acesso às funcionalidades protegidas.

**Relações de sequência**

- **V3 · Criar conta de aprendiz:** o cadastro bem-sucedido pode estabelecer uma sessão autenticada sem executar o A1 (MM-MOD-002 §9.2, DC-28). O A1 não é etapa obrigatória após o V3.
- **A2 · Encerrar sessão:** encerra uma sessão previamente estabelecida, criada pelo A1 ou pelo V3 (MM-MOD-003, A2).
- **A3 · Alterar senha:** invalida todas as sessões existentes; para voltar a acessar as funcionalidades protegidas, o usuário realiza nova autenticação pelo A1 (MM-MOD-002 §9.2, DC-28).
- **Demais funcionalidades protegidas:** exigem uma sessão autenticada válida, independentemente de como ela foi estabelecida [RN-01] (MM-MOD-002 §9.2, DC-28).

**Pendências e parâmetros**

- [PARAM] Mecanismo de sessão: armazenamento, duração efetiva, expiração, renovação e invalidação — MM-REQ-001 §10, item 1. O RQ-03 registra um alvo inicial de até sete dias, sujeito à definição técnica segura.
- [PARAM] Quantidade de tentativas malsucedidas consecutivas que ativa a restrição e duração da restrição temporária — MM-REQ-001 §10, item 2.
- [P10] Parcialmente definida nesta descrição (ver §4): comportamento durante a vigência, mensagem neutra e novas tentativas após o término estão definidos; abrangência da restrição e critérios técnicos de aplicação continuam pendentes.
- P8 resolvida no MM-MOD-001 v1.1: as credenciais de acesso são a interação I15 (D26, D27). A atualização correspondente no MM-MOD-002 segue na P11.

**Verificação de completude:** RQ-03 aparece no fluxo principal, nas pós-condições, na garantia mínima e nos três fluxos de exceção; RN-01 aparece no fluxo principal, nas pós-condições, na garantia mínima, no A1.FE-03 e nas relações de sequência; RNF-02 aparece nos A1.FE-01 e A1.FE-02; DT-01 sustenta os passos 1 e 2 do A1.FE-03. Nenhum marcador de requisito fora da lista do MM-MOD-002 §8. Todos os passos, fluxos e condições possuem marcador de origem.

### A2 · Encerrar sessão — Consolidado

| Campo | Conteúdo |
|---|---|
| Objetivo | Sair da conta de forma efetiva, invalidando a sessão. |
| Ator primário | Aprendiz autenticado |
| Ator secundário | — |
| Requisitos relacionados | RQ-03 |
| Interações (MM-MOD-001) | I5 |
| Decisões e pendências | DC-04 · DT-02 · P7 (resolvida) |
| Pré-condições | O aprendiz está autenticado, com uma sessão ativa no MergeMentor. |
| Pós-condições de sucesso | 1. Os dados de autenticação mantidos pelo navegador foram removidos [RQ-03 — logout].<br>2. O backend não aceita mais a sessão invalidada [RQ-03 — logout]. |
| Garantias mínimas | Sem a confirmação da invalidação pelo backend, o sistema não afirma que a sessão foi invalidada [DT-02]. |

**Fluxo principal**

1. O aprendiz solicita o encerramento da sessão [RQ-03 — logout].
2. O sistema encerra a sessão em uso [RQ-03 — logout].

As pós-condições de sucesso descrevem o estado esperado ao final do encerramento. O logout só é considerado efetivo após a confirmação da invalidação da sessão pelo backend [DT-02].

**Fluxos alternativos**

- Nenhum especificado na MM-REQ-001.

**Fluxos de exceção**

- **A2.FE-01 — Invalidação da sessão não confirmada** (origem: passo 2)
  1. O sistema não obtém a confirmação da invalidação da sessão pelo backend [DT-02].
  2. O sistema informa a situação ao aprendiz, sem afirmar que a sessão foi invalidada [DT-02].

  Encerra o caso de uso sem as pós-condições de sucesso confirmadas.

**Relações de sequência**

- A sessão invalidada foi iniciada por A1 ou ao final de V3 (MM-MOD-002 §9.2, DC-28).

**Pendências e parâmetros**

- [PARAM] Mecanismo técnico de armazenamento e invalidação da sessão — MM-REQ-001 §10, item 1.

**Verificação de completude:** RQ-03 aparece no fluxo principal e nas pós-condições; DT-02 sustenta a garantia mínima e o A2.FE-01; nenhum marcador fora da lista do MM-MOD-002 §8.

### A3 · Alterar senha — Consolidado

| Campo | Conteúdo |
|---|---|
| Objetivo | Trocar a senha dentro da conta; as sessões existentes são invalidadas (sugestão S2). |
| Ator primário | Aprendiz autenticado |
| Ator secundário | — |
| Requisitos relacionados | RQ-03, RN-14 |
| Interações (MM-MOD-001) | I5 |
| Decisões e pendências | DC-05 · S2 · P12 |
| Pré-condições | O aprendiz está autenticado, com uma sessão ativa no MergeMentor. |
| Pós-condições de sucesso | 1. A senha da conta foi alterada [RQ-03 — alteração de senha].<br>2. Todas as sessões da conta, inclusive a sessão em uso, foram invalidadas [RQ-03 — alteração de senha] [RN-14].<br>3. Para acessar novamente as funcionalidades pessoais, o usuário precisa autenticar-se pelo A1 [RQ-03 — alteração de senha]. |

**Fluxo principal**

1. O aprendiz solicita a alteração de senha e informa os dados exigidos [RQ-03 — alteração de senha] [P12].
2. O sistema valida os dados informados [P12].
3. O sistema altera a senha da conta [RQ-03 — alteração de senha].
4. O sistema invalida todas as sessões da conta [RQ-03 — alteração de senha] [RN-14].

**Fluxos alternativos**

- Nenhum especificado na MM-REQ-001.

**Fluxos de exceção**

- **A3.FE-01 — Dados inválidos** (origem: passo 2)
  1. O sistema não altera a senha e informa que os dados precisam ser corrigidos [P12].

  Retorna ao passo 1.

**Relações de sequência**

- Nova autenticação após alterar a senha é sequência para o A1, não «include» (MM-MOD-002 §9.2, DC-28).

**Pendências e parâmetros**

- [P12] Dados exigidos para a alteração (por exemplo, confirmação da senha atual) e regras de validação da nova senha (ver §4).
- [S2] Criar requisito funcional explícito para a alteração de senha dentro da conta (MM-MOD-002 §11.1).

### A4 · Solicitar exclusão de conta — Consolidado

| Campo | Conteúdo |
|---|---|
| Objetivo | Pedir a exclusão da conta e o tratamento dos dados pessoais; a política de exclusão está pendente (P2). |
| Ator primário | Aprendiz autenticado |
| Ator secundário | — |
| Requisitos relacionados | RQ-40 |
| Interações (MM-MOD-001) | I5 |
| Decisões e pendências | DC-06 · DT-05 · P2 (parcialmente resolvida) |
| Pré-condições | O aprendiz está autenticado, com uma sessão ativa no MergeMentor. |
| Pós-condições de sucesso | 1. A solicitação de exclusão de conta foi registrada [RQ-40].<br>2. Os dados pessoais serão tratados conforme a política documentada de retenção, considerando a LGPD [RQ-40] [DT-05] [P2]. |

**Fluxo principal**

1. O aprendiz solicita a exclusão da própria conta [RQ-40].
2. O sistema registra a solicitação [RQ-40].
3. O tratamento dos dados segue a política de exclusão e retenção: o histórico educacional é preservado quando justificável, separado dos dados pessoais, com anonimização prevista [DT-05]; prazos, critérios legais e política detalhada continuam pendentes [P2].

**Fluxos alternativos**

- Nenhum especificado na MM-REQ-001.

**Fluxos de exceção**

- Nenhum especificado na MM-REQ-001.

**Relações de sequência**

- Este caso de uso representa apenas a solicitação (DC-06). A execução da exclusão ou anonimização é operação interna e não é caso de uso (MM-MOD-001, observações).
- A exclusão individual de tentativas pela interface não existe (RQ-14; MM-MOD-002 §8.1).

**Pendências e parâmetros**

- [P2] Prazos, critérios legais e política detalhada de retenção e anonimização (ver §4).
- O retorno apresentado ao aprendiz após a solicitação não é definido pela MM-REQ-001 e depende da conclusão da P2.

### A7 · Enviar análise — Consolidado

| Campo | Conteúdo |
|---|---|
| Objetivo | Registrar suas observações como uma tentativa e submetê-la à avaliação. Repetir um desafio é uma nova execução deste caso de uso. |
| Ator primário | Aprendiz autenticado |
| Ator secundário | — |
| Requisitos relacionados | RQ-09, RQ-10, RQ-13, RQ-15, RQ-19, RQ-20, RQ-21, RQ-22, RQ-28, RQ-29, RQ-30, RQ-31, RQ-32, RQ-33, RQ-37, RQ-38, RQ-43, RQ-44, RQ-45, RQ-46, RQ-47, RQ-52, RN-01, RN-05, RN-06, RN-09, RN-12, RN-13 |
| Interações (MM-MOD-001) | I7, I9 |
| Decisões e pendências | DC-08 · DC-09 · DC-24 · DC-25 |
| Pré-condições | 1. O aprendiz está autenticado [RN-01].<br>2. O aprendiz está com um desafio aberto (C2), em versão que aceita novas tentativas [RQ-19] [RN-09]. |
| Pós-condições de sucesso | 1. Existe uma nova tentativa independente e imutável, vinculada ao aprendiz e à versão exata do desafio [RQ-09] [RQ-46] [RN-06].<br>2. A tentativa preserva a análise, data e hora, versão do desafio, problemas esperados reconhecidos e não reconhecidos e o feedback produzido [RQ-15].<br>3. A tentativa foi submetida à avaliação baseada em problemas esperados e critérios definidos previamente [RQ-32] [RN-05]. |
| Garantias mínimas | 1. Uma tentativa cujo recebimento foi confirmado pelo servidor não é perdida nem duplicada [RQ-28] [RN-12].<br>2. Análises não enviadas não são persistidas no servidor [RQ-20] [RN-13]. |

**Fluxo principal**

1. O aprendiz inicia explicitamente uma nova análise do desafio aberto [RQ-10].
2. O aprendiz registra observações, cada uma com localização textual, descrição do problema e justificativa [RQ-13] [RQ-30]. O texto existe apenas no estado temporário da interface, sem salvamento no servidor nem múltiplos rascunhos recuperáveis [RQ-20] [RQ-21] [RN-13]; a interface pode indicar que há alterações não enviadas, sem exibir estados de "salvo" ou "salvando" [RQ-22].
3. O aprendiz solicita o envio da análise [RQ-13].
4. O sistema verifica que o desafio aceita novas tentativas e que a versão aberta é a versão atual [RQ-19] [RQ-37] [RQ-52] [RN-09].
5. O sistema verifica que as observações têm os campos obrigatórios preenchidos [RQ-13].
6. O sistema registra a tentativa como independente e imutável, vinculada ao aprendiz e à versão exata do desafio, com a análise e a data e hora do envio, e confirma o recebimento [RQ-09] [RQ-15] [RQ-46] [RN-06].
7. O sistema informa que a avaliação está pendente [RQ-47].
8. O sistema avalia a tentativa por regras estruturadas, com os problemas esperados e os critérios configurados previamente [RQ-32] [RN-05]: cada problema esperado é contado no máximo uma vez [RQ-29]; a avaliação não depende de correspondência exata da localização textual [RQ-30]; uma identificação correta é reconhecida mesmo com justificativa incompleta [RQ-31]; observações não reconhecidas são preservadas e identificadas como tal [RQ-33].
9. O sistema preserva na tentativa os problemas esperados reconhecidos e não reconhecidos e o feedback produzido, e a avaliação passa a constar como concluída [RQ-15] [RQ-47].

**Fluxos alternativos**

- **A7.FA-01 — Envio sem observações** (origem: passo 5)
  1. O sistema solicita confirmação explícita do envio vazio [RQ-13] [RQ-45].
  2. O aprendiz confirma o envio vazio: retorna ao passo 6, e a tentativa é registrada e avaliada normalmente [RQ-45].
  3. Se o aprendiz cancelar a confirmação, retorna à análise sem perder o conteúdo ainda presente na página [RQ-13] [RQ-45]: retorna ao passo 2.

- **A7.FA-02 — Avaliação pendente ou falha técnica após o recebimento** (origem: passo 8)
  1. A tentativa recebida e confirmada permanece armazenada, mesmo que a avaliação falhe [RQ-28].
  2. A interface informa que a avaliação está pendente; a falha técnica não é apresentada como avaliação concluída com zero problemas reconhecidos [RQ-28] [RQ-47].
  3. O sistema recupera ou reprocessa a avaliação sem exigir novo envio e sem criar tentativa duplicada [RQ-28] [RQ-47] [RN-12].

  O objetivo do caso de uso foi alcançado, pois a tentativa foi registrada e submetida (DC-25). O resultado é consultado no A8 (DC-24).

**Fluxos de exceção**

- **A7.FE-01 — Campos obrigatórios incompletos** (origem: passo 5)
  1. O sistema bloqueia o envio e indica as observações com campos obrigatórios não preenchidos [RQ-13].

  Retorna ao passo 2.

- **A7.FE-02 — Desafio arquivado durante a análise** (origem: passo 4)
  1. O sistema bloqueia o envio e informa o motivo [RQ-19] [RQ-38] [RN-09].
  2. Quando possível, o sistema mantém o texto não enviado na página e oferece a opção de copiá-lo [RQ-19] [RQ-38].
  3. As tentativas anteriores permanecem preservadas [RQ-19] [RN-09].

  Encerra o caso de uso sem tentativa.

- **A7.FE-03 — Nova versão publicada durante a análise** (origem: passo 4)
  1. O sistema não permite o envio para a versão desatualizada [RQ-37] [RQ-52].
  2. O sistema permite copiar o texto não enviado, carregar a versão atual e revisar a análise antes do envio [RQ-37] [RQ-52]; o texto é mantido apenas temporariamente e pode ser perdido em caso de recarga, fechamento ou falha do navegador [RQ-37] [RN-13].

  Retorna ao passo 2, com a versão atual.

- **A7.FE-04 — Falha de conexão durante o envio** (origem: passo 6)
  1. O sistema informa o estado de forma clara e, quando possível, distingue se o servidor recebeu a tentativa [RQ-44].
  2. O conteúdo temporário é preservado na página [RQ-44].
  3. Repetir o envio ou consultar o resultado não cria tentativa duplicada [RQ-44] [RN-12].

  Se o recebimento tiver sido confirmado, prossegue no passo 7; caso contrário, retorna ao passo 3.

- **A7.FE-05 — Cancelamento voluntário (saída sem envio)** (origem: passos 2 a 5)
  1. Ao sair ou navegar para outro conteúdo com alterações não enviadas, o sistema avisa e oferece as opções de continuar editando ou sair sem enviar [RQ-43].
  2. O aviso não garante recuperação após recarga, fechamento ou falha do navegador [RQ-43] [RN-13].

  Se o aprendiz continuar editando, retorna ao passo 2. Se sair sem enviar, o caso de uso termina por cancelamento voluntário, sem tentativa registrada; não se trata de falha técnica.

**Relações de sequência**

- O desafio é aberto no C2 antes deste caso de uso (MM-MOD-002 §9.2, DC-28).
- O resultado é consultado no A8, como sequência temporal e não como relacionamento UML (DC-24).
- Após o envio de ao menos uma tentativa, o status pessoal no C1 passa a "Já analisado".
- Correções ou complementos exigem nova execução deste caso de uso, sem sobrescrever a tentativa anterior [RQ-09] [RQ-46] (DC-08).
- O lado da publicação de nova versão (RQ-37) é tratado no AD6 (MM-MOD-002 §11.2).

**Pendências e parâmetros**

- [PARAM] Implementação idempotente do envio e estratégia de reprocessamento da avaliação — MM-REQ-001 §10, item 4.
- [PARAM] Esquema concreto das regras de correspondência e testes positivos e negativos por desafio — MM-REQ-001 §10, item 6.

### A8 · Consultar feedback e solução de referência — Consolidado

| Campo | Conteúdo |
|---|---|
| Objetivo | Rever o resultado mais recente de um desafio, incluindo a situação da avaliação e a solução de referência, sem criar tentativa. |
| Ator primário | Aprendiz autenticado |
| Ator secundário | — |
| Requisitos relacionados | RQ-11, RQ-12, RQ-15, RQ-33, RQ-41 (restrição), RQ-42, RQ-47, RN-03, RN-04, RN-11 |
| Interações (MM-MOD-001) | I6, I9 |
| Decisões e pendências | DC-07 · DC-19 · DC-24 |
| Pré-condições | O aprendiz está autenticado (MM-MOD-002 §5). |
| Pós-condições de sucesso | 1. O aprendiz visualizou o resultado mais recente do desafio [RQ-15] [RQ-42].<br>2. Nenhuma tentativa foi criada [RQ-42]. |
| Garantias mínimas | Feedback e solução de referência não são exibidos antes do envio da tentativa correspondente [RQ-12] [RN-03]. |

**Fluxo principal**

1. O aprendiz solicita a consulta ao feedback de um desafio [RQ-42].
2. O sistema localiza a tentativa mais recente e o feedback disponível, sem criar tentativa [RQ-15] [RQ-42].
3. O sistema apresenta separadamente os problemas esperados identificados e não identificados, com explicação educacional sobre relevância, comportamento esperado e caminhos possíveis de melhoria [RQ-11].
4. O sistema apresenta as observações não reconhecidas identificadas como tal, explicando que isso não significa necessariamente que estejam erradas [RQ-33] [RN-11].
5. O sistema disponibiliza a solução de referência e sua explicação, sem sugerir que exista apenas uma implementação válida quando houver alternativas [RQ-12] [RN-03].
6. O feedback é descritivo, sem nota numérica ou ranking, e não afirma que uma melhoria em um único desafio comprova aprendizagem transferível [RQ-41] [RN-04].

**Fluxos alternativos**

- **A8.FA-01 — Avaliação pendente** (origem: passo 2)
  1. O sistema informa que a avaliação está pendente; o feedback só aparece como concluído quando a avaliação realmente terminar [RQ-47].
  2. A solução de referência pode ser consultada, pois a tentativa correspondente já foi enviada [RQ-12].

  Encerra o caso de uso. O aprendiz pode repetir a consulta posteriormente.

**Fluxos de exceção**

- **A8.FE-01 — Nenhuma tentativa enviada** (origem: passo 2)
  1. Não há feedback a apresentar, e o sistema não exibe a solução de referência [RQ-12] [RN-03].

  Encerra o caso de uso.

**Relações de sequência**

- O feedback consultado é produzido pela avaliação de uma tentativa enviada no A7 (DC-24).
- Para tentar novamente, o aprendiz inicia explicitamente uma nova análise no A7 [RQ-42].
- No MVP, apenas o feedback mais recente por desafio é disponibilizado; feedbacks anteriores e comparação entre tentativas ficam fora do escopo [RQ-15] [RQ-41].

**Pendências e parâmetros**

- Nenhuma pendência específica.

### AD1 · Autenticar-se como administrador — Consolidado

| Campo | Conteúdo |
|---|---|
| Objetivo | Acessar a área administrativa, com autorização validada no servidor. |
| Ator primário | Administrador |
| Ator secundário | — |
| Requisitos relacionados | RQ-25, RNF-02, RNF-03, RQ-03 (com ressalva — P3) |
| Interações (MM-MOD-001) | I10 |
| Decisões e pendências | DC-10 · DC-16 · DC-22 · DT-03 · P3 (resolvida) · P10 (parcialmente definida) · P11 |
| Pré-condições | Existe a conta administrativa, criada por procedimento controlado fora do cadastro público [RQ-25]. |
| Pós-condições de sucesso | 1. O administrador está autenticado, com sessão protegida [RQ-03 — login] [RNF-02] [DT-03].<br>2. O acesso à área administrativa foi autorizado pelo backend [RQ-25] [RNF-03].<br>3. O contador de tentativas malsucedidas consecutivas é zerado em decorrência desta autenticação bem-sucedida [RQ-03 — bloqueio por falhas] [DT-03]. |
| Garantias mínimas | Funcionalidades administrativas só são acessíveis com autorização validada no servidor; ocultar elementos na interface não substitui essa validação [RQ-25] [RNF-03]. |

**Fluxo principal**

1. O administrador informa as credenciais da conta administrativa e solicita a autenticação [RQ-03 — login] [DT-03].
2. O sistema valida as credenciais [RQ-03 — login].
3. O sistema valida no servidor que a conta possui autorização administrativa [RQ-25] [RNF-03].
4. O sistema estabelece uma sessão autenticada protegida [RQ-03 — sessão persistente] [RNF-02] [DT-03].
5. O sistema permite o acesso à área administrativa [RQ-25].

**Fluxos alternativos**

- Nenhum especificado na MM-REQ-001.

**Fluxos de exceção**

- **AD1.FE-01 — Credenciais inválidas** (origem: passo 2)
  1. O sistema não autentica e apresenta resposta neutra, reduzindo a enumeração de contas [RNF-02] [DT-03].
  2. O sistema registra a tentativa malsucedida para controle de falhas consecutivas e, se o número configurado for atingido, aplica restrição temporária proporcional, com proteção contra abuso da própria restrição [RQ-03 — bloqueio por falhas] [RNF-02] [DT-03].

  Retorna ao passo 1.

- **AD1.FE-02 — Restrição temporária ativa** (origem: passo 2)
  1. O sistema impede a conclusão da autenticação durante a vigência da restrição, com resposta neutra [RQ-03 — bloqueio por falhas] [RNF-02] [DT-03].

  Encerra o caso de uso sem autenticação. Após o término da restrição, novas tentativas são permitidas [RQ-03 — bloqueio por falhas].

- **AD1.FE-03 — Autorização administrativa negada** (origem: passo 3)
  1. O sistema nega o acesso às funcionalidades administrativas a contas sem autorização administrativa [RQ-25] [RNF-03].

  Encerra o caso de uso sem acesso à área administrativa.

**Relações de sequência**

- A autenticação administrativa é pré-condição dos casos AD2 a AD8, e não comportamento interno deles (MM-MOD-002 §9.2, DC-28).
- A1 e AD1 permanecem separados (DC-22).
- Logout, alteração de senha e invalidação de sessões do administrador [DT-03] não possuem caso de uso no MM-MOD-002 v1.1 (DC-10); ver §6 e P11.
- A recuperação de senha da conta administrativa ocorre no V4 [DT-06].

**Pendências e parâmetros**

- [PARAM] Mecanismo de sessão, armazenamento, duração, renovação e invalidação — MM-REQ-001 §10, item 1.
- [PARAM] Quantidade de falhas e duração da restrição temporária — MM-REQ-001 §10, item 2.
- [PARAM] Procedimento operacional para criar o primeiro administrador — MM-REQ-001 §10, item 7.
- [P10] Abrangência e parâmetros técnicos da restrição temporária (ver §4).
- [P11] Casos de uso da segurança administrativa no MM-MOD-002 (ver §4 e §6).

### SC-01 · Configuração do conteúdo avaliativo — Seção comum

Reaproveitamento textual referenciado por AD2, AD3 e AD4 (MM-MOD-002 §11.2; DC-12; DC-27). Não é caso de uso nem relacionamento «include».

| Elemento | Conteúdo | Origem |
|---|---|---|
| Problemas esperados | Para cada problema esperado, o administrador define localização de referência, descrição, explicação educacional, comportamento esperado e critérios estruturados usados na avaliação. | [RQ-16] |
| Solução de referência | O desafio possui solução de referência e explicação geral. | [RQ-16] |
| Critérios de avaliação | A avaliação utiliza regras estruturadas e critérios configurados previamente pelo administrador, sem depender de IA. | [RQ-32] |
| Critérios concretos | Os critérios concretos de correspondência e seus testes positivos e negativos são especificados no projeto técnico e na preparação de cada desafio. Esta seção não os define. | [RQ-32] [PARAM] MM-REQ-001 §10, item 6 |

**Passos de configuração** (executados dentro do caso de uso que referencia esta seção)

1. O administrador registra ou ajusta os problemas esperados, com localização de referência, descrição, explicação educacional, comportamento esperado e critérios estruturados [RQ-16].
2. O administrador registra ou ajusta a solução de referência e a explicação geral [RQ-16].
3. Os critérios configurados passam a ser os utilizados pela avaliação por regras estruturadas [RQ-32].

A completude exigida para publicação é verificada no AD6. O teste da avaliação com exemplos é realizado no AD5.

### AD2 · Criar desafio — Consolidado

| Campo | Conteúdo |
|---|---|
| Objetivo | Preparar um desafio novo com conteúdo, problemas esperados, critérios e solução de referência. |
| Ator primário | Administrador |
| Ator secundário | — |
| Requisitos relacionados | RQ-06, RQ-07, RQ-08, RQ-16, RQ-32 |
| Interações (MM-MOD-001) | I11 |
| Decisões e pendências | DC-12 · DC-17 · DC-26 · DC-27 |
| Pré-condições | O administrador está autenticado na área administrativa (AD1; MM-MOD-002 §9.2, DC-28). |
| Pós-condições de sucesso | 1. Existe um novo desafio, ainda não publicado, com o conteúdo e o conteúdo avaliativo informados [RQ-08] [RQ-16] (DC-17).<br>2. O desafio possui exatamente um nível de dificuldade e uma categoria principal [RQ-06] [RQ-07]. |

**Fluxo principal**

1. O administrador solicita a criação de um desafio [RQ-08].
2. O administrador informa o conteúdo do desafio: dificuldade, entre iniciante, intermediário e avançado [RQ-06]; categoria principal, entre lógica e condições, validação de dados, tratamento de erros e exceções, orientação a objetos e coleções e manipulação de dados [RQ-07]; e contexto, enunciado, código e alterações [RQ-08].
3. O administrador configura o conteúdo avaliativo conforme a SC-01 [RQ-16] [RQ-32].
4. O sistema registra o desafio como não publicado (DC-17) [RQ-08].

**Fluxos alternativos**

- Nenhum especificado na MM-REQ-001.

**Fluxos de exceção**

- **AD2.FE-01 — Dificuldade ou categoria inválida** (origem: passo 2)
  1. O sistema não aceita dificuldade fora dos três níveis nem categoria principal fora da lista definida [RQ-06] [RQ-07].

  Retorna ao passo 2.

**Relações de sequência**

- Após a criação, a avaliação pode ser testada no AD5 e o desafio publicado no AD6, após validação de completude (DC-17, DC-26).
- Um novo desafio também é a alternativa a uma nova versão quando houver alteração semântica após a primeira tentativa (AD4).

**Pendências e parâmetros**

- [PARAM] Esquema concreto das regras de correspondência — MM-REQ-001 §10, item 6.

### AD3 · Editar desafio — Consolidado

| Campo | Conteúdo |
|---|---|
| Objetivo | Ajustar um desafio existente sem quebrar o histórico; o administrador classifica a alteração como editorial ou semântica (S3). |
| Ator primário | Administrador |
| Ator secundário | — |
| Requisitos relacionados | RQ-16, RQ-18, RQ-35, RN-10 |
| Interações (MM-MOD-001) | I11 |
| Decisões e pendências | DC-11 · DC-14 · DC-18 · S3 · S4 |
| Pré-condições | O administrador está autenticado na área administrativa (AD1; MM-MOD-002 §9.2, DC-28). |
| Pós-condições de sucesso | 1. A alteração foi aplicada na versão atual do desafio [RQ-18] [RQ-35].<br>2. As tentativas existentes continuam associadas à versão exata analisada [RQ-18]. |
| Garantias mínimas | Uma alteração que possa mudar o conteúdo educacional, a interpretação ou a avaliação não é aplicada à versão atual depois da primeira tentativa enviada [RQ-18] [RN-10]. |

**Fluxo principal**

1. O administrador localiza e seleciona o desafio na área administrativa [S4] (DC-14).
2. O administrador realiza as alterações de conteúdo ou de conteúdo avaliativo, conforme a SC-01 [RQ-16].
3. O administrador classifica a alteração como editorial ou semântica [S3] (DC-11).
4. O sistema verifica se já existe tentativa enviada para o desafio [RQ-18].
5. Se ainda não houver tentativa enviada, ou se a alteração for puramente editorial, o sistema aplica a alteração na versão atual [RQ-18] [RQ-35].

**Fluxos alternativos**

- Nenhum especificado na MM-REQ-001.

**Fluxos de exceção**

- **AD3.FE-01 — Alteração semântica após a primeira tentativa** (origem: passo 5)
  1. O sistema não aplica a alteração na versão atual e indica que ela exige uma nova versão ou um novo desafio [RQ-18] [RQ-35] [RN-10].

  Encerra o caso de uso sem alteração. A alteração pode ser realizada no AD4 (nova versão) ou no AD2 (novo desafio).

**Relações de sequência**

- O sistema aplica as regras e preserva o histórico sem interpretar o significado das mudanças; a classificação é do administrador (DC-11).
- O AD4 é caso de uso independente, não extensão deste (MM-MOD-002 §9.2, DC-28).

**Pendências e parâmetros**

- [S3] Explicitar na MM-REQ-001 que o administrador classifica as alterações (MM-MOD-002 §11.1).
- [S4] Requisito explícito para consulta e localização de desafios na área administrativa (MM-MOD-002 §11.1).

### AD4 · Criar nova versão de desafio — Consolidado

| Campo | Conteúdo |
|---|---|
| Objetivo | Realizar alteração semântica após a primeira tentativa, criando uma nova versão em rascunho e preservando a versão anterior. |
| Ator primário | Administrador |
| Ator secundário | — |
| Requisitos relacionados | RQ-16, RQ-18, RQ-35, RQ-36, RN-10, RNF-05 |
| Interações (MM-MOD-001) | I11 |
| Decisões e pendências | DC-11 · DC-14 · DC-17 · DC-18 · S4 |
| Pré-condições | 1. O administrador está autenticado na área administrativa (AD1; MM-MOD-002 §9.2, DC-28).<br>2. O desafio já possui ao menos uma tentativa enviada, e a alteração desejada foi classificada como semântica [RQ-18] [RN-10] (DC-11). |
| Pós-condições de sucesso | 1. Existe uma nova versão do desafio, em rascunho, com seu próprio conteúdo e critérios [RQ-35] [RQ-36] (DC-17).<br>2. A versão anterior permanece preservada, com seu conteúdo e critérios, e as tentativas continuam associadas à versão exata analisada [RQ-18] [RQ-36] [RNF-05].<br>3. O desafio mantém a mesma identidade lógica entre as versões [RQ-36]. |
| Garantias mínimas | Tentativas, feedbacks produzidos e versões permanecem consistentes e associados aos registros corretos [RNF-05]. |

**Fluxo principal**

1. O administrador localiza e seleciona o desafio na área administrativa [S4] (DC-14).
2. O administrador solicita a criação de uma nova versão [RQ-18] [RQ-35].
3. O sistema cria uma nova versão em rascunho, mantendo a identidade lógica estável do desafio [RQ-36] (DC-17).
4. O administrador aplica as alterações de conteúdo e de conteúdo avaliativo na nova versão, conforme a SC-01 [RQ-16] [RN-10].
5. O sistema preserva a versão anterior e as associações das tentativas existentes [RQ-18] [RQ-36] [RNF-05].

**Fluxos alternativos**

- Nenhum especificado na MM-REQ-001.

**Fluxos de exceção**

- Nenhum especificado na MM-REQ-001.

**Relações de sequência**

- A nova versão pode ser testada no AD5 e é publicada no AD6 (DC-17, DC-26).
- Em vez de uma nova versão, o administrador pode criar um novo desafio no AD2 [RQ-18].
- O catálogo apresenta o versionamento de forma simples, sem expor identificadores técnicos [RQ-36].

**Pendências e parâmetros**

- [S4] Requisito explícito para consulta e localização de desafios na área administrativa (MM-MOD-002 §11.1).

### AD5 · Testar avaliação de desafio — Consolidado

| Campo | Conteúdo |
|---|---|
| Objetivo | Verificar os critérios com exemplos positivos e negativos, inclusive de versão em rascunho, sem gerar tentativas reais. |
| Ator primário | Administrador |
| Ator secundário | — |
| Requisitos relacionados | RQ-32, RQ-34 |
| Interações (MM-MOD-001) | I12, I13 |
| Decisões e pendências | DC-17 · DC-26 · S4 |
| Pré-condições | 1. O administrador está autenticado na área administrativa (AD1; MM-MOD-002 §9.2, DC-28).<br>2. O desafio, ou a versão em rascunho, possui critérios de avaliação configurados (SC-01) [RQ-32]. |
| Pós-condições de sucesso | 1. O administrador visualizou o resultado da avaliação para os exemplos informados [RQ-34].<br>2. Nenhuma tentativa real de aprendiz foi criada, e o teste não aparece em histórico de aprendiz [RQ-34]. |
| Garantias mínimas | Testes de avaliação nunca geram tentativas reais nem aparecem no histórico do aprendiz [RQ-34]. |

**Fluxo principal**

1. O administrador seleciona o desafio ou a versão em rascunho a testar [RQ-34] [S4] (DC-17).
2. O administrador informa exemplos positivos e negativos [RQ-34].
3. O sistema avalia os exemplos com as regras estruturadas e os critérios configurados [RQ-32].
4. O sistema apresenta os resultados dos testes [RQ-34].

**Fluxos alternativos**

- **AD5.FA-01 — Repetir o teste após ajustes** (origem: passo 4)
  1. O administrador ajusta os critérios (AD3 ou AD4, conforme a regra de versionamento) e repete o teste [RQ-32] [RQ-34].

  Retorna ao passo 2.

**Fluxos de exceção**

- Nenhum especificado na MM-REQ-001.

**Relações de sequência**

- O teste é opcional e anterior à publicação no AD6, que é decisão posterior do administrador (MM-MOD-002 §9.2, DC-26).

**Pendências e parâmetros**

- [PARAM] Conjunto de testes positivos e negativos por desafio — MM-REQ-001 §10, item 6.

### AD6 · Publicar desafio — Consolidado

| Campo | Conteúdo |
|---|---|
| Objetivo | Disponibilizar o desafio no catálogo, tanto na primeira publicação quanto na publicação de uma nova versão, após validação de completude. |
| Ator primário | Administrador |
| Ator secundário | — |
| Requisitos relacionados | RQ-17, RQ-37, RQ-51, RN-08 |
| Interações (MM-MOD-001) | I11, I13 |
| Decisões e pendências | DC-14 · DC-17 · S4 |
| Pré-condições | 1. O administrador está autenticado na área administrativa (AD1; MM-MOD-002 §9.2, DC-28).<br>2. Existe um desafio ou uma nova versão ainda não publicada (AD2 ou AD4; DC-17). |
| Pós-condições de sucesso | 1. O desafio, ou a nova versão, está publicado: aparece no catálogo e aceita novas tentativas [RN-08].<br>2. Na publicação de nova versão de desafio já analisado, o catálogo mantém "Já analisado" e exibe "Nova versão disponível" [RQ-51].<br>3. Análises abertas na versão anterior não podem mais ser enviadas [RQ-37]. |
| Garantias mínimas | Nenhum desafio incompleto é publicado [RQ-17]. |

**Fluxo principal**

1. O administrador localiza e seleciona o desafio ou a versão a publicar [S4] (DC-14).
2. O administrador solicita a publicação [RQ-17].
3. O sistema valida a completude: título, descrição, dificuldade, categoria, contexto, código, ao menos um problema esperado completo (localização, descrição, explicação e comportamento esperado), solução de referência e explicação da correção [RQ-17].
4. O sistema publica o desafio, que passa a aparecer no catálogo e a aceitar novas tentativas [RN-08].
5. Quando se trata de nova versão, ela passa a ser a versão atual: o catálogo mantém "Já analisado" para quem já analisou e exibe "Nova versão disponível" [RQ-51]; envios para a versão anterior deixam de ser aceitos [RQ-37].

**Fluxos alternativos**

- Nenhum especificado na MM-REQ-001.

**Fluxos de exceção**

- **AD6.FE-01 — Desafio incompleto** (origem: passo 3)
  1. O sistema não publica e apresenta as pendências que impedem a publicação [RQ-17].

  Encerra o caso de uso sem publicação.

**Relações de sequência**

- O lado do aprendiz da publicação de nova versão durante análise aberta é o A7.FE-03 (MM-MOD-002 §11.2).
- O teste prévio no AD5 é opcional (DC-26).

**Pendências e parâmetros**

- [S4] Requisito explícito para consulta e localização de desafios na área administrativa (MM-MOD-002 §11.1).

### AD7 · Arquivar desafio — Consolidado

| Campo | Conteúdo |
|---|---|
| Objetivo | Retirar o desafio do catálogo, bloqueando novas tentativas sem perder as existentes. |
| Ator primário | Administrador |
| Ator secundário | — |
| Requisitos relacionados | RQ-19, RQ-26, RQ-38, RN-09 |
| Interações (MM-MOD-001) | I11 |
| Decisões e pendências | DC-13 · DC-14 · DT-04 · P4 (resolvida) · S4 |
| Pré-condições | 1. O administrador está autenticado na área administrativa (AD1; MM-MOD-002 §9.2, DC-28).<br>2. O desafio está publicado. |
| Pós-condições de sucesso | 1. O desafio está arquivado: não aparece no catálogo normal e não aceita novas tentativas [RQ-19] [RN-09].<br>2. As tentativas anteriores permanecem preservadas [RQ-19] [RN-09]. |
| Garantias mínimas | Desafios não são excluídos permanentemente; o arquivamento é a forma de retirá-los de circulação [RQ-26] [DT-04]. |

**Fluxo principal**

1. O administrador localiza e seleciona o desafio na área administrativa [S4] (DC-14).
2. O administrador solicita o arquivamento [RQ-26].
3. O sistema arquiva o desafio, retirando-o do catálogo normal e bloqueando novas tentativas [RQ-19] [RN-09].
4. O sistema preserva as tentativas anteriores [RQ-19] [RN-09].
5. Envios de análises abertas nesse desafio passam a ser bloqueados pelo backend [RQ-19] [RQ-38].

**Fluxos alternativos**

- Nenhum especificado na MM-REQ-001.

**Fluxos de exceção**

- Nenhum especificado na MM-REQ-001.

**Relações de sequência**

- O lado do aprendiz do arquivamento durante análise aberta é o A7.FE-02.
- O desafio arquivado pode ser reativado no AD8.
- A interface administrativa não oferece exclusão permanente de desafios [RQ-26] [DT-04] (DC-13).

**Pendências e parâmetros**

- [S4] Requisito explícito para consulta e localização de desafios na área administrativa, incluindo arquivados (MM-MOD-002 §11.1).

### AD8 · Reativar desafio — Consolidado

| Campo | Conteúdo |
|---|---|
| Objetivo | Devolver um desafio arquivado ao catálogo, usando a versão válida atual. |
| Ator primário | Administrador |
| Ator secundário | — |
| Requisitos relacionados | RQ-39 |
| Interações (MM-MOD-001) | I11 |
| Decisões e pendências | DC-14 · S4 |
| Pré-condições | 1. O administrador está autenticado na área administrativa (AD1; MM-MOD-002 §9.2, DC-28).<br>2. O desafio está arquivado [RQ-39]. |
| Pós-condições de sucesso | 1. O desafio foi reativado com a versão válida atual, sem exigir nova versão [RQ-39].<br>2. Novas tentativas são permitidas enquanto o desafio estiver publicado [RQ-39]. |

**Fluxo principal**

1. O administrador localiza e seleciona o desafio arquivado na área administrativa [S4] (DC-14).
2. O administrador solicita a reativação [RQ-39].
3. O sistema reativa o desafio usando a versão válida atual, sem exigir nova versão [RQ-39].
4. O desafio volta a aceitar novas tentativas, respeitando as regras de versionamento [RQ-39].

**Fluxos alternativos**

- Nenhum especificado na MM-REQ-001.

**Fluxos de exceção**

- Nenhum especificado na MM-REQ-001.

**Relações de sequência**

- Alterações posteriores seguem o AD3 ou o AD4, conforme a regra de versionamento [RQ-39].

**Pendências e parâmetros**

- [S4] Requisito explícito para consulta e localização de desafios na área administrativa, incluindo arquivados (MM-MOD-002 §11.1).

---

## 4. Pendências

Numeração global, contínua entre os documentos de modelagem (§2.3). Antes de numerar uma nova pendência, foram consultadas as pendências P1–P11 e os parâmetros técnicos da MM-REQ-001 §10.

### 4.1 Pendências deste documento

| ID | Origem | Descrição | Afeta | Situação |
|---|---|---|---|---|
| P7 | MM-MOD-003 (piloto A2) | Comportamento esperado quando a invalidação da sessão no backend falha ou não pode ser confirmada. | A2 | **Resolvida (DT-02):** o logout só é efetivo após a confirmação da invalidação pelo backend; sem confirmação, a interface informa a situação sem afirmar que a sessão foi invalidada (A2.FE-01). |
| P12 | MM-MOD-003 (V3, V4, A3) | Regras de validação de senha (composição e tamanho) e dados exigidos para alterar a senha dentro da conta (por exemplo, confirmação da senha atual). A MM-REQ-001 não as define. | V3, V4, A3 | Aberta |
| P13 | MM-MOD-003 (C2) | Comportamento no acesso direto a desafio inexistente, não publicado ou arquivado (fora do caso de página já aberta, tratado no A7.FE-02). | C2 | Aberta |
| P14 | MM-MOD-003 (V3) | Comportamento do cadastro com e-mail já cadastrado, considerando a redução de enumeração de contas. | V3 | Aberta |
| P15 | MM-MOD-003 (V4) | Comportamento e prazo de validade do mecanismo de recuperação de senha inválido, expirado ou já utilizado. | V4 | Aberta |

### 4.2 Pendências registradas em outros documentos

| ID | Origem | Situação considerada neste documento |
|---|---|---|
| P1 | MM-MOD-001 / MM-MOD-002 | **Resolvida** (MM-MOD-001 v1.1, D28; DT-06): a recuperação atende também às contas administrativas, com o mesmo mecanismo e mensagens neutras. O MM-MOD-002 v1.1 ainda a registra como aberta (ver §6). |
| P2 | MM-REQ-001 / MM-MOD-001 / MM-MOD-002 | **Parcialmente resolvida** (DT-05): histórico educacional preservado quando justificável, separado dos dados pessoais, com anonimização prevista. **Continuam pendentes:** prazos, critérios legais e política detalhada de retenção e anonimização. |
| P3 | MM-MOD-002 | **Resolvida** (DT-03): autenticação, proteção de sessão, logout, invalidação após alteração ou redefinição de senha e autorização no backend aplicam-se também ao administrador. O impacto nos casos de uso do MM-MOD-002 segue na P11. |
| P4 | MM-MOD-002 | **Resolvida** (DT-04): não há exclusão permanente de desafios no MVP; o arquivamento retira o desafio de circulação. |
| P8 | MM-MOD-002 | **Resolvida no MM-MOD-001 v1.1** (D26, D27): as credenciais de acesso são a interação I15. A atualização do MM-MOD-002 segue na P11. |
| P9 | MM-MOD-002 | **Resolvida no âmbito da descrição textual:** o A1 adota o Visitante como ator primário e a pré-condição deixa de se apoiar na D16. O MM-MOD-002 v1.1 ainda a registra como aberta (ver §6). |
| P10 | MM-MOD-002 | **Parcialmente definida:** credenciais inválidas e restrição temporária recebem mensagens neutras, sem revelar a existência da conta nem detalhes do bloqueio; novas tentativas são permitidas após o término da restrição (A1.FE-02, AD1.FE-02). **Continuam pendentes:** abrangência da restrição e critérios técnicos de aplicação. |
| P11 | MM-MOD-001 v1.1 | **Aberta:** compatibilizar o MM-MOD-002 com o MM-MOD-001 v1.1 (interação do A1, casos de uso da segurança administrativa, registro das decisões sobre P1, P3, P4 e P8). |

### 4.3 Parâmetros técnicos pendentes

Permanecem sem valores definidos, conforme a MM-REQ-001 §10, e são citados nos casos de uso com o marcador `[PARAM]`: armazenamento, duração, renovação e invalidação de sessões e tokens (item 1); quantidade de falhas de login e duração da restrição temporária (item 2); limites e intervalos de solicitações de recuperação (item 3); implementação idempotente do envio e reprocessamento da avaliação (item 4); tamanho da página do catálogo e metas de desempenho (item 5); esquema concreto das regras de correspondência e testes por desafio (item 6); procedimento de criação do primeiro administrador (item 7); política detalhada de exclusão e retenção (item 8, relacionada à P2).

## 5. Decisões de especificação

Decisões aprovadas durante a elaboração das descrições, sem requisito específico na MM-REQ-001 que as sustente (marcador `[DT-xx]`, §2.3). Não criam requisitos nem alteram a baseline MM-REQ-001 v1.0.

| ID | Decisão | Origem | Aplicada em |
|---|---|---|---|
| DT-01 | Quando a autenticação não puder ser concluída por indisponibilidade do serviço ou por falha interna, o sistema informa que não foi possível concluir a operação, sem expor detalhes técnicos. Nenhuma sessão autenticada é estabelecida, conforme a garantia mínima do A1 [RQ-03 — login] [RN-01]. | Validação do A1 (18/11/2026) | A1.FE-03, passos 1 e 2 |
| DT-02 | O logout só é considerado efetivo após a confirmação da invalidação da sessão pelo backend. Se não houver confirmação, a interface informa a situação, sem afirmar que a sessão foi invalidada. | Decisão sobre a P7 (18/11/2026) | A2 (garantia mínima, A2.FE-01) |
| DT-03 | Autenticação, proteção de sessão, logout, invalidação de sessões após alteração ou redefinição de senha e autorização no backend aplicam-se também ao administrador, inclusive a restrição por falhas consecutivas e as respostas neutras. A alteração de senha administrativa está incluída no MVP. | Decisão sobre a P3 (18/11/2026); MM-MOD-001 v1.1, I10 | AD1 |
| DT-04 | Não há exclusão permanente de desafios no MVP. O arquivamento é utilizado para retirá-los de circulação. | Decisão sobre a P4 (18/11/2026); MM-MOD-001 v1.1, I11 | AD7 |
| DT-05 | Na exclusão de conta, o histórico educacional é preservado quando justificável, separado dos dados pessoais, com anonimização prevista. Prazos e critérios legais específicos continuam pendentes (P2). | Decisão sobre a P2 (18/11/2026) | A4 |
| DT-06 | A recuperação de senha atende também às contas administrativas, com o mesmo mecanismo seguro e mensagens neutras, sem distinguir o tipo de conta na solicitação. | Decisão sobre a P1 (18/11/2026); MM-MOD-001 v1.1, D28 | V4, AD1 (relações) |

## 6. Divergências com os documentos de referência

Divergências identificadas durante a consolidação. Nenhum documento de referência foi alterado; o tratamento no MM-MOD-002 segue na P11.

| # | Documento | Divergência | Tratamento neste documento |
|---|---|---|---|
| 1 | MM-MOD-002 v1.1, §8 | O A1 está associado à interação "I5 (origem a compatibilizar — P8)"; no MM-MOD-001 v1.1 a interação de autenticação é a I15. | O A1 usa a I15 (MM-MOD-001 v1.1). |
| 2 | MM-MOD-002 v1.1, §11 | P1, P3, P4, P8 e P9 constam como abertas, e a descrição da P10 não reflete as definições parciais. | Situação atualizada na §4.2. |
| 3 | MM-MOD-002 v1.1, DC-10 | Pela DT-03 (P3), o administrador tem logout e alteração de senha no MVP, mas o MM-MOD-002 atribui ao administrador apenas o AD1 entre as funcionalidades de conta; não há caso de uso para esses objetivos. | Registrado nas relações do AD1. Nenhum caso de uso foi criado (P11). |
| 4 | MM-MOD-002 v1.1, AD1 | O RQ-03 está associado "com ressalva — P3"; a ressalva foi resolvida pela DT-03. | O AD1 aplica os comportamentos de login, sessão e bloqueio do RQ-03. |
| 5 | MM-MOD-002 v1.1, §8 | A SC-01 utiliza o RQ-32 (critérios prévios), associado ao AD2 e ao AD5, mas não ao AD3 e ao AD4, que também a referenciam. | O RQ-32 é marcado na SC-01 e no AD2; o AD3 e o AD4 referenciam a SC-01 sem marcar o RQ-32. |
| 6 | MM-MOD-002 v1.1, §8 | Os casos AD2 a AD8 dependem da autenticação administrativa, mas não têm o RQ-25 associado; os casos A2, A3, A4 e A8 dependem da sessão do aprendiz, mas não têm o RN-01 associado. | As pré-condições citam o AD1 ou o ator do MM-MOD-002 §5, sem marcar requisitos fora da lista (DC-28). |
| 7 | MM-MOD-001 v1.1 | A versão consultada está pendente de aprovação. | Usada como referência mais recente; eventual alteração na aprovação exigirá revisão deste documento. |

## 7. Histórico de versões

| Versão | Data | Descrição | Status |
|---|---|---|---|
| 0.1 | 16/11/2026 | Padrão de especificação, convenção de rastreabilidade por comportamento, classificação de fluxos do A7, piloto A2 e registro da P7. Revisão: verificação de pendências existentes antes de nova numeração (§2.3); fluxo principal do A2 em nível comportamental, sem ordem técnica entre os efeitos do encerramento. Alinhamento terminológico da pós-condição 2 do A2 ao RQ-03 ("sessão invalidada"). **Aprovação parcial do A2:** aprovados pré-condição, fluxo principal, duas pós-condições de sucesso, rastreabilidade com RQ-03 e relação de sequência com A1 e V3. Tratamento de exceções do A2 **não concluído**: P7 permanece aberta, fluxo de exceção sem ID e garantia mínima indefinida em caso de falha parcial. Elaboração da primeira versão do A1 · Autenticar-se, em revisão (não aprovada). | Rascunho — aguardando aprovação |
| 0.2 | 18/11/2026 | Consolidação do A1 · Autenticar-se com as decisões incorporadas: ator primário Visitante (DC-35); pré-condição baseada na existência de conta de aprendiz apta à autenticação; pós-condições de autenticação, sessão estabelecida, atuação como Aprendiz autenticado e zeragem do contador de falhas; garantia mínima em caso de falha; fluxos de exceção A1.FE-01 (credenciais inválidas, com mensagem neutra também para e-mail não cadastrado), A1.FE-02 (restrição temporária ativa, com a mesma mensagem neutra e novas tentativas após o término) e A1.FE-03 (indisponibilidade ou falha interna); relações com V3, A2 e A3. P9 resolvida no âmbito da descrição textual. P10 parcialmente definida: abrangência e critérios técnicos da restrição continuam pendentes. Referência atualizada para o MM-MOD-002 v1.1. A1 consolidado, sujeito a validação final; demais conteúdos inalterados. | Rascunho — A1 consolidado, aguardando validação final |
| 0.3 | 18/11/2026 | Consolidação definitiva do A1 · Autenticar-se, **aprovado e consolidado**. Ajustes: rastreabilidade dos passos 1 e 2 do A1.FE-03 pela decisão de especificação DT-01; inclusão do marcador `[DT-xx]` na §2.3 e da §5 (Decisões de especificação), com renumeração do histórico para §6; redação do passo 5 do A1.FE-01 explicitando o encerramento da tentativa sem autenticação, a nova tentativa e o retorno ao passo 1 do fluxo principal; pós-condição 4 restrita à autenticação bem-sucedida. Comportamentos aprovados inalterados. P8 e P10 permanecem abertas; P10 parcialmente definida. A2 permanece aprovado parcialmente; demais casos de uso pendentes. | Rascunho — A1 aprovado e consolidado |
| 1.0 | 18/11/2026 | Consolidação do documento: descrição dos 18 casos de uso do MM-MOD-002 (C1, C2, V3, V4, A3, A4, A7, A8 e AD1 a AD8 elaborados; A1 atualizado para a interação I15 do MM-MOD-001 v1.1; A2 concluído com o A2.FE-01 e a garantia mínima, pela DT-02); elaboração da SC-01; decisões de especificação DT-02 a DT-06, derivadas das decisões aprovadas sobre P7, P3, P4, P2 e P1; registro das pendências P12 a P15; atualização da situação de P1 a P4 e P7 a P11 (§4); registro das divergências com os documentos de referência (§6); revisão de rastreabilidade de todos os casos de uso. Pendências remanescentes: P2 e P10 (parciais), P11 a P15 e parâmetros técnicos da MM-REQ-001 §10. | Consolidado |
