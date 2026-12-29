package io.github.igorluna06.mergementor.catalog.api;

import io.github.igorluna06.mergementor.TestcontainersConfiguration;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.not;
import static org.hamcrest.Matchers.startsWith;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@Import(TestcontainersConfiguration.class)
class CatalogControllerTests {

    private static final String SEEDED_CHALLENGE_ID = "d5d26a75-c967-4cfd-9ac2-ca81f0dd5cf0";

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private JdbcTemplate jdbcTemplate;

    @Test
    void shouldListSeededChallengeWithCatalogFields() throws Exception {
        mockMvc.perform(get("/api/challenges"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].id").value(hasItem(SEEDED_CHALLENGE_ID)))
                .andExpect(jsonPath("$[?(@.id == '%s')].title", SEEDED_CHALLENGE_ID).value("Desconto progressivo no checkout"))
                .andExpect(jsonPath("$[?(@.id == '%s')].description", SEEDED_CHALLENGE_ID).value(hasItem(startsWith("A nova regra"))))
                .andExpect(jsonPath("$[?(@.id == '%s')].difficulty", SEEDED_CHALLENGE_ID).value("BEGINNER"))
                .andExpect(jsonPath("$[?(@.id == '%s')].category", SEEDED_CHALLENGE_ID).value("LOGIC_AND_CONDITIONS"));
    }

    @Test
    void shouldNotExposeAnswerKeyInCatalog() throws Exception {
        mockMvc.perform(get("/api/challenges"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].referenceSolution").doesNotExist())
                .andExpect(jsonPath("$[*].solutionExplanation").doesNotExist())
                .andExpect(jsonPath("$[*].sourceCode").doesNotExist());
    }

    @Test
    @Transactional
    void shouldListOnlyCurrentVersionsOfPublishedChallenges() throws Exception {
        UUID unpublishedChallenge = insertChallenge("UNPUBLISHED");
        insertVersion(unpublishedChallenge, 1, "CURRENT");

        UUID publishedWithoutCurrentVersion = insertChallenge("PUBLISHED");
        insertVersion(publishedWithoutCurrentVersion, 1, "DRAFT");

        mockMvc.perform(get("/api/challenges"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].id").value(hasItem(SEEDED_CHALLENGE_ID)))
                .andExpect(jsonPath("$[*].id").value(not(hasItem(unpublishedChallenge.toString()))))
                .andExpect(jsonPath("$[*].id").value(not(hasItem(publishedWithoutCurrentVersion.toString()))));
    }

    @Test
    void shouldReturnDetailsOfPublishedChallenge() throws Exception {
        mockMvc.perform(get("/api/challenges/{challengeId}", SEEDED_CHALLENGE_ID))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(SEEDED_CHALLENGE_ID))
                .andExpect(jsonPath("$.title").value("Desconto progressivo no checkout"))
                .andExpect(jsonPath("$.description").isNotEmpty())
                .andExpect(jsonPath("$.difficulty").value("BEGINNER"))
                .andExpect(jsonPath("$.category").value("LOGIC_AND_CONDITIONS"))
                .andExpect(jsonPath("$.context").isNotEmpty())
                .andExpect(jsonPath("$.problemStatement").isNotEmpty())
                .andExpect(jsonPath("$.sourceCode").value(startsWith("package com.lojaexpress.checkout;")))
                .andExpect(jsonPath("$.changes").value(startsWith("--- a/")));
    }

    @Test
    void shouldReturnBadRequestWhenIdIsInvalid() throws Exception {
        mockMvc.perform(get("/api/challenges/{challengeId}", "invalid-id"))
                .andExpect(status().isBadRequest());
    }

    @Test
    void shouldReturnNotFoundWhenChallengeDoesNotExist() throws Exception {
        mockMvc.perform(get("/api/challenges/{challengeId}", UUID.randomUUID()))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.detail").value("Desafio não encontrado."));
    }

    @Test
    void shouldNotExposeAnswerKeyInDetails() throws Exception {
        mockMvc.perform(get("/api/challenges/{challengeId}", SEEDED_CHALLENGE_ID))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.referenceSolution").doesNotExist())
                .andExpect(jsonPath("$.solutionExplanation").doesNotExist());
    }

    @Test
    @Transactional
    void shouldReturnNotFoundWhenChallengeIsNotPublished() throws Exception {
        UUID unpublishedChallenge = insertChallenge("UNPUBLISHED");
        insertVersion(unpublishedChallenge, 1, "CURRENT");

        UUID archivedChallenge = insertChallenge("ARCHIVED");
        insertVersion(archivedChallenge, 1, "CURRENT");

        mockMvc.perform(get("/api/challenges/{challengeId}", unpublishedChallenge))
                .andExpect(status().isNotFound());

        mockMvc.perform(get("/api/challenges/{challengeId}", archivedChallenge))
                .andExpect(status().isNotFound());
    }

    private UUID insertChallenge(String status) {
        UUID id = UUID.randomUUID();
        jdbcTemplate.update("INSERT INTO challenge (id, status) VALUES (?, ?)", id, status);
        return id;
    }

    private void insertVersion(UUID challengeId, int versionNumber, String status) {
        jdbcTemplate.update("""
                INSERT INTO challenge_version (id, challenge_id, version_number, status, title)
                VALUES (?, ?, ?, ?, ?)
                """, UUID.randomUUID(), challengeId, versionNumber, status, "Test challenge " + status);
    }
}