import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/alert.dart';
import '../models/crypto.dart';
import 'notification_service.dart';

class AlertService {
  static const String _alertsKey = 'price_alerts';
  final NotificationService _notificationService = NotificationService();

  Future<List<PriceAlert>> getAlerts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? alertsJson = prefs.getString(_alertsKey);

    if (alertsJson == null) {
      return [];
    }

    List<dynamic> alertsList = json.decode(alertsJson);
    return alertsList.map((json) => PriceAlert.fromJson(json)).toList();
  }

  Future<void> saveAlerts(List<PriceAlert> alerts) async {
    final prefs = await SharedPreferences.getInstance();
    final String alertsJson = json.encode(
      alerts.map((alert) => alert.toJson()).toList(),
    );
    await prefs.setString(_alertsKey, alertsJson);
  }

  Future<void> addAlert(PriceAlert alert) async {
    final alerts = await getAlerts();
    alerts.add(alert);
    await saveAlerts(alerts);
  }

  Future<void> updateAlert(PriceAlert alert) async {
    final alerts = await getAlerts();
    final index = alerts.indexWhere((a) => a.id == alert.id);
    if (index != -1) {
      alerts[index] = alert;
      await saveAlerts(alerts);
    }
  }

  Future<void> deleteAlert(String alertId) async {
    final alerts = await getAlerts();
    alerts.removeWhere((alert) => alert.id == alertId);
    await saveAlerts(alerts);
  }

  void checkAlerts(List<Crypto> cryptos) async {
    final alerts = await getAlerts();
    final activeAlerts = alerts.where((alert) => alert.isActive).toList();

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

      bool shouldNotify = false;
      switch (alert.type) {
        case AlertType.above:
          shouldNotify = crypto.currentPrice >= alert.targetPrice;
          break;
        case AlertType.below:
          shouldNotify = crypto.currentPrice <= alert.targetPrice;
          break;
      }

      if (shouldNotify) {
        _notificationService.showPriceAlertNotification(
          title: '¡Alerta de precio para ${alert.cryptoSymbol.toUpperCase()}!',
          body:
              '${crypto.name} ha ${alert.type == AlertType.above ? 'superado' : 'caído por debajo de'} \$${alert.targetPrice.toStringAsFixed(2)}',
          id: alert.id.hashCode,
        );

        // Desactivar la alerta después de notificar
        await updateAlert(alert.copyWith(isActive: false));
      }
    }
  }
}
