---
trigger: always_on
---

---
description: Performance + smooth UX guardrails (jank prevention)
globs: lib/**/*.dart
alwaysApply: false
---

# Performance + UX (No Jank)

- Prefer `const` widgets and `const` `TextStyle`s where possible.
- Avoid heavy work in `build()` (parsing, sorting, JSON, image decoding).
- Debounce rapid events (search/typing/scroll listeners).
- For lists: avoid nested scrollables; use slivers for complex pages.
- Avoid `setState` at app-root; localize state to the smallest widget.
- Keep animations cheap: prefer implicit animations; avoid rebuilding large trees per tick.

## Rebuild + state performance (GetX)

- Scope `Obx`/`GetBuilder` to the smallest widget per [[getx-state-management-ui]] — a screen-wide `Obx` is the single most common source of avoidable jank in this codebase; treat it as a defect, not a style preference.
- Avoid `Get.find<Controller>()` calls inside `build()` in a tight loop (e.g. inside `itemBuilder`); resolve the controller once outside the builder callback.
- Don't recompute derived values (formatting, filtering, sorting) inside `build()`/`Obx` callbacks on every rebuild; cache derived values on the controller and update them only when source data changes.
- Prefer `GetBuilder(id: ...)` over `Obx` when a value changes very frequently but only a small, identifiable widget needs to react (finer-grained than stream-based rebuilds).

## Lists + large data

- Always use `ListView.builder`/`GridView.builder` (lazy) for dynamic-length lists — never `ListView(children: [...])` with a `.map()` over a large/unbounded collection.
- Paginate server-backed lists (infinite scroll or "load more"); never fetch/render an unbounded dataset in one call — see [[production-scale-stability]].
- Provide stable `key`s only where list items reorder/are removed (e.g. dismissible items); avoid unnecessary `GlobalKey` usage, which is comparatively expensive.
- Use `compute()`/isolates for expensive client-side work (large JSON transforms, heavy filtering/sorting over hundreds+ items) instead of blocking the UI thread — see [[production-scale-stability]].

## Images

- Use `cached_network_image` for remote images with placeholders + error widgets.
- Always provide: placeholder (shimmer/spinner per [[loaders-placeholders-buttons]]), error state, and size constraints.
- Request appropriately sized images (server-side resize params or `cacheWidth`/`cacheHeight` on `Image`) instead of downloading full-resolution images for small thumbnails/avatars.
- Avoid decoding large images synchronously on the main thread in tight loops (e.g. many avatars in a list) — rely on the image cache and lazy `ListView.builder` rather than pre-decoding everything up front.

## Startup + app size

- Keep app startup work minimal: defer non-critical SDK initialization (analytics, non-essential feature SDKs) until after first frame where safe, rather than blocking splash on everything.
- Avoid adding a new dependency (per [[sdlc-ai-development-lifecycle]] packages section) purely for a feature that a lighter-weight existing dependency could cover — extra packages increase app size and cold-start cost.

## Network + rendering coupling

- Don't block UI rendering on network calls; render the shell/skeleton immediately and stream/fill in data as it arrives (stale-while-revalidate per [[api-compat-offline-cache]]).
- Debounce/throttle search-as-you-type and scroll-triggered pagination requests to avoid firing a request per keystroke/scroll tick.

## Accessibility / UX

- Don't force `TextScaler.noScaling` unless product explicitly requires it; prefer respecting user font scaling.
- Use meaningful empty states (actionable) rather than blank screens.
- Keep error messages user-facing; log the technical details separately.

## Measuring, not guessing

- When a screen is suspected of jank, verify with Flutter DevTools (widget rebuild counts, frame timeline) before optimizing blindly; don't "optimize" code that isn't actually on a hot path.
- Treat any change under [[production-scale-stability]]'s release checklist (slow network, large lists, image-heavy screens) as the baseline verification for performance-sensitive changes.

