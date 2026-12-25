import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/ui/widgets/family_location_picker.dart';
import 'package:sabhaya_parivar/app/ui/widgets/terms_and_conditions_widget.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class SignUpScreen extends GetItHook<AuthController> {
  SignUpScreen({super.key});

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _step0FormKey = GlobalKey<FormState>();
  final RxString locationError = ''.obs;
  final RxInt currentStep = 0.obs;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (currentStep.value > 0) {
          currentStep.value--;
        } else {
          Get.offAllNamed(AppRoutes.signIn);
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
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFFFFFFFF),
      elevation: 0,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 25.sp,
          color: const Color(0xFF202938),
        ),
        onPressed: () {
          if (currentStep.value > 0) {
            currentStep.value--;
          } else {
            Get.offAllNamed(AppRoutes.signIn);
          }
        },
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(right: 16.w),
          child: Center(
            child: Obx(() => Text(
                  'Step ${currentStep.value + 1} of 3',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF64748B),
                  ),
                )),
          ),
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom / 4,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.0.w, vertical: 12.0.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              Gap(20.h),
              _buildProgressIndicator(),
              Gap(24.h),
              Obx(() {
                switch (currentStep.value) {
                  case 0:
                    return _buildStep0PersonalDetails();
                  case 1:
                    return _buildStep1Location(context);
                  case 2:
                  default:
                    return _buildStep2AccountDetails();
                }
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        CustomImageView(
          height: 75.h,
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
        Gap(12.h),
        Text(
          'Create account',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFF202938),
            fontWeight: FontWeight.w700,
            fontSize: 24.sp,
            letterSpacing: -0.5,
          ),
        ),
        Gap(4.h),
        Text(
          AppStrings.T.lbl_sabhaya_parivar_surat,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFF64748B),
            fontSize: 13.5.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressIndicator() {
    return Obx(() {
      final step = currentStep.value;

      String stepTitle;
      if (step == 0) {
        stepTitle = 'Personal details · તમારી માહિતી';
      } else if (step == 1) {
        stepTitle = 'Where your family is from · વતન ની માહિતી';
      } else {
        stepTitle = 'Account & security · સંપર્ક અને પાસવર્ડ';
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: step >= 0
                        ? const Color(0xFFF47716)
                        : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              Gap(6.w),
              Expanded(
                child: Container(
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: step >= 1
                        ? const Color(0xFFF47716)
                        : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              Gap(6.w),
              Expanded(
                child: Container(
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: step >= 2
                        ? const Color(0xFFF47716)
                        : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
            ],
          ),
          Gap(10.h),
          Text(
            stepTitle,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF202938),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        color: const Color(0xFF64748B),
      ),
    );
  }

  // --- STEP 0: PERSONAL DETAILS ---
  Widget _buildStep0PersonalDetails() {
    return Form(
      key: _step0FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionLabel('FULL NAME · નામ'),
          Gap(8.h),
          TextFormField(
            controller: controller.signupNameController,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            inputFormatters: [SurnameNormalizationFormatter()],
            style: TextStyle(
              fontSize: 14.5.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF202938),
            ),
            cursorColor: const Color(0xFF0646A8),
            decoration: _inputDecoration(
              hintText: 'Enter your name',
            ),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Please enter your full name';
              }
              return null;
            },
          ),
          Gap(10.h),
          Obx(
            () => TextFormField(
              controller: controller.signupNameGujController,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
              inputFormatters: [GujaratiSurnameNormalizationFormatter()],
              style: TextStyle(
                fontSize: 14.5.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF202938),
              ),
              cursorColor: const Color(0xFF0646A8),
              decoration: _inputDecoration(
                hintText: 'તમારું નામ દાખલ કરો',
                suffixIcon: controller.isTranslatingName.value
                    ? const Padding(
                        padding: EdgeInsets.all(12.0),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CupertinoActivityIndicator(
                            color: Color(0xFF0646A8),
                          ),
                        ),
                      )
                    : null,
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'તમારું નામ દાખલ કરો';
                }
                return null;
              },
            ),
          ),
          Gap(20.h),
          _buildSectionLabel("FATHER'S NAME · પિતાનું નામ"),
          Gap(8.h),
          TextFormField(
            controller: controller.signupFatherNameController,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            inputFormatters: [SurnameNormalizationFormatter()],
            style: TextStyle(
              fontSize: 14.5.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF202938),
            ),
            cursorColor: const Color(0xFF0646A8),
            decoration: _inputDecoration(
              hintText: "Enter father's name",
            ),
          ),
          Gap(10.h),
          Obx(
            () => TextFormField(
              controller: controller.signupFatherNameGujController,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.done,
              inputFormatters: [GujaratiSurnameNormalizationFormatter()],
              style: TextStyle(
                fontSize: 14.5.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF202938),
              ),
              cursorColor: const Color(0xFF0646A8),
              decoration: _inputDecoration(
                hintText: 'પિતાનું નામ દાખલ કરો',
                suffixIcon: controller.isTranslatingFatherName.value
                    ? const Padding(
                        padding: EdgeInsets.all(12.0),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CupertinoActivityIndicator(
                            color: Color(0xFF0646A8),
                          ),
                        ),
                      )
                    : null,
              ),
            ),
          ),
          Gap(28.h),
          SizedBox(
            height: 52.h,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0646A8),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              onPressed: () {
                if (!(_step0FormKey.currentState?.validate() ?? false)) {
                  return;
                }
                Get.focusScope?.unfocus();
                currentStep.value = 1;
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 16.5.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                  Gap(8.w),
                  const Icon(Icons.arrow_forward_rounded, size: 20, color: Colors.white),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- STEP 1: LOCATION (WHERE YOUR FAMILY IS FROM) ---
  Widget _buildStep1Location(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildLocationCard(context),
        Gap(28.h),
        Row(
          children: [
            Expanded(
              flex: 1,
              child: SizedBox(
                height: 52.h,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF202938),
                    side: const BorderSide(
                      color: Color(0xFFCBD5E1),
                      width: 1.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  onPressed: () {
                    currentStep.value = 0;
                  },
                  child: Text(
                    'Back',
                    style: TextStyle(
                      fontSize: 15.5.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ),
              ),
            ),
            Gap(12.w),
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 52.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0646A8),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  onPressed: () {
                    if (controller.selectedDistrict.value.isEmpty) {
                      locationError.value =
                          AppStrings.T.lbl_please_select_a_district;
                      return;
                    }
                    if (controller.selectedSubDistrict.value.isEmpty) {
                      locationError.value =
                          AppStrings.T.lbl_please_select_a_sub_district;
                      return;
                    }
                    if (controller.selectedVillage.value.isEmpty) {
                      locationError.value =
                          AppStrings.T.lbl_please_select_a_village;
                      return;
                    }
                    locationError.value = '';
                    currentStep.value = 2;
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: 16.5.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                      Gap(8.w),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 20,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLocationCard(BuildContext context) {
    return FamilyLocationPicker(
      controller: controller,
      districtLabel: AppStrings.T.lbl_district,
      talukaLabel: AppStrings.T.lbl_taluka_title,
      villageLabel: AppStrings.T.lbl_village_title,
      externalError: locationError,
    );
  }

  // --- STEP 2: ACCOUNT & SECURITY ---
  Widget _buildStep2AccountDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionLabel('MOBILE NUMBER · મોબાઈલ નંબર (Optional · વૈકલ્પિક)'),
        Gap(8.h),
        TextFormField(
          controller: controller.signupMobileNoController,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          maxLength: 10,
          validator: AppValidations.phoneNumberValidation,
          style: TextStyle(
            fontSize: 14.5.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF202938),
          ),
          cursorColor: const Color(0xFF0646A8),
          decoration: _inputDecoration(
            hintText: '98250 12345',
            prefixIcon: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              child: CustomImageView(
                imagePath: AssetConstants.svgCall,
                height: 22.h,
                width: 22.w,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        Gap(18.h),
        _buildSectionLabel('EMAIL · ઈમેલ'),
        Gap(8.h),
        TextFormField(
          controller: controller.signupEmailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.none,
          inputFormatters: [LowercaseTextInputFormatter()],
          validator: AppValidations.emailValidation,
          style: TextStyle(
            fontSize: 14.5.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF202938),
          ),
          cursorColor: const Color(0xFF0646A8),
          decoration: _inputDecoration(
            hintText: 'name@example.com',
            prefixIcon: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              child: CustomImageView(
                imagePath: AssetConstants.svgMail,
                height: 22.h,
                width: 22.w,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        Gap(18.h),
        _buildSectionLabel('PASSWORD · પાસવર્ડ'),
        Gap(8.h),
        Obx(
          () => TextFormField(
            controller: controller.signupPasswordController,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.sentences,
            obscureText: controller.signupPassObscure.value,
            obscuringCharacter: '•',
            validator: AppValidations.passwordValidation,
            style: TextStyle(
              fontSize: 14.5.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF202938),
            ),
            cursorColor: const Color(0xFF0646A8),
            decoration: _inputDecoration(
              hintText: '••••••',
              prefixIcon: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                child: CustomImageView(
                  imagePath: AssetConstants.svgPassword,
                  height: 22.h,
                  width: 22.w,
                  fit: BoxFit.contain,
                ),
              ),
              suffixIcon: InkWell(
                onTap: () {
                  controller.signupPassObscure.value =
                      !controller.signupPassObscure.value;
                },
                borderRadius: BorderRadius.circular(8.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        controller.signupPassObscure.value ? 'Show' : 'Hide',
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
            ),
          ),
        ),
        Gap(18.h),
        _buildSectionLabel('CONFIRM PASSWORD · કન્ફર્મ પાસવર્ડ'),
        Gap(8.h),
        Obx(
          () => TextFormField(
            controller: controller.signupConfirmPasswordController,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
            obscureText: controller.signupConfPassObscure.value,
            obscuringCharacter: '•',
            validator: (value) => AppValidations.confirmPasswordValidation(
              value,
              controller.signupPasswordController.text,
            ),
            style: TextStyle(
              fontSize: 14.5.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF202938),
            ),
            cursorColor: const Color(0xFF0646A8),
            decoration: _inputDecoration(
              hintText: '••••••••',
              prefixIcon: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                child: CustomImageView(
                  imagePath: AssetConstants.svgPassword,
                  height: 22.h,
                  width: 22.w,
                  fit: BoxFit.contain,
                ),
              ),
              suffixIcon: InkWell(
                onTap: () {
                  controller.signupConfPassObscure.value =
                      !controller.signupConfPassObscure.value;
                },
                borderRadius: BorderRadius.circular(8.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        controller.signupConfPassObscure.value ? 'Show' : 'Hide',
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
            ),
          ),
        ),
        Gap(18.h),
        Obx(
          () => TermsAndConditionsWidget(
            isAccepted: controller.isTermsAccepted.value,
            onChanged: (bool value) {
              controller.isTermsAccepted.value = value;
            },
          ),
        ),
        Gap(24.h),
        Row(
          children: [
            Expanded(
              flex: 1,
              child: SizedBox(
                height: 52.h,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF202938),
                    side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  onPressed: () {
                    currentStep.value = 1;
                  },
                  child: Text(
                    'Back',
                    style: TextStyle(
                      fontSize: 15.5.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ),
              ),
            ),
            Gap(12.w),
            Expanded(
              flex: 2,
              child: Obx(() {
                final isLoading = controller.signUpState.value is LoadingState;
                final isAccepted = controller.isTermsAccepted.value;

                return Opacity(
                  opacity: isAccepted ? 1.0 : 0.6,
                  child: SizedBox(
                    height: 52.h,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0646A8),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                      ),
                      onPressed: (isLoading || !isAccepted)
                          ? null
                          : () {
                              if (_formKey.currentState?.validate() ?? false) {
                                Get.focusScope!.unfocus();
                                controller.submitSignUpForm();
                              }
                            },
                      child: isLoading
                          ? const CupertinoActivityIndicator(color: Colors.white)
                          : Text(
                              AppStrings.T.lbl_register,
                              style: TextStyle(
                                fontSize: 16.5.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.3,
                              ),
                            ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
        Gap(24.h),
        _buildRegisterRedirect(),
      ],
    );
  }

  Widget _buildRegisterRedirect() {
    return Center(
      child: RichText(
        text: TextSpan(
          text: '${AppStrings.T.lbl_have_account} ',
          style: TextStyle(
            color: const Color(0xFF64748B),
            fontSize: 14.5.sp,
            fontWeight: FontWeight.w400,
          ),
          children: [
            TextSpan(
              text: AppStrings.T.lbl_login,
              style: TextStyle(
                color: const Color(0xFF0646A8),
                fontSize: 14.5.sp,
                fontWeight: FontWeight.w700,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  Get.focusScope!.unfocus();
                  Get.offAllNamed(AppRoutes.signIn);
                },
            ),
          ],
        ),
      ),
    );
  }


  InputDecoration _inputDecoration({
    required String hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      counterText: '',
      hintStyle: TextStyle(
        fontSize: 14.5.sp,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF94A3B8),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      prefixIcon: prefixIcon != null
          ? Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              child: prefixIcon,
            )
          : null,
      prefixIconConstraints: prefixIcon != null
          ? BoxConstraints(minWidth: 48.w, minHeight: 48.h)
          : null,
      suffixIcon: suffixIcon,
      suffixIconConstraints: suffixIcon != null
          ? BoxConstraints(minHeight: 48.h, minWidth: 48.w)
          : null,
      errorMaxLines: 2,
      errorStyle: TextStyle(
        fontSize: 12.sp,
        color: const Color(0xFFDC2626),
        fontWeight: FontWeight.w500,
      ),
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
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16.r),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.8),
      ),
    );
  }

  @override
  bool get canDisposeController => false;

  @override
  void onDispose() {
    controller.removeNameTranslationListeners();
  }

  @override
  void onInit() {
    controller.clearSignupFields();
    controller.setupNameTranslationListeners();
    controller.fetchDistrictList();
  }
}
