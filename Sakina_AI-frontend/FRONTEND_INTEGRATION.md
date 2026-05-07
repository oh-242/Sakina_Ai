# Sakina AI — Frontend Integration Guide

> **Target**: Flutter mobile application  
> **Backend**: Spring Boot 4.0.5 / Java 25  
> **Base URL**: `http://<host>:8080` (configurable; see CORS section)

---

## Table of Contents

1. [Security Model](#1-security-model)
2. [Authentication Endpoints](#2-authentication-endpoints)
3. [Metrics Endpoints](#3-metrics-endpoints)
4. [Tasks Endpoints](#4-tasks-endpoints)
5. [AI Analysis Endpoints](#5-ai-analysis-endpoints)
6. [Error Handling](#6-error-handling)
7. [Flutter Setup Guide](#7-flutter-setup-guide)
8. [Dart Model Classes](#8-dart-model-classes)
9. [Request/Response Cookbook](#9-requestresponse-cookbook)
10. [Data Model Reference](#10-data-model-reference)

---

## 1. Security Model

### Session-Based Authentication (NOT JWT)

The backend uses server-side HTTP sessions. The client **must persist cookies** across requests
or every call will be treated as unauthenticated.

| Cookie | Purpose | httpOnly | Required on |
|---|---|---|---|
| `JSESSIONID` | Session identifier | Yes | Every request after login |
| `XSRF-TOKEN` | CSRF protection token | No | Read its value, send back as header |

### CSRF Token Flow

```
┌──────────┐                          ┌──────────┐
│  Flutter  │                          │  Server   │
│   App     │                          │           │
└─────┬─────┘                          └─────┬─────┘
      │ POST /api/auth/login {user,pass}      │
      │──────────────────────────────────────>│
      │                                       │
      │  200 OK                               │
      │  Set-Cookie: JSESSIONID=abc123        │
      │  Set-Cookie: XSRF-TOKEN=def456        │
      │<──────────────────────────────────────│
      │                                       │
      │ GET /api/ai/burnout-risk              │
      │ Cookie: JSESSIONID=abc123             │
      │ (GET — no CSRF header needed)         │
      │──────────────────────────────────────>│
      │                                       │
      │ PUT /api/metrics { ... }              │
      │ Cookie: JSESSIONID=abc123             │
      │ X-XSRF-TOKEN: def456   ← MUST MATCH   │
      │──────────────────────────────────────>│
      │                                       │
```

**Critical rules:**

1. After login, extract the **value** of the `XSRF-TOKEN` cookie
2. On every **POST, PUT, DELETE, PATCH** request, include header `X-XSRF-TOKEN` with that value
3. GET requests do **not** require the CSRF header (but still need the `JSESSIONID` cookie)
4. `/api/auth/**` paths are **CSRF-exempt** (login, register, logout never need the CSRF header)
5. Maximum **1 session per user** — a new login invalidates the old session

### CORS Configuration

The server allows these origins with credentials:
```
http://localhost:3000
http://localhost:5173
http://localhost:8080
http://127.0.0.1:3000
```

**Flutter note**: CORS is a browser concept. A native mobile app is **not restricted by CORS**.
You do not need to send an `Origin` header. Cookie/session management is the only concern.

---

## 2. Authentication Endpoints

All under `/api/auth` — **no CSRF header required**, **no session cookie required**.

### 2.1 Register

```
POST /api/auth/register
Content-Type: application/json
```

**Request:**
```json
{
  "name": "Fatima Al-Zahrani",
  "username": "fatimaz",
  "email": "fatima@example.com",
  "password": "SecurePass1!",
  "birthdate": "2002-05-15",
  "sex": "FEMALE"
}
```

| Field | Type | Constraints |
|---|---|---|
| `name` | String | 2–100 chars |
| `username` | String | 3–20 chars, alphanumeric only |
| `email` | String | Valid email format |
| `password` | String | 8–50 chars; must include uppercase, lowercase, digit, and special char (@$!%*?&) |
| `birthdate` | String (date) | ISO date (`yyyy-MM-dd`), must be in the past |
| `sex` | String (enum) | `"MALE"` or `"FEMALE"` |

**Response** (200):
```json
{
  "userId": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
  "email": "fatima@example.com",
  "name": "Fatima Al-Zahrani",
  "username": "fatimaz",
  "birthdate": "2002-05-15",
  "sex": "FEMALE",
  "role": "STUDENT",
  "message": "Registration successful"
}
```

**Errors**: 400 if username or email already exists.

---

### 2.2 Login

```
POST /api/auth/login
Content-Type: application/json
```

**Request:**
```json
{
  "username": "fatimaz",
  "password": "SecurePass1!"
}
```

**Response** (200) — **also sets cookies in `Set-Cookie` headers**:
```json
{
  "userId": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
  "email": "fatima@example.com",
  "name": "Fatima Al-Zahrani",
  "username": "fatimaz",
  "birthdate": "2002-05-15",
  "sex": "FEMALE",
  "role": "STUDENT",
  "message": "Login successful"
}
```

**Response Headers** (critical — your HTTP client MUST capture these):
```
Set-Cookie: JSESSIONID=ABC123DEF456; Path=/; HttpOnly
Set-Cookie: XSRF-TOKEN=def456abc789; Path=/
```

**Errors**: 401 for bad credentials (response body contains `ErrorResponse`, see §6).

---

### 2.3 Logout

```
POST /api/auth/logout
Cookie: JSESSIONID=ABC123DEF456
```

No request body. Invalidates the session server-side. Returns **200 OK** with empty body.

---

### 2.4 Get Current User

```
GET /api/auth/me
Cookie: JSESSIONID=ABC123DEF456
```

**Response** (200):
```json
{
  "userId": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
  "email": "fatima@example.com",
  "name": "Fatima Al-Zahrani",
  "username": "fatimaz",
  "birthdate": "2002-05-15",
  "sex": "FEMALE",
  "role": "STUDENT",
  "message": "Current user info"
}
```

Returns **401** if not authenticated.

---

### 2.5 Change Password

```
POST /api/auth/change-password
Cookie: JSESSIONID=ABC123DEF456
X-XSRF-TOKEN: def456abc789
Content-Type: application/json
```

**Request:**
```json
{
  "oldPassword": "SecurePass1!",
  "newPassword": "NewSecurePass2@"
}
```

Returns **200 OK** with empty body on success. Returns **401** if old password is wrong.

> **Important**: Changing the password re-encrypts the metrics vault. The new password is
> cached in the session automatically. No re-login required.

---

## 3. Metrics Endpoints

All under `/api/metrics` — **authenticated, CSRF required for PUT**.

### 3.1 Get Metrics

```
GET /api/metrics
Cookie: JSESSIONID=ABC123DEF456
```

**Response** (200):
```json
{
  "metrics": {
    "creditHours": 18,
    "gpa": 3.2,
    "blackboardPerformance": 0.85,
    "absences": 3,
    "sleepDuration": 6.5,
    "sleepQuality": 5.0,
    "heartRateFluctuations": 65.0,
    "physicalActivity": 0.4,
    "screenTime": 9.5,
    "negativePhoneUsage": 3.0,
    "commuteHoursPerWeek": 8.0,
    "employmentStatus": "Part-time",
    "workHoursOutsideSchool": 15.0,
    "stressResilience": 3,
    "tasks": [
      {
        "id": "b2c3d4e5-f6a7-8901-bcde-f12345678901",
        "title": "Capstone Project",
        "description": "Final submission for CS499",
        "deadline": "2026-05-20T23:59:00",
        "completed": false
      }
    ]
  },
  "lastUpdated": "2026-05-06T14:30:00"
}
```

Returns **404** if the user has never submitted metrics.

---

### 3.2 Update Metrics

```
PUT /api/metrics
Cookie: JSESSIONID=ABC123DEF456
X-XSRF-TOKEN: def456abc789
Content-Type: application/json
```

**Request:** (all fields required unless noted)
```json
{
  "creditHours": 18,
  "gpa": 3.2,
  "blackboardPerformance": 0.85,
  "absences": 3,
  "sleepDuration": 6.5,
  "sleepQuality": 5.0,
  "heartRateFluctuations": 65.0,
  "physicalActivity": 0.4,
  "screenTime": 9.5,
  "negativePhoneUsage": 3.0,
  "commuteHoursPerWeek": 8.0,
  "employmentStatus": "Part-time",
  "workHoursOutsideSchool": 15.0,
  "stressResilience": 3,
  "tasks": [
    {
      "id": "b2c3d4e5-f6a7-8901-bcde-f12345678901",
      "title": "Capstone Project",
      "description": "Final submission",
      "deadline": "2026-05-20T23:59:00",
      "completed": false
    }
  ]
}
```

**Validation constraints per field** (see §10 for descriptions):

| Field | Type | Range |
|---|---|---|
| `creditHours` | int | 0–30 |
| `gpa` | double | 0.0–4.0 |
| `blackboardPerformance` | double | 0.0–1.0 |
| `absences` | int | >= 0 |
| `sleepDuration` | double (hours) | 0.0–24.0 |
| `sleepQuality` | double | 0.0–10.0 |
| `heartRateFluctuations` | double | >= 0.0 |
| `physicalActivity` | double | >= 0.0 |
| `screenTime` | double (hours) | 0.0–24.0 |
| `negativePhoneUsage` | double (hours) | 0.0–24.0 |
| `commuteHoursPerWeek` | double (hours) | 0.0–168.0 |
| `employmentStatus` | String | any string (e.g. `"Full-time"`, `"Part-time"`, `"None"`) |
| `workHoursOutsideSchool` | double (hours) | 0.0–168.0 |
| `stressResilience` | int | 1–5 (1=low resilience, 5=high resilience) |
| `tasks` | array (optional) | list of `TaskItem` objects |

**Response**: Same structure as GET (the updated metrics object).

Returns **401** if the user's raw password is not cached in session (should not happen
after a normal login flow).

---

## 4. Tasks Endpoints

All under `/api/tasks` — **authenticated, CSRF required for all mutating methods**.

### 4.1 TaskItem Object

```json
{
  "id": "b2c3d4e5-f6a7-8901-bcde-f12345678901",
  "title": "Capstone Project",
  "description": "Final submission for CS499",
  "deadline": "2026-05-20T23:59:00",
  "completed": false
}
```

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | UUID string | Optional on create | Auto-generated if omitted |
| `title` | String | Yes | Non-blank |
| `description` | String | No | Can be null/omitted |
| `deadline` | ISO datetime | Yes | e.g. `"2026-05-20T23:59:00"` |
| `completed` | Boolean | Yes | |

### 4.2 List Tasks

```
GET /api/tasks
Cookie: JSESSIONID=ABC123DEF456
```

Returns `[]` if no tasks exist. Returns 200 with array of `TaskItem`.

### 4.3 Add Task

```
POST /api/tasks
Cookie: JSESSIONID=ABC123DEF456
X-XSRF-TOKEN: def456abc789
```

**Request** (omit `id` to auto-generate, or provide one):
```json
{
  "title": "Study for Midterm",
  "description": "Chapters 1-5",
  "deadline": "2026-05-15T14:00:00",
  "completed": false
}
```

Response: 200 with the created `TaskItem` (including generated UUID).

### 4.4 Update Task

```
PUT /api/tasks/{taskId}
Cookie: JSESSIONID=ABC123DEF456
X-XSRF-TOKEN: def456abc789
```

The `taskId` in the URL **must match** the `id` in the body, or you get **400 Bad Request**.

Request body: full `TaskItem` with the same `id`.

### 4.5 Delete Task

```
DELETE /api/tasks/{taskId}
Cookie: JSESSIONID=ABC123DEF456
X-XSRF-TOKEN: def456abc789
```

Returns 200 with empty body.

### 4.6 Toggle Task Completion

```
PATCH /api/tasks/{taskId}/complete
Cookie: JSESSIONID=ABC123DEF456
X-XSRF-TOKEN: def456abc789
```

No request body. Toggles `completed` between `true` and `false`. Returns 200 with the updated `TaskItem`.

---

## 5. AI Analysis Endpoints

All under `/api/ai` — **authenticated, GET requests (no CSRF needed)**.

> **Precondition**: The user must have submitted metrics (PUT `/api/metrics`) before calling
> any AI endpoint. Otherwise you get **404 Not Found**.

> **Latency**: These endpoints call an external AI model (Minimax M2.5). Expect response
> times of 1–5 seconds. The `/recommendations` endpoint is slowest (it internally calls
> conflict zones + environmental influences first, then synthesizes).

> **Fallback**: If the AI model is unreachable, each endpoint transparently falls back to
> deterministic rule-based analysis. The client sees no difference — the response structure
> is identical.

### 5.1 Burnout Risk

```
GET /api/ai/burnout-risk
Cookie: JSESSIONID=ABC123DEF456
```

**Response** (200):
```json
{
  "riskLevel": "MODERATE",
  "riskScore": 48.5,
  "factors": [
    {
      "name": "Sleep Debt",
      "contribution": 12.5,
      "severity": "MODERATE"
    },
    {
      "name": "Screen Time",
      "contribution": 9.3,
      "severity": "MODERATE"
    },
    {
      "name": "Work/Academic Load",
      "contribution": 8.7,
      "severity": "LOW"
    },
    {
      "name": "Low Stress Resilience",
      "contribution": 7.5,
      "severity": "MODERATE"
    },
    {
      "name": "Urgent Deadlines",
      "contribution": 5.0,
      "severity": "LOW"
    },
    {
      "name": "Heart Rate Fluctuations",
      "contribution": 3.2,
      "severity": "LOW"
    },
    {
      "name": "Negative Phone Usage",
      "contribution": 2.3,
      "severity": "LOW"
    }
  ],
  "generatedAt": "2026-05-06T14:58:00"
}
```

| Field | Meaning |
|---|---|
| `riskLevel` | `"LOW"` (0–25), `"MODERATE"` (26–50), `"HIGH"` (51–75), `"CRITICAL"` (76–100) |
| `riskScore` | 0.0–100.0 weighted composite |
| `factors` | Sorted by contribution (highest first) |
| `factor.severity` | `"LOW"`, `"MODERATE"`, `"HIGH"`, `"CRITICAL"` |

This endpoint uses a **pure algorithm** — no external AI call. Always fast (~ms).

---

### 5.2 Conflict Zones

```
GET /api/ai/conflict-zones
Cookie: JSESSIONID=ABC123DEF456
```

**Response** (200):
```json
{
  "zones": [
    {
      "id": "c3d4e5f6-a7b8-9012-cdef-123456789012",
      "title": "Sleep Debt × Approaching Project Deadline",
      "description": "You are averaging only 5.5 hours of sleep while facing 2 urgent deadlines within 3 days. This combination significantly increases cognitive errors and burnout risk.",
      "category": "HEALTH",
      "severity": "HIGH",
      "affectedMetrics": ["sleepDuration", "screenTime", "sleepQuality"],
      "involvedTasks": ["b2c3d4e5-f6a7-8901-bcde-f12345678901"]
    },
    {
      "id": "d4e5f6a7-b8c9-0123-defa-234567890123",
      "title": "Overlapping Deadlines",
      "description": "3 tasks have deadlines within 48 hours of each other.",
      "category": "ACADEMIC",
      "severity": "MODERATE",
      "affectedMetrics": ["creditHours", "absences", "gpa"],
      "involvedTasks": ["b2c3d4e5-...", "c3d4e5f6-...", "d4e5f6a7-..."]
    }
  ],
  "generatedAt": "2026-05-06T14:58:02"
}
```

| Field | Values |
|---|---|
| `category` | `"ACADEMIC"`, `"HEALTH"`, `"DIGITAL"`, `"WORK_LIFE"` |
| `severity` | `"LOW"`, `"MODERATE"`, `"HIGH"`, `"CRITICAL"` |
| `affectedMetrics` | Names of metric fields contributing to this conflict |
| `involvedTasks` | UUIDs of tasks linked to this conflict (empty array if none) |

---

### 5.3 Environmental Influences

```
GET /api/ai/environmental-influences
Cookie: JSESSIONID=ABC123DEF456
```

**Response** (200):
```json
{
  "influences": [
    {
      "id": "e5f6a7b8-c9d0-1234-efab-345678901234",
      "title": "Rising Social Media Usage",
      "description": "Screen time is at 9.5 hours/day, with 3.0 hours identified as negative usage.",
      "category": "DIGITAL",
      "impact": "NEGATIVE",
      "trend": "STABLE",
      "severity": "MODERATE"
    },
    {
      "id": "f6a7b8c9-d0e1-2345-fabc-456789012345",
      "title": "Circadian Drift",
      "description": "Sleep duration is 5.5 hours, deviating 2.5 hours from the recommended 7-9 hours.",
      "category": "LIFESTYLE",
      "impact": "NEGATIVE",
      "trend": "DETERIORATING",
      "severity": "MODERATE"
    }
  ],
  "generatedAt": "2026-05-06T14:58:04"
}
```

| Field | Values |
|---|---|
| `category` | `"LIFESTYLE"`, `"DIGITAL"`, `"SOCIAL"`, `"ACADEMIC"` |
| `impact` | `"POSITIVE"`, `"NEGATIVE"`, `"NEUTRAL"` |
| `trend` | `"INCREASING"`, `"DECREASING"`, `"STABLE"`, `"DETERIORATING"` |
| `severity` | `"LOW"`, `"MODERATE"`, `"HIGH"`, `"CRITICAL"` |

---

### 5.4 Recommendations

```
GET /api/ai/recommendations
Cookie: JSESSIONID=ABC123DEF456
```

This endpoint internally calls conflict zones and environmental influences, then feeds
both results to the AI for personalized recommendations.

**Response** (200):
```json
{
  "recommendations": [
    {
      "id": "a7b8c9d0-e1f2-3456-abcd-567890123456",
      "title": "Consistent Sleep Schedule",
      "description": "Set a fixed bedtime and wake-up time, even on weekends. Aim for 7-9 hours nightly. This stabilizes your circadian rhythm and improves cognitive recovery.",
      "category": "SLEEP",
      "priority": "HIGH",
      "actionableInsight": "Go to bed by 11 PM tonight and set an alarm for 7 AM."
    },
    {
      "id": "b8c9d0e1-f2a3-4567-bcde-678901234567",
      "title": "Stagger Milestones",
      "description": "Break large projects into smaller milestones with staggered internal due dates to distribute the workload evenly.",
      "category": "TIME_MANAGEMENT",
      "priority": "HIGH",
      "actionableInsight": "For each task, create 3 sub-milestones spread across the remaining timeline."
    }
  ],
  "basedOnConflicts": ["c3d4e5f6-a7b8-9012-cdef-123456789012", "d4e5f6a7-b8c9-0123-defa-234567890123"],
  "basedOnInfluences": ["e5f6a7b8-c9d0-1234-efab-345678901234"],
  "generatedAt": "2026-05-06T14:58:08"
}
```

| Field | Values |
|---|---|
| `category` | `"SLEEP"`, `"EXERCISE"`, `"TIME_MANAGEMENT"`, `"DIGITAL_WELLNESS"`, `"ACADEMIC"`, `"SOCIAL"` |
| `priority` | `"LOW"`, `"MEDIUM"`, `"HIGH"`, `"URGENT"` |
| `actionableInsight` | One specific, immediately doable action |

`basedOnConflicts` and `basedOnInfluences` reference the `id` fields from the conflict zone
and environmental influence responses, showing which findings each recommendation addresses.

---

## 6. Error Handling

### Standard Error Response Format

All errors return the same JSON structure:
```json
{
  "status": 400,
  "error": "Bad Request",
  "message": "Human-readable error description",
  "path": "/api/auth/register",
  "timestamp": "2026-05-06T14:58:00",
  "fieldErrors": {
    "username": "Username must be alphanumeric only",
    "password": "Password must contain at least one uppercase letter..."
  }
}
```

`fieldErrors` is `null` when the error is not validation-related.

### HTTP Status Code Table

| Status | Error Type | Trigger |
|---|---|---|
| 400 | Bad Request / Validation Failed | Missing/wrong fields, duplicate username/email, business rule violation |
| 401 | Unauthorized | Bad credentials, expired session, raw password not in session |
| 403 | Forbidden | Accessing admin routes without ADMIN role |
| 404 | Not Found | No metrics data yet, task not found |
| 500 | Internal Server Error | Unexpected server failure |

### Graceful Error Handling

- Session expiry → call login again, then retry the request
- 404 on AI endpoints → submit metrics first (PUT `/api/metrics`)
- 401 on metrics/tasks → means the raw password is not cached. Re-login.
- AI model timeout → the server falls back to deterministic rules transparently (client sees no error)

---

## 7. Flutter Setup Guide

### 7.1 Required Packages

Add to `pubspec.yaml`:

```yaml
dependencies:
  dio: ^5.4.0
  dio_cookie_manager: ^3.1.1
  cookie_jar: ^4.0.8
  flutter_secure_storage: ^9.0.0
```

- `dio` — HTTP client with interceptor support
- `dio_cookie_manager` + `cookie_jar` — automatic cookie persistence
- `flutter_secure_storage` — store sensitive tokens/session data securely

### 7.2 Dio Client Setup

```dart
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:cookie_jar/cookie_jar.dart';

class ApiClient {
  static const String baseUrl = 'http://YOUR_SERVER_IP:8080'; // Change for your env

  late final Dio dio;
  final CookieJar cookieJar = CookieJar();

  /// The current CSRF token value, extracted from the XSRF-TOKEN cookie.
  String? _csrfToken;

  ApiClient() {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ));

    // Automatically store and send cookies
    dio.interceptors.add(CookieManager(cookieJar));

    // Interceptor: extract CSRF token from response cookies
    dio.interceptors.add(InterceptorsWrapper(
      onResponse: (response, handler) {
        _extractCsrfToken(response);
        handler.next(response);
      },
      onError: (error, handler) {
        if (error.response != null) {
          _extractCsrfToken(error.response!);
        }
        handler.next(error);
      },
    ));

    // Interceptor: attach CSRF header to mutating requests
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        _attachCsrfHeader(options);
        handler.next(options);
      },
    ));
  }

  /// Read the XSRF-TOKEN cookie value from Set-Cookie headers.
  void _extractCsrfToken(Response response) {
    final cookies = response.headers.map['set-cookie'];
    if (cookies == null) return;

    for (final cookie in cookies) {
      if (cookie.startsWith('XSRF-TOKEN=')) {
        _csrfToken = cookie.split(';').first.split('=').last;
        break;
      }
    }
  }

  /// Attach X-XSRF-TOKEN header to POST, PUT, DELETE, PATCH.
  void _attachCsrfHeader(RequestOptions options) {
    final method = options.method.toUpperCase();
    if (method == 'GET' || method == 'HEAD' || method == 'OPTIONS') return;
    if (_csrfToken != null) {
      options.headers['X-XSRF-TOKEN'] = _csrfToken;
    }
  }
}
```

### 7.3 Auth Service

```dart
import 'package:dio/dio.dart';

class AuthService {
  final ApiClient _api;

  AuthService(this._api);

  Future<AuthResponse> register({
    required String name,
    required String username,
    required String email,
    required String password,
    required String birthdate,   // "yyyy-MM-dd"
    required String sex,          // "MALE" or "FEMALE"
  }) async {
    final response = await _api.dio.post('/api/auth/register', data: {
      'name': name,
      'username': username,
      'email': email,
      'password': password,
      'birthdate': birthdate,
      'sex': sex,
    });
    return AuthResponse.fromJson(response.data);
  }

  Future<AuthResponse> login(String username, String password) async {
    final response = await _api.dio.post('/api/auth/login', data: {
      'username': username,
      'password': password,
    });
    return AuthResponse.fromJson(response.data);
  }

  Future<void> logout() async {
    await _api.dio.post('/api/auth/logout');
    _api.cookieJar.deleteAll(); // Clear all cookies
  }

  Future<AuthResponse> me() async {
    final response = await _api.dio.get('/api/auth/me');
    return AuthResponse.fromJson(response.data);
  }

  Future<void> changePassword(String oldPassword, String newPassword) async {
    await _api.dio.post('/api/auth/change-password', data: {
      'oldPassword': oldPassword,
      'newPassword': newPassword,
    });
  }
}
```

### 7.4 Metrics Service

```dart
class MetricsService {
  final ApiClient _api;

  MetricsService(this._api);

  Future<MetricsResponse?> getMetrics() async {
    try {
      final response = await _api.dio.get('/api/metrics');
      return MetricsResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<MetricsResponse> updateMetrics(MetricsRequest request) async {
    final response = await _api.dio.put('/api/metrics', data: request.toJson());
    return MetricsResponse.fromJson(response.data);
  }
}
```

### 7.5 Tasks Service

```dart
class TaskService {
  final ApiClient _api;

  TaskService(this._api);

  Future<List<TaskItem>> getTasks() async {
    final response = await _api.dio.get('/api/tasks');
    return (response.data as List).map((j) => TaskItem.fromJson(j)).toList();
  }

  Future<TaskItem> addTask(TaskItem task) async {
    final response = await _api.dio.post('/api/tasks', data: task.toJson());
    return TaskItem.fromJson(response.data);
  }

  Future<TaskItem> updateTask(String taskId, TaskItem task) async {
    final response = await _api.dio.put('/api/tasks/$taskId', data: task.toJson());
    return TaskItem.fromJson(response.data);
  }

  Future<void> deleteTask(String taskId) async {
    await _api.dio.delete('/api/tasks/$taskId');
  }

  Future<TaskItem> toggleComplete(String taskId) async {
    final response = await _api.dio.patch('/api/tasks/$taskId/complete');
    return TaskItem.fromJson(response.data);
  }
}
```

### 7.6 AI Service

```dart
class AIService {
  final ApiClient _api;

  AIService(this._api);

  Future<BurnoutRiskResponse?> getBurnoutRisk() async {
    try {
      final response = await _api.dio.get('/api/ai/burnout-risk');
      return BurnoutRiskResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<ConflictZoneResponse?> getConflictZones() async {
    try {
      final response = await _api.dio.get('/api/ai/conflict-zones');
      return ConflictZoneResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<EnvironmentalInfluenceResponse?> getEnvironmentalInfluences() async {
    try {
      final response = await _api.dio.get('/api/ai/environmental-influences');
      return EnvironmentalInfluenceResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<RecommendationResponse?> getRecommendations() async {
    try {
      final response = await _api.dio.get('/api/ai/recommendations');
      return RecommendationResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }
}
```

---

## 8. Dart Model Classes

### 8.1 AuthResponse

```dart
class AuthResponse {
  final String userId;
  final String email;
  final String name;
  final String username;
  final String birthdate;
  final String sex;
  final String role;
  final String message;

  AuthResponse({
    required this.userId,
    required this.email,
    required this.name,
    required this.username,
    required this.birthdate,
    required this.sex,
    required this.role,
    required this.message,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
    userId: json['userId'],
    email: json['email'],
    name: json['name'],
    username: json['username'],
    birthdate: json['birthdate'],
    sex: json['sex'],
    role: json['role'],
    message: json['message'],
  );
}
```

### 8.2 TaskItem

```dart
class TaskItem {
  String? id; // null on create, server will assign
  String title;
  String? description;
  String deadline; // ISO datetime string
  bool completed;

  TaskItem({
    this.id,
    required this.title,
    this.description,
    required this.deadline,
    required this.completed,
  });

  factory TaskItem.fromJson(Map<String, dynamic> json) => TaskItem(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    deadline: json['deadline'],
    completed: json['completed'],
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'title': title,
    'description': description,
    'deadline': deadline,
    'completed': completed,
  };
}
```

### 8.3 MetricsRequest

```dart
class MetricsRequest {
  final int creditHours;
  final double gpa;
  final double blackboardPerformance;
  final int absences;
  final double sleepDuration;
  final double sleepQuality;
  final double heartRateFluctuations;
  final double physicalActivity;
  final double screenTime;
  final double negativePhoneUsage;
  final double commuteHoursPerWeek;
  final String employmentStatus;
  final double workHoursOutsideSchool;
  final int stressResilience;
  final List<TaskItem>? tasks;

  MetricsRequest({
    required this.creditHours,
    required this.gpa,
    required this.blackboardPerformance,
    required this.absences,
    required this.sleepDuration,
    required this.sleepQuality,
    required this.heartRateFluctuations,
    required this.physicalActivity,
    required this.screenTime,
    required this.negativePhoneUsage,
    required this.commuteHoursPerWeek,
    required this.employmentStatus,
    required this.workHoursOutsideSchool,
    required this.stressResilience,
    this.tasks,
  });

  Map<String, dynamic> toJson() => {
    'creditHours': creditHours,
    'gpa': gpa,
    'blackboardPerformance': blackboardPerformance,
    'absences': absences,
    'sleepDuration': sleepDuration,
    'sleepQuality': sleepQuality,
    'heartRateFluctuations': heartRateFluctuations,
    'physicalActivity': physicalActivity,
    'screenTime': screenTime,
    'negativePhoneUsage': negativePhoneUsage,
    'commuteHoursPerWeek': commuteHoursPerWeek,
    'employmentStatus': employmentStatus,
    'workHoursOutsideSchool': workHoursOutsideSchool,
    'stressResilience': stressResilience,
    'tasks': tasks?.map((t) => t.toJson()).toList(),
  };
}
```

### 8.4 MetricsResponse

```dart
class MetricsResponse {
  final MetricsData metrics;
  final String? lastUpdated;

  MetricsResponse({required this.metrics, this.lastUpdated});

  factory MetricsResponse.fromJson(Map<String, dynamic> json) => MetricsResponse(
    metrics: MetricsData.fromJson(json['metrics']),
    lastUpdated: json['lastUpdated'],
  );
}

class MetricsData {
  final int creditHours;
  final double gpa;
  final double blackboardPerformance;
  final int absences;
  final double sleepDuration;
  final double sleepQuality;
  final double heartRateFluctuations;
  final double physicalActivity;
  final double screenTime;
  final double negativePhoneUsage;
  final double commuteHoursPerWeek;
  final String employmentStatus;
  final double workHoursOutsideSchool;
  final int stressResilience;
  final List<TaskItem> tasks;

  MetricsData({
    required this.creditHours,
    required this.gpa,
    required this.blackboardPerformance,
    required this.absences,
    required this.sleepDuration,
    required this.sleepQuality,
    required this.heartRateFluctuations,
    required this.physicalActivity,
    required this.screenTime,
    required this.negativePhoneUsage,
    required this.commuteHoursPerWeek,
    required this.employmentStatus,
    required this.workHoursOutsideSchool,
    required this.stressResilience,
    required this.tasks,
  });

  factory MetricsData.fromJson(Map<String, dynamic> json) => MetricsData(
    creditHours: json['creditHours'],
    gpa: (json['gpa'] as num).toDouble(),
    blackboardPerformance: (json['blackboardPerformance'] as num).toDouble(),
    absences: json['absences'],
    sleepDuration: (json['sleepDuration'] as num).toDouble(),
    sleepQuality: (json['sleepQuality'] as num).toDouble(),
    heartRateFluctuations: (json['heartRateFluctuations'] as num).toDouble(),
    physicalActivity: (json['physicalActivity'] as num).toDouble(),
    screenTime: (json['screenTime'] as num).toDouble(),
    negativePhoneUsage: (json['negativePhoneUsage'] as num).toDouble(),
    commuteHoursPerWeek: (json['commuteHoursPerWeek'] as num).toDouble(),
    employmentStatus: json['employmentStatus'],
    workHoursOutsideSchool: (json['workHoursOutsideSchool'] as num).toDouble(),
    stressResilience: json['stressResilience'],
    tasks: (json['tasks'] as List).map((t) => TaskItem.fromJson(t)).toList(),
  );
}
```

### 8.5 AI Response Models

```dart
class BurnoutRiskResponse {
  final String riskLevel;
  final double riskScore;
  final List<RiskFactor> factors;
  final String generatedAt;

  BurnoutRiskResponse({
    required this.riskLevel,
    required this.riskScore,
    required this.factors,
    required this.generatedAt,
  });

  factory BurnoutRiskResponse.fromJson(Map<String, dynamic> json) =>
      BurnoutRiskResponse(
        riskLevel: json['riskLevel'],
        riskScore: (json['riskScore'] as num).toDouble(),
        factors: (json['factors'] as List)
            .map((f) => RiskFactor.fromJson(f))
            .toList(),
        generatedAt: json['generatedAt'],
      );
}

class RiskFactor {
  final String name;
  final double contribution;
  final String severity;

  RiskFactor({required this.name, required this.contribution, required this.severity});

  factory RiskFactor.fromJson(Map<String, dynamic> json) => RiskFactor(
    name: json['name'],
    contribution: (json['contribution'] as num).toDouble(),
    severity: json['severity'],
  );
}

class ConflictZoneResponse {
  final List<ConflictZone> zones;
  final String generatedAt;

  ConflictZoneResponse({required this.zones, required this.generatedAt});

  factory ConflictZoneResponse.fromJson(Map<String, dynamic> json) =>
      ConflictZoneResponse(
        zones: (json['zones'] as List)
            .map((z) => ConflictZone.fromJson(z))
            .toList(),
        generatedAt: json['generatedAt'],
      );
}

class ConflictZone {
  final String id;
  final String title;
  final String description;
  final String category;
  final String severity;
  final List<String> affectedMetrics;
  final List<String> involvedTasks;

  ConflictZone({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.severity,
    required this.affectedMetrics,
    required this.involvedTasks,
  });

  factory ConflictZone.fromJson(Map<String, dynamic> json) => ConflictZone(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    category: json['category'],
    severity: json['severity'],
    affectedMetrics: List<String>.from(json['affectedMetrics']),
    involvedTasks: List<String>.from(json['involvedTasks']),
  );
}

class EnvironmentalInfluenceResponse {
  final List<EnvironmentalInfluence> influences;
  final String generatedAt;

  EnvironmentalInfluenceResponse({required this.influences, required this.generatedAt});

  factory EnvironmentalInfluenceResponse.fromJson(Map<String, dynamic> json) =>
      EnvironmentalInfluenceResponse(
        influences: (json['influences'] as List)
            .map((i) => EnvironmentalInfluence.fromJson(i))
            .toList(),
        generatedAt: json['generatedAt'],
      );
}

class EnvironmentalInfluence {
  final String id;
  final String title;
  final String description;
  final String category;
  final String impact;
  final String trend;
  final String severity;

  EnvironmentalInfluence({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.impact,
    required this.trend,
    required this.severity,
  });

  factory EnvironmentalInfluence.fromJson(Map<String, dynamic> json) =>
      EnvironmentalInfluence(
        id: json['id'],
        title: json['title'],
        description: json['description'],
        category: json['category'],
        impact: json['impact'],
        trend: json['trend'],
        severity: json['severity'],
      );
}

class RecommendationResponse {
  final List<Recommendation> recommendations;
  final List<String> basedOnConflicts;
  final List<String> basedOnInfluences;
  final String generatedAt;

  RecommendationResponse({
    required this.recommendations,
    required this.basedOnConflicts,
    required this.basedOnInfluences,
    required this.generatedAt,
  });

  factory RecommendationResponse.fromJson(Map<String, dynamic> json) =>
      RecommendationResponse(
        recommendations: (json['recommendations'] as List)
            .map((r) => Recommendation.fromJson(r))
            .toList(),
        basedOnConflicts: List<String>.from(json['basedOnConflicts']),
        basedOnInfluences: List<String>.from(json['basedOnInfluences']),
        generatedAt: json['generatedAt'],
      );
}

class Recommendation {
  final String id;
  final String title;
  final String description;
  final String category;
  final String priority;
  final String actionableInsight;

  Recommendation({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.actionableInsight,
  });

  factory Recommendation.fromJson(Map<String, dynamic> json) => Recommendation(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    category: json['category'],
    priority: json['priority'],
    actionableInsight: json['actionableInsight'],
  );
}
```

### 8.6 ErrorResponse

```dart
class ErrorResponse {
  final int status;
  final String error;
  final String message;
  final String path;
  final String timestamp;
  final Map<String, String>? fieldErrors;

  ErrorResponse({
    required this.status,
    required this.error,
    required this.message,
    required this.path,
    required this.timestamp,
    this.fieldErrors,
  });

  factory ErrorResponse.fromJson(Map<String, dynamic> json) => ErrorResponse(
    status: json['status'],
    error: json['error'],
    message: json['message'],
    path: json['path'],
    timestamp: json['timestamp'],
    fieldErrors: json['fieldErrors'] != null
        ? Map<String, String>.from(json['fieldErrors'])
        : null,
  );
}
```

---

## 9. Request/Response Cookbook

### 9.1 Full App Startup Flow

```
1. App launches
2. Check if user has prior session cookies? → Try GET /api/auth/me
   ├── 200 → User is still logged in, proceed to step 5
   └── 401 → Session expired, proceed to step 3
3. Show login screen
4. POST /api/auth/login {username, password}
   ├── 200 → Extract cookies, store CSRF token, go to step 5
   └── 401 → Show error, stay on login
5. GET /api/metrics
   ├── 200 → Metrics exist, show dashboard with AI analysis
   │         (call AI endpoints in parallel or on-demand)
   └── 404 → Show onboarding: collect metrics from user + Health Connect/HealthKit
6. Onboarding: Build MetricsRequest from health data + user input
7. PUT /api/metrics { ... }
   └── 200 → Metrics saved, now call AI endpoints
8. Call AI endpoints (in parallel):
   ├── GET /api/ai/burnout-risk
   ├── GET /api/ai/conflict-zones
   ├── GET /api/ai/environmental-influences
   └── GET /api/ai/recommendations
9. Display results on dashboard
```

### 9.2 Date/Time Format Reference

| Type | Format | Example |
|---|---|---|
| `LocalDate` (birthdate) | `yyyy-MM-dd` | `"2002-05-15"` |
| `LocalDateTime` (deadlines, timestamps) | ISO-8601 | `"2026-05-20T23:59:00"` |

Dates in JSON are **strings**, not timestamps/epochs.

### 9.3 Common Pitfalls

| Symptom | Cause | Fix |
|---|---|---|
| 401 on GET after login | Session cookie not sent by client | Verify `CookieJar` is attached to `Dio` |
| 403 on POST/PUT/DELETE | CSRF token missing | Extract `XSRF-TOKEN` cookie after login; send as `X-XSRF-TOKEN` header |
| 404 on AI endpoints | No metrics submitted yet | PUT `/api/metrics` first |
| 400 on PUT `/api/tasks/{id}` | Path `id` != body `id` | Ensure they match exactly |
| Slow AI responses | Normal — AI model inference | Show loading indicator; expect 1–5 seconds |
| Session lost after app restart | Cookies not persisted | Use persistent `CookieJar` (file-based) — see `PersistCookieJar` in `cookie_jar` package |

### 9.4 Persistent Cookie Jar (Session Survival Across App Restarts)

```dart
import 'package:cookie_jar/cookie_jar.dart';
import 'package:path_provider/path_provider.dart';

Future<PersistCookieJar> createPersistentCookieJar() async {
  final dir = await getApplicationDocumentsDirectory();
  return PersistCookieJar(
    storage: FileStorage(dir.path),
    ignoreExpires: true, // Keep session cookies across restarts
  );
}
```

Then use it instead of `CookieJar()`:

```dart
class ApiClient {
  late final PersistCookieJar cookieJar;

  Future<void> init() async {
    cookieJar = await createPersistentCookieJar();
    // ... rest of initialization
  }
}
```

---

## 10. Data Model Reference

### 10.1 Metrics Fields Reference

| Field | Unit | Description |
|---|---|---|
| `creditHours` | count | Number of credit hours enrolled this semester (0–30) |
| `gpa` | 0.0–4.0 scale | Current cumulative GPA |
| `blackboardPerformance` | 0.0–1.0 | LMS engagement score (Blackboard/Canvas login frequency, submission rates) |
| `absences` | count | Total recorded absences this semester |
| `sleepDuration` | hours | Average hours of sleep per night (0–24) |
| `sleepQuality` | 0–10 | Subjective sleep quality (10 = best) |
| `heartRateFluctuations` | BPM variance | Heart rate variability index (higher = more stress fluctuation) |
| `physicalActivity` | 0.0–1.0 | Normalized activity level (1.0 = highly active) |
| `screenTime` | hours/day | Average daily screen time |
| `negativePhoneUsage` | hours/day | Hours spent on apps associated with negative mood (social media doom-scrolling etc.) |
| `commuteHoursPerWeek` | hours/week | Total weekly commute time |
| `employmentStatus` | string | e.g. `"Full-time"`, `"Part-time"`, `"Intern"`, `"None"`, `"Unemployed"` |
| `workHoursOutsideSchool` | hours/week | Hours worked per week at job/internship |
| `stressResilience` | 1–5 | Self-rated ability to handle stress (5 = high resilience) |
| `tasks` | list | Academic tasks/projects with deadlines |

### 10.2 Enums

| Enum | Values |
|---|---|
| `UserSex` | `"MALE"`, `"FEMALE"` |
| `UserRole` | `"STUDENT"`, `"FACULTY"`, `"ADMIN"` |

---

## Appendix: Full Endpoint Reference

| Method | Path | Auth | CSRF | Request Body | Response |
|---|---|---|---|---|---|
| `POST` | `/api/auth/register` | No | No | `RegisterRequest` | `AuthResponse` |
| `POST` | `/api/auth/login` | No | No | `LoginRequest` | `AuthResponse` + cookies |
| `POST` | `/api/auth/logout` | Yes | Yes | — | 200 empty |
| `GET` | `/api/auth/me` | Yes | No | — | `AuthResponse` |
| `POST` | `/api/auth/change-password` | Yes | Yes | `ChangePasswordRequest` | 200 empty |
| `GET` | `/api/metrics` | Yes | No | — | `MetricsResponse` or 404 |
| `PUT` | `/api/metrics` | Yes | Yes | `MetricsRequest` | `MetricsResponse` |
| `GET` | `/api/tasks` | Yes | No | — | `[TaskItem]` |
| `POST` | `/api/tasks` | Yes | Yes | `TaskItem` | `TaskItem` |
| `PUT` | `/api/tasks/{taskId}` | Yes | Yes | `TaskItem` | `TaskItem` |
| `DELETE` | `/api/tasks/{taskId}` | Yes | Yes | — | 200 empty |
| `PATCH` | `/api/tasks/{taskId}/complete` | Yes | Yes | — | `TaskItem` |
| `GET` | `/api/ai/burnout-risk` | Yes | No | — | `BurnoutRiskResponse` or 404 |
| `GET` | `/api/ai/conflict-zones` | Yes | No | — | `ConflictZoneResponse` or 404 |
| `GET` | `/api/ai/environmental-influences` | Yes | No | — | `EnvironmentalInfluenceResponse` or 404 |
| `GET` | `/api/ai/recommendations` | Yes | No | — | `RecommendationResponse` or 404 |
