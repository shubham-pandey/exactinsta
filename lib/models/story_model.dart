import 'user_model.dart';

class StoryModel {
  final String id;
  final UserModel user;
  final String imageUrl;
  final bool isViewed;
  final DateTime createdAt;

  StoryModel({
    required this.id,
    required this.user,
    required this.imageUrl,
    required this.isViewed,
    required this.createdAt,
  });

  factory StoryModel.fromJson(Map<String, dynamic> json) {
    return StoryModel(
      id: json['id'] ?? '',
      user: UserModel.fromJson(json['user'] ?? {}),
      imageUrl: json['imageUrl'] ?? '',
      isViewed: json['isViewed'] ?? false,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toString()),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user': user.toJson(),
    'imageUrl': imageUrl,
    'isViewed': isViewed,
    'createdAt': createdAt.toIso8601String(),
  };
}
