package io.github.igorluna06.mergementor.account.application;

import io.github.igorluna06.mergementor.account.domain.Account;
import io.github.igorluna06.mergementor.account.infrastructure.persistence.AccountRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.security.crypto.password.PasswordEncoder;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class AccountRegistrationServiceTests {

    @Mock
    private AccountRepository accountRepository;

    @Mock
    private PasswordEncoder passwordEncoder;

    @InjectMocks
    private AccountRegistrationService accountRegistrationService;

    @Test
    void shouldReportDuplicateEmailWhenAnotherRegistrationWinsTheRace() {
        when(accountRepository.existsByEmail("ana@example.com")).thenReturn(false);
        when(accountRepository.saveAndFlush(any(Account.class)))
                .thenThrow(new DataIntegrityViolationException("duplicate key"));

        assertThatThrownBy(() ->
                accountRegistrationService.registerLearner("Ana", "ana@example.com", "senha-de-teste"))
                .isInstanceOf(EmailAlreadyRegisteredException.class);
    }
}