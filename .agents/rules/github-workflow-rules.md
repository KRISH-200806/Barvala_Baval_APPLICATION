---
trigger: always_on
---

---
description: GitHub workflow rules — branch naming, PRs, reviews, protections, CI gates
alwaysApply: true
---

# GitHub Workflow Rules (Always)

## Branch naming: `prefix/code-short-description`

- Format: `<prefix>/<code>-<short-kebab-description>`, e.g. `feat/PROJ-142-add-payment-screen`, `fix/PROJ-208-null-check-cart`.
- **Prefix** comes from the type of change being implemented (matches [[commit-message-conventions]] types):
  - `feat/` — new feature/module
  - `fix/` — bug fix
  - `refactor/` — refactor, no behavior change
  - `perf/` — performance improvement
  - `test/` — test-only changes
  - `docs/` — documentation only
  - `chore/` — tooling/deps/config
  - `hotfix/` — urgent production fix branched from a release/main tag
- **Code** is the ticket/issue identifier **entered by the user** (Jira/Linear/GitHub issue number, e.g. `PROJ-142`, `#208`). If the user gives no code, ask for one before branching rather than inventing a fake one; if the project genuinely has no ticket system, use `NA` explicitly (e.g. `fix/NA-typo-login-copy`) so its absence is visible, not silently dropped.
- Never branch directly off another feature branch unless explicitly requested; branch from the current `main`/`develop` per the project's trunk strategy.

## Pull requests

- One PR = one logical change; don't bundle unrelated fixes/features into the same PR.
- PR title follows the same convention as [[commit-message-conventions]] (`type(scope): summary`).
- PR description includes: what changed + why, screenshots/screen-recording for UI changes (light **and** dark mode per [[flutter-design-system-consistency]], and RTL if applicable per [[rtl-ltr-support]]), how it was tested (see [[testing-strategy]]), and any plan doc it fulfills per [[sdlc-ai-development-lifecycle]].
- Link the PR to its issue/ticket (the same `code` used in the branch name).
- Keep PRs reviewable: prefer smaller, focused PRs over one huge PR; split large modules into incremental PRs behind the module's plan task breakdown.

## Reviews + merging

- At least one approving review required before merge (solo-dev projects: a self-review checklist pass is still required — re-read your own diff before merging).
- Do not merge with failing CI (analyze/tests/build) — no `--no-verify`, no merging red pipelines "to fix later."
- Prefer **squash merge** into `main`/`develop` so history stays one-commit-per-PR and readable; keep the squash commit message meaningful (not "Merge pull request #x").
- Never force-push to shared branches (`main`, `develop`, release branches). Force-push is only acceptable on a personal feature branch the author owns, and only to clean up their own WIP history before review.
- Delete the feature branch after merge (keep the remote branch list clean).

## Protected branches + CI

- `main` (and `develop`/release branches if used) must be protected: no direct pushes, PR + passing CI required, at least one review required.
- CI must run, at minimum: `flutter analyze`, the test suite (see [[testing-strategy]]), and a build check. A red CI blocks merge — no exceptions without explicit maintainer override, and that override is logged in the PR, not silent.
- Secrets used in CI (API keys, signing certs) live in repo/CI secrets, never committed — ties into [[production-security-logging]].

## Commits within a PR

- Follow [[commit-message-conventions]] for every commit, not just the PR title.
- Avoid "fix typo"/"wip"/"address comments" noise commits in the final history when squash-merging is available; if merge (not squash) is used instead, keep commits meaningful since they persist.

## Issue hygiene

- Every non-trivial branch should map to an issue/ticket (the `code` in the branch name) so history is traceable from code back to requirement/plan.
- Close/link issues automatically via PR description keywords (`Closes #208`) where the platform supports it.
