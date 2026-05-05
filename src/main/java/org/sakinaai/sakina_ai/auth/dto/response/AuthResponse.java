package org.sakinaai.sakina_ai.auth.dto.response;

import java.util.UUID;

public record AuthResponse(
    UUID userId,
    String email,
    String name,
    String username,
    String role,
    String message
) {}