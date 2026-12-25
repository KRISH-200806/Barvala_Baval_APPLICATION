class BusinessViewModel {
  int? count;
  String? next;
  String? previous;
  Results? results;

  BusinessViewModel({this.count, this.next, this.previous, this.results});

  BusinessViewModel.fromJson(Map<String, dynamic> json) {
    count = json['count'];
    next = json['next'];
    previous = json['previous'];
    results =
        json['results'] != null ? Results.fromJson(json['results']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['count'] = count;
    data['next'] = next;
    data['previous'] = previous;
    if (results != null) {
      data['results'] = results!.toJson();
    }
    return data;
  }
}

class Results {
  bool status = false;
  String? message;
  List<Advertisements>? advertisements;

  Results({required this.status, this.message, this.advertisements});

  Results.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['advertisements'] != null) {
      advertisements = <Advertisements>[];
      json['advertisements'].forEach((v) {
        advertisements!.add(Advertisements.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (advertisements != null) {
      data['advertisements'] = advertisements!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Advertisements {
  String? id;
  String? memberImage;
  String? bannerImage;
  String? name;
  String? village;
  String? phoneNumber;
  String? whatsappNumber;

  Advertisements(
      {this.id,
      this.memberImage,
      this.bannerImage,
      this.name,
      this.village,
      this.phoneNumber,
      this.whatsappNumber});

  Advertisements.fromJson(Map<String, dynamic> json) {
    id = (json['id'] ?? json['_id'])?.toString();
    memberImage = json['member_image'];
    bannerImage = json['banner_image'];
    name = json['name'];
    village = json['village'];
    phoneNumber = json['phone_number'];
    whatsappNumber = json['whatsapp_number'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['member_image'] = memberImage;
    data['banner_image'] = bannerImage;
    data['name'] = name;
    data['village'] = village;
    data['phone_number'] = phoneNumber;
    data['whatsapp_number'] = whatsappNumber;
    return data;
  }
}
