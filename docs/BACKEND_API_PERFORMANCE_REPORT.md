# Sabhaya Parivar: Backend API Performance and Contract Report

- **Audience:** Backend team
- **Prepared from:** A full read of the Flutter client (`feat/SABHAYAPAR-29`, app version 1.10.7+17), December 2026
- **Base URL:** `https://prod.sabhayaparivar.com/api/` (overridable with `BASE_URL` in `.env`)
- **Target load:** Up to 1,500 concurrent users

## 1. Read this first

This report comes from reading the mobile app's code. It shows how the app calls each endpoint, how often, and which backend behavior forces workarounds in the app.

**No live response times were measured.** Most endpoints need a member token, and this audit did not log in to production. Section 6 gives a script to measure every endpoint. Please run it against staging and production, and fill in the "Measured p95" column in Section 3.

The mobile team is fixing the client-side problems at the same time (timeouts, duplicate calls, request cancellation). After those fixes, the number of requests per session drops sharply. The backend items below are still needed: some client workarounds can only be removed after the backend fixes ship.

## 2. Summary of backend asks, by priority

| # | Priority | Ask | Endpoints | Why it matters |
|---|---|---|---|---|
| B1 | P0 | Make list ordering deterministic: add a unique tiebreaker such as `id` to every `ORDER BY` | `GET members/`, `GET business/` | Pages overlap and skip rows today. To recover the missing rows, the app downloads the **entire table** in one call. |
| B2 | P0 | Enforce a maximum `page_size` (suggest 50) | All paginated endpoints | The app sends `page_size=<total count>`. With 1,500 users this is a full-table dump per scroll. |
| B3 | P0 | Respond within the SLO in Section 5, or fail fast | All | The app's main HTTP client had no timeout. A slow response froze screens until the app was killed. |
| B4 | P1 | Paginate admin lists | `members/pending-approvals/`, `business/pending-list/`, `events/announcements/`, `business/reports/` | These return everything in one response and are loaded on every visit to the admin Settings tab. |
| B5 | P1 | Add indexes for search and filters | `members/?name=`, `business/?search=&business=&village=` | `icontains` style search on a growing table becomes a full scan. |
| B6 | P1 | Cache rarely changing data (server cache plus `Cache-Control` or `ETag`) | `geography/*`, `business/category/`, `business/subcategory/{id}/`, `members/unique-registered-locations/`, `members/version-control/` | These are called many times per session and change rarely. |
| B7 | P1 | Make write endpoints idempotent | `members/register/`, `business/create/`, `members/approve/`, `business/approve-decline/`, `business/report/`, `members/onesignal/` | The retry layer in the app can resend a POST after a timeout. That can create duplicates. |
| B8 | P1 | One clear auth-error contract, and a working token refresh | All authenticated endpoints | The app guesses session expiry from 18 text keywords in error bodies. It also handles a custom `ResponseCode: 9`. |
| B9 | P2 | Merge `members/profile/completion/` into `members/profile/` | Profile | The two are always called together. That is two round trips where one would do. |
| B10 | P2 | Serve thumbnails for list images | Member profile images, business banners and profiles | Lists download full-size photos for 40–60 px avatars. |
| B11 | P2 | Turn on gzip or brotli for JSON | All | List payloads compress about 5–10x. |
| B12 | P2 | Capacity plan for 1,500 concurrent users | Infrastructure | See Section 7. |

## 3. Endpoint inventory

"Calls per session" is the estimate for a normal member's cold start plus one visit to each tab, **before** the mobile fixes. The measured column is for the backend team to fill in.

