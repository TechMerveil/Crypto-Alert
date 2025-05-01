import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  late FirebaseAnalytics _analytics;
  bool _initialized = false;
  bool _analyticsEnabled = true;

  // Constantes para SharedPreferences
  static const String _analyticsEnabledKey = 'analytics_enabled';

  Future<void> init() async {
    if (_initialized) return;

    try {
      _analytics = FirebaseAnalytics.instance;

      // Cargar la configuración de preferencias
      final prefs = await SharedPreferences.getInstance();
      _analyticsEnabled = prefs.getBool(_analyticsEnabledKey) ?? true;

      _initialized = true;
      debugPrint('Analytics service initialized successfully');
    } catch (e) {
      debugPrint('Error initializing analytics service: $e');
    }
  }

  // Activar/desactivar analytics
  Future<void> setAnalyticsEnabled(bool enabled) async {
    _analyticsEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_analyticsEnabledKey, enabled);

    // Configurar el consentimiento en Firebase Analytics
    await _analytics.setConsent(
      adStorageConsentGranted: enabled,
      analyticsStorageConsentGranted: enabled,
    );
  }

  bool get isAnalyticsEnabled => _analyticsEnabled;

  // Registrar un evento personalizado
  Future<void> logEvent({
    required String name,
    Map<String, dynamic>? parameters,
  }) async {
    if (!_initialized || !_analyticsEnabled) return;

    try {
      await _analytics.logEvent(name: name, parameters: parameters);
      debugPrint('Event logged: $name');
    } catch (e) {
      debugPrint('Error logging event: $e');
    }
  }

  // Registrar visualización de pantalla
  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    if (!_initialized || !_analyticsEnabled) return;

    try {
      await _analytics.logScreenView(
        screenName: screenName,
        screenClass: screenClass,
      );
      debugPrint('Screen view logged: $screenName');
    } catch (e) {
      debugPrint('Error logging screen view: $e');
    }
  }

  // Registrar búsqueda
  Future<void> logSearch({required String searchTerm}) async {
    if (!_initialized || !_analyticsEnabled) return;

    try {
      await _analytics.logSearch(searchTerm: searchTerm);
      debugPrint('Search logged: $searchTerm');
    } catch (e) {
      debugPrint('Error logging search: $e');
    }
  }

  // Registrar compra in-app
  Future<void> logPurchase({
    required String productId,
    required double price,
    String currency = 'USD',
  }) async {
    if (!_initialized || !_analyticsEnabled) return;

    try {
      await _analytics.logPurchase(
        currency: currency,
        value: price,
        items: [AnalyticsEventItem(itemId: productId, price: price)],
      );
      debugPrint('Purchase logged: $productId');
    } catch (e) {
      debugPrint('Error logging purchase: $e');
    }
  }

  // Establecer ID de usuario
  Future<void> setUserId(String? userId) async {
    if (!_initialized || !_analyticsEnabled) return;

    try {
      await _analytics.setUserId(id: userId);
      debugPrint('User ID set: $userId');
    } catch (e) {
      debugPrint('Error setting user ID: $e');
    }
  }

  // Establecer propiedad de usuario
  Future<void> setUserProperty({
    required String name,
    required String? value,
  }) async {
    if (!_initialized || !_analyticsEnabled) return;

    try {
      await _analytics.setUserProperty(name: name, value: value);
      debugPrint('User property set: $name = $value');
    } catch (e) {
      debugPrint('Error setting user property: $e');
    }
  }

  // Eventos específicos de la aplicación
  Future<void> logCryptoAlertCreated(
    String cryptoId,
    double targetPrice,
  ) async {
    await logEvent(
      name: 'crypto_alert_created',
      parameters: {'crypto_id': cryptoId, 'target_price': targetPrice},
    );
  }

  Future<void> logCryptoAlertTriggered(
    String cryptoId,
    double currentPrice,
  ) async {
    await logEvent(
      name: 'crypto_alert_triggered',
      parameters: {'crypto_id': cryptoId, 'current_price': currentPrice},
    );
  }

  Future<void> logFavoriteCryptoAdded(String cryptoId) async {
    await logEvent(
      name: 'favorite_crypto_added',
      parameters: {'crypto_id': cryptoId},
    );
  }

  Future<void> logSettingsChanged(String settingName, String newValue) async {
    await logEvent(
      name: 'settings_changed',
      parameters: {'setting_name': settingName, 'new_value': newValue},
    );
  }
}
