import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class ForgotPasswordScreen extends GetItHook<AuthController> {
  ForgotPasswordScreen({super.key});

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
        AppStrings.T.lbl_forgot_password,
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
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            Gap(24.h),
            _buildEmailField(),
            Gap(32.h),
            _buildButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.only(right: 20.w, top: 4.h),
      child: Text(
        AppStrings.T.lbl_reset_password_otp_message,
        style: TextStyle(
          color: const Color(0xFF64748B),
          fontWeight: FontWeight.w400,
          fontSize: 14.sp,
          height: 1.45,
        ),
      ),
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: controller.forgotEmailController,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.done,
      textCapitalization: TextCapitalization.none,
      inputFormatters: [LowercaseTextInputFormatter()],
      validator: AppValidations.emailValidation,
      style: TextStyle(
        fontSize: 14.5.sp,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF202938),
      ),
      cursorColor: const Color(0xFF0646A8),
      decoration: InputDecoration(
        hintText: 'name@example.com',
        hintStyle: TextStyle(
          fontSize: 14.5.sp,
          fontWeight: FontWeight.w400,
          color: const Color(0xFF94A3B8),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        prefixIcon: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: CustomImageView(
            imagePath: AssetConstants.svgMail,
            height: 22.h,
            width: 22.w,
            fit: BoxFit.contain,
          ),
        ),
        prefixIconConstraints: BoxConstraints(minWidth: 48.w, minHeight: 48.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: const BorderSide(color: Color(0xFF0646A8), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5),
        ),
      ),
    );
  }

  Widget _buildButtons() {
    return Obx(() {
      return CustomElevatedButton(
        isLoading: controller.forforgetPasswordState.value is LoadingState,
        isDisabled: controller.forforgetPasswordState.value is LoadingState,
        text: AppStrings.T.lbl_continue,
        onPressed: () {
          if (_formKey.currentState?.validate() ?? false) {
            Get.focusScope!.unfocus();
            Get.log(controller.forgotEmailController.text);
            controller.forgotPasswordApi(controller.forgotEmailController.text);
          }
        },
      );
    });
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.clearForgotPasswordFields();
    });
  }

  @override
  void onInit() {}
}
