
-- V1 — Esquema inicial do MergeMentor (migração Flyway)

CREATE TABLE account (
                         id              UUID          NOT NULL,
                         email           VARCHAR(254)  NOT NULL,
                         password_hash   VARCHAR(255)  NOT NULL,
                         account_type    VARCHAR(20)   NOT NULL,
                         display_name    VARCHAR(50),

                         CONSTRAINT pk_account PRIMARY KEY (id),
    -- UQ-1: e-mail único. Unicidade ainda é inferência (P14).
    -- Comparação sensível a maiúsculas/minúsculas (ver MM-MOD-008 §11, LF-03).
                         CONSTRAINT uq_account_email UNIQUE (email),
    -- UQ-2: chave candidata técnica, destino das FKs compostas (DLR-02).
                         CONSTRAINT uq_account_id_account_type UNIQUE (id, account_type),
    -- RI-02 / DLR-01: domínio do tipo de conta.
                         CONSTRAINT ck_account_account_type
                             CHECK (account_type IN ('LEARNER', 'ADMINISTRATOR')),
    -- DLR-02 (condicional): obrigatório para LEARNER, nulo para ADMINISTRATOR.
    -- Pode conflitar com a anonimização (P2).
                         CONSTRAINT ck_account_display_name_by_type
                             CHECK (
                                 (account_type = 'LEARNER'       AND display_name IS NOT NULL)
                                     OR (account_type = 'ADMINISTRATOR' AND display_name IS NULL)
                                 )
);

-- -----------------------------------------------------------------------------
-- T02 password_recovery_request  (lógico: solicitacao_recuperacao_senha)
-- Origem: E04, R02. Vale para os dois tipos de conta (D28).
-- Uso único (RI-15): aplicação. Validade/convivência: P15, P22. Retenção: P24.
-- -----------------------------------------------------------------------------
CREATE TABLE password_recovery_request (
                                           id              UUID          NOT NULL,
                                           account_id      UUID          NOT NULL,
                                           requested_at    TIMESTAMPTZ   NOT NULL,
                                           used_at         TIMESTAMPTZ,

                                           CONSTRAINT pk_password_recovery_request PRIMARY KEY (id),
    -- R02. Ação de exclusão pendente (P2/P24): NO ACTION provisório.
                                           CONSTRAINT fk_password_recovery_request_account
                                               FOREIGN KEY (account_id)
                                                   REFERENCES account (id)
                                                   ON DELETE NO ACTION
                                                   ON UPDATE NO ACTION
);

-- -----------------------------------------------------------------------------
-- T03 account_deletion_request  (lógico: solicitacao_exclusao_conta)
-- Origem: E05, R03. Só aprendiz solicita (A4). Situação/unicidade: P2/P24.
-- -----------------------------------------------------------------------------
CREATE TABLE account_deletion_request (
                                          id              UUID          NOT NULL,
                                          learner_id      UUID          NOT NULL,
                                          account_type    VARCHAR(20)   NOT NULL,
                                          requested_at    TIMESTAMPTZ   NOT NULL,

                                          CONSTRAINT pk_account_deletion_request PRIMARY KEY (id),
    -- DLR-02: domínio fixo. A FK composta, sozinha, NÃO garante este valor.
                                          CONSTRAINT ck_account_deletion_request_account_type_learner
                                              CHECK (account_type = 'LEARNER'),
    -- R03: FK composta para a UQ-2 de account. Ação de exclusão pendente
    -- (P2/P24): NO ACTION provisório.
                                          CONSTRAINT fk_account_deletion_request_account
                                              FOREIGN KEY (learner_id, account_type)
                                                  REFERENCES account (id, account_type)
                                                  ON DELETE NO ACTION
                                                  ON UPDATE NO ACTION
);

-- -----------------------------------------------------------------------------
-- T04 challenge  (lógico: desafio)
-- Origem: E06. Identidade estável entre versões (RQ-36). Sem exclusão
-- permanente (RQ-26, RI-13). Coerência com versões (RI-04, RI-06): aplicação.
-- -----------------------------------------------------------------------------
CREATE TABLE challenge (
                           id              UUID          NOT NULL,
                           status          VARCHAR(20)   NOT NULL,

                           CONSTRAINT pk_challenge PRIMARY KEY (id),
    -- RI-14: NAO_PUBLICADO, PUBLICADO, ARQUIVADO.
                           CONSTRAINT ck_challenge_status
                               CHECK (status IN ('UNPUBLISHED', 'PUBLISHED', 'ARCHIVED'))
);

