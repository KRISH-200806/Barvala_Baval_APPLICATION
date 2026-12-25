---
trigger: always_on
---

---
description: Core rules for this Flutter app (quality, safety, perf)
alwaysApply: true
---

# Project AI Contract (Always)

- Make changes that **improve UX smoothness and stability** (no regressions).
- Prefer **simple, readable code** over clever abstractions.
- Keep changes **small and well-scoped**; avoid unrelated refactors.
- **No breaking public APIs** unless explicitly requested.
- **Architecture**: **GetX MVC only** — View / Controller / Binding + Repository/Service layers. See [[architecture-getx-mvc]].
- **State management**: use **GetX (`GetxController` + `Rx`)** only (no `Bloc`/`Cubit`). See [[getx-state-management-ui]].
- **Before starting a module/feature**, produce a short development plan (design, API/integration, validations, packages, security) per [[sdlc-ai-development-lifecycle]].
- **Before touching unrelated code**, check crash/analytics setup gate per [[crashlytics-analytics-setup]] if it hasn't been resolved for this project yet.
- **Never commit secrets** (tokens, `.env` contents, credentials). If a change touches `.env`, avoid pasting values.
- When you change runtime behavior, update/verify: routing ([[navigation-service-getx]], [[ios-swipe-back-navigation]]), error states, loading/placeholder states ([[loaders-placeholders-buttons]]), and empty states.
- All UI text goes through localization ([[localization-accessibility]]); verify RTL per [[rtl-ltr-support]] when layout is direction-sensitive.
- **Tests ship with the change** per [[testing-strategy]] — new/changed logic and critical UI states get tests in the same change.
- Branch naming and PR/commit conventions follow [[github-workflow-rules]] and [[commit-message-conventions]].
- After edits, run targeted checks when possible: `flutter analyze`, relevant tests, and/or a minimal run path.

## Output expectations

- Provide a short summary of what changed and where (files).
- Call out any trade-offs and how to validate.
