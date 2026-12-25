---
trigger: always_on
---

---
description: UX user experience guardrails for Flutter screens
globs: lib/**/*.dart
alwaysApply: true
---

# UX + User Experience (Always)

## Core UX principles

- Prioritize clarity over clever UI: users should understand what happened and what to do next.
- Keep primary actions obvious and consistent in placement, label, and style.
- Avoid dead ends: every error/empty state should provide a meaningful next action.
- Prefer progressive disclosure: show essential info first, reveal advanced options when needed.

## Responsiveness + perceived performance

- Show feedback within ~100ms for taps (pressed state, ripple, button loading, or inline progress).
- Never leave users on blank screens while loading remote data.
- Use skeleton/shimmer/placeholder UI for list/detail loading when data is expected.
- Use stale-while-revalidate for read-heavy screens when cache exists: render cache first, refresh in background.
- Do not block the full screen for non-critical background refresh actions.

## State UX contracts (required)

- Every feature must explicitly handle: initial, loading, success, empty, and error states.
- Keep previously loaded content visible when refresh fails; show a non-blocking error indicator.
- Error copy must be user-friendly and actionable; technical details stay in logs only.
- Retry actions should be visible for recoverable failures (network/timeout/server busy).

## Forms + input UX

- Validate inputs early and clearly (field-level messages near the input).
- Disable submit while request is in-flight to prevent duplicate submissions.
- Preserve user input on validation/server errors; do not clear fields unexpectedly.
- Manage keyboard/focus flow so next/submit navigation feels natural.

## Navigation + interaction safety

- Prevent double navigation from repeated taps or duplicate emitted states.
- Protect back navigation during critical in-flight flows (checkout/auth submit) with clear messaging.
- Unknown/invalid route params must fail gracefully to a safe screen with recovery action.
- Auth-gated flows must keep one clear return path after login.

## Accessibility + readability

- Respect text scaling by default; avoid clipping/overflow with long localized strings.
- Ensure primary interactive elements meet minimum touch target size (~48dp).
- Provide semantics/labels for icon-only actions and non-text controls.
- Maintain sufficient contrast using theme-driven colors only.

## Offline + connectivity UX

- If offline, show cached content when available and clearly indicate offline status.
- For actions requiring network, explain why action is unavailable and how to retry.
- Keep offline behavior consistent per feature (queue, block with message, or fail fast).

## Copy + messaging standards

- Use concise, human language (what happened + what user can do).
- Avoid blame language ("you did it wrong"); prefer guidance ("check and try again").
- Keep destructive actions explicit with confirmation where appropriate.

## Telemetry-linked UX

- For critical failures, log screen + action + failure type with safe metadata.
- Do not include PII, tokens, or raw payloads in UX analytics/crash breadcrumbs.
