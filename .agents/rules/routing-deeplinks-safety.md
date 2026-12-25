---
trigger: always_on
---

---
description: Routing + deeplink safety rules (unknown routes, safe fallbacks)
alwaysApply: true
---

# Routing + Deeplinks Safety (Always)

- Routing is centralized via `GetMaterialApp` + `GetPage` list (`core/routes/app_pages.dart`) with named routes constants in `core/routes/app_routes.dart`. No ad-hoc `MaterialPageRoute`/`Navigator.push` in features.
- Always handle unknown routes/deeplinks with a safe fallback screen via `GetMaterialApp.unknownRoute` (no crash loops).
- Deeplink parsing must be defensive: validate params (`Get.parameters`/`Get.arguments`), handle missing/invalid values gracefully, never trust/inject them unsanitized into UI or requests.
- Navigation should be idempotent where possible: use `Get.offNamed`/`Get.offAllNamed` to avoid stacking duplicate routes on repeated events; guard rapid double-taps (see [[flutter-async-lifecycle-safety]]).
- Auth-gated routes must go through a single `GetMiddleware` (`redirect`) with one consistent redirect path (login → return-to-original-route), not per-screen ad-hoc checks.
- All route navigation — including deeplinks — must go through the [[navigation-service-getx]] abstraction, not direct `Get.to*` calls scattered across features, so redirect/guard logic stays in one place and is testable.
