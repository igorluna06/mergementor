package io.github.igorluna06.mergementor.challenge.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

import java.util.UUID;

@Entity
@Table(name = "challenge_version")
public class ChallengeVersion {

    @Id
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "challenge_id", nullable = false)
    private Challenge challenge;

    @Column(name = "version_number", nullable = false)
    private int versionNumber;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private ChallengeVersionStatus status;

    @Column(length = 150)
    private String title;

    @Column(length = 500)
    private String description;

    @Enumerated(EnumType.STRING)
    @Column(length = 20)
    private Difficulty difficulty;

    @Enumerated(EnumType.STRING)
    @Column(length = 40)
    private Category category;

    @Column(columnDefinition = "text")
    private String context;

    @Column(name = "problem_statement", columnDefinition = "text")
    private String problemStatement;

    @Column(name = "source_code", columnDefinition = "text")
    private String sourceCode;

    @Column(columnDefinition = "text")
    private String changes;

    @Column(name = "reference_solution", columnDefinition = "text")
    private String referenceSolution;

    @Column(name = "solution_explanation", columnDefinition = "text")
    private String solutionExplanation;

    protected ChallengeVersion() {
        // required by JPA
    }

    public UUID getId() {
        return id;
    }

    public Challenge getChallenge() {
        return challenge;
    }

    public int getVersionNumber() {
        return versionNumber;
    }

    public ChallengeVersionStatus getStatus() {
        return status;
    }

    public String getTitle() {
        return title;
    }

    public String getDescription() {
        return description;
    }

    public Difficulty getDifficulty() {
        return difficulty;
    }

    public Category getCategory() {
        return category;
    }

    public String getContext() {
        return context;
    }

    public String getProblemStatement() {
        return problemStatement;
    }

    public String getSourceCode() {
        return sourceCode;
    }

    public String getChanges() {
        return changes;
    }

    public String getReferenceSolution() {
        return referenceSolution;
    }

    public String getSolutionExplanation() {
        return solutionExplanation;
    }
}
