import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class VarificationScreen extends GetItHook<AuthController> {
  VarificationScreen({super.key});

  final passObscure = true.obs;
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
      child: PopScope(
        canPop: false, // Prevent default back behavior
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) {
            _handleBackPress();
          }
        },
        child: Form(
          key: _formKey,
          child: Scaffold(
            backgroundColor: const Color(0xFFFFFFFF),
            resizeToAvoidBottomInset: true,
            appBar: _buildAppBar(context),
            body: _buildBody(),
          ),
        ),
      ),
    );
  }

  void _handleBackPress() {
    // Clear form data and navigate to sign-in
    controller.clearForgotPasswordFields();
    Get.offAllNamed(AppRoutes.signIn);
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
      centerTitle: true,
      toolbarHeight: 70.h,
      leading: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
          _handleBackPress();
        },
        child: Padding(
          padding: EdgeInsets.only(left: 20.w, top: 4.h, bottom: 4.h),
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 25.sp,
            color: Get.theme.customColors.black ??
                const Color(0xFF202938),
          ),
        ),
      ),
      title: Text(
        AppStrings.T.lbl_verification,
        style: TextStyle(
          color: Get.theme.customColors.black ??
              const Color(0xFF202938),
          fontSize: 20.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
      ),
    );
  }

  Widget _buildBody() {
    final resetPasswordFormKey = GlobalKey<FormState>();

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(Get.context!).viewInsets.bottom,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.0.w, vertical: 8.0.h),
        child: Column(
          children: [
            _buildHeader(),
            Gap(40.h),
            _buildOtpTextField(),
            Gap(40.h),
            _buildButtons(resetPasswordFormKey),
            Gap(20.h),
            _buildRegisterRedirect(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    String email = controller.forgotEmailController.text;
    String maskedEmail = email.contains('@') && email.indexOf('@') > 2
        ? email.replaceRange(
            2,
            email.indexOf('@'),
            '*' * (email.indexOf('@') - 2),
          )
        : email;

    return Padding(
      padding: EdgeInsets.only(right: 20.w, top: 12.h),
      child: AppRichText(
        textAlign: TextAlign.start,
        spans: [
          AppSpan(
            text: AppStrings.T.lbl_verification_message,
            style: Get.theme.textTheme.labelSmall!.copyWith(
              color: Get.theme.customColors.greyTextColor,
              fontWeight: FontWeight.w400,
              fontSize: 13.5.sp,
            ),
          ),
          AppSpan(
            text: maskedEmail,
            style: Get.textTheme.bodySmall?.copyWith(
              color: Get.theme.customColors.primaryColor,
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          AppSpan(
            text: '. ${AppStrings.T.lbl_verification_message2}',
            style: Get.theme.textTheme.labelSmall!.copyWith(
              color: Get.theme.customColors.greyTextColor,
              fontWeight: FontWeight.w400,
              fontSize: 13.5.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpTextField() {
    return Center(
      child: Pinput(
        controller: controller.verificationCode,
        pinAnimationType: PinAnimationType.slide,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        hapticFeedbackType: HapticFeedbackType.lightImpact,
        preFilledWidget: Text(
          '',
          style: Get.theme.textTheme.bodyLarge!.copyWith(
            color: Get.theme.customColors.greyTextColor,
          ),
        ),
        validator: AppValidations.verificationCodeValidation,
        focusedPinTheme: _buildPinTheme(border: Get.theme.primaryColor),
        defaultPinTheme: _buildPinTheme(),
        errorPinTheme: _buildPinTheme(border: Get.theme.colorScheme.error),
      ),
    );
  }

  PinTheme _buildPinTheme({Color? border}) {
    return PinTheme(
      height: 65.h,
      width: 65.w,
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      textStyle: Get.textTheme.bodyMedium?.copyWith(
        fontSize: 24.sp,
        fontWeight: FontWeight.w500,
        color: Get.theme.customColors.black,
      ),
      decoration: BoxDecoration(
        color: Get.theme.customColors.greyBg,
        borderRadius: BorderRadius.circular(12.r),
        border: border != null ? Border.all(color: border, width: 2.w) : null,
      ),
    );
  }

  Widget _buildButtons(GlobalKey<FormState> resetPasswordFormKey) {
    return Obx(() {
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: CustomElevatedButton(
          isLoading: controller.isLoading.value,
          isDisabled: controller.isLoading.value,
          text: AppStrings.T.lbl_continue,
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Get.focusScope!.unfocus();
              Get.log(
                "Email : ${controller.forgotEmailController.text} Otp : ${controller.verificationCode.text}",
              );
              controller.verifyOtp(
                controller.forgotEmailController.text,
                controller.verificationCode.text,
              );
              // Get.toNamed(AppRoutes.resetPasswordScreen);
            }
          },
        ),
      );
    });
  }

  Widget _buildRegisterRedirect() {
    return Column(
      children: [
        CenterText(
          AppStrings.T.lbl_didnt_receive_code,
          style: Get.textTheme.bodySmall?.copyWith(
            color: Get.theme.customColors.primaryColor,
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
        Gap(12.h),
        Obx(() {
          if (controller.isResendVisible.value) {
            return GestureDetector(
              onTap: controller.resendCode,
              child: Text(
                AppStrings.T.lbl_resend,
                style: Get.textTheme.bodySmall?.copyWith(
                  color: Get.theme.customColors.primaryColor,
                  decoration: TextDecoration.underline,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          } else {
            return AppRichText(
              spans: [
                AppSpan(
                  text: AppStrings.T.lbl_resent_in,
                  style: Get.textTheme.bodySmall?.copyWith(
                    color: Get.theme.customColors.black,
                  ),
                ),
                AppSpan(
                  text: '${controller.resendTimer.value} s',
                  style: Get.textTheme.bodySmall?.copyWith(
                    color: Get.theme.customColors.primaryColor,
                  ),
                ),
              ],
            );
          }
        }),
      ],
    );
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {}

  @override
  void onInit() {
    controller.startResendTimer();
  }
}
