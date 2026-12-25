import 'package:sabhaya_parivar/app/utils/constants/app_strings.dart';

class UpdateProfileModel {
  final bool status;
  final String message;
  final UserData? userData;

  UpdateProfileModel({
    required this.status,
    required this.message,
    this.userData,
  });

  factory UpdateProfileModel.fromJson(Map<String, dynamic> json) {
    return UpdateProfileModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      userData: json['user_data'] != null
          ? UserData.fromJson(json['user_data'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "status": status,
      "message": message,
      "user_data": userData?.toJson(),
    };
  }
}

class UserData {
  final String id;
  final String profileImage;
  final String name;
  final String? gujName;
  final String fatherName;
  final String? gujFatherName;
  final String email;
  final String bloodGroup;
  final String residentAddress;
  final String area;
  final String subDistrict;
  final String district;
  final bool isVolunteer;
  final String? gender;
  final String phoneNumber;
  final String dateOfBirth;
  final String education;

  UserData({
    required this.id,
    required this.profileImage,
    required this.name,
    required this.gujName,
    required this.fatherName,
    required this.gujFatherName,
    required this.email,
    required this.bloodGroup,
    required this.residentAddress,
    required this.area,
    required this.subDistrict,
    required this.district,
    required this.isVolunteer,
    this.gender,
    required this.phoneNumber,
    required this.dateOfBirth,
    required this.education,
  });

  bool? get isMale {
    if (gender == null) return null;
    final str = gender!.trim().toLowerCase();
    if (str == 'true' || str == 'male' || str == '1') return true;
    if (str == 'false' || str == 'female' || str == '0') return false;
    return null;
  }

  String get genderDisplay {
    if (isMale == true) return AppStrings.T.lbl_male;
    if (isMale == false) return AppStrings.T.lbl_female;
    return '';
  }

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: (json['id'] ?? json['_id'])?.toString() ?? '',
      profileImage: json['profile_image'] ?? '',
      name: json['name'] ?? '',
      gujName: json['guj_name'] ?? '',
      fatherName: json['father_name'] ?? '',
      gujFatherName: json['guj_father_name'] ?? '',
      email: json['email'] ?? '',
      bloodGroup: json['blood_group'] ?? '',
      residentAddress: json['resident_address'] ?? '',
      area: json['area'] ?? '',
      subDistrict: json['sub_district'] ?? '',
      district: json['district'] ?? '',
      isVolunteer: json['is_volunteer'] ?? false,
      gender:
          (json['gender'] == null ||
              json['gender'].toString().trim().isEmpty ||
              json['gender'].toString().trim().toLowerCase() == 'null')
          ? null
          : json['gender'].toString(),
      phoneNumber: json['phone_number'] ?? '',
      dateOfBirth: json['date_of_birth'] ?? '',
      education: json['education'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "profile_image": profileImage,
      "name": name,
      "guj_name": gujName,
      "father_name": fatherName,
      "guj_father_name": gujFatherName,
      "email": email,
      "blood_group": bloodGroup,
      "resident_address": residentAddress,
      "area": area,
      "sub_district": subDistrict,
      "district": district,
      "is_volunteer": isVolunteer,
      "gender": gender,
      "phone_number": phoneNumber,
      "date_of_birth": dateOfBirth,
      "education": education,
    };
  }
}
