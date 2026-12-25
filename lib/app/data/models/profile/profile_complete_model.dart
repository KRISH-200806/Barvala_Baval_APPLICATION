class ProfileCompleteModel {
  bool status;
  String message;
  UserProfileData data;

  ProfileCompleteModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ProfileCompleteModel.fromJson(Map<String, dynamic> json) {
    return ProfileCompleteModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: UserProfileData.fromJson(json['data'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'data': data.toJson(),
    };
  }
}

class UserProfileData {
  String completionPercentage;
  String? profileImage;
  String username;

  UserProfileData({
    required this.completionPercentage,
    this.profileImage,
    required this.username,
  });

  factory UserProfileData.fromJson(Map<String, dynamic> json) {
    return UserProfileData(
      completionPercentage: json['completion_percentage'] ?? '',
      profileImage: json['profile_image'],
      username: json['username'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'completion_percentage': completionPercentage,
      'profile_image': profileImage,
      'username': username,
    };
  }
}
