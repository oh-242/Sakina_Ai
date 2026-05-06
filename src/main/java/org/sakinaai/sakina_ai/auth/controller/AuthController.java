package org.sakinaai.sakina_ai.auth.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.sakinaai.sakina_ai.auth.dto.request.ChangePasswordRequest;
import org.sakinaai.sakina_ai.auth.dto.request.LoginRequest;
import org.sakinaai.sakina_ai.auth.dto.request.RegisterRequest;
import org.sakinaai.sakina_ai.auth.dto.response.AuthResponse;
import org.sakinaai.sakina_ai.auth.model.User;
import org.sakinaai.sakina_ai.auth.model.UserDetailsImpl;
import org.sakinaai.sakina_ai.auth.repository.UserRepository;
import org.sakinaai.sakina_ai.auth.service.AuthService;
import org.sakinaai.sakina_ai.metrics.service.UserMetricsService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthController {

    private final AuthService authService;
    private final UserMetricsService userMetricsService;
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    @PostMapping("/register")
    public ResponseEntity<AuthResponse> register(@Valid @RequestBody RegisterRequest request) {
        return ResponseEntity.ok(authService.register(request));
    }

    @PostMapping("/login")
    public ResponseEntity<AuthResponse> login(@Valid @RequestBody LoginRequest request,
            HttpServletRequest httpRequest) {
        return ResponseEntity.ok(authService.login(request, httpRequest));
    }

    @PostMapping("/logout")
    public ResponseEntity<Void> logout(HttpServletRequest request) {
        authService.logout(request);
        return ResponseEntity.ok().build();
    }

    @GetMapping("/me")
    public ResponseEntity<AuthResponse> getCurrentUser(@AuthenticationPrincipal UserDetailsImpl userDetails) {
        if (userDetails == null) {
            return ResponseEntity.status(401).build();
        }
        return ResponseEntity.ok(new AuthResponse(
            userDetails.getId(),
            userDetails.getEmail(),
            userDetails.getName(),
            userDetails.getUsername(),
            userDetails.getBirthdate(),
            userDetails.getSex(),
            userDetails.getAuthorities().iterator().next().getAuthority().replace("ROLE_", ""),
            "Current user info"
        ));
    }

    @PostMapping("/change-password")
    public ResponseEntity<Void> changePassword(
            @Valid @RequestBody ChangePasswordRequest request,
            @AuthenticationPrincipal UserDetailsImpl userDetails) {

        User user = userRepository.findById(userDetails.getId())
            .orElseThrow(() -> new IllegalArgumentException("User not found"));

        if (!passwordEncoder.matches(request.oldPassword(), user.getPassword())) {
            return ResponseEntity.status(401).build();
        }

        authService.updatePassword(userDetails.getId(), request.newPassword());
        userMetricsService.changePassword(request.oldPassword(), request.newPassword(), userDetails.getId());
        userDetails.setRawPassword(request.newPassword());
        userMetricsService.loadMetricsIntoSession(userDetails, request.newPassword());

        return ResponseEntity.ok().build();
    }
}
