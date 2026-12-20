# MM-MOD-009 — Arquitetura do Sistema

| Campo | Valor |
|---|---|
| Identificador | MM-MOD-009 |
| Versão | 0.5 |
| Status | **Em elaboração.** Contém apenas as decisões já aprovadas; as demais seções serão preenchidas de forma incremental. |
| Fase | 4. Arquitetura e projeto técnico |
| Data | 20/12/2026 |
| Autor | Igor (com apoio do Claude como mentor) |
| Localização | `docs/04-arquitetura/` |
| ADRs | `decisions/` (índice em `decisions/README.md`) |

> Marcadores: **[Fato]** consta nos documentos de origem; **[Decisão]** aprovada pelo Igor; **[Sugestão]** recomendação ainda não aprovada; **[Hipótese]** suposição a confirmar; **[Pendência]** questão aberta.

## 1. Objetivo e escopo

Definir a arquitetura técnica do MergeMentor antes da implementação: estilo arquitetural, organização do backend e do frontend, persistência, segurança, tratamento de erros, testes e ambientes. As decisões relevantes são registradas como ADRs.

**Fora do escopo:** código, contratos detalhados de cada endpoint (planejamento), backlog e tarefas (fase 5), deploy e CI/CD (fase 8).

## 2. Decisões de processo

| ID | Decisão | Data |
|---|---|---|
| DP-01 | MM-MOD-006, MM-MOD-007 e MM-MOD-008 são usados como **base de trabalho** da arquitetura. A aprovação formal desses documentos e das propostas pendentes (por exemplo, DFP-01 a DFP-12 e DV-01 do MM-MOD-008) continua como **pendência documental**, e nada disso é considerado aprovado automaticamente. | 24/11/2026 |
| DP-02 | O identificador MM-MOD-009 é mantido. As ADRs ficam em arquivos separados em `decisions/`, com índice e referências neste documento. | 24/11/2026 |
| DP-03 | O `docs/00-estado-do-projeto.md` não é alterado sem autorização do Igor. | 24/11/2026 |

## 3. Referências utilizadas

| Documento | Versão | Situação | Uso |
|---|---|---|---|
| MM-REQ-001 — Especificação de Requisitos | 1.0 | Baseline | RNF-01 a RNF-12, §9, §10 (parâmetros técnicos), §12 (riscos) |
| MM-MOD-001 — Diagrama de Contexto | 1.1 | Pendente de aprovação | D12–D15, D28 |
| MM-MOD-003 — Descrições dos Casos de Uso | 1.0 | Conforme o documento | DT-01 a DT-06; P7, P10, P12–P15 |
| MM-MOD-004 — Diagramas de Atividades | 1.0 | Pendente de aprovação | DA-01 a DA-04 |
| MM-MOD-005 — Diagrama de Classes | 1.0 | Pendente de aprovação | DCL-01 a DCL-11; RC-01 a RC-16; P16–P21 |
| MM-MOD-006 — MER conceitual | 1.0 | Pendente de aprovação (base de trabalho — DP-01) | Entidades e regras de integridade |
| MM-MOD-007 — Modelo Lógico Relacional | 1.0 | Pendente de aprovação (base de trabalho — DP-01) | Estrutura relacional; DLR-01 a DLR-09 |
| MM-MOD-008 — Modelo Físico | 1.0 | Pendente de aprovação (base de trabalho — DP-01) | DDL PostgreSQL 16; DF-01 a DF-10; LF-01 a LF-12 |

## 4. Requisitos que dirigem a arquitetura

*A elaborar.*

## 5. Visão geral e diagramas

*A elaborar (proposta: notação C4, com níveis de contexto, contêineres e componentes).*

## 6. Estilo arquitetural

**[Decisão — AD-01 / [ADR-001](../../decisions/ADR-001_Estilo_Arquitetural.md)]** Monólito organizado por funcionalidade, em camadas, com isolamento seletivo das regras de domínio.

Condições:

1. O motor de avaliação é independente de Spring Boot e de JPA.
2. As regras de publicação e versionamento serão isoladas quando estiverem suficientemente definidas, sem antecipar as pendências P16 a P19.
3. E-mail e relógio podem ter interfaces, para desacoplar e facilitar os testes.
4. Nenhuma abstração, interface ou mapeador é criado sem benefício concreto.
5. Os modelos de dados não são alterados sem análise de impacto e aprovação do Igor.

Justificativa resumida: a maior parte do sistema é CRUD, e camadas são suficientes para ele. Há justificativa concreta para isolar regras apenas na avaliação e na publicação/versionamento, que são as áreas citadas pelo RNF-10 e pelo RNF-11. Alternativas e consequências estão na ADR-001.

## 7. Organização do backend

**[Decisão — AD-03 / [ADR-003](../../decisions/ADR-003_Organizacao_Interna_Backend.md)]**

