import 'package:flutter/foundation.dart';
import '../models/alert.dart';
import '../services/alert_service.dart';

class AlertProvider with ChangeNotifier {
  final AlertService _alertService = AlertService();

  List<PriceAlert> _alerts = [];
  bool _isLoading = false;
  String _error = '';

  List<PriceAlert> get alerts => _alerts;
  bool get isLoading => _isLoading;
  String get error => _error;

  AlertProvider() {
    loadAlerts();
  }

  Future<void> loadAlerts() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      _alerts = await _alertService.getAlerts();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addAlert(PriceAlert alert) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _alertService.addAlert(alert);
      await loadAlerts();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateAlert(PriceAlert alert) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _alertService.updateAlert(alert);
      await loadAlerts();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteAlert(String alertId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _alertService.deleteAlert(alertId);
      await loadAlerts();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  List<PriceAlert> getAlertsForCrypto(String cryptoId) {
    return _alerts.where((alert) => alert.cryptoId == cryptoId).toList();
  }
}
