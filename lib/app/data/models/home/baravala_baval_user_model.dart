class BaravalaBavalUserModel {
  final String name;
  final String phoneNumber;
  final String? imagePath;
  final String relationshipLabel;

  BaravalaBavalUserModel({
    required this.name,
    required this.phoneNumber,
    this.imagePath,
    required this.relationshipLabel,
  });
}