### 7.1 Módulos

| Módulo | Responsabilidade | Tabelas (MM-MOD-008) | Casos de uso |
|---|---|---|---|
| `account` | Cadastro, autenticação, sessão, senha, recuperação e solicitação de exclusão | `account`, `password_recovery_request`, `account_deletion_request` | V3, V4, A1–A4, AD1 |
| `challenge` | Autoria: criar, editar, versionar, publicar, arquivar, reativar e testar a avaliação | `challenge`, `challenge_version`, `expected_issue`, `evaluation_criterion` | AD2–AD8 |
| `catalog` | Leitura pública: listagem, filtros, busca, página do desafio sem gabarito, status pessoal | nenhuma própria (somente leitura) | C1, C2 |
| `practice` | Envio de análise, consulta de feedback e reprocessamento | `attempt`, `observation`, `feedback`, `issue_result`, `justification` | A7, A8 |
| `evaluation` | Motor de avaliação em Java puro (ADR-001) | nenhuma | usado por A7 e AD5 |
| `shared` | Somente recursos realmente transversais | — | — |

### 7.2 Estrutura interna

| Subpacote | Conteúdo |
|---|---|
| `api` | Controllers REST e DTOs de entrada e saída |
| `application` | Serviços de aplicação: orquestração dos casos de uso e transações |
| `domain` | Entidades e regras de domínio |
| `infrastructure/persistence` | Repositórios Spring Data JPA e detalhes de persistência |

O módulo `evaluation` contém somente código Java independente de Spring Boot e de JPA. Um módulo só cria os subpacotes de que precisar.

### 7.3 Comunicação entre módulos

- Somente por APIs públicas (serviços e consultas de `application`).
- Referências entre módulos por identificador (UUID). As FKs do banco permanecem.
- Entidades e repositórios de um módulo não são acessados por outros módulos.
- A interface "existe tentativa?" é declarada em `challenge` e implementada por `practice`.
- Sem eventos de domínio neste momento. Nenhuma abstração sem justificativa concreta.

```
catalog    → challenge, practice   (somente leitura)
practice   → challenge, evaluation, account (apenas o identificador do aprendiz)
challenge  → evaluation            (AD5)
challenge  → interface "existe tentativa?" ← implementada por practice
todos      → shared
evaluation → nenhum módulo
```

Não são permitidos ciclos entre módulos. A verificação automática dessas regras será avaliada na AD-22.

## 8. Persistência

### 8.1 Criação e evolução do esquema

**[Decisão — AD-06 / [ADR-006](../../decisions/ADR-006_Evolucao_do_Esquema_Flyway.md)]**

1. O esquema é criado e evoluído exclusivamente pelo **Flyway**, com migrações `V<n>__<descricao>.sql` em `backend/src/main/resources/db/migration`.
2. A **V1** é o DDL do MM-MOD-008, sem `BEGIN`/`COMMIT`.
3. Uma migração aplicada **nunca é editada**; toda mudança entra em nova migração.
4. O Hibernate usa **`ddl-auto: validate`** em todos os ambientes.
5. Os desafios da entrega 1 entram por **migrações de seed** (a partir da V2), com UUIDs fixos, *dollar quoting* e critérios em migração posterior (AD-16).
6. Migração que altere a estrutura do MM-MOD-008 exige análise de impacto, aprovação do Igor e atualização da modelagem.

Justificativa resumida: o esquema já existe em SQL validado e contém restrições (`CHECK`, índice parcial, nomes padronizados) que o Hibernate não reproduziria; scripts manuais não rodam no CI. O Liquibase também atenderia, mas sem vantagem para um único PostgreSQL. Alternativas e consequências na ADR-006.

### 8.2 Demais decisões de persistência

*A elaborar (AD-05, AD-07, AD-08).*

## 9. Fluxos críticos

*A elaborar (AD-14 a AD-17).*

## 10. Autenticação, autorização e sessões

*A elaborar (AD-09 a AD-12).*

## 11. Segurança e proteção de dados

*A elaborar (AD-13, AD-24).*

## 12. API REST

*A elaborar (AD-18, AD-20).*

## 13. Validação e tratamento de erros

*A elaborar (AD-19).*

## 14. Frontend

### 14.1 Entrega ao navegador e organização do repositório

**[Decisão — AD-02 / [ADR-002](../../decisions/ADR-002_Mesma_Origem_Frontend_Backend.md)]**

1. O navegador acessa frontend e backend pela **mesma origem**.
2. **Monorepo**, com os diretórios `backend/` e `frontend/` separados e builds independentes.
3. Em desenvolvimento, o proxy do servidor do frontend encaminha as requisições da API para o backend.
4. O prefixo **`/api/`** é reservado ao backend. O frontend usa somente caminhos relativos (`/api/...`).
5. A escolha entre Spring Boot servindo os arquivos do frontend (A) e proxy reverso (C) fica adiada para a fase 8 (PT-01). A alternativa A é apenas o ponto de partida.

