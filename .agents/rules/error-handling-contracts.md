---
trigger: always_on
---

---
description: Production error handling: map exceptions to user-safe failures
globs: lib/core/errors/**/*.dart
alwaysApply: false
---

# Error handling contracts (Production)

- Do not throw raw `DioException` into UI/controllers. Convert to app-level failures.
- Keep failure types small + predictable:
  - network/offline, timeout, auth, validation, notFound, server, unknown
- Ensure every failure has:
  - **userMessage** (safe, localized if possible)
  - **debugInfo** (for logs only; may include stack/endpoint)

## UI behavior

- For validation errors: show field-level messages when possible.
- For auth errors: clear tokens and redirect to login (single path).
- For unknown errors: show generic message, log full details.
