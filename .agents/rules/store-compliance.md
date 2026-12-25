---
trigger: always_on
---

---
description: Play Store + App Store basic compliance guardrails (permissions, privacy, tracking, deletion, IAP)
globs: lib/**/*.dart
alwaysApply: true
---

# App Store / Play Store Compliance (Always)

Baseline checks that cause real rejections/removals if skipped. Treat these as part of the [[sdlc-ai-development-lifecycle]] security-review step whenever a change touches permissions, tracking, accounts, or payments.

## Privacy policy + data disclosure

- A privacy policy URL must be set in both store listings and reachable from in-app (e.g. Settings/About) before any release that collects data.
- Keep Google Play's **Data Safety** section and Apple's **App Privacy ("nutrition label")** answers in sync with what the app actually collects/sends (analytics, crash reporting, ad SDKs, third-party integrations from [[sdlc-ai-development-lifecycle]]) — update both whenever a new SDK or data field is added, not just at first submission.
- Never collect more data than the declared purpose requires; don't request a permission "just in case" for a future feature.

## Permissions

- Request permissions **just-in-time** (when the feature needing them is used), not all at app launch.
- Show an in-app rationale **before** the OS permission dialog for any non-obvious permission (location, camera, mic, contacts, notifications).
- Android: only declare permissions in `AndroidManifest.xml` that are actually used — unused permissions are a common review flag. iOS: every permission has a non-empty, specific `Info.plist` usage-description string (e.g. `NSCameraUsageDescription`) explaining *why*, not a generic placeholder.
- Handle permission **denial** and **"don't ask again"/permanently denied** gracefully — never leave the user stuck with a dead button; provide a path to Settings.

## Tracking + ads (iOS ATT / Google policy)

- iOS: if the app tracks users across apps/websites for advertising (or uses an SDK that does), request **App Tracking Transparency** (`AppTrackingTransparency`) before doing so, and function correctly when the user denies it (no broken flows, no covert fallback tracking).
- Any ad SDK integration follows the same third-party-integration review as [[sdlc-ai-development-lifecycle]] (data received, purpose, disclosure).
- Don't implement fingerprinting or other tracking workarounds to bypass a user's tracking opt-out.

## Account + data deletion

- If the app supports account creation, it must offer **in-app account deletion** (not just "contact support") per current Play/App Store requirements, and the deletion must actually remove/anonymize the user's data server-side within the stated timeframe.
- Play Store additionally requires a web-accessible data-deletion path if the account can also be created outside the app.

## Auth + sign-in

- If any third-party/social login is offered, Apple requires an equivalent **Sign in with Apple** option on iOS in most cases (native/social login parity rule) — check before shipping social login.
- Guest/skippable browsing should be offered where the app's core content doesn't strictly require an account (reviewers commonly reject hard account walls for content-browsing apps).

## In-app purchases + payments

- Digital goods/content/subscriptions consumed within the app must use the platform's IAP (StoreKit / Play Billing) — external payment links for digital content are restricted on both stores (physical goods/services are generally exempt).
- Subscription terms (price, duration, auto-renewal, cancellation instructions) must be clearly disclosed before purchase; provide an in-app path to manage/cancel or link to the platform's subscription management.
- Restore-purchases flow must exist wherever paid unlocks are non-consumable/subscription-based.

## Content + metadata

- No placeholder/test content, broken links, or crash-prone flows in the build submitted for review — reviewers test the happy path immediately.
- Screenshots/description in store listings must reflect actual current app behavior; keep them updated across the release checklist in [[production-scale-stability]].
- Target SDK/min OS version must stay within each store's current minimum requirement window (Play Store enforces a rolling `targetSdkVersion` minimum yearly) — track this as a recurring maintenance item, not a one-time setup task.

## Crash + stability gate

- A build with reproducible crashes on core flows should not be submitted — ties into the release checklist in [[production-scale-stability]] and error handling in [[error-handling-contracts]].
