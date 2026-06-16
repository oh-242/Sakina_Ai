package org.sakinaai.sakina_ai.ai.dto.response;

import java.time.LocalDateTime;
import java.util.List;

public record EnvironmentalInfluenceResponse(
    List<EnvironmentalInfluence> influences,
    LocalDateTime generatedAt
) {
    public record EnvironmentalInfluence(
        String id,
        String title,
        String description,
        String category,
        String impact,
        String trend,
        String severity,
        String key
    ) {}
}
