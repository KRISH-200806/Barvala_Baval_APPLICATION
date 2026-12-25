class LogoutResponse {
  final bool status;
  final String message;

  const LogoutResponse({
    required this.status,
    required this.message,
  });

  factory LogoutResponse.fromJson(Map<String, dynamic> json) {
    return LogoutResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
    };
  }

  LogoutResponse copyWith({
    bool? status,
    String? message,
  }) {
    return LogoutResponse(
      status: status ?? this.status,
      message: message ?? this.message,
    );
  }
}
