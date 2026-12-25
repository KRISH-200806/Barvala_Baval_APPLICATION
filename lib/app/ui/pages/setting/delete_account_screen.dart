import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:sabhaya_parivar/app/utils/helpers/generated/assets.gen.dart';

class DeleteAccountScreen extends GetItHook<SettingController> {
  DeleteAccountScreen({super.key});

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFFFFF),
        appBar: _buildAppBar(context),
        body: _buildBody(),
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
                  color: Get.theme.customColors.black ??
                      const Color(0xFF202938),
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
                  AppStrings.T.lbl_delete_account,
                  style: TextStyle(
                    color: Get.theme.customColors.black ??
                        const Color(0xFF202938),
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                Gap(2.h),
                Text(
                  'Account removal · ખાતું કાઢી નાખો',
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

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(Get.context!).viewInsets.bottom / 4,
      ),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          children: [
            _buildReasonWidget(),
            _buildDeleteAccountButton(),
            Gap(20.h),
          ],
        ),
      ),
    );
  }

  Widget _buildReasonWidget() {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSelectableReason(0, AppStrings.T.lbl_reason_1),
          _buildSelectableReason(1, AppStrings.T.lbl_reason_2),
          _buildSelectableReason(2, AppStrings.T.lbl_reason_3),
          _buildSelectableReason(3, AppStrings.T.lbl_reason_4),
          _buildSelectableReason(4, AppStrings.T.lbl_other),
          Gap(20.h),
          if (controller.selectedReasonIndex.value == 4) _buildReasonField(),
          Gap(30.h),
        ],
      ),
    );
  }

  Widget _buildSelectableReason(int index, String reason) {
    return Obx(() {
      final isSelected = controller.selectedReasonIndex.value == index;
      return GestureDetector(
        onTap: () {
          controller.selectedReasonIndex.value = index;
        },
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          child: Container(
            height: 52.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: isSelected
                  ? (Get.theme.customColors.primaryColor ?? const Color(0xFF0646A8))
                  : (Get.theme.customColors.white ?? Colors.white),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: isSelected
                    ? (Get.theme.customColors.primaryColor ?? const Color(0xFF0646A8))
                    : const Color(0xFFE2E8F0),
                width: 1.w,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 4.r,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Center(
              child: CenterText(
                reason,
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : const Color(0xFF202938),
                  fontSize: 14.5.sp,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildReasonField() {
    return TextFormField(
      textInputAction: TextInputAction.done,
      textCapitalization: TextCapitalization.words,
      keyboardType: TextInputType.text,
      maxLines: 3,
      decoration: InputDecoration(
        hintText: AppStrings.T.lbl_enter_your_reason,
        hintStyle: TextStyle(
          color: Get.theme.customColors.greyTextColor,
          fontSize: 14.sp,
          fontWeight: FontWeight.w400,
        ),
        suffixIcon: Padding(
          padding: EdgeInsets.only(bottom: 50.h),
          child: IntrinsicHeight(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomImageView(
                  imagePath: Assets.images.icon.icClose.path,
                  color: Get.theme.customColors.primaryColor,
                  height: 20.h,
                  width: 20.w,
                  onTap: () {
                    controller.reasonController.clear();
                  },
                ),
              ],
            ),
          ),
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14.r)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: const BorderSide(
            color: Color(0xFFE2E8F0),
            width: 1.0,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(
            color: Get.theme.customColors.primaryColor!,
            width: 1.0.w,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 10.0,
          horizontal: 12.0,
        ),
      ),
      controller: controller.reasonController,
      validator: AppValidations.validateRequired,
    );
  }

  Widget _buildDeleteAccountButton() {
    return CustomElevatedButton(
      text: AppStrings.T.lbl_delete_account,
      onPressed: () {
        Get.focusScope!.unfocus();
        _showDeleteAccountDialog();
      },
    );
  }

  void _showDeleteAccountDialog() {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 28.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72.w,
                height: 72.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFEF2F2),
                  border: Border.all(
                    color: const Color(0xFFFEE2E2),
                    width: 3.w,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.delete_forever_rounded,
                    size: 34.sp,
                    color: const Color(0xFFDC2626),
                  ),
                ),
              ),
              Gap(20.h),
              Text(
                AppStrings.T.lbl_delete_this_account,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 19.sp,
                  color: const Color(0xFF202938),
                  letterSpacing: -0.3,
                ),
              ),
              Gap(10.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                child: Text(
                  AppStrings.T.lbl_delete_this_account_subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF64748B),
                    height: 1.45,
                  ),
                ),
              ),
              Gap(26.h),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46.h,
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: const Color(0xFFF8FAFC),
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          elevation: 0,
                          padding: EdgeInsets.zero,
                        ),
                        child: Text(
                          AppStrings.T.lbl_cancel,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Gap(12.w),
                  Expanded(
                    child: SizedBox(
                      height: 46.h,
                      child: ElevatedButton(
                        onPressed: () {
                          Get.focusScope!.unfocus();
                          Get.back(); // Close dialog
                          final authController = getIt<AuthController>();
                          authController.deleteAccountApi();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDC2626),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: 8.w),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            AppStrings.T.lbl_yes_delete,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierColor: Colors.black.withValues(alpha: 0.55),
      barrierDismissible: true,
    );
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {}

  @override
  void onInit() {
    // Set first reason as selected by default
    controller.selectedReasonIndex.value = 0;
  }
}
