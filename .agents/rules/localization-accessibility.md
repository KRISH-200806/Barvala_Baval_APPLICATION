---
trigger: always_on
---

---
description: Localization + accessibility rules for production UI
globs: lib/**/*.dart
alwaysApply: false
---

# Localization + Accessibility

## No direct/hardcoded strings — ever

- **Every** user-facing string goes through `AppLocalizations`/ARB — no exceptions for "just a quick label," placeholder text, loader copy, snackbar/toast/dialog text, empty-state copy, validation error messages, or debug-looking strings that end up user-visible.
- This applies inside common widgets too (see [[common-widgets-guidelines]], [[common-ui-components]], [[loaders-placeholders-buttons]]): a shared widget accepts localized text via parameters/callback, it never embeds an English literal "just for now."
- A literal `Text('...')` with a raw English/any-language string in a widget is treated as a defect to fix immediately, not a follow-up TODO.
- New strings are added to the base ARB file with a clear key + description as part of the same change that introduces them — never left as a hardcoded string "to localize later."

## Formatting

- Avoid string concatenation for sentences; use ICU placeholders/plurals so word order and pluralization work correctly across languages.
- Ensure long translations don't overflow (wrap, ellipsis, flexible layout) — some languages run 30-50% longer than English for the same meaning; verify with a long-string locale, not just English.
- Numbers, dates, currency use `intl` locale-aware formatting, not manual string building.

## Accessibility

- Add semantics for primary actions/icons that are not self-describing.
- Respect system text scaling by default; if disabled, require explicit product requirement.
- Direction-sensitive text/layout also follows [[rtl-ltr-support]] for RTL locales.
