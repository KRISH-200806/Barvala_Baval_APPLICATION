# Development Plan: No Data / Empty State UI

## 1. Scope + Goal
Implement a consistent, production-grade **No Data / Empty State UI** across all applicable API-driven screens in the Sabhaya Parivar Flutter app. When an API call succeeds but returns no data (or local filters match no items), display a screen-specific vector illustration with localized title and subtitle text. Keep all existing loading (shimmer/indicators), error handling, pagination, and pull-to-refresh capabilities intact. Support both Light and Dark themes dynamically.

## 2. Architecture Placement
- **Views**:
  - `lib/app/ui/pages/home/sabhaya_parivar_screen.dart` (Members Directory)
  - `lib/app/ui/pages/home/business_screen.dart` (All Businesses)
  - `lib/app/ui/pages/my_business/my_business_screen.dart` (My Businesses)
  - `lib/app/ui/pages/admin/announcements_screen.dart` (Announcements)
  - `lib/app/ui/pages/admin/pending_approval_screen.dart` (Pending User Approvals)
  - `lib/app/ui/pages/admin/business_pending_approval_screen.dart` (Pending Business Approvals)
  - `lib/app/ui/pages/home/villages_screen.dart` (Villages Directory)
- **Widgets**:
  - `lib/app/ui/widgets/custom_empty_state.dart` (Shared empty state component)
- **Assets & Constants**:
  - `assets/images/svg/empty_states/*.svg` (Screen-specific vector graphics)
  - `lib/app/utils/constants/app_assets.dart` (Asset constant paths)
  - `pubspec.yaml` (Asset declarations)
- **Localization**:
  - `lib/l10n/intl_en.arb` (English translations)
  - `lib/l10n/intl_gu.arb` (Gujarati translations)

## 3. UI / Design Requirements
- **Vector Graphics**: Create vector SVGs for each distinct screen context:
  - `empty_members.svg` (People / Directory)
  - `empty_business.svg` (Store / Business Listings)
  - `empty_my_business.svg` (Personal Business / Add Business)
  - `empty_announcement.svg` (Megaphone / Updates)
  - `empty_user_approval.svg` (User Verification / Checklist)
  - `empty_business_approval.svg` (Business Verification / Stamp)
  - `empty_village.svg` (Location / Houses / Village)
  - `empty_search.svg` (Magnifying glass / Search query empty)
  - `empty_data.svg` (Generic box / No data)
- **Theme Support**:
  - Title text: `Get.theme.customColors.black` (Dark slate in Light mode `#111827`, Crisp white in Dark mode `#FFFFFF`).
  - Subtitle text: `Get.theme.customColors.greyTextColor` (Slate grey in Light mode `#6B7280`, Soft grey in Dark mode `#C4D0D8`).
- **Responsive Layout**:
  - Responsive sizing via `flutter_screenutil` (`.w`, `.h`, `.sp`).
  - Scrollable wrapper (`ListView` / `CustomScrollView`) with `RefreshIndicator` so pull-to-refresh works even when screen is empty.

## 4. API & Logic Integration
- Show empty state **only** when API call has finished loading (`!isLoading`) AND data list is empty AND no error occurred.
- Maintain existing pagination flags (`hasMore`, `isLoadingMore`).
- Show search-specific empty state copy when filters or search query result in zero matches.

## 5. Localized Strings (EN & GU)
Add/verify title and subtitle keys in `intl_en.arb` and `intl_gu.arb`:
- `lbl_no_members_found` / `lbl_no_members_subtitle`
- `lbl_no_businesses_found` / `lbl_no_businesses_subtitle`
- `lbl_no_my_businesses_found` / `lbl_no_my_businesses_subtitle`
- `lbl_no_announcements_available` / `lbl_no_announcements_subtitle`
- `lbl_no_pending_user_approvals` / `lbl_no_pending_user_approvals_subtitle`
- `lbl_no_pending_business_approvals` / `lbl_no_pending_business_approvals_subtitle`
- `lbl_no_villages_found` / `lbl_no_villages_subtitle`
- `lbl_no_search_results` / `lbl_no_search_results_subtitle`

## 6. Execution Tasks
1. Create screen-specific SVG vector images in `assets/images/svg/empty_states/`.
2. Register SVG assets in `pubspec.yaml` and update `lib/app/utils/constants/app_assets.dart`.
3. Add missing localized strings in `intl_en.arb` & `intl_gu.arb`.
4. Update `CustomEmptyState` widget to support theme-driven text colors and responsive vector image rendering.
5. Update all API-driven list screens to consistently display empty state UI with pull-to-refresh.
6. Verify build and analyze with `flutter analyze`.
