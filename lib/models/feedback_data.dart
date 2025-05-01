import 'package:crypto_alert/services/feedback_service.dart';
import 'package:flutter/foundation.dart';

class FeedbackData {
  final String userId;
  final String message;
  final FeedbackCategory category;
  final String? email;
  final Map<String, dynamic>? additionalData;
  final DateTime timestamp;
  final bool isSynced;

  FeedbackData({
    required this.userId,
    required this.message,
    required this.category,
    this.email,
    this.additionalData,
    DateTime? timestamp,
    this.isSynced = false,
  }) : timestamp = timestamp ?? DateTime.now();

  // Convertir de Map a objeto FeedbackData
  factory FeedbackData.fromJson(Map<String, dynamic> json) {
    return FeedbackData(
      userId: json['userId'] as String,
      message: json['message'] as String,
      category: _categoryFromString(json['category'] as String),
      email: json['email'] as String?,
      additionalData: json['additionalData'] as Map<String, dynamic>?,
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
      isSynced: json['isSynced'] as bool? ?? false,
    );
  }

  // Convertir objeto a Map
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'message': message,
      'category': category.toString().split('.').last,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'isSynced': isSynced,
      if (email != null) 'email': email,
      if (additionalData != null) 'additionalData': additionalData,
    };
  }

  // Crear una copia del objeto con cambios
  FeedbackData copyWith({
    String? userId,
    String? message,
    FeedbackCategory? category,
    String? email,
    Map<String, dynamic>? additionalData,
    DateTime? timestamp,
    bool? isSynced,
  }) {
    return FeedbackData(
      userId: userId ?? this.userId,
      message: message ?? this.message,
      category: category ?? this.category,
      email: email ?? this.email,
      additionalData: additionalData ?? this.additionalData,
      timestamp: timestamp ?? this.timestamp,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  // Método auxiliar para convertir string a enum
  static FeedbackCategory _categoryFromString(String categoryStr) {
    return FeedbackCategory.values.firstWhere(
      (e) => e.toString().split('.').last == categoryStr,
      orElse: () => FeedbackCategory.generalFeedback,
    );
  }
}