-- -----------------------------------------------------------------------------
-- T05 challenge_version  (lógico: versao_desafio)
-- Origem: E07 (entidade fraca), R05. id próprio + UNIQUE (DLR-03).
-- Colunas opcionais no rascunho; completude para publicar (RI-05): aplicação.
-- -----------------------------------------------------------------------------
CREATE TABLE challenge_version (
                                   id                    UUID           NOT NULL,
                                   challenge_id          UUID           NOT NULL,
                                   version_number        INTEGER        NOT NULL,
                                   status                VARCHAR(20)    NOT NULL,
                                   title                 VARCHAR(150),
                                   description           VARCHAR(500),
                                   difficulty            VARCHAR(20),
                                   category              VARCHAR(40),
                                   context               TEXT,
                                   problem_statement     TEXT,
                                   source_code           TEXT,
                                   changes               TEXT,
                                   reference_solution    TEXT,
                                   solution_explanation  TEXT,

                                   CONSTRAINT pk_challenge_version PRIMARY KEY (id),
    -- DLR-03 / RI-03: identificação da entidade fraca como chave candidata.
                                   CONSTRAINT uq_challenge_version_challenge_id_version_number
                                       UNIQUE (challenge_id, version_number),
    -- RI-14: RASCUNHO, ATUAL, SUBSTITUIDA.
                                   CONSTRAINT ck_challenge_version_status
                                       CHECK (status IN ('DRAFT', 'CURRENT', 'SUPERSEDED')),
    -- RQ-06 / RI-14: INICIANTE, INTERMEDIARIO, AVANCADO (nulo no rascunho).
                                   CONSTRAINT ck_challenge_version_difficulty
                                       CHECK (difficulty IN ('BEGINNER', 'INTERMEDIATE', 'ADVANCED')),
    -- RQ-07 / RI-14: 5 categorias (nulo no rascunho).
                                   CONSTRAINT ck_challenge_version_category
                                       CHECK (category IN (
                                                           'LOGIC_AND_CONDITIONS',
                                                           'DATA_VALIDATION',
                                                           'ERROR_AND_EXCEPTION_HANDLING',
                                                           'OBJECT_ORIENTATION',
                                                           'COLLECTIONS_AND_DATA_MANIPULATION'
                                           )),
    -- R05 / DLR-08: preservação histórica.
                                   CONSTRAINT fk_challenge_version_challenge
                                       FOREIGN KEY (challenge_id)
                                           REFERENCES challenge (id)
                                           ON DELETE RESTRICT
                                           ON UPDATE NO ACTION
);

-- RI-04: no máximo uma versão CURRENT por desafio (unicidade condicional).
-- Índice único parcial: avalia apenas linhas da própria tabela com
-- status = 'CURRENT'. Não é DEFERRABLE: ao publicar nova versão, a aplicação
-- deve marcar a anterior como SUPERSEDED antes de promover a nova (mesma
-- transação). Ver MM-MOD-008 §8.
CREATE UNIQUE INDEX ux_challenge_version_one_current_per_challenge
    ON challenge_version (challenge_id)
    WHERE status = 'CURRENT';

-- -----------------------------------------------------------------------------
-- T06 expected_issue  (lógico: problema_esperado)
-- Origem: E08, R07. Ordem de exibição: P23 pendente.
-- -----------------------------------------------------------------------------
CREATE TABLE expected_issue (
                                id                       UUID          NOT NULL,
                                challenge_version_id     UUID          NOT NULL,
                                reference_location       VARCHAR(255),
                                description              TEXT,
                                educational_explanation  TEXT,
                                expected_behavior        TEXT,

                                CONSTRAINT pk_expected_issue PRIMARY KEY (id),
    -- R07 / DLR-08.
                                CONSTRAINT fk_expected_issue_challenge_version
                                    FOREIGN KEY (challenge_version_id)
                                        REFERENCES challenge_version (id)
                                        ON DELETE RESTRICT
                                        ON UPDATE NO ACTION
);

