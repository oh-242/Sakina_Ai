package org.sakinaai.sakina_ai.ai.dto.response;

import java.time.LocalDateTime;
import java.util.List;

public record RecommendationResponse(
    List<Recommendation> recommendations,
    List<String> basedOnConflicts,
    List<String> basedOnInfluences,
    LocalDateTime generatedAt
) {
    public record Recommendation(
        String id,
        String title,
        String description,
        String category,
        String priority,
        String actionableInsight
    ) {}
}
