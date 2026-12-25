---
trigger: always_on
---

---
description: Dio/API client rules (logging, errors, tokens, retries)
globs: lib/core/api_config/**/*.dart
alwaysApply: false
---

# Networking (Dio / ApiClient)

- Logging must be **environment-based**:
  - Dev: verbose logs ok.
  - Prod: no request/response bodies; never log tokens/PII.
- Prefer typed responses: repositories should not leak `Map<String, dynamic>` into controllers/UI.
- Normalize errors into a small set of app failures (network, timeout, auth, validation, unknown).
- Token refresh:
  - Prevent parallel refresh storms (single-flight).
  - Never refresh on login/refresh endpoints.
  - On refresh failure: clear tokens and route user to login gracefully.
- Retry policy:
  - Only retry idempotent requests (GET) by default.
  - Use exponential backoff; cap retries.
