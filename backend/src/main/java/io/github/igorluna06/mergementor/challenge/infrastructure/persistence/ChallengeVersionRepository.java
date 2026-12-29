package io.github.igorluna06.mergementor.challenge.infrastructure.persistence;

import io.github.igorluna06.mergementor.challenge.domain.Category;
import io.github.igorluna06.mergementor.challenge.domain.ChallengeStatus;
import io.github.igorluna06.mergementor.challenge.domain.ChallengeVersion;
import io.github.igorluna06.mergementor.challenge.domain.ChallengeVersionStatus;
import io.github.igorluna06.mergementor.challenge.domain.Difficulty;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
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

    @Query("""
            select v
            from ChallengeVersion v
            join v.challenge c
            where v.status = :versionStatus
              and c.status = :challengeStatus
              and (:difficulty is null or v.difficulty = :difficulty)
              and (:category is null or v.category = :category)
              and (locate(lower(:search), lower(v.title)) > 0
                   or locate(lower(:search), lower(v.description)) > 0)
            order by v.title, c.id
            """)
    Page<ChallengeVersion> searchByStatuses(
            @Param("versionStatus") ChallengeVersionStatus versionStatus,
            @Param("challengeStatus") ChallengeStatus challengeStatus,
            @Param("difficulty") Difficulty difficulty,
            @Param("category") Category category,
            @Param("search") String search,
            Pageable pageable);
}