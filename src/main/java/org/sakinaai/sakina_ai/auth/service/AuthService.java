package org.sakinaai.sakina_ai.auth.service;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import org.sakinaai.sakina_ai.auth.dto.request.LoginRequest;
import org.sakinaai.sakina_ai.auth.dto.request.RegisterRequest;
import org.sakinaai.sakina_ai.auth.dto.response.AuthResponse;
import org.sakinaai.sakina_ai.auth.model.User;
import org.sakinaai.sakina_ai.auth.model.UserDetailsImpl;
import org.sakinaai.sakina_ai.auth.model.UserRole;
import org.sakinaai.sakina_ai.auth.model.UserSex;
import org.sakinaai.sakina_ai.auth.repository.UserRepository;
import org.sakinaai.sakina_ai.metrics.service.UserMetricsService;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;
    private final UserMetricsService userMetricsService;

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        if (userRepository.existsByUsername(request.username())) {
            throw new IllegalArgumentException("Username already in use");
        }

        if (userRepository.existsByEmail(request.email())) {
            throw new IllegalArgumentException("Email already in use");
        }

        User user = User.builder()
            .name(request.name())
            .username(request.username())
            .email(request.email())
            .password(passwordEncoder.encode(request.password()))
            .birthdate(request.birthdate())
            .sex(request.sex())
            .role(UserRole.STUDENT)
            .build();

        user = userRepository.save(user);

        return new AuthResponse(
            user.getId(),
            user.getEmail(),
            user.getName(),
            user.getUsername(),
            user.getBirthdate(),
            user.getSex(),
            user.getRole().name(),
            "Registration successful"
        );
    }

    @Transactional
    public AuthResponse createAdmin(String username, String password, String email, String name) {
        if (userRepository.existsByUsername(username)) {
            throw new IllegalArgumentException("Username already in use");
        }

        User user = User.builder()
            .name(name)
            .username(username)
            .email(email != null && !email.isBlank() ? email : "admin@sakina.ai")
            .password(passwordEncoder.encode(password))
            .birthdate(LocalDate.of(1990, 1, 1))
            .sex(UserSex.MALE)
            .role(UserRole.ADMIN)
            .build();

        user = userRepository.save(user);

        return new AuthResponse(
            user.getId(),
            user.getEmail(),
            user.getName(),
            user.getUsername(),
            user.getBirthdate(),
            user.getSex(),
            user.getRole().name(),
            "Admin created"
        );
    }

    public AuthResponse login(LoginRequest request, HttpServletRequest httpRequest) {
        Authentication authentication = authenticationManager.authenticate(
            new UsernamePasswordAuthenticationToken(
                request.username(),
                request.password()
            )
        );

        SecurityContextHolder.getContext().setAuthentication(authentication);

        HttpSession session = httpRequest.getSession(true);
        session.setAttribute("SPRING_SECURITY_CONTEXT", SecurityContextHolder.getContext());

        UserDetailsImpl userDetails = (UserDetailsImpl) authentication.getPrincipal();
        userDetails.setRawPassword(request.password());
        userMetricsService.loadMetricsIntoSession(userDetails, request.password());

        return new AuthResponse(
            userDetails.getId(),
            userDetails.getEmail(),
            userDetails.getName(),
            userDetails.getUsername(),
            userDetails.getBirthdate(),
            userDetails.getSex(),
            userDetails.getAuthorities().iterator().next().getAuthority().replace("ROLE_", ""),
            "Login successful"
        );
    }

    public void logout(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        SecurityContextHolder.clearContext();
    }

    @Transactional
    public void updatePassword(UUID userId, String newPassword) {
        User user = userRepository.findById(userId)
            .orElseThrow(() -> new IllegalArgumentException("User not found"));
        user.setPassword(passwordEncoder.encode(newPassword));
        userRepository.save(user);
    }
}
