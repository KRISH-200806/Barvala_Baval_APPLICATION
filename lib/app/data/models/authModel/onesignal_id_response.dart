/// Model for OneSignal ID storage API response
class OneSignalIdResponse {
  final bool status;
  final String message;

  const OneSignalIdResponse({
    required this.status,
    required this.message,
  });

  factory OneSignalIdResponse.fromJson(Map<String, dynamic> json) {
    return OneSignalIdResponse(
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

  OneSignalIdResponse copyWith({
    bool? status,
    String? message,
  }) {
    return OneSignalIdResponse(
      status: status ?? this.status,
      message: message ?? this.message,
    );
  }

  @override
  String toString() {
    return 'OneSignalIdResponse(status: $status, message: $message)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OneSignalIdResponse &&
        other.status == status &&
        other.message == message;
  }

  @override
  int get hashCode => status.hashCode ^ message.hashCode;
}
