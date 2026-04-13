package org.sakinaai.sakina_ai.model.payload.response;

import java.time.LocalDateTime;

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
        Integer stressResilience
    ) {}
}