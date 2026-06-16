package org.sakinaai.sakina_ai.auth.dto.request;

import jakarta.validation.constraints.*;
import org.sakinaai.sakina_ai.auth.model.UserSex;

import java.time.LocalDate;

public record RegisterRequest(
    @NotBlank(message = "{validation.field.required}")
    @Size(min = 2, max = 100, message = "{validation.name.size}")
    String name,

    @NotBlank(message = "{validation.field.required}")
    @Size(min = 3, max = 20, message = "{validation.username.size}")
    @Pattern(regexp = "^[a-zA-Z0-9]+$", message = "{validation.username.pattern}")
    String username,

    @NotBlank(message = "{validation.field.required}")
    @Email(message = "{validation.email.format}")
    String email,

    @NotBlank(message = "{validation.field.required}")
    @Size(min = 8, max = 50, message = "{validation.password.size}")
    @Pattern(regexp = "^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)(?=.*[@$!%*?&])[A-Za-z\\d@$!%*?&]{8,}$",
             message = "{validation.password.strong}")
    String password,

    @NotNull(message = "{validation.field.required}")
    @Past(message = "{validation.birthdate.past}")
    LocalDate birthdate,

    @NotNull(message = "{validation.field.required}")
    UserSex sex
) {}
