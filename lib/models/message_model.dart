import 'user_model.dart';

class MessageModel {
  final String id;
  final String senderId;
  final String content;
  final String? mediaUrl;
  final DateTime createdAt;
  final bool isRead;
  final UserModel? sender;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.content,
    this.mediaUrl,
    required this.createdAt,
    required this.isRead,
    this.sender,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'content': content,
      'mediaUrl': mediaUrl,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
      'sender': sender?.toJson(),
    };
  }

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] ?? '',
      senderId: json['senderId'] ?? '',
      content: json['content'] ?? '',
      mediaUrl: json['mediaUrl'],
      createdAt: DateTime.parse(
        json['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
      isRead: json['isRead'] ?? false,
      sender:
          json['sender'] != null ? UserModel.fromJson(json['sender']) : null,
    );
  }

  MessageModel copyWith({
    String? id,
    String? senderId,
    String? content,
    String? mediaUrl,
    DateTime? createdAt,
    bool? isRead,
    UserModel? sender,
  }) {
    return MessageModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      content: content ?? this.content,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      sender: sender ?? this.sender,
    );
  }
}

enum MessageType { text, image, video, audio, file, location, sticker }

class ConversationModel {
  final String id;
  final List<String> participants;
  final String? name;
  final String? avatar;
  final MessageModel? lastMessage;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isGroup;
  final List<String> admins;
  final Map<String, dynamic>? groupSettings;

  ConversationModel({
    required this.id,
    required this.participants,
    this.name,
    this.avatar,
    this.lastMessage,
    required this.createdAt,
    required this.updatedAt,
    this.isGroup = false,
    this.admins = const [],
    this.groupSettings,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['id'],
      participants: List<String>.from(json['participants']),
      name: json['name'],
      avatar: json['avatar'],
      lastMessage: json['lastMessage'] != null
          ? MessageModel.fromJson(json['lastMessage'])
          : null,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      isGroup: json['isGroup'] ?? false,
      admins: List<String>.from(json['admins'] ?? []),
      groupSettings: json['groupSettings'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'participants': participants,
      'name': name,
      'avatar': avatar,
      'lastMessage': lastMessage?.toJson(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isGroup': isGroup,
      'admins': admins,
      'groupSettings': groupSettings,
    };
  }
}
