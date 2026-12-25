class SubDistrictListModel {
  bool? status;
  String? message;
  List<SubDistrict>? subDistrict;

  SubDistrictListModel({
    this.status,
    this.message,
    this.subDistrict,
  });

  SubDistrictListModel.fromJson(Map<String, dynamic> json) {
    status = json['status'] as bool?;
    message = json['message']?.toString();
    final rawData = json['data'];
    if (rawData is List) {
      subDistrict = <SubDistrict>[];
      for (final v in rawData) {
        if (v is Map) {
          subDistrict!.add(SubDistrict.fromJson(Map<String, dynamic>.from(v)));
        }
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;

    if (subDistrict != null) {
      data['data'] = subDistrict!.map((v) => v.toJson()).toList();
    }

    return data;
  }
}

class SubDistrict {
  String? id;
  String? subDistrictName;

  SubDistrict({this.id, this.subDistrictName});

  SubDistrict.fromJson(Map<String, dynamic> json) {
    id = (json['id'] ?? json['_id'])?.toString();
    subDistrictName = json['sub_district_name']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['sub_district_name'] = subDistrictName;
    return data;
  }
}

SubDistrictListModel deserializeSubDistrictListModel(Map<String, dynamic> json) {
  return SubDistrictListModel.fromJson(json);
}
