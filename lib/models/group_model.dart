import 'package:cloud_firestore/cloud_firestore.dart';

class GroupModel {
  final String id;
  final String name;
  final String description;
  final String? coverImage;
  final String createdBy;
  final DateTime createdAt;
  final List<String> members;
  final List<String> admins;
  final bool isPrivate;
  final int memberCount;
  final String? category;
  final Map<String, dynamic>? settings;

  GroupModel({
    required this.id,
    required this.name,
    required this.description,
    this.coverImage,
    required this.createdBy,
    required this.createdAt,
    required this.members,
    required this.admins,
    required this.isPrivate,
    required this.memberCount,
    this.category,
    this.settings,
  });

  factory GroupModel.fromJson(Map<String, dynamic> json) {
    return GroupModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      coverImage: json['coverImage'],
      createdBy: json['createdBy'] ?? '',
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      members: List<String>.from(json['members'] ?? []),
      admins: List<String>.from(json['admins'] ?? []),
      isPrivate: json['isPrivate'] ?? false,
      memberCount: json['memberCount'] ?? 0,
      category: json['category'],
      settings: json['settings'] != null
          ? Map<String, dynamic>.from(json['settings'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'coverImage': coverImage,
      'createdBy': createdBy,
      'createdAt': createdAt,
      'members': members,
      'admins': admins,
      'isPrivate': isPrivate,
      'memberCount': memberCount,
      'category': category,
      'settings': settings,
    };
  }

  GroupModel copyWith({
    String? id,
    String? name,
    String? description,
    String? coverImage,
    String? createdBy,
    DateTime? createdAt,
    List<String>? members,
    List<String>? admins,
    bool? isPrivate,
    int? memberCount,
    String? category,
    Map<String, dynamic>? settings,
  }) {
    return GroupModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      coverImage: coverImage ?? this.coverImage,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      members: members ?? this.members,
      admins: admins ?? this.admins,
      isPrivate: isPrivate ?? this.isPrivate,
      memberCount: memberCount ?? this.memberCount,
      category: category ?? this.category,
      settings: settings ?? this.settings,
    );
  }
}
