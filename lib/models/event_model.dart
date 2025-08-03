import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String id;
  final String title;
  final String description;
  final String createdBy;
  final DateTime createdAt;
  final DateTime startDate;
  final DateTime endDate;
  final String location;
  final String? coverImage;
  final List<String> attendees;
  final List<String> invited;
  final bool isPublic;
  final String? groupId;
  final Map<String, dynamic>? details;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.createdBy,
    required this.createdAt,
    required this.startDate,
    required this.endDate,
    required this.location,
    this.coverImage,
    required this.attendees,
    required this.invited,
    required this.isPublic,
    this.groupId,
    this.details,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      createdBy: json['createdBy'] ?? '',
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      startDate: json['startDate'] != null
          ? (json['startDate'] as Timestamp).toDate()
          : DateTime.now(),
      endDate: json['endDate'] != null
          ? (json['endDate'] as Timestamp).toDate()
          : DateTime.now(),
      location: json['location'] ?? '',
      coverImage: json['coverImage'],
      attendees: List<String>.from(json['attendees'] ?? []),
      invited: List<String>.from(json['invited'] ?? []),
      isPublic: json['isPublic'] ?? false,
      groupId: json['groupId'],
      details: json['details'] != null
          ? Map<String, dynamic>.from(json['details'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'createdBy': createdBy,
      'createdAt': createdAt,
      'startDate': startDate,
      'endDate': endDate,
      'location': location,
      'coverImage': coverImage,
      'attendees': attendees,
      'invited': invited,
      'isPublic': isPublic,
      'groupId': groupId,
      'details': details,
    };
  }

  EventModel copyWith({
    String? id,
    String? title,
    String? description,
    String? createdBy,
    DateTime? createdAt,
    DateTime? startDate,
    DateTime? endDate,
    String? location,
    String? coverImage,
    List<String>? attendees,
    List<String>? invited,
    bool? isPublic,
    String? groupId,
    Map<String, dynamic>? details,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      location: location ?? this.location,
      coverImage: coverImage ?? this.coverImage,
      attendees: attendees ?? this.attendees,
      invited: invited ?? this.invited,
      isPublic: isPublic ?? this.isPublic,
      groupId: groupId ?? this.groupId,
      details: details ?? this.details,
    );
  }
}
