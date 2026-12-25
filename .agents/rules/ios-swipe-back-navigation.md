---
trigger: always_on
---

---
description: iOS left-edge swipe-to-go-back must work by default on every screen
globs: lib/**/*.dart
alwaysApply: true
---

# iOS Swipe-Back Navigation (Always)

## Default rule

- On iOS, the native **left-edge swipe-back gesture** must work on every screen that has a "back" concept, by default — no screen opts out unless there is an explicit, documented reason (see exceptions below).
- This must be true app-wide out of the box via the routing setup, not re-implemented per screen: `GetMaterialApp` pages should use a page transition that preserves the iOS swipe-back gesture (Cupertino-style transition on iOS, e.g. `GetPage(transition: Transition.cupertino, ...)` or the platform default transition, not a custom transition that swallows the edge-swipe gesture).
- Do not wrap screens in a bare `PageRouteBuilder`/custom transition that disables `CupertinoRouteTransitionMixin`'s gesture handling unless that screen is an explicit exception.

## Exceptions (must be explicit, not accidental)

- Screens that legitimately block back-swipe: in-progress payment/checkout step, multi-step forms with unsaved-data risk, full-screen camera/media capture, or any screen already covered by the in-flight-flow interception rule in [[navigation-service-getx]].
- When back-swipe is intentionally disabled, it must be paired with a visible in-UI back action (via [[common-ui-components]] `CommonAppBar`) so the user is never trapped with no way back.
- Disabling it must be a conscious choice recorded in the module's plan under Navigation (see [[sdlc-ai-development-lifecycle]]), not a side-effect of a custom page transition someone added for visual flair.

## Interaction with app-level gestures

- If the app also uses edge-swipe for something else (e.g. a side drawer), verify there's no gesture conflict with the native back-swipe on iOS; the back-swipe takes priority on any screen that has a real "back" destination.
- Verify swipe-back correctly triggers the same lifecycle/cleanup as a tapped back button (`onClose` on the controller, any `PopScope` confirmation for critical flows) — it must not bypass the guards described in [[navigation-service-getx]] and [[flutter-async-lifecycle-safety]].

## Verification

- Manually verify swipe-back on iOS for every new screen added to a stack-based flow, alongside the light/dark and small/large screen checks in [[production-scale-stability]].