| Method | Path | Used by (screen) | Calls per session (now) | Concern | Measured p95 |
|---|---|---|---|---|---|
| POST | `members/login/` | Sign In | 1 | Retried up to 3 times by the client on timeout. See B7. | |
| POST | `members/register/` | Sign Up | 1 | Not idempotent, and retried on timeout. See B7. | |
| POST | `members/forgot-password/` | Forgot Password, OTP resend | 1–3 | Rate-limit per email. | |
| POST | `members/verify-otp/` | Verification | 1 | Rate-limit per email. | |
| POST | `members/reset-password/` | Reset Password | 1 | | |
| POST | `members/logout/` | Settings | 1 | The app cannot finish logout if this call fails. This is being fixed on the client. Keep it fast and idempotent. | |
| DELETE | `members/delete-account/` | Settings, Delete Account | 1 | | |
| POST | `members/onesignal/` | Login, every Home build, app start | **3–10+** | The app calls it far too often. It must be a cheap upsert. See B7. | |
| GET | `members/version-control/?platform=&version_id=` | Splash, every Home tab visit | 2+ | Static data. Cache it. | |
| GET | `geography/district/` | Sign Up, Members screen, Update Profile | 1–3 | Static data. Cache it. | |
| GET | `geography/sub-district/?type=2&district_id=` | Sign Up, Update Profile | 1–3 | Static data. Cache it. | |
| GET | `geography/village/?type=3&sub_district_id=` | Sign Up, Update Profile | 1–3 | Static data. Cache it. | |
| GET | `members/profile/` | Splash, Home, Settings, My Business, View Profile, after every business create or update | **4–8** | Hottest endpoint. Check for N+1 queries on the nested `business_details`. | |
| GET | `members/profile/completion/` | Splash, Home, View Profile | 2–3 | Merge into `members/profile/`. See B9. | |
| GET | `members/?village=&name=&page=&page_size=` | Home, Members, Villages | 2–4, plus one per scroll page | **B1 and B2.** No stable order. The client sends `page_size=count` as a recovery. | |
| GET | `members/{id}/` | Member Details, Call button on a member card | 1 per tap | The Call button fetches the full member record only to read the phone number. | |
| POST | `members/block/` | Member card | rare | | |
| GET | `members/unique-registered-locations/` | Splash, Home, Business, Villages | 3–4 | Aggregation over all members. Cache it. See B6. | |
| GET | `members/pending-approvals/` | Admin: Settings tab, Pending Approval | 1 per Settings tab visit | Not paginated. See B4. | |
| PUT | `members/approve/` | Admin: Pending Approval | per action | Make it idempotent. See B7. | |
| GET | `business/?business=&village=&search=&page=&page_size=` | Home, Business, Member Details, View Profile | 2–4, plus one per scroll page | **B1 and B2.** | |
| GET | `business/category/` | Business, My Business | 1–2 | Static data. Cache it. | |
| GET | `business/subcategory/{id}/` | Business and My Business filters, Add Business | per category tap | Static data. Cache it. | |
| POST (multipart) | `business/create/` | Add Business | per action | Not idempotent. See B7. | |
| PUT (multipart) | `business/{id}/` | Edit Business | per action | | |
| DELETE | `business/{id}/delete/` | My Business | per action | | |
| GET | `business/advertisements/` | (endpoint defined, not used by the current screens) | 0 | | |
| GET | `business/pending-list/` | Admin: Settings tab, Business Approval | 1 per Settings tab visit | Not paginated. See B4. | |
| POST | `business/approve-decline/` | Admin: Business Approval | per action | Make it idempotent. See B7. | |
| POST | `business/report/` | Business card | per action | Make it idempotent. See B7. | |
| GET | `business/reports/?page=` | Admin | rare | | |
| GET | `events/announcements/` | Home (every visit), Announcements, admin Settings tab | **2–5** | Not paginated, and loaded on every Home visit. See B4 and B6. | |
| POST (multipart) | `events/announcements/create/` | Admin: Add Announcement | per action | | |
| PUT (multipart) | `events/announcements/{id}/` | Admin: Edit Announcement | per action | | |
| DELETE | `events/announcements/{id}/delete/` | Admin: Announcements | per action | | |
| POST | `members/refreshToken/` | Defined in the client, **never called** | 0 | See B8. | |

## 4. Details for each ask

### B1 (P0): Deterministic ordering on `members/` and `business/`

