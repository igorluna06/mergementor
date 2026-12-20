# Registro de decisões arquiteturais (ADRs) — MergeMentor

Cada decisão arquitetural aprovada é registrada em um arquivo próprio nesta pasta, com contexto, alternativas, decisão e consequências. O documento de arquitetura (MM-MOD-009) mantém o índice completo, inclusive das decisões ainda não tomadas.

**Regras**
- Uma ADR só é criada quando a decisão for **aprovada pelo Igor**. Decisões em análise ficam apenas no MM-MOD-009.
- Uma ADR aprovada não é editada para mudar a decisão. Se a decisão mudar, cria-se uma nova ADR que a **substitui**, e o status da antiga passa a "Substituída por ADR-xxx".
- Nome do arquivo: `ADR-NNN_Titulo_Curto.md`.

## Índice

| ADR | Decisão (MM-MOD-009) | Título | Status | Data |
|---|---|---|---|---|
| [ADR-001](ADR-001_Estilo_Arquitetural.md) | AD-01 | Estilo arquitetural: monólito por funcionalidade, em camadas, com isolamento seletivo das regras de domínio | Aprovada | 24/11/2026 |
| [ADR-002](ADR-002_Mesma_Origem_Frontend_Backend.md) | AD-02 | Frontend e backend na mesma origem; monorepo; `/api/` reservado; A ou C adiada para a fase 8 | Aprovada | 24/11/2026 |
| [ADR-003](ADR-003_Organizacao_Interna_Backend.md) | AD-03 | Organização interna do backend: 5 módulos + `shared`, subpacotes por responsabilidade, comunicação por API pública e referência por ID | Aprovada | 24/11/2026 |
| [ADR-004](ADR-004_Versoes_Plataforma.md) | AD-04 | Java 25 LTS (Temurin), Spring Boot 4.2.x, PostgreSQL 18.x, Maven e política de atualização | Aprovada | 24/11/2026 |
| [ADR-006](ADR-006_Evolucao_do_Esquema_Flyway.md) | AD-06 | Esquema criado e evoluído pelo Flyway; V1 = DDL do MM-MOD-008; migração aplicada nunca é editada; `ddl-auto: validate`; seed dos desafios por migração | Aprovada | 20/12/2026 |
