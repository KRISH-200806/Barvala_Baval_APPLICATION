import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:sabhaya_parivar/app/data/models/profile/profile_model.dart';
import 'package:sabhaya_parivar/app/ui/widgets/custom_filter_dropdown.dart';
import 'package:sabhaya_parivar/app/ui/widgets/custom_user_card.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/utils/themes/button_theme.dart';

typedef KathiriyaParivarScreen = SabhayaParivarScreen;

class SabhayaParivarScreen extends GetItHook<HomeController> {
  SabhayaParivarScreen({super.key});

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();

  String _formatNumber(int number) {
    return NumberFormat('#,##,###').format(number);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          if (controller.selectedMemberVillageFilter.value != null ||
              controller.selectedMemberDistrictFilter.value != null) {
            controller.resetMemberFilters();
            controller.memberApi(villageId: '', isRefresh: true);
          }
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: Form(
          key: _formKey,
          child: Scaffold(
            backgroundColor: const Color(0xFFFFFFFF),
            resizeToAvoidBottomInset: true,
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(52.h),
              child: Obx(() => _buildAppBar(context)),
            ),
            body: Obx(() {
              if (controller.isLoadingMembers.value) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 8.h,
                      ),
                      child: _buildSearchField(),
                    ),
                    Expanded(
                      child: ShimmerList(
                        itemCount: 6,
                        itemBuilder: (context, index) =>
                            const ShimmerUserCard(),
                      ),
                    ),
                  ],
                );
              }
              return _buildBody();
            }),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final village = controller.selectedMemberVillageFilter.value;
    final district = controller.selectedMemberDistrictFilter.value;
    final hasSpecificFilter =
        (village != null && village.isNotEmpty) ||
        (district != null && district.isNotEmpty);

    if (hasSpecificFilter) {
      final titleText = (village != null && village.isNotEmpty)
          ? village
          : (district ?? '');

      return CustomAppbar(
        titleText: titleText,
        appbarBgColor: const Color(0xFFF8FAFC),
        onLeadingTap: () {
          FocusScope.of(context).unfocus();
          controller.resetMemberFilters();
          controller.memberApi(villageId: '', isRefresh: true);
          NavigationService.to.back();
        },
      );
    }

    final int totalCount = controller.totalMembersCount;
    final int villagesCount = controller.uniqueVillagesCount;
    final int filterCount = controller.activeMemberFilterCount;

    return AppBar(
      backgroundColor: const Color(0xFFFFFFFF),
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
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
          if (Navigator.canPop(context)) ...[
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
                  color:
                      Get.theme.customColors.black ?? const Color(0xFF202938),
                ),
              ),
            ),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppStrings.T.lbl_members,
                  style: TextStyle(
                    color:
                        Get.theme.customColors.black ?? const Color(0xFF202938),
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                Gap(2.h),
                Text(
                  "${_formatNumber(totalCount)} ${AppStrings.T.lbl_people} · $villagesCount ${AppStrings.T.lbl_villages}",
                  style: TextStyle(
                    color: const Color(0xFF64748B),
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(right: 20.w),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Sort Button (Square white box with border)
              GestureDetector(
                onTap: () {
                  controller.toggleSortOrder();
                  Get.snackbar(
                    AppStrings.T.lbl_sorting,
                    controller.isAscendingSort.value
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
                      controller.isAscendingSort.value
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
              Gap(10.w),
              // Filter Button (Original filter style)
              GestureDetector(
                onTap: () => _openFilterBottomSheet(),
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
                        filterCount > 0
                            ? "${AppStrings.T.lbl_filter} · $filterCount"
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
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Clean Search Field
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
          child: _buildSearchField(),
        ),
        // Scrollable Users List
        Expanded(child: Obx(() => _buildUsersCardList())),
      ],
    );
  }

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
              controller: controller.searchController,
              onChanged: (value) => controller.debouncedMemberSearch(value),
              onSubmitted: (value) => controller.filterMembersLocal(value),
              maxLines: 1,
              minLines: 1,
              textInputAction: TextInputAction.search,
              textAlignVertical: TextAlignVertical.center,
              cursorColor:
                  Get.theme.customColors.primaryColor ??
                  const Color(0xFF0646A8),
              style: TextStyle(
                color: const Color(0xFF202938),
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: AppStrings.T.lbl_search_members_hint,
                hintStyle: TextStyle(
                  color: const Color(0xFF94A3B8),
                  fontSize: 13.sp,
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
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller.searchController,
            builder: (context, value, child) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return GestureDetector(
                onTap: () {
                  controller.searchController.clear();
                  controller.filterMembersLocal();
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
            },
          ),
        ],
      ),
    );
  }

  Widget _buildUsersCardList() {
    if (controller.isLoadingMembers.value) {
      return ShimmerList(
        itemCount: 8,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
        itemBuilder: (context, index) => const ShimmerUserCard(),
      );
    }

    final groupedMap = controller.groupedMembersByVillage;

    return RefreshIndicator(
      color: Get.theme.customColors.primaryColor,
      backgroundColor: Get.theme.customColors.white,
      onRefresh: () async {
        controller.searchController.clear();
        await controller.memberApi(
          searchQuery: null,
          villageId: null,
          isRefresh: true,
        );
      },
      child: groupedMap.isEmpty
          ? Builder(
              builder: (context) {
                final bool isSearchingOrFiltered =
                    controller.searchController.text.isNotEmpty ||
                    controller.activeMemberFilterCount > 0;
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(height: 40.h),
                    CustomEmptyState(
                      imagePath: isSearchingOrFiltered
                          ? AssetConstants.emptySearch
                          : AssetConstants.emptyMembers,
                      title: isSearchingOrFiltered
                          ? AppStrings.T.lbl_no_members_match_filters
                          : AppStrings.T.lbl_no_data_found,
                      subtitle: isSearchingOrFiltered
                          ? AppStrings.T.lbl_no_search_results_subtitle
                          : AppStrings.T.lbl_no_members_subtitle,
                    ),
                  ],
                );
              },
            )
          : NotificationListener<ScrollNotification>(
              onNotification: (ScrollNotification scrollInfo) {
                if (!controller.isLoadingMoreMembers.value &&
                    !controller.isLoadingMembers.value &&
                    controller.hasMoreMembers.value &&
                    scrollInfo.metrics.pixels >=
                        scrollInfo.metrics.maxScrollExtent - 200) {
                  controller.loadMoreMembers(
                    villageId: controller.selectedMemberVillageFilter.value,
                    searchQuery: controller.searchController.text.isEmpty
                        ? null
                        : controller.searchController.text,
                  );
                }
                return false;
              },
              child: ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.only(bottom: 20.h),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: groupedMap.keys.length + 1,
                itemBuilder: (context, groupIndex) {
                  if (groupIndex == groupedMap.keys.length) {
                    return Obx(
                      () => PaginationBottomLoader(
                        isLoading: controller.isLoadingMoreMembers.value,
                        shimmer: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          child: const ShimmerUserCard(),
                        ),
                        verticalPadding: 8.h,
                      ),
                    );
                  }

                  final String groupKey = groupedMap.keys.elementAt(groupIndex);
                  final List<UserData> groupUsers = groupedMap[groupKey] ?? [];
                  final bool hideHeader =
                      controller.selectedMemberVillageFilter.value != null &&
                      controller
                          .selectedMemberVillageFilter
                          .value!
                          .isNotEmpty &&
                      groupedMap.keys.length == 1;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!hideHeader)
                        // Section Header e.g. "BHESAN (CHORASI) · 412"
                        Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 8.h),
                          child: Text(
                            "$groupKey · ${groupUsers.length}",
                            style: TextStyle(
                              color: const Color(0xFF64748B),
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        )
                      else
                        Gap(8.h),
                      // Member Cards in this Village Section
                      ...groupUsers.asMap().entries.map((entry) {
                        final userIndex = entry.key;
                        final user = entry.value;
                        final currentUserId = getIt<SharedPreferences>().userId;
                        final currentMemberData =
                            controller.profileData.value.memberData;
                        final bool isSelf =
                            (currentUserId.isNotEmpty &&
                                user.id == currentUserId) ||
                            (currentMemberData != null &&
                                user.id == currentMemberData.id);

                        return Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 5.h,
                          ),
                          child: UserCardWidget(
                            imagePath: user.profileImage,
                            name: user.name,
                            village: user.village,
                            subDivision: user.subDivision,
                            district: user.district,
                            bloodGroup: user.bloodGroup,
                            phoneNumber: user.phoneNumber,
                            fatherName: user.fatherName,
                            surName: user.surName,
                            memberId: user.id,
                            colorIndex: (groupIndex * 7 + userIndex),
                            isSelf: isSelf,
                            onBlockSuccess: () =>
                                controller.removeMemberById(user.id),
                            onTap: () {
                              // Open at once: the details screen paints from
                              // the list data and loads the full record
                              // itself. Before, the tap waited for the API.
                              // Clear the last member so it never flashes.
                              controller.memberDetailsData.value = null;
                              Get.toNamed(
                                AppRoutes.memberDetailsScreen,
                                arguments: user.id,
                              );
                            },
                          ),
                        );
                      }),
                    ],
                  );
                },
              ),
            ),
    );
  }

  /// Original Location Filter Bottom Sheet (District -> SubDistrict -> Village)
  void _openFilterBottomSheet() {
    final authController = getIt<AuthController>();

    // 1. Fetch district list if not already loaded
    if (authController.districtList.value.isEmpty) {
      authController.fetchDistrictList();
    }

    // 2. Resolve initial selected District ID
    String? initialDistrictId;
    final currentDistrictFilter = controller.selectedMemberDistrictFilter.value;
    if (currentDistrictFilter != null && currentDistrictFilter.isNotEmpty) {
      final match = authController.districtList.value.firstWhereOrNull(
        (d) =>
            d.districtName?.trim().toLowerCase() ==
                currentDistrictFilter.trim().toLowerCase() ||
            d.id?.toString() == currentDistrictFilter,
      );
      if (match != null) {
        initialDistrictId = match.id?.toString();
      } else {
        initialDistrictId = currentDistrictFilter;
      }
    }

    // Pre-fetch sub-districts if a district is active
    if (initialDistrictId != null && initialDistrictId.isNotEmpty) {
      if (authController.subDistrictList.value.isEmpty ||
          authController.selectedDistrict.value != initialDistrictId) {
        authController.fetchSubDistrictList(initialDistrictId);
      }
    }

    // 3. Resolve initial selected Sub-District ID
    String? initialSubDistrictId;
    final currentSubDistrictFilter =
        controller.selectedMemberSubDistrictFilter.value;
    if (currentSubDistrictFilter != null &&
        currentSubDistrictFilter.isNotEmpty) {
      final match = authController.subDistrictList.value.firstWhereOrNull(
        (sd) =>
            sd.subDistrictName?.trim().toLowerCase() ==
                currentSubDistrictFilter.trim().toLowerCase() ||
            sd.id?.toString() == currentSubDistrictFilter,
      );
      if (match != null) {
        initialSubDistrictId = match.id?.toString();
      } else {
        initialSubDistrictId = currentSubDistrictFilter;
      }
    }

    // Pre-fetch villages if a sub-district is active
    if (initialSubDistrictId != null && initialSubDistrictId.isNotEmpty) {
      if (authController.villageList.value.isEmpty ||
          authController.selectedSubDistrict.value != initialSubDistrictId) {
        authController.fetchVillageList(initialSubDistrictId);
      }
    }

    // 4. Resolve initial selected Village ID
    String? initialVillageId;
    final currentVillageFilter = controller.selectedMemberVillageFilter.value;
    if (currentVillageFilter != null && currentVillageFilter.isNotEmpty) {
      final match = authController.villageList.value.firstWhereOrNull(
        (v) =>
            v.villageName?.trim().toLowerCase() ==
                currentVillageFilter.trim().toLowerCase() ||
            v.id?.toString() == currentVillageFilter,
      );
      if (match != null) {
        initialVillageId = match.id?.toString();
      } else {
        initialVillageId = currentVillageFilter;
      }
    }

    final selectedDistrictFilter = Rxn<String>(initialDistrictId);
    final selectedSubDistrictFilter = Rxn<String>(initialSubDistrictId);
    final selectedVillageFilter = Rxn<String>(initialVillageId);

    showModalBottomSheet(
      isScrollControlled: true,
      enableDrag: true,
      context: Get.context!,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with Reset button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppStrings.T.lbl_filter,
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF202938),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        selectedDistrictFilter.value = null;
                        selectedSubDistrictFilter.value = null;
                        selectedVillageFilter.value = null;
                        authController.selectedDistrict.value = '';
                        authController.selectedSubDistrict.value = '';
                        authController.selectedVillage.value = '';
                        authController.subDistrictList.value = [];
                        authController.villageList.value = [];
                        controller.resetMemberFilters();
                        Get.back();
                      },
                      child: Text(
                        AppStrings.T.lbl_reset,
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
                  AppStrings.T.lbl_district_with_guj,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF202938),
                  ),
                ),
                Gap(8.h),
                Obx(() {
                  if (authController.isLoadingDistrict.value &&
                      authController.districtList.value.isEmpty) {
                    return Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          width: 1.5.w,
                          color: Get.theme.customColors.greyBorder!,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppStrings.T.lbl_please_wait,
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: const Color(0xFF94A3B8),
                            ),
                          ),
                          SizedBox(
                            width: 16.w,
                            height: 16.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final Map<String, String> districtNamesMap = {
                    for (var district in authController.districtList.value)
                      if (district.id != null)
                        district.id.toString(): district.districtName ?? '',
                  };

                  return CustomFilterDropdown(
                    items: authController.districtList.value
                        .where((d) => d.id != null)
                        .map((d) => d.id.toString())
                        .toList(),
                    itemNamesMap: districtNamesMap,
                    hintText: AppStrings.T.lbl_district_with_guj,
                    selectedValue: selectedDistrictFilter,
                    onChange: (value) {
                      if (value != null) {
                        selectedDistrictFilter.value = value;
                        authController.selectedDistrict.value = value;
                        selectedSubDistrictFilter.value = null;
                        selectedVillageFilter.value = null;
                        authController.selectedSubDistrict.value = '';
                        authController.selectedVillage.value = '';
                        authController.subDistrictList.value = [];
                        authController.villageList.value = [];
                        authController.fetchSubDistrictList(value);
                      }
                    },
                  );
                }),
                Gap(16.h),
                // Sub-District Filter
                Text(
                  AppStrings.T.lbl_sub_district_with_guj,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF202938),
                  ),
                ),
                Gap(8.h),
                Obx(() {
                  if (authController.isLoadingSubDistrict.value &&
                      authController.subDistrictList.value.isEmpty) {
                    return Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          width: 1.5.w,
                          color: Get.theme.customColors.greyBorder!,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppStrings.T.lbl_please_wait,
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: const Color(0xFF94A3B8),
                            ),
                          ),
                          SizedBox(
                            width: 16.w,
                            height: 16.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final Map<String, String> subDistrictNamesMap = {
                    for (var subDistrict
                        in authController.subDistrictList.value)
                      if (subDistrict.id != null)
                        subDistrict.id.toString():
                            subDistrict.subDistrictName ?? '',
                  };

                  return CustomFilterDropdown(
                    items: authController.subDistrictList.value
                        .where((sd) => sd.id != null)
                        .map((sd) => sd.id.toString())
                        .toList(),
                    itemNamesMap: subDistrictNamesMap,
                    hintText: AppStrings.T.lbl_sub_district_with_guj,
                    selectedValue: selectedSubDistrictFilter,
                    onChange: (value) {
                      if (value != null) {
                        selectedSubDistrictFilter.value = value;
                        authController.selectedSubDistrict.value = value;
                        selectedVillageFilter.value = null;
                        authController.selectedVillage.value = '';
                        authController.villageList.value = [];
                        authController.fetchVillageList(value);
                      }
                    },
                  );
                }),
                Gap(16.h),
                // Village Filter
                Text(
                  AppStrings.T.lbl_vilage_with_guj,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF202938),
                  ),
                ),
                Gap(8.h),
                Obx(() {
                  if (authController.isLoadingVillage.value &&
                      authController.villageList.value.isEmpty) {
                    return Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          width: 1.5.w,
                          color: Get.theme.customColors.greyBorder!,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppStrings.T.lbl_please_wait,
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: const Color(0xFF94A3B8),
                            ),
                          ),
                          SizedBox(
                            width: 16.w,
                            height: 16.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final Map<String, String> villageNamesMap = {
                    for (var village in authController.villageList.value)
                      if (village.id != null)
                        village.id.toString(): village.villageName ?? '',
                  };

                  return CustomFilterDropdown(
                    items: authController.villageList.value
                        .where((v) => v.id != null)
                        .map((v) => v.id.toString())
                        .toList(),
                    itemNamesMap: villageNamesMap,
                    hintText: AppStrings.T.lbl_vilage_with_guj,
                    selectedValue: selectedVillageFilter,
                    onChange: (value) {
                      if (value != null) {
                        selectedVillageFilter.value = value;
                        authController.selectedVillage.value = value;
                      }
                    },
                  );
                }),
                Gap(22.h),
                // Full width Apply Button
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
                    String? districtName;
                    String? subDistrictName;
                    String? villageName;

                    if (selectedDistrictFilter.value != null &&
                        selectedDistrictFilter.value!.isNotEmpty) {
                      final district = authController.districtList.value
                          .firstWhereOrNull(
                            (d) =>
                                d.id?.toString() ==
                                selectedDistrictFilter.value,
                          );
                      districtName =
                          district?.districtName ??
                          selectedDistrictFilter.value;
                    }

                    if (selectedSubDistrictFilter.value != null &&
                        selectedSubDistrictFilter.value!.isNotEmpty) {
                      final subDistrict = authController.subDistrictList.value
                          .firstWhereOrNull(
                            (sd) =>
                                sd.id?.toString() ==
                                selectedSubDistrictFilter.value,
                          );
                      subDistrictName =
                          subDistrict?.subDistrictName ??
                          selectedSubDistrictFilter.value;
                    }

                    if (selectedVillageFilter.value != null &&
                        selectedVillageFilter.value!.isNotEmpty) {
                      final village = authController.villageList.value
                          .firstWhereOrNull(
                            (v) =>
                                v.id?.toString() == selectedVillageFilter.value,
                          );
                      villageName =
                          village?.villageName ?? selectedVillageFilter.value;
                    }

                    controller.applyMemberFilters(
                      district: districtName,
                      subDistrict: subDistrictName,
                      village: villageName,
                    );
                    Get.back();
                  },
                ),
                Gap(10.h),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {
    _scrollController.dispose();
    // Defer reset to avoid "setState called when widget tree was locked" during unmount
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.selectedMemberVillageFilter.value != null ||
          controller.selectedMemberDistrictFilter.value != null) {
        controller.resetMemberFilters();
        controller.memberApi(villageId: '', isRefresh: true);
      }
    });
  }

  @override
  void onInit() {
    controller.memberApi(
      villageId: controller.selectedMemberVillageFilter.value,
    );
    getIt<AuthController>().fetchDistrictList();
  }
}
