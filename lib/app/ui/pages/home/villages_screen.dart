import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:sabhaya_parivar/app/data/models/profile/profile_model.dart';
import 'package:sabhaya_parivar/app/data/models/villageData/register_village_model.dart';
import 'package:sabhaya_parivar/app/ui/widgets/custom_filter_dropdown.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/utils/themes/button_theme.dart';

class VillageItemData {
  final String name;
  final String taluka;
  final String district;
  final int memberCount;

  VillageItemData({
    required this.name,
    required this.taluka,
    required this.district,
    required this.memberCount,
  });

  String get formattedCount => NumberFormat('#,##,###').format(memberCount);
}

class VillagesScreen extends GetItHook<HomeController> {
  VillagesScreen({super.key});

  final TextEditingController _searchController = TextEditingController();
  final RxString _searchQuery = ''.obs;
  final RxBool isAscendingSort = true.obs;
  final Rxn<String> selectedDistrictFilter = Rxn<String>();
  final Rxn<String> selectedTalukaFilter = Rxn<String>();

  int get activeFilterCount {
    int count = 0;
    if (selectedDistrictFilter.value != null &&
        selectedDistrictFilter.value!.isNotEmpty) {
      count++;
    }
    if (selectedTalukaFilter.value != null &&
        selectedTalukaFilter.value!.isNotEmpty) {
      count++;
    }
    return count;
  }

  void toggleSortOrder() {
    isAscendingSort.value = !isAscendingSort.value;
  }

