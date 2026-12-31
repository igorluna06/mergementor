package io.github.igorluna06.mergementor.account.api;

import io.github.igorluna06.mergementor.TestcontainersConfiguration;
import io.github.igorluna06.mergementor.account.domain.Account;
import io.github.igorluna06.mergementor.account.domain.AccountType;
import io.github.igorluna06.mergementor.account.infrastructure.persistence.AccountRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.transaction.annotation.Transactional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@Import(TestcontainersConfiguration.class)
@Transactional
class AccountControllerTests {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private AccountRepository accountRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Test
    void shouldRegisterLearner() throws Exception {
        register("Ana", "Ana@Example.com", "senha-de-teste")
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").exists())
                .andExpect(jsonPath("$.displayName").value("Ana"))
                .andExpect(jsonPath("$.email").value("ana@example.com"))
                .andExpect(jsonPath("$.password").doesNotExist())
                .andExpect(jsonPath("$.passwordHash").doesNotExist());

        Account saved = accountRepository.findByEmail("ana@example.com").orElseThrow();

        assertThat(saved.getType()).isEqualTo(AccountType.LEARNER);
        assertThat(saved.getPasswordHash()).isNotEqualTo("senha-de-teste");
        assertThat(passwordEncoder.matches("senha-de-teste", saved.getPasswordHash())).isTrue();
    }

    @Test
    void shouldRejectDuplicateEmailIgnoringCase() throws Exception {
        register("Ana", "ana@example.com", "senha-de-teste")
                .andExpect(status().isCreated());

        register("Outra Ana", "ANA@example.com", "outra-senha")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.detail").value("Este e-mail já está cadastrado."));
    }

    @Test
    void shouldRejectShortPassword() throws Exception {
        register("Ana", "ana@example.com", "1234567")
                .andExpect(status().isBadRequest());

        assertThat(accountRepository.existsByEmail("ana@example.com")).isFalse();
    }

    @Test
    void shouldRejectPasswordLongerThan72Bytes() throws Exception {
        String passwordWith74Bytes = "ç".repeat(37);

        register("Ana", "ana@example.com", passwordWith74Bytes)
                .andExpect(status().isBadRequest());

        assertThat(accountRepository.existsByEmail("ana@example.com")).isFalse();
    }

    @Test
    void shouldRejectInvalidEmail() throws Exception {
        register("Ana", "ana", "senha-de-teste")
                .andExpect(status().isBadRequest());

        assertThat(accountRepository.existsByEmail("ana")).isFalse();
    }

    private ResultActions register(String displayName, String email, String password) throws Exception {
        String body = """
                {
                  "displayName": "%s",
                  "email": "%s",
                  "password": "%s"
                }
                """.formatted(displayName, email, password);

        return mockMvc.perform(post("/api/accounts")
                .contentType(MediaType.APPLICATION_JSON)
                .content(body));
    }
}