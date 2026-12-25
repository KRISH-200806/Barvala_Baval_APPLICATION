---
trigger: always_on
---

---
description: GetX production UI patterns (Stateless-first, rebuild control, side-effects, controller lifecycle)
alwaysApply: true
---

# GetX State Management (UI) (Always)

## Widget rules (Stateless-first)

- Default to **`StatelessWidget`** for screens/components; extend `GetView<T>`/`GetWidget<T>` when a view maps 1:1 to a controller already provided by a `Binding`.
- Only use `StatefulWidget` for **UI-only ephemeral state** (local controllers, focus, animations, scroll, tab), not app state.
- App state must live in the **controller** (`GetxController` + `Rx` fields) and be rendered by the view.

## Rebuild control (no jank)

- Use `Obx(() => ...)` scoped to the **smallest widget** that needs the reactive value; never wrap a whole screen in one `Obx`.
- Prefer multiple small `Obx`/`GetX` blocks over one large one, so unrelated state changes don't rebuild unrelated UI.
- Use `GetBuilder<T>(id: 'x')` with `update(['x'])` when you want explicit, non-reactive rebuild control instead of streams.
- Split large screens into small widgets so only the needed subtree rebuilds.
- Avoid nesting multiple `Obx`/`GetX` widgets that all rebuild on the same large state object; narrow each to a single field/getter.

## Side-effects (correct placement)

- **Never** trigger navigation, toasts, dialogs, analytics, or API calls inside `Obx`/`GetBuilder` builder callbacks.
- Trigger one-off side-effects from controller methods (called by button/handler), or from `ever`/`once`/`debounce`/`interval` **workers** on an `Rx` field defined in the controller's `onInit`.
- Keep listeners/workers idempotent (guard against duplicate fires) and dispose them in `onClose` if not auto-disposed with the controller.

## Events + lifecycle safety

- Don't kick off async work inside a widget's `build()`.
- Trigger initial data loads in the controller's `onInit()` (sync setup) or `onReady()` (post-first-frame, e.g. anything needing `context`-free navigation or animations).
- Dispose controllers, focus nodes, animation controllers, `TextEditingController`s, and stream subscriptions in the controller's `onClose()`.
- Bindings should use `Get.lazyPut(() => Controller())` (created on first use, disposed when route/dependents are gone) instead of `Get.put` unless the controller must exist immediately or outlive the route (e.g. app-level/session controllers via `Get.put(permanent: true)`).

## Error/loading/empty (must be explicit)

- Every feature controller should expose explicit reactive state for **loading**, **success/data**, **empty**, and **error** (e.g. an `Rx<ViewState>` enum or separate `RxBool isLoading` / `RxnString errorMessage` fields).
- UI must render each state with a user-friendly message; technical details go to logs only (see [[production-security-logging]]).
- Never leave a screen able to render "success" UI with stale/partial data while `isLoading` is true without an explicit loading affordance.
