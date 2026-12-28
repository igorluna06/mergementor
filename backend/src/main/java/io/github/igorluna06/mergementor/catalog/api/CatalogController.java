package io.github.igorluna06.mergementor.catalog.api;

import io.github.igorluna06.mergementor.challenge.application.PublishedChallengeQueryService;
import io.github.igorluna06.mergementor.shared.api.ResourceNotFoundException;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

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
    public List<ChallengeSummaryResponse> listPublishedChallenges() {
        return publishedChallengeQueryService.findAll()
                .stream()
                .map(ChallengeSummaryResponse::from)
                .toList();
    }

    @GetMapping("/{challengeId}")
    public ChallengeDetailsResponse getPublishedChallenge(@PathVariable UUID challengeId) {
        return publishedChallengeQueryService.findChallengeById(challengeId)
                .map(ChallengeDetailsResponse::from)
                .orElseThrow(() -> new ResourceNotFoundException("Desafio não encontrado."));
    }
}