-- -----------------------------------------------------------------------------
-- T07 evaluation_criterion  (lógico: criterio_avaliacao)
-- Origem: E09, R08. Mínimo por problema: P19. Estrutura interna da regra:
-- MM-REQ-001 §10 item 6. Não exposto antes do envio (RI-18): aplicação.
-- -----------------------------------------------------------------------------
CREATE TABLE evaluation_criterion (
                                      id                  UUID   NOT NULL,
                                      expected_issue_id   UUID   NOT NULL,
                                      rule_definition     TEXT   NOT NULL,

                                      CONSTRAINT pk_evaluation_criterion PRIMARY KEY (id),
    -- R08 / DLR-08.
                                      CONSTRAINT fk_evaluation_criterion_expected_issue
                                          FOREIGN KEY (expected_issue_id)
                                              REFERENCES expected_issue (id)
                                              ON DELETE RESTRICT
                                              ON UPDATE NO ACTION
);

-- -----------------------------------------------------------------------------
-- T08 attempt  (lógico: tentativa)
-- Origem: E10, R04, R06. Imutável após o envio (RI-09): aplicação.
-- Só versão CURRENT de desafio PUBLISHED (RI-07): aplicação.
-- -----------------------------------------------------------------------------
CREATE TABLE attempt (
                         id                     UUID          NOT NULL,
                         learner_id             UUID          NOT NULL,
                         account_type           VARCHAR(20)   NOT NULL,
                         challenge_version_id   UUID          NOT NULL,
                         submitted_at           TIMESTAMPTZ   NOT NULL,

                         CONSTRAINT pk_attempt PRIMARY KEY (id),
    -- DLR-02: domínio fixo. A FK composta, sozinha, NÃO garante este valor.
                         CONSTRAINT ck_attempt_account_type_learner
                             CHECK (account_type = 'LEARNER'),
    -- R04: FK composta para a UQ-2 de account. Ação de exclusão pendente
    -- (P2/P24): NO ACTION provisório.
                         CONSTRAINT fk_attempt_account
                             FOREIGN KEY (learner_id, account_type)
                                 REFERENCES account (id, account_type)
                                 ON DELETE NO ACTION
                                 ON UPDATE NO ACTION,
    -- R06 / DLR-08.
                         CONSTRAINT fk_attempt_challenge_version
                             FOREIGN KEY (challenge_version_id)
                                 REFERENCES challenge_version (id)
                                 ON DELETE RESTRICT
                                 ON UPDATE NO ACTION
);

-- -----------------------------------------------------------------------------
-- T09 observation  (lógico: observacao)
-- Origem: E11, R09. Duplicatas preservadas (RQ-33): sem UNIQUE de conteúdo.
-- -----------------------------------------------------------------------------
CREATE TABLE observation (
                             id              UUID   NOT NULL,
                             attempt_id      UUID   NOT NULL,
                             location        VARCHAR(255) NOT NULL,
                             description     TEXT   NOT NULL,
                             justification   TEXT   NOT NULL,

                             CONSTRAINT pk_observation PRIMARY KEY (id),
    -- R09 / DLR-08.
                             CONSTRAINT fk_observation_attempt
                                 FOREIGN KEY (attempt_id)
                                     REFERENCES attempt (id)
                                     ON DELETE RESTRICT
                                     ON UPDATE NO ACTION
);

-- -----------------------------------------------------------------------------
-- T10 feedback  (lógico: feedback)
-- Origem: E12, R10. Ausência de linha = avaliação pendente (RQ-47).
-- -----------------------------------------------------------------------------
CREATE TABLE feedback (
                          id              UUID          NOT NULL,
                          attempt_id      UUID          NOT NULL,
                          completed_at    TIMESTAMPTZ   NOT NULL,

                          CONSTRAINT pk_feedback PRIMARY KEY (id),
    -- DLR-05 / RN-12 / RI-10: no máximo um feedback por tentativa.
                          CONSTRAINT uq_feedback_attempt_id UNIQUE (attempt_id),
    -- R10 / DLR-08.
                          CONSTRAINT fk_feedback_attempt
                              FOREIGN KEY (attempt_id)
                                  REFERENCES attempt (id)
                                  ON DELETE RESTRICT
                                  ON UPDATE NO ACTION
);

