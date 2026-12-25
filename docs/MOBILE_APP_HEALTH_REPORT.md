# Sabhaya Parivar: Mobile App Health and Performance Report

- **Audience:** Mobile team (Flutter / GetX)
- **Scope:** Every screen, controller, repository and network path under `lib/` on branch `feat/SABHAYAPAR-29` (v1.10.7+17), December 2026
- **Companion document:** [BACKEND_API_PERFORMANCE_REPORT.md](BACKEND_API_PERFORMANCE_REPORT.md)

## 1. Executive summary

**Reported symptom.** When an admin or a member is logged in, a request that has not finished yet (no success and no failure) blocks the next API call, and the app appears to hang. Pagination shows the same behavior.

**Root cause.** Three defects combine to cause the hang:

1. **`ApiClient` has no timeouts.** Each call creates a new `Dio` with default `BaseOptions`. In Dio 5 a missing timeout means no limit, so a stalled request never completes ([api_client.dart:16](../lib/app/data/apis/api_client/api_client.dart#L16)).
2. **Each loading flag is a lock that drops new calls.** `memberApi` and `businessViewApi` `return` immediately while `isLoadingMembers` or `isLoadingBusiness` is `true` ([home_controller.dart:1249](../lib/app/controllers/home_controller.dart#L1249), [home_controller.dart:1458](../lib/app/controllers/home_controller.dart#L1458)). A refresh, a filter change or a search issued during a stuck request is thrown away without notice. The shimmer stays on screen indefinitely.
3. **Splash starts these same requests and stops waiting after 3 s** ([app_controller.dart:71-90](../lib/app/controllers/app_controller.dart#L71-L90)). `Future.timeout` stops the waiting, not the request. The flags stay `true`, so when Home opens, its own calls are ignored.

The admin flow has the same pattern. `SettingController` uses one `isApprovingUser` / `isApprovingBusiness` flag for every row ([setting_controller.dart:148](../lib/app/controllers/setting_controller.dart#L148), [setting_controller.dart:301](../lib/app/controllers/setting_controller.dart#L301)). If one approval stalls, every other Approve or Decline tap is ignored until the app restarts.

**Pagination defects.** These have the same root cause, plus:

- A failed page sets `hasMore = false` permanently.
- Page 2 can be fetched with a different query from page 1.
- A load-more for an old query can append its results to a new query's list.
- A "recovery" call downloads the whole table.

**About 1,500 concurrent users.** GetX runs on each phone, so 1,500 users do not load GetX itself. They load your **backend**. Each phone makes about 11–14 requests at cold start today, many of them duplicates. Reducing that to about 5–6, together with the backend fixes, gives the largest gain. Section 6 explains this in detail.

### Priority overview

| Priority | Meaning | Count |
|---|---|---|
| **P0** | Hangs, data leaks between users, security. Fix before the next release. | 10 |
| **P1** | Performance and pagination correctness. Fix within 2 sprints. | 14 |
| **P2** | Architecture and maintainability. Plan within the quarter. | 11 |
| **P3** | Hygiene. Fix when you touch the file. | 8 |

### Fix status (December 2026, uncommitted changes on `feat/SABHAYAPAR-29`)

| Item | Status | Notes |
|---|---|---|
| P0-1 to P0-10 | Fixed | P0-3: the constructor `onInit()` calls stay, but every request is now shared or skipped when fresh. P0-10: the push-ID wait is 2 s, not 0, because the ID is still useful at sign-up. P0-4: approve and decline remove the row at once and put it back if the call fails. A list reload no longer shows a row that is being processed or was just processed. |
| P1-1, P1-2, P1-6, P1-7, P1-8, P1-11, P1-12, P1-14 | Fixed | |
| P1-3 | Partly fixed | Every page now uses page 1's query, so lists no longer mix. Member search is still local over the loaded pages. Server search needs an agreed backend search contract (which fields `name=` matches). |
| P1-4 | Partly fixed | The full-list recovery call runs at most once per query. Remove it after backend B1. |
| P1-5 | Fixed differently | Tabs still rebuild, which keeps the switch animation. Repeat calls within 30–60 s are skipped or shared, and pull-to-refresh always fetches. |
| P1-9 | Fixed | A second tap during the phone lookup is ignored. The lookup only ran when the list had no phone number. |
| P1-10 | Mostly fixed | Filtering, sorting and grouping are precomputed. The count getters in the AppBar still scan the list (fine below a few thousand rows). |
| P1-13 | Fixed | Rows stay visible while reloading. On an error the list is still cleared, as before. |
| P2 | Not started | Only P2-1 is partly done (one shared `Dio` for `ApiClient`). Controller splitting and DI changes are larger refactors. |
| P3-1, P3-2, P3-5, P3-8 | Fixed | P3-8: Android uses `SystemNavigator.pop()`. iOS keeps `exit(0)`, because iOS has no other way to close. |
| P3-3, P3-4, P3-6, P3-7 | Not changed | P3-4 left alone: the backend may rely on `versioncode: '1'`. P3-7: new tests were added, but the two older tests in `test/unit/` still do not compile. |

New tests: `test/unit/home_controller_requests_test.dart`, `test/unit/token_interceptor_test.dart` and `test/unit/admin_approval_test.dart`.

## 2. P0: Fix before the next release

### P0-1: `ApiClient` has no timeouts and no shared connection pool

- **Where:** [api_client.dart:16](../lib/app/data/apis/api_client/api_client.dart#L16). Every repository call runs `ApiClient()`, which runs `Dio(BaseOptions(headers: ...))`. This happens at about 40 call sites in the controllers.
- **Effect:**
  - A stalled request never ends, so the screen loader spins indefinitely.
  - Each call opens a new `HttpClient`. That means a new TCP connection and TLS handshake for every request, which adds 100–300 ms on mobile networks.
  - The interceptors are rebuilt on every call.
- **Fix:** Keep one `Dio` for the whole app, with timeouts, and inject it into `ApiClient`. Read the token per request in an interceptor (this already exists in `TokenInterceptor`).

```dart
// injectable_properties.dart - one Dio for the whole app
@singleton
Dio dio() => Dio(BaseOptions(
      baseUrl: ApiEndPoint.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 30),     // uploads override to 60s per request
      receiveTimeout: const Duration(seconds: 25),
      headers: {...},
    ))..interceptors.add(LanguageInterceptor());

// api_client.dart
@lazySingleton
class ApiClient {
  ApiClient(this.dio);
  final Dio dio;
  // buildRequest(..., {CancelToken? cancelToken}) -> pass cancelToken to dio.get/post/...
}
```

Then replace `ProfileRepository(apiClient: ApiClient())` with injected singletons, for example `getIt<ProfileRepository>()`.

### P0-2: Loading flags drop newer requests ("first call wins")

- **Where:**
  - `memberApi`: [home_controller.dart:1249](../lib/app/controllers/home_controller.dart#L1249)
  - `businessViewApi`: [home_controller.dart:1458](../lib/app/controllers/home_controller.dart#L1458)
  - `profileCompleteApi`: [home_controller.dart:898](../lib/app/controllers/home_controller.dart#L898)
- **Effect:** A user changes a filter, searches or pulls to refresh while an older request is in flight. The new request is ignored, and the old one (possibly for a different query) wins. With P0-1 the old request may never end.
- **Fix:** Use "latest wins". Cancel the previous request and ignore stale responses with a generation counter.

```dart
CancelToken? _memberToken;
int _memberGen = 0;

Future<void> memberApi({String? villageId, String? search, bool loadMore = false}) async {
  if (!loadMore) {
    _memberToken?.cancel('superseded');           // new query replaces old one
  } else if (isLoadingMoreMembers.value || !hasMoreMembers.value) {
    return;                                       // only load-more is de-duplicated
  }
  final gen = loadMore ? _memberGen : ++_memberGen;
  final token = _memberToken = CancelToken();
  try {
    final res = await _profileRepo.profileApi(..., cancelToken: token);
    if (gen != _memberGen) return;                // stale response: drop it
    // apply result
  } on DioException catch (e) {
    if (CancelToken.isCancel(e)) return;
    // show error, keep hasMore unchanged for retry
  } finally {
    if (gen == _memberGen) { isLoadingMembers.value = false; isLoadingMoreMembers.value = false; }
  }
}
```

### P0-3: Splash prefetch leaves flags stuck and fires duplicates

- **Where:** [app_controller.dart:60-96](../lib/app/controllers/app_controller.dart#L60-L96)
- **Effect:**
  - The `Future.wait(...).timeout(3s)` stops waiting, but the requests keep running and hold the P0-2 locks.
  - Home then calls the same APIs, and they are ignored.
  - `getIt<HomeController>()` is created here, and its constructor calls `onInit()`, which calls `userProfileApi()` ([home_controller.dart:24-26](../lib/app/controllers/home_controller.dart#L24-L26), [home_controller.dart:153](../lib/app/controllers/home_controller.dart#L153)). The prefetch then calls `userProfileApi()` again, so the profile API runs twice in parallel. `userProfileApi` has no guard.
- **Fix:** After P0-1 and P0-2, keep the prefetch but make it the **only** cold-start load. Home `onInit` should render what is already in memory and fetch only what is missing. Remove the `onInit()` call from the controller constructors (`HomeController`, `AuthController`), and call one explicit `init()` from the place that owns the lifecycle.

### P0-4: Admin approve and decline buttons lock all rows

- **Where:**
  - `approveUser` / `declineUser`: [setting_controller.dart:147-260](../lib/app/controllers/setting_controller.dart#L147-L260)
  - `approveBusiness` / `declineBusiness`: [setting_controller.dart:300-420](../lib/app/controllers/setting_controller.dart#L300-L420)
- **Effect:** One global boolean controls all rows. One slow approval, with no timeout, blocks every other approval. The admin sees taps that do nothing.
- **Fix:** Track in-flight state per ID (`final RxSet<int> processingIds = <int>{}.obs;`). Apply P0-1 timeouts. Remove the row optimistically, and restore it if the call fails.

### P0-5: The previous user's data survives logout and the next login (admin to member)

- **Where:** `HomeController`, `SettingController`, `BusinessController` and `AuthController` are `@lazySingleton` in getIt. Logout ([auth_controller.dart:1223](../lib/app/controllers/auth_controller.dart#L1223)) and forced logout ([api_client.dart:374](../lib/app/data/apis/api_client/api_client.dart#L374)) clear prefs and Hive, but **never reset these singletons**.
- **Effect:**
  - After an admin logs out and a member logs in, the member's app still holds the admin's `profileData`, `allMyBusinesses`, `pendingUsers`, `pendingBusinesses` and member lists, until each one is refetched.
  - `isBusinessOwner` ([home_controller.dart:253](../lib/app/controllers/home_controller.dart#L253)) uses that stale profile. It can show Edit and Delete on businesses the member does not own.
  - The stale `isLoading*` flags also carry over (see P0-2).
- **Fix:** Add one `SessionManager.clear()` and call it from both logout paths:

```dart
Future<void> clearSession() async {
  _cancelAllInFlight();                                   // cancel CancelTokens
  for (final reset in [
    () => getIt.resetLazySingleton<HomeController>(disposingFunction: (c) => c.onClose()),
    () => getIt.resetLazySingleton<SettingController>(disposingFunction: (c) => c.onClose()),
    () => getIt.resetLazySingleton<BusinessController>(disposingFunction: (c) => c.onClose()),
    () => getIt.resetLazySingleton<AuthController>(disposingFunction: (c) => c.onClose()),
  ]) { reset(); }
  await cacheStore.clean();                               // HTTP cache, see P0-7
}
```

### P0-6: `TokenInterceptor` can loop forever or never complete a request

- **Where:** [token_interceptor.dart:39-61](../lib/app/utils/helpers/Interceptor/token_interceptor.dart#L39-L61). This applies to the shared getIt `Dio`, which serves login, register and geography.
- **Effect:**
  - On `ResponseCode == 9` it clears the token and calls `dio.fetch(sameRequest)`. That request goes through the same interceptor. If the server answers 9 again, which is likely now that there is no token, it repeats without end.
  - `.then(handler.resolve)` has no error branch. If the inner `fetch` throws, neither `resolve` nor `reject` is called, so the original request never completes.
- **Fix:** Do not retry. On code 9, call `handler.reject(...)` and trigger `performLogoutAndNavigate()`. If token refresh is added later (backend B8), use a single `QueuedInterceptor` that refreshes once, retries once, and rejects on failure.

### P0-7: The HTTP cache stores POST responses keyed by URL only, and replays them on error

- **Where:** [cache_options.dart:6-11](../lib/app/utils/helpers/cache/cache_options.dart#L6-L11) sets `allowPostMethod: true` and `hitCacheOnErrorExcept: [401, 403]` with `maxStale: 7 days`. It is attached to the getIt `Dio` that serves `members/login/` and `members/register/`.
- **Risk (please verify on a device):** The default cache key is built from the URI, not the body. If a login response is stored, a later login by **another user** that fails at the network level could be answered from the cache with the first user's token. The store is also not cleared on logout.
- **Fix:** Set `allowPostMethod: false`. Use `CachePolicy.noCache` by default, and opt in per request for static GETs only (geography, categories). Clear the store on logout.

### P0-8: The retry interceptor retries non-idempotent POSTs, and can stretch a call past 4 minutes

- **Where:** [injectable.dart:69-72](../lib/app/utils/helpers/injectable/injectable.dart#L69-L72), `RetryInterceptor(dio: ...)` with defaults (3 retries, 1/3/5 s delays).
- **Effect:** `login` and `register` can be sent up to 4 times. The worst case is 4 × 60 s receive timeout + 9 s, so the user stares at a spinner for over 4 minutes. A retried `register` can create a duplicate pending account.
- **Fix:** `RetryInterceptor(dio: dio, retries: 2, retryEvaluator: (e, _) => e.requestOptions.method == 'GET' && _isTransient(e))`.

### P0-9: Logout depends on the server

- **Where:** [auth_controller.dart:1223-1290](../lib/app/controllers/auth_controller.dart#L1223-L1290). Local data is cleared only `if (response.status == true)`.
- **Effect:** With no network, or with the logout API down, the user cannot log out. This matters on a shared family phone.
- **Fix:** Always clear the local session (P0-5) and navigate to Sign In. Call `members/logout/` without waiting for it, with a short timeout.

### P0-10: Sign Up waits up to 15 s for a push ID before registering

- **Where:** [auth_controller.dart:563-575](../lib/app/controllers/auth_controller.dart#L563-L575)
- **Effect:** If notification permission is denied, or OneSignal is slow, the Sign Up button spins for 15 s before any request is sent. Users tap again or leave.
- **Fix:** Register without the push ID. Send it later with `members/onesignal/`, which already exists.

## 3. P1: Performance and pagination correctness

### P1-1: A failed page stops pagination permanently

[home_controller.dart:1420](../lib/app/controllers/home_controller.dart#L1420) and [home_controller.dart:1637](../lib/app/controllers/home_controller.dart#L1637) set `hasMore = false` on **any** error. One network blip while scrolling, and the list never loads more until the screen is refreshed. **Fix:** Keep `hasMore` unchanged on error. Show a "Tap to retry" footer in `PaginationBottomLoader`.

### P1-2: Page number advances before the request and is shared across queries

`loadMoreMembers` / `loadMoreBusinesses` increment `currentXPage` before the call ([home_controller.dart:1437](../lib/app/controllers/home_controller.dart#L1437), [home_controller.dart:1657](../lib/app/controllers/home_controller.dart#L1657)). The rollback depends on which branch runs. A refresh during load-more resets the page to 1, and then the old load-more appends page N to the new list. **Fix:** Use the P0-2 generation token. Commit `page = nextPage` only after a successful, non-stale response.

### P1-3: Member search queries page 2 with a different filter from page 1

- `debouncedMemberSearch` filters **only locally** and never calls the API with the query ([home_controller.dart:946-961](../lib/app/controllers/home_controller.dart#L946-L961)).
- The scroll listener, however, calls `loadMoreMembers(searchQuery: searchController.text)` ([sabhaya_parivar_screen.dart:432-437](../lib/app/ui/pages/home/sabhaya_parivar_screen.dart#L432-L437)).
- **Effect:** Page 1 holds unfiltered members, and page 2 onward holds search results. The list mixes both. Local search also covers only the pages already loaded, so a search across 1,500 members misses most matches.
- **Fix:** Run search on the server with the debounce (300–400 ms), from page 1, with the same parameters for every following page. Keep local filtering only for instant feedback on the visible list.

### P1-4: The "reconciliation" request downloads the whole table

[home_controller.dart:1309-1343](../lib/app/controllers/home_controller.dart#L1309-L1343) and [home_controller.dart:1536-1569](../lib/app/controllers/home_controller.dart#L1536-L1569) call the list API with `pageSize: response.count`, which means every member or every business in one response. This runs whenever the de-duplicated count is below the total, which is common. With 1,500 users scrolling, this alone can overload the backend. **Fix:** Remove it once backend B1 (stable ordering) ships. Until then, cap it at one call per session and `pageSize ≤ 100`.

### P1-5: Tab switches re-run every tab's API calls

[navigation_menu.dart:64](../lib/app/ui/pages/home/navigation_menu.dart#L64) uses an `AnimatedSwitcher` over `_buildCurrentScreen(index)`. Each tab is destroyed and rebuilt on every switch, and `GetItHook.onInit` runs again:

| Tab | Calls on **every** visit |
|---|---|
| Home ([home_screen.dart:833](../lib/app/ui/pages/home/home_screen.dart#L833)) | `profileCompleteApi`, `businessViewApi`, `checkAppVersion`, `fetchAnnouncements`, OneSignal sync |
| Members | `memberApi`, `fetchDistrictList` |
| My Business | `mainCategoryApi` (if empty), `userProfileApi` |
| Settings (admin) ([setting_screen.dart:1007](../lib/app/ui/pages/setting/setting_screen.dart#L1007)) | `fetchPendingUsers`, `fetchPendingBusinesses`, `fetchAnnouncements`, `userProfileApi` |

This is why admins notice it more: four list calls each time they open Settings. **Fix:** Use `IndexedStack` (or `PageView` with `AutomaticKeepAliveClientMixin`) to keep tabs alive. Load once, and refresh on pull-to-refresh or with a staleness check (`if (lastFetched.isBefore(now - 2 min))`).

### P1-6: `HomeScreen.build` starts API calls on every rebuild

[home_screen.dart:51-71](../lib/app/ui/pages/home/home_screen.dart#L51-L71) registers an `addPostFrameCallback` inside `build()`. Each rebuild calls `OneSignalService.syncPlayerIdWithBackend()`, which is a POST to `members/onesignal/`. While `needsRefresh` is true it also starts five API calls. **Fix:** Move this to `onInit` (once). Sync the OneSignal ID only after login and when the ID changes.

### P1-7: Pull-to-refresh runs requests one after another

The Home refresh awaits five calls in sequence ([home_screen.dart:86-91](../lib/app/ui/pages/home/home_screen.dart#L86-L91)), so the spinner lasts as long as all five together. **Fix:** Use `await Future.wait([...])`. The Business refresh ([business_screen.dart:335-347](../lib/app/ui/pages/home/business_screen.dart#L335-L347)) has the same issue.

### P1-8: Member tap waits for the network before navigating

[sabhaya_parivar_screen.dart:521-527](../lib/app/ui/pages/home/sabhaya_parivar_screen.dart#L521-L527) runs `await controller.memberDetailsByIdApi(id)` and **then** `Get.toNamed(...)`. The tap shows no feedback, a double tap fires the call twice, and a slow API looks like a frozen app. `MemberDetailsScreen.onInit` already fetches the details ([member_details_screen.dart:1411](../lib/app/ui/pages/profile/member_details_screen.dart#L1411)). **Fix:** Navigate immediately, and pass the list's `UserData` as arguments for an instant first paint.

### P1-9: The Call button fetches the full member record

[custom_user_card.dart:125-137](../lib/app/ui/widgets/custom_user_card.dart#L125-L137) calls `memberDetailsByIdApi` only to read the phone number, with no loader and no guard against double taps. **Fix:** Include the phone number in the list item. If privacy rules forbid that, show a loader and block repeat taps.

### P1-10: The member list does heavy work on the UI thread

- `filterMembersLocal` ([home_controller.dart:635-821](../lib/app/controllers/home_controller.dart#L635-L821)) calls `UserData.fromJson` inside `where` and `sort`. Its comparator runs `toLowerCase()` and `split(RegExp(...))` for each comparison. That is O(n log n) regex work on each keystroke.
- `groupedMembersByVillage` ([home_controller.dart:823](../lib/app/controllers/home_controller.dart#L823)) is a getter that rebuilds the whole map on every `build`. `uniqueVillagesCount`, `totalDistrictsCount`, `availableSurnames` and `availableVillages` are also getters that scan the whole list and run in the AppBar `Obx`.
- `getBusinessMatchRank` builds about 15 `RegExp` objects for each comparison ([home_controller.dart:974-1119](../lib/app/controllers/home_controller.dart#L974-L1119)).
- **Fix:**
  - Normalize once, when data arrives: keep typed `List<UserData>`, and store lowercase search keys on the model.
  - Hoist `RegExp`s to `static final`.
  - Compute the rank once per item (a Schwartzian transform).
  - Cache the grouped map and the counts in `Rx` fields, updated in `filterMembersLocal`.
  - For more than about 2,000 rows, move filtering to `compute()`.

### P1-11: Network images decode at full resolution

`CachedNetworkImage` in [custom_image_view.dart:129](../lib/app/ui/widgets/custom_image_view.dart#L129) has no `memCacheWidth` / `memCacheHeight` and uses `FilterQuality.high`. A 3000 × 4000 profile photo shown at 48 px decodes to about 48 MB. That causes scroll jank, and out-of-memory crashes on low-end Android. **Fix:** `memCacheWidth: (width * devicePixelRatio).round()`, `FilterQuality.medium`. Use the backend thumbnails (B10) when they are available.

### P1-12: Search parameters are not URL-encoded

[business_repository.dart:33](../lib/app/data/apis/repository/business_repository.dart#L33) builds `search=$name`, and [profile_repository.dart:29](../lib/app/data/apis/repository/profile_repository.dart#L29) builds `name=$name`. The URL is assembled by hand. Gujarati text, spaces, `&` and `#` break the query or change its meaning. **Fix:** Use `dio.get(path, queryParameters: {...})`.

### P1-13: Admin lists clear before fetching and have no guard

`fetchPendingUsers`, `fetchPendingBusinesses` and `fetchAnnouncements` call `.clear()` first ([setting_controller.dart:118](../lib/app/controllers/setting_controller.dart#L118), [setting_controller.dart:428](../lib/app/controllers/setting_controller.dart#L428)). Each call blanks the screen, and with P1-5 that happens on every tab visit. Overlapping calls can finish out of order. **Fix:** Keep the old data while refreshing, and use the P0-2 pattern. Paginate once backend B4 ships.

### P1-14: Create, update and delete business wait for a profile reload before closing

[business_controller.dart:301](../lib/app/controllers/business_controller.dart#L301), [business_controller.dart:346](../lib/app/controllers/business_controller.dart#L346) and [business_controller.dart:380](../lib/app/controllers/business_controller.dart#L380) `await homeController.userProfileApi()` before `Get.back()`. The user waits for two round trips. `reportBusiness` ([business_controller.dart:400](../lib/app/controllers/business_controller.dart#L400)) shares the same `isLoading` flag and has no guard. **Fix:** Close at once, and refresh the profile without waiting. Give each action its own flag.

## 4. P2: Architecture and maintainability

| # | Issue | Where | Recommendation |
|---|---|---|---|
| P2-1 | Two HTTP stacks: Retrofit on the getIt `Dio` (timeouts, retry, cache, token) and a hand-rolled `ApiClient` (none of these). The behavior differs by endpoint. | `auth_service.dart`, `api_client.dart` | Pick one. Moving all endpoints to Retrofit on the single `Dio` is the smaller change. |
| P2-2 | `HomeController` is a 1,849-line "god controller" that serves Home, Members, Villages, Business, My Business, Member Details and View Profile. They all share **one** `businessData` and one `isLoadingBusiness`. Opening Member Details ([member_details_screen.dart:1407](../lib/app/ui/pages/profile/member_details_screen.dart#L1407)) can overwrite the Business tab's filtered list. | `home_controller.dart` | Split into `ProfileController`, `MemberListController`, `BusinessListController` and `VillageController`. Give each list screen its own state. |
| P2-3 | `AuthController` (1,842 lines) mixes sign-in, sign-up, OTP, update profile, translation and location. It is reset (`canDisposeController => true`) when **any** auth screen is disposed, so popping Verification resets the controller that Forgot Password is still using. | `auth_controller.dart`, `getit_hook.dart:39-43` | Split it by flow. Scope each controller to its route with `Get.lazyPut` and bindings, or keep it alive until the whole flow ends. |
| P2-4 | Two DI systems (getIt and Get). `AppController` is registered in both ([main.dart:29](../lib/main.dart#L29) and getIt), which gives two instances. `GetItHook.controller` resolves Get first, then getIt. | `main.dart`, `getit_hook.dart` | Choose one container. With GetX, use `Bindings` per route so `onClose` actually runs. |
| P2-5 | Controllers call `onInit()` by hand in their constructors, and `onClose()` never runs for getIt singletons. The `TextEditingController`s and timers are never disposed. | `home_controller.dart:24`, `auth_controller.dart:30` | Let the container manage the lifecycle (see P2-4). |
| P2-6 | `ScrollController`s are fields on stateless `GetItHook` widgets. They are created again on each parent rebuild and disposed only once. | `sabhaya_parivar_screen.dart:15`, `business_screen.dart:13` | Move them into the controller, or make the screen a `StatefulWidget`. |
| P2-7 | Lists are `RxList<dynamic>`, with `UserData.fromJson` used as a fallback when items are maps. | `home_controller.dart:46-53` | Use typed `RxList<UserData>` and parse once in the repository. |
| P2-8 | Session expiry is detected by 18 text keywords, plus `ResponseCode: 9`. | `api_client.dart:305-355` | Move to the backend B8 contract (`401` with `code`). |
| P2-9 | Error handling is copied in each controller (`_handleApiError` and `_handleAuthApiError`), and admin screens use `Get.snackbar` while the rest uses `AppSnackbar`. | controllers | Use one `ApiException` mapper in the network layer, and one snackbar helper. |
| P2-10 | JSON parsing runs on the UI isolate for `ApiClient` responses. Retrofit already uses `Parser.FlutterCompute`. | repositories | Move large list parsing to `compute` (or `Isolate.run`) after P2-1. |
| P2-11 | Pagination code is duplicated for members and businesses (about 200 lines each). | `home_controller.dart` | Write one `PagedListController<T>` with `refresh()`, `loadMore()`, `retry()`, cancellation and generation. Unit test it once. |

## 5. P3: Hygiene

| # | Issue | Where |
|---|---|---|
| P3-1 | The bearer token is written to the log on every request (`'Api token $token'.log` uses `dev.log`, with no `kDebugMode` check). | `token_interceptor.dart:30` |
| P3-2 | `LanguageInterceptor` logs every request path, and `print` is used in `AppController`. Gate both behind `kDebugMode`. | `language_interceptor.dart:27`, `app_controller.dart` |
| P3-3 | Duplicate endpoint constants: `forgetPassword` / `userForgotPassword`, `profileUrl` / `viewProfileUrl` / `profile`, and others. `business/advertisements/` is defined but not used. | `api_end_point.dart` |
| P3-4 | Hard-coded `versioncode: '1'` header. Send the real build number from `package_info_plus`. | `injectable_properties.dart:43` |
| P3-5 | The OTP resend timer is a recursive `Future.delayed` chain that is never cancelled. Opening Verification twice gives two chains and a countdown at double speed. | `auth_controller.dart:173-189` |
| P3-6 | The language is read from `SharedPreferences` by string matching (`contains('ગુજરાતી')`). | `language_interceptor.dart:17` |
| P3-7 | The `test/` folder is untracked, and its tests copy the logic rather than calling the controller. | `test/unit/` |
| P3-8 | `exit(0)` in the back-button handler. On iOS this breaks App Store guidelines. Use `SystemNavigator.pop()` on Android only. | `navigation_menu.dart:31` |

## 6. Can GetX handle 1,500 concurrent users?

**Yes.** GetX state lives on each device. 1,500 users means 1,500 separate phones, each running its own small app state. The client-side concerns are per device: UI-thread work, memory and image decoding (P1-10, P1-11). The real cost of 1,500 concurrent users is the **number and weight of HTTP requests** reaching the backend.

### Requests per cold start (logged-in member), today

| Source | Requests |
|---|---|
| `HomeController` constructor → `userProfileApi` | 1 |
| Splash prefetch: version, profile completion, profile, business, members, registered villages | 6 |
| `HomeScreen.onInit`: profile completion*, business*, version, announcements, OneSignal | 3–5 |
| `HomeScreen.build` post-frame: OneSignal (on each rebuild) | 1+ |
| **Total** | **about 11–14** (admins: plus 4 for each visit to the Settings tab) |

\* Dropped while the splash call is in flight (P0-2), or sent again if it has finished.

### Target after the fixes: about 5–6

One `members/profile/` (with completion, backend B9), `members/` page 1, `business/` page 1, `members/unique-registered-locations/` (cached), `events/announcements/` (cached), and the version check (once per session). OneSignal is sent only when the ID changes.

### Expected gains

| Change | Effect |
|---|---|
| One shared `Dio` with keep-alive (P0-1) | Removes a TLS handshake per request: −100 to −300 ms per call on 4G |
| De-duplicated cold start, keep-alive tabs (P0-3, P1-5, P1-6) | About −55 % in requests per session |
| Removing full-table reconciliation (P1-4 with backend B1) | Removes the largest response payloads |
| `memCacheWidth` and thumbnails (P1-11, B10) | About −80 % image memory, smoother scroll |
| Precomputed search keys (P1-10) | No dropped frames while typing in a 1,500-member list |

## 7. Screen-by-screen audit

| Screen | Controller | APIs on open | Findings |
|---|---|---|---|
| Splash | `AppController` | version, profile completion, profile, business, members, registered villages | P0-3 (stuck flags, duplicate profile call); precaches **every** PNG and SVG asset at start-up, which costs memory, so limit it to the first-screen assets |
| Sign In | `AuthController` | `members/login/` | P0-7 cache, P0-8 retries; approval-pending check by message text (backend B8) |
| Sign Up | `AuthController` | district, sub-district, village, `members/register/` | P0-10 15 s wait; P0-8 duplicate registers; translation API on each name change (600 ms debounce, which is fine) |
| Forgot Password, Verification, Reset Password | `AuthController` | forgot, verify OTP, reset | P2-3 controller reset across the flow; P3-5 timer |
| Navigation Menu | `HomeController` | none | P1-5 tabs rebuilt on each switch; P3-8 `exit(0)` |
| Home | `HomeController` + `SettingController` | profile completion, business, version, announcements, OneSignal, plus members, villages and profile from `build` | P1-6 calls from `build`; P1-7 sequential refresh; P0-2 locks |
| Members (Sabhaya Parivar) | `HomeController` | members, districts | P0-2, P1-1, P1-2, P1-3, P1-8, P1-9, P1-10; `onDispose` starts a new `memberApi` after the screen closes |
| Villages | `HomeController` | registered villages, members | Tapping a village calls `memberApi(isRefresh)`, and Members `onInit` calls it again (dropped by the lock). Village names are used as filter IDs. |
| Business | `HomeController` | business, categories, registered villages, subcategory | P0-2, P1-1, P1-2, P1-7, P1-12; `onDispose` calls `resetFilters()` (which starts a request) and then `businessViewApi()` again, so two requests start after the screen closes |
| Business Details | `HomeController` | none (uses list data) | Ownership check based on stale profile (P0-5) |
| Member Details | `HomeController` | member details, and business if empty | Overwrites the shared business list (P2-2) |
| My Business | `HomeController` | categories, profile | Profile reload on each tab visit (P1-5) |
| Add / Edit Business | `BusinessController` | categories, subcategories, create or update | P1-14; multipart not retry-safe (P0-8) |
| View Profile | `HomeController` | profile, business if empty | Duplicate profile call with Home and Settings |
| Update Profile | `AuthController` | profile, location chain, update | Controller reset on dispose (P2-3); translation calls |
| Settings | `SettingController` | profile; admin: pending users, pending businesses, announcements | P1-5 (4 calls per visit for admins); P0-9 logout |
| Pending Approval (admin) | `SettingController` | pending users | P0-4 global lock; P1-13 clear-then-fetch; no pagination (backend B4) |
| Business Pending Approval (admin) | `SettingController` | pending businesses | Same as Pending Approval |
| Announcements and Add Announcement (admin) | `SettingController` | announcements, create, update, delete | P1-13; multipart upload has no progress or cancel |
| Select Language | `SettingController` | none | `S.load` and `Get.updateLocale`, which is fine |
| Delete Account | `SettingController` + `AuthController` | delete account | Should reuse the P0-5 session clear |
| Privacy, Terms (WebView) | none | external URL | Add a load timeout and an error view |
| Welfare, Past Events, Upload Results | `HomeController` | none | Static |
| Not Found | none | none | OK |

## 8. Suggested delivery plan

**Sprint 1: stop the hangs (P0).**

1. Single `Dio` with timeouts, injected `ApiClient` and repositories (P0-1, P2-1 start).
2. `CancelToken` and generation in `memberApi` / `businessViewApi`. Per-ID admin flags (P0-2, P0-4).
3. Session clear on logout and forced logout. Local-first logout (P0-5, P0-9).
4. Cache, retry and token interceptor fixes (P0-6, P0-7, P0-8). Sign Up without waiting for the push ID (P0-10).
5. QA script: on a throttled network (Network Link Conditioner or Android emulator "Poor"), log in as admin and as a member. Then switch tabs quickly, search, filter and scroll during loads, and approve several rows. Nothing should stay loading longer than the timeout.

**Sprint 2: pagination and request volume (P1).**

`PagedListController<T>` (P2-11) covering P1-1 to P1-3. Keep-alive tabs (P1-5). Remove requests from `build` (P1-6). Parallel refresh (P1-7). Immediate navigation (P1-8, P1-9). Encoded queries (P1-12). Image memory (P1-11).

**Sprint 3 and later: structure (P2).**

Split `HomeController` and `AuthController`. Use one DI container with route bindings. Use typed lists. Map errors in one place. Remove reconciliation after backend B1.

## 9. Long-term health: monitoring and guardrails

- **Firebase Performance Monitoring** (`firebase_performance`): adds automatic HTTP traces for each endpoint (p50/p95, payload size, success rate). It gives real latency data to compare against the backend SLOs.
- **Crashlytics:** already in use. Add `setUserIdentifier(memberId)` and a custom key `isAdmin`, and record non-fatal `DioException`s (timeouts) with the endpoint name.
- **Analytics events:** `api_timeout {endpoint}` and `pagination_error {list, page}`, so regressions show up on a dashboard.
- **CI:**
  - `flutter analyze` with `unawaited_futures`, `cancel_subscriptions`, `close_sinks` and `avoid_print` set as errors.
  - Unit tests for `PagedListController` covering refresh during load-more, error then retry, and stale response dropped.
  - A widget test for the logout session clear.
- **Release checklist:**
  - Profile mode on a low-end Android device (2 GB RAM).
  - Scroll through 500 members with DevTools open: no frames over 16 ms, and memory under 300 MB.
  - Cold start under 2.5 s to the first Home frame.
- **Request budget:** treat "requests per cold start ≤ 6" as a tracked metric, and review it in each PR that touches `onInit`.
- **Quarterly:** update `dio`, `get`, OneSignal and Firebase. Re-run the backend latency script from the companion report, and compare it with the previous quarter.
