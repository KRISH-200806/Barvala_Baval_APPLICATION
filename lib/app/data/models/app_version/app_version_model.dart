class AppVersionModel {
  final bool success;
  final String message;
  final String version;
  final String platform;
  final bool isMandatory;
  final String? storeUrl;
  final String? releaseNotes;

  const AppVersionModel({
    this.success = true,
    this.message = '',
    required this.version,
    this.platform = '',
    this.isMandatory = false,
    this.storeUrl,
    this.releaseNotes,
  });

  /// Defensive and tolerant JSON parser supporting multiple response envelopes
  factory AppVersionModel.fromJson(Map<String, dynamic>? json) {
    if (json == null || json.isEmpty) {
      return const AppVersionModel(version: '0.0.0');
    }

    // Handle nested envelopes like {"success": true, "data": {...}} or direct root fields
    final Map<String, dynamic> data = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : ((json['result'] is Map<String, dynamic>)
            ? json['result'] as Map<String, dynamic>
            : json);

    // Extract success flag
    final rawSuccess = json['success'] ?? json['ok'] ?? json['status'] ?? data['success'] ?? data['ok'] ?? data['status'];
    final bool success = _parseBool(rawSuccess, defaultValue: true);

    // Extract message
    final String message = (json['message'] ?? data['message'] ?? '').toString();

    // Extract version string
    final String version = (data['version'] ?? json['version'] ?? '').toString().trim();

    // Extract platform
    final String platform = (data['platform'] ?? json['platform'] ?? '').toString().trim().toLowerCase();

    // Extract isMandatory flag (handles is_mandatory, isMandatory, int 1/0, string "true"/"false")
    final rawMandatory = data['is_mandatory'] ??
        data['isMandatory'] ??
        json['is_mandatory'] ??
        json['isMandatory'] ??
        data['mandatory'] ??
        json['mandatory'];
    final bool isMandatory = _parseBool(rawMandatory, defaultValue: false);

    // Extract storeUrl
    final String? storeUrl = (data['store_url'] ?? data['storeUrl'] ?? data['url'] ?? json['store_url'] ?? json['storeUrl'])?.toString();

    // Extract release notes
    final String? releaseNotes = (data['release_notes'] ?? data['releaseNotes'] ?? data['description'] ?? json['release_notes'] ?? json['description'])?.toString();

    return AppVersionModel(
      success: success,
      message: message,
      version: version.isEmpty ? '0.0.0' : version,
      platform: platform,
      isMandatory: isMandatory,
      storeUrl: storeUrl,
      releaseNotes: releaseNotes,
    );
  }

  static bool _parseBool(dynamic value, {required bool defaultValue}) {
    if (value == null) return defaultValue;
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final s = value.trim().toLowerCase();
      if (s == 'true' || s == '1' || s == 'yes') return true;
      if (s == 'false' || s == '0' || s == 'no') return false;
    }
    return defaultValue;
  }

  Map<String, dynamic> toJson() {
    return {
      'ok': success,
      'message': message,
      'version': version,
      'platform': platform,
      'is_mandatory': isMandatory,
      if (storeUrl != null) 'store_url': storeUrl,
      if (releaseNotes != null) 'release_notes': releaseNotes,
    };
  }

  AppVersionModel copyWith({
    bool? success,
    String? message,
    String? version,
    String? platform,
    bool? isMandatory,
    String? storeUrl,
    String? releaseNotes,
  }) {
    return AppVersionModel(
      success: success ?? this.success,
      message: message ?? this.message,
      version: version ?? this.version,
      platform: platform ?? this.platform,
      isMandatory: isMandatory ?? this.isMandatory,
      storeUrl: storeUrl ?? this.storeUrl,
      releaseNotes: releaseNotes ?? this.releaseNotes,
    );
  }

  @override
  String toString() {
    return 'AppVersionModel(version: $version, isMandatory: $isMandatory, platform: $platform, success: $success)';
  }
}
