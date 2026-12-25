import 'package:sabhaya_parivar/app/data/models/admin_model/get_announcements_model.dart';

class CreateAnnouncementResponse {
  final bool status;
  final String message;
  final Announcement? announcement;

  CreateAnnouncementResponse({
    required this.status,
    required this.message,
    this.announcement,
  });

  CreateAnnouncementResponse copyWith({
    bool? status,
    String? message,
    Announcement? announcement,
  }) {
    return CreateAnnouncementResponse(
      status: status ?? this.status,
      message: message ?? this.message,
      announcement: announcement ?? this.announcement,
    );
  }

  factory CreateAnnouncementResponse.fromJson(Map<String, dynamic> json) {
    return CreateAnnouncementResponse(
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
