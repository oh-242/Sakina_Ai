package org.sakinaai.sakina_ai.model.payload.request;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;

public record MetricsRequest(
    // Academic
    @Min(0) @Max(30) Integer creditHours,
    @Min(0) @Max(4) Double gpa,
    @Min(0) @Max(1) Double blackboardPerformance,
    @Min(0) Integer absences,
    // Health
    @Min(0) @Max(24) Double sleepDuration,
    @Min(0) @Max(10) Double sleepQuality,
    @Min(0) Double heartRateFluctuations,
    @Min(0) Double physicalActivity,
    // Mobile
    @Min(0) @Max(24) Double screenTime,
    @Min(0) @Max(24) Double negativePhoneUsage,
    // Others
    @Min(0) @Max(168) Double commuteHoursPerWeek,
    String employmentStatus,
    @Min(0) @Max(168) Double workHoursOutsideSchool,
    @Min(1) @Max(5) Integer stressResilience
) {}