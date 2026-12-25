class BusinessAdvertisementResponse {
  final int count;
  final String? next;
  final String? previous;
  final BusinessAdvertisementResult? results;

  BusinessAdvertisementResponse({
    required this.count,
    this.next,
    this.previous,
    this.results,
  });

  BusinessAdvertisementResponse copyWith({
    int? count,
    String? next,
    String? previous,
    BusinessAdvertisementResult? results,
  }) {
    return BusinessAdvertisementResponse(
      count: count ?? this.count,
      next: next ?? this.next,
      previous: previous ?? this.previous,
      results: results ?? this.results,
    );
  }

  factory BusinessAdvertisementResponse.fromJson(Map<String, dynamic> json) {
    BusinessAdvertisementResult? parsedResults;
    if (json['results'] != null) {
      if (json['results'] is Map<String, dynamic>) {
        parsedResults = BusinessAdvertisementResult.fromJson(
          json['results'] as Map<String, dynamic>,
        );
      } else if (json['results'] is List) {
        parsedResults = BusinessAdvertisementResult(
          status: true,
          message: json['message']?.toString() ?? '',
          advertisements: (json['results'] as List)
              .whereType<Map<String, dynamic>>()
              .map((e) => Advertisement.fromJson(e))
              .toList(),
        );
      }
    } else if (json['advertisements'] != null || json['data'] != null) {
      parsedResults = BusinessAdvertisementResult.fromJson(json);
    }

    final rawCount = json['count'] ?? json['total'] ?? json['total_count'];
    final int parsedCount = rawCount is num
        ? rawCount.toInt()
        : (rawCount is String ? int.tryParse(rawCount) ?? 0 : 0);

    return BusinessAdvertisementResponse(
      count: parsedCount,
      next: json['next']?.toString(),
      previous: json['previous']?.toString(),
      results: parsedResults,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'count': count,
      'next': next,
      'previous': previous,
      'results': results?.toJson(),
    };
  }
}

class BusinessAdvertisementResult {
  final bool status;
  final String message;
  final List<Advertisement> advertisements;

  BusinessAdvertisementResult({
    required this.status,
    required this.message,
    required this.advertisements,
  });

  BusinessAdvertisementResult copyWith({
    bool? status,
    String? message,
    List<Advertisement>? advertisements,
  }) {
    return BusinessAdvertisementResult(
      status: status ?? this.status,
      message: message ?? this.message,
      advertisements: advertisements ?? this.advertisements,
    );
  }

  factory BusinessAdvertisementResult.fromJson(Map<String, dynamic> json) {
    List<dynamic>? rawList;
    if (json['advertisements'] is List) {
      rawList = json['advertisements'] as List;
    } else if (json['data'] is List) {
      rawList = json['data'] as List;
    } else if (json['results'] is List) {
      rawList = json['results'] as List;
    }

    final parsedAds = rawList != null
        ? rawList
            .whereType<Map<String, dynamic>>()
            .map((e) => Advertisement.fromJson(e))
            .toList()
        : <Advertisement>[];

    final rawStatus = json['status'];
    final bool parsedStatus = rawStatus is bool
        ? rawStatus
        : (rawStatus == 1 || rawStatus == 'true' || parsedAds.isNotEmpty);

    return BusinessAdvertisementResult(
      status: parsedStatus,
      message: json['message']?.toString() ?? '',
      advertisements: parsedAds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'advertisements': advertisements.map((e) => e.toJson()).toList(),
    };
  }
}

class Advertisement {
  final String id;
  final String? userId;
  final String name;
  final String village;
  final String userMobile;
  final String profile;
  final String businessName;
  final String address;
  final String category;
  final String subCategory;
  final String phone;
  final String whatsapp;
  final String banner;

  Advertisement({
    required this.id,
    this.userId,
    required this.name,
    required this.village,
    required this.userMobile,
    required this.profile,
    required this.businessName,
    required this.address,
    required this.category,
    required this.subCategory,
    required this.phone,
    required this.whatsapp,
    required this.banner,
  });

  Advertisement copyWith({
    String? id,
    String? userId,
    String? name,
    String? village,
    String? userMobile,
    String? profile,
    String? businessName,
    String? address,
    String? category,
    String? subCategory,
    String? phone,
    String? whatsapp,
    String? banner,
  }) {
    return Advertisement(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      village: village ?? this.village,
      userMobile: userMobile ?? this.userMobile,
      profile: profile ?? this.profile,
      businessName: businessName ?? this.businessName,
      address: address ?? this.address,
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      banner: banner ?? this.banner,
    );
  }

  factory Advertisement.fromJson(Map<String, dynamic> json) {
    final rawUserId =
        json['user_id'] ??
        json['userId'] ??
        json['member_id'] ??
        json['owner_id'] ??
        json['user'];
    String? parsedUserId;
    if (rawUserId is Map) {
      final uId =
          rawUserId['id'] ??
          rawUserId['_id'] ??
          rawUserId['user_id'] ??
          rawUserId['member_id'];
      final str = uId?.toString().trim() ?? '';
      if (str.isNotEmpty) parsedUserId = str;
    } else if (rawUserId != null) {
      final str = rawUserId.toString().trim();
      if (str.isNotEmpty && str.toLowerCase() != 'null') {
        parsedUserId = str;
      }
    }

    final rawId =
        json['id'] ?? json['_id'] ?? json['business_id'] ?? json['businessId'];
    final String parsedId = rawId?.toString() ?? '';

    return Advertisement(
      id: parsedId,
      userId: parsedUserId,
      name:
          (json['name'] ?? json['owner_name'] ?? json['user_name'] ?? '')
              .toString(),
      village: (json['village'] ?? '').toString(),
      userMobile:
          (json['user_mobile'] ?? json['user_phone'] ?? json['mobile'] ?? '')
              .toString(),
      profile: (json['profile'] ?? json['profile_image'] ?? '').toString(),
      businessName: (json['business_name'] ?? json['name'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      subCategory: (json['sub_category'] ?? '').toString(),
      phone:
          (json['phone'] ?? json['phone_number'] ?? json['mobile'] ?? '')
              .toString(),
      whatsapp: (json['whatsapp'] ?? json['whatsapp_number'] ?? '').toString(),
      banner: (json['banner'] ?? json['banner_image'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'village': village,
      'user_mobile': userMobile,
      'profile': profile,
      'business_name': businessName,
      'address': address,
      'category': category,
      'sub_category': subCategory,
      'phone': phone,
      'whatsapp': whatsapp,
      'banner': banner,
    };
  }
}
