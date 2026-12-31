package io.github.igorluna06.mergementor.account.application;

import io.github.igorluna06.mergementor.account.domain.Account;
import io.github.igorluna06.mergementor.account.infrastructure.persistence.AccountRepository;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Locale;

@Service
public class AccountRegistrationService {

    private final AccountRepository accountRepository;
    private final PasswordEncoder passwordEncoder;

    public AccountRegistrationService(AccountRepository accountRepository, PasswordEncoder passwordEncoder) {
        this.accountRepository = accountRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional
    public Account registerLearner(String displayName, String email, String password) {
        String normalizedEmail = email.strip().toLowerCase(Locale.ROOT);
        if(accountRepository.existsByEmail(normalizedEmail)){
            throw new EmailAlreadyRegisteredException();
        }
        String encodedPassword = passwordEncoder.encode(password);
        Account account = Account.createLearner(normalizedEmail, encodedPassword, displayName);
        try {
            return accountRepository.saveAndFlush(account);
        } catch (DataIntegrityViolationException exception) {
            throw new EmailAlreadyRegisteredException();
        }
    }
}
