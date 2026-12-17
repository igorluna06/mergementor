# ADR-003 — Organização interna do backend

| Campo | Valor |
|---|---|
| Identificador | ADR-003 (decisão AD-03 do MM-MOD-009) |
| Status | **Aprovada** |
| Data | 24/11/2026 |
| Decisor | Igor |
| Documento relacionado | `docs/04-arquitetura/MM-MOD-009_Arquitetura_do_Sistema.md` |
| Fase | 4. Arquitetura e projeto técnico |

## 1. Contexto

A ADR-001 definiu um monólito por funcionalidade, em camadas, com isolamento seletivo das regras de domínio. Esta ADR define quais são os módulos, como cada um se organiza internamente e como os módulos podem se comunicar.

- **[Fato]** Os 18 casos de uso formam quatro áreas: conta (V3, V4, A1–A4, AD1), catálogo (C1, C2), autoria de desafios (AD2–AD8) e prática (A7, A8).
- **[Fato]** O motor de avaliação é usado no envio (A7) e no teste do administrador (AD5, RQ-34). Pela ADR-001, ele não pode depender de Spring nem de JPA.
- **[Fato]** Há duas dependências cruzadas que formariam ciclos:
  - O **catálogo** precisa das tentativas para calcular o status pessoal e o indicador "Nova versão disponível" (RQ-05, RQ-51, DCL-07).
  - A **autoria** precisa saber se já existem tentativas para decidir se uma alteração exige nova versão (RQ-18, P17), enquanto a **prática** precisa da versão do desafio.

## 2. Alternativas consideradas

| Aspecto | Alternativa | Avaliação |
|---|---|---|
| Granularidade | G1. Três módulos (`account`, `challenge` com o catálogo, `practice` com a avaliação) | Gera ciclos nos dois sentidos e tira o isolamento da avaliação |
| | **G2. Cinco módulos + `shared` (escolhida)** | — |
| | G3. Um módulo por agregado ou por tabela | Fragmentação sem ganho para o MVP |
| Estrutura interna | E1. Pacote plano por módulo | Classes de responsabilidades diferentes ficam misturadas em módulos maiores |
| | **E2. Subpacotes por responsabilidade (escolhida, com ajuste)** | — |
| | E3. Subpacotes hexagonais (`port`, `adapter`) | Contraria a condição 4 da ADR-001 |
| Comunicação | C1. Acesso livre entre classes | Leva a dependências ocultas e circulares |
| | **C2. API pública do módulo e referência por ID (escolhida)** | — |
| | C3. Eventos de domínio | Sem necessidade concreta no momento |

## 3. Decisão

### 3.1 Módulos (G2)

| Módulo | Responsabilidade | Tabelas (MM-MOD-008) | Casos de uso |
|---|---|---|---|
| `account` | Cadastro, autenticação, sessão, senha, recuperação e solicitação de exclusão | `account`, `password_recovery_request`, `account_deletion_request` | V3, V4, A1–A4, AD1 |
| `challenge` | Autoria: criar, editar, versionar, publicar, arquivar, reativar e testar a avaliação | `challenge`, `challenge_version`, `expected_issue`, `evaluation_criterion` | AD2–AD8 |
| `catalog` | Leitura pública: listagem, filtros, busca, página do desafio sem gabarito, status pessoal | nenhuma própria (somente leitura) | C1, C2 |
| `practice` | Envio de análise, consulta de feedback e reprocessamento da avaliação | `attempt`, `observation`, `feedback`, `issue_result`, `justification` | A7, A8 |
| `evaluation` | Motor de avaliação, em Java puro | nenhuma | usado por A7 e AD5 |
| `shared` | Somente recursos realmente transversais (por exemplo: tratamento de erros, relógio, porta de e-mail) | — | — |

`catalog` fica separado de `challenge` porque as responsabilidades são distintas (leitura pública × autoria administrativa) e porque a separação evita o ciclo do status pessoal.

### 3.2 Estrutura interna de cada módulo (E2 ajustada)

