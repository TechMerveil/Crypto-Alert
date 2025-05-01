import 'package:flutter/foundation.dart';
import '../services/feedback_service.dart';
import '../services/analytics_service.dart';

class FeedbackProvider with ChangeNotifier {
  final FeedbackService _feedbackService;
  final AnalyticsService _analyticsService;

  bool _isLoading = false;
  String _errorMessage = '';

  FeedbackProvider({
    FeedbackService? feedbackService,
    AnalyticsService? analyticsService,
  }) : _feedbackService = feedbackService ?? FeedbackService(),
       _analyticsService = analyticsService ?? AnalyticsService() {
    _initService();
  }

  // Getters
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  List<FeedbackCategory> get availableCategories =>
      _feedbackService.getAvailableCategories();

  String getCategoryDisplayName(FeedbackCategory category) =>
      _feedbackService.getCategoryDisplayName(category);

  // Inicializar el servicio
  Future<void> _initService() async {
    try {
      await _feedbackService.init();
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error initializing feedback service: $_errorMessage');
    }
  }

  // Enviar feedback (usuario autenticado)
  Future<bool> submitFeedback({
    required String userId,
    required String message,
    required FeedbackCategory category,
    String? email,
    Map<String, dynamic>? additionalData,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final success = await _feedbackService.submitFeedback(
        userId: userId,
        message: message,
        category: category,
        email: email,
        additionalData: additionalData,
      );

      if (success) {
        // Registrar evento analítico exitoso
        await _analyticsService.logEvent(
          name: 'feedback_submitted_success',
          parameters: {'category': category.toString(), 'authenticated': true},
        );
      } else {
        _errorMessage = 'No se pudo enviar el feedback';
      }

      return success;
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error submitting feedback: $_errorMessage');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Enviar feedback (usuario anónimo)
  Future<bool> submitAnonymousFeedback({
    required String message,
    required FeedbackCategory category,
    String? email,
    Map<String, dynamic>? additionalData,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final success = await _feedbackService.submitAnonymousFeedback(
        message: message,
        category: category,
        additionalData:
            email != null
                ? {'email': email, ...?additionalData}
                : additionalData,
      );

      if (success) {
        // Registrar evento analítico exitoso
        await _analyticsService.logEvent(
          name: 'feedback_submitted_success',
          parameters: {'category': category.toString(), 'authenticated': false},
        );
      } else {
        _errorMessage = 'No se pudo enviar el feedback';
      }

      return success;
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error submitting feedback: $_errorMessage');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