**Evidence in the app.** The client has this comment in two places (`lib/app/controllers/home_controller.dart`, around lines 1304 and 1531):

> Because backend /api/business/ query does not have deterministic ORDER BY, LIMIT 10 OFFSET 10 can return rows with duplicate IDs across pages ... fetch the complete pool (using pageSize: response.count) to recover the skipped items.

When rows share a sort value, for example the same village or the same `created_at`, PostgreSQL and MySQL can return them in any order. Page 2 then repeats rows from page 1 and skips others.

**Fix.**

```python
# Django REST Framework example
queryset = Member.objects.filter(...).order_by("village", "name", "id")      # "id" breaks ties
queryset = Business.objects.filter(...).order_by("-created_at", "id")
```

**Better fix for 1,500 users:** use cursor (keyset) pagination, such as DRF `CursorPagination` with `ordering = ("-created_at", "id")`. It stays fast at any depth, because there is no `OFFSET` scan and no `COUNT(*)` on each page.

**When this ships, tell the mobile team.** They will remove the "fetch everything" recovery call.

### B2 (P0): Cap `page_size`

The client sends `page_size=<count>`, so one request can return every member or every business. Enforce a cap on the server, whatever the client sends:

```python
class StandardPagination(PageNumberPagination):
    page_size = 20
    page_size_query_param = "page_size"
    max_page_size = 50
```

### B3 (P0): Response-time budget

The app's main client had **no timeout** (Dio defaults to no limit). A request that stalled on the server froze a screen's loading state until the app was killed. The client now gets explicit timeouts. Requests that exceed them are shown as errors. Please keep within the SLOs in Section 5.

Things to check on the server:

- **N+1 queries.** `members/profile/` and `members/` return nested business details. Use `select_related` and `prefetch_related`.
- **`COUNT(*)` on every page.** Paginated responses include `count`. On large filtered tables this costs a second full query per page. Cursor pagination (B1) removes it.
- **Absolute media URLs.** Build them in the serializer from a cached setting, not per row.
- **Gunicorn or uWSGI worker timeouts.** Return `503` quickly rather than letting requests queue for 60 seconds or more.

### B4 (P1): Paginate admin lists

`members/pending-approvals/`, `business/pending-list/` and `events/announcements/` return all rows. For an admin, each visit to the Settings tab calls all three, plus `members/profile/`. Add `page` and `page_size` as on `members/`. Return a light list shape: id, name, village, thumbnail and date. Keep full details on the detail endpoint.

`events/announcements/` is also loaded on every Home visit by every member. Add `Cache-Control: max-age=60` and `ETag`, or a server cache that is cleared on create, update or delete.

### B5 (P1): Indexes for search and filter

| Query | Suggested index |
|---|---|
| `members/?village=` | B-tree on `village` (or `village_id`) |
| `members/?name=` (matches name, surname and father name) | PostgreSQL `pg_trgm` GIN index on the searched columns, or a single `search_vector` column |
| `business/?business=&village=` | B-tree on `category_id`, `sub_category_id`, `village` |
| `business/?search=` | Trigram index on business name and owner name |
| Approval status filters | B-tree on `status` / `is_approved` |

Also check the search input:

- The client does **not** URL-encode `name` and `search` yet. The mobile fix is in progress. Until then, Gujarati text and `&` can reach the server broken.
- Decide whether search should match Gujarati and English names, and document it.

### B6 (P1): Cache rarely changing data

| Endpoint | Suggested cache |
|---|---|
| `geography/district/`, `geography/sub-district/`, `geography/village/` | `Cache-Control: public, max-age=86400` and `ETag` |
| `business/category/`, `business/subcategory/{id}/` | `max-age=3600` and `ETag`. Clear the cache on admin edit. |
| `members/unique-registered-locations/` | Server cache (Redis) for 5–10 minutes. Clear it when a member is approved. |
| `members/version-control/` | `max-age=600` |

The app already has an HTTP cache layer. It will honor these headers once the client moves all calls onto one HTTP client.

