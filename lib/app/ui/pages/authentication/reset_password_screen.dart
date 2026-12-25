import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class ResetPasswordScreen extends GetItHook<AuthController> {
  ResetPasswordScreen({super.key});

  final newPasswordObscure = true.obs;
  final confirmNewPasswordObscure = true.obs;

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
            body: _buildBody(context),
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
        AppStrings.T.lbl_create_new_password,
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

  Widget _buildBody(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          children: [
            _buildHeader(),
            Gap(30.h),
            _buildNewPasswordField(),
            Gap(16.h),
            _buildConfirmNewPasswordField(),
            Gap(40.h),
            _buildButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(right: 20.w, top: 12.h),
        child: Text(
          AppStrings.T.lbl_create_new_password_message,
          style: Get.theme.textTheme.labelSmall!.copyWith(
            color: Get.theme.customColors.greyTextColor,
            fontWeight: FontWeight.w400,
            fontSize: 13.5.sp,
          ),
        ),
      ),
    );
  }

  Widget _buildNewPasswordField() {
    return Obx(
      () => textFormField(
        controller: controller.newPasswordController,
        hintText: AppStrings.T.lbl_new_password,
        keyboardType: TextInputType.text,
        textInputAction: TextInputAction.next,
        textCapitalization: TextCapitalization.sentences,
        context: Get.context!,
        obscureText: newPasswordObscure.value,
        validator: AppValidations.newPasswordValidation,
        prefixIcon: CustomImageView(
          imagePath: AssetConstants.icPassword,
          margin: const EdgeInsets.all(3),
        ),
        suffixIcon: GestureDetector(
          onTap: () {
            newPasswordObscure.value = !newPasswordObscure.value;
          },
          child: AnimatedRotation(
            turns: newPasswordObscure.value ? 0.0 : 0.5,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: AnimatedScale(
              scale: newPasswordObscure.value ? 1.0 : 1.1,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: CustomImageView(
                imagePath: newPasswordObscure.value
                    ? AssetConstants.icSeenOff
                    : AssetConstants.icSeen,
                color: Get.theme.customColors.white,
                margin: const EdgeInsets.all(3),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConfirmNewPasswordField() {
    return Obx(
      () => textFormField(
        controller: controller.newConfirmPasswordController,
        hintText: AppStrings.T.lbl_confirm_new_password,
        keyboardType: TextInputType.text,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.sentences,
        context: Get.context!,
        obscureText: confirmNewPasswordObscure.value,
        validator: (value) {
          return AppValidations.confirmPasswordValidation(
            value,
            controller.newPasswordController.text,
          );
        },
        prefixIcon: CustomImageView(
          imagePath: AssetConstants.icPassword,
          margin: const EdgeInsets.all(3),
        ),
        suffixIcon: GestureDetector(
          onTap: () {
            confirmNewPasswordObscure.value = !confirmNewPasswordObscure.value;
          },
          child: AnimatedRotation(
            turns: confirmNewPasswordObscure.value ? 0.0 : 0.5,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: AnimatedScale(
              scale: confirmNewPasswordObscure.value ? 1.0 : 1.1,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: CustomImageView(
                imagePath: confirmNewPasswordObscure.value
                    ? AssetConstants.icSeenOff
                    : AssetConstants.icSeen,
                color: Get.theme.customColors.white,
                margin: const EdgeInsets.all(3),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButtons(BuildContext context) {
    return Obx(() {
      return CustomElevatedButton(
        isLoading: controller.resetPasswordState.value is LoadingState,
        isDisabled: controller.resetPasswordState.value is LoadingState,
        text: AppStrings.T.lbl_continue,
        onPressed: () {
          if (_formKey.currentState?.validate() ?? false) {
            Get.focusScope!.unfocus();
            controller.resetPassword();
            // Get.offAllNamed(AppRoutes.signIn);
          }
        },
      );
    });
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {
    // Don't clear forgot password fields here because previous screens
    // (forgot password & OTP verification) are still in navigation stack
    // and using those controllers. Clearing them causes setState errors.
  }

  @override
  void onInit() {}
}
