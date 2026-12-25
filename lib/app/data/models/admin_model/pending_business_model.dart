import 'package:sabhaya_parivar/app/data/models/businessModel/all_business_get_model.dart';

class PendingBusinessListResponse {
  final bool status;
  final List<PendingBusinessModel> pendingBusinesses;

  const PendingBusinessListResponse({
    required this.status,
    required this.pendingBusinesses,
  });

  factory PendingBusinessListResponse.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> payload =
        json['results'] is Map<String, dynamic>
            ? json['results'] as Map<String, dynamic>
            : json;
    final rawList = payload['pending_businesses'] ?? json['pending_businesses'];
    return PendingBusinessListResponse(
      status: payload['status'] == true ||
          payload['status'] == 'true' ||
          payload['status'] == 1,
      pendingBusinesses: rawList is List
          ? rawList
              .whereType<Map<String, dynamic>>()
              .map((e) => PendingBusinessModel.fromJson(e))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'pending_businesses': pendingBusinesses.map((e) => e.toJson()).toList(),
    };
  }

  int get pendingCount => pendingBusinesses.length;
}

class PendingBusinessModel {
  final String businessId;
  final String businessName;
  final String businessAddress;
  final String phoneNumber;
  final String whatsappNumber;
  final String category;
  final String subCategory;
  final String banner;
  final String approvalStatus;
  final String adminNote;
  final String profile;
  final String name;
  final String fathername;
  final String village;
  final String subdistrict;
  final String district;

  const PendingBusinessModel({
    required this.businessId,
    required this.businessName,
    required this.businessAddress,
    required this.phoneNumber,
    required this.whatsappNumber,
    required this.category,
    required this.subCategory,
    required this.banner,
    required this.approvalStatus,
    required this.adminNote,
    required this.profile,
    required this.name,
    required this.fathername,
    required this.village,
    required this.subdistrict,
    required this.district,
  });

  factory PendingBusinessModel.fromJson(Map<String, dynamic> json) {
    return PendingBusinessModel(
      businessId:
          (json['business_id'] ?? json['id'] ?? json['_id'])?.toString() ?? '',
      businessName: json['business_name']?.toString() ?? '',
      businessAddress: json['business_address']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString() ?? '',
      whatsappNumber: json['whatsapp_number']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      subCategory: json['sub_category']?.toString() ?? '',
      banner: json['banner']?.toString() ?? '',
      approvalStatus: json['approval_status']?.toString() ?? '0',
      adminNote: json['admin_note']?.toString() ?? '',
      profile: json['profile']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      fathername: json['father_name']?.toString() ?? '',
      village: json['village']?.toString() ?? '',
      subdistrict: json['sub_district']?.toString() ?? '',
      district: json['district']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'business_id': businessId,
      'business_name': businessName,
      'business_address': businessAddress,
      'phone_number': phoneNumber,
      'whatsapp_number': whatsappNumber,
      'category': category,
      'sub_category': subCategory,
      'banner': banner,
      'approval_status': approvalStatus,
      'admin_note': adminNote,
      'profile': profile,
      'name': name,
      'father_name': fathername,
      'village': village,
      'sub_district': subdistrict,
      'district': district,
    };
  }

  PendingBusinessModel copyWith({
    String? businessId,
    String? businessName,
    String? businessAddress,
    String? phoneNumber,
    String? whatsappNumber,
    String? category,
    String? subCategory,
    String? banner,
    String? approvalStatus,
    String? adminNote,
    String? profile,
    String? name,
    String? fathername,
    String? village,
    String? subdistrict,
    String? district,
  }) {
    return PendingBusinessModel(
      businessId: businessId ?? this.businessId,
      businessName: businessName ?? this.businessName,
      businessAddress: businessAddress ?? this.businessAddress,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      banner: banner ?? this.banner,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      adminNote: adminNote ?? this.adminNote,
      profile: profile ?? this.profile,
      name: name ?? this.name,
      fathername: fathername ?? this.fathername,
      village: village ?? this.village,
      subdistrict: subdistrict ?? this.subdistrict,
      district: district ?? this.district,
    );
  }

  /// Convert to Advertisement model for BusinessDetailsScreen
  Advertisement toAdvertisement() {
    return Advertisement(
      id: businessId,
      name: '$name $fathername',
      village: village,
      userMobile: phoneNumber,
      profile: profile,
      businessName: businessName,
      address: businessAddress,
      category: category,
      subCategory: subCategory,
      phone: phoneNumber,
      whatsapp: whatsappNumber,
      banner: banner,
    );
  }
}

class BusinessApprovalResponse {
  final bool status;
  final String message;

  const BusinessApprovalResponse({required this.status, required this.message});

  factory BusinessApprovalResponse.fromJson(Map<String, dynamic> json) {
    final statusVal = json['status'];
    final bool status = statusVal == true ||
        statusVal == 'true' ||
        statusVal == 1 ||
        statusVal == '1';
    return BusinessApprovalResponse(
      status: status,
      message: json['message'] as String? ?? (json['detail'] as String? ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {'status': status, 'message': message};
  }
}