### B7 (P1): Idempotent writes

The app retries failed requests (`dio_smart_retry`: 3 retries after 1, 3 and 5 seconds), including POSTs. If the first attempt reached the server but the response was lost, a retry runs the action again.

- `members/register/`: return the existing pending record for the same email or mobile number, rather than an error or a duplicate.
- `business/create/`: accept an `Idempotency-Key` header and store it for 24 hours.
- `members/approve/` and `business/approve-decline/`: approving an already approved item should return `200` with the current state.
- `members/onesignal/`: make it an upsert. Return `200` when nothing changed.
- `business/report/`: one report per member per business.

The mobile team will also stop retrying non-idempotent methods.

### B8 (P1): Auth error contract and token refresh

The app detects an expired session today by:

1. any `401`;
2. a `403` whose body contains one of 18 phrases, such as "member does not exist", "token_not_valid", "signature has expired" or "user inactive or deleted";
3. a `200` body with `"ResponseCode": 9` on some endpoints.

This is fragile: a wording change on the server breaks logout. Please agree on one contract:

```json
HTTP 401
{ "status": false, "code": "token_expired", "message": "Session expired" }
```

Suggested codes: `token_expired`, `token_invalid`, `member_deleted`, `member_blocked`, `member_not_approved`.

- Return `401` only for authentication problems. Return `403` only for permission problems, with a `code`.
- Stop sending `ResponseCode: 9` with HTTP `200`.
- `members/refreshToken/` exists but the app never calls it. Agree on access-token and refresh-token lifetimes. Then the client can refresh quietly instead of logging the user out.
- `members/login/` should report "pending admin approval" with `code: "member_not_approved"`. The client currently matches on the message text.

### B9 (P2): Merge profile completion into profile

The app calls `members/profile/completion/` and `members/profile/` together at startup and on refresh. Add `completion_percentage` to the profile response, then retire the second endpoint.

### B10 (P2): Image thumbnails

Member avatars (about 48 px) and business banners in lists download the original uploads. Generate 128 px and 512 px variants on upload, for example with `django-imagekit` or a CDN transform. Return them as `profile_image_thumb` and `banner_thumb`. Serve `/media/` from a CDN, not from the app server.

### B11 (P2): Compression

Turn on gzip or brotli for `application/json` at the proxy (nginx: `gzip on; gzip_types application/json;`). List responses of members and businesses shrink about 5–10x.

## 5. Proposed response-time targets (SLO)

Measure at the server (p95), with the production database size.

| Endpoint class | p95 target | Hard limit (return 503) |
|---|---|---|
| Auth (`login`, `verify-otp`, `refreshToken`) | 300 ms | 10 s |
| `members/profile/` | 200 ms | 10 s |
| Paginated lists (`members/`, `business/`), page of 20 | 300 ms | 10 s |
| Search on lists | 500 ms | 10 s |
| Static data (`geography`, `category`, `version-control`) | 100 ms (cached) | 5 s |
| Writes (`approve`, `create`, `report`) | 500 ms | 15 s |
| Multipart uploads (business, announcement, profile) | 2 s | 60 s |

The client will use about 15 s connect and 20–30 s receive timeouts (60 s for uploads). A server limit below the client's limit gives the user a clear error rather than a spinner.

## 6. How to measure (please run and fill in Section 3)

Save this as a script. Run it with a real member token, then again with an admin token.

