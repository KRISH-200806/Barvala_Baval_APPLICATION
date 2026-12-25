---
trigger: always_on
---

---
description: Flutter async and lifecycle safety guardrails
globs: lib/**/*.dart
alwaysApply: true
---

# Flutter Async + Lifecycle Safety (Always)

## Widget lifecycle safety

- Never call `setState`, show dialogs, or navigate after disposal.
- After any `await` in UI code, verify widget/context is still active before UI side effects.
- Dispose controllers, focus nodes, animation controllers, and stream subscriptions in `dispose()`.
- Do not trigger network calls directly from `build()`; start in lifecycle-safe entry points.

## GetX controller safety

- Ignore stale async results when a newer call supersedes an older in-flight request (guard with a request token/id or sequence counter on the controller).
- Prevent duplicate submissions by guarding in-flight actions with an `RxBool isSubmitting`/`isLoading` flag checked at the top of the handler (tap spam, repeated calls).
- Keep side effects (navigation, snackbars, dialogs) in controller methods or `ever`/`once` workers, never inside `Obx`/`GetBuilder` builder callbacks.
- Ensure one-time UI effects are idempotent and not re-fired on rebuild (e.g. reset a "shown" flag only when the underlying trigger actually changes).
- Cancel/close workers (`ever`, `debounce`, etc.) and stream subscriptions in the controller's `onClose()`.

## Concurrency + request safety

- Use timeouts for network-bound operations and map failures to typed, user-friendly states.
- Prefer cancellation or logical invalidation for outdated requests during rapid user input.
- Avoid parallel token refresh or duplicate auth retries; use a single-flight strategy.
- Retry only idempotent operations by default, with bounded exponential backoff.

## UX stability guarantees

- Keep prior successful data visible while refresh is running or if refresh fails.
- Show clear loading/error/empty states without blocking unrelated user interactions.
- Preserve form inputs on failed submit; provide actionable retry/recover options.
