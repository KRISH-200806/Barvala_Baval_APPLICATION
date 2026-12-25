---
trigger: always_on
---

---
description: RTL + LTR layout support rules — direction-agnostic UI, no hardcoded left/right
globs: lib/**/*.dart
alwaysApply: true
---

# RTL + LTR UI Support (Always)

## Core rule

- Every screen/widget must render correctly in both LTR (e.g. English) and RTL (e.g. Arabic, Hebrew, Urdu) locales without layout breakage, mirrored icon confusion, or clipped text.
- `MaterialApp`/`GetMaterialApp` locale drives `Directionality` automatically via `AppLocalizations`/`locale` — never hardcode `Directionality(textDirection: TextDirection.ltr)` around app content to force one direction unless that specific widget must never mirror (e.g. a fixed-orientation logo/brand mark), and that exception is explicit and commented why.

## Layout rules (direction-agnostic by default)

- Prefer direction-aware widgets/properties over left/right-specific ones:
  - `EdgeInsetsDirectional` instead of `EdgeInsets` with explicit `left`/`right` for anything that should flip with direction.
  - `Alignment.startCenter/topStart` (`AlignmentDirectional`) instead of `Alignment.centerLeft`/`topLeft` where the intent is "start/end", not literally "left/right."
  - `Row`/`Flex`/`TextAlign.start`/`end` instead of hardcoded `TextAlign.left`.
  - `Positioned.directional` instead of `Positioned(left: ..., right: ...)` for direction-sensitive absolute positioning.
- Only use literal `left`/`right` when a value is genuinely direction-independent (e.g. mirrored image assets that shouldn't flip, or a design explicitly reviewed as non-mirroring).

## Icons + imagery

- Directional icons (back/forward arrows, chevrons, send, reply) must visually flip with direction — use Flutter's built-in direction-aware icons (`Icons.arrow_back` auto-mirrors under `Directionality`) rather than manually swapping icon assets per locale.
- Icons that must **not** flip (logos, most status/brand icons, numeric indicators) should be explicitly wrapped so they render identically in both directions — verify this doesn't accidentally happen to icons that *should* flip.
- Any custom-drawn icon/asset used for navigation intent should be checked in both directions before merging.

## Navigation + gestures

- iOS swipe-back per [[ios-swipe-back-navigation]] must gesture from the correct edge for the active direction (leading edge, not hardcoded left) — this is handled by the platform gesture recognizer under `Directionality`, but must be verified, not assumed, when custom transitions are involved.
- Bottom nav bar / tab order should follow reading direction (`start → end`), not a hardcoded left-to-right index list, unless the design intentionally fixes an order (e.g. a "Home" tab always first) — document that intent if so.

## Text + common components

- All strings render through localization per [[localization-accessibility]]; never assume Latin-script text metrics (line height, truncation point) — verify RTL scripts don't clip/overlap in [[common-ui-components]] (`CommonAppBar` title, `CommonBottomButtonBar` labels) and other shared widgets.
- Numbers, dates, and currency formatting follow locale rules (some RTL locales still render digits LTR) — use `intl` formatting, not manual string concatenation.

## Verification

- Any new screen/common widget must be visually verified in at least one RTL locale before merging, alongside the light/dark check in [[flutter-design-system-consistency]] and the small/large screen check in [[production-scale-stability]].
- Add this to the module plan's UI/design section per [[sdlc-ai-development-lifecycle]] when the screen has any direction-sensitive layout (most screens do).
