---
trigger: always_on
---

---
description: Commit message conventions (clear, scoped, production-friendly)
alwaysApply: true
---

# Commit Message Conventions (Always)

## Format

- Use **Conventional Commits**:
  - `feat(scope): ...`
  - `fix(scope): ...`
  - `refactor(scope): ...`
  - `perf(scope): ...`
  - `test(scope): ...`
  - `docs(scope): ...`
  - `chore(scope): ...`
- Subject line:
  - Present tense, imperative (e.g., “add”, “fix”, “remove”)
  - ≤ 72 chars
  - No trailing period

## Content expectations

- Prefer describing **why** the change was made, not just what changed.
- Include the **scope** closest to the change (e.g., `networking`, `auth`, `l10n`, `routing`, `splash`).
- If behavior changed, add a short body with:
  - what user-visible behavior changed
  - how it was validated (e.g., `flutter analyze`, tests, manual flows)

## Safety

- Never include secrets, tokens, credentials, or PII in commit messages.

## Examples

- `fix(networking): gate Dio logging in prod`
- `refactor(architecture): split core barrel exports`
- `test(routing): add unknown-route widget test`
