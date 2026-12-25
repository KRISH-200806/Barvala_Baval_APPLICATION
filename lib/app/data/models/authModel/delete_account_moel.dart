class DeleteAccountResponse {
  final bool status;
  final String message;

  const DeleteAccountResponse({
    required this.status,
    required this.message,
  });

  factory DeleteAccountResponse.fromJson(Map<String, dynamic> json) {
    return DeleteAccountResponse(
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

  DeleteAccountResponse copyWith({
    bool? status,
    String? message,
  }) {
    return DeleteAccountResponse(
      status: status ?? this.status,
      message: message ?? this.message,
    );
  }
}
