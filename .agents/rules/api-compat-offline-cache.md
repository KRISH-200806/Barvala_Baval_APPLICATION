---
trigger: always_on
---

---
description: API compatibility + offline caching rules (no-crash parsing, SWR patterns)
alwaysApply: true
---

# API Compatibility + Offline Cache (Always)

## Backwards/forwards compatibility

- JSON parsing must be tolerant: missing fields, extra fields, nulls, type mismatches (fail safely).
- Avoid hard-crashing on unexpected payloads; map to validation/unknown failures with debug info.

## Caching / offline UX

- Prefer stale-while-revalidate for read-heavy screens:
  - Show cached data fast (if available)
  - Refresh in background
  - Show “updated”/error indicators without blanking the screen
- Cache invalidation must be explicit (TTL/versioning) to avoid stale bugs.
- For writes: define behavior offline (queue, block with message, or fail fast) and keep it consistent.