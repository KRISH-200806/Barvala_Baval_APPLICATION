import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:sabhaya_parivar/app/data/models/admin_model/get_announcements_model.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class AddAnnouncementScreen extends GetItHook<SettingController> {
  final Announcement? announcement;

  AddAnnouncementScreen({super.key, Announcement? announcement})
    : announcement =
          announcement ??
          (Get.arguments is Announcement
              ? Get.arguments as Announcement
              : null);

  bool get isEditMode => announcement != null;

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
                      ? AppStrings.T.lbl_edit_announcement
                      : AppStrings.T.lbl_add_announcement,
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
                      ? 'Update notice · જાહેરાત સંપાદિત કરો'
                      : 'Create notice · નવી જાહેરાત',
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
          // 1. Title & Date (Grouped Box Card)
          _buildSectionHeader('ANNOUNCEMENT DETAILS · વિગત'),
          _buildDetailsCard(context),
          Gap(12.h),

          // 2. Image Banner
          _buildSectionHeader('ANNOUNCEMENT IMAGE · ફોટો'),
          _buildImagePicker(context),
          Gap(16.h),

          // 3. Info Note
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: const Color(0xFF64748B),
                size: 16.sp,
              ),
              Gap(6.w),
              Expanded(
                child: Text(
                  'This announcement will be visible to all Sabhaya Parivar members across the app.',
                  style: TextStyle(
                    color: const Color(0xFF64748B),
                    fontSize: 12.sp,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          Gap(28.h),

          // 4. Submit Button
          _buildSubmitButton(context),
          Gap(30.h),
        ],
      ),
    );
  }

  /// Section Header with uppercase small label (matches add_business_screen)
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, top: 8.h, bottom: 8.h),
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

  /// Image Picker Card
  Widget _buildImagePicker(BuildContext context) {
    return Obx(() {
      final selectedFile = controller.selectedAnnouncementImage.value;
      final hasExistingImage =
          isEditMode &&
          controller.existingAnnouncementImageUrl.value != null &&
          controller.existingAnnouncementImageUrl.value!.isNotEmpty;

      // Case 1: Newly selected image file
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
                    onTap: controller.clearSelectedAnnouncementImage,
                    child: Container(
                      padding: EdgeInsets.all(6.w),
                      decoration: const BoxDecoration(
                        color: Color(0x99000000),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close_rounded,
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

      // Case 2: Edit mode with existing remote image
      if (hasExistingImage) {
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
                    controller.existingAnnouncementImageUrl.value,
                  ),
                  fit: BoxFit.cover,
                ),
                Positioned(
                  top: 10.h,
                  right: 10.w,
                  child: GestureDetector(
                    onTap: controller.pickAnnouncementImage,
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
                          Icon(
                            Icons.edit_rounded,
                            color: Colors.white,
                            size: 14.sp,
                          ),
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

      // Case 3: No image placeholder (Dashed border box)
      return GestureDetector(
        onTap: controller.pickAnnouncementImage,
        child: CustomPaint(
          painter: _DashedBorderPainter(
            color: const Color(0xFFCBD5E1),
            radius: 16.r,
          ),
          child: Container(
            height: 135.h,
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
                  'Add announcement banner',
                  style: TextStyle(
                    color: const Color(0xFF0646A8),
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Gap(4.h),
                Text(
                  'Tap to upload image · ફોટો પસંદ કરો',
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

  /// Grouped Details Card (Title + Date)
  Widget _buildDetailsCard(BuildContext context) {
    return _buildBoxCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Row 1: Title
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                SizedBox(
                  width: 70.w,
                  child: Text(
                    'Title',
                    maxLines: 1,
                    style: TextStyle(
                      color: const Color(0xFF94A3B8),
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Gap(10.w),
                Expanded(
                  child: TextFormField(
                    controller: controller.announcementTitleController,
                    textInputAction: TextInputAction.next,
                    style: TextStyle(
                      color: const Color(0xFF202938),
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      hintText: 'e.g. Annual Parivar Meet',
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
                        return AppStrings.T.lbl_title_required;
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
          // Row 2: Date Picker
          InkWell(
            onTap: () async {
              await controller.selectAnnouncementDate(context);
              controller.update();
            },
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              child: Row(
                children: [
                  SizedBox(
                    width: 70.w,
                    child: Text(
                      'Date',
                      maxLines: 1,
                      style: TextStyle(
                        color: const Color(0xFF94A3B8),
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Gap(10.w),
                  Expanded(
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: controller.announcementDateController,
                      builder: (context, value, child) {
                        final dateText = value.text;
                        final hasDate = dateText.trim().isNotEmpty;
                        return Text(
                          hasDate ? dateText : 'Select date · તારીખ પસંદ કરો',
                          style: TextStyle(
                            color: hasDate
                                ? const Color(0xFF202938)
                                : const Color(0xFF94A3B8),
                            fontSize: 14.sp,
                            fontWeight: hasDate
                                ? FontWeight.w500
                                : FontWeight.w400,
                          ),
                        );
                      },
                    ),
                  ),
                  CustomImageView(
                    imagePath: AssetConstants.svgCalendar,
                    height: 18.sp,
                    width: 18.sp,
                    color: const Color(0xFF0646A8),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Submit Button matching the app's premium buttons
  Widget _buildSubmitButton(BuildContext context) {
    return Obx(() {
      final isSubmitting = controller.isSubmittingAnnouncement.value;
      return GestureDetector(
        onTap: isSubmitting ? null : () => _submitForm(context),
        child: Container(
          height: 52.h,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFF0646A8),
            borderRadius: BorderRadius.circular(14.r),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0646A8).withValues(alpha: 0.25),
                blurRadius: 12.r,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: isSubmitting
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 20.h,
                      width: 20.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    Gap(10.w),
                    Text(
                      AppStrings.T.lbl_please_wait,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                )
              : Text(
                  isEditMode
                      ? AppStrings.T.lbl_update_announcement
                      : AppStrings.T.lbl_create_announcement,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15.5.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
        ),
      );
    });
  }

  Future<void> _submitForm(BuildContext context) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    if (controller.announcementDateController.text.trim().isEmpty) {
      Get.snackbar(
        AppStrings.T.lbl_error,
        AppStrings.T.lbl_date_required,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
      );
      return;
    }

    // Validate image for create mode
    if (!isEditMode && controller.selectedAnnouncementImage.value == null) {
      Get.snackbar(
        AppStrings.T.lbl_error,
        AppStrings.T.lbl_please_select_image,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
      );
      return;
    }

    // For edit mode, require new image if no existing image
    if (isEditMode &&
        controller.selectedAnnouncementImage.value == null &&
        (controller.existingAnnouncementImageUrl.value == null ||
            controller.existingAnnouncementImageUrl.value!.isEmpty)) {
      Get.snackbar(
        AppStrings.T.lbl_error,
        AppStrings.T.lbl_please_select_image,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
      );
      return;
    }

    if (isEditMode) {
      await controller.updateAnnouncement(
        announcementId: announcement!.id,
        title: controller.announcementTitleController.text.trim(),
        date: controller.announcementDateController.text.trim(),
        image: controller.selectedAnnouncementImage.value,
      );
    } else {
      await controller.createAnnouncement(
        title: controller.announcementTitleController.text.trim(),
        date: controller.announcementDateController.text.trim(),
        image: controller.selectedAnnouncementImage.value!,
      );
    }
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.clearAnnouncementForm();
    });
  }

  @override
  void onInit() {
    if (isEditMode && announcement != null) {
      controller.populateAnnouncementForm(announcement!);
    } else {
      controller.clearAnnouncementForm();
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
