import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/controllers/business_controller.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:sabhaya_parivar/app/data/models/business_model/category_model.dart';
import 'package:sabhaya_parivar/app/data/models/business_model/sub_catrgory_model.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/utils/themes/button_theme.dart';

class AddBusinessScreen extends GetItHook<BusinessController> {
  final Map<String, dynamic>? _constructorBusinessData;

  AddBusinessScreen({super.key, Map<String, dynamic>? businessData})
    : _constructorBusinessData = businessData;

  Map<String, dynamic>? get businessData =>
      _constructorBusinessData ??
      (Get.arguments is Map<String, dynamic>
          ? Get.arguments as Map<String, dynamic>
          : null);

  bool get isEditMode => businessData != null;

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
      toolbarHeight: 70.h,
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
                  isEditMode
                      ? AppStrings.T.lbl_edit_business
                      : AppStrings.T.lbl_add_business,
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
                  isEditMode
                      ? 'Update business details · વ્યવસાય સુધારો'
                      : 'Register your business · વ્યવસાય નોંધણી',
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
    );
  }

  Widget _buildBody(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Business Name
          _buildSectionHeader('BUSINESS NAME'),
          _buildBoxCard(
            child: TextFormField(
              controller: controller.businessNameController,
              textInputAction: TextInputAction.next,
              style: TextStyle(
                color: const Color(0xFF202938),
                fontSize: 14.5.sp,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'e.g. Sabhaya Realty',
                hintStyle: TextStyle(
                  color: const Color(0xFF94A3B8),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 14.h,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return AppStrings.T.lbl_please_enter_business_name;
                }
                return null;
              },
            ),
          ),
          Gap(6.h),

          // 2. Category (Main + Sub in a grouped box card)
          _buildSectionHeader('CATEGORY'),
          _buildCategoryCard(context),
          Gap(6.h),

          // 3. Contact (Phone + WhatsApp in a grouped box card)
          _buildSectionHeader('CONTACT'),
          _buildContactCard(),
          Gap(6.h),

          // 4. Address (Multi-line box card)
          _buildSectionHeader('ADDRESS'),
          _buildBoxCard(
            child: TextFormField(
              controller: controller.businessAddressController,
              textInputAction: TextInputAction.done,
              maxLines: 3,
              minLines: 3,
              maxLength: 250,
              buildCounter:
                  (
                    context, {
                    required currentLength,
                    required isFocused,
                    maxLength,
                  }) => null,
              style: TextStyle(
                color: const Color(0xFF202938),
                fontSize: 14.5.sp,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'Shop / plot, area, city',
                hintStyle: TextStyle(
                  color: const Color(0xFF94A3B8),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 14.h,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter business address';
                }
                return null;
              },
            ),
          ),
          Gap(6.h),

          // 5. Business Banner (Below Address)
          _buildSectionHeader('BUSINESS BANNER'),
          _buildBannerImagePicker(),
          Gap(16.h),

          // 6. Committee Review Note
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 16.sp,
                color: const Color(0xFF94A3B8),
              ),
              Gap(6.w),
              Expanded(
                child: Text(
                  'A committee admin reviews and approves new listings.',
                  style: TextStyle(
                    color: const Color(0xFF64748B),
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          Gap(20.h),

          // 7. Submit Action Button
          Obx(() {
            return CustomElevatedButton(
              isLoading: controller.isLoading.value,
              isDisabled: controller.isLoading.value,
              text: isEditMode
                  ? AppStrings.T.lbl_update_business
                  : AppStrings.T.lbl_create_business,
              buttonTextStyle: Get.theme.textTheme.labelLarge!.copyWith(
                color: Get.theme.customColors.white,
                fontWeight: FontWeight.w600,
                fontSize: 15.sp,
              ),
              buttonStyle: ButtonThemeHelper.primaryButtonStyleR(Get.context!),
              onPressed: () {
                if (_formKey.currentState?.validate() ?? false) {
                  if (isEditMode) {
                    if (controller.validateBusinessForm(isEditMode: true)) {
                      final rawId = businessData?['id'];
                      final String? id = rawId?.toString().trim();
                      if (id != null && id.isNotEmpty) {
                        controller.updateBusiness(id);
                      } else {
                        AppSnackbar.showError(
                          title: AppStrings.T.lbl_error,
                          message: 'Invalid business ID',
                        );
                      }
                    }
                  } else {
                    if (controller.validateBusinessForm(isEditMode: false)) {
                      controller.createBusiness();
                    }
                  }
                }
              },
            );
          }),
          Gap(30.h),
        ],
      ),
    );
  }

  /// Section Header with uppercase small label (e.g. "BUSINESS NAME", "CATEGORY")
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, top: 12.h, bottom: 8.h),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: const Color(0xFF64748B),
          fontSize: 11.5.sp,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  /// Box Card container with rounded corners and subtle border
  Widget _buildBoxCard({required Widget child}) {
    return Container(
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
      child: ClipRRect(borderRadius: BorderRadius.circular(14.r), child: child),
    );
  }

  /// Grouped Category Card (Main + Sub)
  Widget _buildCategoryCard(BuildContext context) {
    return _buildBoxCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Row 1: Main Category
          InkWell(
            onTap: () => _openCategoryBottomSheet(context),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              child: Row(
                children: [
                  SizedBox(
                    width: 70.w,
                    child: Text(
                      'Main',
                      style: TextStyle(
                        color: const Color(0xFF94A3B8),
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Obx(() {
                      final hasValue =
                          controller.selectedCategoryName.value.isNotEmpty;
                      return Text(
                        hasValue
                            ? controller.selectedCategoryName.value
                            : 'Select main category',
                        style: TextStyle(
                          color: hasValue
                              ? const Color(0xFF202938)
                              : const Color(0xFF94A3B8),
                          fontSize: 14.sp,
                          fontWeight: hasValue
                              ? FontWeight.w500
                              : FontWeight.w400,
                        ),
                      );
                    }),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: const Color(0xFF94A3B8),
                    size: 20.sp,
                  ),
                ],
              ),
            ),
          ),
          const Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFFF8FAFC),
            indent: 16,
            endIndent: 16,
          ),
          // Row 2: Sub Category
          InkWell(
            onTap: () => _openSubCategoryBottomSheet(context),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              child: Row(
                children: [
                  SizedBox(
                    width: 70.w,
                    child: Text(
                      'Sub',
                      style: TextStyle(
                        color: const Color(0xFF94A3B8),
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Obx(() {
                      final hasMain =
                          controller.selectedCategoryId.value.isNotEmpty;
                      final hasValue =
                          controller.selectedSubCategoryName.value.isNotEmpty;
                      return Text(
                        hasValue
                            ? controller.selectedSubCategoryName.value
                            : (hasMain
                                  ? 'Select sub category'
                                  : 'Select main category first'),
                        style: TextStyle(
                          color: hasValue
                              ? const Color(0xFF202938)
                              : const Color(0xFF94A3B8),
                          fontSize: 14.sp,
                          fontWeight: hasValue
                              ? FontWeight.w500
                              : FontWeight.w400,
                        ),
                      );
                    }),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: const Color(0xFF94A3B8),
                    size: 20.sp,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Grouped Contact Card (Phone + WhatsApp)
  Widget _buildContactCard() {
    return _buildBoxCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Row 1: Phone
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                SizedBox(
                  width: 80.w,
                  child: Text(
                    'Phone',
                    maxLines: 1,
                    style: TextStyle(
                      color: const Color(0xFF94A3B8),
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Gap(12.w),
                Expanded(
                  child: TextFormField(
                    controller: controller.businessPhoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    maxLength: 10,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    buildCounter:
                        (
                          context, {
                          required currentLength,
                          required isFocused,
                          maxLength,
                        }) => null,
                    style: TextStyle(
                      color: const Color(0xFF202938),
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      hintText: '10-digit number',
                      hintStyle: TextStyle(
                        color: const Color(0xFF94A3B8),
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                      ),
                      contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return AppStrings.T.lbl_please_enter_phone_number;
                      }
                      if (value.length != 10) {
                        return AppStrings.T.lbl_phone_number_must_be_10_digits;
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFFF8FAFC),
            indent: 16,
            endIndent: 16,
          ),
          // Row 2: WhatsApp
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                SizedBox(
                  width: 80.w,
                  child: Text(
                    'WhatsApp',
                    maxLines: 1,
                    style: TextStyle(
                      color: const Color(0xFF94A3B8),
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Gap(12.w),
                Expanded(
                  child: TextFormField(
                    controller: controller.businessWhatsappController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    maxLength: 10,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    buildCounter:
                        (
                          context, {
                          required currentLength,
                          required isFocused,
                          maxLength,
                        }) => null,
                    style: TextStyle(
                      color: const Color(0xFF202938),
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Same as phone',
                      hintStyle: TextStyle(
                        color: const Color(0xFF94A3B8),
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                      ),
                      contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter WhatsApp number';
                      }
                      if (value.length != 10) {
                        return AppStrings
                            .T
                            .lbl_whatsapp_number_must_be_10_digits;
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Banner Picker (Below Address)
  Widget _buildBannerImagePicker() {
    return Obx(() {
      final selectedFile = controller.selectedBannerImage.value;
      final hasExistingBanner =
          isEditMode &&
          businessData != null &&
          businessData!['banner'] != null &&
          businessData!['banner'].toString().isNotEmpty;

      if (selectedFile != null) {
        return Container(
          height: 180.h,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.file(selectedFile, fit: BoxFit.cover),
                Positioned(
                  top: 10.h,
                  right: 10.w,
                  child: GestureDetector(
                    onTap: () => controller.selectedBannerImage.value = null,
                    child: Container(
                      padding: EdgeInsets.all(6.w),
                      decoration: const BoxDecoration(
                        color: Color(0x99000000),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 18.sp,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }

      if (hasExistingBanner) {
        return Container(
          height: 180.h,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.w),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomImageView(
                  imagePath: ApiEndPoint.resolveImageUrl(
                    businessData!['banner']?.toString(),
                  ),
                  fit: BoxFit.cover,
                ),
                Positioned(
                  top: 10.h,
                  right: 10.w,
                  child: GestureDetector(
                    onTap: () =>
                        controller.pickBannerImage(ImageSource.gallery),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x99000000),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.edit, color: Colors.white, size: 14.sp),
                          Gap(4.w),
                          Text(
                            'Change',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }

      return GestureDetector(
        onTap: () => controller.pickBannerImage(ImageSource.gallery),
        child: CustomPaint(
          painter: _DashedBorderPainter(
            color: const Color(0xFFCBD5E1),
            radius: 16.r,
          ),
          child: Container(
            height: 130.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_photo_alternate_outlined,
                  size: 34.sp,
                  color: const Color(0xFF0646A8),
                ),
                Gap(8.h),
                Text(
                  'Add business banner',
                  style: TextStyle(
                    color: const Color(0xFF0646A8),
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Gap(4.h),
                Text(
                  'Tap to upload image',
                  style: TextStyle(
                    color: const Color(0xFF64748B),
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  /// Generic Searchable Bottom Sheet for Categories & SubCategories
  void _openSearchableBottomSheet<T>({
    required BuildContext context,
    required String title,
    required String searchHint,
    required String notFoundText,
    required List<T> items,
    required String Function(T item) nameExtractor,
    required String Function(T item) idExtractor,
    required String currentSelectedId,
    required void Function(T item) onSelected,
  }) {
    FocusScope.of(context).unfocus();
    final searchController = TextEditingController();
    final RxString searchQuery = ''.obs;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.55,
              child: Column(
                children: [
                  Gap(12.h),
                  Center(
                    child: Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 12.h, 16.w, 8.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF202938),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.of(ctx).pop(),
                          child: Padding(
                            padding: EdgeInsets.all(4.w),
                            child: Icon(
                              Icons.close_rounded,
                              color: const Color(0xFF94A3B8),
                              size: 20.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 6.h,
                    ),
                    child: TextField(
                      controller: searchController,
                      autofocus: false,
                      onChanged: (val) => searchQuery.value = val.trim(),
                      style: TextStyle(
                        fontSize: 14.5.sp,
                        color: const Color(0xFF202938),
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        hintText: searchHint,
                        hintStyle: TextStyle(
                          fontSize: 14.sp,
                          color: const Color(0xFF94A3B8),
                          fontWeight: FontWeight.w400,
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: const Color(0xFF94A3B8),
                          size: 20.sp,
                        ),
                        suffixIcon: Obx(() {
                          if (searchQuery.value.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return GestureDetector(
                            onTap: () {
                              searchController.clear();
                              searchQuery.value = '';
                            },
                            child: Icon(
                              Icons.clear_rounded,
                              size: 18.sp,
                              color: const Color(0xFF94A3B8),
                            ),
                          );
                        }),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 10.h,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: const BorderSide(
                            color: Color(0xFF0646A8),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Divider(
                    height: 12,
                    thickness: 1,
                    color: Color(0xFFF8FAFC),
                  ),
                  Expanded(
                    child: Obx(() {
                      final q = searchQuery.value.toLowerCase().trim();
                      final List<T> filteredList;
                      if (q.isEmpty) {
                        filteredList = List.from(items);
                      } else {
                        filteredList = items.where((item) {
                          final name = nameExtractor(item).toLowerCase();
                          return name.contains(q);
                        }).toList();

                        // Bring prefix matches to top, then alphabetical
                        filteredList.sort((a, b) {
                          final aName = nameExtractor(a).toLowerCase().trim();
                          final bName = nameExtractor(b).toLowerCase().trim();
                          final aStarts = aName.startsWith(q);
                          final bStarts = bName.startsWith(q);
                          if (aStarts && !bStarts) return -1;
                          if (!aStarts && bStarts) return 1;
                          return aName.compareTo(bName);
                        });
                      }

                      if (filteredList.isEmpty) {
                        return Center(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(
                              vertical: 16.h,
                              horizontal: 20.w,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.search_off_rounded,
                                  size: 36.sp,
                                  color: const Color(0xFF94A3B8),
                                ),
                                Gap(8.h),
                                Text(
                                  notFoundText,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: const Color(0xFF64748B),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Gap(4.h),
                                Text(
                                  'Try searching with a different keyword',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: const Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return ListView.separated(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 6.h,
                        ),
                        physics: const BouncingScrollPhysics(),
                        itemCount: filteredList.length,
                        separatorBuilder: (_, __) => const Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0xFFF8FAFC),
                        ),
                        itemBuilder: (context, index) {
                          final item = filteredList[index];
                          final itemId = idExtractor(item);
                          final itemName = nameExtractor(item);
                          final isSelected = itemId == currentSelectedId;
                          return InkWell(
                            onTap: () {
                              onSelected(item);
                              Navigator.of(ctx).pop();
                            },
                            borderRadius: BorderRadius.circular(8.r),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 14.h,
                                horizontal: 4.w,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      itemName,
                                      style: TextStyle(
                                        fontSize: 14.5.sp,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? const Color(0xFF0646A8)
                                            : const Color(0xFF202938),
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    Icon(
                                      Icons.check_circle_rounded,
                                      color: const Color(0xFF0646A8),
                                      size: 20.sp,
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  ),
                  Gap(12.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Category Bottom Sheet
  void _openCategoryBottomSheet(BuildContext context) {
    final categories = controller.mainCategoryData.value?.data ?? [];
    if (categories.isEmpty) {
      if (controller.isLoadingMainCategory.value) {
        AppSnackbar.showWarning(
          title: 'Loading',
          message: 'Loading categories, please wait...',
        );
      } else {
        controller.loadMainCategories();
      }
      return;
    }

    _openSearchableBottomSheet<MainCategory>(
      context: context,
      title: "Select Main Category",
      searchHint: "Search category...",
      notFoundText: "No category found",
      items: categories,
      nameExtractor: (cat) => cat.name ?? '',
      idExtractor: (cat) => cat.id.toString(),
      currentSelectedId: controller.selectedCategoryId.value,
      onSelected: (cat) {
        controller.onCategorySelected(cat.id.toString(), cat.name ?? '');
      },
    );
  }

  /// Sub-Category Bottom Sheet
  void _openSubCategoryBottomSheet(BuildContext context) {
    if (controller.selectedCategoryId.value.isEmpty) {
      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_select_main_category_first,
      );
      return;
    }

    final subCategories = controller.subCategoryData.value?.data ?? [];
    if (subCategories.isEmpty) {
      if (controller.isLoadingSubCategory.value) {
        AppSnackbar.showWarning(
          title: 'Loading',
          message: 'Loading sub-categories, please wait...',
        );
      } else {
        AppSnackbar.showWarning(
          title: 'Notice',
          message: 'No sub-categories available for this category',
        );
      }
      return;
    }

    _openSearchableBottomSheet<SubCategory>(
      context: context,
      title: "Select Sub Category",
      searchHint: "Search sub-category...",
      notFoundText: "No sub-category found",
      items: subCategories,
      nameExtractor: (subCat) => subCat.name ?? '',
      idExtractor: (subCat) => subCat.id.toString(),
      currentSelectedId: controller.selectedSubCategoryId.value,
      onSelected: (subCat) {
        controller.onSubCategorySelected(
          subCat.id.toString(),
          subCat.name ?? '',
        );
      },
    );
  }

  @override
  bool get canDisposeController => true;

  @override
  void onDispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.clearBusinessForm();
    });
  }

  @override
  void onInit() async {
    // Load main categories first
    await controller.loadMainCategories();

    // Populate fields if in edit mode
    final data = businessData;
    if (data != null) {
      controller.businessNameController.text = data['name']?.toString() ?? '';
      controller.businessAddressController.text =
          data['address']?.toString() ?? '';
      controller.businessPhoneController.text = data['phone']?.toString() ?? '';
      controller.businessWhatsappController.text =
          data['whatsapp']?.toString() ?? '';

      // Match category & subcategory
      if (data['category'] != null && data['category'].toString().isNotEmpty) {
        final categoryName = data['category'].toString();

        try {
          final categories = controller.mainCategoryData.value?.data ?? [];
          if (categories.isNotEmpty) {
            final matchedCategory = categories.firstWhere(
              (cat) =>
                  cat.name?.toLowerCase().trim() ==
                      categoryName.toLowerCase().trim() ||
                  cat.id.toString() == categoryName,
              orElse: () => categories.first,
            );

            controller.selectedCategoryId.value = matchedCategory.id.toString();
            controller.selectedCategoryName.value = matchedCategory.name ?? '';

            if (matchedCategory.id != null) {
              await controller.loadSubCategories(matchedCategory.id!);

              if (data['sub_category'] != null &&
                  data['sub_category'].toString().isNotEmpty) {
                final subCategoryName = data['sub_category'].toString();
                final subCategories =
                    controller.subCategoryData.value?.data ?? [];
                if (subCategories.isNotEmpty) {
                  final matchedSubCategory = subCategories.firstWhere(
                    (subCat) =>
                        subCat.name?.toLowerCase().trim() ==
                            subCategoryName.toLowerCase().trim() ||
                        subCat.id.toString() == subCategoryName,
                    orElse: () => subCategories.first,
                  );

                  controller.selectedSubCategoryId.value = matchedSubCategory.id
                      .toString();
                  controller.selectedSubCategoryName.value =
                      matchedSubCategory.name ?? '';
                }
              }
            }
          }
        } catch (e) {
          Get.log('Error matching category/subcategory in edit mode: $e');
        }
      }
    }
  }
}

/// Custom painter to draw a dashed rounded rectangle border
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 1.2;
    const dashWidth = 5.0;
    const dashSpace = 4.0;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        strokeWidth / 2,
        strokeWidth / 2,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(radius),
    );

    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics();

    for (final metric in metrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        final length = (distance + dashWidth > metric.length)
            ? metric.length - distance
            : dashWidth;
        final extractPath = metric.extractPath(distance, distance + length);
        canvas.drawPath(extractPath, paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) {
    return color != oldDelegate.color || radius != oldDelegate.radius;
  }
}
