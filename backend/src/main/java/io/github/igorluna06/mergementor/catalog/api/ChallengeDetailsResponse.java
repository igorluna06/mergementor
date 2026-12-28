package io.github.igorluna06.mergementor.catalog.api;

import io.github.igorluna06.mergementor.challenge.application.PublishedChallengeDetails;

import java.util.UUID;

public record ChallengeDetailsResponse(
        UUID id,
        String title,
        String description,
        String difficulty,
        String category,
        String context,
        String problemStatement,
        String sourceCode,
        String changes
) {

    static ChallengeDetailsResponse from(PublishedChallengeDetails details) {
        return new ChallengeDetailsResponse(
                details.challengeId(),
                details.title(),
                details.description(),
                details.difficulty().name(),
                details.category().name(),
                details.context(),
                details.problemStatement(),
                details.sourceCode(),
                details.changes()
        );
    }
}
