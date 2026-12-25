class SabhayaParivarUserModel {
  final String name;
  final String phoneNumber;
  final String? imagePath;
  final String relationshipLabel;

  SabhayaParivarUserModel({
    required this.name,
    required this.phoneNumber,
    this.imagePath,
    required this.relationshipLabel,
  });
}

typedef KathiriyaParivarUserModel = SabhayaParivarUserModel;
