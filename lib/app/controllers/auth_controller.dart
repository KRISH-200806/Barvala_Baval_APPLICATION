import 'dart:async';
import 'dart:io';
import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/data/apis/api_client/api_client.dart';
import 'package:sabhaya_parivar/app/data/apis/repository/auth_repository.dart';
import 'package:sabhaya_parivar/app/data/apis/repository/profile_repository.dart';
import 'package:sabhaya_parivar/app/data/models/authModel/auth_model.dart';
import 'package:sabhaya_parivar/app/data/models/authModel/delete_account_moel.dart';
import 'package:sabhaya_parivar/app/data/models/authModel/reset_password_model.dart';
import 'package:sabhaya_parivar/app/data/models/profile/update_profile_model.dart';
import 'package:sabhaya_parivar/app/data/models/profile/user_profile_model.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';
import 'package:injectable/injectable.dart' as i;
import 'package:sabhaya_parivar/app/data/models/villageData/district_list_model.dart';
import 'package:sabhaya_parivar/app/data/models/villageData/sub_district_list_model.dart';
import 'package:sabhaya_parivar/app/data/models/villageData/village_list_model.dart';
import 'package:sabhaya_parivar/app/data/services/authService/auth_service.dart';
import 'package:translator/translator.dart';
import 'package:sabhaya_parivar/app/utils/helpers/storage/storage.dart';
import 'package:sabhaya_parivar/app/utils/service/notification_service/onesignal_service.dart';
import 'package:sabhaya_parivar/app/services/session_manager.dart';

import 'package:image_cropper/image_cropper.dart';
import 'package:sabhaya_parivar/app/utils/helpers/app_image_cropper.dart';

@i.lazySingleton
@i.injectable
class AuthController extends GetxController {
  final AuthService _authService;

  AuthController(this._authService) {
    onInit();
  }

  bool isDarkTheme = false;
  bool isDarkTheme1 = false;

  final Rx<List<Districts>> districtList = Rx<List<Districts>>([]);
  final Rx<List<SubDistrict>> subDistrictList = Rx<List<SubDistrict>>([]);
  final Rx<List<Village>> villageList = Rx<List<Village>>([]);

  final RxBool isLoadingDistrict = false.obs;
  final RxBool isLoadingSubDistrict = false.obs;
  final RxBool isLoadingVillage = false.obs;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final signInPassObscure = true.obs;
  final signupPassObscure = true.obs;
  final signupConfPassObscure = true.obs;

  final signupNameController = TextEditingController();
  final signupNameGujController = TextEditingController();
  final signupFatherNameController = TextEditingController();
  final signupFatherNameGujController = TextEditingController();
  final signupEmailController = TextEditingController();
  final signupMobileNoController = TextEditingController();
  final signupPasswordController = TextEditingController();
  final signupConfirmPasswordController = TextEditingController();

