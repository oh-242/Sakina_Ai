# AGENTS.md - Sakina AI Backend

## Project Overview

Sakina AI is a Spring Boot backend API for an AI digital twin that tracks student/faculty mental health metrics to predict burnout. The project uses:
- Spring Boot 4.0.5
- Java 25
- Spring Security, Spring Data JPA
- MySQL database
- Lombok for boilerplate reduction
- Session-based authentication with encrypted metrics vault

---

## Build Commands

```bash
# Compile the project
./mvnw compile

# Clean and compile
./mvnw clean compile

# Package as JAR
./mvnw package

# Run the application
./mvnw spring-boot:run

# Run all tests
./mvnw test

# Run single test class
./mvnw test -Dtest=AuthServiceTest

# Run single test method
./mvnw test -Dtest=AuthServiceTest#register_Success

# Run tests with verbose output
./mvnw test -X
```

---

## Code Style Guidelines

### Package Structure (Package by Feature)

```
org.sakinaai.sakina_ai/
├── auth/                          # Authentication & user management feature
│   ├── controller/                # AuthController
│   ├── service/                   # AuthService, CustomUserDetailsService
│   ├── model/                     # User, UserRole, UserDetailsImpl
│   ├── repository/                # UserRepository
│   └── dto/
│       ├── request/               # LoginRequest, RegisterRequest, ChangePasswordRequest
│       └── response/              # AuthResponse
├── metrics/                       # Encrypted metrics vault feature
│   ├── controller/                # MetricsController, TaskController
│   ├── service/                   # UserMetricsService, TaskService
│   ├── model/                     # UserMetrics
│   ├── repository/                # UserMetricsRepository
│   ├── encryption/                # EncryptionUtil
│   └── dto/
│       ├── request/               # MetricsRequest
│       └── response/              # MetricsResponse
│       └── TaskItem.java          # Task record for vault tasks
└── common/                        # Cross-cutting concerns
    ├── config/                    # SecurityConfig, DataSeeder
    ├── exception/                 # GlobalExceptionHandler
    └── dto/                       # ErrorResponse
```

### Naming Conventions

| Type | Convention | Example |
|------|------------|---------|
| Entities | Singular, PascalCase | `User`, `UserMetrics` |
| Repositories | EntityName + Repository | `UserRepository`, `UserMetricsRepository` |
| Services | Entity/Feature + Service | `AuthService`, `UserMetricsService` |
| Controllers | Feature + Controller | `AuthController`, `MetricsController` |
| DTO Records | Purpose + Request/Response | `RegisterRequest`, `LoginRequest`, `AuthResponse` |
| Enums | PascalCase | `UserRole` |

### Dependency Injection

- **Services**: Use `@RequiredArgsConstructor` with `final` fields
  ```java
  @Service
  @RequiredArgsConstructor
  public class AuthService {
      private final UserRepository userRepository;
      private final PasswordEncoder passwordEncoder;
  }
  ```

- **`@Bean` methods**: Use method parameter injection (NOT constructor injection)
  ```java
  @Bean
  public DaoAuthenticationProvider authenticationProvider(UserDetailsService userDetailsService, PasswordEncoder passwordEncoder) {
      DaoAuthenticationProvider authProvider = new DaoAuthenticationProvider(userDetailsService);
      authProvider.setPasswordEncoder(passwordEncoder);
      return authProvider;
  }
  ```

- **Controllers**: Use `@RequiredArgsConstructor` with compact parameter format (no extra line breaks)
  ```java
  @PostMapping("/login")
  public ResponseEntity<AuthResponse> login(@Valid @RequestBody LoginRequest request, HttpServletRequest httpRequest) {
      return ResponseEntity.ok(authService.login(request, httpRequest));
  }
  ```

### Code Style Rules

1. **Lombok Usage**: Use consistently
   - `@Getter`, `@Setter`, `@Builder`, `@NoArgsConstructor`, `@AllArgsConstructor` on entities
   - `@RequiredArgsConstructor` on services and controllers
   - `@Component` on utility classes
   - `@Slf4j` on exception handlers

2. **IDs**: Use `UUID` for all entity IDs
   ```java
   @Id
   @GeneratedValue(strategy = GenerationType.UUID)
   private UUID id;
   ```

3. **DTOs**: Use record classes
   ```java
   public record RegisterRequest(
       @NotBlank String name,
       @NotBlank @Pattern(regexp = "^[a-zA-Z0-9]+$") String username,
       @NotBlank @Email String email,
       @NotBlank String password
   ) {}
   ```

