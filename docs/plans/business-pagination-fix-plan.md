# Development Plan: Business Pagination & Flow Fix

## 1. Scope + Goal
Fix the Business directory flow so that:
- Pagination operates in chunks of 10 items (`pageSize = 10`), matching the user's specification.
- All businesses (currently 16 in total on the backend) are correctly loaded, deduplicated, and displayed without missing data or duplicate cards (fixing the issue where only 12 or 11 items were displayed).
- Remove double scroll listeners on `BusinessScreen` and prevent race conditions in `loadMoreBusinesses`.
- Fix search parameter mapping in `BusinessRepository` (`search` instead of `name`) so business name search works against the API.

## 2. Architecture Placement
- **Repository**:
  - `lib/app/data/apis/repository/business_repository.dart`: Keep `pageSize = 10` by default; map search query to `search` query parameter.
- **Controller**:
  - `lib/app/controllers/home_controller.dart`:
    - Lock `isLoadingMoreBusinesses.value = true` synchronously at start of `loadMoreBusinesses` to eliminate race condition.
    - Implement server reconciliation in `businessViewApi` when `loadMore = true` and `next == null` but `uniqueLoadedCount < response.count` (due to backend query lacking `ORDER BY`).
- **View**:
  - `lib/app/ui/pages/home/business_screen.dart`:
    - Remove duplicate `_scrollController.addListener` from `onInit()`; keep single clean `NotificationListener<ScrollNotification>`.
- **Tests**:
  - `test/unit/business_pagination_test.dart`: Unit tests validating pagination deduplication and reconciliation logic.

## 3. UI / Design Requirements
- Page size in UI is 10 items per page.
- Bottom loader (`PaginationBottomLoader` / `ShimmerBusinessCard`) displays smoothly while loading the next page.
- Header shows accurate count (`X Listings`) matching the total loaded items once all pages are fetched.

## 4. API & Logic Integration
- `advertisementApi`: Queries `page=$page&page_size=$pageSize`.
- On final page if items were skipped by server offset due to random DB order, automatically reconcile missing items into the list so the user receives all items without missing records.

## 5. Security & Stability Review
- No secrets or sensitive PII logged.
- Safe type casts and null checks throughout deduplication and reconciliation.
- Single in-flight guard prevents multiple parallel pagination calls.