  final updateProfileNameController = TextEditingController();
  final updateProfileNameGujController = TextEditingController();
  final updateProfileFatherNameController = TextEditingController();
  final updateProfileFatherNameGujController = TextEditingController();
  final updateProfileEmailController = TextEditingController();
  // Blood group list for dropdown
  final List<String> bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
    'Null',
  ];
  final RxString selectedBloodGroup = ''.obs;
  final updateProfileResidentAddressController = TextEditingController();
  final updateProfileMobileNoController = TextEditingController();
  final updateProfileEducationController = TextEditingController();
  final updateProfileDateOfBirthController = TextEditingController();

  final RxString selectedGender = ''.obs;

  final RxString selectedDistrict = ''.obs;
  final RxString selectedSubDistrict = ''.obs;
  final RxString selectedVillage = ''.obs;

  final RxString updatedDistrict = ''.obs;
  final RxString updatedSubDistrict = ''.obs;
  final RxString updatedVillage = ''.obs;

  final forgotEmailController = TextEditingController();
  final verificationCode = TextEditingController();

  final newPasswordController = TextEditingController();
  final newConfirmPasswordController = TextEditingController();

  final signInState = ApiState.initial().obs;
  final signUpState = ApiState.initial().obs;
  final updateProfileState = ApiState.initial().obs;
  final RxBool isTermsAccepted = false.obs;

  Rx<int> resendTimer = 60.obs;
  RxBool isResendVisible = false.obs;

  var isLoading = false.obs;
  var forforgetPasswordState = ApiState.initial().obs;

  final resetPasswordState = ApiState.initial().obs;

  var email = ''.obs;
  var otp = ''.obs;

  var deleteAccountState = ApiState.initial().obs;

  // Translator for English to Gujarati
  final GoogleTranslator _translator = GoogleTranslator();
  Timer? _nameTranslationDebounce;
  Timer? _fatherNameTranslationDebounce;
  RxBool isTranslatingName = false.obs;
  RxBool isTranslatingFatherName = false.obs;

  // Update Profile Translation
  Timer? _updateProfileNameTranslationDebounce;
  Timer? _updateProfileFatherNameTranslationDebounce;
  RxBool isTranslatingUpdateProfileName = false.obs;
  RxBool isTranslatingUpdateProfileFatherName = false.obs;

  // Surname removal timers (1.5 second debounce)
  Timer? _signupNameSurnameRemovalTimer;
  Timer? _signupFatherNameSurnameRemovalTimer;
  Timer? _updateProfileNameSurnameRemovalTimer;
  Timer? _updateProfileFatherNameSurnameRemovalTimer;

  // Gujarati surname removal timers
  Timer? _signupNameGujSurnameRemovalTimer;
  Timer? _signupFatherNameGujSurnameRemovalTimer;
  Timer? _updateProfileNameGujSurnameRemovalTimer;
  Timer? _updateProfileFatherNameGujSurnameRemovalTimer;

  // Image picker
  final ImagePicker _imagePicker = ImagePicker();
  Rx<File?> selectedProfileImage = Rx<File?>(null);

  var profileData = Rx<UserDataResponse>(
    UserDataResponse(
      status: false,
      message: '',
      memberData: MemberData(
        id: '',
        name: "",
        profileImage: "",
        fatherName: "",
        surName: "",
        email: "",
        bloodGroup: "",
        residentAddress: "",
        village: "",
        subDivision: "",
        district: "",
        isVolunteer: false,
        gender: null,
        phoneNumber: "",
        dateOfBirth: "",
        education: "",
        businessDetails: [],
      ),
    ),
  );

  Timer? _resendCountdown;

  /// One countdown at a time. Before, each call started another chain of
  /// delayed callbacks, so reopening the screen made the timer run faster.
  void startResendTimer() {
    _resendCountdown?.cancel();
    if (resendTimer.value <= 0) {
      isResendVisible.value = true;
      return;
    }
    _resendCountdown = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendTimer.value > 0) {
        resendTimer.value--;
      }
      if (resendTimer.value <= 0) {
        timer.cancel();
        isResendVisible.value = true;
      }
    });
  }

  void resendCode() {
    resendTimer.value = 32;
    isResendVisible.value = false;
    startResendTimer();
    forgotPasswordApi(forgotEmailController.text);
  }

  // Image Picker Method
  Future<void> pickProfileImage() async {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Get.theme.customColors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.r),
            topRight: Radius.circular(20.r),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppStrings.T.lbl_select_profile_picture,
                style: Get.theme.textTheme.titleLarge!.copyWith(
                  color: Get.theme.customColors.black,
                  fontWeight: FontWeight.w500,
                  fontSize: 20.sp,
                ),
              ),
              Gap(20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildImageSourceOption(
                    icon: Icons.camera_alt,
                    label: AppStrings.T.lbl_camera,
                    onTap: () => _pickImage(ImageSource.camera),
                  ),
                  _buildImageSourceOption(
                    icon: Icons.photo_library,
                    label: AppStrings.T.lbl_gallery,
                    onTap: () => _pickImage(ImageSource.gallery),
                  ),
                ],
              ),
              Gap(20.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSourceOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: Get.theme.customColors.primaryColor!.withValues(
                alpha: 0.1,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 40.sp,
              color: Get.theme.customColors.primaryColor,
            ),
          ),
          Gap(10.h),
          Text(
            label,
            style: Get.theme.textTheme.bodyMedium!.copyWith(
              color: Get.theme.customColors.black,
              fontSize: 16.sp,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    Get.back(); // Close bottom sheet

    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        final croppedFile = await AppImageCropper.cropImage(
          sourcePath: pickedFile.path,
          title: 'Crop Profile Picture',
          cropStyle: CropStyle.circle,
          uiPresets: [
            CropAspectRatioPreset.square,
            CropAspectRatioPreset.original,
            CropAspectRatioPreset.ratio4x3,
          ],
        );

        if (croppedFile != null) {
          selectedProfileImage.value = File(croppedFile.path);
        }
      }
    } catch (e) {
      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: '${AppStrings.T.lbl_failed_to_pick_image}: $e',
      );
    }
  }

  /// Accepts 200 OK and 304 Not Modified (served from DioCacheInterceptor with cached body).
  bool _isSuccessOrCachedStatus(int? statusCode) =>
      statusCode == 200 || statusCode == 304;

  Future<void> fetchDistrictList() async {
    // Districts are static: the Members tab asked for them on every visit.
    if (isLoadingDistrict.value || districtList.value.isNotEmpty) return;
    isLoadingDistrict.value = true;
    try {
      final response = await _authService.getDistrictListData();

      if (_isSuccessOrCachedStatus(response.response.statusCode) &&
          response.data.districts != null) {
        districtList.value = response.data.districts ?? [];
      } else {
        districtList.value = [];
      }
    } catch (e) {
      Logger.logError('Failed to fetch district list', error: e);
      districtList.value = [];
    } finally {
      isLoadingDistrict.value = false;
    }
  }

  Future<void> fetchSubDistrictList(String subDistrictId) async {
    isLoadingSubDistrict.value = true;
    try {
      final response = await _authService.getSubDistrictList(
        '2',
        subDistrictId,
      );

      if (_isSuccessOrCachedStatus(response.response.statusCode) &&
          response.data.subDistrict != null) {
        subDistrictList.value = response.data.subDistrict ?? [];
      } else {
        subDistrictList.value = [];
      }
    } catch (e) {
      Logger.logError('Failed to fetch sub-district list', error: e);
      subDistrictList.value = [];
    } finally {
      isLoadingSubDistrict.value = false;
    }
  }

  Future<void> fetchVillageList(String villageId) async {
    isLoadingVillage.value = true;
    try {
      final response = await _authService.getVillageList('3', villageId);

      if (_isSuccessOrCachedStatus(response.response.statusCode) &&
          response.data.village != null) {
        villageList.value = response.data.village ?? [];
      } else {
        villageList.value = [];
      }
    } catch (e) {
      Logger.logError('Failed to fetch village list', error: e);
      villageList.value = [];
    } finally {
      isLoadingVillage.value = false;
    }
  }

  Future<void> signIn(FormState? currentState) async {
    if (signInState.value is LoadingState) return;
    signInState.value = LoadingState();

    try {
      AuthModel response = await _authService.login(
        emailController.text.trim(),
        passwordController.text,
      );

      if (response.status == true) {
        getIt<SharedPreferences>().isLoggedIn = true;
        getIt<SharedPreferences>().setToken = response.token;
        getIt<SharedPreferences>().isAdmin = response.isAdmin;
        getIt<SharedPreferences>().userId = response.userId;

        // Sync OneSignal Player ID with backend after login
        OneSignalService.syncPlayerIdWithBackend();

        signInState.value = SuccessState(response);

        Get.offAllNamed(AppRoutes.navigationMenu);
      } else {
        // API returned status: false
        signInState.value = FailedState(
          isRetirable: false,
          error: UserFriendlyError(
            AppStrings.T.lbl_login_failed,
            response.message,
          ),
          statusCode: 401,
        );

        // Check if the error is related to admin approval
        final message = response.message.isNotEmpty
            ? response.message
            : AppStrings.T.lbl_invalid_email_or_password;
        final isApprovalPending =
            message.toLowerCase().contains('not approved') ||
            message.toLowerCase().contains('pending approval') ||
            message.toLowerCase().contains('admin approval') ||
            message.toLowerCase().contains('User not approved by admin') ||
            message.toLowerCase().contains('waiting for approval');

        if (isApprovalPending) {
          AppSnackbar.showWarning(
            title: AppStrings.T.lbl_pending_approval,
            message: message,
            duration: const Duration(seconds: 4),
          );
        } else {
          AppSnackbar.showError(
            title: AppStrings.T.lbl_error,
            message: message,
          );
        }
      }
    } on DioException catch (dioError) {
      // Handle Dio-specific errors (network, timeout, etc.)
      String errorMessage = AppStrings.T.lbl_something_went_wrong_login;

      if (dioError.response != null) {
        // Server responded with an error
        try {
          final responseData = dioError.response?.data;
          if (responseData is Map<String, dynamic>) {
            // Try to extract message from response
            errorMessage =
                responseData['message'] ??
                responseData['error'] ??
                AppStrings.T.lbl_login_failed_check_credentials;
          } else if (responseData is String) {
            errorMessage = responseData;
          }
        } catch (e) {
          Get.log('Error parsing error response: $e');
        }
      } else if (dioError.type == DioExceptionType.connectionTimeout ||
          dioError.type == DioExceptionType.sendTimeout ||
          dioError.type == DioExceptionType.receiveTimeout) {
        errorMessage = AppStrings.T.lbl_connection_timeout_msg;
      } else if (dioError.type == DioExceptionType.connectionError) {
        errorMessage = AppStrings.T.lbl_no_internet_msg;
      }

      signInState.value = FailedState(
        isRetirable: false,
        error: UserFriendlyError(AppStrings.T.lbl_error, errorMessage),
        statusCode: dioError.response?.statusCode ?? 500,
      );

      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: errorMessage,
      );
    } catch (e) {
      // Handle any other unexpected errors
      Get.log('Unexpected error during login: $e');

      signInState.value = FailedState(
        isRetirable: false,
        error: UserFriendlyError(
          AppStrings.T.lbl_error,
          AppStrings.T.lbl_unexpected_error,
        ),
        statusCode: 500,
      );

      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_something_went_wrong_try_later,
      );
    }
  }

  Future<void> submitSignUpForm() async {
    if (signUpState.value is LoadingState) return;
    if (!isTermsAccepted.value) {
      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message:
            'Please accept the Terms & Conditions and Privacy Policy to continue.',
      );
      signUpState.value = FailedState(
        isRetirable: false,
        error: UserFriendlyError(
          AppStrings.T.lbl_validation_error,
          'Please accept the Terms & Conditions and Privacy Policy to continue.',
        ),
        statusCode: 0,
      );
      return;
    }

    signUpState.value = LoadingState();

    if (signupNameController.text.trim().isEmpty ||
        signupNameGujController.text.trim().isEmpty ||
        signupEmailController.text.trim().isEmpty ||
        signupPasswordController.text.isEmpty ||
        signupConfirmPasswordController.text.isEmpty ||
        selectedDistrict.value.isEmpty ||
        selectedSubDistrict.value.isEmpty ||
        selectedVillage.value.isEmpty) {
      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_fill_all_required_fields,
      );
      signUpState.value = FailedState(
        isRetirable: false,
        error: UserFriendlyError(
          AppStrings.T.lbl_validation_error,
          AppStrings.T.lbl_all_fields_required,
        ),
        statusCode: 0,
      );
      return;
    }

    final emailError = AppValidations.emailValidation(
      signupEmailController.text.trim(),
    );
    if (emailError != null) {
      AppSnackbar.showError(title: AppStrings.T.lbl_error, message: emailError);
      signUpState.value = FailedState(
        isRetirable: false,
        error: UserFriendlyError(AppStrings.T.lbl_validation_error, emailError),
        statusCode: 0,
      );
      return;
    }

    if (signupPasswordController.text != signupConfirmPasswordController.text) {
      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_passwords_do_not_match,
      );
      signUpState.value = FailedState(
        isRetirable: false,
        error: UserFriendlyError(
          AppStrings.T.lbl_validation_error,
          AppStrings.T.lbl_passwords_mismatch,
        ),
        statusCode: 0,
      );
      return;
    }

    try {
      // 1. Check Hive storage first
      String? storedOnesignalId =
          Prefobj.preferences?.get(Prefkeys.ONESIGNAL_ID) as String?;

      // 2. If null, try to fetch it again (one last attempt)
      if (storedOnesignalId == null || storedOnesignalId.isEmpty) {
        Get.log('🔍 OneSignal ID not in Hive, attempting to fetch now...');
        // Short wait only: the ID is also sent after login, so sign-up must
        // not block for long when notifications are off.
        storedOnesignalId = await OneSignalService.getOrWaitForPlayerId(
          timeout: const Duration(seconds: 2),
        );
        if (storedOnesignalId != null) {
          await Prefobj.preferences?.put(
            Prefkeys.ONESIGNAL_ID,
            storedOnesignalId,
          );
        }
      }

      Get.log('📱 OneSignal ID for signup: $storedOnesignalId');

      final fatherNameText = signupFatherNameController.text.trim();
      final fatherNameGujText = signupFatherNameGujController.text.trim();
      final mobileText = signupMobileNoController.text.trim();

      AuthData? response = await _authService.register(
        name: signupNameController.text.trim(),
        nameInGuj: signupNameGujController.text.trim(),
        fatherName: fatherNameText.isEmpty ? null : fatherNameText,
        fatherNameInGuj: fatherNameGujText.isEmpty ? null : fatherNameGujText,
        mobileNo: mobileText.isEmpty ? null : mobileText,
        email: signupEmailController.text.trim(),
        password: signupPasswordController.text,
        gender: selectedGender.value.isEmpty
            ? null
            : (selectedGender.value.toLowerCase() == 'female'
                  ? 'Female'
                  : 'Male'),
        district: selectedDistrict.value,
        subDistrict: selectedSubDistrict.value,
        area: selectedVillage.value,
        onesignalId: (storedOnesignalId == null || storedOnesignalId.isEmpty)
            ? null
            : storedOnesignalId,
      );

      signUpState.value = SuccessState(response);

      Get.log(
        '✅ Signup request sent to Admin with OneSignal ID: $storedOnesignalId',
      );

      AppSnackbar.showSuccess(
        title: AppStrings.T.lbl_successful,
        message:
            'Registration request submitted! Your account is pending admin approval. · રજીસ્ટ્રેશન વિનંતી સફળતાપૂર્વક એડમિનને મોકલાઈ ગઈ છે.',
      );

      Get.offAllNamed(AppRoutes.signIn);
    } on DioException catch (e) {
      Logger.logError('Failed to sign up', error: e, stackTrace: e.stackTrace);
      signUpState.value = FailedState(
        isRetirable: false,
        error: UserFriendlyError(
          AppStrings.T.lbl_error,
          AppStrings.T.lbl_failed_to_sign_up,
        ),
        statusCode: 500,
      );

      _handleAuthApiError(e, AppStrings.T.lbl_failed_to_sign_up);
    } catch (e, stackTrace) {
      Logger.logError('Failed to sign up', error: e, stackTrace: stackTrace);
      signUpState.value = FailedState(
        isRetirable: false,
        error: UserFriendlyError(
          AppStrings.T.lbl_error,
          AppStrings.T.lbl_failed_to_sign_up,
        ),
        statusCode: 500,
      );

      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_failed_to_sign_up,
      );
    }
  }

  userProfileApi({bool showSnackbarOnError = false}) async {
    try {
      UserDataResponse userProfileModel = await ProfileRepository(
        apiClient: ApiClient(),
      ).userProfileApi();

      if (userProfileModel.status == true &&
          userProfileModel.memberData != null) {
        profileData.value = userProfileModel;

        updateProfileNameController.text =
            profileData.value.memberData?.name ?? '';
        updateProfileFatherNameController.text =
            profileData.value.memberData?.fatherName ?? '';
        updateProfileMobileNoController.text =
            profileData.value.memberData?.phoneNumber ?? '';
        updateProfileEmailController.text =
            profileData.value.memberData?.email ?? '';
        // Set selected blood group from profile data
        final profileBloodGroup =
            (profileData.value.memberData?.bloodGroup ?? '').trim();
        if (profileBloodGroup.isEmpty ||
            profileBloodGroup.toLowerCase() == 'null' ||
            profileBloodGroup.toLowerCase() == 'unknown') {
          selectedBloodGroup.value = 'Null';
        } else {
          final matchedBloodGroup = bloodGroups.firstWhereOrNull(
            (bg) => bg.toLowerCase() == profileBloodGroup.toLowerCase(),
          );
          selectedBloodGroup.value = matchedBloodGroup ?? 'Null';
        }
        updateProfileResidentAddressController.text =
            profileData.value.memberData?.residentAddress ?? '';
        updateProfileEducationController.text =
            profileData.value.memberData?.education ?? '';
        selectedGender.value = profileData.value.memberData?.gender != null
            ? (profileData.value.memberData!.gender == true ? 'Male' : 'Female')
            : 'No Select';
        updateProfileDateOfBirthController.text = AppDateUtils.format(
          profileData.value.memberData?.dateOfBirth,
        );

        // Translate English names to Gujarati
        await _translateProfileNamesToGujarati();

        // Populate location dropdowns with data from profile
        await _populateLocationData();
      }
    } on DioException catch (e) {
      Logger.logError("Error fetching profile data", error: e);
      if (showSnackbarOnError) {
        _handleAuthApiError(e, AppStrings.T.lbl_failed_to_load_profile);
      }
    } catch (e) {
      Logger.logError("Error fetching profile data", error: e);
      if (showSnackbarOnError) {
        AppSnackbar.showError(
          title: AppStrings.T.lbl_error,
          message: AppStrings.T.lbl_failed_to_load_profile,
        );
      }
    }
  }

  /// Translate profile English names to Gujarati
  Future<void> _translateProfileNamesToGujarati() async {
    try {
      final name = updateProfileNameController.text.trim();
      final fatherName = updateProfileFatherNameController.text.trim();

      // Translate name
      if (name.isNotEmpty && _containsAlphabetic(name)) {
        isTranslatingUpdateProfileName.value = true;
        final nameTranslation = await _translator.translate(
          name,
          from: 'en',
          to: 'gu',
        );
        updateProfileNameGujController.text = nameTranslation.text;
        isTranslatingUpdateProfileName.value = false;
        Get.log(
          '✅ Profile name translated: "$name" -> "${nameTranslation.text}"',
        );
      }

      // Translate father name
      if (fatherName.isNotEmpty && _containsAlphabetic(fatherName)) {
        isTranslatingUpdateProfileFatherName.value = true;
        final fatherNameTranslation = await _translator.translate(
          fatherName,
          from: 'en',
          to: 'gu',
        );
        updateProfileFatherNameGujController.text = fatherNameTranslation.text;
        isTranslatingUpdateProfileFatherName.value = false;
        Get.log(
          '✅ Profile father name translated: "$fatherName" -> "${fatherNameTranslation.text}"',
        );
      }
    } catch (e) {
      Get.log('❌ Error translating profile names: $e');
      isTranslatingUpdateProfileName.value = false;
      isTranslatingUpdateProfileFatherName.value = false;
    }
  }

  /// Populates district, sub-district, and village dropdowns based on profile data
  Future<void> _populateLocationData() async {
    try {
      final districtName = profileData.value.memberData?.district ?? '';
      final subDivisionName = profileData.value.memberData?.subDivision ?? '';
      final villageName = profileData.value.memberData?.village ?? '';

      if (districtName.isEmpty) return;

      final district = districtList.value.firstWhereOrNull(
        (d) => d.districtName?.toLowerCase() == districtName.toLowerCase(),
      );

      if (district != null) {
        selectedDistrict.value = district.id?.toString() ?? '';

        if (subDivisionName.isNotEmpty && selectedDistrict.value.isNotEmpty) {
          await fetchSubDistrictList(selectedDistrict.value);

          final subDistrict = subDistrictList.value.firstWhereOrNull(
            (sd) =>
                sd.subDistrictName?.toLowerCase() ==
                subDivisionName.toLowerCase(),
          );

          if (subDistrict != null) {
            selectedSubDistrict.value = subDistrict.id?.toString() ?? '';

            if (villageName.isNotEmpty &&
                selectedSubDistrict.value.isNotEmpty) {
              await fetchVillageList(selectedSubDistrict.value);

              final village = villageList.value.firstWhereOrNull(
                (v) =>
                    v.villageName?.toLowerCase() == villageName.toLowerCase(),
              );

              if (village != null) {
                selectedVillage.value = village.id?.toString() ?? '';
              }
            }
          }
        }
      }
    } catch (e) {
      Get.log('❌ Error populating location data: $e');
    }
  }

  Future<void> updateProfile() async {
    if (updateProfileNameController.text.isEmpty ||
        updateProfileEmailController.text.isEmpty ||
        updateProfileResidentAddressController.text.isEmpty ||
        updateProfileMobileNoController.text.isEmpty ||
        updateProfileEducationController.text.isEmpty ||
        updateProfileDateOfBirthController.text.isEmpty ||
        selectedDistrict.value.isEmpty ||
        selectedSubDistrict.value.isEmpty ||
        selectedVillage.value.isEmpty) {
      Get.snackbar(
        AppStrings.T.lbl_error,
        AppStrings.T.lbl_all_fields_required_fill,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.customColors.red!,
      );
      return;
    }
    if (updateProfileState.value is LoadingState) return;
    Get.log('updateProfile');

    updateProfileState.value = LoadingState();

    try {
      // Prepare profile image data
      dynamic profileImageData;
      if (selectedProfileImage.value != null) {
        // If image is selected, pass the file path as a list
        profileImageData = [selectedProfileImage.value!.path];
        Get.log('Profile image selected: ${selectedProfileImage.value!.path}');
      } else {
        // If no image selected, pass empty string
        profileImageData = '';
        Get.log('No profile image selected');
      }

      final updateFatherNameText = updateProfileFatherNameController.text
          .trim();
      final updateFatherNameGujText = updateProfileFatherNameGujController.text
          .trim();

      UpdateProfileModel response =
          await ProfileRepository(apiClient: ApiClient()).updateProfileApi(
            name: updateProfileNameController.text.trim(),
            fatherName: updateFatherNameText.isEmpty
                ? null
                : updateFatherNameText,
            email: updateProfileEmailController.text.trim(),
            bloodGroup:
                (selectedBloodGroup.value.trim().isEmpty ||
                    selectedBloodGroup.value.toLowerCase() == 'null' ||
                    selectedBloodGroup.value.toLowerCase() == 'unknown')
                ? null
                : selectedBloodGroup.value.trim(),
            residentAddress: updateProfileResidentAddressController.text.trim(),
            district: selectedDistrict.value,
            subDistrict: selectedSubDistrict.value,
            villageName: selectedVillage.value,
            phoneNumber: updateProfileMobileNoController.text.trim(),
            dateOfBirth: updateProfileDateOfBirthController.text.trim(),
            education: updateProfileEducationController.text.trim(),
            gender:
                (selectedGender.value.isEmpty ||
                    selectedGender.value.toLowerCase() == 'no select')
                ? null
                : (selectedGender.value.toLowerCase() == 'female'
                      ? 'Female'
                      : 'Male'),
            profileImage: profileImageData,
            nameGuj: updateProfileNameGujController.text.trim(),
            fatherNameGuj: updateFatherNameGujText.isEmpty
                ? null
                : updateFatherNameGujText,
          );

      if (response.status == true) {
        updateProfileState.value = SuccessState(response);

        // Clear selected image after successful update
        selectedProfileImage.value = null;

        // Refresh profile data FIRST, then navigate back
        // This ensures ViewProfileScreen shows updated data
        try {
          final homeController = getIt<HomeController>();
          homeController.needsRefresh.value = true;

          // Wait for profile data to refresh before navigating back
          await homeController.userProfileApi(force: true);

          // Also refresh AuthController's profile data
          await userProfileApi();

          // Now navigate back - data is already refreshed
          Get.back();
        } catch (e) {
          Get.log('Error refreshing profile: $e');
          // Still navigate back even if refresh fails
          Get.back();
        }
      } else {
        AppSnackbar.showError(
          title: AppStrings.T.lbl_error,
          message: response.message,
        );
      }
    } on DioException catch (e) {
      updateProfileState.value = FailedState(
        isRetirable: true,
        error: UserFriendlyError(
          AppStrings.T.lbl_profile_update_failed,
          AppStrings.T.lbl_unable_to_update_profile,
        ),
        statusCode: 500,
      );

      _handleAuthApiError(e, AppStrings.T.lbl_failed_to_update_profile);
    } catch (e) {
      updateProfileState.value = FailedState(
        isRetirable: true,
        error: UserFriendlyError(
          AppStrings.T.lbl_profile_update_failed,
          AppStrings.T.lbl_unable_to_update_profile,
        ),
        statusCode: 500,
      );

      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_failed_to_update_profile,
      );
    }
  }

  Future<void> forgotPasswordApi(String forgetPasswordEmail) async {
    if (forforgetPasswordState.value is LoadingState) return;
    if (forgetPasswordEmail.isEmpty) {
      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_enter_registered_email,
      );
      return;
    }

    try {
      forforgetPasswordState.value = LoadingState();
      Get.log("📩 Sending Forgot Password request...");
      Get.log(forgetPasswordEmail);
      //signInState.value = LoadingState();

      final response = await AuthRepository(
        apiClient: ApiClient(),
      ).forgotPasswordApi(email: forgetPasswordEmail);

      if (response.status == true) {
        forforgetPasswordState.value = SuccessState(response);
        Get.toNamed(AppRoutes.varificationScreen);
      } else {
        forforgetPasswordState.value = FailedState(
          isRetirable: false,
          error: UserFriendlyError(AppStrings.T.lbl_failed, response.message),
          statusCode: 400,
        );

        AppSnackbar.showError(
          title: AppStrings.T.lbl_failed,
          message: response.message,
        );
      }
    } on DioException catch (dioError) {
      Get.log("❌ Forgot Password DioException: $dioError");

      // Extract error message from API response
      String errorMessage = AppStrings.T.lbl_something_went_wrong_try_later;

      if (dioError.response != null) {
        try {
          final responseData = dioError.response?.data;
          if (responseData is Map<String, dynamic>) {
            errorMessage =
                responseData['message'] ??
                responseData['error'] ??
                AppStrings.T.lbl_unable_to_send_otp;
          } else if (responseData is String) {
            errorMessage = responseData;
          }
        } catch (e) {
          Get.log('Error parsing error response: $e');
        }
      } else if (dioError.type == DioExceptionType.connectionTimeout ||
          dioError.type == DioExceptionType.sendTimeout ||
          dioError.type == DioExceptionType.receiveTimeout) {
        errorMessage = AppStrings.T.lbl_connection_timeout_msg;
      } else if (dioError.type == DioExceptionType.connectionError) {
        errorMessage = AppStrings.T.lbl_no_internet_msg;
      }

      forforgetPasswordState.value = FailedState(
        isRetirable: false,
        error: UserFriendlyError(AppStrings.T.lbl_error, errorMessage),
        statusCode: dioError.response?.statusCode ?? 500,
      );

      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: errorMessage,
      );
    } catch (e) {
      Get.log("❌ Forgot Password Unexpected Error: $e");

      forforgetPasswordState.value = FailedState(
        isRetirable: false,
        error: UserFriendlyError(
          AppStrings.T.lbl_error,
          AppStrings.T.lbl_something_went_wrong_try_later,
        ),
        statusCode: 500,
      );

      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_something_went_wrong_try_later,
      );
    }
  }

  Future<void> verifyOtp(String email, String otp) async {
    if (isLoading.value) return;
    if (email.isEmpty || otp.isEmpty) {
      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_enter_email_and_otp,
      );
      return;
    }

    try {
      isLoading.value = true;

      final response = await AuthRepository(
        apiClient: ApiClient(),
      ).verifyOtpApi(email: email, otp: otp);

      if (response.status) {
        Get.log("✅ OTP Verified Successfully");
        getIt<SharedPreferences>().setToken = response.token;

        // Save token and user ID if needed
        Get.log("Token: ${response.token}");
        Get.log("User ID: ${response.userId}");

        // Navigate to Reset Password screen
        Get.toNamed(
          AppRoutes.resetPasswordScreen,
          arguments: {
            "token": response.token,
            "userId": response.userId,
            "email": email,
          },
        );
      } else {
        AppSnackbar.showError(
          title: AppStrings.T.lbl_failed,
          message: response.message,
        );
      }
    } on DioException catch (error) {
      Get.log("❌ Verify OTP API Error: $error");
      _handleAuthApiError(error, AppStrings.T.lbl_failed_to_verify_otp);
    } catch (error) {
      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_something_went_wrong_try_again,
      );
      Get.log("❌ Verify OTP API Error: $error");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resetPassword() async {
    if (resetPasswordState.value is LoadingState) return;
    final password = newPasswordController.text.trim();

    if (password.isEmpty) {
      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_enter_new_password,
      );
      return;
    }

    resetPasswordState.value = LoadingState();

    try {
      ResetPasswordResponse response = await AuthRepository(
        apiClient: ApiClient(),
      ).resetPasswordApi(password: password);

      if (response.status) {
        resetPasswordState.value = SuccessState(response);

        // Clear all forgot password related fields before navigating away
        clearForgotPasswordFields();

        // Navigate to Sign-In after success
        Get.offAllNamed(AppRoutes.signIn);
      } else {
        resetPasswordState.value = FailedState(
          isRetirable: false,
          error: UserFriendlyError(
            AppStrings.T.lbl_reset_failed,
            response.message,
          ),
          statusCode: 400,
        );

        AppSnackbar.showError(
          title: AppStrings.T.lbl_error,
          message: response.message,
        );
      }
    } catch (e) {
      resetPasswordState.value = FailedState(
        isRetirable: true,
        error: UserFriendlyError(
          AppStrings.T.lbl_error,
          AppStrings.T.lbl_something_went_wrong_resetting_password,
        ),
        statusCode: 400,
      );

      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_something_went_wrong_try_again,
      );
    }
  }

  Future<void> deleteAccountApi() async {
    if (deleteAccountState.value is LoadingState) return;
    // Set before the request: the guard above was never armed before, so a
    // double tap sent two delete requests.
    deleteAccountState.value = LoadingState();
    try {
      DeleteAccountResponse response = await AuthRepository(
        apiClient: ApiClient(),
      ).deleteAccountApi();

      if (response.status) {
        deleteAccountState.value = SuccessState(response);

        // Clear all forgot password related fields before navigating away
        clearForgotPasswordFields();

        // Clear the whole local session (prefs, Hive, cache, controllers)
        await SessionManager.clearLocalSession();
        deleteAccountState.value = ApiState.initial();

        // Navigate to Sign-In after success
        Get.offAllNamed(AppRoutes.signIn);
      } else {
        deleteAccountState.value = FailedState(
          isRetirable: false,
          error: UserFriendlyError(
            AppStrings.T.lbl_delete_account_failed,
            response.message,
          ),
          statusCode: 400,
        );

        AppSnackbar.showError(
          title: AppStrings.T.lbl_error,
          message: response.message,
        );
      }
    } catch (e) {
      deleteAccountState.value = FailedState(
        isRetirable: true,
        error: UserFriendlyError(
          AppStrings.T.lbl_error,
          AppStrings.T.lbl_something_went_wrong_deleting_account,
        ),
        statusCode: 400,
      );

      AppSnackbar.showError(
        title: AppStrings.T.lbl_error,
        message: AppStrings.T.lbl_something_went_wrong_try_again,
      );
    }
  }

  /// API State for logout
  var logoutState = ApiState.initial().obs;

  /// Logs out. The server is told first (it needs the token), but a slow or
  /// failed call never keeps the user signed in: the local session is
  /// always cleared and the app always returns to Sign In.
  Future<void> logoutApi() async {
    if (logoutState.value is LoadingState) return;
    Get.log('🔄 Starting logout...');
    logoutState.value = LoadingState();

    try {
      Get.log('📤 Calling logout API...');
      final response = await AuthRepository(
        apiClient: ApiClient(),
      ).logoutApi().timeout(const Duration(seconds: 5));
      Get.log(
        '📥 Logout API Response: status=${response.status}, message=${response.message}',
      );
    } catch (e) {
      Get.log('⚠️ Logout API failed, clearing the local session anyway: $e');
    }

    try {
      await SessionManager.clearLocalSession();
      Get.log('✅ Logout successful - All data cleared');
    } catch (e, stackTrace) {
      Get.log('❌ Error clearing session: $e');
      Get.log('StackTrace: $stackTrace');
    } finally {
      logoutState.value = ApiState.initial();
      // Navigate to Sign-In
      Get.offAllNamed(AppRoutes.signIn);
    }
  }

  /// Centralized error handling helper for AuthController
  void _handleAuthApiError(DioException error, String customMessage) {
    String message = customMessage;

    // Try to extract error message from API response
    if (error.response?.data is Map<String, dynamic>) {
      final responseData = error.response?.data as Map<String, dynamic>?;
      if (responseData != null) {
        if (responseData.containsKey('message') &&
            responseData['message'] != null) {
          message = responseData['message'].toString();
        } else if (responseData.containsKey('detail') &&
            responseData['detail'] != null) {
          message = responseData['detail'].toString();
        } else if (responseData.containsKey('error') &&
            responseData['error'] != null) {
          message = responseData['error'].toString();
        } else if (responseData.isNotEmpty) {
          final firstVal = responseData.values.first;
          if (firstVal is List && firstVal.isNotEmpty) {
            message = firstVal.first.toString();
          } else {
            message = firstVal.toString();
          }
        }
      }
    } else if (error.response?.data is String &&
        (error.response?.data as String).isNotEmpty) {
      message = error.response!.data as String;
    } else if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      message = AppStrings.T.lbl_connection_timeout_msg;
    } else if (error.type == DioExceptionType.connectionError) {
      message = AppStrings.T.lbl_no_internet_msg;
    }

    AppSnackbar.showError(
      title: AppStrings.T.lbl_error,
      message: message,
      duration: const Duration(seconds: 3),
    );
  }

  /// Clear all login form fields
  void clearLoginFields() {
    emailController.clear();
    passwordController.clear();
  }

  /// Clear all signup form fields and selections
  void clearSignupFields() {
    signupNameController.clear();
    signupNameGujController.clear();
    signupFatherNameController.clear();
    signupFatherNameGujController.clear();
    signupEmailController.clear();
    signupMobileNoController.clear();
    signupPasswordController.clear();
    signupConfirmPasswordController.clear();

    // Clear selections
    selectedGender.value = '';
    selectedDistrict.value = '';
    selectedSubDistrict.value = '';
    selectedVillage.value = '';
    isTermsAccepted.value = false;

    // Clear lists
    subDistrictList.value = [];
    villageList.value = [];

    // Clear profile image
    selectedProfileImage.value = null;

    // Cancel any pending translation timers
    _nameTranslationDebounce?.cancel();
    _fatherNameTranslationDebounce?.cancel();
  }

  /// Setup listeners for auto-translating English names to Gujarati
  void setupNameTranslationListeners() {
    // Remove previous listeners to avoid duplicates
    signupNameController.removeListener(_onNameChanged);
    signupFatherNameController.removeListener(_onFatherNameChanged);
    signupNameGujController.removeListener(_onNameGujChanged);
    signupFatherNameGujController.removeListener(_onFatherNameGujChanged);

    // Reset translation version counters
    _nameTranslationVersion = 0;
    _fatherNameTranslationVersion = 0;

    // Add new listeners
    signupNameController.addListener(_onNameChanged);
    signupFatherNameController.addListener(_onFatherNameChanged);
    signupNameGujController.addListener(_onNameGujChanged);
    signupFatherNameGujController.addListener(_onFatherNameGujChanged);
  }

  // Version counters to prevent stale translations from updating fields
  int _nameTranslationVersion = 0;
  int _fatherNameTranslationVersion = 0;

  /// Listener for name field changes
  void _onNameChanged() {
    final text = signupNameController.text.trim();

    // Cancel previous timers
    _nameTranslationDebounce?.cancel();
    _signupNameSurnameRemovalTimer?.cancel();

    // Increment version to invalidate any in-flight translations
    _nameTranslationVersion++;
    final currentVersion = _nameTranslationVersion;

    if (text.isEmpty) {
      signupNameGujController.clear();
      isTranslatingName.value = false;
      return;
    }

    // Only translate if text contains alphabetic characters
    if (!_containsAlphabetic(text)) {
      return;
    }

    // Debounce for 600ms to avoid too many API calls
    _nameTranslationDebounce = Timer(const Duration(milliseconds: 600), () {
      _translateToGujarati(
        text,
        signupNameGujController,
        isTranslatingName,
        currentVersion,
        () => _nameTranslationVersion,
        signupNameController,
      );
    });

    // Surname removal: After 1.5 seconds of no typing, remove surname if present
    _signupNameSurnameRemovalTimer = Timer(
      const Duration(milliseconds: 2000),
      () {
        _removeSurnameFromController(signupNameController);
      },
    );
  }

  /// Listener for father name field changes
  void _onFatherNameChanged() {
    final text = signupFatherNameController.text.trim();

    // Cancel previous timers
    _fatherNameTranslationDebounce?.cancel();
    _signupFatherNameSurnameRemovalTimer?.cancel();

    // Increment version to invalidate any in-flight translations
    _fatherNameTranslationVersion++;
    final currentVersion = _fatherNameTranslationVersion;

    if (text.isEmpty) {
      signupFatherNameGujController.clear();
      isTranslatingFatherName.value = false;
      return;
    }

    // Only translate if text contains alphabetic characters
    if (!_containsAlphabetic(text)) {
      return;
    }

    // Debounce for 600ms to avoid too many API calls
    _fatherNameTranslationDebounce = Timer(
      const Duration(milliseconds: 600),
      () {
        _translateToGujarati(
          text,
          signupFatherNameGujController,
          isTranslatingFatherName,
          currentVersion,
          () => _fatherNameTranslationVersion,
          signupFatherNameController,
        );
      },
    );

    // Surname removal: After 1.5 seconds of no typing, remove surname if present
    _signupFatherNameSurnameRemovalTimer = Timer(
      const Duration(milliseconds: 2000),
      () {
        _removeSurnameFromController(signupFatherNameController);
      },
    );
  }

  /// Check if text contains alphabetic characters
  bool _containsAlphabetic(String text) {
    return RegExp(r'[a-zA-Z]').hasMatch(text);
  }

  /// Removes Sabhaya surname variations from a text controller
  /// Called after 1.5 seconds of no typing to auto-clean the name
  void _removeSurnameFromController(TextEditingController controller) {
    final currentText = controller.text;
    if (currentText.isEmpty) return;

    // Use the removeSabhayaSurname function from validations
    final cleanedText = removeSabhayaSurname(currentText);

    // Only update if surname was actually removed
    if (cleanedText != currentText) {
      controller.text = cleanedText;
      // Move cursor to end
      controller.selection = TextSelection.collapsed(
        offset: cleanedText.length,
      );
      Get.log('🧹 Surname auto-removed: "$currentText" -> "$cleanedText"');
    }
  }

  /// Removes Gujarati Sabhaya surname variations from a text controller
  void _removeGujaratiSurnameFromController(TextEditingController controller) {
    final currentText = controller.text;
    if (currentText.isEmpty) return;

    final cleanedText = removeSabhayaSurnameGujarati(currentText);

    if (cleanedText != currentText) {
      controller.text = cleanedText;
      controller.selection = TextSelection.collapsed(
        offset: cleanedText.length,
      );
      Get.log(
        '🧹 Gujarati Surname auto-removed: "$currentText" -> "$cleanedText"',
      );
    }
  }

  /// Listener for Gujarati name field changes
  void _onNameGujChanged() {
    _signupNameGujSurnameRemovalTimer?.cancel();
    _signupNameGujSurnameRemovalTimer = Timer(
      const Duration(milliseconds: 1500),
      () {
        _removeGujaratiSurnameFromController(signupNameGujController);
      },
    );
  }

  /// Listener for Gujarati father name field changes
  void _onFatherNameGujChanged() {
    _signupFatherNameGujSurnameRemovalTimer?.cancel();
    _signupFatherNameGujSurnameRemovalTimer = Timer(
      const Duration(milliseconds: 1500),
      () {
        _removeGujaratiSurnameFromController(signupFatherNameGujController);
      },
    );
  }

  /// Listener for update profile Gujarati name field changes
  void _onUpdateProfileNameGujChanged() {
    _updateProfileNameGujSurnameRemovalTimer?.cancel();
    _updateProfileNameGujSurnameRemovalTimer = Timer(
      const Duration(milliseconds: 1500),
      () {
        _removeGujaratiSurnameFromController(updateProfileNameGujController);
      },
    );
  }

  /// Listener for update profile Gujarati father name field changes
  void _onUpdateProfileFatherNameGujChanged() {
    _updateProfileFatherNameGujSurnameRemovalTimer?.cancel();
    _updateProfileFatherNameGujSurnameRemovalTimer = Timer(
      const Duration(milliseconds: 1500),
      () {
        _removeGujaratiSurnameFromController(
          updateProfileFatherNameGujController,
        );
      },
    );
  }

  /// Translate text from English to Gujarati with race condition protection
  Future<void> _translateToGujarati(
    String text,
    TextEditingController targetController,
    RxBool loadingState,
    int translationVersion,
    int Function() getCurrentVersion,
    TextEditingController sourceController,
  ) async {
    if (text.isEmpty) return;

    try {
      loadingState.value = true;

      final translation = await _translator.translate(
        text,
        from: 'en',
        to: 'gu',
      );

      // Only update if this translation is still valid (version matches and source hasn't changed)
      if (translationVersion == getCurrentVersion() &&
          sourceController.text.trim() == text) {
        targetController.text = translation.text;
        Get.log('✅ Translated "$text" to "${translation.text}"');
      } else {
        Get.log('⏭️ Skipped stale translation for "$text"');
      }
    } catch (e) {
      Get.log('❌ Translation error: $e');
      // Silently fail - don't show error to user, they can still type manually
    } finally {
      // Only reset loading if this is still the current version
      if (translationVersion == getCurrentVersion()) {
        loadingState.value = false;
      }
    }
  }

  /// Remove translation listeners when not needed
  void removeNameTranslationListeners() {
    signupNameController.removeListener(_onNameChanged);
    signupFatherNameController.removeListener(_onFatherNameChanged);
    signupNameGujController.removeListener(_onNameGujChanged);
    signupFatherNameGujController.removeListener(_onFatherNameGujChanged);

    _nameTranslationDebounce?.cancel();
    _fatherNameTranslationDebounce?.cancel();
    _signupNameSurnameRemovalTimer?.cancel();
    _signupFatherNameSurnameRemovalTimer?.cancel();
    _signupNameGujSurnameRemovalTimer?.cancel();
    _signupFatherNameGujSurnameRemovalTimer?.cancel();

    _nameTranslationVersion++;
    _fatherNameTranslationVersion++;
    isTranslatingName.value = false;
    isTranslatingFatherName.value = false;
  }

  // ==================== UPDATE PROFILE TRANSLATION ====================

  // Version counters for update profile translation
  int _updateProfileNameTranslationVersion = 0;
  int _updateProfileFatherNameTranslationVersion = 0;

  /// Setup listeners for auto-translating English names to Gujarati in Update Profile
  void setupUpdateProfileTranslationListeners() {
    // Remove previous listeners to avoid duplicates
    updateProfileNameController.removeListener(_onUpdateProfileNameChanged);
    updateProfileFatherNameController.removeListener(
      _onUpdateProfileFatherNameChanged,
    );
    updateProfileNameGujController.removeListener(
      _onUpdateProfileNameGujChanged,
    );
    updateProfileFatherNameGujController.removeListener(
      _onUpdateProfileFatherNameGujChanged,
    );

    // Reset translation version counters
    _updateProfileNameTranslationVersion = 0;
    _updateProfileFatherNameTranslationVersion = 0;

    // Add new listeners
    updateProfileNameController.addListener(_onUpdateProfileNameChanged);
    updateProfileFatherNameController.addListener(
      _onUpdateProfileFatherNameChanged,
    );
    updateProfileNameGujController.addListener(_onUpdateProfileNameGujChanged);
    updateProfileFatherNameGujController.addListener(
      _onUpdateProfileFatherNameGujChanged,
    );
  }

  /// Listener for update profile name field changes
  void _onUpdateProfileNameChanged() {
    final text = updateProfileNameController.text.trim();

    // Cancel previous timers
    _updateProfileNameTranslationDebounce?.cancel();
    _updateProfileNameSurnameRemovalTimer?.cancel();

    // Increment version to invalidate any in-flight translations
    _updateProfileNameTranslationVersion++;
    final currentVersion = _updateProfileNameTranslationVersion;

    if (text.isEmpty) {
      updateProfileNameGujController.clear();
      isTranslatingUpdateProfileName.value = false;
      return;
    }

    // Only translate if text contains alphabetic characters
    if (!_containsAlphabetic(text)) {
      return;
    }

    // Debounce for 600ms to avoid too many API calls
    _updateProfileNameTranslationDebounce = Timer(
      const Duration(milliseconds: 600),
      () {
        _translateToGujarati(
          text,
          updateProfileNameGujController,
          isTranslatingUpdateProfileName,
          currentVersion,
          () => _updateProfileNameTranslationVersion,
          updateProfileNameController,
        );
      },
    );

    // Surname removal: After 1.5 seconds of no typing, remove surname if present
    _updateProfileNameSurnameRemovalTimer = Timer(
      const Duration(milliseconds: 2000),
      () {
        _removeSurnameFromController(updateProfileNameController);
      },
    );
  }

  /// Listener for update profile father name field changes
  void _onUpdateProfileFatherNameChanged() {
    final text = updateProfileFatherNameController.text.trim();

    // Cancel previous timers
    _updateProfileFatherNameTranslationDebounce?.cancel();
    _updateProfileFatherNameSurnameRemovalTimer?.cancel();

    // Increment version to invalidate any in-flight translations
    _updateProfileFatherNameTranslationVersion++;
    final currentVersion = _updateProfileFatherNameTranslationVersion;

    if (text.isEmpty) {
      updateProfileFatherNameGujController.clear();
      isTranslatingUpdateProfileFatherName.value = false;
      return;
    }

    // Only translate if text contains alphabetic characters
    if (!_containsAlphabetic(text)) {
      return;
    }

    // Debounce for 600ms to avoid too many API calls
    _updateProfileFatherNameTranslationDebounce = Timer(
      const Duration(milliseconds: 600),
      () {
        _translateToGujarati(
          text,
          updateProfileFatherNameGujController,
          isTranslatingUpdateProfileFatherName,
          currentVersion,
          () => _updateProfileFatherNameTranslationVersion,
          updateProfileFatherNameController,
        );
      },
    );

    // Surname removal: After 1.5 seconds of no typing, remove surname if present
    _updateProfileFatherNameSurnameRemovalTimer = Timer(
      const Duration(milliseconds: 2000),
      () {
        _removeSurnameFromController(updateProfileFatherNameController);
      },
    );
  }

  /// Remove update profile translation listeners when not needed
  void removeUpdateProfileTranslationListeners() {
    updateProfileNameController.removeListener(_onUpdateProfileNameChanged);
    updateProfileFatherNameController.removeListener(
      _onUpdateProfileFatherNameChanged,
    );
    updateProfileNameGujController.removeListener(
      _onUpdateProfileNameGujChanged,
    );
    updateProfileFatherNameGujController.removeListener(
      _onUpdateProfileFatherNameGujChanged,
    );

    _updateProfileNameTranslationDebounce?.cancel();
    _updateProfileFatherNameTranslationDebounce?.cancel();
    _updateProfileNameSurnameRemovalTimer?.cancel();
    _updateProfileFatherNameSurnameRemovalTimer?.cancel();
    _updateProfileNameGujSurnameRemovalTimer?.cancel();
    _updateProfileFatherNameGujSurnameRemovalTimer?.cancel();

    _updateProfileNameTranslationVersion++;
    _updateProfileFatherNameTranslationVersion++;
    isTranslatingUpdateProfileName.value = false;
    isTranslatingUpdateProfileFatherName.value = false;
  }

  /// Clear all update profile form fields
  void clearUpdateProfileFields() {
    updateProfileNameController.clear();
    updateProfileNameGujController.clear();
    updateProfileFatherNameController.clear();
    updateProfileFatherNameGujController.clear();
    updateProfileEmailController.clear();
    selectedBloodGroup.value = '';
    selectedGender.value = '';
    updateProfileResidentAddressController.clear();
    updateProfileMobileNoController.clear();
    updateProfileEducationController.clear();
    updateProfileDateOfBirthController.clear();

    // Clear update selections
    updatedDistrict.value = '';
    updatedSubDistrict.value = '';
    updatedVillage.value = '';
    selectedDistrict.value = '';
    selectedSubDistrict.value = '';
    selectedVillage.value = '';

    // Clear profile image
    selectedProfileImage.value = null;

    // Cancel any pending translation/surname removal timers
    _updateProfileNameTranslationDebounce?.cancel();
    _updateProfileFatherNameTranslationDebounce?.cancel();
    _updateProfileNameSurnameRemovalTimer?.cancel();
    _updateProfileFatherNameSurnameRemovalTimer?.cancel();
    _updateProfileNameGujSurnameRemovalTimer?.cancel();
    _updateProfileFatherNameGujSurnameRemovalTimer?.cancel();
  }

  /// Clear all forgot password/reset form fields
  void clearForgotPasswordFields() {
    forgotEmailController.clear();
    verificationCode.clear();
    newPasswordController.clear();
    newConfirmPasswordController.clear();
  }

  @override
  void onClose() {
    _resendCountdown?.cancel();
    _nameTranslationDebounce?.cancel();
    _fatherNameTranslationDebounce?.cancel();
    _updateProfileNameTranslationDebounce?.cancel();
    _updateProfileFatherNameTranslationDebounce?.cancel();
    _signupNameSurnameRemovalTimer?.cancel();
    _signupFatherNameSurnameRemovalTimer?.cancel();
    _updateProfileNameSurnameRemovalTimer?.cancel();
    _updateProfileFatherNameSurnameRemovalTimer?.cancel();
    _signupNameGujSurnameRemovalTimer?.cancel();
    _signupFatherNameGujSurnameRemovalTimer?.cancel();
    _updateProfileNameGujSurnameRemovalTimer?.cancel();
    _updateProfileFatherNameGujSurnameRemovalTimer?.cancel();
    super.onClose();
  }
}
