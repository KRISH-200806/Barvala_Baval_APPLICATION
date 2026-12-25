class MainCategoryResponse {
  final bool? status;
  final String? message;
  final List<MainCategory>? data;

  MainCategoryResponse({
    this.status,
    this.message,
    this.data,
  });

  MainCategoryResponse copyWith({
    bool? status,
    String? message,
    List<MainCategory>? data,
  }) {
    return MainCategoryResponse(
      status: status ?? this.status,
      message: message ?? this.message,
      data: data ?? this.data,
    );
  }

  factory MainCategoryResponse.fromJson(Map<String, dynamic> json) {
    return MainCategoryResponse(
      status: json['status'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null ? (json['data'] as List).map((e) => MainCategory.fromJson(e)).toList() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'data': data?.map((e) => e.toJson()).toList(),
    };
  }
}

class MainCategory {
  final String? id;
  final String? name;

  MainCategory({
    this.id,
    this.name,
  });

  MainCategory copyWith({
    String? id,
    String? name,
  }) {
    return MainCategory(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }

  factory MainCategory.fromJson(Map<String, dynamic> json) {
    return MainCategory(
      id: (json['id'] ?? json['_id'])?.toString(),
      name: json['name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}
