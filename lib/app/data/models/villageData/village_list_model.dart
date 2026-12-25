class VillageListModel {
  bool? status;
  String? message;
  List<Village>? village;

  VillageListModel({
    this.status,
    this.message,
    this.village,
  });

  VillageListModel.fromJson(Map<String, dynamic> json) {
    status = json['status'] as bool?;
    message = json['message']?.toString();
    final rawData = json['data'];
    if (rawData is List) {
      village = <Village>[];
      for (final v in rawData) {
        if (v is Map) {
          village!.add(Village.fromJson(Map<String, dynamic>.from(v)));
        }
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;

    if (village != null) {
      data['data'] = village!.map((v) => v.toJson()).toList();
    }

    return data;
  }
}

class Village {
  String? id;
  String? villageName;

  Village({this.id, this.villageName});

  Village.fromJson(Map<String, dynamic> json) {
    id = (json['id'] ?? json['_id'])?.toString();
    villageName = json['village_name']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['village_name'] = villageName;
    return data;
  }
}

VillageListModel deserializeVillageListModel(Map<String, dynamic> json) {
  return VillageListModel.fromJson(json);
}
