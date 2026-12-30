package io.github.igorluna06.mergementor.account.domain;

import jakarta.persistence.*;

import java.util.UUID;

@Entity
@Table(name = "account")
public class Account {

    @Id
    private UUID id;

    @Enumerated(EnumType.STRING)
    @Column(name = "account_type", nullable = false, length = 20)
    private AccountType type;

    @Column(name = "email", nullable = false, length = 254)
    private String email;

    @Column(name = "password_hash", nullable = false, length = 255)
    private String passwordHash;

    @Column(name = "display_name", length = 50)
    private String displayName;

    protected Account() {
    }

    public UUID getId() {
        return id;
    }

    public AccountType getType() {
        return type;
    }

    public String getEmail() {
        return email;
    }

    public String getPasswordHash() {
        return passwordHash;
    }

    public String getDisplayName() {
        return displayName;
    }

    public static Account createLearner(String email, String passwordHash, String displayName) {
        Account account = new Account();
        account.id = UUID.randomUUID();
        account.type = AccountType.LEARNER;
        account.email = email;
        account.passwordHash = passwordHash;
        account.displayName = displayName;
        return account;
    }
}
