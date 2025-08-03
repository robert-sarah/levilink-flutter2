class UserModel {
  final String id;
  final String fullName;
  final String username;
  final String email;
  final String? profilePicture;
  final String? bio;
  final List<String> friends;
  final List<String> posts;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isOnline;
  final String? phoneNumber;
  final String? location;
  final String? website;
  final Map<String, dynamic>? settings;

  UserModel({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
    this.profilePicture,
    this.bio,
    this.friends = const [],
    this.posts = const [],
    required this.createdAt,
    required this.updatedAt,
    this.isOnline = false,
    this.phoneNumber,
    this.location,
    this.website,
    this.settings,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'username': username,
      'email': email,
      'profilePicture': profilePicture,
      'bio': bio,
      'friends': friends,
      'posts': posts,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isOnline': isOnline,
      'phoneNumber': phoneNumber,
      'location': location,
      'website': website,
      'settings': settings,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      fullName: json['fullName'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      profilePicture: json['profilePicture'],
      bio: json['bio'],
      friends: List<String>.from(json['friends'] ?? []),
      posts: List<String>.from(json['posts'] ?? []),
      createdAt: DateTime.parse(
        json['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json['updatedAt'] ?? DateTime.now().toIso8601String(),
      ),
      isOnline: json['isOnline'] ?? false,
      phoneNumber: json['phoneNumber'],
      location: json['location'],
      website: json['website'],
      settings: json['settings'],
    );
  }

  UserModel copyWith({
    String? id,
    String? fullName,
    String? username,
    String? email,
    String? profilePicture,
    String? bio,
    List<String>? friends,
    List<String>? posts,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isOnline,
    String? phoneNumber,
    String? location,
    String? website,
    Map<String, dynamic>? settings,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      email: email ?? this.email,
      profilePicture: profilePicture ?? this.profilePicture,
      bio: bio ?? this.bio,
      friends: friends ?? this.friends,
      posts: posts ?? this.posts,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isOnline: isOnline ?? this.isOnline,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      location: location ?? this.location,
      website: website ?? this.website,
      settings: settings ?? this.settings,
    );
  }
}
