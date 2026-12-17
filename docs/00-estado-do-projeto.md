# MergeMentor — Estado do Projeto

**Finalidade:** resumo operacional para orientar o coordenador e os especialistas. **Não substitui os documentos oficiais**: em caso de divergência, prevalecem os documentos em `docs/` e `decisions/`.
**Regra de atualização:** atualizado somente com aprovação explícita do Igor. Agentes podem propor alterações, nunca aplicá-las sozinhos.
**Última atualização:** 13/11/2026

---

## 1. Fase atual

**3. Modelagem — em andamento.**

| Fase | Situação |
|---|---|
| 1. Concepção | Realizada (Visão do Produto v0.1) |
| 2. Engenharia de requisitos | Concluída — baseline MM-REQ-001 v1.0 |
| 3. Modelagem | **Em andamento** |
| 4. Arquitetura e projeto técnico | Não iniciada |
| 5. Planejamento | Não iniciada |
| 6. Implementação | Não iniciada |
| 7. Testes e qualidade | Não iniciada |
| 8. Entrega e manutenção | Não iniciada |

## 2. Artefatos e status

| Fase | ID | Artefato | Versão | Arquivo(s) | Status |
|---|---|---|---|---|---|
| Concepção | — | Ideia inicial / visão | — | `ideia.txt` | Material de origem |
| Concepção | — | Visão do Produto | 0.1 | `docs/01-concepcao/MergeMentor_Visao_do_Produto_v0.1.docx` | Realizado; aprovação formal não registrada neste resumo |
| Requisitos | — | Levantamento Inicial de Requisitos | 0.1–0.3 | `docs/02-requisitos/MergeMentor_Levantamento_Inicial_de_Requisitos_v0.*.docx` | Histórico de elicitação, consolidado no MM-REQ-001 |
| Requisitos | MM-REQ-001 | Especificação de Requisitos do MVP | 1.0 | `docs/02-requisitos/MergeMentor_Especificacao_de_Requisitos_v1.0.md` (+ `.docx`) | **Baseline** (20/10/2026) |
| Modelagem | MM-MOD-001 | Diagrama de Contexto | 1.0 | `docs/03-modelagem/Diagrama-contexto/MM-MOD-001_Diagrama_de_Contexto_v1.0.drawio` (+ `.pdf`) | **Aprovado** |
| Modelagem | MM-MOD-002 | Diagrama de Casos de Uso | 1.0 | `docs/03-modelagem/diagrama-casos-de-uso/MM-MOD-002_Diagrama_de_Casos_de_Uso_v1.0.drawio` (+ `.pdf`; prévia `MM-MOD-002_previa_v0.1.png`) | Ver detalhamento abaixo |

**Detalhamento do MM-MOD-002 v1.0:**
- Identificação dos casos de uso: **aprovada**.
- Organização visual da prévia: **aprovada**.
- Arquivos finais (`.drawio` e `.pdf`): **gerados; aguardando conferência** antes da aprovação definitiva.

## 3. Baselines e decisões aprovadas relevantes

- **MM-REQ-001 v1.0** é a referência para modelagem, planejamento e implementação do MVP. Alterações exigem registro e análise de impacto (seção 11 do documento).
- **Escopo do MVP**: conforme MM-REQ-001, seção 3 (incluído e fora do escopo). Desafios inicialmente em Java; sem IA obrigatória, sem execução de código arbitrário, sem integração com GitHub, sem múltiplas linguagens.
- **Parâmetros técnicos adiados para a arquitetura**: MM-REQ-001, seção 10. Não são lacunas de requisitos.
- **MM-MOD-001 v1.0** aprovado.
- **MM-MOD-002**: identificação dos casos de uso e organização visual aprovadas. O diagrama registra que não utiliza `«include»`, `«extend»` nem generalização; essa escolha integra os arquivos finais, ainda em conferência.

**Premissas (não são decisões aprovadas):** tecnologias previstas — Java, Spring Boot, Spring Data JPA, Maven, PostgreSQL, React + TypeScript, JUnit, Mockito, Docker.

## 4. Pendências abertas

| # | Pendência | Origem | Observação |
|---|---|---|---|
| P1 | Conferir os arquivos finais do MM-MOD-002 e registrar a aprovação definitiva | Decisão do Igor (13/11/2026) | — |
| P2 | Descrições dos casos de uso | Referenciadas pelo MM-MOD-002 ("ver documento"); MM-REQ-001 §14 | Próximo artefato da modelagem. Nenhum documento equivalente localizado na pasta do projeto. **Não iniciado.** |
| P3 | Política detalhada de retenção/exclusão de dados (RQ-40) | MM-REQ-001 §10 e §12 | Deve ser concluída antes de implementar RQ-40 |
| P4 | Parâmetros técnicos da seção 10 do MM-REQ-001 | MM-REQ-001 §10 | Tratar na fase de arquitetura |

## 5. Próxima atividade

- **Prevista:** conferência dos arquivos finais do MM-MOD-002 (P1).
- **Em seguida (prevista, ainda não autorizada):** descrições dos casos de uso (P2).
- Sequência sugerida pelo MM-REQ-001 §14 para o restante da modelagem: modelo de domínio/conceitual e, depois, modelo entidade-relacionamento.

## 6. Observações operacionais

- A Visão do Produto existe apenas em `.docx`; agentes podem não lê-la com fidelidade. Como apoio, usar a seção 2 do MM-REQ-001 e `ideia.txt`.
- A pasta do projeto não é um repositório Git.

## 7. Histórico deste resumo

| Data | Alteração | Aprovação |
|---|---|---|
| 13/11/2026 | Criação, com base nos documentos existentes e nas decisões do Igor sobre MM-MOD-001 e MM-MOD-002 | Igor |
