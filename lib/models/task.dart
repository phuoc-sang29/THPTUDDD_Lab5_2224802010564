class TaskInfo {
  final String id;
  final String title;
  final String? description; // Thêm mô tả
  final bool isCompleted;
  final String categoryId;
  final String userId;

  TaskInfo({required this.id, required this.title, this.description, required this.isCompleted, required this.categoryId, required this.userId});

  factory TaskInfo.fromJson(Map<String, dynamic> json) {
    return TaskInfo(
      id: json['id'],
      title: json['title'],
      description: json['description'], // Lấy mô tả từ DB
      isCompleted: json['is_completed'] ?? false,
      categoryId: json['category_id'],
      userId: json['user_id'],
    );
  }
}