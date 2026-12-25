class UserApprovalResponseModel {
  final bool status;
  final String message;

  const UserApprovalResponseModel({
    required this.status,
    required this.message,
  });

  /// From JSON
  factory UserApprovalResponseModel.fromJson(Map<String, dynamic> json) {
    return UserApprovalResponseModel(
      status: json['status'] == true,
      message: (json['message'] ?? '').toString(),
    );
  }

  /// To JSON
  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
    };
  }

  /// CopyWith
  UserApprovalResponseModel copyWith({
    bool? status,
    String? message,
  }) {
    return UserApprovalResponseModel(
      status: status ?? this.status,
      message: message ?? this.message,
    );
  }
}
