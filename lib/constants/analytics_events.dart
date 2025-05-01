/// Constantes para eventos de analytics usados en la aplicación
class AnalyticsEvents {
  // Eventos generales
  static const String appOpen = 'app_open';
  static const String screenView = 'screen_view';
  static const String userSignIn = 'user_sign_in';
  static const String userSignOut = 'user_sign_out';

  // Eventos de criptomonedas
  static const String cryptoViewed = 'crypto_viewed';
  static const String cryptoFavoriteAdded = 'crypto_favorite_added';
  static const String cryptoFavoriteRemoved = 'crypto_favorite_removed';
  static const String cryptoPriceChecked = 'crypto_price_checked';

  // Eventos de alertas
  static const String alertCreated = 'alert_created';
  static const String alertTriggered = 'alert_triggered';
  static const String alertModified = 'alert_modified';
  static const String alertDeleted = 'alert_deleted';

  // Eventos de preferencias
  static const String settingsChanged = 'settings_changed';
  static const String themeChanged = 'theme_changed';
  static const String currencyChanged = 'currency_changed';

  // Eventos de feedback
  static const String feedbackSubmitted = 'feedback_submitted';
  static const String feedbackCategoryViewed = 'feedback_category_viewed';

  // Eventos de notificaciones
  static const String notificationReceived = 'notification_received';
  static const String notificationOpened = 'notification_opened';

  // Eventos de rendimiento
  static const String appCrashed = 'app_crashed';
  static const String lowMemoryWarning = 'low_memory_warning';
  static const String networkTypeChanged = 'network_type_changed';
}
