class UserModel {
  final String id;
  final String username;
  final String email;
  final String? bio;
  final String? profilePic;
  final int postCount;
  final int followerCount;
  final int followingCount;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.bio,
    this.profilePic,
    this.postCount = 0,
    required this.followerCount,
    required this.followingCount,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      username: json['username'],
      email: json['email'],
      bio: json['bio'],
      profilePic: json['profilePic'],
      postCount: json['postCount'] ?? 0,
      followerCount: json['followerCount'] ?? 0,
      followingCount: json['followingCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'bio': bio,
      'profilePic': profilePic,
    };
  }
}