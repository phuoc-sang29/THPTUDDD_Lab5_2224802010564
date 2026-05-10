class CategoryInfo {
  final String id;
  final String name;
  final String colorCode;
  final String userId;

  CategoryInfo({
    required this.id,
    required this.name,
    required this.colorCode,
    required this.userId,
  });

  // Chuyển từ JSON (Database) sang Object Dart
  factory CategoryInfo.fromJson(Map<String, dynamic> json) {
    return CategoryInfo(
      id: json['id'],
      name: json['name'],
      colorCode: json['color_code'],
      userId: json['user_id'],
    );
  }
}