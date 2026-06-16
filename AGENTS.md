# AGENTS.md - Sakina AI Backend

## Project Overview

Spring Boot 4.0.5 / Java 25 backend for an AI digital twin that tracks student mental health metrics to predict burnout. Uses session-based auth, encrypted metrics vault, and AI-powered analysis via OpenCode Zen.

---

## Build Commands

```bash
JAVA_HOME=~/.jdks/temurin-25.0.2 ./mvnw compile                          # Compile
JAVA_HOME=~/.jdks/temurin-25.0.2 ./mvnw test                             # Run all tests
JAVA_HOME=~/.jdks/temurin-25.0.2 ./mvnw test -Dtest=ClassName            # Run single test class
JAVA_HOME=~/.jdks/temurin-25.0.2 ./mvnw test -Dtest=ClassName#method     # Run single test method
JAVA_HOME=~/.jdks/temurin-25.0.2 ./mvnw spring-boot:run                  # Run the application
```

All commands require `JAVA_HOME` pointing to a JDK 25 installation.

---

## Package Structure (Package by Feature)

```
org.sakinaai.sakina_ai/
├── auth/                    # Registration, login, session auth, password change
├── metrics/                 # Encrypted metrics vault, CRUD tasks
├── ai/                      # AI analysis (burnout risk, conflict zones, recommendations)
│   ├── controller/          # AIController — 4 GET endpoints under /api/ai
│   ├── service/             # BurnoutRiskService, ConflictZoneService, EnvironmentalInfluenceService, RecommendationService
│   ├── client/              # OpenCodeZenClient — HTTP client for OpenCode Zen AI API
│   ├── config/              # ZenProperties (@ConfigurationProperties), AIConfig
│   └── dto/response/        # BurnoutRiskResponse, ConflictZoneResponse, etc.
└── common/
    ├── config/              # SecurityConfig, DataSeeder, I18nConfig
    ├── exception/           # GlobalExceptionHandler
    └── dto/                 # ErrorResponse
```

---

## Database

- **Default**: H2 in-memory (no env vars needed). Driver and dialect set in `application.properties` defaults.
- **Production**: MySQL via env vars: `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`, `DB_DRIVER`, `HIBERNATE_DIALECT`.
- H2 is `runtime` scope; mysql-connector-j is also `runtime` scope.
- `spring.jpa.hibernate.ddl-auto=update` in all environments.
- H2 JDBC URLs must NOT include `CHARACTER_SET` (MySQL-only). UTF-8 is handled via Hikari data-source properties and `spring.http.encoding`.

---

## Jackson 3.x (Critical Quirks)

Spring Boot 4.x uses Jackson 3.x (`tools.jackson` namespace, NOT `com.fasterxml.jackson`):

- **Imports**: `tools.jackson.databind.ObjectMapper`, `tools.jackson.databind.JsonNode`, `tools.jackson.core.JacksonException`
- **Exception**: `JsonProcessingException` is REMOVED in Jackson 3.x. Use `tools.jackson.core.JacksonException` instead (it extends `RuntimeException`).
- **JavaTimeModule**: Does NOT exist as a separate artifact in Jackson 3.x. Java time support (`LocalDateTime`, etc.) is built into `jackson-databind` itself. Do NOT add a `jackson-datatype-jsr310` dependency or try to import `JavaTimeModule`.
- **ObjectMapper**: Simply `new ObjectMapper()` — no module registration needed.

---

## AI Integration (OpenCode Zen / Minimax M2.5 Free)

### Architecture

Every AI-powered endpoint follows the same fallback pattern:

```
Controller → Service.analyze()
                ├── try: OpenCodeZenClient.complete() → AI model response
                └── catch: analyzeWithRules() → deterministic fallback
```

- **Burnout risk** (`BurnoutRiskService`): Pure deterministic algorithm (no AI call). Uses normalize-based scoring with 8 weighted factors.
- **Conflict zones**, **environmental influences**, **recommendations**: AI-first with deterministic fallback.
- All AI analysis reads from the session-cached `UserDetailsImpl.MetricsDataHolder` — not from the DB.

### OpenCodeZenClient

