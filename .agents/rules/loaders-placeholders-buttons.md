---
trigger: always_on
---

---
description: Loader type selection, placeholder rules, and button-loading touch-blocking behavior
globs: lib/**/*.dart
alwaysApply: true
---

# Loaders, Placeholders + Button Loading Behavior (Always)

## Loader types available

Common loading widgets must live in `lib/widget/loaders/**` (see [[common-widgets-guidelines]]) and cover at least:

- **Circular progress indicator** — small inline/in-button loading, indeterminate.
- **Linear progress bar** — top-of-screen or inline determinate/indeterminate progress (e.g. multi-step forms, upload/download progress).
- **Shimmer / skeleton placeholder** — full content-shaped loading for lists/cards/detail screens while data is fetched (preferred over a blank screen or a single spinner for content-heavy screens, per [[ux-user-experience]] and [[performance-ux]]).
- **Full-screen/blocking overlay loader** — for actions that must block the whole screen (rare; prefer scoping to the smallest area per the button-loading rule below).
- **Pull-to-refresh indicator** — for refresh-on-pull lists, distinct from initial-load loaders.

## Ask which loader to use — every time

- When implementing a new loading state, **do not default silently to one loader type**. Ask the user which loader fits the screen: shimmer/skeleton, circular spinner, linear progress bar, or another option — unless the module's plan (per [[sdlc-ai-development-lifecycle]]) already specifies it, or the project has an established convention for that exact screen type (e.g. "list screens always use shimmer") that the user has previously confirmed.
- Once chosen for a given pattern (e.g. "list screens use shimmer"), reuse that choice consistently for the same pattern rather than re-asking every single time the same pattern repeats — re-ask when the pattern is genuinely new (e.g. first time adding a multi-step upload flow).
- Record the chosen loader type in the module plan's UI/design section.

## Placeholders

- Every component that loads remote content (images, avatars, list items, charts) must show a **placeholder** before data arrives — never a blank/empty space:
  - Images: a placeholder image/icon + shimmer while loading, and a distinct broken-image placeholder on error (never just blank) — see [[performance-ux]] `cached_network_image` rule.
  - Lists/cards: skeleton placeholders matching the approximate shape of real content (avoid layout jump when real content arrives — same height/structure).
  - Empty states (no data, not loading): a dedicated empty placeholder with icon/illustration + message + action, distinct from the loading placeholder — never reuse a loading skeleton to represent "no data."
- Placeholder copy/labels go through localization per [[localization-accessibility]] — no hardcoded "Loading..." strings.
- Placeholders must be theme-aware (light/dark shimmer base/highlight colors) per [[flutter-design-system-consistency]].

## Button loading + touch-blocking behavior (required)

- Any button that triggers an async action (API call, heavy local operation) must show its loading state **inside the button itself** (e.g. replace label with a small circular indicator sized to the button, keep button dimensions stable — no layout shift).
- While that button is in its loading state:
  - The button itself must be disabled/non-tappable (no duplicate submissions from repeat taps).
  - **The rest of the screen must also be blocked from touch input** until the API call/operation completes (success or error) — wrap the screen (or the relevant section) with an input-blocking layer (e.g. `AbsorbPointer`/`IgnorePointer` combined with the visible in-button loader, or a transparent full-screen `GestureDetector`/`ModalBarrier` with no dimming if a dedicated overlay isn't desired) so no other action (navigation, another button, back-swipe) can be triggered mid-request.
  - This pairs with the in-flight guard rule in [[flutter-async-lifecycle-safety]] (`isSubmitting`/`isLoading` flag) — the flag drives both the button's visual state and the screen-level touch block from a single source of truth on the controller.
  - Back navigation (including iOS swipe-back per [[ios-swipe-back-navigation]]) must also be blocked or intercepted during this in-flight state for critical actions (payment/submit), consistent with [[navigation-service-getx]].
- Once the call resolves (success or error), immediately re-enable touch and clear the loading state — never leave the screen permanently blocked on an unhandled exception (always resolve the loading flag in a `finally`/equivalent).
- This behavior must be provided by the shared `CommonBottomButtonBar`/common button widgets in [[common-ui-components]] by default, not re-implemented per screen.
