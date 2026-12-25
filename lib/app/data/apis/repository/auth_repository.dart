import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/data/apis/api_client/api_client.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:sabhaya_parivar/app/data/apis/repository/app_version_repository.dart';
import 'package:sabhaya_parivar/app/data/models/app_version/android_version.dart';
import 'package:sabhaya_parivar/app/data/models/authModel/delete_account_moel.dart';
import 'package:sabhaya_parivar/app/data/models/authModel/forget_pasword_model.dart';
import 'package:sabhaya_parivar/app/data/models/authModel/logout_model.dart';
import 'package:sabhaya_parivar/app/data/models/authModel/onesignal_id_response.dart';
import 'package:sabhaya_parivar/app/data/models/authModel/otp_verification_forget_password_modle.dart';
import 'package:sabhaya_parivar/app/data/models/authModel/reset_password_model.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class AuthRepository {
  final ApiClient apiClient;
  AuthRepository({required this.apiClient});

  Future<ForgetPasswordResponse> forgotPasswordApi({
    required String email,
  }) async {
    try {
      final response = await apiClient.buildRequest(
        RequestType.POST,
        ApiEndPoint.baseUrl + ApiEndPoint.forgetPassword,
        data: {'email': email},
        withoutMessage: true,
      );

      Get.log("✅ Forgot Password Response: $response");

      return ForgetPasswordResponse.fromJson(response);
    } on DioException catch (dioError) {
      Get.log("❌ Forgot Password API Error: $dioError");
      rethrow;
    } catch (error) {
      Get.log("❌ Forgot Password Unexpected Error: $error");
      rethrow;
    }
  }

  Future<VerifyOtpResponse> verifyOtpApi({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await ApiClient().buildRequest(
        RequestType.POST,
        ApiEndPoint.baseUrl + ApiEndPoint.verifyOtp,
        data: {'email': email, 'otp': otp},
        withoutMessage: true,
      );

      Get.log("✅ Verify OTP Response: $response");
      return VerifyOtpResponse.fromJson(response);
    } on DioException catch (dioError) {
      Get.log("❌ Verify OTP API Error: $dioError");
      rethrow;
    } catch (error) {
      Get.log("❌ Verify OTP Unexpected Error: $error");
      rethrow;
    }
  }

  Future<ResetPasswordResponse> resetPasswordApi({
    required String password,
  }) async {
    try {
      final String url = ApiEndPoint.baseUrl + ApiEndPoint.resetPassword;
      var formData = {'password': password};

      final response = await apiClient.buildRequest(
        RequestType.POST,
        url,
        data: formData,
        withoutMessage: true,
      );

      Get.log("✅ Reset Password Response: $response");

      return ResetPasswordResponse.fromJson(response);
    } on DioException catch (dioError) {
      Get.log("❌ Reset Password API Error: $dioError");
      rethrow;
    } catch (error) {
      Get.log("❌ Reset Password Unexpected Error: $error");
      rethrow;
    }
  }

  Future<DeleteAccountResponse> deleteAccountApi() async {
    try {
      final String url = ApiEndPoint.baseUrl + ApiEndPoint.deleteAccountUrl;

      final response = await apiClient.buildRequest(
        RequestType.DELETE,
        url,
        withoutMessage: true,
      );

      Get.log("✅ Delete Account Response: $response");

      return DeleteAccountResponse.fromJson(response);
    } on DioException catch (dioError) {
      Get.log("❌ Delete Account API Error: $dioError");
      rethrow;
    } catch (error) {
      Get.log("❌ Delete Account Unexpected Error: $error");
      rethrow;
    }
  }

  Future<LogoutResponse> logoutApi() async {
    try {
      final String url = ApiEndPoint.baseUrl + ApiEndPoint.logout;

      final response = await apiClient.buildRequest(
        RequestType.POST,
        url,
        withoutMessage: true,
      );

      Get.log("✅ Logout Response: $response");

      return LogoutResponse.fromJson(response);
    } on DioException catch (dioError) {
      Get.log("❌ Logout API Error: $dioError");
      rethrow;
    } catch (error) {
      Get.log("❌ Logout Unexpected Error: $error");
      rethrow;
    }
  }

  Future<AndroidVersionResponse> appVersionApi() async {
    try {
      final model = await AppVersionRepository(apiClient: apiClient).getAppVersion();
      if (model != null) {
        return AndroidVersionResponse(
          status: model.success,
          message: model.message,
          version: model.version,
          isMandatory: model.isMandatory,
          platform: model.platform,
        );
      }
      return const AndroidVersionResponse(
        status: false,
        message: 'No response',
        version: '0.0.0',
      );
    } catch (error) {
      Get.log("❌ App Version Unexpected Error: $error");
      rethrow;
    }
  }

  Future<OneSignalIdResponse> oneSignalIdApi({
    required String oneSignalId,
  }) async {
    try {
      final String url = ApiEndPoint.baseUrl + ApiEndPoint.oneSignalId;

      final response = await apiClient.buildRequest(
        RequestType.POST,
        url,
        data: {'onesignal_id': oneSignalId},
        withoutMessage: true,
      );

      Get.log("✅ OneSignal ID Response: $response");

      return OneSignalIdResponse.fromJson(response);
    } on DioException catch (dioError) {
      Get.log("❌ OneSignal ID API Error: $dioError");
      rethrow;
    } catch (error) {
      Get.log("❌ OneSignal ID Unexpected Error: $error");
      rethrow;
    }
  }
}