- Uses Spring `RestClient` (synchronous, part of `spring-web`).
- Sends system + user prompts, parses `choices[0].message.content`.
- Strips markdown code fences from AI output before deserializing.
- **No `response_format` parameter** — the minimax model does not support it and returns 500. The system prompts instruct JSON-only output instead.
- **Timeout wired**: `opencode.zen.timeout-seconds` (default 60) sets both connect and read timeout via `HttpClient` + `JdkClientHttpRequestFactory`.
- Throws on failure; services catch and fall back to rules.

### Configuration

```properties
opencode.zen.base-url=https://opencode.ai/zen/v1
opencode.zen.model=minimax-m2.5-free
opencode.zen.timeout-seconds=60
```

No API key required.

### DI Pattern for AI Services

AI services use **explicit constructor injection** (not `@RequiredArgsConstructor`) because they instantiate a local `ObjectMapper` for prompt serialization and may inject `MessageSource` for i18n:

```java
private final ObjectMapper objectMapper = new ObjectMapper();
```

---

## Conventions

### Entities & DTOs

- All entity IDs: `UUID` with `@GeneratedValue(strategy = GenerationType.UUID)`
- All DTOs: Java `record` classes with Jakarta validation annotations

### Testing

- JUnit 5 + Mockito (via `spring-boot-starter-test`)
- H2 in-memory DB (`src/test/resources/application-test.properties`)
- Surefire config: `-javaagent:${org.mockito:mockito-core:jar}`

---

## Known Issues

### springdoc-openapi (do NOT re-enable)

The `springdoc-openapi-starter-webmvc-ui` dependency is **fully commented out** in `pom.xml`. It targets Spring Boot 3.x (Jackson 2.x) and is incompatible with Spring Boot 4.x (Jackson 3.x / `tools.jackson`). Do NOT uncomment or add any springdoc dependency until a Spring Boot 4-compatible release ships.

### Session-based auth (not JWT)

- Raw password stored in `UserDetailsImpl.rawPassword` (in-memory only) for metrics encryption/decryption.
- `MetricsDataHolder` cached in session — AI services read from this, not from `UserMetrics` DB table.
- Max 1 session per user.

### Encryption

- AES-256-GCM via `EncryptionUtil`. Password-derived key, never stored.
- The AI module does NOT touch encryption — it reads plaintext from the session cache.

---

## Internationalization (i18n)

### Arabic Language Support

The application supports bilingual output (English + Arabic) via Spring's `MessageSource`:

- **Message bundles**: `src/main/resources/messages.properties` (English fallback) and `messages_ar.properties` (Arabic).
- **Locale resolution**: `AcceptHeaderLocaleResolver` reads the `Accept-Language` HTTP header. Fallback locale is `en`. A `LocaleChangeInterceptor` also allows overriding locale via `?lang=ar` query parameter.
- **Config class**: `org.sakinaai.sakina_ai.common.config.I18nConfig`
- **Validation messages**: All Jakarta validation annotations in DTO records use message keys (e.g., `{validation.field.required}`). These resolve from the message bundles based on the request locale.
- **Error messages**: `GlobalExceptionHandler` resolves all error messages (`Invalid username or password`, `Validation failed`, etc.) from `MessageSource` using `LocaleContextHolder.getLocale()`.

### AI Arabic Output

AI service system prompts instruct the Minimax model to return JSON with Arabic string values (titles, descriptions, insights) while keeping JSON keys and enum values (category, severity, priority) in English.

Deterministic fallback methods in all AI services (`analyzeWithRules`, `generateWithRules`, `calculate`) resolve text from `MessageSource` via `LocaleContextHolder.getLocale()`, providing bilingual fallback text.

### Conflict/Influence Response DTOs

`ConflictZoneResponse.ConflictZone` and `EnvironmentalInfluenceResponse.EnvironmentalInfluence` records have an optional `key` field used internally for mapping zones to recommendation templates. This field is `null` for AI-generated responses and populated by deterministic fallback methods.

### UTF-8 Encoding

- Database connections: `spring.datasource.hikari.data-source-properties.characterEncoding=UTF-8`. For H2, UTF-8 is native — do NOT add `CHARACTER_SET` to H2 JDBC URLs (MySQL-only).
- HTTP: `spring.http.encoding.charset=UTF-8` with `force=true`.
- Message bundles read with `UTF-8` encoding via `ReloadableResourceBundleMessageSource.setDefaultEncoding("UTF-8")`.
