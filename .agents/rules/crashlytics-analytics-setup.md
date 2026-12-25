---
trigger: always_on
---

---
description: Prompt to add Crashlytics/Analytics when missing, before implementing unrelated changes
globs: lib/**/*.dart
alwaysApply: true
---

# Crash Reporting + Analytics Setup Gate (Always)

## Detection

- Before implementing **any** requested change, check whether the project already has crash reporting (e.g. Firebase Crashlytics / Sentry) and analytics (e.g. Firebase Analytics / another analytics SDK) wired up (dependency in `pubspec.yaml` + actual initialization in app bootstrap, not just an unused dependency).
- This check applies regardless of what the user actually asked for — it is a standing gate, not something only triggered by a request that mentions crashes/analytics.

## If either is missing

- **Stop and ask the user first** (do not silently add or silently skip): tell them crash reporting and/or analytics is not set up, and ask whether to implement **both**, **just crash reporting**, **just analytics**, or **neither right now**.
- Do not bundle this decision silently into an unrelated feature PR — surface it as its own explicit question/step before continuing with the originally requested change.
- If the user declines, proceed with the original task and don't ask again in the same session; a future session/change should still re-check per the detection rule above (project state may have changed).

## If the user approves adding one/both

- Crashlytics (or the project's chosen crash tool): wire it at app bootstrap so uncaught Flutter errors (`FlutterError.onError`) and uncaught async/platform errors (`PlatformDispatcher.instance.onError` / `runZonedGuarded`) are both reported — a partial setup that only catches one is treated as incomplete.
- Analytics: wire the SDK at app bootstrap behind the same environment gating as [[production-security-logging]] (no PII/tokens in events), and route screen-view/event tracking through a single `AnalyticsService` (`Get.find<AnalyticsService>()`) rather than scattering raw SDK calls across features — same pattern as [[navigation-service-getx]].
- Respect store compliance when wiring either: update Play Data Safety / App Privacy answers and, if analytics/crash SDKs count as tracking, the iOS ATT flow — see [[store-compliance]].
- Record the addition (why, what data it sends) in the relevant module's plan under "Third-party integrations" per [[sdlc-ai-development-lifecycle]].

## Ongoing usage once set up

- New critical failure paths (auth failures, payment failures, repeated API failures) should get a breadcrumb/log through the crash tool, never a bare `print`/silent catch.
- Don't log PII, tokens, or full request/response payloads to either tool — same constraint as [[production-security-logging]].
