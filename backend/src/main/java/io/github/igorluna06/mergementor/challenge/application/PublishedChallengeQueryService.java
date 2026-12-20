package io.github.igorluna06.mergementor.challenge.application;

import io.github.igorluna06.mergementor.challenge.domain.ChallengeStatus;
import io.github.igorluna06.mergementor.challenge.domain.ChallengeVersion;
import io.github.igorluna06.mergementor.challenge.domain.ChallengeVersionStatus;
import io.github.igorluna06.mergementor.challenge.infrastructure.persistence.ChallengeVersionRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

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

    private static PublishedChallengeSummary toSummary(ChallengeVersion version) {
        return new PublishedChallengeSummary(
                version.getChallenge().getId(),
                version.getTitle(),
                version.getDescription(),
                version.getDifficulty(),
                version.getCategory());
    }
}