| Subpacote | Conteúdo |
|---|---|
| `api` | Controllers REST e DTOs de entrada e saída |
| `application` | Serviços de aplicação: orquestram os casos de uso e definem as transações |
| `domain` | Entidades e regras de domínio |
| `infrastructure/persistence` | Repositórios Spring Data JPA e demais detalhes de persistência |

O módulo `evaluation` não segue essa estrutura: contém somente código Java independente de Spring Boot e de JPA (ADR-001). Um módulo só cria os subpacotes de que precisar; por exemplo, `catalog`, que não é dono de tabelas, não terá entidades próprias.

### 3.3 Comunicação entre módulos (C2)

1. Os módulos se comunicam somente por suas **APIs públicas** (serviços e consultas expostos em `application`).
2. **Entre módulos, as referências são feitas por identificador (UUID).** Dentro de um módulo, os relacionamentos JPA podem ser usados normalmente. As FKs do banco (MM-MOD-008) não mudam: a regra vale para o código Java.
3. Entidades e repositórios de um módulo **não** são acessados diretamente por outros módulos.
4. A interface que verifica a existência de tentativas é **declarada em `challenge`** e **implementada por `practice`**. Assim, `practice` depende de `challenge`, mas `challenge` não depende de `practice`.
5. **Sem eventos de domínio** neste momento.
6. Nenhuma abstração é adicionada sem justificativa concreta (ADR-001, condição 4).

**Dependências permitidas**

```
catalog    → challenge, practice   (somente leitura)
practice   → challenge, evaluation, account (apenas o identificador do aprendiz autenticado)
challenge  → evaluation            (teste de avaliação — AD5)
challenge  → interface própria "existe tentativa?" ← implementada por practice
todos      → shared
evaluation → nenhum módulo
```

Não são permitidos ciclos entre módulos.

## 4. Consequências

**Positivas**
- Cada tabela tem um único módulo dono, e cada pendência de modelagem afeta um único módulo: P16–P19 afetam `challenge`, P20–P21 afetam `practice`, P2 e P12–P15 afetam `account`.
- Não há ciclos, e cada módulo pode ser testado com substitutos simples.
- Separar `domain` de `infrastructure/persistence` deixa as entidades e regras livres dos repositórios, o que reforça a regra da ADR-001 de que as entidades não acessam repositórios.

**Negativas e cuidados**
- **Visibilidade no Java:** uma classe usada entre subpacotes precisa ser `public` e, portanto, fica visível também para outros módulos. As fronteiras dependem de convenção até que a verificação automática seja avaliada (AD-22).
- **Referência por ID:** alguns casos de uso precisam carregar dados em duas etapas em vez de navegar pelo objeto. As consultas do catálogo precisam ser projetadas com cuidado (AD-05, AD-20).
- **Entidades JPA em `domain`:** as entidades continuam anotadas com JPA. Isso é coerente com a ADR-001, que só exige independência de JPA para o motor de avaliação.

## 5. Decisões e documentos afetados

- **Decisões influenciadas:**
  - AD-05 a AD-08: mapeamento e referência por ID (a confirmar na AD-07).
  - AD-09 e AD-12: posição da configuração de segurança (`account` ou `shared`).
  - AD-15 e AD-17: fluxo de envio e teste de avaliação.
  - AD-20: consultas do catálogo.
  - AD-22: verificação automática das dependências.
- **Fora desta decisão:** o nome do pacote raiz (a definir no planejamento).
- **Pendência relacionada:** DV-01 do MM-MOD-008 (nome `justification`), que afeta o nome da classe correspondente em `practice`.
- **Documentos anteriores alterados:** nenhum.

## 6. Rastreabilidade

Casos de uso C1, C2, V3, V4, A1–A4, A7, A8, AD1–AD8 (MM-MOD-002/003); RQ-05, RQ-18, RQ-34, RQ-51; RNF-10, RNF-11; DCL-07 (MM-MOD-005); MM-MOD-008 (tabelas por módulo); ADR-001.

## 7. Histórico

| Data | Alteração |
|---|---|
| 24/11/2026 | Alternativas analisadas; decisão aprovada pelo Igor, com o ajuste do subpacote `infrastructure/persistence` e as definições adicionais sobre eventos de domínio, `shared` e abstrações. |
