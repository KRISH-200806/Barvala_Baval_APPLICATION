class GetAnnouncementsModel {
  final int count;
  final String? next;
  final String? previous;
  final Results results;

  GetAnnouncementsModel({required this.count, this.next, this.previous, required this.results});

  GetAnnouncementsModel copyWith({int? count, String? next, String? previous, Results? results}) {
    return GetAnnouncementsModel(
      count: count ?? this.count,
      next: next ?? this.next,
      previous: previous ?? this.previous,
      results: results ?? this.results,
    );
  }

  factory GetAnnouncementsModel.fromJson(Map<String, dynamic> json) {
    return GetAnnouncementsModel(
      count: json['count'] as int? ?? 0,
      next: json['next'] as String?,
      previous: json['previous'] as String?,
      results: Results.fromJson(json['results'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {'count': count, 'next': next, 'previous': previous, 'results': results.toJson()};
  }
}

class Results {
  final bool status;
  final String message;
  final List<Announcement> announcements;

  Results({required this.status, required this.message, required this.announcements});

  Results copyWith({bool? status, String? message, List<Announcement>? announcements}) {
    return Results(
      status: status ?? this.status,
      message: message ?? this.message,
      announcements: announcements ?? this.announcements,
    );
  }

  factory Results.fromJson(Map<String, dynamic> json) {
    return Results(
      status: json['status'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      announcements: json['announcements'] != null
          ? (json['announcements'] as List).map((e) => Announcement.fromJson(e)).toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {'status': status, 'message': message, 'announcements': announcements.map((e) => e.toJson()).toList()};
  }
}

class Announcement {
  final String id;
  final String image;
  final String title;
  final String date;

  Announcement({required this.id, required this.image, required this.title, required this.date});

  Announcement copyWith({String? id, String? image, String? title, String? date}) {
    return Announcement(
      id: id ?? this.id,
      image: image ?? this.image,
      title: title ?? this.title,
      date: date ?? this.date,
    );
  }

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: (json['id'] ?? json['_id'])?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'image': image, 'title': title, 'date': date};
  }
}