```bash
#!/usr/bin/env bash
# usage: BASE=https://prod.sabhayaparivar.com/api TOKEN=xxxxx ./api_latency.sh
set -euo pipefail
BASE="${BASE%/}"
H=(-H "Authorization: Bearer $TOKEN" -H "Accept-Language: en" -H "Accept-Encoding: gzip")
fmt='%{http_code}  dns=%{time_namelookup}s  tls=%{time_appconnect}s  ttfb=%{time_starttransfer}s  total=%{time_total}s  size=%{size_download}B\n'

for path in \
  "members/profile/" \
  "members/profile/completion/" \
  "members/?page=1&page_size=10" \
  "members/?page=5&page_size=10" \
  "members/?name=sabhaya&page=1&page_size=10" \
  "business/?page=1&page_size=10" \
  "business/?page=5&page_size=10" \
  "business/?search=shop&page=1&page_size=10" \
  "business/category/" \
  "members/unique-registered-locations/" \
  "events/announcements/" \
  "geography/district/" \
  "members/pending-approvals/" \
  "business/pending-list/" ; do
  for i in 1 2 3 4 5; do
    printf '%-48s ' "$path"
    curl -s -o /dev/null --compressed -w "$fmt" "${H[@]}" "$BASE/$path"
  done
done
```

For load, run a 1,500-user test with **k6** or **Locust**. Replay the cold-start sequence: login, profile, profile completion, members page 1, business page 1, unique locations, announcements, version control. Record p50, p95, p99 and the error rate for each endpoint.

## 7. Capacity notes for 1,500 concurrent users

- **Requests per user at cold start (current client):** about 11–14. Many are duplicates, such as `members/profile/` 2–3 times and `members/onesignal/` 2 or more times. **After the mobile fixes:** about 5–6.
- **Peak burst:** a push notification to everyone can bring about 1,500 cold starts within 1–2 minutes. That is about 20,000 requests today, or about 8,000 after the client fixes. Size app workers and database connections for this burst, not for the daily average.
- **Database connections:** use pgbouncer (or the equivalent) in transaction mode. Size the Gunicorn workers to the CPU count, and add more for I/O-bound views.
- **Rate limits:** apply per-user throttles (DRF `UserRateThrottle`) on `members/onesignal/`, `forgot-password`, `verify-otp` and `login`.
- **Observability:** log request duration per endpoint (for example `django-silk` on staging, plus APM such as Sentry Performance or New Relic in production). Send the p95 dashboard link to the mobile team.

## 8. Checklist for the backend team

- [ ] B1: Stable `ORDER BY ..., id` on `members/` and `business/`. Consider cursor pagination.
- [ ] B2: `max_page_size = 50` on every paginated endpoint.
- [ ] B3: Server timeouts below the client timeouts. Fix N+1 queries on profile and member lists.
- [ ] B4: Paginate the pending approvals, pending businesses, announcements and reports lists.
- [ ] B5: Indexes for village, category and status filters. Trigram indexes for search.
- [ ] B6: Cache headers and server cache for static data.
- [ ] B7: Idempotent register, create, approve, report and OneSignal endpoints.
- [ ] B8: One `401` and `code` contract. Remove `ResponseCode: 9`. Document token lifetimes for refresh.
- [ ] B9: `completion_percentage` inside `members/profile/`.
- [ ] B10: Thumbnails and a CDN for media.
- [ ] B11: gzip or brotli for JSON.
- [ ] Fill in "Measured p95" in Section 3, and share the 1,500-user load test results.

## 9. Member Business Filter Contract (`GET members/`)

The Members screen filter now sends business category filters on `GET members/`:

- Query params sent by the Flutter client:
  - `business`: selected `sub_category` ID if chosen, otherwise `category` ID (same convention as `GET business/?business=`).
  - `category`: selected main category ID (optional).
  - `sub_category`: selected sub-category ID (optional).
- Backend DRF filter example:

```python
category_id = request.query_params.get("category")
sub_category_id = request.query_params.get("sub_category")
business_id = request.query_params.get("business")

if sub_category_id:
    queryset = queryset.filter(businesses__sub_category_id=sub_category_id).distinct()
elif category_id:
    queryset = queryset.filter(businesses__category_id=category_id).distinct()
elif business_id:
    queryset = queryset.filter(
        Q(businesses__sub_category_id=business_id) | Q(businesses__category_id=business_id)
    ).distinct()
```

Until this backend filter ships, the mobile client automatically falls back to matching approved business listings (`GET business/?business=<id>`) by owner `user_id` / normalized phone number.
