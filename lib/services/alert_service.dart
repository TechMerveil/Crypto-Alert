import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/alert.dart';
import '../models/crypto.dart';
import 'notification_service.dart';
import 'push_notification_service.dart';
import 'package:flutter/foundation.dart';

class AlertService {
  static const String _alertsKey = 'price_alerts';
  final NotificationService _notificationService = NotificationService();
  final PushNotificationService _pushNotificationService =
      PushNotificationService();

  Future<List<PriceAlert>> getAlerts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? alertsJson = prefs.getString(_alertsKey);

      if (alertsJson == null || alertsJson.isEmpty) {
        debugPrint('No se encontraron alertas guardadas');
        return [];
      }

      List<dynamic> alertsList = json.decode(alertsJson);
      final alerts =
          alertsList.map((json) => PriceAlert.fromJson(json)).toList();
      debugPrint(
        'Se cargaron ${alerts.length} alertas desde SharedPreferences',
      );
      return alerts;
    } catch (e) {
      debugPrint('Error al cargar alertas: $e');
      // En caso de error, devolvemos una lista vacía para evitar bloqueos
      return [];
    }
  }

  Future<bool> saveAlerts(List<PriceAlert> alerts) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String alertsJson = json.encode(
        alerts.map((alert) => alert.toJson()).toList(),
      );
      final result = await prefs.setString(_alertsKey, alertsJson);
      debugPrint(
        'Alertas guardadas en SharedPreferences: ${alerts.length} alertas, resultado: $result',
      );
      return result;
    } catch (e) {
      debugPrint('Error al guardar alertas: $e');
      return false;
    }
  }

  Future<void> addAlert(PriceAlert alert) async {
    try {
      final alerts = await getAlerts();
      debugPrint(
        'Agregando nueva alerta. Alertas existentes: ${alerts.length}',
      );

      // Verificar si ya existe una alerta similar para evitar duplicados
      final existingAlert = alerts.any(
        (a) =>
            a.cryptoId == alert.cryptoId &&
            a.type == alert.type &&
            a.targetPrice == alert.targetPrice,
      );

      if (existingAlert) {
        debugPrint('Ya existe una alerta similar. No se agregará duplicado.');
        return;
      }

      alerts.add(alert);
      final success = await saveAlerts(alerts);

      if (success) {
        debugPrint('Alerta guardada exitosamente con ID: ${alert.id}');

        // Verificación explícita de que se guardó
        final updatedAlerts = await getAlerts();
        final saved = updatedAlerts.any((a) => a.id == alert.id);
        debugPrint(
          'Verificación de guardado: ${saved ? "Exitoso" : "Fallido"}',
        );

        // Suscribirse al tópico por crypto
        await _subscribeToCryptoTopic(alert.cryptoId);
      } else {
        debugPrint('No se pudo guardar la alerta en SharedPreferences');
      }
    } catch (e) {
      debugPrint('Error al agregar alerta: $e');
      throw Exception('No se pudo guardar la alerta: $e');
    }
  }

  Future<void> updateAlert(PriceAlert alert) async {
    try {
      final alerts = await getAlerts();
      final index = alerts.indexWhere((a) => a.id == alert.id);
      if (index != -1) {
        alerts[index] = alert;
        final success = await saveAlerts(alerts);
        debugPrint(
          'Actualización de alerta ${alert.id}: ${success ? "Exitoso" : "Fallido"}',
        );
      } else {
        debugPrint(
          'No se encontró la alerta con ID ${alert.id} para actualizar',
        );
      }
    } catch (e) {
      debugPrint('Error al actualizar alerta: $e');
      throw Exception('No se pudo actualizar la alerta: $e');
    }
  }

  Future<void> deleteAlert(String alertId) async {
    try {
      final alerts = await getAlerts();
      debugPrint(
        'Intentando eliminar alerta con ID: $alertId. Total alertas antes: ${alerts.length}',
      );

      final alertToDelete = alerts.firstWhere(
        (alert) => alert.id == alertId,
        orElse:
            () => PriceAlert(
              cryptoId: '',
              cryptoSymbol: '',
              cryptoName: '',
              targetPrice: 0,
              type: AlertType.above,
            ),
      );

      // Si encontramos la alerta
      if (alertToDelete.cryptoId.isNotEmpty) {
        // Verificar si hay otras alertas para esta crypto
        final otherAlertsForCrypto =
            alerts
                .where(
                  (a) =>
                      a.cryptoId == alertToDelete.cryptoId && a.id != alertId,
                )
                .toList();

        // Si no hay más alertas para esta crypto, desuscribirse del tópico
        if (otherAlertsForCrypto.isEmpty) {
          await _unsubscribeFromCryptoTopic(alertToDelete.cryptoId);
        }

        alerts.removeWhere((alert) => alert.id == alertId);
        final success = await saveAlerts(alerts);

        // Verificación explícita de que se eliminó
        final updatedAlerts = await getAlerts();
        final stillExists = updatedAlerts.any((a) => a.id == alertId);

        debugPrint(
          'Eliminación de alerta $alertId: ${success ? "Exitoso" : "Fallido"}',
        );
        debugPrint(
          'Verificación de eliminación: ${!stillExists ? "Exitoso" : "Fallido"}',
        );
        debugPrint(
          'Total alertas después de eliminar: ${updatedAlerts.length}',
        );
      } else {
        debugPrint('No se encontró la alerta con ID $alertId para eliminar');
      }
    } catch (e) {
      debugPrint('Error al eliminar alerta: $e');
      throw Exception('No se pudo eliminar la alerta: $e');
    }
  }

  // Suscribirse al tema de una criptomoneda para recibir notificaciones
  Future<void> _subscribeToCryptoTopic(String cryptoId) async {
    try {
      await _pushNotificationService.subscribeToTopic('crypto_$cryptoId');
    } catch (e) {
      // Capturar el error pero no interrumpir el flujo principal
      debugPrint(
        'Error al suscribirse a las notificaciones para $cryptoId: $e',
      );
    }
  }

  // Cancelar suscripción al tema de una criptomoneda
  Future<void> _unsubscribeFromCryptoTopic(String cryptoId) async {
    try {
      await _pushNotificationService.unsubscribeFromTopic('crypto_$cryptoId');
    } catch (e) {
      // Capturar el error pero no interrumpir el flujo principal
      debugPrint('Error al cancelar suscripción para $cryptoId: $e');
    }
  }

  void checkAlerts(List<Crypto> cryptos) async {
    final alerts = await getAlerts();
    final activeAlerts = alerts.where((alert) => alert.isActive).toList();

    debugPrint('Vérification de ${activeAlerts.length} alertes actives');

    for (final alert in activeAlerts) {
      final crypto = cryptos.firstWhere(
        (c) => c.id == alert.cryptoId,
        orElse:
            () => Crypto(
              id: '',
              name: '',
              symbol: '',
              currentPrice: 0.0,
              priceChangePercentage24h: 0.0,
              image: '',
            ),
      );

      if (crypto.id.isEmpty) continue;

      _checkAlert(alert, crypto);
    }
  }

  void checkAlertForCrypto(Crypto crypto) async {
    final alerts = await getAlerts();
    final activeAlertsForCrypto =
        alerts
            .where((alert) => alert.isActive && alert.cryptoId == crypto.id)
            .toList();

    debugPrint(
      'Vérification de ${activeAlertsForCrypto.length} alertes pour ${crypto.symbol.toUpperCase()}',
    );

    for (final alert in activeAlertsForCrypto) {
      _checkAlert(alert, crypto);
    }
  }

  void _checkAlert(PriceAlert alert, Crypto crypto) async {
    bool shouldNotify = false;
    switch (alert.type) {
      case AlertType.above:
        shouldNotify = crypto.currentPrice >= alert.targetPrice;
        debugPrint(
          '${crypto.symbol.toUpperCase()}: prix actuel ${crypto.currentPrice} > prix cible ${alert.targetPrice}? $shouldNotify',
        );
        break;
      case AlertType.below:
        shouldNotify = crypto.currentPrice <= alert.targetPrice;
        debugPrint(
          '${crypto.symbol.toUpperCase()}: prix actuel ${crypto.currentPrice} < prix cible ${alert.targetPrice}? $shouldNotify',
        );
        break;
      case AlertType.exact:
        // Para el caso exacto, verificamos con un rango pequeño para compensar la precisión
        const double precision =
            0.001; // 0.1% de diferencia como margen aceptable
        final double difference =
            (crypto.currentPrice - alert.targetPrice).abs();
        final double threshold = alert.targetPrice * precision;
        shouldNotify = difference <= threshold;

        debugPrint(
          '${crypto.symbol.toUpperCase()}: prix actuel ${crypto.currentPrice} ≈ prix cible ${alert.targetPrice}? $shouldNotify (diff: $difference, threshold: $threshold)',
        );
        break;
    }

    if (shouldNotify) {
      debugPrint(
        'ALERTE DÉCLENCHÉE pour ${crypto.symbol.toUpperCase()} à ${crypto.currentPrice}',
      );

      // Personalizar mensaje según el tipo de alerta
      String alertMessage;
      switch (alert.type) {
        case AlertType.above:
          alertMessage =
              '${crypto.name} ha superado \$${alert.targetPrice.toStringAsFixed(2)}';
          break;
        case AlertType.below:
          alertMessage =
              '${crypto.name} ha caído por debajo de \$${alert.targetPrice.toStringAsFixed(2)}';
          break;
        case AlertType.exact:
          alertMessage =
              '${crypto.name} ha alcanzado aproximadamente \$${alert.targetPrice.toStringAsFixed(2)}';
          break;
      }

      // Mostrar notificación local y reproducir sonido
      _notificationService.showPriceAlertNotification(
        title: '¡Alerta de precio para ${alert.cryptoSymbol.toUpperCase()}!',
        body: alertMessage,
        id: alert.id.hashCode,
      );

      // Enviar notificación push también
      _pushNotificationService.showLocalNotification(
        title: '¡Alerta de precio para ${alert.cryptoSymbol.toUpperCase()}!',
        body: alertMessage,
        id: alert.id.hashCode,
        cryptoId: crypto.id,
        onNotificationTap: () {
          // Detener el sonido cuando el usuario interactúa con la notificación
          _notificationService.stopAlertSound();
        },
      );

      // Desactivar la alerta después de notificar
      await updateAlert(alert.copyWith(isActive: false));
    }
  }

  // Método para inicializar el servicio de alertas (sin usar Firestore)
  Future<void> initializeAlertService() async {
    try {
      // Solo cargar alertas desde SharedPreferences
      final alerts = await getAlerts();
      debugPrint(
        'Servicio de alertas inicializado con ${alerts.length} alertas',
      );
    } catch (e) {
      debugPrint('Error al inicializar el servicio de alertas: $e');
    }
  }
}
