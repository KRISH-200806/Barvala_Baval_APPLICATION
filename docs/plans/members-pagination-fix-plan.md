# Development Plan: Members Pagination & Flow Fix

## 1. Scope + Goal
Fix the Members (Sabhaya Parivar) directory flow matching the Business pagination fix:
- Pagination operates in chunks of 10 items (`pageSize = 10`).
- Lock `isLoadingMoreMembers.value = true` synchronously at the start of `loadMoreMembers` to eliminate race condition.
- Wrap `loadMoreMembers` in `try ... finally { isLoadingMoreMembers.value = false; }`.
- In `memberApi`, allow `loadMore` when `!hasMoreMembers.value` (remove `isLoadingMoreMembers.value` from the early exit check so it is not blocked by `loadMoreMembers` setting `isLoadingMoreMembers.value = true`).
- Implement Server Query Reconciliation in `memberApi` when `loadMore = true` and `next == null` or empty but `uniqueLoadedCount < count` to recover skipped items due to non-deterministic database ordering across pages.
- Correctly update `hasMoreMembers.value = false` when all records are loaded.
- Remove duplicate `_scrollController.addListener` from `SabhayaParivarScreen.onInit()`, retaining the single clean `NotificationListener<ScrollNotification>`.
- Ensure `NotificationListener` in `SabhayaParivarScreen` preserves `villageId` filter (`controller.selectedMemberVillageFilter.value`) during pagination.

## 2. Architecture Placement
- **Controller**:
  - `lib/app/controllers/home_controller.dart`:
    - In `loadMoreMembers`: Guard check, set `isLoadingMoreMembers.value = true`, call `memberApi`, reset in `finally`.
    - In `memberApi`: Only guard on `!hasMoreMembers.value` during `loadMore`, implement Server Query Reconciliation, and set `hasMoreMembers` accurately.
- **View**:
  - `lib/app/ui/pages/home/sabhaya_parivar_screen.dart`:
    - Remove duplicate `_scrollController.addListener` from `onInit()`.
    - Pass `villageId: controller.selectedMemberVillageFilter.value` in `NotificationListener<ScrollNotification>`.
- **Tests**:
  - Unit tests validating member pagination deduplication and reconciliation logic.

## 3. UI / Design Requirements
- Page size in UI is 10 items per page.
- Bottom loader (`PaginationBottomLoader` / `ShimmerUserCard`) displays smoothly while loading the next page without flicker or duplicate calls.
- Total count and grouped alphabetical list accurately display all members.

## 4. API & Logic Integration
- `profileApi`: Queries `page=$page&page_size=$pageSize`.
- On final page if items were skipped by server offset due to random DB order, automatically reconcile missing items into the list so the user receives all items without missing records.

## 5. Security & Stability Review
- No secrets or sensitive PII logged.
- Safe type casts and null checks throughout deduplication and reconciliation.
- Single in-flight guard prevents multiple parallel pagination calls.

