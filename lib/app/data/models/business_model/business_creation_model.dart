class BusinessCreateResponse {
  final bool? status;
  final String? message;

  BusinessCreateResponse({
    this.status,
    this.message,
  });

  BusinessCreateResponse copyWith({
    bool? status,
    String? message,
  }) {
    return BusinessCreateResponse(
      status: status ?? this.status,
      message: message ?? this.message,
    );
  }

  factory BusinessCreateResponse.fromJson(Map<String, dynamic> json) {
    return BusinessCreateResponse(
      status: json['status'] as bool?,
      message: json['message'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
    };
  }
}
