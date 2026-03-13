import 'user_model.dart';

class PostModel {
  final String id;
  final UserModel author;
  final List<String> imageUrls; // For carousel support
  final String? caption;
  final int likesCount;
  final int commentsCount;
  final int sharesCount;
  final DateTime createdAt;
  final bool isLiked;
  final bool isSaved;

  PostModel({
    required this.id,
    required this.author,
    required this.imageUrls,
    this.caption,
    required this.likesCount,
    required this.commentsCount,
    required this.sharesCount,
    required this.createdAt,
    this.isLiked = false,
    this.isSaved = false,
  });

  // Create a copy with modified fields
  PostModel copyWith({
    String? id,
    UserModel? author,
    List<String>? imageUrls,
    String? caption,
    int? likesCount,
    int? commentsCount,
    int? sharesCount,
    DateTime? createdAt,
    bool? isLiked,
    bool? isSaved,
  }) {
    return PostModel(
      id: id ?? this.id,
      author: author ?? this.author,
      imageUrls: imageUrls ?? this.imageUrls,
      caption: caption ?? this.caption,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      sharesCount: sharesCount ?? this.sharesCount,
      createdAt: createdAt ?? this.createdAt,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
    );
  }

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] ?? '',
      author: UserModel.fromJson(json['author'] ?? {}),
      imageUrls: List<String>.from(json['imageUrls'] ?? []),
      caption: json['caption'],
      likesCount: json['likesCount'] ?? 0,
      commentsCount: json['commentsCount'] ?? 0,
      sharesCount: json['sharesCount'] ?? 0,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toString()),
      isLiked: json['isLiked'] ?? false,
      isSaved: json['isSaved'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'author': author.toJson(),
    'imageUrls': imageUrls,
    'caption': caption,
    'likesCount': likesCount,
    'commentsCount': commentsCount,
    'sharesCount': sharesCount,
    'createdAt': createdAt.toIso8601String(),
    'isLiked': isLiked,
    'isSaved': isSaved,
  };
}
