import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:sabhaya_parivar/app/ui/widgets/custom_business_card.dart';
import 'package:sabhaya_parivar/app/ui/widgets/custom_filter_dropdown.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/utils/helpers/generated/assets.gen.dart';
import 'package:sabhaya_parivar/app/utils/themes/button_theme.dart';

class BusinessScreen extends GetItHook<HomeController> {
  BusinessScreen({super.key});

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();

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
      child: Form(
        key: _formKey,
        child: Scaffold(
          backgroundColor: const Color(0xFFFFFFFF),
          resizeToAvoidBottomInset: true,
          appBar: _buildAppBar(context),
          body: _buildBody(context),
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
                  AppStrings.T.lbl_business,
                  style: TextStyle(
                    color:
                        Get.theme.customColors.black ?? const Color(0xFF202938),
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                Gap(2.h),
                Obx(() {
                  final int count;
                  if (controller.filteredBusinessData.value != null) {
                    final filtered = controller.filteredBusinessData.value!;
                    count = (filtered.count > 0)
                        ? filtered.count
                        : (filtered.results?.advertisements.length ?? 0);
                  } else {
                    count = controller.totalBusinessCount;
                  }
                  return Text(
                    '$count ${AppStrings.T.lbl_listings} · ${AppStrings.T.lbl_business_gujarati}',
                    style: TextStyle(
                      color: const Color(0xFF64748B),
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  );
                }),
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
              // Add Button (Square with + icon)
              GestureDetector(
                onTap: () {
                  NavigationService.to.toNamed(AppRoutes.addBusinessScreen);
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
                      Icons.add_rounded,
                      color:
                          Get.theme.customColors.primaryColor ??
                          const Color(0xFF0646A8),
                      size: 24.sp,
                    ),
                  ),
                ),
              ),
              Gap(10.w),
              // Filter Button (Matches Members screen exactly)
              Obx(() {
                final bool isFiltered =
                    controller.selectedBusinessType.value != null ||
                    controller.selectedVillage.value != null ||
                    controller.selectedRegisterVillage.value != null;
                return GestureDetector(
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
                          isFiltered
                              ? "${AppStrings.T.lbl_filter} · Active"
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

  Widget _buildBody(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Clean Search Field
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
          child: _buildSearchField(),
        ),
        // Scrollable ListView for businesses
        _buildBusinessCardList(),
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
              onChanged: (value) => controller.debouncedBusinessSearch(value),
              onSubmitted: (value) => controller.debouncedBusinessSearch(value),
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
                hintText: AppStrings.T.lbl_search_business_or_service,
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
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller.searchController,
            builder: (context, value, child) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return GestureDetector(
                onTap: () {
                  controller.searchController.clear();
                  controller.debouncedBusinessSearch('');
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

  Expanded _buildBusinessCardList() {
    return Expanded(
      child: Obx(() {
        final dataToShow =
            controller.filteredBusinessData.value ??
            controller.businessData.value;
        final advertisements = dataToShow?.results?.advertisements;

        if (controller.isLoadingBusiness.value) {
          return ShimmerList(
            itemCount: 4,
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            itemBuilder: (context, index) => const ShimmerMyBusinessCard(),
          );
        }

        final bool isSearchingOrFiltered =
            controller.searchController.text.isNotEmpty ||
            controller.filteredBusinessData.value != null ||
            controller.selectedBusinessType.value != null ||
            controller.selectedVillage.value != null ||
            controller.selectedRegisterVillage.value != null;

        return RefreshIndicator(
          color: Get.theme.customColors.primaryColor,
          backgroundColor: Get.theme.customColors.white,
          onRefresh: () async {
            await Future.wait([
              controller.businessViewApi(
                businessId:
                    controller.selectedVillage.value ??
                    controller.selectedBusinessType.value,
                villageId: controller.selectedRegisterVillage.value,
                searchQuery: controller.searchController.text.isEmpty
                    ? null
                    : controller.searchController.text,
                isRefresh: true,
              ),
              controller.userProfileApi(force: true),
            ]);
          },
          child: (advertisements == null || advertisements.isEmpty)
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(height: 40.h),
                    CustomEmptyState(
                      imagePath: isSearchingOrFiltered
                          ? AssetConstants.emptySearch
                          : AssetConstants.emptyBusiness,
                      title: isSearchingOrFiltered
                          ? AppStrings.T.lbl_no_businesses_match_filters
                          : AppStrings.T.lbl_no_businesses_found,
                      subtitle: isSearchingOrFiltered
                          ? AppStrings.T.lbl_no_search_results_subtitle
                          : AppStrings.T.lbl_no_businesses_subtitle,
                    ),
                  ],
                )
              : NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification scrollInfo) {
                    if (!controller.isLoadingMoreBusinesses.value &&
                        !controller.isLoadingBusiness.value &&
                        controller.hasMoreBusinesses.value &&
                        scrollInfo.metrics.pixels >=
                            scrollInfo.metrics.maxScrollExtent - 200) {
                      controller.loadMoreBusinesses(
                        businessId:
                            controller.selectedVillage.value ??
                            controller.selectedBusinessType.value,
                        villageId: controller.selectedRegisterVillage.value,
                        searchQuery: controller.searchController.text.isEmpty
                            ? null
                            : controller.searchController.text,
                      );
                    }
                    return false;
                  },
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 8.h,
                    ),
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: advertisements.length + 1,
                    itemBuilder: (context, index) {
                      if (index == advertisements.length) {
                        return Obx(
                          () => PaginationBottomLoader(
                            isLoading: controller.isLoadingMoreBusinesses.value,
                            shimmer: const ShimmerBusinessCard(),
                            verticalPadding: 8.h,
                          ),
                        );
                      }

                      final advertisement = advertisements[index];
                      final isOwner = controller.isBusinessOwner(advertisement);
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 6.h),
                        child: BusinessCard(
                          businessId: advertisement.id,
                          isOwner: isOwner,
                          width: double.infinity,
                          businessBg: advertisement.banner.isNotEmpty
                              ? ApiEndPoint.resolveImageUrl(
                                  advertisement.banner,
                                )
                              : Assets.images.png.other.pngBusinessBg.path,
                          profileImage:
                              advertisement.profile.isNotEmpty &&
                                  !advertisement.profile.contains('icUser')
                              ? ApiEndPoint.resolveImageUrl(
                                  advertisement.profile,
                                )
                              : AssetConstants.svgUserApproval,
                          businessName: advertisement.businessName,
                          ownerName: advertisement.name,
                          address: advertisement.village,
                          phoneNumber: advertisement.phone,
                          whatsappNumber: advertisement.whatsapp,
                          onTap: () {
                            NavigationService.to.toNamed(
                              AppRoutes.businessDetailsScreen,
                              arguments: advertisement,
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
        );
      }),
    );
  }

  void _openFilterBottomSheet() {
    if (controller.mainCategoryData.value == null ||
        controller.mainCategoryData.value?.data == null ||
        controller.mainCategoryData.value!.data!.isEmpty) {
      controller.mainCategoryApi();
    }
    if (controller.registerVillageData.value == null ||
        controller.registerVillageData.value?.data == null ||
        controller.registerVillageData.value!.data!.isEmpty) {
      controller.registerVillageApi();
    }

    // Retain currently applied filters in bottom sheet
    final tempSelectedCategory = Rxn<String>(
      controller.selectedBusinessType.value,
    );
    final tempSelectedSubCategory = Rxn<String>(
      controller.selectedVillage.value,
    );
    final tempSelectedRegisterVillage = Rxn<String>(
      controller.selectedRegisterVillage.value,
    );

    // If category already selected, pre-load its subcategories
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
                        // Reset temp variables
                        tempSelectedCategory.value = null;
                        tempSelectedSubCategory.value = null;
                        tempSelectedRegisterVillage.value = null;
                        // Reset controller variables and re-fetch unfiltered API data
                        controller.resetFilters();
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
                  // Create map of category IDs to names
                  Map<String, String> categoryNamesMap = {
                    for (var category
                        in controller.mainCategoryData.value?.data ?? [])
                      category.id.toString(): category.name ?? '',
                  };

                  return CustomFilterDropdown(
                    items:
                        controller.mainCategoryData.value?.data
                            ?.map((c) => c.id.toString())
                            .toList() ??
                        [],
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

                  // Create map of sub-category IDs to names
                  Map<String, String> subCategoryNamesMap = {
                    for (var subCategory in subCategories)
                      subCategory.id.toString(): subCategory.name ?? '',
                  };

                  return CustomFilterDropdown(
                    items: subCategories.map((sc) => sc.id.toString()).toList(),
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
                Gap(16.h),
                // Register Village Filter
                Text(
                  AppStrings.T.lbl_select_register_village,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF202938),
                  ),
                ),
                Gap(8.h),
                Obx(() {
                  final villages =
                      controller.registerVillageData.value?.data ?? [];
                  // Create map: area_id (value) -> display name with format "Village (Sub-District)"
                  final Map<String, String> registerVillageNamesMap = {
                    for (var village in villages)
                      if (village.areaId != null)
                        village.areaId.toString():
                            (village.subDistrictName != null &&
                                village.subDistrictName!.isNotEmpty)
                            ? '${village.areaName ?? ''} (${village.subDistrictName})'
                            : (village.areaName ?? ''),
                  };

                  return CustomFilterDropdown(
                    items: villages
                        .where((v) => v.areaId != null)
                        .map((v) => v.areaId.toString())
                        .toList(),
                    itemNamesMap: registerVillageNamesMap,
                    hintText: AppStrings.T.lbl_select_register_village,
                    selectedValue: tempSelectedRegisterVillage,
                    onChange: (value) {
                      if (value != null) {
                        tempSelectedRegisterVillage.value = value;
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
                    // Apply temp selections to controller
                    controller.selectedBusinessType.value =
                        tempSelectedCategory.value;
                    controller.selectedVillage.value =
                        tempSelectedSubCategory.value;
                    controller.selectedRegisterVillage.value =
                        tempSelectedRegisterVillage.value;
                    // Apply filters
                    controller.applyFilters();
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
  void onInit() {
    controller.businessViewApi();
    controller.mainCategoryApi(); // Load main categories on init
    controller.registerVillageApi(); // Load register villages for filter
  }

  @override
  void onDispose() {
    _scrollController.dispose();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.searchController.text.isNotEmpty) {
        controller.searchController.clear();
      }
      controller.resetFilters();
      controller.businessViewApi();
    });
  }
}
