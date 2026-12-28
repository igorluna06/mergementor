package io.github.igorluna06.mergementor.challenge.application;

import io.github.igorluna06.mergementor.challenge.domain.ChallengeStatus;
import io.github.igorluna06.mergementor.challenge.domain.ChallengeVersion;
import io.github.igorluna06.mergementor.challenge.domain.ChallengeVersionStatus;
import io.github.igorluna06.mergementor.challenge.infrastructure.persistence.ChallengeVersionRepository;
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
