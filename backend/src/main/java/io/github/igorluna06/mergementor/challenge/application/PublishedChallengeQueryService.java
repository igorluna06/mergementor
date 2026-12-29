package io.github.igorluna06.mergementor.challenge.application;

import io.github.igorluna06.mergementor.challenge.domain.*;
import io.github.igorluna06.mergementor.challenge.infrastructure.persistence.ChallengeVersionRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Service
@Transactional(readOnly = true)
public class PublishedChallengeQueryService {

    private final ChallengeVersionRepository challengeVersionRepository;

    public PublishedChallengeQueryService(ChallengeVersionRepository challengeVersionRepository) {
        this.challengeVersionRepository = challengeVersionRepository;
    }

    public List<PublishedChallengeSummary> findAll() {
        return challengeVersionRepository
                .findAllByStatuses(ChallengeVersionStatus.CURRENT, ChallengeStatus.PUBLISHED)
                .stream()
                .map(PublishedChallengeQueryService::toSummary)
                .toList();
    }

    public Optional<PublishedChallengeDetails> findChallengeById(UUID challengeId) {
        return challengeVersionRepository
                .findByChallengeIdAndStatuses(challengeId, ChallengeVersionStatus.CURRENT, ChallengeStatus.PUBLISHED)
                .map(PublishedChallengeQueryService::toDetails);
    }

    public Page<PublishedChallengeSummary> search(
            Difficulty difficulty,
            Category category,
            String search,
            Pageable pageable
    ) {

        String normalizedSearch = search == null ? "" : search.strip();

        return challengeVersionRepository
                .searchByStatuses(ChallengeVersionStatus.CURRENT, ChallengeStatus.PUBLISHED, difficulty, category, normalizedSearch, pageable)
                .map(PublishedChallengeQueryService::toSummary);
    }

    private static PublishedChallengeSummary toSummary(ChallengeVersion version) {
        return new PublishedChallengeSummary(
                version.getChallenge().getId(),
                version.getTitle(),
                version.getDescription(),
                version.getDifficulty(),
                version.getCategory());
    }

    private static PublishedChallengeDetails toDetails(ChallengeVersion version) {
        return new PublishedChallengeDetails(
                version.getChallenge().getId(),
                version.getTitle(),
                version.getDescription(),
                version.getDifficulty(),
                version.getCategory(),
                version.getContext(),
                version.getProblemStatement(),
                version.getSourceCode(),
                version.getChanges());
    }}
