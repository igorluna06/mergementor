package io.github.igorluna06.mergementor.challenge.infrastructure.persistence;

import io.github.igorluna06.mergementor.challenge.domain.ChallengeStatus;
import io.github.igorluna06.mergementor.challenge.domain.ChallengeVersion;
import io.github.igorluna06.mergementor.challenge.domain.ChallengeVersionStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface ChallengeVersionRepository extends JpaRepository<ChallengeVersion, UUID> {

    @Query("""
            select v
            from ChallengeVersion v
            join v.challenge c
            where v.status = :versionStatus
              and c.status = :challengeStatus
            order by v.title
            """)
    List<ChallengeVersion> findAllByStatuses(
            @Param("versionStatus") ChallengeVersionStatus versionStatus,
            @Param("challengeStatus") ChallengeStatus challengeStatus);

    @Query("""
            select v
            from ChallengeVersion v
            join v.challenge c
            where v.status = :versionStatus
              and c.status = :challengeStatus
              and c.id = :challengeId
            """)
    Optional<ChallengeVersion> findByChallengeIdAndStatuses(@Param("challengeId") UUID challengeId,
                                                            @Param("versionStatus") ChallengeVersionStatus versionStatus,
                                                            @Param("challengeStatus") ChallengeStatus challengeStatus);
}
