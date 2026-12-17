# ADR-004 — Versões de Java, Spring Boot e PostgreSQL

| Campo | Valor |
|---|---|
| Identificador | ADR-004 (decisão AD-04 do MM-MOD-009) |
| Status | **Aprovada** |
| Data | 24/11/2026 |
| Decisor | Igor |
| Documento relacionado | `docs/04-arquitetura/MM-MOD-009_Arquitetura_do_Sistema.md` |
| Fase | 4. Arquitetura e projeto técnico |

## 1. Contexto

As tecnologias do projeto eram premissas sem versão definida (`CLAUDE.md`). O MM-MOD-008 foi validado em PostgreSQL 16 e registrou (§16.5) que a versão do projeto ainda não estava definida. O critério principal de escolha é o **tempo de suporte com correções de segurança** e a **compatibilidade entre as três peças**.

Situação consultada em fontes oficiais em 24/11/2026:

| Tecnologia | Versões avaliadas | Suporte |
|---|---|---|
| Java | 21 LTS, 25 LTS, 27 (não-LTS, atual) | 21 até set/2028; 25 até set/2030; 27 até mar/2027 (Oracle Java SE Support Roadmap). Próximo LTS: 29 (set/2027) |
| Spring Boot | 3.5.x, 4.0.x, 4.1.x, 4.2.x | Fim do suporte OSS: 3.5 em 30/06/2026; 4.0 em 31/12/2026; 4.1 em 31/07/2027; 4.2 em 31/12/2027 (api.spring.io). A 4.2.0 é GA e foi lançada em nov/2026 |
| PostgreSQL | 16, 17, 18, 19 | Cinco anos por versão principal: 16 até nov/2028; 17 até nov/2029; 18 até nov/2030; 19 (lançada em 19/11/2026) até nov/2031 (postgresql.org) |

## 2. Alternativas consideradas

| Tecnologia | Alternativa | Avaliação |
|---|---|---|
| Java | 21 LTS | Mais material de estudo, mas suporte mais curto. Builds da Oracle passaram à licença OTN em out/2026 (builds OpenJDK não são afetados) |
| | **25 LTS (escolhida)** | LTS mais recente; suporte até 2030; compatível com Spring Boot 4.2 e Hibernate 7.4 |
| | 27 | Não-LTS; suporte termina em mar/2027. Descartada |
| Spring Boot | 3.5.x / 4.0.x | Suporte OSS encerrado ou terminando em semanas. Descartadas |
| | 4.1.x | Mais madura; mantida como **alternativa condicionada** |
| | **4.2.x (escolhida)** | Linha mais recente; maior janela de suporte OSS |
| PostgreSQL | 16 | Versão da validação do MM-MOD-008, mas suporte mais curto |
| | 17 | Sem ganho claro sobre a 18 |
| | **18.x (escolhida)** | Madura (18.7) e suporte até nov/2030 |
| | 19 | Lançada há poucos dias; ferramentas e serviços tendem a demorar para acompanhar |

## 3. Decisão