Justificativa resumida: com uma única origem não há CORS, e a sessão (AD-09) pode usar cookie com a configuração mais restritiva. Como o código é igual nas alternativas A e C, adiar a escolha não gera retrabalho. Consequência a tratar na AD-09: proteção contra CSRF.

### 14.2 Estrutura interna do frontend

*A elaborar (AD-21).*

## 15. Estratégia de testes

*A elaborar (AD-22).*

## 16. Ambientes e configuração

### 16.1 Versões da plataforma

**[Decisão — AD-04 / [ADR-004](../../decisions/ADR-004_Versoes_Plataforma.md)]**

| Item | Decisão |
|---|---|
| Java | **25 LTS**, distribuição **Eclipse Temurin** |
| Spring Boot | **4.2.x** como linha-alvo. A **4.1.x** só é usada diante de problema real de compatibilidade com dependência indispensável, com justificativa registrada |
| PostgreSQL | **18.x**, sempre na última versão menor disponível |
| Build | **Maven** |

**Política de atualização:** versões principais fixadas no projeto e alteradas somente por nova decisão registrada; versões de correção atualizadas regularmente; mesmas versões de Java e PostgreSQL em desenvolvimento, testes e produção; dependências gerenciadas pelo Spring Boot sem versão sobrescrita sem justificativa.

**Compatibilidade verificada (fontes oficiais, 24/11/2026):** Java 25 ↔ Spring Boot 4.2 (suporta Java 17 a 27); Maven 3.6.3+ ↔ Spring Boot 4.2; Hibernate 7.4 ↔ Java 25; Hibernate 7.4 ↔ PostgreSQL 18 (mínimo do dialeto 14.0, sem certificação explícita da 18); Flyway ↔ PostgreSQL 18 (versão listada como verificada). **Não confirmados:** driver JDBC 42.7.14 ↔ PostgreSQL 18 (risco baixo) e bibliotecas de terceiros ainda não escolhidas (PT-03). Detalhes e fontes na ADR-004.

> **Limitação explícita — DDL parcialmente validado no PostgreSQL 18.** Em 17/12/2026 (estratégia R2 da PT-02), o script do MM-MOD-008 foi aplicado como migração V1 em `postgres:18` via Testcontainers, e o teste `DatabaseMigrationTests` confirmou a versão 18, a migração bem-sucedida e as 12 tabelas. **Os 49 testes de validação (`MM-MOD-008_testes_validacao.sql`) ainda não foram reexecutados no PostgreSQL 18.** Até a conclusão da PT-02, nenhum documento deve afirmar que o DDL foi integralmente validado no PostgreSQL 18. O MM-MOD-008 não foi alterado.

### 16.2 Ambientes e configuração

*A elaborar (AD-23).*

## 17. Índice de decisões arquiteturais

| ID | Decisão | Status | ADR |
|---|---|---|---|
| AD-01 | Estilo arquitetural | **Aprovada** (24/11/2026) | [ADR-001](../../decisions/ADR-001_Estilo_Arquitetural.md) |
| AD-02 | Frontend e backend na mesma origem; monorepo | **Aprovada** (24/11/2026) | [ADR-002](../../decisions/ADR-002_Mesma_Origem_Frontend_Backend.md) |
| AD-03 | Organização interna do backend | **Aprovada** (24/11/2026) | [ADR-003](../../decisions/ADR-003_Organizacao_Interna_Backend.md) |
| AD-04 | Versões de Java, Spring Boot e PostgreSQL | **Aprovada** (24/11/2026) | [ADR-004](../../decisions/ADR-004_Versoes_Plataforma.md) |
| AD-05 | Tecnologia de acesso a dados | A decidir | — |
| AD-06 | Criação e evolução do esquema (*migrations*) | **Aprovada** (20/12/2026) | [ADR-006](../../decisions/ADR-006_Evolucao_do_Esquema_Flyway.md) |
| AD-07 | Mapeamento das contas e da FK composta | A decidir | — |
| AD-08 | UUID gerado pela aplicação com JPA | A decidir | — |
| AD-09 | Sessão: servidor ou JWT; renovação e revogação | A decidir | — |
| AD-10 | Restrição de login e de recuperação | A decidir | — |
| AD-11 | Hash de senha e token de recuperação | A decidir | — |
| AD-12 | Autorização por papel e criação do primeiro administrador | A decidir | — |
| AD-13 | Imutabilidade no banco (LF-07) | A decidir | — |
| AD-14 | Envio idempotente | A decidir | — |
| AD-15 | Avaliação síncrona ou assíncrona e reprocessamento | A decidir | — |
| AD-16 | Formato do critério de avaliação | A decidir | — |
| AD-17 | Teste de avaliação pelo administrador | A decidir | — |
| AD-18 | Estilo da API, formato de erro, paginação e documentação | A decidir | — |
| AD-19 | Camadas de validação e tradução de erros | A decidir | — |
| AD-20 | Busca textual no catálogo | A decidir | — |
| AD-21 | Estrutura do frontend | A decidir | — |
| AD-22 | Estratégia de testes | A decidir | — |
| AD-23 | Ambientes e configuração | A decidir | — |
| AD-24 | Logs e privacidade | A decidir | — |

