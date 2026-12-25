class VerifyOtpResponse {
  final bool status;
  final String message;
  final String? token;
  final String? userId;

  VerifyOtpResponse({
    required this.status,
    required this.message,
    this.token,
    this.userId,
  });

  factory VerifyOtpResponse.fromJson(Map<String, dynamic> json) {
    return VerifyOtpResponse(
      status: json['status'] == true,
      message: json['message']?.toString() ?? '',
      token: json['token']?.toString(),
      userId: json['user_id']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'token': token,
      'user_id': userId,
    };
  }
}
