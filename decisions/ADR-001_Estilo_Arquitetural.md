# ADR-001 — Estilo arquitetural

| Campo | Valor |
|---|---|
| Identificador | ADR-001 (decisão AD-01 do MM-MOD-009) |
| Status | **Aprovada** |
| Data | 24/11/2026 |
| Decisor | Igor |
| Documento relacionado | `docs/04-arquitetura/MM-MOD-009_Arquitetura_do_Sistema.md` |
| Fase | 4. Arquitetura e projeto técnico |

## 1. Contexto

O MergeMentor precisa de um estilo arquitetural para o backend antes do início da implementação. As forças identificadas foram:

- **[Fato]** A maior parte do sistema é CRUD com validação: cadastro, catálogo e edição de rascunhos (RQ-01, RQ-05, RQ-23).
- **[Fato]** Autenticação, sessão e bloqueio de login são infraestrutura de segurança, tratada pelo framework (RQ-02, RQ-03, RNF-02).
- **[Fato]** Três áreas concentram regras críticas:
  - **avaliação** (RQ-29 a RQ-33, RC-12), que é usada tanto no envio real quanto no teste do administrador (RQ-34, RC-14);
  - **publicação e versionamento** (RQ-17, RQ-18, RI-04), que ainda dependem das pendências P16 a P19;
  - **envio da tentativa** (RI-07, RN-12, RQ-44).
- **[Fato]** O RNF-10 e o RNF-11 exigem que as regras de avaliação, publicação e versionamento possam ser testadas e alteradas sem modificações manuais no banco.
- **[Fato]** O MVP tem um único desenvolvedor, um único banco e não tem requisitos de escala. As tabelas de áreas diferentes estão ligadas por FKs (MM-MOD-008).
- **[Fato]** O MM-MOD-005 já indica que a avaliação "tende a ser um serviço de domínio" (§ processo de avaliação).

## 2. Alternativas consideradas

| Alternativa | Resumo | Motivo de não ser escolhida |
|---|---|---|
| A. Monólito em camadas, pacotes por camada | `controller` / `service` / `repository` / `entity` | Mistura as áreas de negócio. A avaliação fica presa a repositórios, o que dificulta o RNF-11 |
| B. Monólito em camadas, pacotes por funcionalidade | Um pacote por área, com as camadas dentro | Base adequada, mas sozinha não isola a avaliação |
| C. Clean/Hexagonal completo | Domínio puro, portas e adaptadores, modelos de persistência separados com mapeadores | Custo desproporcional: modelos e mapeadores duplicados para 12 tabelas, maioria CRUD. As dificuldades do JPA continuam, só mudam de lugar |
| **D. Híbrido (escolhida)** | B + isolamento seletivo das regras de domínio | — |
| E. Microsserviços | Serviços separados por área | Rompe a integridade referencial modelada e acrescenta rede, deploy e consistência distribuída sem benefício para o MVP |

## 3. Decisão

**Monólito organizado por funcionalidade, em camadas, com isolamento seletivo das regras de domínio.**

Condições aprovadas:

1. O **motor de avaliação** deve ser independente de Spring Boot e de JPA.
2. As regras de **publicação e versionamento** devem ser isoladas **quando estiverem suficientemente definidas**, sem antecipar pendências de requisitos ou de modelagem (P16 a P19).
3. **E-mail** e **relógio** podem ter interfaces, para desacoplar e facilitar os testes.
4. Não criar abstrações, interfaces ou mapeadores **sem benefício concreto**.
5. Não alterar os modelos de dados (MM-MOD-006, MM-MOD-007, MM-MOD-008) **sem apresentar análise de impacto e aguardar a aprovação do Igor**.

## 4. Consequências

**Positivas**
- A avaliação pode ser testada com objetos em memória, sem banco e sem Spring (RNF-11), e o mesmo motor serve ao envio real e ao teste do administrador (RQ-34).
- As áreas de negócio ficam coesas, e cada pendência resolvida afeta um único módulo.
- O CRUD segue o estilo idiomático do Spring, sem código de cerimônia.

**Negativas e cuidados**
- As fronteiras entre módulos dependem de convenção. Uma verificação automática pode ser avaliada na estratégia de testes (AD-22).
- Como as entidades JPA podem conter comportamento, elas **não** devem acessar repositórios nem serviços.
- Quem carrega os dados para o motor de avaliação e grava o resultado é o serviço de aplicação que orquestra o envio. O motor só recebe dados já carregados.

**Observação:** os DTOs de entrada e saída são obrigatórios em qualquer estilo, pois garantem que a solução e os critérios não sejam expostos (RQ-27, RNF-04). Eles **não** fazem parte do isolamento seletivo desta decisão.

**Gatilhos para revisar esta decisão:** surgir um segundo meio de entrada (por exemplo, uma CLI de administração), uma troca real da tecnologia de persistência, ou um crescimento significativo das regras de avaliação.

## 5. Decisões e documentos afetados

- **Decisões que dependem desta:** AD-03 (organização do backend), AD-05 a AD-08 (persistência), AD-15 a AD-17 (envio e avaliação), AD-22 (testes).
- **Documentos anteriores alterados:** nenhum.

## 6. Rastreabilidade

RNF-10, RNF-11, RQ-17, RQ-18, RQ-29 a RQ-34, RC-12, RC-14 (MM-MOD-005), MM-MOD-005 §processo de avaliação, MM-MOD-008.

## 7. Histórico

| Data | Alteração |
|---|---|
| 24/11/2026 | Alternativas analisadas; decisão aprovada pelo Igor com as condições 1 a 5. |
