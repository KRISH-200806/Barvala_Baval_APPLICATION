import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';

class AppConfig {
  AppConfig._();
  static String get baseUrl => ApiEndPoint.baseUrl;
  static String get imageUrl => ApiEndPoint.imageUrl;
  static const int timeoutDuration = 5000; // Optional: Timeout for API requests in milliseconds
  static const bool enableLogging = true; // Optional: Flag to enable/disable logging for debugging
}

class EndPoints {
  EndPoints._();
  static const refreshToken = 'members/refreshToken/';
  static const userForgotPassword = 'members/forgot-password/';
  static const userVerifyOTP = 'members/verify-otp/';
  static const userUpdatePassword = 'members/reset-password/';
  static const userSendOTP = 'members/send-otp/';
  static const rawDataPassing = '/rawDataPassing';
  static const requestModelPassing = '/requestModelPassing';

  static const districtdata = 'geography/district/';
  static const subDistrictData = 'geography/sub-district/';
  static const villagedata = 'geography/village/';

  static const userLogin = 'members/login/';
  static const userSignUp = 'members/register/';

  static const profile = 'members/profile/';
  static const profileComplete = 'members/profile/completion/';
  static const userDetails = 'members/';
  static const updateProfile = 'members/profile/update/';
  static const versionControl = 'members/version-control/';
}
