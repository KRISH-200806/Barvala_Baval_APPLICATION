import 'app_version_model.dart';

/// Legacy response model kept for backwards compatibility.
/// Wraps [AppVersionModel].
class AndroidVersionResponse {
  final bool status;
  final String message;
  final String version;
  final bool isMandatory;
  final String platform;

  const AndroidVersionResponse({
    required this.status,
    required this.message,
    required this.version,
    this.isMandatory = false,
    this.platform = '',
  });

  /// From JSON
  factory AndroidVersionResponse.fromJson(Map<String, dynamic> json) {
    final model = AppVersionModel.fromJson(json);
    return AndroidVersionResponse(
      status: model.success,
      message: model.message,
      version: model.version,
      isMandatory: model.isMandatory,
      platform: model.platform,
    );
  }

  /// To JSON
  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'version': version,
      'is_mandatory': isMandatory,
      'platform': platform,
    };
  }

  /// Copy with
  AndroidVersionResponse copyWith({
    bool? status,
    String? message,
    String? version,
    bool? isMandatory,
    String? platform,
  }) {
    return AndroidVersionResponse(
      status: status ?? this.status,
      message: message ?? this.message,
      version: version ?? this.version,
      isMandatory: isMandatory ?? this.isMandatory,
      platform: platform ?? this.platform,
    );
  }
}
