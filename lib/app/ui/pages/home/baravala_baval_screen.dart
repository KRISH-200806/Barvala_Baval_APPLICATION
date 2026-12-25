import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:baravala_baval/app/data/models/profile/profile_model.dart';
import 'package:baravala_baval/app/ui/widgets/custom_filter_dropdown.dart';
import 'package:baravala_baval/app/ui/widgets/custom_user_card.dart';
import 'package:baravala_baval/app/utils/helpers/exporter.dart';
import 'package:baravala_baval/app/utils/themes/button_theme.dart';

class BaravalaBavalScreen extends GetItHook<HomeController> {
  BaravalaBavalScreen({super.key});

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
              controller.selectedMemberDistrictFilter.value != null ||
              controller.activeMemberBusinessFilterId != null) {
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
                  controller.debouncedMemberSearch('');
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
          villageId: controller.selectedMemberVillageFilter.value,
          businessId: controller.activeMemberBusinessFilterId,
          categoryId: controller.selectedMemberBusinessCategoryFilter.value,
          subCategoryId:
              controller.selectedMemberBusinessSubCategoryFilter.value,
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

  /// Business Filter Bottom Sheet (Main Category -> Sub-Category)
  void _openFilterBottomSheet() {
    if (controller.mainCategoryData.value == null ||
        controller.mainCategoryData.value?.data == null ||
        controller.mainCategoryData.value!.data!.isEmpty) {
      controller.mainCategoryApi();
    }

    final tempSelectedCategory = Rxn<String>(
      controller.selectedMemberBusinessCategoryFilter.value,
    );
    final tempSelectedSubCategory = Rxn<String>(
      controller.selectedMemberBusinessSubCategoryFilter.value,
    );

    if (tempSelectedCategory.value != null &&
        tempSelectedCategory.value!.trim().isNotEmpty) {
      controller.subCategoryApi(id: tempSelectedCategory.value!.trim());
    }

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
                        tempSelectedCategory.value = null;
                        tempSelectedSubCategory.value = null;
                        controller.resetMemberFilters();
                        NavigationService.to.back();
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
                // Main Category Filter
                Text(
                  AppStrings.T.lbl_select_main_category,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF202938),
                  ),
                ),
                Gap(8.h),
                Obx(() {
                  final categories =
                      controller.mainCategoryData.value?.data ?? [];
                  final Map<String, String> categoryNamesMap = {
                    for (var category in categories)
                      if (category.id != null)
                        category.id.toString(): category.name ?? '',
                  };

                  return CustomFilterDropdown(
                    items: categories
                        .where((c) => c.id != null)
                        .map((c) => c.id.toString())
                        .toList(),
                    itemNamesMap: categoryNamesMap,
                    hintText: AppStrings.T.lbl_select_main_category,
                    selectedValue: tempSelectedCategory,
                    onChange: (value) {
                      if (value != null && value.trim().isNotEmpty) {
                        tempSelectedCategory.value = value;
                        tempSelectedSubCategory.value = null;
                        controller.subCategoryData.value = null;
                        controller.subCategoryApi(id: value.trim());
                      }
                    },
                  );
                }),
                Gap(16.h),
                // Sub-Category Filter
                Text(
                  AppStrings.T.lbl_select_sub_category,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF202938),
                  ),
                ),
                Gap(8.h),
                Obx(() {
                  final hasMainCategory =
                      tempSelectedCategory.value != null &&
                      tempSelectedCategory.value!.isNotEmpty;
                  final subCategories = controller.subCategoryData.value?.data;
                  final hasSubCategories =
                      subCategories != null && subCategories.isNotEmpty;

                  if (!hasMainCategory || !hasSubCategories) {
                    return Opacity(
                      opacity: 0.5,
                      child: IgnorePointer(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            vertical: 12.h,
                            horizontal: 16.w,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color:
                                  Get.theme.customColors.greyBorder ??
                                  const Color(0xFFE2E8F0),
                              width: 1.5.w,
                            ),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Row(
                            children: [
                              Text(
                                !hasMainCategory
                                    ? AppStrings
                                          .T
                                          .lbl_select_main_category_first
                                    : (controller.isLoadingSubCategory.value
                                          ? AppStrings.T.lbl_loading_categories
                                          : AppStrings
                                                .T
                                                .lbl_no_sub_categories_available),
                                style: Get.theme.textTheme.bodyMedium!.copyWith(
                                  fontSize: 16.sp,
                                  color: Get.theme.customColors.black,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              const Spacer(),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 24.sp,
                                color: const Color(0xFF64748B),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  final Map<String, String> subCategoryNamesMap = {
                    for (var subCategory in subCategories)
                      if (subCategory.id != null)
                        subCategory.id.toString(): subCategory.name ?? '',
                  };

                  return CustomFilterDropdown(
                    items: subCategories
                        .where((sc) => sc.id != null)
                        .map((sc) => sc.id.toString())
                        .toList(),
                    itemNamesMap: subCategoryNamesMap,
                    hintText: AppStrings.T.lbl_select_sub_category,
                    selectedValue: tempSelectedSubCategory,
                    onChange: (value) {
                      if (value != null) {
                        tempSelectedSubCategory.value = value;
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
                    controller.applyMemberBusinessFilter(
                      categoryId: tempSelectedCategory.value,
                      subCategoryId: tempSelectedSubCategory.value,
                    );
                    NavigationService.to.back();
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
          controller.selectedMemberDistrictFilter.value != null ||
          controller.activeMemberBusinessFilterId != null) {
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
    controller.mainCategoryApi();
  }
}
