package org.sakinaai.sakina_ai.auth.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public record ChangePasswordRequest(
    @NotBlank(message = "{validation.field.required}")
    String oldPassword,

    @NotBlank(message = "{validation.field.required}")
    @Size(min = 8, max = 50, message = "{validation.password.size}")
    @Pattern(regexp = "^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)(?=.*[@$!%*?&])[A-Za-z\\d@$!%*?&]{8,}$", 
             message = "{validation.password.strong}")
    String newPassword
) {}