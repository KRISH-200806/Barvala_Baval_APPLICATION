import 'package:sabhaya_parivar/app/utils/constants/app_strings.dart';

class MemberDetailsResponse {
  final bool status;
  final String message;
  final MemberDetailsData? userData;

  MemberDetailsResponse({required this.status, required this.message, this.userData});

  factory MemberDetailsResponse.fromJson(Map<String, dynamic> json) {
    return MemberDetailsResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      userData: json['user_data'] != null ? MemberDetailsData.fromJson(json['user_data']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'status': status, 'message': message, 'user_data': userData?.toJson()};
  }
}

class MemberDetailsData {
  final String id;
  final String profileImage;
  final String name;
  final String fatherName;
  final String surName;
  final String email;
  final String bloodGroup;
  final String residentAddress;
  final String village;
  final String subDivision;
  final String district;
  final bool isVolunteer;
  final bool? gender;
  final String phoneNumber;
  final String education;
  final String dateOfBirth;
  final List<MemberBusinessDetail> businessDetails;

  MemberDetailsData({
    required this.id,
    required this.profileImage,
    required this.name,
    required this.fatherName,
    required this.surName,
    required this.email,
    required this.bloodGroup,
    required this.residentAddress,
    required this.village,
    required this.subDivision,
    required this.district,
    required this.isVolunteer,
    this.gender,
    required this.phoneNumber,
    required this.education,
    required this.dateOfBirth,
    required this.businessDetails,
  });

  static bool? _parseGender(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    final str = value.toString().trim().toLowerCase();
    if (str.isEmpty || str == 'null') return null;
    if (str == 'true' || str == 'male' || str == '1') return true;
    if (str == 'false' || str == 'female' || str == '0') return false;
    return null;
  }

  String get genderDisplay {
    if (gender == true) return AppStrings.T.lbl_male;
    if (gender == false) return AppStrings.T.lbl_female;
    return '';
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    final str = value.toString().trim();
    if (str.toLowerCase() == 'null') return '';
    return str;
  }

  factory MemberDetailsData.fromJson(Map<String, dynamic> json) {
    return MemberDetailsData(
      id: _parseString(json['id'] ?? json['_id']),
      profileImage: _parseString(json['profile_image']),
      name: _parseString(json['name']),
      fatherName: _parseString(json['father_name']),
      surName: _parseString(json['surname']),
      email: _parseString(json['email']),
      bloodGroup: _parseString(json['blood_group']),
      residentAddress: _parseString(json['resident_address']),
      village: _parseString(json['village']),
      subDivision: _parseString(json['sub_division']),
      district: _parseString(json['district']),
      isVolunteer: json['is_volunteer'] ?? false,
      gender: _parseGender(json['gender']),
      phoneNumber: _parseString(
        json['phone_number'] ??
            json['mobile_number'] ??
            json['mobile_no'] ??
            json['mobile'] ??
            json['user_mobile'] ??
            json['contact_number'] ??
            json['phone'],
      ),
      education: _parseString(json['education']),
      dateOfBirth: _parseString(json['date_of_birth']),
      businessDetails:
          (json['business_details'] as List<dynamic>?)?.map((e) => MemberBusinessDetail.fromJson(e)).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'profile_image': profileImage,
      'name': name,
      'father_name': fatherName,
      'surname': surName,
      'email': email,
      'blood_group': bloodGroup,
      'resident_address': residentAddress,
      'village': village,
      'sub_division': subDivision,
      'district': district,
      'is_volunteer': isVolunteer,
      'gender': gender,
      'phone_number': phoneNumber,
      'education': education,
      'date_of_birth': dateOfBirth,
      'business_details': businessDetails.map((e) => e.toJson()).toList(),
    };
  }
}

class MemberBusinessDetail {
  final String businessId;
  final String name;
  final String banner;
  final String category;
  final String subCategory;
  final String address;
  final String phone;
  final String whatsapp;
  final String profile;

  MemberBusinessDetail({
    required this.businessId,
    required this.name,
    required this.banner,
    required this.category,
    required this.subCategory,
    required this.address,
    required this.phone,
    required this.whatsapp,
    required this.profile,
  });

  factory MemberBusinessDetail.fromJson(Map<String, dynamic> json) {
    return MemberBusinessDetail(
      businessId:
          (json['business_id'] ?? json['id'] ?? json['_id'])?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      banner: json['banner']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      subCategory: json['sub_category']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      whatsapp: json['whatsapp']?.toString() ?? '',
      profile: json['profile']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'business_id': businessId,
      'name': name,
      'banner': banner,
      'category': category,
      'sub_category': subCategory,
      'address': address,
      'phone': phone,
      'whatsapp': whatsapp,
      'profile': profile,
    };
  }
}
