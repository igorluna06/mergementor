package io.github.igorluna06.mergementor.account.api;

import io.github.igorluna06.mergementor.account.domain.Account;

import java.util.UUID;

public record AccountResponse(
        UUID id,
        String displayName,
        String email
) {

    static AccountResponse from(Account account) {
        return new AccountResponse(
                account.getId(),
                account.getDisplayName(),
                account.getEmail()
        );
    }
}
