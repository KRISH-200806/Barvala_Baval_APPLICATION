class DeleteAnnouncementResponse {
  final bool status;
  final String message;

  DeleteAnnouncementResponse({required this.status, required this.message});

  DeleteAnnouncementResponse copyWith({bool? status, String? message}) {
    return DeleteAnnouncementResponse(status: status ?? this.status, message: message ?? this.message);
  }

  factory DeleteAnnouncementResponse.fromJson(Map<String, dynamic> json) {
    return DeleteAnnouncementResponse(status: json['status'] as bool, message: json['message'] as String);
  }

  Map<String, dynamic> toJson() {
    return {'status': status, 'message': message};
  }
}
