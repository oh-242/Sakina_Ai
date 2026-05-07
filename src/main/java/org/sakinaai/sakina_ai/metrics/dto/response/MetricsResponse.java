package org.sakinaai.sakina_ai.metrics.dto.response;

import org.sakinaai.sakina_ai.metrics.dto.TaskItem;

import java.time.LocalDateTime;
import java.util.List;

public record MetricsResponse(
    MetricsData metrics,
    LocalDateTime lastUpdated
) {
    public record MetricsData(
        // Academic
        Integer creditHours,
        Double gpa,
        Double blackboardPerformance,
        Integer absences,
        // Health
        Double sleepDuration,
        Double sleepQuality,
        Double heartRateFluctuations,
        Double physicalActivity,
        // Mobile
        Double screenTime,
        Double negativePhoneUsage,
        // Others
        Double commuteHoursPerWeek,
        String employmentStatus,
        Double workHoursOutsideSchool,
        Integer stressResilience,
        // Tasks
        List<TaskItem> tasks
    ) {}
}
