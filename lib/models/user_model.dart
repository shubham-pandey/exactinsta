class UserModel {
  final String id;
  final String username;
  final String name;
  final String profileImageUrl;
  final bool isVerified;

  UserModel({
    required this.id,
    required this.username,
    required this.name,
    required this.profileImageUrl,
    required this.isVerified,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      name: json['name'] ?? '',
      profileImageUrl: json['profileImageUrl'] ?? '',
      isVerified: json['isVerified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'name': name,
    'profileImageUrl': profileImageUrl,
    'isVerified': isVerified,
  };
}
