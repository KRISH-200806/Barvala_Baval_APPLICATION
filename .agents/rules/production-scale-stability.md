---
trigger: always_on
---

---
description: Production-grade scale + stability guardrails (smooth, resilient, observable)
alwaysApply: true
---

# Production Scale + Stability (Always)

## Non-negotiables

- Optimize for **crash-free + jank-free** UX; avoid regressions over new features.
- Never claim “100M users” readiness without evidence; use **budgets + measurement**.
- Prefer **simple, predictable** codepaths; avoid “clever” concurrency.

## Performance budgets (mobile UX)

- Keep UI thread work minimal: no heavy parsing/sorting/crypto/image decode in `build()` or sync listeners.
- Use **pagination + caching** for large datasets; never render unbounded lists.
- Reduce rebuild scope: prefer scoped `Obx`/`GetBuilder(id: ...)`, split widgets, use `const` subtrees, avoid rebuilding whole screens.
- Use `compute()` / isolates for expensive work (JSON transforms, large filtering).

## Reliability + resilience

- Every network call must have: **timeout**, **offline handling**, **friendly error UI**, and a typed failure.
- Avoid retry storms: **exponential backoff**, cap retries, idempotent-only by default, cancel stale requests.
- Prevent “refresh token stampede”: single-flight refresh; on auth failure, clear session and route safely.
- Protect against duplicate events: debounce/throttle user input and ignore outdated responses.

## Observability (prod-safe)

- No `print` in production; use structured logging and keep it **PII/token-safe**.
- Record critical breadcrumbs (screen, action, request id, failure type) without leaking secrets.
- Errors must be actionable: log technical details; show short user-facing messages.

## Release / validation checklist (required for behavior changes)

- `flutter analyze` passes.
- Verify loading/error/empty states on **slow network** + **offline**.
- Verify large lists, image-heavy screens, and navigation loops don’t stutter.
- Add/adjust tests when touching controller/repo logic (unit) or critical UI states (widget).
