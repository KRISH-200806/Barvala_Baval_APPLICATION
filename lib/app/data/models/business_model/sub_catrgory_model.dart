class SubCategoryResponse {
  final bool? status;
  final String? message;
  final List<SubCategory>? data;

  SubCategoryResponse({
    this.status,
    this.message,
    this.data,
  });

  SubCategoryResponse copyWith({
    bool? status,
    String? message,
    List<SubCategory>? data,
  }) {
    return SubCategoryResponse(
      status: status ?? this.status,
      message: message ?? this.message,
      data: data ?? this.data,
    );
  }

  factory SubCategoryResponse.fromJson(Map<String, dynamic> json) {
    return SubCategoryResponse(
      status: json['status'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null
          ? (json['data'] as List)
              .map((e) => SubCategory.fromJson(e))
              .toList()
          : null,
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

class SubCategory {
  final String? id;
  final String? name;

  SubCategory({
    this.id,
    this.name,
  });

  SubCategory copyWith({
    String? id,
    String? name,
  }) {
    return SubCategory(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }

  factory SubCategory.fromJson(Map<String, dynamic> json) {
    return SubCategory(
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
