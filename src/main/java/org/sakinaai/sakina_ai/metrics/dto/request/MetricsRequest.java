package org.sakinaai.sakina_ai.metrics.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import org.sakinaai.sakina_ai.metrics.dto.TaskItem;

import java.util.List;

public record MetricsRequest(
    // Academic
    @NotNull @Min(0) @Max(30) Integer creditHours,
    @NotNull @Min(0) @Max(4) Double gpa,
    @NotNull @Min(0) @Max(1) Double blackboardPerformance,
    @NotNull @Min(0) Integer absences,
    // Health
    @NotNull @Min(0) @Max(24) Double sleepDuration,
    @NotNull @Min(0) @Max(10) Double sleepQuality,
    @NotNull @Min(0) Double heartRateFluctuations,
    @NotNull @Min(0) Double physicalActivity,
    // Mobile
    @NotNull @Min(0) @Max(24) Double screenTime,
    @NotNull @Min(0) @Max(24) Double negativePhoneUsage,
    // Others
    @NotNull @Min(0) @Max(168) Double commuteHoursPerWeek,
    @NotNull String employmentStatus,
    @NotNull @Min(0) @Max(168) Double workHoursOutsideSchool,
    @NotNull @Min(1) @Max(5) Integer stressResilience,
    // Tasks
    @Valid List<TaskItem> tasks
) {}
