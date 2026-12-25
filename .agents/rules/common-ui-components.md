---
trigger: always_on
---

---
description: Mandatory shared UI components — CommonAppBar, status bar, bottom button bar, and other screen-level chrome
globs: lib/**/*.dart
alwaysApply: true
---

# Common UI Components (Always)

Every screen must be built from these shared components instead of re-implementing app-bar/status-bar/bottom-bar markup per screen. All of them are pure UI (see [[common-widgets-guidelines]]) and theme-driven (see [[flutter-design-system-consistency]]).

## CommonAppBar (`lib/widget/app_bar/common_app_bar.dart`)

- One `CommonAppBar` widget (implementing `PreferredSizeWidget`) used by every screen with an app bar; no screen builds its own `AppBar` inline.
- Parameters: `title` (String, already localized by caller), optional `leading`/`onBackPressed` override, `actions` (`List<Widget>`), `centerTitle`, `showBackButton` (bool), `backgroundColor`/`elevation` sourced from theme unless explicitly overridden for a one-off screen (rare, must be justified).
- Back button behavior must go through [[navigation-service-getx]] (`NavigationService.back()`), not a raw `Get.back()`/`Navigator.pop()` inline, so critical in-flight flows can intercept it.
- Title text must respect text scaling and truncate with ellipsis rather than overflow (see [[localization-accessibility]]).
- Icon-only actions require `Tooltip`/`Semantics` per [[common-widgets-guidelines]].

## Status bar (`lib/core/theme/status_bar_style.dart` or equivalent)

- Status bar icon brightness/background is derived from the **current theme** (light/dark), never hardcoded per screen — use `SystemChrome.setSystemUIOverlayStyle` driven by `Theme.of(context).brightness` (or the app's theme controller) at the app/root level and on theme change, not scattered per-screen calls.
- If a specific screen genuinely needs a different status bar treatment (e.g. full-bleed image header), wrap it in a single shared helper (e.g. `StatusBarStyle.overlay(...)`) instead of inlining `SystemChrome` calls in the screen.
- Restore the default status bar style on screen `dispose`/when leaving the screen — never leave a stale override active on other screens.

## Bottom button bar (`lib/widget/bottom_bar/common_bottom_button_bar.dart`)

- One `CommonBottomButtonBar` for the "primary action pinned to bottom" pattern (checkout, save, continue flows) used across screens instead of ad hoc `Column` + `SafeArea` + `ElevatedButton` per screen.
- Must handle: safe-area padding, keyboard-avoidance (does not get pushed offscreen or overlap the keyboard), a loading state on the primary action (disable + in-button spinner while in-flight, plus full-screen touch blocking — see [[loaders-placeholders-buttons]] and controller `isSubmitting` in [[flutter-async-lifecycle-safety]]), and an optional secondary/text action.
- Button label/enabled-state comes from the screen's controller via parameters/`Rx`, never hardcoded per screen copy-paste.
- Follows the same primary/secondary/destructive button styling contract as [[flutter-design-system-consistency]].

## Bottom navigation bar (if applicable)

- One shared `CommonBottomNavBar` if the app uses tab-style navigation; tab switches go through [[navigation-service-getx]] or a dedicated nav controller (`Get.find<NavController>()`), not raw `setState` on an `IndexedStack` scattered per usage.

## General catalog expectations

- Before adding a new one-off widget for buttons, text fields, cards, chips, dialogs, bottom sheets, snackbars/toasts, loaders, or empty/error states — check `lib/widget/**` first. Extend an existing common widget's parameters rather than forking a near-duplicate.
- Common dialogs/bottom sheets/snackbars must be triggered through a single helper (e.g. `AppDialogs.show*`, `AppSnackbar.show*`) so styling, animation, and dismiss behavior stay consistent app-wide.
- Any new common component added to `lib/widget/**` must ship with: theme-driven styling (light + dark, see [[flutter-design-system-consistency]]), localization-ready text parameters, and at least a minimal widget test for its default + error/empty states where applicable.
