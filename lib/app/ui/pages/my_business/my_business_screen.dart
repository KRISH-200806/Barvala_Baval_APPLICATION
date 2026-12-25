import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:sabhaya_parivar/app/ui/widgets/custom_filter_dropdown.dart';
import 'package:sabhaya_parivar/app/ui/widgets/custom_my_business_card.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/utils/helpers/generated/assets.gen.dart';
import 'package:sabhaya_parivar/app/utils/themes/button_theme.dart';

class MyBusinessScreen extends GetItHook<HomeController> {
  MyBusinessScreen({super.key});

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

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
                  color: Get.theme.customColors.black ?? const Color(0xFF202938),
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
                  AppStrings.T.lbl_my_businesses,
                  style: TextStyle(
                    color: Get.theme.customColors.black ?? const Color(0xFF202938),
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                Gap(2.h),
                Obx(() {
                  final allCount = controller.allMyBusinesses.length;
                  final currentFilteredCount = controller.filteredMyBusinesses.length;
                  final count =
                      (controller.selectedMyBusinessCategory.value != null ||
                          controller.selectedMyBusinessSubCategory.value != null ||
                          controller.myBusinessSearchController.text.isNotEmpty)
                      ? currentFilteredCount
                      : allCount;

                  return Text(
                    '$count ${AppStrings.T.lbl_listings} · ${AppStrings.T.lbl_business_gujarati}',
                    style: TextStyle(color: const Color(0xFF64748B), fontSize: 12.sp, fontWeight: FontWeight.w400),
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
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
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
                      color: Get.theme.customColors.primaryColor ?? const Color(0xFF0646A8),
                      size: 24.sp,
                    ),
                  ),
                ),
              ),
              Gap(10.w),
              // Filter Button (Matches Members screen with active count indicator)
              Obx(() {
                int activeFiltersCount = 0;
                if (controller.selectedMyBusinessCategory.value != null) {
                  activeFiltersCount++;
                }
                if (controller.selectedMyBusinessSubCategory.value != null) {
                  activeFiltersCount++;
                }

                return GestureDetector(
                  onTap: () => _openFilterBottomSheet(),
                  child: Container(
                    height: 42.h,
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    decoration: BoxDecoration(
                      color: Get.theme.customColors.primaryColor ?? const Color(0xFF0646A8),
                      borderRadius: BorderRadius.circular(12.r),
                      boxShadow: [
                        BoxShadow(
                          color: (Get.theme.customColors.primaryColor ?? const Color(0xFF0646A8)).withValues(
                            alpha: 0.18,
                          ),
                          blurRadius: 8.r,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.tune_rounded, color: Colors.white, size: 16.sp),
                        Gap(6.w),
                        Text(
                          activeFiltersCount > 0
                              ? "${AppStrings.T.lbl_filter} · $activeFiltersCount"
                              : AppStrings.T.lbl_filter,
                          style: TextStyle(color: Colors.white, fontSize: 13.sp, fontWeight: FontWeight.w600),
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
        // Scrollable Business List
        Expanded(child: _buildBusinessCardList()),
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
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 6.r, offset: const Offset(0, 2)),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      alignment: Alignment.center,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(Icons.search_rounded, color: const Color(0xFF94A3B8), size: 22.sp),
          Gap(10.w),
          Expanded(
            child: TextField(
              controller: controller.myBusinessSearchController,
              onChanged: (value) => controller.filterMyBusinesses(value),
              maxLines: 1,
              minLines: 1,
              textInputAction: TextInputAction.search,
              textAlignVertical: TextAlignVertical.center,
              cursorColor: Get.theme.customColors.primaryColor ?? const Color(0xFF0646A8),
              style: TextStyle(color: const Color(0xFF202938), fontSize: 14.sp, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintText: AppStrings.T.lbl_search_business_or_service,
                hintStyle: TextStyle(color: const Color(0xFF94A3B8), fontSize: 14.sp, fontWeight: FontWeight.w400),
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
            valueListenable: controller.myBusinessSearchController,
            builder: (context, value, child) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return GestureDetector(
                onTap: () {
                  controller.myBusinessSearchController.clear();
                  controller.filterMyBusinesses('');
                },
                child: Padding(
                  padding: EdgeInsets.all(4.w),
                  child: Icon(Icons.close_rounded, color: const Color(0xFF94A3B8), size: 18.sp),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessCardList() {
    return Obx(() {
      final bool isFiltering =
          controller.selectedMyBusinessCategory.value != null ||
          controller.selectedMyBusinessSubCategory.value != null ||
          controller.myBusinessSearchController.text.isNotEmpty;

      final List advertisements = isFiltering && controller.filteredMyBusinesses.isEmpty
          ? []
          : (controller.filteredMyBusinesses.isEmpty && !isFiltering)
          ? (controller.profileData.value.memberData?.businessDetails ?? [])
          : controller.filteredMyBusinesses.toList();

      if (controller.isLoadingUserProfile.value) {
        return ShimmerList(
          itemCount: 4,
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
          itemBuilder: (context, index) => const ShimmerMyBusinessCard(),
        );
      }

      return RefreshIndicator(
        color: Get.theme.customColors.primaryColor,
        backgroundColor: Get.theme.customColors.white,
        onRefresh: () async {
          controller.myBusinessSearchController.clear();
          controller.selectedMyBusinessCategory.value = null;
          controller.selectedMyBusinessSubCategory.value = null;
          controller.filteredMyBusinesses.clear();
          controller.allMyBusinesses.clear();
          if (controller.profileData.value.memberData != null) {
            controller.profileData.value.memberData!.businessDetails.clear();
          }
          await controller.userProfileApi(force: true);
          if (controller.profileData.value.memberData != null) {
            controller.initializeMyBusinesses(controller.profileData.value.memberData!.businessDetails);
          }
        },
        child: advertisements.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: 40.h),
                  CustomEmptyState(
                    imagePath: isFiltering ? AssetConstants.emptySearch : AssetConstants.emptyMyBusiness,
                    title: isFiltering
                        ? AppStrings.T.lbl_no_businesses_match_filters
                        : AppStrings.T.lbl_no_my_businesses_found,
                    subtitle: isFiltering
                        ? AppStrings.T.lbl_no_search_results_subtitle
                        : AppStrings.T.lbl_no_my_businesses_subtitle,
                  ),
                ],
              )
            : ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: advertisements.length,
                itemBuilder: (context, index) {
                  final advertisement = advertisements[index];
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 4.h),
                    child: MyBusinessCard(
                      businessBg: (advertisement.banner == null || advertisement.banner.isEmpty)
                          ? Assets.images.png.other.pngBusinessBg.path
                          : ApiEndPoint.resolveImageUrl(advertisement.banner),
                      businessName: advertisement.name ?? '',
                      address: advertisement.category ?? '',
                      phoneNumber: advertisement.phone ?? '',
                      whatsappNumber: advertisement.whatsapp ?? '',
                      approvalStatus: advertisement.approvalstatus ?? '0',
                      adminNote: advertisement.addminnote ?? '',
                      businessId: advertisement.businessId ?? '',
                      onEdit: () {
                        NavigationService.to.toNamed(
                          AppRoutes.addBusinessScreen,
                          arguments: {
                            'id': advertisement.businessId,
                            'name': advertisement.name,
                            'category': advertisement.category,
                            'sub_category': advertisement.subCategory,
                            'address': advertisement.address,
                            'phone': advertisement.phone,
                            'whatsapp': advertisement.whatsapp,
                            'banner': advertisement.banner,
                          },
                        );
                      },
                    ),
                  );
                },
              ),
      );
    });
  }

  void _openFilterBottomSheet() {
    final tempSelectedCategory = Rxn<String>(controller.selectedMyBusinessCategory.value);
    final tempSelectedSubCategory = Rxn<String>(controller.selectedMyBusinessSubCategory.value);

    // If category already selected, pre-load its subcategories
    if (tempSelectedCategory.value != null &&
        tempSelectedCategory.value!.trim().isNotEmpty) {
      controller.subCategoryApi(id: tempSelectedCategory.value!.trim());
    }

    showModalBottomSheet(
      isScrollControlled: true,
      enableDrag: true,
      context: Get.context!,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16.r))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.T.lbl_filter,
                    style: TextStyle(color: const Color(0xFF202938), fontSize: 18.sp, fontWeight: FontWeight.w600),
                  ),
                  CustomImageView(
                    imagePath: Assets.images.icon.icClose.path,
                    height: 30.h,
                    width: 30.w,
                    color: Get.theme.customColors.greyTextColor,
                    onTap: () => NavigationService.to.back(),
                  ),
                ],
              ),
              Gap(16.h),
              // 1. Main Category Dropdown
              Obx(() {
                final Map<String, String> categoryNamesMap = {
                  for (var category in controller.mainCategoryData.value?.data ?? [])
                    category.id.toString(): category.name ?? '',
                };

                return CustomFilterDropdown(
                  items: controller.mainCategoryData.value?.data?.map((c) => c.id.toString()).toList() ?? [],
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
              // 2. Sub Category Dropdown
              Obx(() {
                final hasMainCategory = tempSelectedCategory.value != null && tempSelectedCategory.value!.isNotEmpty;
                final subCategories = controller.subCategoryData.value?.data;
                final hasSubCategories = subCategories != null && subCategories.isNotEmpty;

                if (!hasMainCategory || !hasSubCategories) {
                  return Opacity(
                    opacity: 0.5,
                    child: IgnorePointer(
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Get.theme.customColors.greyBorder ?? const Color(0xFFE2E8F0),
                            width: 1.5.w,
                          ),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Row(
                          children: [
                            Text(
                              !hasMainCategory
                                  ? AppStrings.T.lbl_select_main_category_first
                                  : (controller.isLoadingSubCategory.value
                                        ? AppStrings.T.lbl_loading_categories
                                        : AppStrings.T.lbl_no_sub_categories_available),
                              style: Get.theme.textTheme.bodyMedium!.copyWith(
                                fontSize: 16.sp,
                                color: Get.theme.customColors.black,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const Spacer(),
                            CustomImageView(
                              imagePath: AssetConstants.icCaretCircleDown,
                              color: Get.theme.customColors.subGreyColor,
                              height: 24.h,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                final Map<String, String> subCategoryNamesMap = {
                  for (var subCategory in subCategories) subCategory.id.toString(): subCategory.name ?? '',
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
              Gap(22.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 120.w,
                    height: 40.h,
                    child: CustomElevatedButton(
                      text: AppStrings.T.lbl_reset,
                      buttonTextStyle: Get.theme.textTheme.labelSmall!.copyWith(
                        color: AppColors.primaryBlue,
                      ),
                      buttonStyle: ButtonThemeHelper.secondaryButtonStyleR(Get.context!),
                      onPressed: () {
                        tempSelectedCategory.value = null;
                        tempSelectedSubCategory.value = null;
                        controller.selectedMyBusinessCategory.value = null;
                        controller.selectedMyBusinessSubCategory.value = null;
                        controller.subCategoryData.value = null;
                        controller.filterMyBusinesses();
                      },
                    ),
                  ),
                  Gap(20.w),
                  SizedBox(
                    width: 120.w,
                    height: 40.h,
                    child: CustomElevatedButton(
                      text: AppStrings.T.lbl_apply,
                      buttonTextStyle: Get.theme.textTheme.labelSmall!.copyWith(color: Get.theme.customColors.white),
                      buttonStyle: ButtonThemeHelper.primaryButtonStyleR(Get.context!),
                      onPressed: () {
                        controller.selectedMyBusinessCategory.value = tempSelectedCategory.value;
                        controller.selectedMyBusinessSubCategory.value = tempSelectedSubCategory.value;
                        controller.filterMyBusinesses();
                        NavigationService.to.back();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.selectedMyBusinessCategory.value = null;
      controller.selectedMyBusinessSubCategory.value = null;
      if (controller.myBusinessSearchController.text.isNotEmpty) {
        controller.myBusinessSearchController.clear();
      }
    });
  }

  @override
  void onInit() {
    // Load main categories if not already loaded
    if (controller.mainCategoryData.value == null) {
      controller.mainCategoryApi();
    }

    // Initial load
    controller.userProfileApi().then((_) {
      if (controller.profileData.value.memberData != null) {
        controller.initializeMyBusinesses(controller.profileData.value.memberData!.businessDetails);
      }
    });

    // Listen for profile data changes and auto-refresh business list
    ever(controller.profileData, (_) {
      if (controller.profileData.value.memberData != null) {
        controller.initializeMyBusinesses(controller.profileData.value.memberData!.businessDetails);
      }
    });
  }
}
