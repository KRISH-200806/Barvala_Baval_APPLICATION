class RegisterVillageModel {
  final bool? status;
  final String? message;
  final int? totalUniqueLocations;
  final List<RegisterVillageData>? data;

  RegisterVillageModel({
    this.status,
    this.message,
    this.totalUniqueLocations,
    this.data,
  });

  RegisterVillageModel copyWith({
    bool? status,
    String? message,
    int? totalUniqueLocations,
    List<RegisterVillageData>? data,
  }) {
    return RegisterVillageModel(
      status: status ?? this.status,
      message: message ?? this.message,
      totalUniqueLocations:
          totalUniqueLocations ?? this.totalUniqueLocations,
      data: data ?? this.data,
    );
  }

  factory RegisterVillageModel.fromJson(Map<String, dynamic> json) {
    return RegisterVillageModel(
      status: json['status'] as bool?,
      message: json['message'] as String?,
      totalUniqueLocations: json['total_unique_locations'] as int?,
      data: json['data'] != null
          ? (json['data'] as List)
              .map((e) => RegisterVillageData.fromJson(e))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'total_unique_locations': totalUniqueLocations,
      'data': data?.map((e) => e.toJson()).toList(),
    };
  }
}

class RegisterVillageData {
  final String? areaId;
  final String? areaName;
  final String? subDistrictId;
  final String? subDistrictName;
  final String? districtId;
  final String? districtName;

  RegisterVillageData({
    this.areaId,
    this.areaName,
    this.subDistrictId,
    this.subDistrictName,
    this.districtId,
    this.districtName,
  });

  RegisterVillageData copyWith({
    String? areaId,
    String? areaName,
    String? subDistrictId,
    String? subDistrictName,
    String? districtId,
    String? districtName,
  }) {
    return RegisterVillageData(
      areaId: areaId ?? this.areaId,
      areaName: areaName ?? this.areaName,
      subDistrictId: subDistrictId ?? this.subDistrictId,
      subDistrictName: subDistrictName ?? this.subDistrictName,
      districtId: districtId ?? this.districtId,
      districtName: districtName ?? this.districtName,
    );
  }

  factory RegisterVillageData.fromJson(Map<String, dynamic> json) {
    return RegisterVillageData(
      areaId: (json['area_id'] ?? json['id'])?.toString(),
      areaName:
          (json['area_name'] ?? json['village_name'] ?? json['name'])
              ?.toString(),
      subDistrictId:
          (json['sub_district_id'] ?? json['sub_district'])?.toString(),
      subDistrictName: json['sub_district_name']?.toString(),
      districtId: (json['district_id'] ?? json['district'])?.toString(),
      districtName: json['district_name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'area_id': areaId,
      'area_name': areaName,
      'sub_district_id': subDistrictId,
      'sub_district_name': subDistrictName,
      'district_id': districtId,
      'district_name': districtName,
    };
  }
}
