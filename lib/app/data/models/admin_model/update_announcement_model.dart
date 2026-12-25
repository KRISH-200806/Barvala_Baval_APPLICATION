import 'package:sabhaya_parivar/app/data/models/admin_model/get_announcements_model.dart';

class UpdateAnnouncementResponse {
  final bool status;
  final String message;
  final Announcement? announcement;

  UpdateAnnouncementResponse({
    required this.status,
    required this.message,
    this.announcement,
  });

  UpdateAnnouncementResponse copyWith({
    bool? status,
    String? message,
    Announcement? announcement,
  }) {
    return UpdateAnnouncementResponse(
      status: status ?? this.status,
      message: message ?? this.message,
      announcement: announcement ?? this.announcement,
    );
  }

  factory UpdateAnnouncementResponse.fromJson(Map<String, dynamic> json) {
    return UpdateAnnouncementResponse(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      announcement: json['announcement'] != null
          ? Announcement.fromJson(json['announcement'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'announcement': announcement?.toJson(),
    };
  }
}
