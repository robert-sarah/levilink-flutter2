import 'user_model.dart';

class PostModel {
  final String id;
  final UserModel author;
  final String content;
  final List<String> media;
  final List<String> likes;
  final List<CommentModel> comments;
  final List<String> shares;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isPublic;
  final String? location;

  PostModel({
    required this.id,
    required this.author,
    required this.content,
    required this.media,
    required this.likes,
    required this.comments,
    required this.shares,
    required this.createdAt,
    required this.updatedAt,
    this.isPublic = true,
    this.location,
  });

  bool get isLiked => likes.isNotEmpty;

  PostModel copyWith({
    String? id,
    UserModel? author,
    String? content,
    List<String>? media,
    List<String>? likes,
    List<CommentModel>? comments,
    List<String>? shares,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isPublic,
    String? location,
  }) {
    return PostModel(
      id: id ?? this.id,
      author: author ?? this.author,
      content: content ?? this.content,
      media: media ?? this.media,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      shares: shares ?? this.shares,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPublic: isPublic ?? this.isPublic,
      location: location ?? this.location,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'author': author.toJson(),
      'content': content,
      'media': media,
      'likes': likes,
      'comments': comments.map((comment) => comment.toJson()).toList(),
      'shares': shares,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isPublic': isPublic,
      'location': location,
    };
  }

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] ?? '',
      author: UserModel.fromJson(json['author'] ?? {}),
      content: json['content'] ?? '',
      media: List<String>.from(json['media'] ?? []),
      likes: List<String>.from(json['likes'] ?? []),
      comments: (json['comments'] as List<dynamic>?)
              ?.map((comment) => CommentModel.fromJson(comment))
              .toList() ??
          [],
      shares: List<String>.from(json['shares'] ?? []),
      createdAt: DateTime.parse(
        json['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json['updatedAt'] ?? DateTime.now().toIso8601String(),
      ),
      isPublic: json['isPublic'] ?? true,
      location: json['location'],
    );
  }
}

class CommentModel {
  final String id;
  final UserModel author;
  final String content;
  final DateTime createdAt;
  final List<String> likes;

  CommentModel({
    required this.id,
    required this.author,
    required this.content,
    required this.createdAt,
    required this.likes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'author': author.toJson(),
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'likes': likes,
    };
  }

  CommentModel copyWith({
    String? id,
    UserModel? author,
    String? content,
    DateTime? createdAt,
    List<String>? likes,
  }) {
    return CommentModel(
      id: id ?? this.id,
      author: author ?? this.author,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      likes: likes ?? this.likes,
    );
  }

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id'] ?? '',
      author: UserModel.fromJson(json['author'] ?? {}),
      content: json['content'] ?? '',
      createdAt: DateTime.parse(
        json['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
      likes: List<String>.from(json['likes'] ?? []),
    );
  }
}
