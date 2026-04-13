package org.sakinaai.sakina_ai.controller;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.sakinaai.sakina_ai.model.payload.request.LoginRequest;
import org.sakinaai.sakina_ai.model.payload.request.RegisterRequest;
import org.sakinaai.sakina_ai.model.payload.response.AuthResponse;
import org.sakinaai.sakina_ai.security.service.UserDetailsImpl;
import org.sakinaai.sakina_ai.service.AuthService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthController {

    private final AuthService authService;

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
}