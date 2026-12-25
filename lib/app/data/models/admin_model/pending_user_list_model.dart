class UsersResponseModel {
  final bool status;
  final String message;
  final int pendingCount;
  final List<UserModel> users;

  const UsersResponseModel({
    required this.status,
    required this.message,
    required this.pendingCount,
    required this.users,
  });

  /// From JSON (supports both paginated `{results: {...}}` and flat `{status, users}` payloads)
  factory UsersResponseModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> payload =
        json['results'] is Map<String, dynamic>
            ? json['results'] as Map<String, dynamic>
            : json;
    final rawUsers = payload['users'] ?? json['users'];
    final List<UserModel> parsedUsers = rawUsers is List
        ? rawUsers
            .whereType<Map<String, dynamic>>()
            .map((e) => UserModel.fromJson(e))
            .toList()
        : <UserModel>[];

    final rawCount =
        payload['pending_count'] ?? json['pending_count'] ?? json['count'];
    final int parsedCount = rawCount is num
        ? rawCount.toInt()
        : (rawCount is String
            ? int.tryParse(rawCount) ?? parsedUsers.length
            : parsedUsers.length);

    return UsersResponseModel(
      status: payload['status'] == true ||
          payload['status'] == 'true' ||
          payload['status'] == 1,
      message: payload['message']?.toString() ?? '',
      pendingCount: parsedCount,
      users: parsedUsers,
    );
  }

  /// To JSON
  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'pending_count': pendingCount,
      'users': users.map((e) => e.toJson()).toList(),
    };
  }

  /// CopyWith
  UsersResponseModel copyWith({
    bool? status,
    String? message,
    int? pendingCount,
    List<UserModel>? users,
  }) {
    return UsersResponseModel(
      status: status ?? this.status,
      message: message ?? this.message,
      pendingCount: pendingCount ?? this.pendingCount,
      users: users ?? this.users,
    );
  }
}

class UserModel {
  final String id;
  final String name;
  final String fatherName;
  final String email;
  final String mobileNumber;
  final String village;
  final String taluka;
  final String district;
  final bool isApproved;

  const UserModel({
    required this.id,
    required this.name,
    required this.fatherName,
    required this.email,
    required this.mobileNumber,
    required this.village,
    this.taluka = '',
    this.district = '',
    required this.isApproved,
  });

  /// Formatted Full Name: Name + Father Name
  String get formattedFullName {
    final cleanName = name.trim();
    final cleanFather = fatherName.trim();
    if (cleanFather.isEmpty) return cleanName;
    if (cleanName.toLowerCase().endsWith(cleanFather.toLowerCase())) {
      return cleanName;
    }
    return '$cleanName $cleanFather';
  }

  /// Location subtitle: Village, Taluka, Dist
  String get locationSubtitle {
    final list = <String>[];
    if (village.trim().isNotEmpty) list.add(village.trim());
    if (taluka.trim().isNotEmpty && taluka.trim() != village.trim()) {
      list.add(taluka.trim());
    }
    if (district.trim().isNotEmpty &&
        district.trim() != taluka.trim() &&
        district.trim() != village.trim()) {
      list.add(district.trim());
    }
    return list.isNotEmpty ? list.join(', ') : village.trim();
  }

  /// From JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    String parseFirst(List<String> keys) {
      for (final k in keys) {
        if (json.containsKey(k) && json[k] != null) {
          final s = json[k].toString().trim();
          if (s.isNotEmpty) return s;
        }
      }
      return '';
    }

    return UserModel(
      id: (json['id'] ?? json['_id'])?.toString() ?? '',
      name: parseFirst(['name', 'full_name', 'guj_name']),
      fatherName: parseFirst(['father_name', 'fatherName', 'guj_father_name']),
      email: parseFirst(['email', 'mail']),
      mobileNumber: parseFirst([
        'mobile_number',
        'mobileNumber',
        'phone_number',
        'phone',
        'contact',
      ]),
      village: parseFirst(['village', 'village_name', 'guj_village']),
      taluka: parseFirst([
        'taluka',
        'sub_division',
        'subDivision',
        'sub_district',
        'subDistrict',
        'taluka_name',
        'guj_sub_division',
        'guj_sub_district',
      ]),
      district: parseFirst([
        'district',
        'dist',
        'district_name',
        'guj_district',
      ]),
      isApproved: json['is_approved'] is bool
          ? json['is_approved'] as bool
          : (json['is_approved'] == 1 || json['is_approved'] == 'true'),
    );
  }

  /// To JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'father_name': fatherName,
      'email': email,
      'mobile_number': mobileNumber,
      'village': village,
      'taluka': taluka,
      'district': district,
      'is_approved': isApproved,
    };
  }

  /// CopyWith
  UserModel copyWith({
    String? id,
    String? name,
    String? fatherName,
    String? email,
    String? mobileNumber,
    String? village,
    String? taluka,
    String? district,
    bool? isApproved,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      fatherName: fatherName ?? this.fatherName,
      email: email ?? this.email,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      village: village ?? this.village,
      taluka: taluka ?? this.taluka,
      district: district ?? this.district,
      isApproved: isApproved ?? this.isApproved,
    );
  }
}
