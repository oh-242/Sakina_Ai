package org.sakinaai.sakina_ai.metrics.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.time.LocalDateTime;
import java.util.UUID;

public record TaskItem(
    UUID id,
    @NotBlank String title,
    String description,
    @NotNull LocalDateTime deadline,
    @NotNull Boolean completed
) {}
