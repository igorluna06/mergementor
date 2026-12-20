package io.github.igorluna06.mergementor.catalog.api;

import io.github.igorluna06.mergementor.challenge.application.PublishedChallengeSummary;

import java.util.UUID;

public record ChallengeSummaryResponse(
        UUID id,
        String title,
        String description,
        String difficulty,
        String category) {

    static ChallengeSummaryResponse from(PublishedChallengeSummary summary) {
        return new ChallengeSummaryResponse(
                summary.challengeId(),
                summary.title(),
                summary.description(),
                summary.difficulty().name(),
                summary.category().name());
    }
}
