import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiEndPoint {
  ApiEndPoint._();

  static String _normalizeUrl(
    String? rawUrl, {
    required String defaultUrl,
    bool ensureTrailingSlash = true,
  }) {
    if (rawUrl == null || rawUrl.trim().isEmpty) {
      return defaultUrl;
    }
    String url = rawUrl.trim();
    if ((url.startsWith('"') && url.endsWith('"')) ||
        (url.startsWith("'") && url.endsWith("'"))) {
      url = url.substring(1, url.length - 1).trim();
    }
    if (url.isEmpty) return defaultUrl;

    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }

    if (ensureTrailingSlash && !url.endsWith('/')) {
      url = '$url/';
    }
    return url;
  }

  static String get baseUrl {
    return _normalizeUrl(
      dotenv.env['BASE_URL'],
      defaultUrl: 'https://prod.sabhayaparivar.com/api/',
      ensureTrailingSlash: true,
    );
  }

  static String get mediaBaseUrl {
    final customUrl = dotenv.env['IMAGE_URL']?.trim();
    if (customUrl != null && customUrl.isNotEmpty) {
      final normalized = _normalizeUrl(
        customUrl,
        defaultUrl: 'https://prod.sabhayaparivar.com/',
        ensureTrailingSlash: true,
      );
      final clean = normalized.replaceAll(RegExp(r'/api/?$'), '');
      return clean.endsWith('/') ? clean : '$clean/';
    }
    final base = baseUrl.replaceAll(RegExp(r'/api/?$'), '');
    return base.endsWith('/') ? base : '$base/';
  }

  static String get imageUrl => mediaBaseUrl;

  /// Safely resolves any relative or absolute image URL to a valid loadable URL
  static String resolveImageUrl(String? rawPath) {
    if (rawPath == null || rawPath.trim().isEmpty) return '';
    final path = rawPath.trim();

    // If it's an asset or local file path
    if (path.startsWith('assets/') || path.startsWith('file://')) return path;

    // If path is a full URL (http/https)
    if (path.startsWith('http://') || path.startsWith('https://')) {
      final mediaIndex = path.indexOf('/media/');
      if (mediaIndex != -1) {
        final mediaSubPath = path.substring(mediaIndex + 1);
        return mediaBaseUrl + mediaSubPath;
      }
      return path;
    }

    // Relative path (e.g. "media/profile/...", "/media/...", or "profile/...")
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    if (cleanPath.startsWith('media/')) {
      return mediaBaseUrl + cleanPath;
    }
    return '${mediaBaseUrl}media/$cleanPath';
  }

  static String get onesignalAppId {
    final id = dotenv.env['ONESIGNAL_APP_ID']?.trim();
    if (id != null && id.isNotEmpty) return id;
    return '008b775a-bc8f-4532-bd23-64a46322c373';
  }

  static const int timeoutDuration = 5000;
  static const bool enableLogging = true;

  // --- Auth / OTP ---
  static const String userLogin = 'members/login/';
  static const String userSignUp = 'members/register/';
  static const String forgetPassword = 'members/forgot-password/';
  static const String userForgotPassword = 'members/forgot-password/';
  static const String verifyOtp = 'members/verify-otp/';
  static const String userVerifyOTP = 'members/verify-otp/';
  static const String resetPassword = 'members/reset-password/';
  static const String userUpdatePassword = 'members/reset-password/';
  static const String userSendOTP = 'members/send-otp/';
  static const String refreshToken = 'members/refreshToken/';
  static const String logout = 'members/logout/';
  static const String deleteAccountUrl = 'members/delete-account/';

  // --- Geography ---
  static const String districtdata = 'geography/district/';
  static const String subDistrictData = 'geography/sub-district/';
  static const String villagedata = 'geography/village/';

  // --- Members / Profile ---
  static const String userdetailsUrl = 'members/';
  static const String userDetails = 'members/';
  static const String userdetailsbyidUrl = 'members/';
  static const String profileUrl = 'members/profile/';
  static const String viewProfileUrl = 'members/profile/';
  static const String profile = 'members/profile/';
  static const String profileCompleteUrl = 'members/profile/completion/';
  static const String profileComplete = 'members/profile/completion/';
  static const String updateProfileUrl = 'members/profile/update/';
  static const String updateProfile = 'members/profile/update/';
  static const String registerVillageUrl =
      'members/unique-registered-locations/';
  static const String pendingApprovalUrl = 'members/pending-approvals/';
  static const String approveUserUrl = 'members/approve/';
  static const String userOnesignalPlayer = 'members/onesignal/';
  static const String oneSignalId = 'members/onesignal/';
  static const String versionControl = 'members/version-control/';
  static const String blockMemberUrl = 'members/block/';

  static String memberDetailsByIdUrl(String memberId) {
    return 'members/$memberId/';
  }

  // --- Business ---
  static const String getBusinesses = 'business/';
  static const String createBusinessUrl = 'business/create/';

  static String updateBusinessByIdUrl(String businessId) {
    return 'business/$businessId/';
  }

  static String deleteBusinessByIdUrl(String businessId) {
    return 'business/$businessId/delete/';
  }

  static const String mainCategoryUrl = 'business/category/';
  static const String subCategoryUrl = 'business/subcategory/';
  static const String businessesAdvertisementUrl = 'business/advertisements/';
  static const String businessPendingListUrl = 'business/pending-list/';
  static const String businessApproveDeclineUrl = 'business/approve-decline/';
  static const String reportBusinessUrl = 'business/report/';
  static const String getBusinessReportsUrl = 'business/reports/';

  // --- Announcements / Events ---
  static const String announcementUrl = 'events/announcements/';
  static const String createAnnouncementUrl = 'events/announcements/create/';

  static String updateAnnouncementByIdUrl(String announcementId) {
    return 'events/announcements/$announcementId/';
  }

  static String deleteAnnouncementByIdUrl(String announcementId) {
    return 'events/announcements/$announcementId/delete/';
  }

  // --- Raw Data Passing (Debug/Testing) ---
  static const String rawDataPassing = '/rawDataPassing';
  static const String requestModelPassing = '/requestModelPassing';

  // --- Privacy Policy & Terms ---
  static String get privacyPolicyUrl {
    final raw = dotenv.env['PRIVACY_POLICY_URL'];
    if (raw == null || raw.trim().isEmpty) return '';
    return _normalizeUrl(raw, defaultUrl: '', ensureTrailingSlash: false);
  }

  static String get termsAndConditionsUrl => _normalizeUrl(
        dotenv.env['TERMS_AND_CONDITIONS_URL'],
        defaultUrl: 'https://prod.sabhayaparivar.com/terms-and-conditions/',
        ensureTrailingSlash: true,
      );
}
