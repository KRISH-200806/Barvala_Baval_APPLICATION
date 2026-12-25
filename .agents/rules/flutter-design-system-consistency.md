---
trigger: always_on
---

---
description: Design system consistency for Flutter UI components
globs: lib/**/*.dart
alwaysApply: true
---

# Flutter Design System Consistency (Always)

## Visual consistency

- Reuse existing common widgets before creating new visual patterns.
- Keep spacing/sizing consistent with shared dimensions/tokens in project utilities.
- Use theme-driven typography and color tokens; avoid ad-hoc style values.
- Keep border radius, elevation, and icon sizing consistent across similar components.

## Component behavior consistency

- Primary/secondary/destructive buttons should have consistent style and loading behavior.
- Inputs should use shared field components and consistent validation/error presentation.
- Empty/loading/error placeholders should follow the same tone and interaction model.
- Avoid one-off custom controls if a common widget can be extended safely.

## Responsiveness + readability

- Validate layout on small and large screens; avoid hardcoded widths that break.
- Prefer flexible layout primitives (`Expanded`, `Flexible`, constraints) over fixed pixels.
- Ensure long localized text wraps gracefully without clipping.

## Accessibility-aligned visuals

- Keep touch targets at least ~48dp for interactive elements.
- Preserve visible focus/pressed/disabled states for key controls.
- Ensure icon-only actions expose semantic labels or tooltips.

## Dark + light mode setup (required)

- Define **one** `AppColors`/`AppTheme` source of truth (`core/theme/app_colors.dart`, `core/theme/app_theme.dart`) with `ThemeData.light()` and `ThemeData.dark()` built from a shared `ColorScheme`/custom `ThemeExtension` — never two independently-drifting color lists.
- Every color used in UI comes from `Theme.of(context).colorScheme` / a custom `ThemeExtension` (e.g. `AppColors.of(context)`), never a raw `Color(0xFF...)` literal inside a screen or widget. If a new semantic color is needed (success/warning/info, etc.), add it to the shared theme extension for **both** light and dark, not just one.
- Theme mode is driven by `GetMaterialApp(themeMode: ..., theme: AppTheme.light, darkTheme: AppTheme.dark)`, switched via a single `ThemeController` (`Get.find<ThemeController>().changeThemeMode(...)` → `Get.changeThemeMode(...)`), and **persisted** (local storage) so the app respects the user's last choice on relaunch; default to `ThemeMode.system` when no preference is stored.
- Status bar / navigation bar system UI must update on theme change (see [[common-ui-components]] status bar section) — verify both light and dark look correct, especially icon contrast.
- Images/icons/illustrations that are theme-sensitive (e.g. logo variants) must switch with theme mode via the same `ThemeController`, not by checking `Theme.of(context).brightness` ad hoc in many places.
- New screens/components must be verified in **both** light and dark before merging — contrast, placeholder/skeleton colors, and shadows/elevation overlays included.