## 18. Rastreabilidade

*A elaborar.*

## 19. Riscos, limitações e pendências técnicas

### 19.1 Pendências documentais

| ID | Pendência | Origem |
|---|---|---|
| PD-01 | Aprovação formal do MM-MOD-006, MM-MOD-007 e MM-MOD-008 e das propostas pendentes do MM-MOD-008 (DFP-01 a DFP-12, DV-01) | DP-01 |
| PD-02 | `docs/00-estado-do-projeto.md` desatualizado (13/11/2026) | DP-03 |

### 19.2 Pendências técnicas

| ID | Pendência | Origem | Prazo |
|---|---|---|---|
| PT-01 | Escolher entre Spring Boot servindo os arquivos do frontend (A) e proxy reverso (C) | AD-02 / ADR-002 | Fase 8 |
| PT-02 | Revalidar o DDL do MM-MOD-008 (script e 49 testes) no PostgreSQL 18. **Estratégia aprovada:** R1, imagem oficial `postgres:18` em contêiner descartável, se o Docker estiver disponível e funcionando; caso contrário, R2, validação com Testcontainers e `postgres:18` no início da implementação. Resultado registrado neste documento, sem alterar o MM-MOD-008. **Situação (20/12/2026): parcial** — script aplicado e verificado via R2 (§16.1); 49 testes pendentes | AD-04 / ADR-004 | Antes de iniciar a implementação da persistência |
| PT-03 | Verificar a compatibilidade com Spring Boot 4.2 e Java 25 de cada biblioteca de terceiros quando for selecionada (por exemplo: documentação da API, verificação de arquitetura) | AD-04 / ADR-004 | Na decisão que selecionar a biblioteca |

### 19.3 Riscos técnicos

| ID | Risco | Mitigação | Origem |
|---|---|---|---|
| RT-01 | O suporte OSS do Spring Boot 4.2 termina em 31/12/2027; sem atualização, o projeto ficaria sem correções de segurança | Planejar a atualização para a linha seguinte antes dessa data | AD-04 |
| RT-02 | Material de estudo majoritariamente em Spring Boot 3.x; exemplos podem não funcionar na linha 4 | Consultar a documentação oficial da versão 4.2 e o guia de migração | AD-04 |
| RT-03 | DDL executado no PostgreSQL 18, mas sem os 49 testes de validação | PT-02 | AD-04 |

### 19.4 Pendências de produto e modelagem que a arquitetura deve acomodar, sem decidir

P2, P12, P13, P14, P15, P16 a P24 e os parâmetros da MM-REQ-001 §10. *Detalhamento a elaborar.*

## 20. Critérios de aceitação do documento

*A elaborar.*

## 21. Histórico de versões

| Versão | Data | Descrição | Status |
|---|---|---|---|
| 0.1 | 24/11/2026 | Estrutura inicial; decisões de processo DP-01 a DP-03; AD-01 aprovada (ADR-001); índice das decisões AD-01 a AD-24. | Em elaboração |
| 0.2 | 24/11/2026 | AD-02 aprovada (ADR-002): mesma origem, monorepo, proxy em desenvolvimento, prefixo `/api/`; pendência técnica PT-01. | Em elaboração |
| 0.3 | 24/11/2026 | AD-03 aprovada (ADR-003): módulos, estrutura interna e regras de comunicação. | Em elaboração |
| 0.4 | 24/11/2026 | AD-04 aprovada (ADR-004): Java 25 LTS (Temurin), Spring Boot 4.2.x, PostgreSQL 18.x, Maven e política de atualização; compatibilidade verificada; limitação explícita do DDL não validado no PostgreSQL 18; PT-02 (com estratégia R1/R2), PT-03; riscos RT-01 a RT-03. | Em elaboração |
| 0.5 | 20/12/2026 | AD-06 aprovada (ADR-006): Flyway, V1 = DDL do MM-MOD-008, migrações imutáveis, `ddl-auto: validate`, seed por migração (§8.1). PT-02 atualizada para parcial (script aplicado no PostgreSQL 18 via R2; 49 testes pendentes); §16.1 e RT-03 ajustados. | Em elaboração |
