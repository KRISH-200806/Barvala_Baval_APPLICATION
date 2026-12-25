---
trigger: always_on
---

---
description: Architecture rule: GetX MVC structure (Model / View / Controller + Bindings + Services)
globs: lib/**/*.dart
alwaysApply: false
---

# Architecture (GetX MVC)

Use this layering (keep dependencies one-directional: `view → controller → repository/service → core`):

- `app/modules/<feature>/views/`: UI only (screens, tabs, sheets). No direct HTTP/storage calls, no business logic.
- `app/modules/<feature>/controllers/`: `GetxController` — holds Rx state, exposes methods the view calls, orchestrates use-cases. No `BuildContext`/widget code.
- `app/modules/<feature>/bindings/`: `Bindings` — wires controller + its dependencies (repository/service) via `Get.lazyPut`/`Get.put` for that route only.
- `app/data/models/`: plain data models (fromJson/toJson), no logic beyond mapping/validation.
- `app/data/repository/` (or `providers/`): app/domain-facing data APIs. Converts remote/local data to models. No GetX/UI imports.
- `core/`: cross-cutting (api client, routes, navigation service, themes, l10n, storage, utils). See [[architecture-getx-mvc]] siblings: [[getx-state-management-ui]], [[navigation-service-getx]].
- `widget/`: reusable UI components (see [[common-widgets-guidelines]], [[common-ui-components]]).

## Module folder shape

```
lib/app/modules/<feature>/
  bindings/<feature>_binding.dart
  controllers/<feature>_controller.dart
  views/<feature>_view.dart
  views/widgets/...            # feature-local widgets only used inside this module
```

## Rules

- **View → Controller only.** Views read state via `Obx`/`GetBuilder`/`GetX` and call controller methods; views never call repositories/services/API clients directly.
- **Controller → Repository/Service.** Controllers call repository/service methods; controllers never import UI widgets or `BuildContext`, and never call `Navigator`/`Get.to*` for anything except through the [[navigation-service-getx]] abstraction (so navigation stays testable/mockable).
- **Repository/Service → ApiClient/storage.** Returns typed models/results (no raw `Map` leakage into controllers).
- **Bindings own construction.** Controllers and their dependencies (repositories, services) are provided through a `Bindings` class tied to the `GetPage`, not created ad hoc inside a view (`Get.put` inline in `build()` is forbidden).
- Keep DTO/serialization close to the data layer; keep controller-facing models stable.
- One controller per feature/screen by default; split into sub-controllers only when a screen has genuinely independent sub-flows (e.g. a tab with its own lifecycle).

## GetX-only state management rule

- **Do not use `Bloc`/`Cubit`.** All app state lives in `GetxController` + reactive (`Rx`) fields, or `GetBuilder` with `update()` when full-rebuild-on-id semantics are preferred.
- Any legacy BLoC code being touched should be migrated to a controller as part of that change, not extended in place.
- See [[getx-state-management-ui]] for UI-facing rules (Obx/GetBuilder usage, rebuild control, side-effects, lifecycle).

## File naming

- `snake_case.dart` only.
- Module files: `feature_controller.dart`, `feature_binding.dart`, `feature_view.dart`.
- Route names are constants in `core/routes/app_routes.dart`; pages are registered in `core/routes/app_pages.dart` (see [[navigation-service-getx]]).
