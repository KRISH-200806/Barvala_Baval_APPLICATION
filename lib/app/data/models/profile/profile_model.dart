import 'package:sabhaya_parivar/app/utils/helpers/exporter.dart';

class UserListResponse {
  final int count;
  final String? next;
  final String? previous;
  final UserListResult? results;

  UserListResponse({
    required this.count,
    this.next,
    this.previous,
    this.results,
  });

  UserListResponse copyWith({
    int? count,
    String? next,
    String? previous,
    UserListResult? results,
  }) {
    return UserListResponse(
      count: count ?? this.count,
      next: next ?? this.next,
      previous: previous ?? this.previous,
      results: results ?? this.results,
    );
  }

  factory UserListResponse.fromJson(Map<String, dynamic> json) {
    UserListResult? parsedResults;
    if (json['results'] != null) {
      if (json['results'] is Map<String, dynamic>) {
        parsedResults = UserListResult.fromJson(
          json['results'] as Map<String, dynamic>,
        );
      } else if (json['results'] is List) {
        parsedResults = UserListResult(
          status: true,
          message: json['message']?.toString() ?? '',
          usersData: (json['results'] as List)
              .whereType<Map<String, dynamic>>()
              .map((e) => UserData.fromJson(e))
              .toList(),
        );
      }
    } else if (json['users_data'] != null ||
        json['data'] != null ||
        json['members'] != null) {
      parsedResults = UserListResult.fromJson(json);
    }

    final rawCount = json['count'] ?? json['total'] ?? json['total_count'];
    final int parsedCount = rawCount is num
        ? rawCount.toInt()
        : (rawCount is String ? int.tryParse(rawCount) ?? 0 : 0);

    return UserListResponse(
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

class UserListResult {
  final bool status;
  final String message;
  final List<UserData> usersData;

  UserListResult({
    required this.status,
    required this.message,
    required this.usersData,
  });

  UserListResult copyWith({
    bool? status,
    String? message,
    List<UserData>? usersData,
  }) {
    return UserListResult(
      status: status ?? this.status,
      message: message ?? this.message,
      usersData: usersData ?? this.usersData,
    );
  }

  factory UserListResult.fromJson(Map<String, dynamic> json) {
    List<dynamic>? rawList;
    if (json['users_data'] is List) {
      rawList = json['users_data'] as List;
    } else if (json['data'] is List) {
      rawList = json['data'] as List;
    } else if (json['results'] is List) {
      rawList = json['results'] as List;
    } else if (json['members'] is List) {
      rawList = json['members'] as List;
    }

    final parsedUsers = rawList != null
        ? rawList
            .whereType<Map<String, dynamic>>()
            .map((e) => UserData.fromJson(e))
            .toList()
        : <UserData>[];

    final rawStatus = json['status'];
    final bool parsedStatus = rawStatus is bool
        ? rawStatus
        : (rawStatus == 1 || rawStatus == 'true' || parsedUsers.isNotEmpty);

    return UserListResult(
      status: parsedStatus,
      message: json['message']?.toString() ?? '',
      usersData: parsedUsers,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'users_data': usersData.map((e) => e.toJson()).toList(),
    };
  }
}

class UserData {
  final String id;
  final String profileImage;
  final String name;
  final String village;
  final String subDivision;
  final String district;
  final String bloodGroup;
  final String phoneNumber;
  final String fatherName;
  final String surName;

  UserData({
    required this.id,
    required this.profileImage,
    required this.name,
    required this.village,
    required this.subDivision,
    required this.district,
    this.bloodGroup = '',
    this.phoneNumber = '',
    this.fatherName = '',
    this.surName = '',
  });

  /// 2-letter initials for avatar badge (e.g. 'NS')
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

  UserData copyWith({
    String? id,
    String? profileImage,
    String? name,
    String? village,
    String? subDivision,
    String? district,
    String? bloodGroup,
    String? phoneNumber,
    String? fatherName,
    String? surName,
  }) {
    return UserData(
      id: id ?? this.id,
      profileImage: profileImage ?? this.profileImage,
      name: name ?? this.name,
      village: village ?? this.village,
      subDivision: subDivision ?? this.subDivision,
      district: district ?? this.district,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      fatherName: fatherName ?? this.fatherName,
      surName: surName ?? this.surName,
    );
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    final str = value.toString().trim();
    if (str.toLowerCase() == 'null') return '';
    return str;
  }

  factory UserData.fromJson(Map<String, dynamic> json) {
    bool isGujarati = false;
    try {
      final appLocal = getIt<SharedPreferences>().getAppLocal;
      isGujarati = appLocal == 'gu' || (appLocal?.contains('ગુજરાતી') ?? false);
    } catch (_) {}

    String pickLocalized(String engKey, List<String> gujKeys) {
      if (isGujarati) {
        for (final k in gujKeys) {
          final val = _parseString(json[k]);
          if (val.isNotEmpty) return val;
        }
      }
      final engVal = _parseString(json[engKey]);
      if (engVal.isNotEmpty) return engVal;
      for (final k in gujKeys) {
        final val = _parseString(json[k]);
        if (val.isNotEmpty) return val;
      }
      return '';
    }

    return UserData(
      id: _parseString(json['id'] ?? json['_id']),
      profileImage: _parseString(json['profile_image']),
      name: pickLocalized('name', ['guj_name', 'name_gu', 'gujarati_name']),
      village: pickLocalized('village', ['guj_village', 'village_gu', 'gujarati_village']),
      subDivision: pickLocalized('sub_division', [
        'guj_sub_district',
        'guj_sub_division',
        'sub_district_gu',
        'sub_division_gu',
      ]),
      district: pickLocalized('district', ['guj_district', 'district_gu', 'gujarati_district']),
      bloodGroup: _parseString(json['blood_group']),
      phoneNumber: _parseString(
        json['phone_number'] ??
            json['mobile_number'] ??
            json['mobile_no'] ??
            json['mobile'] ??
            json['phone'] ??
            json['user_mobile'] ??
            json['contact_number'] ??
            json['contact'],
      ),
      fatherName: pickLocalized('father_name', ['guj_father_name', 'father_name_gu']),
      surName: pickLocalized('surname', ['guj_surname', 'surname_gu', 'sur_name']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'profile_image': profileImage,
      'name': name,
      'village': village,
      'sub_division': subDivision,
      'district': district,
      'blood_group': bloodGroup,
      'phone_number': phoneNumber,
      'father_name': fatherName,
      'surname': surName,
    };
  }
}
