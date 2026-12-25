---
trigger: always_on
---

---
description: Tests are written with every implementation and updated with every change — not deferred
alwaysApply: true
---

# Testing Strategy (Always)

## Core rule: tests ship with the change, not after

- Every new controller/repository/service method and every new/changed critical UI state gets a test **in the same change**, not deferred to a follow-up. A feature/fix is not "done" without its tests, per the completion check in [[sdlc-ai-development-lifecycle]].
- When an existing implementation is modified, its existing test(s) must be updated in the same change if behavior changed — a passing-but-stale test that no longer reflects real behavior is treated as a bug.
- If a change breaks an existing test, fix the implementation or update the test deliberately (never delete/skip a test just to make CI green without understanding why it failed).

## What to test, by layer (maps to [[architecture-getx-mvc]])

- **Controllers** (`GetxController`): unit test state transitions — loading → success/empty/error, guarded double-submit behavior (see [[flutter-async-lifecycle-safety]]), and that navigation/side-effects are called through the mocked [[navigation-service-getx]]/`AnalyticsService` (from [[crashlytics-analytics-setup]]), not left unverified.
- **Repositories/services**: unit test success mapping, defensive JSON parsing per [[api-compat-offline-cache]] (missing/null/extra fields), and error mapping into typed failures per [[error-handling-contracts]].
- **Views/widgets**: widget tests for critical states — loading (loader type per [[loaders-placeholders-buttons]]), empty, error, and success rendering; button-loading + touch-block behavior for any screen with an async primary action; RTL rendering per [[rtl-ltr-support]] for any screen with direction-sensitive layout, at least for one representative screen per shared component.
- **Common widgets** (`lib/widget/**`): each new/changed common widget (per [[common-ui-components]] and [[common-widgets-guidelines]]) gets a widget test for its default state and its error/empty/loading variants where applicable.
- **Navigation/routing**: test unknown-route fallback and auth-redirect behavior when [[routing-deeplinks-safety]] middleware logic changes.

## Mocking + isolation

- Controllers are tested with mocked repositories/services and a mocked `NavigationService` — never a real `GetMaterialApp`/network call in a unit test.
- Use dependency injection via `Bindings`/constructor params (already required by [[architecture-getx-mvc]]) so tests can substitute fakes without reaching into `Get.find` globally where avoidable.

## Coverage expectations

- New business logic (controllers, repositories) should not merge with **zero** tests; there's no fixed % target, but "core happy path + at least one failure path" is the minimum bar per unit under test.
- Regression fixes must include a test that reproduces the original bug (red before the fix, green after) so it can't silently regress again.

## CI enforcement

- The test suite runs in CI per [[github-workflow-rules]]; a PR that adds/changes logic without corresponding test changes should be flagged in review, not waved through because "it's a small change."

## Keeping tests current

- When refactoring (no behavior change), tests should still pass unmodified; if a refactor forces test changes, that's a signal the test was coupled to implementation details rather than behavior — prefer behavior-focused assertions.
- Delete tests only when the feature/code they cover is actually removed, not to silence a failure.
