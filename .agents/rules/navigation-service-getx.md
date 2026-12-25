---
trigger: always_on
---

---
description: Navigation Service abstraction rules for GetX routing (no scattered Get.to* calls)
globs: lib/**/*.dart
alwaysApply: true
---

# Navigation Service (GetX) (Always)

## Why an abstraction

- Controllers must never call `Get.toNamed`/`Get.to`/`Get.back`/`Get.offAll*` directly. They call a **`NavigationService`** (`core/navigation/navigation_service.dart`), which wraps GetX navigation.
- This keeps navigation testable (mock the service in controller unit tests), keeps redirect/guard logic in one place, and prevents `BuildContext`/GetX navigation leaking into business logic.

## Contract

- `NavigationService` exposes intent-based methods, not raw route strings scattered everywhere:
  - `toNamed(String route, {dynamic arguments, Map<String, String>? parameters})`
  - `offNamed(...)`, `offAllNamed(...)`, `back({dynamic result})`
  - Feature-specific helpers when a flow is reused often (e.g. `goToLogin({String? redirectTo})`, `goToHome()`).
- Route name constants live in `core/routes/app_routes.dart`; nothing outside `core/routes` and `NavigationService` should hardcode a route string.
- `NavigationService` is provided via `Get.put(NavigationService(), permanent: true)` at app start (or injected via a root `Binding`), and consumed through `Get.find<NavigationService>()` — never re-instantiated inside a feature.

## Safety rules

- Every navigation call guards against double-navigation (rapid double-tap, duplicate emitted controller state) — see [[flutter-async-lifecycle-safety]].
- Auth-gated navigation goes through `NavigationService` + a `GetMiddleware`, with a single consistent return path after login (see [[routing-deeplinks-safety]]).
- Back navigation during a critical in-flight flow (checkout, submit) must be intercepted (`PopScope`/`WillPopScope`) and confirmed, not silently allowed to abandon state — this includes iOS edge-swipe-back, which is enabled by default per [[ios-swipe-back-navigation]] and must be intercepted the same way as a tapped back button, not bypassed.
- Unknown/invalid deeplink params are validated **before** calling `NavigationService`; never forward raw unsanitized deeplink data into a route argument that's rendered or sent to an API without validation.
- Logging: navigation events (screen name, source) can be logged for analytics/breadcrumbs, but never with PII, tokens, or full argument payloads (see [[production-security-logging]]).

## Testing

- `NavigationService` itself should be thin enough to fake/mock in controller tests, so controller unit tests never depend on a real `GetMaterialApp`/widget tree.
