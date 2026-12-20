package io.github.igorluna06.mergementor.challenge.application;

import io.github.igorluna06.mergementor.challenge.domain.Category;
import io.github.igorluna06.mergementor.challenge.domain.Difficulty;

import java.util.UUID;

public record PublishedChallengeSummary(
        UUID challengeId,
        String title,
        String description,
        Difficulty difficulty,
        Category category) {
}