  void resetFilters() {
    selectedDistrictFilter.value = null;
    selectedTalukaFilter.value = null;
    _searchController.clear();
    _searchQuery.value = '';
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFFFFFF),
        appBar: _buildAppBar(context),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
              child: _buildSearchField(),
            ),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      automaticallyImplyLeading: false,
      toolbarHeight: 52.h,
      titleSpacing: 20.w,
      title: Row(
        children: [
          GestureDetector(
            onTap: () {
              FocusScope.of(context).unfocus();
              NavigationService.to.back();
            },
            child: Padding(
              padding: EdgeInsets.only(right: 12.w, top: 4.h, bottom: 4.h),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 25.sp,
                color: Get.theme.customColors.black ?? const Color(0xFF202938),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              final bool isFiltered =
                  _searchQuery.value.trim().isNotEmpty ||
                  (selectedDistrictFilter.value != null &&
                      selectedDistrictFilter.value!.isNotEmpty) ||
                  (selectedTalukaFilter.value != null &&
                      selectedTalukaFilter.value!.isNotEmpty);

              final int villagesCount;
              final int districtCount;

              if (isFiltered) {
                final groupedVillages = _getGroupedVillages();
                villagesCount = groupedVillages.values.fold(
                  0,
                  (sum, list) => sum + list.length,
                );
                districtCount = groupedVillages.keys.length;
              } else {
                villagesCount = controller.uniqueVillagesCount;
                districtCount = controller.totalDistrictsCount;
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppStrings.T.lbl_villages,
                    style: TextStyle(
                      color:
                          Get.theme.customColors.black ??
                          const Color(0xFF202938),
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Gap(2.h),
                  Text(
                    "$villagesCount ${AppStrings.T.lbl_villages} · $districtCount ${AppStrings.T.lbl_district}",
                    style: TextStyle(
                      color: const Color(0xFF64748B),
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(right: 20.w),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Sort Button (A-Z box like Members screen)
              Obx(
                () => GestureDetector(
                  onTap: () {
                    toggleSortOrder();
                    Get.snackbar(
                      AppStrings.T.lbl_sorting,
                      isAscendingSort.value
                          ? AppStrings.T.lbl_sorted_a_to_z
                          : AppStrings.T.lbl_sorted_z_to_a,
                      snackPosition: SnackPosition.BOTTOM,
                      duration: const Duration(seconds: 1),
                      backgroundColor:
                          Get.theme.customColors.primaryColor ??
                          const Color(0xFF0646A8),
                      colorText: Colors.white,
                    );
                  },
                  child: Container(
                    width: 42.w,
                    height: 42.h,
                    decoration: BoxDecoration(
                      color: Get.theme.customColors.white ?? Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: const Color(0xFFE2E8F0),
                        width: 1.w,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.02),
                          blurRadius: 6.r,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        isAscendingSort.value
                            ? Icons.sort_by_alpha_rounded
                            : Icons.sort_rounded,
                        color:
                            Get.theme.customColors.black ??
                            const Color(0xFF202938),
                        size: 20.sp,
                      ),
                    ),
                  ),
                ),
              ),
              Gap(10.w),
              // 2. Filter Button (Navy button with tune icon and count)
              Obx(() {
                final int count = activeFilterCount;
                return GestureDetector(
                  onTap: _openFilterBottomSheet,
                  child: Container(
                    height: 42.h,
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    decoration: BoxDecoration(
                      color:
                          Get.theme.customColors.primaryColor ??
                          const Color(0xFF0646A8),
                      borderRadius: BorderRadius.circular(12.r),
                      boxShadow: [
                        BoxShadow(
                          color:
                              (Get.theme.customColors.primaryColor ??
                                      const Color(0xFF0646A8))
                                  .withValues(alpha: 0.18),
                          blurRadius: 8.r,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          color: Colors.white,
                          size: 16.sp,
                        ),
                        Gap(6.w),
                        Text(
                          count > 0
                              ? "${AppStrings.T.lbl_filter} · $count"
                              : AppStrings.T.lbl_filter,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  /// Clean Single Search Field matching Members screen
  Widget _buildSearchField() {
    return Container(
      height: 48.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      alignment: Alignment.center,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.search_rounded,
            color: const Color(0xFF94A3B8),
            size: 22.sp,
          ),
          Gap(10.w),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (val) => _searchQuery.value = val.trim(),
              onSubmitted: (val) => _searchQuery.value = val.trim(),
              maxLines: 1,
              minLines: 1,
              textInputAction: TextInputAction.search,
              textAlignVertical: TextAlignVertical.center,
              cursorColor:
                  Get.theme.customColors.primaryColor ??
                  const Color(0xFF0646A8),
              style: TextStyle(
                color: const Color(0xFF202938),
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: AppStrings.T.lbl_search_village_or_taluka,
                hintStyle: TextStyle(
                  color: const Color(0xFF94A3B8),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          Obx(() {
            if (_searchQuery.value.isEmpty) return const SizedBox.shrink();
            return GestureDetector(
              onTap: () {
                _searchController.clear();
                _searchQuery.value = '';
              },
              child: Padding(
                padding: EdgeInsets.all(4.w),
                child: Icon(
                  Icons.close_rounded,
                  color: const Color(0xFF94A3B8),
                  size: 18.sp,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  /// Body with Pull-to-refresh and grouped district box cards
  Widget _buildBody() {
    return Obx(() {
      final bool isLoading = controller.isLoadingRegisterVillage.value;

      final groupedVillages = _getGroupedVillages();

      if (isLoading) {
        return _buildShimmerLoading();
      }

      if (groupedVillages.isEmpty) {
        return _buildEmptyState();
      }

      int globalItemIndex = 0;

      return RefreshIndicator(
        color: Get.theme.customColors.primaryColor,
        backgroundColor: Get.theme.customColors.white,
        onRefresh: () async {
          await controller.registerVillageApi(isRefresh: true);
          await controller.memberApi(isRefresh: true);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
          children: [
            ...groupedVillages.entries.map((entry) {
              final districtName = entry.key;
              final villages = entry.value;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(districtName, villages.length),
                  _buildBoxCard(
                    children: List.generate(villages.length, (index) {
                      final item = villages[index];
                      final isLast = index == villages.length - 1;
                      final currentIndex = globalItemIndex++;
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildVillageItem(item, colorIndex: currentIndex),
                          if (!isLast) _buildDivider(),
                        ],
                      );
                    }),
                  ),
                  Gap(12.h),
                ],
              );
            }),
            Gap(20.h),
          ],
        ),
      );
    });
  }

  /// 15 distinct pastel color pairs matching member avatar palette
  static const List<({Color bg, Color text})> villageColorPalette = [
    (bg: Color(0xFFE0E7FF), text: Color(0xFF4338CA)), // 1. Indigo
    (bg: Color(0xFFFEF3C7), text: Color(0xFFB45309)), // 2. Warm Amber
    (bg: Color(0xFFFFEDD5), text: Color(0xFFC2410C)), // 3. Coral
    (bg: Color(0xFFFFE4E6), text: Color(0xFFBE123C)), // 4. Rose
    (bg: Color(0xFFEDE9FE), text: Color(0xFF6D28D9)), // 5. Purple
    (bg: Color(0xFFE0F2FE), text: Color(0xFF0369A1)), // 6. Sky Blue
    (bg: Color(0xFFFAE8FF), text: Color(0xFFA21CAF)), // 7. Fuchsia
    (bg: Color(0xFFCCFBF1), text: Color(0xFF0F766E)), // 8. Teal Blue
    (bg: Color(0xFFFEE2E2), text: Color(0xFFB91C1C)), // 9. Crimson
    (bg: Color(0xFFF1F5F9), text: Color(0xFF334155)), // 10. Slate Blue
    (bg: Color(0xFFFFF1E6), text: Color(0xFFEA580C)), // 11. Sunset Orange
    (bg: Color(0xFFF3E8FF), text: Color(0xFF7E22CE)), // 12. Lavender
    (bg: Color(0xFFFEF9C3), text: Color(0xFFA16207)), // 13. Warm Honey
    (bg: Color(0xFFCFFAFE), text: Color(0xFF0E7490)), // 14. Cyan
    (bg: Color(0xFFFCE7F3), text: Color(0xFF9D174D)), // 15. Plum
  ];

  static String getVillageInitials(String name) {
    if (name.trim().isEmpty) return 'VL';
    final words = RegExp(r'[a-zA-Z0-9\u0A80-\u0AFF]+')
        .allMatches(name)
        .map((m) => m.group(0)!)
        .where((w) => w.isNotEmpty)
        .toList();

    if (words.length >= 2) {
      final first = words[0][0];
      final second = words[1][0];
      return (first + second).toUpperCase();
    } else if (words.isNotEmpty) {
      final word = words[0];
      if (word.length >= 2) {
        return word.substring(0, 2).toUpperCase();
      }
      return word.toUpperCase();
    }
    return 'VL';
  }

  static ({Color bg, Color text}) getVillageColors(
    String name, {
    int? colorIndex,
  }) {
    if (colorIndex != null) {
      return villageColorPalette[colorIndex.abs() % villageColorPalette.length];
    }
    final cleanName = name.trim();
    int hash = 0;
    for (int i = 0; i < cleanName.length; i++) {
      hash = (hash * 31 + cleanName.codeUnitAt(i)) & 0x7FFFFFFF;
    }
    return villageColorPalette[hash % villageColorPalette.length];
  }

  /// Section Header with District Name and count (e.g. "SURAT DISTRICT · 3")
  Widget _buildSectionHeader(String district, int count) {
    final title = '${district.toUpperCase()} DISTRICT · $count';
    return Padding(
      padding: EdgeInsets.only(left: 4.w, top: 16.h, bottom: 8.h),
      child: Text(
        title,
        style: TextStyle(
          color: const Color(0xFF64748B),
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  /// Box Card container with rounded corners and subtle border
  Widget _buildBoxCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildVillageItem(VillageItemData item, {int? colorIndex}) {
    final talukaDisplay = item.taluka.isNotEmpty ? item.taluka : item.district;
    final colors = getVillageColors(item.name, colorIndex: colorIndex);
    final initials = getVillageInitials(item.name);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          controller.applyMemberFilters(village: item.name);
          controller.memberApi(villageId: item.name, isRefresh: true);
          NavigationService.to.toNamed(AppRoutes.sabhayaParivarScreen);
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Row(
            children: [
              // Distinct Pastel Initials Badge (matching All Members design)
              Container(
                width: 44.w,
                height: 44.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.bg,
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      color: colors.text,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ),
              Gap(14.w),
              // Name + Taluka
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: TextStyle(
                        color: const Color(0xFF202938),
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Gap(2.h),
                    Text(
                      talukaDisplay,
                      style: TextStyle(
                        color: const Color(0xFF64748B),
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              // Member Count
              Text(
                item.formattedCount,
                style: TextStyle(
                  color: const Color(0xFF0646A8),
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, thickness: 1, color: Color(0xFFF8FAFC));
  }

  /// Empty state when no villages match search/filter
  Widget _buildEmptyState() {
    final bool isSearchingOrFiltered =
        _searchQuery.value.isNotEmpty || activeFilterCount > 0;
    return RefreshIndicator(
      color: Get.theme.customColors.primaryColor,
      backgroundColor: Get.theme.customColors.white,
      onRefresh: () async {
        await controller.registerVillageApi(isRefresh: true);
        await controller.memberApi(isRefresh: true);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 40.h),
          CustomEmptyState(
            imagePath: isSearchingOrFiltered
                ? AssetConstants.emptySearch
                : AssetConstants.emptyVillage,
            title: AppStrings.T.lbl_no_villages_found,
            subtitle: isSearchingOrFiltered
                ? AppStrings.T.lbl_no_search_results_subtitle
                : AppStrings.T.lbl_no_villages_subtitle,
          ),
        ],
      ),
    );
  }

  /// Filter Bottom Sheet matching Members screen filter pattern
  void _openFilterBottomSheet() {
    final availableDistricts = _getDistinctDistricts();
    final tempDistrict = Rxn<String>(selectedDistrictFilter.value);
    final tempTaluka = Rxn<String>(selectedTalukaFilter.value);

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with Reset button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Filter",
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF202938),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      tempDistrict.value = null;
                      tempTaluka.value = null;
                      selectedDistrictFilter.value = null;
                      selectedTalukaFilter.value = null;
                    },
                    child: Text(
                      "Reset",
                      style: TextStyle(
                        color: const Color(0xFFDC2626),
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Gap(16.h),
              // District Filter
              Text(
                "District",
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF202938),
                ),
              ),
              Gap(8.h),
              CustomFilterDropdown(
                items: availableDistricts,
                hintText: "Select District",
                selectedValue: tempDistrict,
                onChange: (val) {
                  tempDistrict.value = val;
                  tempTaluka.value = null;
                },
              ),
              Gap(16.h),
              // Taluka Filter
              Obx(() {
                final talukas = _getTalukasForDistrict(tempDistrict.value);
                if (talukas.isEmpty) return const SizedBox.shrink();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Taluka",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF202938),
                      ),
                    ),
                    Gap(8.h),
                    CustomFilterDropdown(
                      items: talukas,
                      hintText: "Select Taluka",
                      selectedValue: tempTaluka,
                      onChange: (val) => tempTaluka.value = val,
                    ),
                    Gap(16.h),
                  ],
                );
              }),
              Gap(8.h),
              // Apply Button
              CustomElevatedButton(
                text: AppStrings.T.lbl_apply,
                buttonTextStyle: Get.theme.textTheme.labelSmall!.copyWith(
                  color: Get.theme.customColors.white,
                  fontWeight: FontWeight.w600,
                ),
                buttonStyle: ButtonThemeHelper.primaryButtonStyleR(
                  Get.context!,
                ),
                onPressed: () {
                  selectedDistrictFilter.value = tempDistrict.value;
                  selectedTalukaFilter.value = tempTaluka.value;
                  Get.back();
                },
              ),
              Gap(10.h),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  /// Shimmer loading skeleton
  Widget _buildShimmerLoading() {
    return const ShimmerList(itemCount: 4, itemWidget: ShimmerVillageCard());
  }

  /// Distinct list of districts available
  List<String> _getDistinctDistricts() {
    final set = <String>{};
    final registerVillages = controller.registerVillageData.value?.data ?? [];
    for (final r in registerVillages) {
      final d = (r.districtName ?? '').trim();
      if (d.isNotEmpty) set.add(d);
    }
    for (final m in controller.allMembers) {
      final UserData user = m is UserData
          ? m
          : UserData.fromJson(m is Map<String, dynamic> ? m : {});
      final d = user.district.trim();
      if (d.isNotEmpty) set.add(d);
    }
    final list = set.toList()..sort();
    return list;
  }

  List<String> _getTalukasForDistrict(String? district) {
    if (district == null || district.isEmpty) return [];
    final set = <String>{};
    final registerVillages = controller.registerVillageData.value?.data ?? [];
    for (final r in registerVillages) {
      if ((r.districtName ?? '').trim().toLowerCase() ==
          district.trim().toLowerCase()) {
        final t = (r.subDistrictName ?? '').trim();
        if (t.isNotEmpty) set.add(t);
      }
    }
    for (final m in controller.allMembers) {
      final UserData user = m is UserData
          ? m
          : UserData.fromJson(m is Map<String, dynamic> ? m : {});
      if (user.district.trim().toLowerCase() == district.trim().toLowerCase()) {
        final t = user.subDivision.trim();
        if (t.isNotEmpty) set.add(t);
      }
    }
    final list = set.toList()..sort();
    return list;
  }

  /// Computes map of District Name -> List of VillageItemData with live member counts
  Map<String, List<VillageItemData>> _getGroupedVillages() {
    final query = _searchQuery.value.trim().toLowerCase();
    final districtFilter = selectedDistrictFilter.value?.trim().toLowerCase();
    final talukaFilter = selectedTalukaFilter.value?.trim().toLowerCase();
    final List<dynamic> allMembers = controller.masterMembers.isNotEmpty
        ? controller.masterMembers
        : (controller.allMembers.isNotEmpty
              ? controller.allMembers
              : (controller.memberdata.value.results?.usersData ?? []));
    final registerVillages = controller.registerVillageData.value?.data ?? [];

    // Map to count members per village name (lowercase)
    final Map<String, int> memberCounts = {};
    // Pre-calculate matching village names from members if query is not empty
    final Set<String> memberMatchedVillages = {};

    for (final m in allMembers) {
      final UserData user = m is UserData
          ? m
          : UserData.fromJson(m is Map<String, dynamic> ? m : {});
      final vName = user.village.trim().toLowerCase();
      if (vName.isNotEmpty) {
        memberCounts[vName] = (memberCounts[vName] ?? 0) + 1;
      }

      if (query.isNotEmpty && vName.isNotEmpty) {
        final fullName = user.name.toLowerCase();
        final surName = user.surName.toLowerCase();
        final fatherName = user.fatherName.toLowerCase();
        final phone = user.phoneNumber.trim();

        if (fullName.contains(query) ||
            surName.contains(query) ||
            fatherName.contains(query) ||
            phone.contains(query)) {
          memberMatchedVillages.add(vName);
        }
      }
    }

    final Map<String, VillageItemData> villageMap = {};

    // 1. Add all official registered villages from API
    for (final RegisterVillageData r in registerVillages) {
      final vName = (r.areaName ?? '').trim();
      final tName = (r.subDistrictName ?? '').trim();
      final dName = (r.districtName ?? '').trim();
      if (vName.isEmpty) continue;

      final count = memberCounts[vName.toLowerCase()] ?? 0;
      final key = '$dName-$vName'.toLowerCase();

      villageMap[key] = VillageItemData(
        name: vName,
        taluka: tName,
        district: dName.isNotEmpty ? dName : 'Other',
        memberCount: count,
      );
    }

    // 2. Add any additional villages present in members list if missing
    for (final m in allMembers) {
      final UserData user = m is UserData
          ? m
          : UserData.fromJson(m is Map<String, dynamic> ? m : {});
      final vName = user.village.trim();
      final tName = user.subDivision.trim();
      final dName = user.district.trim();
      if (vName.isEmpty) continue;

      final key = '$dName-$vName'.toLowerCase();
      if (!villageMap.containsKey(key)) {
        final count = memberCounts[vName.toLowerCase()] ?? 1;
        villageMap[key] = VillageItemData(
          name: vName,
          taluka: tName,
          district: dName.isNotEmpty ? dName : 'Other',
          memberCount: count,
        );
      }
    }

    // 3. Filter by district filter
    var list = villageMap.values.toList();
    if (districtFilter != null && districtFilter.isNotEmpty) {
      list = list
          .where((v) => v.district.toLowerCase() == districtFilter)
          .toList();
    }

    // 4. Filter by taluka filter
    if (talukaFilter != null && talukaFilter.isNotEmpty) {
      list = list.where((v) => v.taluka.toLowerCase() == talukaFilter).toList();
    }

    // 5. Filter by search query (strictly removes non-matching villages)
    if (query.isNotEmpty) {
      list = list.where((v) {
        final vNameLower = v.name.trim().toLowerCase();
        final nameMatch = vNameLower.contains(query);
        final talukaMatch = v.taluka.toLowerCase().contains(query);
        final districtMatch = v.district.toLowerCase().contains(query);
        final memberMatch = memberMatchedVillages.contains(vNameLower);
        return nameMatch || talukaMatch || districtMatch || memberMatch;
      }).toList();
    }

    // 6. Sort villages (Alphabetical A-Z / Z-A or Count)
    list.sort((a, b) {
      if (isAscendingSort.value) {
        return a.name.compareTo(b.name);
      } else {
        return b.name.compareTo(a.name);
      }
    });

    // 7. Group by District
    final Map<String, List<VillageItemData>> grouped = {};
    for (final v in list) {
      final districtKey = v.district.isNotEmpty ? v.district : 'Other';
      if (!grouped.containsKey(districtKey)) {
        grouped[districtKey] = [];
      }
      grouped[districtKey]!.add(v);
    }

    final sortedKeys = grouped.keys.toList()
      ..sort((a, b) => isAscendingSort.value ? a.compareTo(b) : b.compareTo(a));
    final Map<String, List<VillageItemData>> sortedGrouped = {};
    for (final k in sortedKeys) {
      sortedGrouped[k] = grouped[k]!;
    }

    return sortedGrouped;
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {
    _searchController.dispose();
  }

  @override
  void onInit() {
    controller.registerVillageApi();
    if (controller.masterMembers.isEmpty ||
        controller.masterMembers.length < 6) {
      controller.memberApi();
    }
  }
}
