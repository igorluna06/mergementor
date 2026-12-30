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

import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.greaterThanOrEqualTo;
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
    private static final String CSV_CHALLENGE_ID = "c00a58c1-b8dc-427a-8d14-5ce3f4f1510e";

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private JdbcTemplate jdbcTemplate;

    @Test
    void shouldListSeededChallengeWithCatalogFields() throws Exception {
        mockMvc.perform(get("/api/challenges"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items[*].id").value(hasItem(SEEDED_CHALLENGE_ID)))
                .andExpect(jsonPath("$.items[?(@.id == '%s')].title", SEEDED_CHALLENGE_ID).value("Desconto progressivo no checkout"))
                .andExpect(jsonPath("$.items[?(@.id == '%s')].description", SEEDED_CHALLENGE_ID).value(hasItem(startsWith("A nova regra"))))
                .andExpect(jsonPath("$.items[?(@.id == '%s')].difficulty", SEEDED_CHALLENGE_ID).value("BEGINNER"))
                .andExpect(jsonPath("$.items[?(@.id == '%s')].category", SEEDED_CHALLENGE_ID).value("LOGIC_AND_CONDITIONS"));
    }

    @Test
    void shouldNotExposeAnswerKeyInCatalog() throws Exception {
        mockMvc.perform(get("/api/challenges"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items[*].referenceSolution").doesNotExist())
                .andExpect(jsonPath("$.items[*].solutionExplanation").doesNotExist())
                .andExpect(jsonPath("$.items[*].sourceCode").doesNotExist());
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
                .andExpect(jsonPath("$.items[*].id").value(hasItem(SEEDED_CHALLENGE_ID)))
                .andExpect(jsonPath("$.items[*].id").value(not(hasItem(unpublishedChallenge.toString()))))
                .andExpect(jsonPath("$.items[*].id").value(not(hasItem(publishedWithoutCurrentVersion.toString()))));
    }

    @Test
    void shouldFilterCatalogByDifficulty() throws Exception {
        mockMvc.perform(get("/api/challenges").param("difficulty", "BEGINNER"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items[*].id").value(hasItem(SEEDED_CHALLENGE_ID)))
                .andExpect(jsonPath("$.items[*].id").value(not(hasItem(CSV_CHALLENGE_ID))));
    }

    @Test
    void shouldFilterCatalogByCategory() throws Exception {
        mockMvc.perform(get("/api/challenges").param("category", "ERROR_AND_EXCEPTION_HANDLING"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items[*].id").value(hasItem(CSV_CHALLENGE_ID)))
                .andExpect(jsonPath("$.items[*].id").value(not(hasItem(SEEDED_CHALLENGE_ID))));
    }

    @Test
    void shouldSearchCatalogIgnoringCase() throws Exception {
        mockMvc.perform(get("/api/challenges").param("search", "csv"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items[*].id").value(hasItem(CSV_CHALLENGE_ID)))
                .andExpect(jsonPath("$.items[*].id").value(not(hasItem(SEEDED_CHALLENGE_ID))));
    }

    @Test
    void shouldCombineFilters() throws Exception {
        mockMvc.perform(get("/api/challenges")
                        .param("difficulty", "BEGINNER")
                        .param("category", "ERROR_AND_EXCEPTION_HANDLING"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items[*].id").value(not(hasItem(SEEDED_CHALLENGE_ID))))
                .andExpect(jsonPath("$.items[*].id").value(not(hasItem(CSV_CHALLENGE_ID))));
    }

    @Test
    void shouldReturnRequestedPage() throws Exception {
        mockMvc.perform(get("/api/challenges").param("page", "1").param("size", "1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items.length()").value(1))
                .andExpect(jsonPath("$.page").value(1))
                .andExpect(jsonPath("$.size").value(1))
                .andExpect(jsonPath("$.totalItems").value(greaterThanOrEqualTo(2)));
    }

    @Test
    void shouldReturnEmptyPageWhenNothingMatches() throws Exception {
        mockMvc.perform(get("/api/challenges").param("search", "xyzabc"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items").isEmpty())
                .andExpect(jsonPath("$.totalItems").value(0));
    }

    @Test
    @Transactional
    void shouldNotFindUnpublishedChallengeByDescription() throws Exception {
        UUID unpublishedChallenge = insertChallenge("UNPUBLISHED");
        insertVersion(unpublishedChallenge, 1, "CURRENT");
        jdbcTemplate.update("UPDATE challenge_version SET description = ? WHERE challenge_id = ?",
                "Hidden xyzabc description", unpublishedChallenge);

        mockMvc.perform(get("/api/challenges").param("search", "xyzabc"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items").isEmpty());
    }

    @Test
    void shouldRejectPageSizeAboveLimit() throws Exception {
        mockMvc.perform(get("/api/challenges").param("size", "51"))
                .andExpect(status().isBadRequest());
    }

    @Test
    void shouldRejectUnknownDifficulty() throws Exception {
        mockMvc.perform(get("/api/challenges").param("difficulty", "IMPOSSIBLE"))
                .andExpect(status().isBadRequest());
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
    void shouldPreserveSourceCodeIndentation() throws Exception {
        mockMvc.perform(get("/api/challenges/{challengeId}", CSV_CHALLENGE_ID))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.sourceCode").value(containsString("\n    public List<StockItem> read")));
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