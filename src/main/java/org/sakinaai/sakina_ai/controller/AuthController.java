package org.sakinaai.sakina_ai.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.sakinaai.sakina_ai.model.payload.request.ChangePasswordRequest;
import org.sakinaai.sakina_ai.model.payload.request.LoginRequest;
import org.sakinaai.sakina_ai.model.payload.request.RegisterRequest;
import org.sakinaai.sakina_ai.model.payload.response.AuthResponse;
import org.sakinaai.sakina_ai.security.service.UserDetailsImpl;
import org.sakinaai.sakina_ai.service.AuthService;
import org.sakinaai.sakina_ai.service.UserMetricsService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthController {

    private final AuthService authService;
    private final UserMetricsService userMetricsService;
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
            userDetails.getAuthorities().iterator().next().getAuthority().replace("ROLE_", ""),
            "Current user info"
        ));
    }

    @PostMapping("/change-password")
    public ResponseEntity<Void> changePassword(
            @Valid @RequestBody ChangePasswordRequest request,
            @AuthenticationPrincipal UserDetailsImpl userDetails,
            UsernamePasswordAuthenticationToken authentication) {
        
        // Re-authenticate with old password to verify
        if (authentication == null || !passwordEncoder.matches(request.oldPassword(), authentication.getCredentials().toString())) {
            return ResponseEntity.status(401).build();
        }

        // Update password in User entity
        authService.updatePassword(userDetails.getId(), request.newPassword());
        
        // Re-encrypt metrics with new password and update session
        userMetricsService.changePassword(request.oldPassword(), request.newPassword(), userDetails.getId());
        userDetails.setPassword(request.newPassword());
        userMetricsService.loadMetricsIntoSession(userDetails, request.newPassword());
        
        return ResponseEntity.ok().build();
    }
}