1. **Java 25 LTS**, com a distribuição **Eclipse Temurin** (OpenJDK gratuita).
2. **Spring Boot 4.2.x** como linha-alvo. A linha **4.1.x** é usada **somente** se houver problema real de compatibilidade com uma dependência indispensável, e nesse caso a justificativa é registrada.
3. **PostgreSQL 18.x**, sempre na última versão menor disponível.
4. **Maven** como ferramenta de build.
5. **Política de atualização de versões:**
   - as versões principais (*major*/*minor*) de Java, Spring Boot e PostgreSQL ficam fixadas no projeto e só mudam por nova decisão registrada;
   - as versões de correção (*patch* do Spring Boot e das dependências gerenciadas por ele, *minor* do PostgreSQL, atualizações do Temurin 25) são atualizadas regularmente;
   - as mesmas versões de Java e de PostgreSQL são usadas em desenvolvimento, testes e produção (detalhes na AD-23);
   - as dependências que o Spring Boot já gerencia não têm versão sobrescrita sem justificativa.

## 4. Compatibilidade verificada

Versões gerenciadas pelo Spring Boot 4.2.0 (tabela oficial de dependências): Hibernate ORM 7.4.15, Flyway 12.11.0, driver PostgreSQL 42.7.14, Testcontainers 2.0.5, JUnit Jupiter 6.1.3, Mockito 5.24.0, Spring Security 7.2.0, Spring Session 4.2.0.

| Par | Resultado | Fonte |
|---|---|---|
| Java 25 ↔ Spring Boot 4.2 | Compatível (requer Java 17+, suporta até Java 27) | docs.spring.io — System Requirements 4.2 |
| Maven ↔ Spring Boot 4.2 | Compatível (Maven 3.6.3+) | docs.spring.io — System Requirements 4.2 |
| Hibernate 7.4 ↔ Java 25 | Compatível (Java 17, 21, 25 ou 26) | hibernate.org — ORM 7.4 |
| Hibernate 7.4 ↔ PostgreSQL 18 | Compatível; mínimo do dialeto é 14.0. A documentação não certifica explicitamente a versão 18 | docs.hibernate.org — Dialects 7.4 |
| Flyway ↔ PostgreSQL 18 | Versão 18 listada como verificada; exige o módulo `flyway-database-postgresql` | documentation.red-gate.com — PostgreSQL Database |
| Driver JDBC 42.7.14 ↔ PostgreSQL 18 | **Não confirmado** em fonte oficial; risco considerado baixo | — |
| Bibliotecas de terceiros ainda não escolhidas (por exemplo springdoc-openapi, Spring Modulith, ArchUnit) | **Não verificadas** — PT-03 | — |

## 5. Limitação explícita: DDL não validado no PostgreSQL 18

O DDL do MM-MOD-008 está validado **somente no PostgreSQL 16**. A revalidação no PostgreSQL 18 **não foi executada**: o repositório oficial de pacotes estava inacessível no ambiente de trabalho, e o uso de um binário não oficial foi bloqueado pelo controle de segurança. Isso **não** deve ser apresentado como validação concluída. A revalidação é a pendência técnica **PT-02**.

## 6. Consequências

**Positivas**
- Janela de suporte longa para Java (2030) e PostgreSQL (2030).
- Versões compatíveis entre si garantidas pela lista de dependências do Spring Boot.

**Negativas e cuidados**
- **Suporte OSS do Spring Boot 4.2 termina em 31/12/2027:** a continuidade do projeto exige uma atualização planejada até lá (risco registrado no MM-MOD-009).
- **Material de estudo:** boa parte dos tutoriais é de Spring Boot 3.x. Diferenças da linha 4 (Jakarta EE 11, Jackson 3, *starters* reorganizados) exigem adaptação de exemplos.
- **Bibliotecas de terceiros** podem demorar a acompanhar a 4.2 (PT-03).

## 7. Decisões e documentos afetados

- **Pendências técnicas criadas:** PT-02 (revalidar o DDL no PostgreSQL 18) e PT-03 (compatibilidade de bibliotecas de terceiros).
- **Decisões influenciadas:** AD-05 a AD-08 (persistência), AD-18 (documentação da API), AD-22 (testes), AD-23 (ambientes).
- **MM-MOD-008:** **não alterado**. A referência "validado em PostgreSQL 16" permanece correta; a situação no PostgreSQL 18 é registrada no MM-MOD-009.

## 8. Fontes

- Oracle Java SE Support Roadmap — https://oracle.com/java/technologies/java-se-support-roadmap.html
- Spring Boot 4.2 — System Requirements — https://docs.spring.io/spring-boot/4.2/system-requirements.html
- Spring Boot 4.2 — Dependency Versions — https://docs.spring.io/spring-boot/4.2/appendix/dependency-versions/coordinates.html
- Spring Boot generations (suporte) — https://api.spring.io/projects/spring-boot/generations
- PostgreSQL Versioning Policy — https://www.postgresql.org/support/versioning
- Hibernate ORM 7.4 — https://hibernate.org/orm/releases/7.4/ e https://docs.hibernate.org/orm/7.4/dialect/
- Flyway — PostgreSQL Database — https://documentation.red-gate.com/fd/postgresql-database-277579325.html

## 9. Histórico

| Data | Alteração |
|---|---|
| 24/11/2026 | Versões consultadas em fontes oficiais; compatibilidade analisada; revalidação no PostgreSQL 18 não executada (PT-02); decisão aprovada pelo Igor. |
