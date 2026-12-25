AuthModel deserializeAuthModel(Map<String, dynamic> json) =>
    AuthModel.fromJson(json);

Map<String, dynamic> serializeAuthModel(AuthModel model) => model.toJson();

String _parseId(Object? value) => value?.toString() ?? '';

bool _parseBoolSafe(Object? value) => value == true;

String _parseStringSafe(Object? value) => value?.toString() ?? '';

Data _parseDataSafe(Object? value) => value is Map
    ? Data.fromJson(Map<String, dynamic>.from(value))
    : Data(id: '');

class AuthModel {
  final bool status;
  final String message;
  final String token;
  final bool isAdmin;
  final String userId;

  AuthModel({
    required this.status,
    required this.message,
    required this.token,
    required this.isAdmin,
    required this.userId,
  });

  factory AuthModel.fromJson(Map<String, dynamic> json) => AuthModel(
    status: _parseBoolSafe(json['status']),
    message: _parseStringSafe(json['message']),
    token: _parseStringSafe(json['token']),
    isAdmin: _parseBoolSafe(json['is_admin']),
    userId: _parseId(json['user_id'] ?? json['id'] ?? json['_id']),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'status': status,
    'message': message,
    'token': token,
    'is_admin': isAdmin,
    'user_id': userId,
  };
}

AuthData deserializeAuthData(Map<String, dynamic> json) =>
    AuthData.fromJson(json);

Map<String, dynamic> serializeAuthData(AuthData model) => model.toJson();

class AuthData {
  final bool status;
  final String message;
  final Data data;

  AuthData({
    required this.status,
    required this.message,
    required this.data,
  });

  factory AuthData.fromJson(Map<String, dynamic> json) => AuthData(
    status: _parseBoolSafe(json['status']),
    message: _parseStringSafe(json['message']),
    data: _parseDataSafe(json['data']),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'status': status,
    'message': message,
    'data': data.toJson(),
  };
}

class Data {
  final String id;

  Data({
    required this.id,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    id: _parseId(json['id'] ?? json['_id']),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
  };
}
