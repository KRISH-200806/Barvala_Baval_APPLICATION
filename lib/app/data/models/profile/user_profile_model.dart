import 'package:sabhaya_parivar/app/utils/constants/app_strings.dart';

class UserDataResponse {
  final bool status;
  final String message;
  final MemberData? memberData;

  UserDataResponse({
    required this.status,
    required this.message,
    this.memberData,
  });

  factory UserDataResponse.fromJson(Map<String, dynamic> json) {
    return UserDataResponse(
      status: json['status'] == true ||
          json['status'] == 1 ||
          json['status'] == 'true',
      message: json['message']?.toString() ?? '',
      memberData: json['member_data'] != null && json['member_data'] is Map
          ? MemberData.fromJson(
              Map<String, dynamic>.from(json['member_data'] as Map),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'member_data': memberData?.toJson(),
    };
  }
}

class MemberData {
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
  final String dateOfBirth;
  final String education;
  final List<BusinessDetails> businessDetails;

  MemberData({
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
    required this.dateOfBirth,
    required this.education,
    required this.businessDetails,
  });

  static String _parseString(dynamic value) {
    if (value == null) return '';
    final str = value.toString().trim();
    if (str.toLowerCase() == 'null') return '';
    return str;
  }

  static bool _parseBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    final str = value.toString().trim().toLowerCase();
    return str == 'true' || str == '1';
  }

  static bool? _parseGender(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    final str = value.toString().trim().toLowerCase();
    if (str.isEmpty || str == 'null' || str == 'no select' || str == 'none') {
      return null;
    }
    if (str == 'true' || str == 'male' || str == '1') return true;
    if (str == 'false' || str == 'female' || str == '0') return false;
    return null;
  }

  String get genderDisplay {
    if (gender == true) return AppStrings.T.lbl_male;
    if (gender == false) return AppStrings.T.lbl_female;
    return '';
  }

  String get initials {
    if (name.trim().isEmpty) return 'SP';
    final words = RegExp(r'[a-zA-Z0-9\u0A80-\u0AFF]+')
        .allMatches(name)
        .map((m) => m.group(0)!)
        .where((w) => w.isNotEmpty)
        .toList();

    if (words.length >= 2) {
      final first = words[0][0];
      final second = words[1][0];
      return (first + second).toUpperCase();
    } else if (words.isNotEmpty) {
      final word = words[0];
      if (word.length >= 2) {
        return word.substring(0, 2).toUpperCase();
      }
      return word.toUpperCase();
    }
    return 'SP';
  }

  factory MemberData.fromJson(Map<String, dynamic> json) {
    return MemberData(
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
      isVolunteer: _parseBool(json['is_volunteer']),
      gender: _parseGender(json['gender']),
      phoneNumber: _parseString(json['phone_number']),
      dateOfBirth: _parseString(json['date_of_birth']),
      education: _parseString(json['education']),
      businessDetails: (json['business_details'] as List<dynamic>?)
              ?.where((e) => e != null && e is Map)
              .map(
                (e) => BusinessDetails.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList() ??
          [],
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
      'date_of_birth': dateOfBirth,
      'education': education,
      'business_details': businessDetails.map((e) => e.toJson()).toList(),
    };
  }
}

class BusinessDetails {
  final String businessId;
  final String category;
  final String subCategory;
  final String name;
  final String address;
  final String phone;
  final String whatsapp;
  final String banner;
  final String profile;
  final String approvalstatus;
  final String addminnote;

  BusinessDetails({
    required this.businessId,
    required this.category,
    required this.subCategory,
    required this.name,
    required this.address,
    required this.phone,
    required this.whatsapp,
    required this.banner,
    required this.profile,
    required this.approvalstatus,
    required this.addminnote,
  });

  factory BusinessDetails.fromJson(Map<String, dynamic> json) {
    return BusinessDetails(
      businessId: MemberData._parseString(
        json['business_id'] ?? json['id'] ?? json['_id'],
      ),
      category: MemberData._parseString(json['category']),
      subCategory: MemberData._parseString(json['sub_category']),
      name: MemberData._parseString(json['name']),
      address: MemberData._parseString(json['address']),
      phone: MemberData._parseString(json['phone'] ?? json['phone_number']),
      whatsapp: MemberData._parseString(json['whatsapp']),
      banner: MemberData._parseString(json['banner']),
      profile: MemberData._parseString(json['profile']),
      approvalstatus: MemberData._parseString(json['approval_status']),
      addminnote: MemberData._parseString(json['admin_note']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'business_id': businessId,
      'category': category,
      'sub_category': subCategory,
      'name': name,
      'address': address,
      'phone': phone,
      'whatsapp': whatsapp,
      'banner': banner,
      'profile': profile,
      'approval_status': approvalstatus,
      'admin_note': addminnote,
    };
  }
}
