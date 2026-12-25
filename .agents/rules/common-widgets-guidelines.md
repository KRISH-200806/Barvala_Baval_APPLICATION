---
trigger: always_on
---

---
description: Reusable/common widget rules (stateless, accessible, theme-safe, no business logic)
alwaysApply: true
---

# Common Widgets Rules (Always)

## Purpose + boundaries

- Common widgets in `lib/widget/**` are **pure UI**: no HTTP/storage calls, no repository access.
- Avoid embedding feature/business rules inside common widgets; keep them reusable across features.
- GetX interaction (`Obx`/`GetBuilder`/`Get.find`) belongs in **screens/feature views**, not inside common widgets. A common widget may accept a `Rx`/value + callback as parameters, but must not reach into `Get.find<SomeController>()` itself — that couples a reusable widget to a specific feature's controller.
- Any widget used by 2+ screens must live in `lib/widget/**` (or `lib/widget/<category>/`) — do not duplicate the same button/card/field markup per screen. See [[common-ui-components]] for the mandatory catalog (AppBar, status bar, bottom button bar) and [[flutter-design-system-consistency]] for theme/dark-light rules.

## Stateless-first + performance

- Default to `StatelessWidget`; use `StatefulWidget` only for local UI-only state (controller/animation/focus).
- Make constructors `const` when possible; keep parameters `final`.
- Avoid heavy work in `build()`; precompute outside or pass in ready-to-render values.

## Theming + sizing

- No hardcoded colors; use `Theme.of(context)` / `ColorScheme` / your custom theme extensions.
- Avoid fixed pixel sizes that break on small screens; prefer responsive constraints (`ScreenUtil` only where already used).
- Respect text scaling unless the product explicitly requires disabling it.

## Accessibility + localization

- No hardcoded user-facing strings; accept text via parameters or use `AppLocalizations`.
- Provide semantics for icon-only buttons and tappable images (`Semantics`, `Tooltip` where appropriate).
- Ensure tap targets are at least ~48dp and components work with keyboard/focus navigation.

## UX states consistency

- Components that load remote images/data must expose:
  - **loading** UI
  - **error** UI
  - optional **empty** UI
- Don’t crash on null/empty inputs; fail gracefully with safe defaults.

## Testing expectations

- Critical common widgets should be easy to widget-test: deterministic rendering, injectable dependencies, stable keys only when needed.
