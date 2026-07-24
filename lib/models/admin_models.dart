import 'package:flutter/foundation.dart';

@immutable
class AnnouncementModel {
  final String id;
  final String title;
  final String body;
  final bool active;
  final DateTime createdAt;

  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.body,
    this.active = true,
    required this.createdAt,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      active: json['active'] as bool? ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'active': active,
        'createdAt': createdAt.toIso8601String(),
      };
}

@immutable
class FeedbackModel {
  final String id;
  final String userId;
  final String userEmail;
  final String message;
  final String type; // 'bug' | 'feature' | 'general'
  final bool resolved;
  final DateTime createdAt;

  const FeedbackModel({
    required this.id,
    required this.userId,
    this.userEmail = '',
    required this.message,
    this.type = 'general',
    this.resolved = false,
    required this.createdAt,
  });

  factory FeedbackModel.fromJson(Map<String, dynamic> json) {
    return FeedbackModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      userEmail: json['userEmail'] as String? ?? '',
      message: json['message'] as String? ?? '',
      type: json['type'] as String? ?? 'general',
      resolved: json['resolved'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'userEmail': userEmail,
        'message': message,
        'type': type,
        'resolved': resolved,
        'createdAt': createdAt.toIso8601String(),
      };
}

@immutable
class RecognitionReportModel {
  final String id;
  final String userId;
  final String imagePath;
  final String detectedName;
  final String correctedName;
  final double confidence;
  final Map<String, double> macros; // calories, protein, carbs, fat
  final bool resolved;
  final DateTime createdAt;

  const RecognitionReportModel({
    required this.id,
    required this.userId,
    this.imagePath = '',
    required this.detectedName,
    this.correctedName = '',
    this.confidence = 0.0,
    required this.macros,
    this.resolved = false,
    required this.createdAt,
  });

  factory RecognitionReportModel.fromJson(Map<String, dynamic> json) {
    final rawMacros = json['macros'] as Map<String, dynamic>? ?? {};
    return RecognitionReportModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      imagePath: json['imagePath'] as String? ?? '',
      detectedName: json['detectedName'] as String? ?? '',
      correctedName: json['correctedName'] as String? ?? '',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      macros: {
        'calories': (rawMacros['calories'] as num?)?.toDouble() ?? 0.0,
        'protein': (rawMacros['protein'] as num?)?.toDouble() ?? 0.0,
        'carbs': (rawMacros['carbs'] as num?)?.toDouble() ?? 0.0,
        'fat': (rawMacros['fat'] as num?)?.toDouble() ?? 0.0,
      },
      resolved: json['resolved'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'imagePath': imagePath,
        'detectedName': detectedName,
        'correctedName': correctedName,
        'confidence': confidence,
        'macros': macros,
        'resolved': resolved,
        'createdAt': createdAt.toIso8601String(),
      };
}
