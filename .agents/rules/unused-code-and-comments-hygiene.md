---
trigger: always_on
---

---
description: Remove unused code and keep comments concise and informative
alwaysApply: true
---

# Unused Code + Comment Hygiene (Always)

## Unused code

- Remove unused variables, functions, classes, imports, and dead branches.
- Do not keep commented-out code in committed files.
- If code is intentionally retained for near-term follow-up, replace it with a short TODO that includes clear intent.

## Comment style

- Add comments only when they provide useful context that code alone does not show.
- Keep comments concise and informative; avoid long 2-3 line narrative comments.
- Prefer short end-of-line comments or brief one-line comments when needed.
- Do not add obvious comments that restate the code.
