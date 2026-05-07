package org.sakinaai.sakina_ai.auth.dto.response;

import org.sakinaai.sakina_ai.auth.model.UserSex;

import java.time.LocalDate;
import java.util.UUID;

public record AuthResponse(
    UUID userId,
    String email,
    String name,
    String username,
    LocalDate birthdate,
    UserSex sex,
    String role,
    String message
) {}
