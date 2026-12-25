---
trigger: always_on
---

---
description: SDLC-to-AI development cycle — mandatory per-module development plan before implementation
globs: lib/**/*.dart
alwaysApply: true
---

# SDLC → AI-Based Development Cycle (Always)

Purpose: before writing code for a new module/feature (or a non-trivial change to an existing one), produce a **development plan** so design, integration, validation, packages, and security are decided up front — not discovered mid-implementation. This applies whether the plan author is a human developer or an AI agent (Claude Code) acting on their behalf.

## When a plan is required

- New module/feature/screen flow.
- Any change touching: new API integration, new third-party SDK, new permission (camera/location/notifications/biometrics), payment/auth flows, or data model changes affecting persisted/cached data.
- Skip the full plan only for trivial fixes (copy tweak, style fix, small bug fix with no new integration/surface) — still note the "why" per [[commit-message-conventions]].

## Where the plan lives

- `docs/plans/<module-name>-plan.md` in the repo (or the project's existing planning doc location if one already exists — reuse it, don't fork a second system).
- Keep it short and actionable: a checklist-style plan, not a design essay. Update it as decisions change; don't let it drift stale once work starts.

## Required sections of a module development plan

1. **Scope + goal** — what this module does, in 2-3 sentences, and what's explicitly out of scope.
2. **Architecture placement** — which layer(s) it touches per [[architecture-getx-mvc]]: views, controller(s), binding, repository/service, models. Name the files that will be created/changed.
3. **UI / design** — screens/states needed (loading/success/empty/error per [[getx-state-management-ui]] and [[ux-user-experience]]); which common components from [[common-ui-components]] and [[common-widgets-guidelines]] are reused vs. any new common widget required; loader type per [[loaders-placeholders-buttons]]; light/dark theme impact per [[flutter-design-system-consistency]]; RTL/LTR impact per [[rtl-ltr-support]]; localization strings needed per [[localization-accessibility]]; swipe-back behavior per [[ios-swipe-back-navigation]] if the screen is an exception.
4. **API implementation** — endpoints consumed/added (method, path, request/response shape), error mapping into typed failures per [[error-handling-contracts]], caching/offline behavior per [[api-compat-offline-cache]], and where it sits in [[networking-api-client]] (auth headers, retry/timeout policy).
5. **Third-party integrations** — every third-party SDK/service used (analytics, payments, maps, push, social login, etc.): why it's needed, what data it receives, and its own privacy/ToS implications. Prefer an existing integrated SDK over adding a new one for overlapping functionality.
6. **Packages / dependencies** — new `pubspec.yaml` packages required, with: why an existing dependency can't do this, license check (no GPL/AGPL-style copyleft in a proprietary app without sign-off), maintenance health (actively maintained, no known critical CVEs), and pinned version strategy.
7. **Validations** — input validation rules (client-side field validation per [[ux-user-experience]]) and server-contract validation (defensive JSON parsing per [[api-compat-offline-cache]]); list every field that needs a validation rule, not just "validate inputs."
8. **Security review** — run through [[production-security-logging]] and [[error-handling-contracts]] explicitly:
   - What sensitive data (PII, tokens, payment info, health data) does this module touch, transmit, or store?
   - Is anything new logged? Confirm no tokens/PII/secrets ever hit logs, even in dev builds that could leak.
   - New permissions requested — minimum necessary, with a clear in-app rationale shown before the OS prompt.
   - Any new stored data — encrypted at rest if sensitive (secure storage vs plain shared prefs); TLS-only network calls; no secrets hardcoded (see [[production-security-logging]] secrets section).
   - Auth/authorization: does this module need a permission/role check server-side too, not just hidden in the UI?
   - Does this module trigger a store-compliance concern (new permission, tracking/ad SDK, account/data collection, IAP)? Check [[store-compliance]].
9. **Navigation** — new routes added to `app_routes.dart`/`app_pages.dart`, middleware/guards needed, and how it's reached via [[navigation-service-getx]] (deeplink support per [[routing-deeplinks-safety]] if applicable).
10. **Testing plan** — unit tests for controller/repository logic, widget tests for critical states, and manual verification steps per [[testing-strategy]] (slow network/offline per [[production-scale-stability]], light/dark, RTL/LTR, small/large screens).
11. **Rollout risk** — is this behind a flag? What's the fallback if the third-party integration/API is unavailable at runtime?
12. **Branch + PR** — branch name (`prefix/code-description` per [[github-workflow-rules]]) and which ticket/code it maps to.

## Execution rules

- Implementation should follow the plan's task breakdown as an actual task list (design → data/API → integration → validation → security pass → tests), not be done in one undifferentiated pass.
- Tests for each task are written/updated as that task lands, per [[testing-strategy]] — not batched at the end.
- If implementation reveals the plan was wrong (e.g. an endpoint doesn't support a needed field), update the plan doc — don't silently diverge.
- Before marking a module "done," re-check the plan's security, validation, and testing sections were actually implemented, not just designed.

## Output expectations (for an AI agent executing a plan)

- State which plan (file) is being followed at the start of the task.
- When implementation is complete, report back against each relevant plan section (design done, API done, validations done, security checks done, packages added) rather than a generic "implemented the feature" summary.
