import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:sabhaya_parivar/app/data/apis/api_client/api_client.dart';
import 'package:sabhaya_parivar/app/data/apis/api_endpoints/api_end_point.dart';
import 'package:sabhaya_parivar/app/data/models/app_version/app_version_model.dart';
import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class AppVersionRepository {
  final ApiClient apiClient;

  AppVersionRepository({ApiClient? apiClient})
      : apiClient = apiClient ?? ApiClient();

  /// Fetches latest version info for the current platform (Android / iOS).
  ///
  /// Passes `platform` and backwards-compatible `version_id`.
  Future<AppVersionModel?> getAppVersion({
    String? platform,
    int? versionId,
  }) async {
    if (kIsWeb) return null;

    try {
      final isIOS = !kIsWeb && Platform.isIOS;
      final currentPlatform = platform ?? (isIOS ? 'ios' : 'android');
      final fallbackVersionId = versionId ?? (isIOS ? 2 : 1);

      final String url =
          "${ApiEndPoint.baseUrl}${ApiEndPoint.versionControl}?platform=$currentPlatform&version_id=$fallbackVersionId";

      final response = await apiClient.buildRequest(
        RequestType.GET,
        url,
        withoutMessage: true,
      );

      Get.log("✅ App Version Response: $response");

      return AppVersionModel.fromJson(response);
    } on DioException catch (dioError) {
      Get.log("❌ App Version API DioException: $dioError");
      return null;
    } catch (error) {
      Get.log("❌ App Version API Unexpected Error: $error");
      return null;
    }
  }
}
