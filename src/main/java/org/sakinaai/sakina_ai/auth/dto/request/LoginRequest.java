package org.sakinaai.sakina_ai.auth.dto.request;

import jakarta.validation.constraints.NotBlank;

public record LoginRequest(
    @NotBlank(message = "{validation.field.required}")
    String username,

    @NotBlank(message = "{validation.field.required}")
    String password
) {}