-- -----------------------------------------------------------------------------
-- T11 issue_result  (lógico: resultado_problema)
-- Origem: E13 (associativa), R11. PK composta garante RQ-29 (DLR-04).
-- RI-11 (resultados exatamente dos problemas da versão): aplicação.
-- -----------------------------------------------------------------------------
CREATE TABLE issue_result (
                              feedback_id         UUID      NOT NULL,
                              expected_issue_id   UUID      NOT NULL,
                              recognized          BOOLEAN   NOT NULL,   -- lógico: SIM -> TRUE, NAO -> FALSE

                              CONSTRAINT pk_issue_result PRIMARY KEY (feedback_id, expected_issue_id),
    -- R11 (lado feedback) / DLR-08.
                              CONSTRAINT fk_issue_result_feedback
                                  FOREIGN KEY (feedback_id)
                                      REFERENCES feedback (id)
                                      ON DELETE RESTRICT
                                      ON UPDATE NO ACTION,
    -- R11 (lado problema) / DLR-08.
                              CONSTRAINT fk_issue_result_expected_issue
                                  FOREIGN KEY (expected_issue_id)
                                      REFERENCES expected_issue (id)
                                      ON DELETE RESTRICT
                                      ON UPDATE NO ACTION
);

-- -----------------------------------------------------------------------------
-- T12 justification  (lógico: fundamentacao)
-- Origem: R12 (N:N). RI-12 (mesma tentativa, só resultado reconhecido):
-- aplicação. P20: possível UNIQUE (observation_id) — NÃO aplicada.
-- -----------------------------------------------------------------------------
CREATE TABLE justification (
                               feedback_id         UUID   NOT NULL,
                               expected_issue_id   UUID   NOT NULL,
                               observation_id      UUID   NOT NULL,

                               CONSTRAINT pk_justification
                                   PRIMARY KEY (feedback_id, expected_issue_id, observation_id),
    -- R12: FK composta para a PK inteira de issue_result / DLR-08.
                               CONSTRAINT fk_justification_issue_result
                                   FOREIGN KEY (feedback_id, expected_issue_id)
                                       REFERENCES issue_result (feedback_id, expected_issue_id)
                                       ON DELETE RESTRICT
                                       ON UPDATE NO ACTION,
    -- R12 / DLR-08.
                               CONSTRAINT fk_justification_observation
                                   FOREIGN KEY (observation_id)
                                       REFERENCES observation (id)
                                       ON DELETE RESTRICT
                                       ON UPDATE NO ACTION
);

-- =============================================================================
-- ÍNDICES ADICIONAIS (justificativas no MM-MOD-008 §9)
-- PKs e UNIQUE já criam índices; o PostgreSQL NÃO cria índices para FKs.
-- =============================================================================

-- IX-01: histórico e status pessoal do aprendiz (RQ-05, RQ-15, RQ-50, RQ-51);
-- também atende a verificação da FK composta ao excluir/alterar account.
CREATE INDEX ix_attempt_learner_id_submitted_at
    ON attempt (learner_id, submitted_at DESC);

-- IX-02: tentativas por versão (RI-08 "após a primeira tentativa", P17) e
-- verificação da FK RESTRICT ao tentar excluir challenge_version.
CREATE INDEX ix_attempt_challenge_version_id
    ON attempt (challenge_version_id);

-- IX-03: problemas esperados de uma versão (avaliação, feedback, publicação).
CREATE INDEX ix_expected_issue_challenge_version_id
    ON expected_issue (challenge_version_id);

-- IX-04: critérios de um problema (motor de avaliação).
CREATE INDEX ix_evaluation_criterion_expected_issue_id
    ON evaluation_criterion (expected_issue_id);

-- IX-05: observações de uma tentativa (avaliação e exibição do feedback).
CREATE INDEX ix_observation_attempt_id
    ON observation (attempt_id);

-- IX-06: solicitações de recuperação por conta e data (limite de abuso —
-- MM-REQ-001 §10; RQ-02) e verificação da FK para account.
CREATE INDEX ix_password_recovery_request_account_id_requested_at
    ON password_recovery_request (account_id, requested_at DESC);