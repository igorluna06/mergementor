package io.github.igorluna06.mergementor.account.infrastructure.persistence;

import io.github.igorluna06.mergementor.TestcontainersConfiguration;
import io.github.igorluna06.mergementor.account.domain.Account;
import io.github.igorluna06.mergementor.account.domain.AccountType;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.transaction.annotation.Transactional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
@Import(TestcontainersConfiguration.class)
@Transactional
class AccountRepositoryTests {

    @Autowired
    private AccountRepository accountRepository;

    @Autowired
    private EntityManager entityManager;

    @Test
    void shouldSaveAndFindLearnerByEmail() {
        Account learner = Account.createLearner("ana@example.com", "fake-hash", "Ana");

        accountRepository.saveAndFlush(learner);
        entityManager.clear();

        Account found = accountRepository.findByEmail("ana@example.com").orElseThrow();

        assertThat(found.getId()).isEqualTo(learner.getId());
        assertThat(found.getType()).isEqualTo(AccountType.LEARNER);
        assertThat(found.getEmail()).isEqualTo("ana@example.com");
        assertThat(found.getPasswordHash()).isEqualTo("fake-hash");
        assertThat(found.getDisplayName()).isEqualTo("Ana");
    }

    @Test
    void shouldTellWhetherEmailExists() {
        accountRepository.saveAndFlush(Account.createLearner("ana@example.com", "fake-hash", "Ana"));

        assertThat(accountRepository.existsByEmail("ana@example.com")).isTrue();
        assertThat(accountRepository.existsByEmail("bruno@example.com")).isFalse();
    }

    @Test
    void shouldRejectDuplicateEmail() {
        accountRepository.saveAndFlush(Account.createLearner("ana@example.com", "fake-hash", "Ana"));
        Account duplicate = Account.createLearner("ana@example.com", "other-hash", "Other Ana");

        assertThatThrownBy(() -> accountRepository.saveAndFlush(duplicate))
                .isInstanceOf(DataIntegrityViolationException.class);
    }
}