4. **Validation**: Use Jakarta validation annotations
   - `@NotBlank`, `@NotNull`, `@NotEmpty`
   - `@Size(min=, max=)`, `@Pattern(regexp=)`
   - `@Email`, `@Min`, `@Max`

5. **Imports**: Organize imports properly (IDE will handle this)
   - Standard Java imports first
   - Then Spring imports
   - Then project imports

### Testing Guidelines

- **Framework**: JUnit 5 (via spring-boot-starter-test)
- **Assertions**: AssertJ (`org.assertj.core.api.Assertions.assertThat`)
- **Mocking**: Mockito (`org.mockito.Mockito.*`)
- **Pattern**: Given-When-Then in test method comments
- **Rule**: Mock behavior, not data

```java
@Test
void register_Success() {
    // Given
    RegisterRequest request = new RegisterRequest("John Doe", "johndoe", "john@example.com", "Password1!");

    // When
    AuthResponse response = authService.register(request);

    // Then
    assertThat(response).isNotNull();
    assertThat(response.username()).isEqualTo("johndoe");
}
```

### Error Handling

- Use `GlobalExceptionHandler` with `@RestControllerAdvice`
- Return standardized `ErrorResponse` records
- Handle validation errors, auth errors, and general exceptions

```java
@RestControllerAdvice
@Slf4j
public class GlobalExceptionHandler {
    // Handle MethodArgumentNotValidException for @Valid errors
    // Handle IllegalArgumentException for business logic errors
    // Handle UsernameNotFoundException, BadCredentialsException for auth
    // Handle generic Exception with logging
}
```

### Security Configuration

- **Password Encoding**: BCryptPasswordEncoder (strength 12)
- **CSRF Protection**: CookieCsrfTokenRepository with `httpOnlyFalse` for SPA
- **CORS**: Configure allowed origins in SecurityConfig
- **Session**: Max 1 session per user, IF_REQUIRED creation policy
- **Endpoints**: `/api/auth/**` public, everything else authenticated

### Encryption (Metrics Vault)

- **Algorithm**: AES-256-GCM (authenticated encryption)
- **Key Derivation**: PBKDF2WithHmacSHA256, 65536 iterations, 256-bit key
- **Salt**: 16 bytes random, embedded in the encrypted ciphertext blob (AES-GCM)
- Password-derived key: Never stored, only in memory during session
- Password change: Re-encrypts all metrics with new password

---

## API Endpoints

### Auth (`/api/auth`)
- `POST /register` — Register new user (requires birthdate, sex)
- `POST /login` — Login
- `POST /logout` — Logout
- `GET /me` — Get current user info
- `POST /change-password` — Change password

### Metrics (`/api/metrics`)
- `GET /` — Get decrypted metrics
- `PUT /` — Update metrics (also updates task list if provided)

### Tasks (`/api/tasks`)
- `GET /` — List all tasks
- `POST /` — Add a task (generates UUID if not provided)
- `PUT /{taskId}` — Update a task
- `DELETE /{taskId}` — Delete a task
- `PATCH /{taskId}/complete` — Toggle completion status

---

## Health App / Smartwatch Integration

**Architecture**: Frontend retrieves data from Health Connect (Android) / HealthKit (iOS), then POSTs it to `/api/metrics`.

**Why not backend-direct?**
- Google Fit API is deprecated
- Samsung Health SDK requires partner approval
- Apple HealthKit has **no server-side API**
- Health Connect (Android) and HealthKit (iOS) are the unified modern APIs
- User consent is explicit per-app, no server-side OAuth token management

**Implementation**: The mobile app reads steps, heart rate, sleep, etc. from the platform health layer and sends it as part of `MetricsRequest`.

---

## Important Notes

1. **Tests**: A basic `SakinaAiApplicationTests` context-load test exists. H2 test configuration is in `src/test/resources/application-test.properties`. When writing tests, follow the Given-When-Then convention with AssertJ.

2. **Session-based Auth**: This project uses session-based authentication (not JWT). CSRF protection is enabled.

3. **Lombok Requirements**: The project uses Lombok extensively. Ensure your IDE has Lombok annotation processing enabled.

4. **Database**: Configure MySQL in `application.properties` for production. H2 is used for tests.

5. **API Documentation**: Springdoc OpenAPI is included, but **note**: Springdoc v2.x is not yet fully compatible with Spring Boot 4.x (Jackson 3.x). This may cause runtime issues. Swagger UI would normally be available at `/swagger-ui.html` when running if using a compatible version.