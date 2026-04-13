package org.sakinaai.sakina_ai.config;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.sakinaai.sakina_ai.security.model.UserRole;
import org.sakinaai.sakina_ai.security.repository.UserRepository;
import org.sakinaai.sakina_ai.service.AuthService;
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
        boolean adminExists = userRepository.findAll().stream()
            .anyMatch(user -> user.getRole() == UserRole.ADMIN);

        if (!adminExists) {
            log.info("No admin account found. Creating default admin account...");

            authService.createAdmin(adminUsername, adminPassword, adminEmail, adminName);

            log.info("Default admin account created with username: {}", adminUsername);
        } else {
            log.debug("Admin account already exists, skipping seeding");
        }
    }
}