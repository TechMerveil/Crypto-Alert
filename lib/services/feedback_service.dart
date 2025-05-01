import 'dart:async';
import 'dart:convert';
import 'package:crypto_alert/constants/analytics_events.dart';
import 'package:crypto_alert/models/feedback_data.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/analytics_service.dart';

enum FeedbackCategory {
  generalFeedback,
  bugReport,
  featureRequest,
  performanceIssue,
  other,
}

class FeedbackService {
  final AnalyticsService _analyticsService;
  DatabaseReference? _feedbackRef;
  bool _isInitialized = false;
  Timer? _syncTimer;
  static const String _storedFeedbacksKey = 'stored_feedbacks';

  FeedbackService({AnalyticsService? analyticsService})
    : _analyticsService = analyticsService ?? AnalyticsService();

  Future<void> init() async {
    if (_isInitialized) return;

    try {
      // Verificar si Firebase está disponible
      if (Firebase.apps.isEmpty) {
        debugPrint(
          'Firebase no está inicializado, FeedbackService utilizará almacenamiento local',
        );
        _isInitialized = true;
        _startSyncTimer();
        return;
      }

      // Inicializar referencia a la base de datos
      final database = FirebaseDatabase.instance;
      _feedbackRef = database.ref().child('feedback');

      // Verificar que podemos acceder a la referencia
      if (_feedbackRef != null) {
        await _feedbackRef!.keepSynced(true);
        _isInitialized = true;
        debugPrint('Feedback service initialized successfully');
        _startSyncTimer();
      }
    } catch (e) {
      debugPrint('Error initializing FeedbackService: $e');
      _isInitialized =
          true; // Aún consideramos inicializado para poder usar almacenamiento local
      _startSyncTimer();
    }
  }

  void _startSyncTimer() {
    // Cancelar temporizador existente si hay uno
    _syncTimer?.cancel();

    // Configurar temporizador para sincronizar cada 15 minutos
    _syncTimer = Timer.periodic(const Duration(minutes: 15), (_) {
      syncStoredFeedbacks();
    });
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
  }

  Future<bool> submitFeedback({
    required String userId,
    required String message,
    required FeedbackCategory category,
    String? email,
    Map<String, dynamic>? additionalData,
  }) async {
    if (!_isInitialized) {
      // Intentar inicializar si no se ha hecho todavía
      try {
        await init();
      } catch (e) {
        debugPrint('Could not initialize feedback service: $e');
      }
    }

    // Crear objeto FeedbackData
    final feedback = FeedbackData(
      userId: userId,
      message: message,
      category: category,
      email: email,
      additionalData: additionalData,
    );

    try {
      // Intentar enviar al backend
      final success = await _submitToBackend(feedback);
      if (success) return true;

      // Si falla, guardar localmente para envío posterior
      final feedbacks = await _getStoredFeedbacks();
      feedbacks.add(feedback);
      await _storeFeedbacks(feedbacks);

      // Registrar evento analítico
      await _analyticsService.logEvent(
        name: AnalyticsEvents.feedbackSubmitted,
        parameters: {
          'category': category.toString().split('.').last,
          'stored_locally': true,
        },
      );

      return true;
    } catch (e) {
      debugPrint('Error submitting feedback: $e');

      // En caso de error, guardar localmente
      try {
        final feedbacks = await _getStoredFeedbacks();
        feedbacks.add(feedback);
        await _storeFeedbacks(feedbacks);
        return true;
      } catch (storageError) {
        debugPrint('Error storing feedback locally: $storageError');
        return false;
      }
    }
  }

  Future<bool> _submitToBackend(FeedbackData feedback) async {
    try {
      if (_feedbackRef == null) {
        return false;
      }

      final feedbackData = {
        'userId': feedback.userId,
        'message': feedback.message,
        'category': feedback.category.toString().split('.').last,
        'timestamp': ServerValue.timestamp,
        'deviceInfo': {'platform': defaultTargetPlatform.toString()},
      };

      if (feedback.email != null && feedback.email!.isNotEmpty) {
        feedbackData['email'] = feedback.email as Object;
      }

      if (feedback.additionalData != null) {
        feedbackData.addAll({
          'additionalData': feedback.additionalData as Object,
        });
      }

      // Guardar en Firebase
      await _feedbackRef!.push().set(feedbackData);

      // Registrar evento analítico
      await _analyticsService.logEvent(
        name: AnalyticsEvents.feedbackSubmitted,
        parameters: {'category': feedback.category.toString().split('.').last},
      );

      return true;
    } catch (e) {
      debugPrint('Error submitting feedback to backend: $e');
      return false;
    }
  }

  Future<bool> submitAnonymousFeedback({
    required String message,
    required FeedbackCategory category,
    Map<String, dynamic>? additionalData,
  }) async {
    // Versión simplificada para usuarios no autenticados
    return submitFeedback(
      userId: 'anonymous',
      message: message,
      category: category,
      additionalData: additionalData,
    );
  }

  // Obtener feedbacks almacenados localmente
  Future<List<FeedbackData>> _getStoredFeedbacks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storedFeedbacks = prefs.getStringList(_storedFeedbacksKey) ?? [];

      return storedFeedbacks
          .map((jsonStr) => FeedbackData.fromJson(json.decode(jsonStr)))
          .toList();
    } catch (e) {
      debugPrint('Error loading stored feedbacks: $e');
      return [];
    }
  }

  // Guardar feedbacks localmente
  Future<void> _storeFeedbacks(List<FeedbackData> feedbacks) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = feedbacks.map((f) => json.encode(f.toJson())).toList();
      await prefs.setStringList(_storedFeedbacksKey, jsonList);
    } catch (e) {
      debugPrint('Error storing feedbacks: $e');
    }
  }

  // Sincronizar feedbacks almacenados localmente
  Future<void> syncStoredFeedbacks() async {
    try {
      final feedbacks = await _getStoredFeedbacks();
      if (feedbacks.isEmpty) return;

      debugPrint(
        'Intentando sincronizar ${feedbacks.length} feedbacks guardados localmente',
      );

      final successfulSyncs = <FeedbackData>[];
      final failedSyncs = <FeedbackData>[];

      for (final feedback in feedbacks) {
        if (await _submitToBackend(feedback)) {
          successfulSyncs.add(feedback);
        } else {
          failedSyncs.add(feedback);
        }
      }

      if (successfulSyncs.isNotEmpty) {
        debugPrint(
          '${successfulSyncs.length} feedbacks sincronizados exitosamente',
        );
      }

      // Guardar solo los que fallaron para intentar más tarde
      await _storeFeedbacks(failedSyncs);
    } catch (e) {
      debugPrint('Error sincronizando feedbacks: $e');
    }
  }

  // Forzar una sincronización inmediata (útil para pruebas o para añadir a botón en UI)
  Future<bool> forceSyncStoredFeedbacks() async {
    try {
      await syncStoredFeedbacks();
      return true;
    } catch (e) {
      return false;
    }
  }

  List<FeedbackCategory> getAvailableCategories() {
    return FeedbackCategory.values;
  }

  String getCategoryDisplayName(FeedbackCategory category) {
    switch (category) {
      case FeedbackCategory.generalFeedback:
        return 'Commentaires généraux';
      case FeedbackCategory.bugReport:
        return 'Signaler un bug';
      case FeedbackCategory.featureRequest:
        return 'Demande de fonctionnalité';
      case FeedbackCategory.performanceIssue:
        return 'Problème de performance';
      case FeedbackCategory.other:
        return 'Autre';
    }
  }
}
