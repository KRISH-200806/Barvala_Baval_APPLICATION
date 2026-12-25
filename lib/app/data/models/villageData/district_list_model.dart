class DistrictListModel {
  bool? status;
  String? message;
  List<Districts>? districts;

  DistrictListModel({
    this.status,
    this.message,
    this.districts,
  });

  DistrictListModel.fromJson(Map<String, dynamic> json) {
    status = json['status'] as bool?;
    message = json['message']?.toString();
    final rawData = json['data'];
    if (rawData is List) {
      districts = <Districts>[];
      for (final v in rawData) {
        if (v is Map) {
          districts!.add(Districts.fromJson(Map<String, dynamic>.from(v)));
        }
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (districts != null) {
      data['data'] = districts!.map((v) => v.toJson()).toList();
    }

    return data;
  }
}

class Districts {
  String? id;
  String? districtName;

  Districts({this.id, this.districtName});

  Districts.fromJson(Map<String, dynamic> json) {
    id = (json['id'] ?? json['_id'])?.toString();
    districtName = json['district_name']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['district_name'] = districtName;
    return data;
  }
}

DistrictListModel deserializeDistrictListModel(Map<String, dynamic> json) {
  return DistrictListModel.fromJson(json);
}
