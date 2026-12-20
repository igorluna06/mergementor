package io.github.igorluna06.mergementor.challenge.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.util.UUID;

@Entity
@Table(name = "challenge")
public class Challenge {

    @Id
    private UUID id;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private ChallengeStatus status;

    protected Challenge() {
        // required by JPA
    }

    public UUID getId() {
        return id;
    }

    public ChallengeStatus getStatus() {
        return status;
    }
}
