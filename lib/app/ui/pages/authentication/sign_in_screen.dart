import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/services/app_version_service.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class SignInScreen extends GetItHook<AuthController> {
  SignInScreen({super.key});

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFFFFF),
        resizeToAvoidBottomInset: true,
        body: _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 24.w,
                  vertical: 24.h,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(),
                    Gap(28.h),
                    _buildEmailSection(),
                    Gap(18.h),
                    _buildPasswordSection(),
                    Gap(12.h),
                    _buildForgotPassword(),
                    Gap(24.h),
                    _buildLoginButton(),
                    Gap(20.h),
                    _buildTermsNotice(),
                    Gap(20.h),
                    _buildRegisterRedirect(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        CustomImageView(
          height: 88.h,
          fit: BoxFit.contain,
          imagePath: AssetConstants.pngSplash,
        ),
        Gap(2.h),
        Text(
          'સંગઠન · શિક્ષણ · સાકાર',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFF64748B),
            fontSize: 13.5.sp,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.2,
          ),
        ),
        Gap(10.h),
        Text(
          AppStrings.T.lbl_sabhaya_parivar_surat,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFF202938),
            fontWeight: FontWeight.w700,
            fontSize: 22.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildEmailSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'MOBILE OR EMAIL',
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            color: const Color(0xFF64748B),
          ),
        ),
        Gap(8.h),
        TextFormField(
          controller: controller.emailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.none,
          inputFormatters: [LowercaseTextInputFormatter()],
          validator: AppValidations.emailOrMobileValidation,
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
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 16.h,
            ),
            prefixIcon: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              child: CustomImageView(
                imagePath: AssetConstants.svgMail,
                height: 22.h,
                width: 22.w,
                fit: BoxFit.contain,
              ),
            ),
            prefixIconConstraints: BoxConstraints(
              minWidth: 48.w,
              minHeight: 48.h,
            ),
            errorMaxLines: 2,
            errorStyle: TextStyle(
              fontSize: 12.sp,
              color: const Color(0xFFDC2626),
              fontWeight: FontWeight.w500,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.r),
              borderSide: const BorderSide(
                color: Color(0xFFE2E8F0),
                width: 1.2,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.r),
              borderSide: const BorderSide(
                color: Color(0xFFE2E8F0),
                width: 1.2,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.r),
              borderSide: const BorderSide(
                color: Color(0xFF0646A8),
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.r),
              borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16.r),
              borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PASSWORD',
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            color: const Color(0xFF64748B),
          ),
        ),
        Gap(8.h),
        Obx(
          () => TextFormField(
            controller: controller.passwordController,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
            obscureText: controller.signInPassObscure.value,
            obscuringCharacter: '•',
            validator: AppValidations.passwordValidation,
            style: TextStyle(
              fontSize: 14.5.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF202938),
            ),
            cursorColor: const Color(0xFF0646A8),
            decoration: InputDecoration(
              hintText: '••••••••',
              counterText: '',
              hintStyle: TextStyle(
                fontSize: 14.5.sp,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF94A3B8),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 16.h,
              ),
              prefixIcon: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                child: CustomImageView(
                  imagePath: AssetConstants.svgPassword,
                  height: 22.h,
                  width: 22.w,
                  fit: BoxFit.contain,
                ),
              ),
              prefixIconConstraints: BoxConstraints(
                minWidth: 48.w,
                minHeight: 48.h,
              ),
              suffixIcon: InkWell(
                onTap: () {
                  controller.signInPassObscure.value =
                      !controller.signInPassObscure.value;
                },
                borderRadius: BorderRadius.circular(8.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        controller.signInPassObscure.value ? 'Show' : 'Hide',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF0646A8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              suffixIconConstraints: BoxConstraints(
                minHeight: 48.h,
                minWidth: 48.w,
              ),
              errorMaxLines: 2,
              errorStyle: TextStyle(
                fontSize: 12.sp,
                color: const Color(0xFFDC2626),
                fontWeight: FontWeight.w500,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: const BorderSide(
                  color: Color(0xFFE2E8F0),
                  width: 1.2,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: const BorderSide(
                  color: Color(0xFFE2E8F0),
                  width: 1.2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: const BorderSide(
                  color: Color(0xFF0646A8),
                  width: 1.5,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: const BorderSide(
                  color: Color(0xFFDC2626),
                  width: 1.5,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: const BorderSide(
                  color: Color(0xFFDC2626),
                  width: 1.8,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildForgotPassword() {
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onTap: () {
          Get.toNamed(AppRoutes.forgotPasswordScreen);
        },
        child: Text(
          'Forgot password?',
          style: TextStyle(
            fontSize: 14.5.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF0646A8),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginButton() {
    return Obx(() {
      final isLoading = controller.signInState.value is LoadingState;
      return SizedBox(
        height: 52.h,
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0646A8),
            foregroundColor: Colors.white,
            elevation: 0,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
          onPressed: isLoading
              ? null
              : () {
                  if (_formKey.currentState?.validate() ?? false) {
                    Get.focusScope!.unfocus();
                    controller.signIn(_formKey.currentState);
                  }
                },
          child: isLoading
              ? const CupertinoActivityIndicator(color: Colors.white)
              : Text(
                  'Login',
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
        ),
      );
    });
  }

  Widget _buildTermsNotice() {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: RichText(
          maxLines: 1,
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'By logging in you agree to our ',
            style: TextStyle(
              color: const Color(0xFF64748B),
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
            ),
            children: [
              TextSpan(
                text: 'Terms',
                style: TextStyle(
                  color: const Color(0xFF0646A8),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                ),
                recognizer: TapGestureRecognizer()
                  ..onTap = () {
                    Get.toNamed(AppRoutes.termsAndConditionsScreen);
                  },
              ),
              TextSpan(
                text: ' and ',
                style: TextStyle(
                  color: const Color(0xFF64748B),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                ),
              ),
              TextSpan(
                text: 'Privacy Policy.',
                style: TextStyle(
                  color: const Color(0xFF0646A8),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                ),
                recognizer: TapGestureRecognizer()
                  ..onTap = () {
                    Get.toNamed(AppRoutes.privacyPolicyScreen);
                  },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRegisterRedirect() {
    return Center(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Get.focusScope!.unfocus();
          Get.toNamed(AppRoutes.signUp);
        },
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 4.h),
          child: RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              text: "${AppStrings.T.lbl_dont_have_account} ",
              style: TextStyle(
                color: const Color(0xFF64748B),
                fontSize: 16.5.sp,
                fontWeight: FontWeight.w500,
              ),
              children: [
                TextSpan(
                  text: AppStrings.T.signup,
                  style: TextStyle(
                    color: const Color(0xFF0646A8),
                    fontSize: 16.5.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {}

  @override
  void onInit() {
    controller.clearLoginFields();
    AppVersionService.checkAndShowUpdateDialog();
  }
}
