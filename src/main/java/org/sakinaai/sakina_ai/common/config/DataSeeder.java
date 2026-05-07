package org.sakinaai.sakina_ai.common.config;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.sakinaai.sakina_ai.auth.model.UserRole;
import org.sakinaai.sakina_ai.auth.repository.UserRepository;
import org.sakinaai.sakina_ai.auth.service.AuthService;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.stereotype.Component;

@Slf4j
@Component
@RequiredArgsConstructor
public class DataSeeder implements ApplicationRunner {

    private final AuthService authService;
    private final UserRepository userRepository;

    @Value("${app.admin.default.username}")
    private String adminUsername;

    @Value("${app.admin.default.password}")
    private String adminPassword;

    @Value("${app.admin.default.email:}")
    private String adminEmail;

    @Value("${app.admin.default.name:Administrator}")
    private String adminName;

    @Override
    public void run(ApplicationArguments args) {
        if (!userRepository.existsByRole(UserRole.ADMIN)) {
            log.info("No admin account found. Creating default admin account...");

            authService.createAdmin(adminUsername, adminPassword, adminEmail, adminName);

            log.info("Default admin account created with username: {}", adminUsername);
        } else {
            log.debug("Admin account already exists, skipping seeding");
        }
    }
}
