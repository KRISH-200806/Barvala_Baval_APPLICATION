---
trigger: always_on
---

---
description: Production rules: security, privacy, logging, crash-safe behavior
globs: lib/**/*.dart
alwaysApply: false
---

# Production: Security + Logging

- Never log: tokens, passwords, refresh tokens, Authorization headers, PII.
- Ensure logs are **build-mode/flavor gated** (dev vs prod).
- Prefer structured app logging via `core/utils/logger.dart`; avoid `print`.
- On errors, show **friendly UI message** and log the technical details.
- Always handle timeouts and offline state gracefully.

## Secrets / config

- Do not hardcode secrets in Dart.
- `.env` is for local/dev; production secrets come from CI/CD or platform config.
- Validate required env keys at startup; fail fast with a clear error in dev.
