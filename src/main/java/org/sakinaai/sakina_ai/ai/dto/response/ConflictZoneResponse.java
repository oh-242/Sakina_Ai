package org.sakinaai.sakina_ai.ai.dto.response;

import java.time.LocalDateTime;
import java.util.List;

public record ConflictZoneResponse(
    List<ConflictZone> zones,
    LocalDateTime generatedAt
) {
    public record ConflictZone(
        String id,
        String title,
        String description,
        String category,
        String severity,
        List<String> affectedMetrics,
        List<String> involvedTasks,
        String key
    ) {}
}
