package io.github.igorluna06.mergementor.catalog.api;

import io.github.igorluna06.mergementor.challenge.application.PublishedChallengeQueryService;
import io.github.igorluna06.mergementor.challenge.application.PublishedChallengeSummary;
import io.github.igorluna06.mergementor.challenge.domain.Category;
import io.github.igorluna06.mergementor.challenge.domain.Difficulty;
import io.github.igorluna06.mergementor.shared.api.PageResponse;
import io.github.igorluna06.mergementor.shared.api.ResourceNotFoundException;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/challenges")
public class CatalogController {

    private final PublishedChallengeQueryService publishedChallengeQueryService;

    public CatalogController(PublishedChallengeQueryService publishedChallengeQueryService) {
        this.publishedChallengeQueryService = publishedChallengeQueryService;
    }

    @GetMapping
    public PageResponse<ChallengeSummaryResponse> listPublishedChallenges(
            @RequestParam(required = false) Difficulty difficulty,
            @RequestParam(required = false) Category category,
            @RequestParam(required = false) String search,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "12") @Min(1) @Max(50) int size) {

        Page<PublishedChallengeSummary> result = publishedChallengeQueryService
                .search(difficulty, category, search, PageRequest.of(page, size));

        return PageResponse.from(result.map(ChallengeSummaryResponse::from));
    }

    @GetMapping("/{challengeId}")
    public ChallengeDetailsResponse getPublishedChallenge(@PathVariable UUID challengeId) {
        return publishedChallengeQueryService.findChallengeById(challengeId)
                .map(ChallengeDetailsResponse::from)
                .orElseThrow(() -> new ResourceNotFoundException("Desafio não encontrado."));
    }
}
